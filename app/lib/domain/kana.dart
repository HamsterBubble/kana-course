/// Phonetic category of a Kana. See CONTEXT.md "Sound class".
///
/// Ordering is significant — it determines the Learning path's coarse
/// sequencing: seion → dakuten/handakuten → yōon. Sokuon and chōonpu are
/// taught alongside their host kana, not as separate phases.
enum SoundClass {
  /// Clear sounds — the 46 base kana of the gojūon.
  seion,

  /// Voiced sounds (が/ざ/だ/ば rows).
  dakuten,

  /// Semi-voiced sounds (ぱ row).
  handakuten,

  /// Contracted sounds (きゃ/きゅ/きょ etc.).
  yoon,

  /// Gemination marker (っ/ッ). Not a standalone syllable.
  sokuon,

  /// Long-vowel marker (ー). Not a standalone syllable.
  choonpu,
}

/// The writing system a kana entry is rendered in. Each Sound has a hiragana
/// form and a katakana form. The registry stores both as separate [Kana]
/// entries because they are taught and tracked independently — see ADR-0004
/// and the "Kata after hira" Learning path rule (CONTEXT.md).
enum Script { hiragana, katakana }

/// A single kana entry — the atomic unit of learning. See CONTEXT.md "Kana".
///
/// A Kana is one concrete glyph (e.g. hiragana あ) with its Hepburn romaji,
/// its sound class, and the script it belongs to. The same spoken sound has
/// two Kana entries: one hiragana, one katakana. They share `romaji` but
/// differ in `id` and `glyph`.
///
/// `glyph` returns the script-appropriate character; the other script's
/// character is reachable via the registry's cross-script lookup.
class Kana {
  final String id;
  final String romaji;
  final SoundClass soundClass;
  final Script script;
  final String hiragana;
  final String katakana;

  /// Glyph order inside its sound class. Used for stable iteration; the
  /// Learning path's introduction order is a separate concern (see
  /// LearningPath).
  final int orderInClass;

  const Kana({
    required this.id,
    required this.romaji,
    required this.soundClass,
    required this.script,
    required this.hiragana,
    required this.katakana,
    required this.orderInClass,
  });

  /// The character the Learner sees when this Kana is rendered in [script].
  String get glyph => script == Script.hiragana ? hiragana : katakana;

  /// The other script's character — useful for cross-script reference UI.
  String get otherScriptGlyph =>
      script == Script.hiragana ? katakana : hiragana;

  /// Cross-script counterpart id (hira-a ↔ kata-a). Null for sokuon/choonpu
  /// pairs that share a glyph across scripts (っ/ッ differ, so they are
  /// distinct; ー is shared).
  String counterpartId() {
    final prefix = script == Script.hiragana ? 'kata' : 'hira';
    return '$prefix-$romaji';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Kana && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Kana($id: $glyph = $romaji)';
}
