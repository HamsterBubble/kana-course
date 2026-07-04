import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/content/corpus.dart';
import 'package:japanese_courses/domain/kana_registry.dart';
import 'package:japanese_courses/domain/practice_item.dart';
import 'package:japanese_courses/domain/progress_record.dart';
import 'package:japanese_courses/domain/session_scheduler.dart';
import 'package:japanese_courses/domain/study_stage.dart';

Corpus _loadTestCorpus() {
  // Minimal subset; full asset corpus is covered elsewhere.
  return Corpus(
    words: const [
      CorpusWord(
        id: 'w-asa',
        kana: 'あさ',
        romaji: 'asa',
        meaningZh: '早晨',
        kanaIds: ['hira-a', 'hira-sa'],
      ),
      CorpusWord(
        id: 'w-pan',
        kana: 'パン',
        romaji: 'pan',
        meaningZh: '面包',
        kanaIds: ['kata-pa', 'kata-n'],
      ),
    ],
    phrases: const [
      CorpusPhrase(
        id: 'p-ohayou',
        kana: 'おはよう',
        romaji: 'ohayou',
        meaningZh: '早上好',
        kanaIds: ['hira-o', 'hira-ha', 'hira-yo', 'hira-u'],
      ),
    ],
  );
}

void main() {
  final scheduler = SessionScheduler();
  final corpus = _loadTestCorpus();

  test('mixed session prefers carriers for half the budget', () {
    final record = ProgressRecord.empty().copyWith(stage: StudyStage.mixed);
    final session = scheduler.buildSession(
      record: record,
      corpus: corpus,
      maxItems: 12,
    );

    final carriers =
        session.where((i) => i is WordItem || i is PhraseItem).length;
    expect(carriers, 3);
    expect(carriers / session.length, greaterThan(0.25));
  });
}
