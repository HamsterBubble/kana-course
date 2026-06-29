import 'dart:math';

import '../domain/answer_direction.dart';
import '../domain/kana.dart';
import '../domain/kana_notes.dart';
import '../domain/kana_registry.dart';
import '../domain/lesson.dart';
import '../domain/romaji_input.dart';
import 'corpus.dart';

sealed class ExplanationBlock {
  const ExplanationBlock();
}

class HeadingBlock extends ExplanationBlock {
  final String text;
  const HeadingBlock(this.text);
}

class ParagraphBlock extends ExplanationBlock {
  final String text;
  const ParagraphBlock(this.text);
}

class KanaExampleBlock extends ExplanationBlock {
  final String kanaId;
  final String glyph;
  final String romaji;
  final String note;
  final String audioLineId;

  const KanaExampleBlock({
    required this.kanaId,
    required this.glyph,
    required this.romaji,
    required this.note,
    required this.audioLineId,
  });
}

class WordExampleBlock extends ExplanationBlock {
  final String kana;
  final String romaji;
  final String meaningZh;

  const WordExampleBlock({
    required this.kana,
    required this.romaji,
    required this.meaningZh,
  });
}

sealed class DrillItem {
  const DrillItem();
}

class RecognitionDrill extends DrillItem {
  final String prompt;
  final List<String> choices;
  final int answerIndex;

  /// Romaji form of the correct answer glyph, used by the typing
  /// input module. Null when the drill has no romaji answer (e.g. a
  /// purely visual recognition question); the input field then falls
  /// back to comparing against the answer glyph directly.
  final String? answerRomaji;

  /// What the typing input must produce for this question. Set by the
  /// assembler from the question's direction (kana→romaji vs
  /// romaji→kana). Fixed per question — the Learner cannot switch it.
  final AnswerDirection direction;

  const RecognitionDrill({
    required this.prompt,
    required this.choices,
    required this.answerIndex,
    this.answerRomaji,
    this.direction = AnswerDirection.askRomaji,
  });

  /// The correct-answer glyph (e.g. か) — what the Learner is matching.
  String get answerGlyph => choices[answerIndex];
}

class TypingDrill extends DrillItem {
  final String prompt;
  final String displayText;
  final String _primaryRomaji;
  final List<String> _acceptedRomaji;

  TypingDrill({
    required this.prompt,
    required this.displayText,
    required String expectedRomaji,
    List<String>? acceptedAlternatives,
  })  : _primaryRomaji = expectedRomaji,
        _acceptedRomaji = [
          expectedRomaji,
          ...?acceptedAlternatives,
        ];

  /// Canonical expected form, also used to seed the answer pool / UI hint.
  String get expectedRomaji => _primaryRomaji;

  /// Typing drills always show a kana and ask for its reading, so the
  /// direction is fixed at [AnswerDirection.askRomaji].
  AnswerDirection get direction => AnswerDirection.askRomaji;

  /// True iff [typed] matches the primary form or any accepted
  /// alternative, after Hepburn normalization (see RomajiInput).
  bool accepts(String typed) =>
      RomajiInput.matchesAny(typed, _acceptedRomaji);
}

class CheckQuestion {
  final String id;
  final String prompt;
  final List<String> choices;
  final int answerIndex;

  /// Romaji form of the correct answer glyph, used by the typing
  /// input module. Null for non-kana questions.
  final String? answerRomaji;

  const CheckQuestion({
    required this.id,
    required this.prompt,
    required this.choices,
    required this.answerIndex,
    this.answerRomaji,
  });

  /// The correct-answer glyph (e.g. か).
  String get answerGlyph => choices[answerIndex];

  /// Check questions always name a target kana and ask the Learner to
  /// identify/produce it, so the direction is fixed at
  /// [AnswerDirection.askKana].
  AnswerDirection get direction => AnswerDirection.askKana;
}

class AssembledLesson {
  final Lesson lesson;
  final List<ExplanationBlock> explanation;
  final List<DrillItem> drills;
  final List<CheckQuestion> checkQuestions;
  final Map<String, String> spokenLines;

  const AssembledLesson({
    required this.lesson,
    required this.explanation,
    required this.drills,
    required this.checkQuestions,
    required this.spokenLines,
  });
}

/// Builds Explanation (from domain notes) and dynamic Drill/Check from
/// kana batch + Corpus eligibility. See ADR-0005.
class LessonAssembler {
  LessonAssembler({int? seed}) : _rng = Random(seed ?? 42);

  Random _rng;

  AssembledLesson assemble({
    required Lesson lesson,
    required Set<String> introducedIds,
    required Corpus corpus,
  }) {
    _rng = Random(_hashLesson(lesson.id));

    if (lesson is ReviewLesson) {
      return _assembleReview(lesson, introducedIds, corpus);
    }
    if (lesson is KanaLesson) {
      return _assembleKanaLesson(lesson, introducedIds, corpus);
    }
    throw ArgumentError('Unknown lesson kind: ${lesson.id}');
  }

  int _hashLesson(String id) {
    var h = 0;
    for (final c in id.codeUnits) {
      h = 0x1fffffff & (h + c);
      h = 0x1fffffff & (h + ((0x0007ffff & h) << 10));
      h ^= h >> 6;
    }
    h = 0x1fffffff & (h + ((0x03ffffff & h) << 3));
    h ^= h >> 11;
    h = 0x1fffffff & (h + ((0x00003fff & h) << 15));
    return h;
  }

  AssembledLesson _assembleKanaLesson(
    KanaLesson lesson,
    Set<String> introducedIds,
    Corpus corpus,
  ) {
    final batch = [
      for (final id in lesson.introducedKanaIds)
        if (KanaRegistry.byId(id) != null) KanaRegistry.byId(id)!,
    ];
    final script = batch.isEmpty ? Script.hiragana : batch.first.script;
    final glyphs = [for (final k in batch) k.glyph];
    final spoken = <String, String>{};

    final blocks = <ExplanationBlock>[
      HeadingBlock(lesson.title),
      ParagraphBlock(
        '本课学习 ${glyphs.join(' ')}。先看清字形，听发音，再在练习中巩固。',
      ),
    ];

    for (final k in batch) {
      final lineId = 'kana-${k.id}';
      spoken[lineId] = k.glyph;
      blocks.add(
        KanaExampleBlock(
          kanaId: k.id,
          glyph: k.glyph,
          romaji: k.romaji,
          note: kanaNoteForRomaji(k.romaji),
          audioLineId: lineId,
        ),
      );
    }

    final eligibleWords = corpus.wordsEligible(introducedIds);
    for (final w in eligibleWords.take(3)) {
      blocks.add(
        WordExampleBlock(
          kana: w.kana,
          romaji: w.romaji,
          meaningZh: w.meaningZh,
        ),
      );
    }

    final poolGlyphs = glyphs;
    final allIntroducedGlyphs = [
      for (final id in introducedIds)
        if (KanaRegistry.byId(id)?.script == script)
          KanaRegistry.byId(id)!.glyph,
    ];

    final drills = <DrillItem>[
      ..._kanaDrills(batch, script, poolGlyphs, allIntroducedGlyphs),
      if (eligibleWords.isNotEmpty) ..._wordDrills(eligibleWords, batch),
    ];

    // Only pronounceable kana appear in the Check — sokuon/choonpu have
    // no standalone reading the Learner could pick.
    final checkBatch = [for (final k in batch) if (!_isSilent(k)) k];
    final check = _kanaCheck(checkBatch, script, poolGlyphs, allIntroducedGlyphs);

    return AssembledLesson(
      lesson: lesson,
      explanation: blocks,
      drills: drills,
      checkQuestions: check,
      spokenLines: spoken,
    );
  }

  AssembledLesson _assembleReview(
    ReviewLesson lesson,
    Set<String> introducedIds,
    Corpus corpus,
  ) {
    final introducedKana = [
      for (final id in introducedIds)
        if (KanaRegistry.byId(id) != null) KanaRegistry.byId(id)!,
    ];
    final pronounceable = [for (final k in introducedKana) if (!_isSilent(k)) k];
    final glyphs = [for (final k in pronounceable) k.glyph];
    final eligibleWords = corpus.wordsEligible(introducedIds);

    final blocks = <ExplanationBlock>[
      HeadingBlock(lesson.title),
      ParagraphBlock('本课不引入新假名，复习已学过的内容。'),
      if (glyphs.isNotEmpty)
        ParagraphBlock('已学 ${introducedKana.length} 个假名：${glyphs.take(20).join(' ')}${glyphs.length > 20 ? '…' : ''}'),
    ];

    if (pronounceable.isEmpty) {
      // First review lesson can land before any kana is Mastered (e.g.
      // user opens review lesson directly). Bail out with a stub rather
      // than emitting empty drills/check.
      return AssembledLesson(
        lesson: lesson,
        explanation: blocks,
        drills: const [],
        checkQuestions: [
          CheckQuestion(
            id: 'q1',
            prompt: '请先完成前一课再来复习',
            choices: const ['继续'],
            answerIndex: 0,
          ),
        ],
        spokenLines: const {},
      );
    }

    final script = pronounceable.first.script;
    final sample = List<Kana>.from(pronounceable)..shuffle(_rng);
    final reviewSample = sample.take(8).toList();
    final poolGlyphs = glyphs;

    final drills = <DrillItem>[
      for (final k in reviewSample)
        ..._kanaDrills([k], script, [k.glyph], poolGlyphs).take(2),
      if (eligibleWords.isNotEmpty)
        ..._wordDrills(eligibleWords, reviewSample).take(4),
    ];

    final checkSample = List<Kana>.from(pronounceable)..shuffle(_rng);
    final checkSample8 = checkSample.take(8).toList();
    final check = [
      for (var i = 0; i < checkSample8.length; i++)
        _recognitionQuestion(
          id: 'q${i + 1}',
          prompt: '哪个是「${checkSample8[i].glyph}」？',
          answer: checkSample8[i].glyph,
          pool: poolGlyphs,
          script: script,
        ),
    ];

    return AssembledLesson(
      lesson: lesson,
      explanation: blocks,
      drills: drills,
      checkQuestions: check,
      spokenLines: const {},
    );
  }

  /// Sokuon (っ/ッ) and chōonpu (ー) carry no standalone sound — the
  /// Learner cannot "type their romaji" or "pick what they sound like"
  /// in isolation. They are taught via Explanation and reinforced
  /// through word drills that contain them.
  bool _isSilent(Kana k) =>
      k.soundClass == SoundClass.sokuon ||
      k.soundClass == SoundClass.choonpu;

  List<DrillItem> _kanaDrills(
    List<Kana> focus,
    Script script,
    List<String> focusPool,
    List<String> distractorPool,
  ) {
    final items = <DrillItem>[];
    for (final k in focus) {
      if (_isSilent(k)) continue;

      final glyphPool = _glyphPool(script, k.glyph, focusPool, distractorPool);
      final romajiPool = _romajiPool(script, k.romaji, glyphPool);

      // Glyph → romaji (recognition): the Learner must produce the
      // reading in English letters.
      final romajiChoices = _choices(k.romaji, romajiPool);
      items.add(
        RecognitionDrill(
          prompt: '「${k.glyph}」的罗马音是？',
          choices: romajiChoices,
          answerIndex: romajiChoices.indexOf(k.romaji),
          answerRomaji: k.romaji,
          direction: AnswerDirection.askRomaji,
        ),
      );

      // Romaji → glyph (production): the Learner must produce the
      // kana that matches the given reading.
      final glyphChoices = _choices(k.glyph, glyphPool);
      items.add(
        RecognitionDrill(
          prompt: '哪个读作 ${k.romaji}？',
          choices: glyphChoices,
          answerIndex: glyphChoices.indexOf(k.glyph),
          answerRomaji: k.romaji,
          direction: AnswerDirection.askKana,
        ),
      );

      // Type the romaji.
      items.add(
        TypingDrill(
          prompt: '输入 ${k.glyph} 的罗马音',
          displayText: k.glyph,
          expectedRomaji: k.romaji,
        ),
      );
    }
    return items;
  }

  /// Glyph distractor pool, padded from the registry when the
  /// introduced set is too small to give the Learner 4 choices. See
  /// issue: first few lessons had only 5 glyphs and exercises became
  /// trivial.
  List<String> _glyphPool(
    Script script,
    String answer,
    List<String> focusPool,
    List<String> distractorPool,
  ) {
    final seen = <String>{
      ...focusPool,
      ...distractorPool,
    };
    if (seen.length < 4) {
      // Backfill with same-script seion glyphs the Learner hasn't met
      // yet — they can still serve as visual distractors.
      for (final k in KanaRegistry.byClass(SoundClass.seion, script)) {
        if (seen.length >= 8) break;
        seen.add(k.glyph);
      }
    }
    return seen.toList()..remove(answer)..insert(0, answer);
  }

  /// Romaji distractor pool derived from a glyph pool, also padded
  /// from the registry when too small.
  List<String> _romajiPool(
    Script script,
    String answer,
    List<String> glyphPool,
  ) {
    final seen = <String>{};
    for (final g in glyphPool) {
      final r = _glyphToRomaji(g, script);
      if (r != null) seen.add(r);
    }
    if (seen.length < 4) {
      for (final k in KanaRegistry.byClass(SoundClass.seion, script)) {
        if (seen.length >= 8) break;
        seen.add(k.romaji);
      }
    }
    return seen.toList()..remove(answer)..insert(0, answer);
  }

  String? _glyphToRomaji(String glyph, Script script) {
    for (final k in KanaRegistry.all) {
      if (k.script == script && k.glyph == glyph) return k.romaji;
    }
    return null;
  }

  List<DrillItem> _wordDrills(List<CorpusWord> words, List<Kana> batch) {
    final focusWords = words.where((w) {
      final batchIds = batch.map((k) => k.id).toSet();
      return w.kanaIds.any(batchIds.contains);
    }).toList();
    final pool = focusWords.isEmpty ? words : focusWords;
    pool.shuffle(_rng);
    return [
      for (final w in pool.take(2))
        TypingDrill(
          prompt: '输入单词读音（${w.meaningZh}）',
          displayText: w.kana,
          expectedRomaji: w.romaji,
          acceptedAlternatives: w.acceptedRomaji,
        ),
    ];
  }

  List<CheckQuestion> _kanaCheck(
    List<Kana> batch,
    Script script,
    List<String> focusPool,
    List<String> allPool,
  ) {
    return [
      for (var i = 0; i < batch.length; i++)
        _recognitionQuestion(
          id: 'q${i + 1}',
          prompt: '哪个是「${batch[i].glyph}」？',
          answer: batch[i].glyph,
          pool: {...focusPool, ...allPool}.toList(),
          script: script,
        ),
    ];
  }

  CheckQuestion _recognitionQuestion({
    required String id,
    required String prompt,
    required String answer,
    required List<String> pool,
    required Script script,
  }) {
    final padded = _glyphPool(script, answer, pool, const []);
    final choices = _choices(answer, padded);
    return CheckQuestion(
      id: id,
      prompt: prompt,
      choices: choices,
      answerIndex: choices.indexOf(answer),
      answerRomaji: _glyphToRomaji(answer, script),
    );
  }

  /// Builds 4 choices (or fewer if the pool is genuinely tiny) with
  /// the answer always present at a randomized position.
  List<String> _choices(String answer, List<String> pool) {
    final others = pool.where((c) => c != answer).toList()..shuffle(_rng);
    final count = pool.length >= 4 ? 4 : pool.length.clamp(2, pool.length);
    final choices = [answer, ...others.take(count - 1)];
    choices.shuffle(_rng);
    return choices;
  }
}

