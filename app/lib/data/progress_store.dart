import '../domain/progress_record.dart';

abstract class ProgressStore {
  Future<ProgressRecord> load();
  Future<void> save(ProgressRecord record);
}

class InMemoryProgressStore implements ProgressStore {
  ProgressRecord _record = ProgressRecord.empty();

  @override
  Future<ProgressRecord> load() async => _record;

  @override
  Future<void> save(ProgressRecord record) async {
    _record = record;
  }
}
