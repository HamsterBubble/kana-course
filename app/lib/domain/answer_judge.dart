import '../content/lesson_assembler.dart';
import 'answer_direction.dart';
import 'kana.dart';
import 'kana_registry.dart';
import 'romaji_input.dart';
import 'romaji_kana_composer.dart';

/// Shared answer-checking for kana drill/check questions, used by both
/// the [DrillScreen] and [CheckScreen] input modules.
///
/// Each question carries a fixed [AnswerDirection] that determines
/// what the typing input emits:
/// - [AnswerDirection.askRomaji] → the raw romaji string.
/// - [AnswerDirection.askKana] → the kana synthesized from romaji.
///
/// The judge accepts the form appropriate to the direction. It also
/// tolerates the opposite form as a fallback so a Learner who pastes
/// a kana into a romaji-mode field (or vice versa) isn't penalized.
class AnswerJudge {
  const AnswerJudge._();

  /// True iff [submitted] is a correct answer for [drill].
  static bool drillAccepts(DrillItem drill, String submitted) {
    if (submitted.isEmpty) return false;
    return switch (drill) {
      TypingDrill() => _typingAccepts(drill, submitted),
      RecognitionDrill(
        :final direction,
        :final answerRomaji,
        :final answerGlyph,
      ) =>
        _recognitionAccepts(
          submitted: submitted,
          expectedRomaji: answerRomaji,
          expectedGlyph: answerGlyph,
          direction: direction,
        ),
    };
  }

  /// True iff [submitted] is a correct answer for the [question]'s
  /// answer option.
  static bool checkAccepts(CheckQuestion question, String submitted) {
    if (submitted.isEmpty) return false;
    return _recognitionAccepts(
      submitted: submitted,
      expectedRomaji: question.answerRomaji,
      expectedGlyph: question.answerGlyph,
      direction: question.direction,
    );
  }

  static bool _typingAccepts(TypingDrill drill, String submitted) {
    // TypingDrill direction is always askRomaji.
    if (drill.accepts(submitted)) return true;
    // Tolerate kana pasted in — match against the displayed kana.
    return submitted == drill.displayText;
  }

  static bool _recognitionAccepts({
    required String submitted,
    required String? expectedRomaji,
    required String expectedGlyph,
    required AnswerDirection direction,
  }) {
    switch (direction) {
      case AnswerDirection.askKana:
        // Expected submission is a kana string. Match the answer glyph
        // directly (handles multi-kana yōon glyphs like きゃ).
        if (submitted == expectedGlyph) return true;
        // Tolerate romaji: normalize and compare to expected romaji.
        final romaji = expectedRomaji ?? _glyphToRomaji(expectedGlyph);
        if (romaji != null && RomajiInput.matches(submitted, romaji)) {
          return true;
        }
        return false;
      case AnswerDirection.askRomaji:
        // Expected submission is a romaji string. Normalize and compare.
        final romaji = expectedRomaji ?? _glyphToRomaji(expectedGlyph);
        if (romaji != null && RomajiInput.matches(submitted, romaji)) {
          return true;
        }
        // Tolerate kana: when the answer option is itself a romaji
        // string ("which is the romaji of か?"), synthesize from it
        // and compare both scripts.
        if (romaji != null && _looksLikeRomaji(expectedGlyph)) {
          for (final script in Script.values) {
            if (RomajiKanaComposer.compose(romaji, script) == submitted) {
              return true;
            }
          }
        }
        // Also accept the answer glyph verbatim if the Learner pasted
        // it (rare but harmless).
        if (submitted == expectedGlyph) return true;
        return false;
    }
  }

  /// Heuristic: true iff [s] is ASCII (a-z) — i.e. a romaji string,
  /// not a kana glyph.
  static bool _looksLikeRomaji(String s) =>
      s.codeUnits.every((c) => c < 128);

  static String? _glyphToRomaji(String glyph) {
    for (final k in KanaRegistry.all) {
      if (k.glyph == glyph) return k.romaji;
    }
    return null;
  }
}
