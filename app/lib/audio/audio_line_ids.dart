/// Stable line ids for bundled voice pack audio. See CONTEXT.md and tool/README.md.
class AudioLineIds {
  AudioLineIds._();

  static String kana(String kanaId) => 'kana-$kanaId';

  static String word(String wordId) => 'word-$wordId';

  static String phrase(String phraseId) => 'phrase-$phraseId';
}
