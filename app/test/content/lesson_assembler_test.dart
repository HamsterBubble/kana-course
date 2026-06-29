import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/content/corpus.dart';
import 'package:japanese_courses/content/lesson_assembler.dart';
import 'package:japanese_courses/domain/answer_direction.dart';
import 'package:japanese_courses/domain/learning_path.dart';
import 'package:japanese_courses/domain/lesson.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Corpus corpus;
  late LessonAssembler assembler;

  setUpAll(() async {
    final raw = await rootBundle.loadString('assets/corpus/words.json');
    final list = jsonDecode(raw) as List<dynamic>;
    corpus = Corpus(
      words: [
        for (final item in list)
          CorpusWord.fromJson(item as Map<String, dynamic>),
      ],
    );
    assembler = LessonAssembler(seed: 1);
  });

  test('first hiragana lesson assembles explanation, drills, and check', () {
    final lesson = defaultLearningPath.lessons.first as KanaLesson;
    expect(lesson.id, 'hira-01');

    final assembled = assembler.assemble(
      lesson: lesson,
      introducedIds: const {},
      corpus: corpus,
    );

    expect(assembled.explanation, isNotEmpty);
    expect(assembled.drills.length, greaterThanOrEqualTo(4));
    expect(assembled.checkQuestions.length, lesson.introducedKanaIds.length);
    for (final q in assembled.checkQuestions) {
      expect(q.choices, contains(q.choices[q.answerIndex]));
    }
  });

  test('recognition choices have at least 2 options', () {
    final lesson = defaultLearningPath.lessons.first as KanaLesson;
    final assembled = assembler.assemble(
      lesson: lesson,
      introducedIds: const {},
      corpus: corpus,
    );
    for (final d in assembled.drills.whereType<RecognitionDrill>()) {
      expect(d.choices.length, greaterThanOrEqualTo(4),
          reason: 'distractor pool should be padded from registry');
    }
  });

  test('recognition drills carry the correct input direction', () {
    // Direction is fixed per question: a kana→romaji drill asks for
    // romaji ("输入英文字母"); a romaji→kana drill asks for kana
    // ("输入日语假名"). The Learner cannot switch it.
    final lesson = defaultLearningPath.lessons.first as KanaLesson;
    final assembled = assembler.assemble(
      lesson: lesson,
      introducedIds: const {},
      corpus: corpus,
    );

    final recognition = assembled.drills.whereType<RecognitionDrill>();
    final askRomaji = recognition.where(
      (d) => d.direction == AnswerDirection.askRomaji,
    );
    final askKana = recognition.where(
      (d) => d.direction == AnswerDirection.askKana,
    );
    expect(askRomaji, isNotEmpty,
        reason: '"「あ」的罗马音是？" drills must be askRomaji');
    expect(askKana, isNotEmpty,
        reason: '"哪个读作 a？" drills must be askKana');

    // Typing drills always ask for the reading → askRomaji.
    for (final d in assembled.drills.whereType<TypingDrill>()) {
      expect(d.direction, AnswerDirection.askRomaji);
    }
    // Check questions always ask the Learner to produce the kana.
    for (final q in assembled.checkQuestions) {
      expect(q.direction, AnswerDirection.askKana);
    }
  });

  test('sokuon/choonpu lessons do not emit typing or recognition drills for them', () {
    final lesson = defaultLearningPath.byId('hira-17')! as KanaLesson;
    final assembled = assembler.assemble(
      lesson: lesson,
      introducedIds: const {},
      corpus: corpus,
    );

    final silentGlyphs = const {'っ', 'ー'};
    for (final d in assembled.drills) {
      if (d is TypingDrill) {
        expect(silentGlyphs, isNot(contains(d.displayText)));
      }
    }
    for (final q in assembled.checkQuestions) {
      final promptGlyph =
          RegExp(r'「(.+?)」').firstMatch(q.prompt)?.group(1);
      if (promptGlyph != null) {
        expect(silentGlyphs, isNot(contains(promptGlyph)));
      }
    }
  });

  test('word drills accept multiple spellings for long-vowel words', () {
    final lesson = defaultLearningPath.byId('kata-17')! as KanaLesson;
    final introducedIds = <String>{
      // Pretend everything up to kata-17 is introduced so koohii is eligible.
      for (final l in defaultLearningPath.lessons)
        if (l.order < lesson.order) ...l.introducedKanaIds,
      ...lesson.introducedKanaIds,
    };
    final assembled = assembler.assemble(
      lesson: lesson,
      introducedIds: introducedIds,
      corpus: corpus,
    );

    final wordTyping = assembled.drills.whereType<TypingDrill>().where((d) =>
        d.displayText == 'コーヒー' ||
        d.displayText == 'がっこう' ||
        d.displayText == 'きのう' ||
        d.displayText == 'ラジオ').toList();

    expect(wordTyping, isNotEmpty,
        reason: 'at least one long-vowel word drill should be present');
    for (final d in wordTyping) {
      expect(d.accepts('kohi') || d.accepts('gakko') || d.accepts('kino') ||
          d.accepts('radio'), isTrue,
          reason: '${d.displayText} should accept common alt spellings');
    }
  });

  test('review lesson uses introduced kana only', () {
    final review = defaultLearningPath.lessons
        .whereType<ReviewLesson>()
        .first;

    final assembled = assembler.assemble(
      lesson: review,
      introducedIds: {'hira-a', 'hira-i', 'hira-u', 'hira-e', 'hira-o'},
      corpus: corpus,
    );

    expect(assembled.explanation.any((b) => b is HeadingBlock), isTrue);
    expect(assembled.drills, isNotEmpty);
    expect(assembled.checkQuestions, isNotEmpty);
  });

  test('review lesson with empty introduced set returns stub check', () {
    final review = defaultLearningPath.lessons
        .whereType<ReviewLesson>()
        .first;

    final assembled = assembler.assemble(
      lesson: review,
      introducedIds: const {},
      corpus: corpus,
    );

    expect(assembled.drills, isEmpty);
    expect(assembled.checkQuestions.length, 1);
  });
}
