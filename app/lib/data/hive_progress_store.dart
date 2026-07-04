import 'package:hive_flutter/hive_flutter.dart';

import '../domain/progress_record.dart';
import 'progress_record_codec.dart';
import 'progress_store.dart';

class HiveProgressStore implements ProgressStore {
  static const boxName = 'progress';
  static const snapshotKey = 'snapshot';

  Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<dynamic>(boxName);
    }
  }

  Box<dynamic> get _box => Hive.box<dynamic>(boxName);

  @override
  Future<ProgressRecord> load() async {
    final raw = _box.get(snapshotKey);
    if (raw == null) return ProgressRecord.empty();
    if (raw is! Map) {
      return ProgressRecord.empty();
    }
    try {
      return ProgressRecordCodec.fromJson(Map<String, dynamic>.from(raw));
    } on FormatException {
      return ProgressRecord.empty();
    }
  }

  @override
  Future<void> save(ProgressRecord record) async {
    await _box.put(snapshotKey, ProgressRecordCodec.toJson(record));
  }
}
