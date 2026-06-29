import 'kana.dart';

/// The complete inventory this system teaches. See CONTEXT.md "Sound set"
/// and "Scope", and ADR-0006 for the kana-only pivot.
///
/// Every Kana appears twice — once per script. The romaji field is the
/// hiragana/katakana-agnostic sound key; the registry offers cross-script
/// lookups via [byRomaji].
///
/// Hepburn romanization throughout: し=shi, ち=chi, つ=tsu, ふ=fu, じ=ji,
/// ぢ=ji (distinct id, shared romaji), づ=zu, しゃ=sha, ちゃ=cha, etc.
///
/// Yōon inventory is the Duolingo practical subset: the 21 clear-sound
/// yōon (k/s/t/n/h/m/r rows × ゃゅょ), the 12 voiced/semi-voiced yōon
/// (g/j/b/p rows × ゃゅょ), and the 4 foreign-loan yōon (ふぁふぃふぇふぉ).
/// Rare combinations like てぃ, ふゅ, でゅ are deliberately excluded — see
/// CONTEXT.md "Sound set".
class KanaRegistry {
  KanaRegistry._();

  static const _hira = Script.hiragana;
  static const _kata = Script.katakana;

  // Seion — 46 sounds × 2 scripts = 92 entries.
  static const _seion = <Kana>[
    // あ行
    Kana(id: 'hira-a', romaji: 'a', soundClass: SoundClass.seion, script: _hira, hiragana: 'あ', katakana: 'ア', orderInClass: 0),
    Kana(id: 'kata-a', romaji: 'a', soundClass: SoundClass.seion, script: _kata, hiragana: 'あ', katakana: 'ア', orderInClass: 0),
    Kana(id: 'hira-i', romaji: 'i', soundClass: SoundClass.seion, script: _hira, hiragana: 'い', katakana: 'イ', orderInClass: 1),
    Kana(id: 'kata-i', romaji: 'i', soundClass: SoundClass.seion, script: _kata, hiragana: 'い', katakana: 'イ', orderInClass: 1),
    Kana(id: 'hira-u', romaji: 'u', soundClass: SoundClass.seion, script: _hira, hiragana: 'う', katakana: 'ウ', orderInClass: 2),
    Kana(id: 'kata-u', romaji: 'u', soundClass: SoundClass.seion, script: _kata, hiragana: 'う', katakana: 'ウ', orderInClass: 2),
    Kana(id: 'hira-e', romaji: 'e', soundClass: SoundClass.seion, script: _hira, hiragana: 'え', katakana: 'エ', orderInClass: 3),
    Kana(id: 'kata-e', romaji: 'e', soundClass: SoundClass.seion, script: _kata, hiragana: 'え', katakana: 'エ', orderInClass: 3),
    Kana(id: 'hira-o', romaji: 'o', soundClass: SoundClass.seion, script: _hira, hiragana: 'お', katakana: 'オ', orderInClass: 4),
    Kana(id: 'kata-o', romaji: 'o', soundClass: SoundClass.seion, script: _kata, hiragana: 'お', katakana: 'オ', orderInClass: 4),
    // か行
    Kana(id: 'hira-ka', romaji: 'ka', soundClass: SoundClass.seion, script: _hira, hiragana: 'か', katakana: 'カ', orderInClass: 5),
    Kana(id: 'kata-ka', romaji: 'ka', soundClass: SoundClass.seion, script: _kata, hiragana: 'か', katakana: 'カ', orderInClass: 5),
    Kana(id: 'hira-ki', romaji: 'ki', soundClass: SoundClass.seion, script: _hira, hiragana: 'き', katakana: 'キ', orderInClass: 6),
    Kana(id: 'kata-ki', romaji: 'ki', soundClass: SoundClass.seion, script: _kata, hiragana: 'き', katakana: 'キ', orderInClass: 6),
    Kana(id: 'hira-ku', romaji: 'ku', soundClass: SoundClass.seion, script: _hira, hiragana: 'く', katakana: 'ク', orderInClass: 7),
    Kana(id: 'kata-ku', romaji: 'ku', soundClass: SoundClass.seion, script: _kata, hiragana: 'く', katakana: 'ク', orderInClass: 7),
    Kana(id: 'hira-ke', romaji: 'ke', soundClass: SoundClass.seion, script: _hira, hiragana: 'け', katakana: 'ケ', orderInClass: 8),
    Kana(id: 'kata-ke', romaji: 'ke', soundClass: SoundClass.seion, script: _kata, hiragana: 'け', katakana: 'ケ', orderInClass: 8),
    Kana(id: 'hira-ko', romaji: 'ko', soundClass: SoundClass.seion, script: _hira, hiragana: 'こ', katakana: 'コ', orderInClass: 9),
    Kana(id: 'kata-ko', romaji: 'ko', soundClass: SoundClass.seion, script: _kata, hiragana: 'こ', katakana: 'コ', orderInClass: 9),
    // さ行 — Hepburn: shi
    Kana(id: 'hira-sa', romaji: 'sa', soundClass: SoundClass.seion, script: _hira, hiragana: 'さ', katakana: 'サ', orderInClass: 10),
    Kana(id: 'kata-sa', romaji: 'sa', soundClass: SoundClass.seion, script: _kata, hiragana: 'さ', katakana: 'サ', orderInClass: 10),
    Kana(id: 'hira-shi', romaji: 'shi', soundClass: SoundClass.seion, script: _hira, hiragana: 'し', katakana: 'シ', orderInClass: 11),
    Kana(id: 'kata-shi', romaji: 'shi', soundClass: SoundClass.seion, script: _kata, hiragana: 'し', katakana: 'シ', orderInClass: 11),
    Kana(id: 'hira-su', romaji: 'su', soundClass: SoundClass.seion, script: _hira, hiragana: 'す', katakana: 'ス', orderInClass: 12),
    Kana(id: 'kata-su', romaji: 'su', soundClass: SoundClass.seion, script: _kata, hiragana: 'す', katakana: 'ス', orderInClass: 12),
    Kana(id: 'hira-se', romaji: 'se', soundClass: SoundClass.seion, script: _hira, hiragana: 'せ', katakana: 'セ', orderInClass: 13),
    Kana(id: 'kata-se', romaji: 'se', soundClass: SoundClass.seion, script: _kata, hiragana: 'せ', katakana: 'セ', orderInClass: 13),
    Kana(id: 'hira-so', romaji: 'so', soundClass: SoundClass.seion, script: _hira, hiragana: 'そ', katakana: 'ソ', orderInClass: 14),
    Kana(id: 'kata-so', romaji: 'so', soundClass: SoundClass.seion, script: _kata, hiragana: 'そ', katakana: 'ソ', orderInClass: 14),
    // た行 — Hepburn: chi, tsu
    Kana(id: 'hira-ta', romaji: 'ta', soundClass: SoundClass.seion, script: _hira, hiragana: 'た', katakana: 'タ', orderInClass: 15),
    Kana(id: 'kata-ta', romaji: 'ta', soundClass: SoundClass.seion, script: _kata, hiragana: 'た', katakana: 'タ', orderInClass: 15),
    Kana(id: 'hira-chi', romaji: 'chi', soundClass: SoundClass.seion, script: _hira, hiragana: 'ち', katakana: 'チ', orderInClass: 16),
    Kana(id: 'kata-chi', romaji: 'chi', soundClass: SoundClass.seion, script: _kata, hiragana: 'ち', katakana: 'チ', orderInClass: 16),
    Kana(id: 'hira-tsu', romaji: 'tsu', soundClass: SoundClass.seion, script: _hira, hiragana: 'つ', katakana: 'ツ', orderInClass: 17),
    Kana(id: 'kata-tsu', romaji: 'tsu', soundClass: SoundClass.seion, script: _kata, hiragana: 'つ', katakana: 'ツ', orderInClass: 17),
    Kana(id: 'hira-te', romaji: 'te', soundClass: SoundClass.seion, script: _hira, hiragana: 'て', katakana: 'テ', orderInClass: 18),
    Kana(id: 'kata-te', romaji: 'te', soundClass: SoundClass.seion, script: _kata, hiragana: 'て', katakana: 'テ', orderInClass: 18),
    Kana(id: 'hira-to', romaji: 'to', soundClass: SoundClass.seion, script: _hira, hiragana: 'と', katakana: 'ト', orderInClass: 19),
    Kana(id: 'kata-to', romaji: 'to', soundClass: SoundClass.seion, script: _kata, hiragana: 'と', katakana: 'ト', orderInClass: 19),
    // な行
    Kana(id: 'hira-na', romaji: 'na', soundClass: SoundClass.seion, script: _hira, hiragana: 'な', katakana: 'ナ', orderInClass: 20),
    Kana(id: 'kata-na', romaji: 'na', soundClass: SoundClass.seion, script: _kata, hiragana: 'な', katakana: 'ナ', orderInClass: 20),
    Kana(id: 'hira-ni', romaji: 'ni', soundClass: SoundClass.seion, script: _hira, hiragana: 'に', katakana: 'ニ', orderInClass: 21),
    Kana(id: 'kata-ni', romaji: 'ni', soundClass: SoundClass.seion, script: _kata, hiragana: 'に', katakana: 'ニ', orderInClass: 21),
    Kana(id: 'hira-nu', romaji: 'nu', soundClass: SoundClass.seion, script: _hira, hiragana: 'ぬ', katakana: 'ヌ', orderInClass: 22),
    Kana(id: 'kata-nu', romaji: 'nu', soundClass: SoundClass.seion, script: _kata, hiragana: 'ぬ', katakana: 'ヌ', orderInClass: 22),
    Kana(id: 'hira-ne', romaji: 'ne', soundClass: SoundClass.seion, script: _hira, hiragana: 'ね', katakana: 'ネ', orderInClass: 23),
    Kana(id: 'kata-ne', romaji: 'ne', soundClass: SoundClass.seion, script: _kata, hiragana: 'ね', katakana: 'ネ', orderInClass: 23),
    Kana(id: 'hira-no', romaji: 'no', soundClass: SoundClass.seion, script: _hira, hiragana: 'の', katakana: 'ノ', orderInClass: 24),
    Kana(id: 'kata-no', romaji: 'no', soundClass: SoundClass.seion, script: _kata, hiragana: 'の', katakana: 'ノ', orderInClass: 24),
    // は行 — Hepburn: fu
    Kana(id: 'hira-ha', romaji: 'ha', soundClass: SoundClass.seion, script: _hira, hiragana: 'は', katakana: 'ハ', orderInClass: 25),
    Kana(id: 'kata-ha', romaji: 'ha', soundClass: SoundClass.seion, script: _kata, hiragana: 'は', katakana: 'ハ', orderInClass: 25),
    Kana(id: 'hira-hi', romaji: 'hi', soundClass: SoundClass.seion, script: _hira, hiragana: 'ひ', katakana: 'ヒ', orderInClass: 26),
    Kana(id: 'kata-hi', romaji: 'hi', soundClass: SoundClass.seion, script: _kata, hiragana: 'ひ', katakana: 'ヒ', orderInClass: 26),
    Kana(id: 'hira-fu', romaji: 'fu', soundClass: SoundClass.seion, script: _hira, hiragana: 'ふ', katakana: 'フ', orderInClass: 27),
    Kana(id: 'kata-fu', romaji: 'fu', soundClass: SoundClass.seion, script: _kata, hiragana: 'ふ', katakana: 'フ', orderInClass: 27),
    Kana(id: 'hira-he', romaji: 'he', soundClass: SoundClass.seion, script: _hira, hiragana: 'へ', katakana: 'ヘ', orderInClass: 28),
    Kana(id: 'kata-he', romaji: 'he', soundClass: SoundClass.seion, script: _kata, hiragana: 'へ', katakana: 'ヘ', orderInClass: 28),
    Kana(id: 'hira-ho', romaji: 'ho', soundClass: SoundClass.seion, script: _hira, hiragana: 'ほ', katakana: 'ホ', orderInClass: 29),
    Kana(id: 'kata-ho', romaji: 'ho', soundClass: SoundClass.seion, script: _kata, hiragana: 'ほ', katakana: 'ホ', orderInClass: 29),
    // ま行
    Kana(id: 'hira-ma', romaji: 'ma', soundClass: SoundClass.seion, script: _hira, hiragana: 'ま', katakana: 'マ', orderInClass: 30),
    Kana(id: 'kata-ma', romaji: 'ma', soundClass: SoundClass.seion, script: _kata, hiragana: 'ま', katakana: 'マ', orderInClass: 30),
    Kana(id: 'hira-mi', romaji: 'mi', soundClass: SoundClass.seion, script: _hira, hiragana: 'み', katakana: 'ミ', orderInClass: 31),
    Kana(id: 'kata-mi', romaji: 'mi', soundClass: SoundClass.seion, script: _kata, hiragana: 'み', katakana: 'ミ', orderInClass: 31),
    Kana(id: 'hira-mu', romaji: 'mu', soundClass: SoundClass.seion, script: _hira, hiragana: 'む', katakana: 'ム', orderInClass: 32),
    Kana(id: 'kata-mu', romaji: 'mu', soundClass: SoundClass.seion, script: _kata, hiragana: 'む', katakana: 'ム', orderInClass: 32),
    Kana(id: 'hira-me', romaji: 'me', soundClass: SoundClass.seion, script: _hira, hiragana: 'め', katakana: 'メ', orderInClass: 33),
    Kana(id: 'kata-me', romaji: 'me', soundClass: SoundClass.seion, script: _kata, hiragana: 'め', katakana: 'メ', orderInClass: 33),
    Kana(id: 'hira-mo', romaji: 'mo', soundClass: SoundClass.seion, script: _hira, hiragana: 'も', katakana: 'モ', orderInClass: 34),
    Kana(id: 'kata-mo', romaji: 'mo', soundClass: SoundClass.seion, script: _kata, hiragana: 'も', katakana: 'モ', orderInClass: 34),
    // や行 (3 sounds)
    Kana(id: 'hira-ya', romaji: 'ya', soundClass: SoundClass.seion, script: _hira, hiragana: 'や', katakana: 'ヤ', orderInClass: 35),
    Kana(id: 'kata-ya', romaji: 'ya', soundClass: SoundClass.seion, script: _kata, hiragana: 'や', katakana: 'ヤ', orderInClass: 35),
    Kana(id: 'hira-yu', romaji: 'yu', soundClass: SoundClass.seion, script: _hira, hiragana: 'ゆ', katakana: 'ユ', orderInClass: 36),
    Kana(id: 'kata-yu', romaji: 'yu', soundClass: SoundClass.seion, script: _kata, hiragana: 'ゆ', katakana: 'ユ', orderInClass: 36),
    Kana(id: 'hira-yo', romaji: 'yo', soundClass: SoundClass.seion, script: _hira, hiragana: 'よ', katakana: 'ヨ', orderInClass: 37),
    Kana(id: 'kata-yo', romaji: 'yo', soundClass: SoundClass.seion, script: _kata, hiragana: 'よ', katakana: 'ヨ', orderInClass: 37),
    // ら行
    Kana(id: 'hira-ra', romaji: 'ra', soundClass: SoundClass.seion, script: _hira, hiragana: 'ら', katakana: 'ラ', orderInClass: 38),
    Kana(id: 'kata-ra', romaji: 'ra', soundClass: SoundClass.seion, script: _kata, hiragana: 'ら', katakana: 'ラ', orderInClass: 38),
    Kana(id: 'hira-ri', romaji: 'ri', soundClass: SoundClass.seion, script: _hira, hiragana: 'り', katakana: 'リ', orderInClass: 39),
    Kana(id: 'kata-ri', romaji: 'ri', soundClass: SoundClass.seion, script: _kata, hiragana: 'り', katakana: 'リ', orderInClass: 39),
    Kana(id: 'hira-ru', romaji: 'ru', soundClass: SoundClass.seion, script: _hira, hiragana: 'る', katakana: 'ル', orderInClass: 40),
    Kana(id: 'kata-ru', romaji: 'ru', soundClass: SoundClass.seion, script: _kata, hiragana: 'る', katakana: 'ル', orderInClass: 40),
    Kana(id: 'hira-re', romaji: 're', soundClass: SoundClass.seion, script: _hira, hiragana: 'れ', katakana: 'レ', orderInClass: 41),
    Kana(id: 'kata-re', romaji: 're', soundClass: SoundClass.seion, script: _kata, hiragana: 'れ', katakana: 'レ', orderInClass: 41),
    Kana(id: 'hira-ro', romaji: 'ro', soundClass: SoundClass.seion, script: _hira, hiragana: 'ろ', katakana: 'ロ', orderInClass: 42),
    Kana(id: 'kata-ro', romaji: 'ro', soundClass: SoundClass.seion, script: _kata, hiragana: 'ろ', katakana: 'ロ', orderInClass: 42),
    // わ行 — わ, を, ん (3 sounds)
    Kana(id: 'hira-wa', romaji: 'wa', soundClass: SoundClass.seion, script: _hira, hiragana: 'わ', katakana: 'ワ', orderInClass: 43),
    Kana(id: 'kata-wa', romaji: 'wa', soundClass: SoundClass.seion, script: _kata, hiragana: 'わ', katakana: 'ワ', orderInClass: 43),
    Kana(id: 'hira-wo', romaji: 'wo', soundClass: SoundClass.seion, script: _hira, hiragana: 'を', katakana: 'ヲ', orderInClass: 44),
    Kana(id: 'kata-wo', romaji: 'wo', soundClass: SoundClass.seion, script: _kata, hiragana: 'を', katakana: 'ヲ', orderInClass: 44),
    Kana(id: 'hira-n', romaji: 'n', soundClass: SoundClass.seion, script: _hira, hiragana: 'ん', katakana: 'ン', orderInClass: 45),
    Kana(id: 'kata-n', romaji: 'n', soundClass: SoundClass.seion, script: _kata, hiragana: 'ん', katakana: 'ン', orderInClass: 45),
  ];

  // Dakuten — 20 sounds (が/ざ/だ/ば rows × 5). Hepburn: ji (じ/ぢ share romaji, distinct id), zu (ず/づ share romaji, distinct id).
  static const _dakuten = <Kana>[
    // が行
    Kana(id: 'hira-ga', romaji: 'ga', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'が', katakana: 'ガ', orderInClass: 0),
    Kana(id: 'kata-ga', romaji: 'ga', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'が', katakana: 'ガ', orderInClass: 0),
    Kana(id: 'hira-gi', romaji: 'gi', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ぎ', katakana: 'ギ', orderInClass: 1),
    Kana(id: 'kata-gi', romaji: 'gi', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ぎ', katakana: 'ギ', orderInClass: 1),
    Kana(id: 'hira-gu', romaji: 'gu', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ぐ', katakana: 'グ', orderInClass: 2),
    Kana(id: 'kata-gu', romaji: 'gu', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ぐ', katakana: 'グ', orderInClass: 2),
    Kana(id: 'hira-ge', romaji: 'ge', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'げ', katakana: 'ゲ', orderInClass: 3),
    Kana(id: 'kata-ge', romaji: 'ge', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'げ', katakana: 'ゲ', orderInClass: 3),
    Kana(id: 'hira-go', romaji: 'go', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ご', katakana: 'ゴ', orderInClass: 4),
    Kana(id: 'kata-go', romaji: 'go', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ご', katakana: 'ゴ', orderInClass: 4),
    // ざ行 — Hepburn: ji for じ
    Kana(id: 'hira-za', romaji: 'za', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ざ', katakana: 'ザ', orderInClass: 5),
    Kana(id: 'kata-za', romaji: 'za', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ざ', katakana: 'ザ', orderInClass: 5),
    Kana(id: 'hira-ji', romaji: 'ji', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'じ', katakana: 'ジ', orderInClass: 6),
    Kana(id: 'kata-ji', romaji: 'ji', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'じ', katakana: 'ジ', orderInClass: 6),
    Kana(id: 'hira-zu', romaji: 'zu', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ず', katakana: 'ズ', orderInClass: 7),
    Kana(id: 'kata-zu', romaji: 'zu', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ず', katakana: 'ズ', orderInClass: 7),
    Kana(id: 'hira-ze', romaji: 'ze', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ぜ', katakana: 'ゼ', orderInClass: 8),
    Kana(id: 'kata-ze', romaji: 'ze', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ぜ', katakana: 'ゼ', orderInClass: 8),
    Kana(id: 'hira-zo', romaji: 'zo', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ぞ', katakana: 'ゾ', orderInClass: 9),
    Kana(id: 'kata-zo', romaji: 'zo', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ぞ', katakana: 'ゾ', orderInClass: 9),
    // だ行 — Hepburn: ji (ぢ duplicate of じ), zu (づ duplicate of ず)
    Kana(id: 'hira-da', romaji: 'da', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'だ', katakana: 'ダ', orderInClass: 10),
    Kana(id: 'kata-da', romaji: 'da', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'だ', katakana: 'ダ', orderInClass: 10),
    Kana(id: 'hira-di', romaji: 'ji', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ぢ', katakana: 'ヂ', orderInClass: 11),
    Kana(id: 'kata-di', romaji: 'ji', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ぢ', katakana: 'ヂ', orderInClass: 11),
    Kana(id: 'hira-du', romaji: 'zu', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'づ', katakana: 'ヅ', orderInClass: 12),
    Kana(id: 'kata-du', romaji: 'zu', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'づ', katakana: 'ヅ', orderInClass: 12),
    Kana(id: 'hira-de', romaji: 'de', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'で', katakana: 'デ', orderInClass: 13),
    Kana(id: 'kata-de', romaji: 'de', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'で', katakana: 'デ', orderInClass: 13),
    Kana(id: 'hira-do', romaji: 'do', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ど', katakana: 'ド', orderInClass: 14),
    Kana(id: 'kata-do', romaji: 'do', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ど', katakana: 'ド', orderInClass: 14),
    // ば行
    Kana(id: 'hira-ba', romaji: 'ba', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ば', katakana: 'バ', orderInClass: 15),
    Kana(id: 'kata-ba', romaji: 'ba', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ば', katakana: 'バ', orderInClass: 15),
    Kana(id: 'hira-bi', romaji: 'bi', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'び', katakana: 'ビ', orderInClass: 16),
    Kana(id: 'kata-bi', romaji: 'bi', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'び', katakana: 'ビ', orderInClass: 16),
    Kana(id: 'hira-bu', romaji: 'bu', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ぶ', katakana: 'ブ', orderInClass: 17),
    Kana(id: 'kata-bu', romaji: 'bu', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ぶ', katakana: 'ブ', orderInClass: 17),
    Kana(id: 'hira-be', romaji: 'be', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'べ', katakana: 'ベ', orderInClass: 18),
    Kana(id: 'kata-be', romaji: 'be', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'べ', katakana: 'ベ', orderInClass: 18),
    Kana(id: 'hira-bo', romaji: 'bo', soundClass: SoundClass.dakuten, script: _hira, hiragana: 'ぼ', katakana: 'ボ', orderInClass: 19),
    Kana(id: 'kata-bo', romaji: 'bo', soundClass: SoundClass.dakuten, script: _kata, hiragana: 'ぼ', katakana: 'ボ', orderInClass: 19),
  ];

  // Handakuten — ぱ行 5 sounds.
  static const _handakuten = <Kana>[
    Kana(id: 'hira-pa', romaji: 'pa', soundClass: SoundClass.handakuten, script: _hira, hiragana: 'ぱ', katakana: 'パ', orderInClass: 0),
    Kana(id: 'kata-pa', romaji: 'pa', soundClass: SoundClass.handakuten, script: _kata, hiragana: 'ぱ', katakana: 'パ', orderInClass: 0),
    Kana(id: 'hira-pi', romaji: 'pi', soundClass: SoundClass.handakuten, script: _hira, hiragana: 'ぴ', katakana: 'ピ', orderInClass: 1),
    Kana(id: 'kata-pi', romaji: 'pi', soundClass: SoundClass.handakuten, script: _kata, hiragana: 'ぴ', katakana: 'ピ', orderInClass: 1),
    Kana(id: 'hira-pu', romaji: 'pu', soundClass: SoundClass.handakuten, script: _hira, hiragana: 'ぷ', katakana: 'プ', orderInClass: 2),
    Kana(id: 'kata-pu', romaji: 'pu', soundClass: SoundClass.handakuten, script: _kata, hiragana: 'ぷ', katakana: 'プ', orderInClass: 2),
    Kana(id: 'hira-pe', romaji: 'pe', soundClass: SoundClass.handakuten, script: _hira, hiragana: 'ぺ', katakana: 'ペ', orderInClass: 3),
    Kana(id: 'kata-pe', romaji: 'pe', soundClass: SoundClass.handakuten, script: _kata, hiragana: 'ぺ', katakana: 'ペ', orderInClass: 3),
    Kana(id: 'hira-po', romaji: 'po', soundClass: SoundClass.handakuten, script: _hira, hiragana: 'ぽ', katakana: 'ポ', orderInClass: 4),
    Kana(id: 'kata-po', romaji: 'po', soundClass: SoundClass.handakuten, script: _kata, hiragana: 'ぽ', katakana: 'ポ', orderInClass: 4),
  ];

  // Yōon — 37 sounds. Practical Duolingo subset: 21 clear + 12 voiced/semi-voiced + 4 foreign-loan (ふぁふぃふぇふぉ).
  // Hepburn throughout: sha/shu/sho, cha/chu/cho, ja/ju/jo, etc.
  static const _yoon = <Kana>[
    // Clear yōon — k row
    Kana(id: 'hira-kya', romaji: 'kya', soundClass: SoundClass.yoon, script: _hira, hiragana: 'きゃ', katakana: 'キャ', orderInClass: 0),
    Kana(id: 'kata-kya', romaji: 'kya', soundClass: SoundClass.yoon, script: _kata, hiragana: 'きゃ', katakana: 'キャ', orderInClass: 0),
    Kana(id: 'hira-kyu', romaji: 'kyu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'きゅ', katakana: 'キュ', orderInClass: 1),
    Kana(id: 'kata-kyu', romaji: 'kyu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'きゅ', katakana: 'キュ', orderInClass: 1),
    Kana(id: 'hira-kyo', romaji: 'kyo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'きょ', katakana: 'キョ', orderInClass: 2),
    Kana(id: 'kata-kyo', romaji: 'kyo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'きょ', katakana: 'キョ', orderInClass: 2),
    // s row — sha/shu/sho
    Kana(id: 'hira-sha', romaji: 'sha', soundClass: SoundClass.yoon, script: _hira, hiragana: 'しゃ', katakana: 'シャ', orderInClass: 3),
    Kana(id: 'kata-sha', romaji: 'sha', soundClass: SoundClass.yoon, script: _kata, hiragana: 'しゃ', katakana: 'シャ', orderInClass: 3),
    Kana(id: 'hira-shu', romaji: 'shu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'しゅ', katakana: 'シュ', orderInClass: 4),
    Kana(id: 'kata-shu', romaji: 'shu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'しゅ', katakana: 'シュ', orderInClass: 4),
    Kana(id: 'hira-sho', romaji: 'sho', soundClass: SoundClass.yoon, script: _hira, hiragana: 'しょ', katakana: 'ショ', orderInClass: 5),
    Kana(id: 'kata-sho', romaji: 'sho', soundClass: SoundClass.yoon, script: _kata, hiragana: 'しょ', katakana: 'ショ', orderInClass: 5),
    // t row — cha/chu/cho
    Kana(id: 'hira-cha', romaji: 'cha', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ちゃ', katakana: 'チャ', orderInClass: 6),
    Kana(id: 'kata-cha', romaji: 'cha', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ちゃ', katakana: 'チャ', orderInClass: 6),
    Kana(id: 'hira-chu', romaji: 'chu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ちゅ', katakana: 'チュ', orderInClass: 7),
    Kana(id: 'kata-chu', romaji: 'chu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ちゅ', katakana: 'チュ', orderInClass: 7),
    Kana(id: 'hira-cho', romaji: 'cho', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ちょ', katakana: 'チョ', orderInClass: 8),
    Kana(id: 'kata-cho', romaji: 'cho', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ちょ', katakana: 'チョ', orderInClass: 8),
    // n row
    Kana(id: 'hira-nya', romaji: 'nya', soundClass: SoundClass.yoon, script: _hira, hiragana: 'にゃ', katakana: 'ニャ', orderInClass: 9),
    Kana(id: 'kata-nya', romaji: 'nya', soundClass: SoundClass.yoon, script: _kata, hiragana: 'にゃ', katakana: 'ニャ', orderInClass: 9),
    Kana(id: 'hira-nyu', romaji: 'nyu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'にゅ', katakana: 'ニュ', orderInClass: 10),
    Kana(id: 'kata-nyu', romaji: 'nyu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'にゅ', katakana: 'ニュ', orderInClass: 10),
    Kana(id: 'hira-nyo', romaji: 'nyo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'にょ', katakana: 'ニョ', orderInClass: 11),
    Kana(id: 'kata-nyo', romaji: 'nyo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'にょ', katakana: 'ニョ', orderInClass: 11),
    // h row — hya/hyu/hyo
    Kana(id: 'hira-hya', romaji: 'hya', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ひゃ', katakana: 'ヒャ', orderInClass: 12),
    Kana(id: 'kata-hya', romaji: 'hya', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ひゃ', katakana: 'ヒャ', orderInClass: 12),
    Kana(id: 'hira-hyu', romaji: 'hyu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ひゅ', katakana: 'ヒュ', orderInClass: 13),
    Kana(id: 'kata-hyu', romaji: 'hyu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ひゅ', katakana: 'ヒュ', orderInClass: 13),
    Kana(id: 'hira-hyo', romaji: 'hyo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ひょ', katakana: 'ヒョ', orderInClass: 14),
    Kana(id: 'kata-hyo', romaji: 'hyo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ひょ', katakana: 'ヒョ', orderInClass: 14),
    // m row
    Kana(id: 'hira-mya', romaji: 'mya', soundClass: SoundClass.yoon, script: _hira, hiragana: 'みゃ', katakana: 'ミャ', orderInClass: 15),
    Kana(id: 'kata-mya', romaji: 'mya', soundClass: SoundClass.yoon, script: _kata, hiragana: 'みゃ', katakana: 'ミャ', orderInClass: 15),
    Kana(id: 'hira-myu', romaji: 'myu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'みゅ', katakana: 'ミュ', orderInClass: 16),
    Kana(id: 'kata-myu', romaji: 'myu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'みゅ', katakana: 'ミュ', orderInClass: 16),
    Kana(id: 'hira-myo', romaji: 'myo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'みょ', katakana: 'ミョ', orderInClass: 17),
    Kana(id: 'kata-myo', romaji: 'myo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'みょ', katakana: 'ミョ', orderInClass: 17),
    // r row
    Kana(id: 'hira-rya', romaji: 'rya', soundClass: SoundClass.yoon, script: _hira, hiragana: 'りゃ', katakana: 'リャ', orderInClass: 18),
    Kana(id: 'kata-rya', romaji: 'rya', soundClass: SoundClass.yoon, script: _kata, hiragana: 'りゃ', katakana: 'リャ', orderInClass: 18),
    Kana(id: 'hira-ryu', romaji: 'ryu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'りゅ', katakana: 'リュ', orderInClass: 19),
    Kana(id: 'kata-ryu', romaji: 'ryu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'りゅ', katakana: 'リュ', orderInClass: 19),
    Kana(id: 'hira-ryo', romaji: 'ryo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'りょ', katakana: 'リョ', orderInClass: 20),
    Kana(id: 'kata-ryo', romaji: 'ryo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'りょ', katakana: 'リョ', orderInClass: 20),
    // Voiced yōon — g row
    Kana(id: 'hira-gya', romaji: 'gya', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ぎゃ', katakana: 'ギャ', orderInClass: 21),
    Kana(id: 'kata-gya', romaji: 'gya', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ぎゃ', katakana: 'ギャ', orderInClass: 21),
    Kana(id: 'hira-gyu', romaji: 'gyu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ぎゅ', katakana: 'ギュ', orderInClass: 22),
    Kana(id: 'kata-gyu', romaji: 'gyu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ぎゅ', katakana: 'ギュ', orderInClass: 22),
    Kana(id: 'hira-gyo', romaji: 'gyo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ぎょ', katakana: 'ギョ', orderInClass: 23),
    Kana(id: 'kata-gyo', romaji: 'gyo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ぎょ', katakana: 'ギョ', orderInClass: 23),
    // Voiced yōon — z row (ja/ju/jo from じ)
    Kana(id: 'hira-ja', romaji: 'ja', soundClass: SoundClass.yoon, script: _hira, hiragana: 'じゃ', katakana: 'ジャ', orderInClass: 24),
    Kana(id: 'kata-ja', romaji: 'ja', soundClass: SoundClass.yoon, script: _kata, hiragana: 'じゃ', katakana: 'ジャ', orderInClass: 24),
    Kana(id: 'hira-ju', romaji: 'ju', soundClass: SoundClass.yoon, script: _hira, hiragana: 'じゅ', katakana: 'ジュ', orderInClass: 25),
    Kana(id: 'kata-ju', romaji: 'ju', soundClass: SoundClass.yoon, script: _kata, hiragana: 'じゅ', katakana: 'ジュ', orderInClass: 25),
    Kana(id: 'hira-jo', romaji: 'jo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'じょ', katakana: 'ジョ', orderInClass: 26),
    Kana(id: 'kata-jo', romaji: 'jo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'じょ', katakana: 'ジョ', orderInClass: 26),
    // Voiced yōon — b row
    Kana(id: 'hira-bya', romaji: 'bya', soundClass: SoundClass.yoon, script: _hira, hiragana: 'びゃ', katakana: 'ビャ', orderInClass: 27),
    Kana(id: 'kata-bya', romaji: 'bya', soundClass: SoundClass.yoon, script: _kata, hiragana: 'びゃ', katakana: 'ビャ', orderInClass: 27),
    Kana(id: 'hira-byu', romaji: 'byu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'びゅ', katakana: 'ビュ', orderInClass: 28),
    Kana(id: 'kata-byu', romaji: 'byu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'びゅ', katakana: 'ビュ', orderInClass: 28),
    Kana(id: 'hira-byo', romaji: 'byo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'びょ', katakana: 'ビョ', orderInClass: 29),
    Kana(id: 'kata-byo', romaji: 'byo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'びょ', katakana: 'ビョ', orderInClass: 29),
    // Semi-voiced yōon — p row
    Kana(id: 'hira-pya', romaji: 'pya', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ぴゃ', katakana: 'ピャ', orderInClass: 30),
    Kana(id: 'kata-pya', romaji: 'pya', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ぴゃ', katakana: 'ピャ', orderInClass: 30),
    Kana(id: 'hira-pyu', romaji: 'pyu', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ぴゅ', katakana: 'ピュ', orderInClass: 31),
    Kana(id: 'kata-pyu', romaji: 'pyu', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ぴゅ', katakana: 'ピュ', orderInClass: 31),
    Kana(id: 'hira-pyo', romaji: 'pyo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ぴょ', katakana: 'ピョ', orderInClass: 32),
    Kana(id: 'kata-pyo', romaji: 'pyo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ぴょ', katakana: 'ピョ', orderInClass: 32),
    // Foreign-loan yōon — ふぁふぃふぇふぉ (Duolingo practical subset; ふゅ excluded as rare)
    Kana(id: 'hira-fa', romaji: 'fa', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ふぁ', katakana: 'ファ', orderInClass: 33),
    Kana(id: 'kata-fa', romaji: 'fa', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ふぁ', katakana: 'ファ', orderInClass: 33),
    Kana(id: 'hira-fi', romaji: 'fi', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ふぃ', katakana: 'フィ', orderInClass: 34),
    Kana(id: 'kata-fi', romaji: 'fi', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ふぃ', katakana: 'フィ', orderInClass: 34),
    Kana(id: 'hira-fe', romaji: 'fe', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ふぇ', katakana: 'フェ', orderInClass: 35),
    Kana(id: 'kata-fe', romaji: 'fe', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ふぇ', katakana: 'フェ', orderInClass: 35),
    Kana(id: 'hira-fo', romaji: 'fo', soundClass: SoundClass.yoon, script: _hira, hiragana: 'ふぉ', katakana: 'フォ', orderInClass: 36),
    Kana(id: 'kata-fo', romaji: 'fo', soundClass: SoundClass.yoon, script: _kata, hiragana: 'ふぉ', katakana: 'フォ', orderInClass: 36),
  ];

  // Sokuon — っ/ッ. The gemination marker. Taught after the seion as a
  // phonetic rule, not as a standalone syllable.
  static const _sokuon = <Kana>[
    Kana(id: 'hira-tsu-small', romaji: 'small-tsu', soundClass: SoundClass.sokuon, script: _hira, hiragana: 'っ', katakana: 'ッ', orderInClass: 0),
    Kana(id: 'kata-tsu-small', romaji: 'small-tsu', soundClass: SoundClass.sokuon, script: _kata, hiragana: 'っ', katakana: 'ッ', orderInClass: 0),
  ];

  // Chōonpu — ー. Long-vowel marker, mostly used with katakana loanwords.
  static const _choonpu = <Kana>[
    Kana(id: 'hira-choonpu', romaji: 'long-vowel', soundClass: SoundClass.choonpu, script: _hira, hiragana: 'ー', katakana: 'ー', orderInClass: 0),
    Kana(id: 'kata-choonpu', romaji: 'long-vowel', soundClass: SoundClass.choonpu, script: _kata, hiragana: 'ー', katakana: 'ー', orderInClass: 0),
  ];

  static final List<Kana> all = List<Kana>.unmodifiable([
    ..._seion,
    ..._dakuten,
    ..._handakuten,
    ..._yoon,
    ..._sokuon,
    ..._choonpu,
  ]);

  static final Map<String, Kana> _byId = {
    for (final k in all) k.id: k,
  };

  /// Lookup by id. Returns null for unknown ids.
  static Kana? byId(String id) => _byId[id];

  /// Lookup by romaji and script. For romaji values that map to two kana
  /// (e.g. 'ji' → じ/ぢ), this returns the first match by class order
  /// (dakuten row order). Use [byScript] when both are needed.
  static Kana? byRomaji(String romaji, Script script) {
    for (final k in all) {
      if (k.romaji == romaji && k.script == script) return k;
    }
    return null;
  }

  /// All kana of [script] within [soundClass], in stable order.
  static List<Kana> byClass(SoundClass soundClass, Script script) {
    return [
      for (final k in all)
        if (k.soundClass == soundClass && k.script == script) k,
    ];
  }

  /// The hiragana counterpart for a katakana kana, or vice versa.
  /// Returns null for kana that exist only in one script (none in this
  /// registry — every entry has a counterpart).
  static Kana? counterpart(Kana kana) => byId(kana.counterpartId());

  /// Counts per sound class per script — useful for Kana chart layout.
  static int count(SoundClass soundClass, Script script) =>
      byClass(soundClass, script).length;
}
