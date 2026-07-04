import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/content/corpus.dart';
import 'package:japanese_courses/domain/study_stage.dart';
import 'package:japanese_courses/domain/word_answer_judge.dart';

void main() {
  const word = CorpusWord(
    id: 'w1',
    kana: 'みず',
    romaji: 'mizu',
    meaningZh: '水',
    kanaIds: ['hira-mi', 'hira-zu'],
  );

  test('align marks wrong kana only', () {
    final result = CarrierAnswerJudge.align(word, 'みす');
    expect(result.allCorrect, false);
    expect(result.wrongKanaIds, ['hira-zu']);
  });

  test('align accepts exact match', () {
    final result = CarrierAnswerJudge.align(word, 'みず');
    expect(result.allCorrect, true);
    expect(result.wrongKanaIds, isEmpty);
  });

  test('carrierMatchesStage filters by script prefix', () {
    const kataWord = CorpusWord(
      id: 'w-pan',
      kana: 'パン',
      romaji: 'pan',
      meaningZh: '面包',
      kanaIds: ['kata-pa', 'kata-n'],
    );
    expect(carrierMatchesStage(word, StudyStage.hiragana), true);
    expect(carrierMatchesStage(kataWord, StudyStage.hiragana), false);
    expect(carrierMatchesStage(kataWord, StudyStage.katakana), true);
    expect(carrierMatchesStage(kataWord, StudyStage.mixed), true);
  });
}
