import 'package:hive_flutter/hive_flutter.dart';

import 'progress_sync_metadata_store.dart';

class HiveProgressSyncMetadataStore implements ProgressSyncMetadataStore {
  static const boxName = 'progress_sync';
  static const snapshotKey = 'metadata';

  Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<dynamic>(boxName);
    }
  }

  Box<dynamic> get _box => Hive.box<dynamic>(boxName);

  @override
  Future<ProgressSyncMetadata> load() async {
    final raw = _box.get(snapshotKey);
    if (raw is! Map) return ProgressSyncMetadata.empty();

    return ProgressSyncMetadata.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> save(ProgressSyncMetadata metadata) async {
    await _box.put(snapshotKey, metadata.toJson());
  }
}
