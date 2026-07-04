import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/application/progress_controller.dart';
import 'package:japanese_courses/content/corpus.dart';
import 'package:japanese_courses/data/progress_store.dart';
import 'package:japanese_courses/domain/practice_item.dart';
import 'package:japanese_courses/domain/progress_record.dart';

class _MemoryStore implements ProgressStore {
  ProgressRecord record = ProgressRecord.empty();

  @override
  Future<ProgressRecord> load() async => record;

  @override
  Future<void> save(ProgressRecord value) async {
    record = value;
  }
}

void main() {
  test('recordAudioHint persists wrong FSRS state without UI', () async {
    final store = _MemoryStore();
    final controller = ProgressController(store);
    await controller.load();
    await controller.setCorpus(const Corpus(words: []));

    await controller.recordAudioHint(kanaIds: ['hira-a']);

    expect(controller.record.fsrsCards.containsKey('hira-a'), true);
    expect(controller.record.errors.any((e) => e.kanaId == 'hira-a'), true);
  });

  test('recordSingleKanaResult persists FSRS card', () async {
    final store = _MemoryStore();
    final controller = ProgressController(store);
    await controller.load();
    await controller.setCorpus(const Corpus(words: []));

    await controller.recordSingleKanaResult(kanaId: 'hira-a', correct: true);

    expect(controller.record.fsrsCards.containsKey('hira-a'), true);
  });

  test('buildSession returns single-kana items for empty progress', () async {
    final store = _MemoryStore();
    final controller = ProgressController(store);
    await controller.load();
    await controller.setCorpus(const Corpus(words: []));

    final session = controller.buildSession();
    expect(session, isNotEmpty);
    expect(session.first, isA<SingleKanaItem>());
  });
}
