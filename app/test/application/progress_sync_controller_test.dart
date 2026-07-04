import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/application/progress_controller.dart';
import 'package:japanese_courses/application/progress_sync_controller.dart';
import 'package:japanese_courses/data/progress_record_codec.dart';
import 'package:japanese_courses/data/progress_store.dart';
import 'package:japanese_courses/data/progress_sync_client.dart';
import 'package:japanese_courses/data/progress_sync_metadata_store.dart';
import 'package:japanese_courses/domain/progress_record.dart';
import 'package:japanese_courses/domain/study_stage.dart';

class _MemoryProgressStore implements ProgressStore {
  ProgressRecord record;

  _MemoryProgressStore(this.record);

  @override
  Future<ProgressRecord> load() async => record;

  @override
  Future<void> save(ProgressRecord value) async {
    record = value;
  }
}

class _FakeProgressSyncClient implements ProgressSyncClient {
  RemoteProgressSnapshot remote;
  DateTime nextUpdatedAt = DateTime.utc(2026, 1, 2);
  Map<String, dynamic>? replacedPayload;

  _FakeProgressSyncClient(this.remote);

  @override
  Future<RemoteProgressSnapshot> fetch() async => remote;

  @override
  Future<RemoteProgressSnapshot> replace(Map<String, dynamic> payload) async {
    replacedPayload = payload;
    remote = RemoteProgressSnapshot(
      exists: true,
      payload: payload,
      updatedAt: nextUpdatedAt,
    );
    return remote;
  }
}

void main() {
  test('uploads local progress when remote slot is empty', () async {
    final local = ProgressRecord(stage: StudyStage.katakana);
    final progress = await _progressController(local);
    final client = _FakeProgressSyncClient(
      const RemoteProgressSnapshot(
        exists: false,
        payload: null,
        updatedAt: null,
      ),
    );
    final metadata = InMemoryProgressSyncMetadataStore();
    final sync = ProgressSyncController(
      progress: progress,
      client: client,
      metadataStore: metadata,
    );

    await sync.sync();

    expect(client.replacedPayload?['stage'], StudyStage.katakana.name);
    expect(sync.status, ProgressSyncStatus.synced);
    expect(metadata.metadata.lastRemoteUpdatedAt, client.nextUpdatedAt);
  });

  test('downloads remote progress when local record is empty', () async {
    final progress = await _progressController(ProgressRecord.empty());
    final remoteUpdatedAt = DateTime.utc(2026, 1, 3);
    final client = _FakeProgressSyncClient(
      RemoteProgressSnapshot(
        exists: true,
        payload: _payload(ProgressRecord(stage: StudyStage.katakana)),
        updatedAt: remoteUpdatedAt,
      ),
    );
    final metadata = InMemoryProgressSyncMetadataStore();
    final sync = ProgressSyncController(
      progress: progress,
      client: client,
      metadataStore: metadata,
    );

    await sync.sync();

    expect(progress.record.stage, StudyStage.katakana);
    expect(sync.status, ProgressSyncStatus.synced);
    expect(metadata.metadata.lastRemoteUpdatedAt, remoteUpdatedAt);
  });

  test(
    'reports first-sync conflict when local and remote both exist',
    () async {
      final progress = await _progressController(
        ProgressRecord(stage: StudyStage.katakana),
      );
      final client = _FakeProgressSyncClient(
        RemoteProgressSnapshot(
          exists: true,
          payload: _payload(ProgressRecord(stage: StudyStage.hiragana)),
          updatedAt: DateTime.utc(2026, 1, 3),
        ),
      );
      final sync = ProgressSyncController(
        progress: progress,
        client: client,
        metadataStore: InMemoryProgressSyncMetadataStore(),
      );

      await sync.sync();

      expect(sync.status, ProgressSyncStatus.conflict);
      expect(progress.record.stage, StudyStage.katakana);
    },
  );

  test(
    'reports conflict when local and remote both changed after sync',
    () async {
      final oldRecord = ProgressRecord.empty();
      final oldRemoteUpdatedAt = DateTime.utc(2026, 1, 1);
      final progress = await _progressController(
        ProgressRecord(stage: StudyStage.katakana),
      );
      final metadata = InMemoryProgressSyncMetadataStore(
        initial: ProgressSyncMetadata(
          lastRemoteUpdatedAt: oldRemoteUpdatedAt,
          lastSyncedPayloadJson: _payloadJson(oldRecord),
        ),
      );
      final client = _FakeProgressSyncClient(
        RemoteProgressSnapshot(
          exists: true,
          payload: _payload(ProgressRecord(stage: StudyStage.mixed)),
          updatedAt: DateTime.utc(2026, 1, 4),
        ),
      );
      final sync = ProgressSyncController(
        progress: progress,
        client: client,
        metadataStore: metadata,
      );

      await sync.sync();

      expect(sync.status, ProgressSyncStatus.conflict);
      expect(progress.record.stage, StudyStage.katakana);
    },
  );

  test('can resolve a conflict by using remote progress', () async {
    final progress = await _progressController(
      ProgressRecord(stage: StudyStage.katakana),
    );
    final remoteUpdatedAt = DateTime.utc(2026, 1, 3);
    final metadata = InMemoryProgressSyncMetadataStore();
    final client = _FakeProgressSyncClient(
      RemoteProgressSnapshot(
        exists: true,
        payload: _payload(ProgressRecord(stage: StudyStage.mixed)),
        updatedAt: remoteUpdatedAt,
      ),
    );
    final sync = ProgressSyncController(
      progress: progress,
      client: client,
      metadataStore: metadata,
    );
    await sync.sync();

    await sync.useRemoteForConflict();

    expect(sync.status, ProgressSyncStatus.synced);
    expect(progress.record.stage, StudyStage.mixed);
    expect(metadata.metadata.lastRemoteUpdatedAt, remoteUpdatedAt);
  });
}

Future<ProgressController> _progressController(ProgressRecord record) async {
  final progress = ProgressController(_MemoryProgressStore(record));
  await progress.load();
  return progress;
}

Map<String, dynamic> _payload(ProgressRecord record) =>
    ProgressRecordCodec.toJson(record);

String _payloadJson(ProgressRecord record) => jsonEncode(_payload(record));
