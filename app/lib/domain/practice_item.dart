import '../content/corpus.dart';

/// One question in a [Session]. See CONTEXT.md "Practice item".
sealed class PracticeItem {
  const PracticeItem();
}

/// Kana glyph prompt → type its romaji reading. Audio is optional.
class SingleKanaItem extends PracticeItem {
  final String kanaId;
  final String audioLineId;

  const SingleKanaItem({
    required this.kanaId,
    required this.audioLineId,
  });
}

/// Chinese meaning prompt → type the word in kana.
class WordItem extends PracticeItem {
  final CorpusWord word;

  const WordItem(this.word);
}

/// Chinese meaning prompt → type the phrase in kana.
class PhraseItem extends PracticeItem {
  final CorpusPhrase phrase;

  const PhraseItem(this.phrase);
}

/// Mixed stage: show one script, type the counterpart glyph.
class ScriptContrastItem extends PracticeItem {
  final String promptKanaId;
  final String answerKanaId;

  const ScriptContrastItem({
    required this.promptKanaId,
    required this.answerKanaId,
  });
}
