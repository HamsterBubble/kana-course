import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/content/lesson_assembler.dart';
import 'package:japanese_courses/domain/answer_judge.dart';
import 'package:japanese_courses/domain/kana.dart';

void main() {
  group('AnswerJudge.drillAccepts — TypingDrill', () {
    final drill = TypingDrill(
      prompt: '输入 か 的罗马音',
      displayText: 'か',
      expectedRomaji: 'ka',
    );

    test('romaji-mode submission matches via TypingDrill.accepts', () {
      expect(AnswerJudge.drillAccepts(drill, 'ka'), isTrue);
      expect(AnswerJudge.drillAccepts(drill, 'KA'), isTrue);
      expect(AnswerJudge.drillAccepts(drill, 'ki'), isFalse);
    });

    test('kana-mode submission matches displayText', () {
      expect(AnswerJudge.drillAccepts(drill, 'か'), isTrue);
      expect(AnswerJudge.drillAccepts(drill, 'き'), isFalse);
    });

    test('empty submission never accepted', () {
      expect(AnswerJudge.drillAccepts(drill, ''), isFalse);
    });
  });

  group('AnswerJudge.drillAccepts — RecognitionDrill (glyph choices)', () {
    final drill = RecognitionDrill(
      prompt: '哪个读作 ka？',
      choices: const ['か', 'き', 'く', 'け'],
      answerIndex: 0,
      answerRomaji: 'ka',
    );

    test('kana-mode submission matches answer glyph', () {
      expect(AnswerJudge.drillAccepts(drill, 'か'), isTrue);
      expect(AnswerJudge.drillAccepts(drill, 'き'), isFalse);
    });

    test('romaji-mode submission matches answer romaji', () {
      expect(AnswerJudge.drillAccepts(drill, 'ka'), isTrue);
      expect(AnswerJudge.drillAccepts(drill, 'Ka'), isTrue);
      expect(AnswerJudge.drillAccepts(drill, 'ki'), isFalse);
    });
  });

  group('AnswerJudge.drillAccepts — RecognitionDrill (romaji choices)', () {
    final drill = RecognitionDrill(
      prompt: '「か」的罗马音是？',
      choices: const ['ka', 'ki', 'ku', 'ke'],
      answerIndex: 0,
      answerRomaji: 'ka',
    );

    test('kana-mode submission matches the glyph resolved from romaji', () {
      // The answer romaji "ka" resolves to glyph か.
      expect(AnswerJudge.drillAccepts(drill, 'か'), isTrue);
    });

    test('romaji-mode submission matches the answer option', () {
      expect(AnswerJudge.drillAccepts(drill, 'ka'), isTrue);
      expect(AnswerJudge.drillAccepts(drill, 'ki'), isFalse);
    });
  });

  group('AnswerJudge.checkAccepts', () {
    final q = CheckQuestion(
      id: 'q1',
      prompt: '哪个是「か」？',
      choices: const ['か', 'き', 'く', 'け'],
      answerIndex: 0,
      answerRomaji: 'ka',
    );

    test('kana-mode submission matches glyph', () {
      expect(AnswerJudge.checkAccepts(q, 'か'), isTrue);
      expect(AnswerJudge.checkAccepts(q, 'き'), isFalse);
    });

    test('romaji-mode submission matches answer romaji', () {
      expect(AnswerJudge.checkAccepts(q, 'ka'), isTrue);
      expect(AnswerJudge.checkAccepts(q, 'ki'), isFalse);
    });

    test('ji/zu siblings are accepted for ambiguous glyphs', () {
      // じ has romaji 'ji'; typing 'ji' for じ should accept.
      final jiQ = CheckQuestion(
        id: 'q-ji',
        prompt: '哪个是「じ」？',
        choices: const ['じ', 'ざ', 'ず', 'ぜ'],
        answerIndex: 0,
        answerRomaji: 'ji',
      );
      expect(AnswerJudge.checkAccepts(jiQ, 'ji'), isTrue);
      expect(AnswerJudge.checkAccepts(jiQ, 'じ'), isTrue);
    });

    test('yōon (multi-kana glyph) matches in kana mode', () {
      final kyaQ = CheckQuestion(
        id: 'q-kya',
        prompt: '哪个是「きゃ」？',
        choices: const ['きゃ', 'きゅ', 'きょ', 'き'],
        answerIndex: 0,
        answerRomaji: 'kya',
      );
      expect(AnswerJudge.checkAccepts(kyaQ, 'きゃ'), isTrue);
      expect(AnswerJudge.checkAccepts(kyaQ, 'kya'), isTrue);
    });
  });

  group('AnswerJudge — Script argument does not affect glyph-mode match', () {
    test('katakana glyph question accepts kana-mode submission', () {
      final q = CheckQuestion(
        id: 'q-ka-kata',
        prompt: '哪个是「カ」？',
        choices: const ['カ', 'キ', 'ク', 'ケ'],
        answerIndex: 0,
        answerRomaji: 'ka',
      );
      expect(AnswerJudge.checkAccepts(q, 'カ'), isTrue);
      expect(AnswerJudge.checkAccepts(q, 'ka'), isTrue);
    });

    // Confirm Script enum is exported and usable (sanity for the API).
    test('Script.hiragana and Script.katakana exist', () {
      expect(Script.values.length, 2);
    });
  });
}
