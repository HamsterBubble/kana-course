/// Learner romaji typing normalization and answer matching.
///
/// Design notes:
/// - Japanese kana have several legitimate romanizations: macron form
///   (ō, ū), doubled-vowel form (oo, ou, uu), and Hepburn short form.
///   The corpus stores canonical Hepburn (e.g. "koohii", "gakkou") — the
///   Learner may type any of these. We normalize all of them to a common
///   key.
/// - Apostrophens (o'b), hyphens, and whitespace are stripped.
/// - Case is folded.
///
/// See ADR-0006 — full romaji typing, Hepburn standard.
class RomajiInput {
  const RomajiInput._();

  /// Canonical, comparison-friendly form of [input].
  static String normalize(String input) {
    var s = input.trim().toLowerCase();
    // Macron / circumflex / breve → ASCII doubled vowel.
    s = s
        .replaceAll('ō', 'oo')
        .replaceAll('Ō', 'oo')
        .replaceAll('ū', 'uu')
        .replaceAll('Ū', 'uu')
        .replaceAll('ā', 'aa')
        .replaceAll('Ā', 'aa')
        .replaceAll('ī', 'ii')
        .replaceAll('Ī', 'ii')
        .replaceAll('ē', 'ee')
        .replaceAll('Ē', 'ee')
        .replaceAll('\u016D', 'uu')
        .replaceAll('\u014D', 'oo');
    // ー long-vowel marker treated as no keystroke.
    s = s.replaceAll('ー', '');
    // Strip whitespace, hyphens, apostrophens.
    s = s.replaceAll(RegExp(r"[\s\-'']"), '');
    return s;
  }

  /// True iff [typed] matches [expected] after normalization. Accepts a
  /// single expected form; use [matchesAny] when several spellings are
  /// valid for the same word (e.g. "koohii" / "kohi").
  static bool matches(String typed, String expected) =>
      normalize(typed) == normalize(expected);

  /// True iff [typed] matches any of [accepted] after normalization.
  static bool matchesAny(String typed, Iterable<String> accepted) {
    final t = normalize(typed);
    return accepted.any((a) => normalize(a) == t);
  }
}
