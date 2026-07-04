import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/progress_record_codec.dart';
import '../data/progress_sync_client.dart';
import '../data/progress_sync_metadata_store.dart';
import '../domain/progress_record.dart';
import 'progress_controller.dart';

enum ProgressSyncStatus { idle, syncing, synced, conflict, failed }

class ProgressSyncController extends ChangeNotifier {
  final ProgressController _progress;
  final ProgressSyncClient _client;
  final ProgressSyncMetadataStore _metadataStore;

  ProgressSyncStatus _status = ProgressSyncStatus.idle;
  String? _message;
  DateTime? _lastSyncedRemoteUpdatedAt;
  Map<String, dynamic>? _conflictRemotePayload;
  DateTime? _conflictRemoteUpdatedAt;
  var _isSyncing = false;
  var _syncAgainRequested = false;

  ProgressSyncController({
    required ProgressController progress,
    required ProgressSyncClient client,
    required ProgressSyncMetadataStore metadataStore,
  }) : _progress = progress,
       _client = client,
       _metadataStore = metadataStore;

  ProgressSyncStatus get status => _status;
  String? get message => _message;
  DateTime? get lastSyncedRemoteUpdatedAt => _lastSyncedRemoteUpdatedAt;
  bool get isSyncing => _isSyncing;
  bool get hasConflict => _status == ProgressSyncStatus.conflict;

  Future<void> onLocalProgressSaved(ProgressRecord _) async {
    if (hasConflict) return;
    await sync();
  }

  Future<void> sync() async {
    if (_isSyncing) {
      _syncAgainRequested = true;
      return;
    }
    if (hasConflict) return;

    _isSyncing = true;
    try {
      do {
        _syncAgainRequested = false;
        await _syncOnce();
      } while (_syncAgainRequested && !hasConflict);
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> useLocalForConflict() async {
    if (!hasConflict) return;

    _setStatus(ProgressSyncStatus.syncing, message: '正在上传本机进度...');
    try {
      final localJson = _encodeRecord(_progress.record);
      final response = await _client.replace(
        ProgressRecordCodec.toJson(_progress.record),
      );
      await _saveSyncedMetadata(response.updatedAt, localJson);
      _clearConflict();
      _setStatus(ProgressSyncStatus.synced, message: '已同步');
    } catch (e) {
      _setStatus(ProgressSyncStatus.conflict, message: _messageFor(e));
    }
  }

  Future<void> useRemoteForConflict() async {
    final payload = _conflictRemotePayload;
    final updatedAt = _conflictRemoteUpdatedAt;
    if (!hasConflict || payload == null || updatedAt == null) return;

    _setStatus(ProgressSyncStatus.syncing, message: '正在使用服务器进度...');
    try {
      final remoteRecord = ProgressRecordCodec.fromJson(payload);
      await _progress.replaceFromSync(remoteRecord);
      final remoteJson = _encodeRecord(remoteRecord);
      await _saveSyncedMetadata(updatedAt, remoteJson);
      _clearConflict();
      _setStatus(ProgressSyncStatus.synced, message: '已同步');
    } catch (e) {
      _setStatus(ProgressSyncStatus.conflict, message: _messageFor(e));
    }
  }

  Future<void> _syncOnce() async {
    _setStatus(ProgressSyncStatus.syncing, message: '正在同步...');
    try {
      final metadata = await _metadataStore.load();
      _lastSyncedRemoteUpdatedAt = metadata.lastRemoteUpdatedAt;

      final localRecord = _progress.record;
      final localJson = _encodeRecord(localRecord);
      final emptyJson = _encodeRecord(ProgressRecord.empty());
      final localIsEmpty = localJson == emptyJson;

      final remote = await _client.fetch();
      final remoteChanged = _remoteChanged(remote, metadata);
      final localChanged = metadata.lastSyncedPayloadJson == null
          ? !localIsEmpty
          : localJson != metadata.lastSyncedPayloadJson;

      if (!remote.exists) {
        if (localIsEmpty) {
          await _saveSyncedMetadata(null, localJson);
          _setStatus(ProgressSyncStatus.synced, message: '已同步');
          return;
        }
        await _upload(localRecord, localJson);
        return;
      }

      final remotePayload = _validRemotePayload(remote);
      final remoteRecord = ProgressRecordCodec.fromJson(remotePayload);
      final remoteJson = _encodeRecord(remoteRecord);

      if (metadata.lastSyncedPayloadJson == null) {
        if (localIsEmpty) {
          await _download(remoteRecord, remote.updatedAt, remoteJson);
        } else {
          _setConflict(remotePayload, remote.updatedAt);
        }
        return;
      }

      if (localChanged && remoteChanged) {
        _setConflict(remotePayload, remote.updatedAt);
      } else if (localChanged) {
        await _upload(localRecord, localJson);
      } else if (remoteChanged) {
        await _download(remoteRecord, remote.updatedAt, remoteJson);
      } else {
        _setStatus(ProgressSyncStatus.synced, message: '已同步');
      }
    } catch (e) {
      _setStatus(ProgressSyncStatus.failed, message: _messageFor(e));
    }
  }

  Future<void> _upload(ProgressRecord record, String localJson) async {
    final response = await _client.replace(ProgressRecordCodec.toJson(record));
    await _saveSyncedMetadata(response.updatedAt, localJson);
    _setStatus(ProgressSyncStatus.synced, message: '已同步');
  }

  Future<void> _download(
    ProgressRecord record,
    DateTime? remoteUpdatedAt,
    String remoteJson,
  ) async {
    await _progress.replaceFromSync(record);
    await _saveSyncedMetadata(remoteUpdatedAt, remoteJson);
    _setStatus(ProgressSyncStatus.synced, message: '已同步');
  }

  Map<String, dynamic> _validRemotePayload(RemoteProgressSnapshot remote) {
    final payload = remote.payload;
    if (payload == null) {
      throw const ProgressSyncException('服务器进度格式无效');
    }
    return payload;
  }

  bool _remoteChanged(
    RemoteProgressSnapshot remote,
    ProgressSyncMetadata metadata,
  ) {
    if (!remote.exists) return metadata.lastRemoteUpdatedAt != null;
    return _iso(remote.updatedAt) != _iso(metadata.lastRemoteUpdatedAt);
  }

  Future<void> _saveSyncedMetadata(
    DateTime? remoteUpdatedAt,
    String payloadJson,
  ) async {
    _lastSyncedRemoteUpdatedAt = remoteUpdatedAt;
    await _metadataStore.save(
      ProgressSyncMetadata(
        lastRemoteUpdatedAt: remoteUpdatedAt,
        lastSyncedPayloadJson: payloadJson,
      ),
    );
  }

  void _setConflict(Map<String, dynamic> payload, DateTime? updatedAt) {
    _conflictRemotePayload = payload;
    _conflictRemoteUpdatedAt = updatedAt;
    _setStatus(ProgressSyncStatus.conflict, message: '本机和服务器进度都已变化');
  }

  void _clearConflict() {
    _conflictRemotePayload = null;
    _conflictRemoteUpdatedAt = null;
  }

  void _setStatus(ProgressSyncStatus status, {String? message}) {
    _status = status;
    _message = message;
    notifyListeners();
  }

  String _encodeRecord(ProgressRecord record) =>
      jsonEncode(ProgressRecordCodec.toJson(record));

  String? _iso(DateTime? value) => value?.toUtc().toIso8601String();

  String _messageFor(Object error) {
    if (error is ProgressSyncException) return error.message;
    if (error is FormatException) return '无法读取服务器进度：${error.message}';
    return '同步失败';
  }
}
