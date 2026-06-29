import 'kana.dart';

/// Live romaji → kana synthesis for the typing input module.
///
/// Design notes:
/// - The Learner has no system IME. We synthesize kana on the fly from
///   ASCII romaji they type, Duolingo-style, so the same keyboard works
///   in Chrome (dev) and on Windows (production) without any OS setup.
/// - Both hiragana and katakana are produced from the same romaji key
///   via [Script].
/// - Sokuon (っ/ッ) is produced by a doubled consonant: "kka" → っか.
///   We also accept the romaji "tch" and "cch" spellings that learners
///   commonly type before chi/sha/etc. — they all expand to っ.
/// - "nn", "n'", or "n" before a non-vowel/non-y renders ん. Trailing
///   "n" (end of buffer) also commits to ん so the Learner's submitted
///   text is well-formed; the live preview shows the partial 'n' only
///   if no further characters follow.
/// - Hyphens, apostrophes, and whitespace are ignored (consistent with
///   [RomajiInput.normalize]).
class RomajiKanaComposer {
  const RomajiKanaComposer._();

  /// Synthesize [romaji] into the requested [script].
  ///
  /// Returns the composed kana string. Any un-matched trailing letters
  /// are appended verbatim (lowercased) so the Learner sees what they
  /// have typed so far — the buffer is "live" while typing.
  static String compose(String romaji, Script script) {
    final s = romaji.toLowerCase().replaceAll(RegExp(r"[\s\-'']"), '');
    if (s.isEmpty) return '';

    final sokuon = script == Script.hiragana ? 'っ' : 'ッ';
    final out = StringBuffer();
    var i = 0;
    while (i < s.length) {
      final remaining = s.length - i;

      // Sokuon handling. Match the longest geminating prefix:
      //   kk/ss/tt/pp/cc/ch/tc/cch/tch → っ + next kana
      if (remaining >= 2 && _consumeSokuon(s, i) > 0) {
        final consumed = _consumeSokuon(s, i);
        out.write(sokuon);
        i += consumed;
        continue;
      }

      // Special "n" handling (ん).
      if (s[i] == 'n') {
        final next = i + 1 < s.length ? s[i + 1] : '';
        // nn or n' → standalone ん, consume one 'n' (the second will
        // form its own kana, e.g. "anna" → あ + ん + な).
        if (next == 'n') {
          out.write(script == Script.hiragana ? 'ん' : 'ン');
          i += 1;
          continue;
        }
        // n at end of buffer commits to ん so submitted text is well
        // formed. While typing the preview may briefly show ん before
        // the Learner types the next vowel — acceptable UX trade-off
        // and matches Duolingo.
        if (next.isEmpty) {
          out.write(script == Script.hiragana ? 'ん' : 'ン');
          i += 1;
          continue;
        }
        // n followed by non-vowel/non-y → standalone ん, then continue
        // (e.g. "sanma" → さ + ん + ま).
        if (!_isVowelOrY(next)) {
          out.write(script == Script.hiragana ? 'ん' : 'ン');
          i += 1;
          continue;
        }
        // otherwise fall through — "na/ni/nu/ne/no/nya..." handled by
        // the syllable table below.
      }

      // Greedy match: try 3 chars, then 2, then 1.
      final consumed = _matchKana(s, i, script, out);
      if (consumed > 0) {
        i += consumed;
        continue;
      }

      // Unknown char (digit, symbol): pass through verbatim.
      out.write(s[i]);
      i += 1;
    }
    return out.toString();
  }

  /// If a sokuon-eligible geminating prefix begins at [i], return the
  /// number of romaji characters to consume (the prefix that collapses
  /// to one っ). Otherwise return 0.
  ///
  /// We accept the geminating pairs that occur in real Japanese
  /// romaji: doubled k/s/t/p/c, and the t-ch / c-ch variants that
  /// arise because Hepburn writes ち as "chi" — so "matcha" really is
  /// m-a-t-c-h-a and the geminating "t" must collapse.
  static int _consumeSokuon(String s, int i) {
    final a = s[i];
    final b = i + 1 < s.length ? s[i + 1] : '';
    final c = i + 2 < s.length ? s[i + 2] : '';

    // Doubled consonant: kk, ss, tt, pp, cc.
    if (a == b && (a == 'k' || a == 's' || a == 't' || a == 'p' || a == 'c')) {
      return 1;
    }
    // "tch" or "cch" — geminated chi/sha/etc. written Hepburn-style.
    if ((a == 't' || a == 'c') && b == 'c' && c == 'h') {
      return 1;
    }
    return 0;
  }

  static bool _isVowelOrY(String c) =>
      c == 'a' || c == 'i' || c == 'u' || c == 'e' || c == 'o' || c == 'y';

  /// Try to match a kana syllable starting at [start] in [s]. Writes
  /// the matched kana (if any) into [out] in the requested [script].
  /// Returns the number of romaji characters consumed, or 0 if no
  /// kana matches.
  static int _matchKana(
    String s,
    int start,
    Script script,
    StringBuffer out,
  ) {
    for (final len in const [3, 2, 1]) {
      if (start + len > s.length) continue;
      final key = s.substring(start, start + len);
      final glyph = _table(key, script);
      if (glyph != null) {
        out.write(glyph);
        return len;
      }
    }
    return 0;
  }

  /// Romaji key → kana glyph for [script]. Sourced from a single
  /// per-script table to keep the two scripts perfectly mirrored.
  static String? _table(String key, Script script) {
    final map = script == Script.hiragana ? _hiragana : _katakana;
    return map[key];
  }

  // Mirror tables. Each key appears in both scripts; do not add a key
  // to one without the other.
  static const _hiragana = <String, String>{
    // vowels
    'a': 'あ', 'i': 'い', 'u': 'う', 'e': 'え', 'o': 'お',
    // k row
    'ka': 'か', 'ki': 'き', 'ku': 'く', 'ke': 'け', 'ko': 'こ',
    'kya': 'きゃ', 'kyu': 'きゅ', 'kyo': 'きょ',
    // s row (Hepburn: shi / sha / shu / sho)
    'sa': 'さ', 'shi': 'し', 'su': 'す', 'se': 'せ', 'so': 'そ',
    'sha': 'しゃ', 'shu': 'しゅ', 'sho': 'しょ',
    // si is non-Hepburn but commonly typed; accept it as し.
    'si': 'し',
    // t row (Hepburn: chi / tsu / cha / chu / cho)
    'ta': 'た', 'chi': 'ち', 'tsu': 'つ', 'te': 'て', 'to': 'と',
    'cha': 'ちゃ', 'chu': 'ちゅ', 'cho': 'ちょ',
    'ti': 'ち', 'tu': 'つ',
    // n row
    'na': 'な', 'ni': 'に', 'nu': 'ぬ', 'ne': 'ね', 'no': 'の',
    'nya': 'にゃ', 'nyu': 'にゅ', 'nyo': 'にょ',
    // h row (Hepburn: fu)
    'ha': 'は', 'hi': 'ひ', 'fu': 'ふ', 'he': 'へ', 'ho': 'ほ',
    'hya': 'ひゃ', 'hyu': 'ひゅ', 'hyo': 'ひょ',
    'fa': 'ふぁ', 'fi': 'ふぃ', 'fe': 'ふぇ', 'fo': 'ふぉ',
    'hu': 'ふ',
    // m row
    'ma': 'ま', 'mi': 'み', 'mu': 'む', 'me': 'め', 'mo': 'も',
    'mya': 'みゃ', 'myu': 'みゅ', 'myo': 'みょ',
    // y row
    'ya': 'や', 'yu': 'ゆ', 'yo': 'よ',
    // r row
    'ra': 'ら', 'ri': 'り', 'ru': 'る', 're': 'れ', 'ro': 'ろ',
    'rya': 'りゃ', 'ryu': 'りゅ', 'ryo': 'りょ',
    // w row
    'wa': 'わ', 'wo': 'を',
    // g row (dakuten)
    'ga': 'が', 'gi': 'ぎ', 'gu': 'ぐ', 'ge': 'げ', 'go': 'ご',
    'gya': 'ぎゃ', 'gyu': 'ぎゅ', 'gyo': 'ぎょ',
    // z row (Hepburn: ji)
    'za': 'ざ', 'ji': 'じ', 'zu': 'ず', 'ze': 'ぜ', 'zo': 'ぞ',
    'ja': 'じゃ', 'ju': 'じゅ', 'jo': 'じょ',
    'zi': 'じ',
    // d row (Hepburn: ji for ぢ, zu for づ — here we accept the typed
    // forms and emit the rarer しゅ-stage duplicates when explicitly
    // typed as di/du; otherwise ja/ju/jo route through じ.)
    'da': 'だ', 'di': 'ぢ', 'du': 'づ', 'de': 'で', 'do': 'ど',
    // b row
    'ba': 'ば', 'bi': 'び', 'bu': 'ぶ', 'be': 'べ', 'bo': 'ぼ',
    'bya': 'びゃ', 'byu': 'びゅ', 'byo': 'びょ',
    // p row
    'pa': 'ぱ', 'pi': 'ぴ', 'pu': 'ぷ', 'pe': 'ぺ', 'po': 'ぽ',
    'pya': 'ぴゃ', 'pyu': 'ぴゅ', 'pyo': 'ぴょ',
  };

  static const _katakana = <String, String>{
    'a': 'ア', 'i': 'イ', 'u': 'ウ', 'e': 'エ', 'o': 'オ',
    'ka': 'カ', 'ki': 'キ', 'ku': 'ク', 'ke': 'ケ', 'ko': 'コ',
    'kya': 'キャ', 'kyu': 'キュ', 'kyo': 'キョ',
    'sa': 'サ', 'shi': 'シ', 'su': 'ス', 'se': 'セ', 'so': 'ソ',
    'sha': 'シャ', 'shu': 'シュ', 'sho': 'ショ',
    'si': 'シ',
    'ta': 'タ', 'chi': 'チ', 'tsu': 'ツ', 'te': 'テ', 'to': 'ト',
    'cha': 'チャ', 'chu': 'チュ', 'cho': 'チョ',
    'ti': 'チ', 'tu': 'ツ',
    'na': 'ナ', 'ni': 'ニ', 'nu': 'ヌ', 'ne': 'ネ', 'no': 'ノ',
    'nya': 'ニャ', 'nyu': 'ニュ', 'nyo': 'ニョ',
    'ha': 'ハ', 'hi': 'ヒ', 'fu': 'フ', 'he': 'ヘ', 'ho': 'ホ',
    'hya': 'ヒャ', 'hyu': 'ヒュ', 'hyo': 'ヒョ',
    'fa': 'ファ', 'fi': 'フィ', 'fe': 'フェ', 'fo': 'フォ',
    'hu': 'フ',
    'ma': 'マ', 'mi': 'ミ', 'mu': 'ム', 'me': 'メ', 'mo': 'モ',
    'mya': 'ミャ', 'myu': 'ミュ', 'myo': 'ミョ',
    'ya': 'ヤ', 'yu': 'ユ', 'yo': 'ヨ',
    'ra': 'ラ', 'ri': 'リ', 'ru': 'ル', 're': 'レ', 'ro': 'ロ',
    'rya': 'リャ', 'ryu': 'リュ', 'ryo': 'リョ',
    'wa': 'ワ', 'wo': 'ヲ',
    'ga': 'ガ', 'gi': 'ギ', 'gu': 'グ', 'ge': 'ゲ', 'go': 'ゴ',
    'gya': 'ギャ', 'gyu': 'ギュ', 'gyo': 'ギョ',
    'za': 'ザ', 'ji': 'ジ', 'zu': 'ズ', 'ze': 'ゼ', 'zo': 'ゾ',
    'ja': 'ジャ', 'ju': 'ジュ', 'jo': 'ジョ',
    'zi': 'ジ',
    'da': 'ダ', 'di': 'ヂ', 'du': 'ヅ', 'de': 'デ', 'do': 'ド',
    'ba': 'バ', 'bi': 'ビ', 'bu': 'ブ', 'be': 'ベ', 'bo': 'ボ',
    'bya': 'ビャ', 'byu': 'ビュ', 'byo': 'ビョ',
    'pa': 'パ', 'pi': 'ピ', 'pu': 'プ', 'pe': 'ペ', 'po': 'ポ',
    'pya': 'ピャ', 'pyu': 'ピュ', 'pyo': 'ピョ',
  };
}
