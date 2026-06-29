/// What a typing question asks the Learner to produce.
///
/// Each question has a fixed direction — the Learner cannot choose it.
/// It is set by the lesson assembler based on the question's prompt
/// and answer shape:
///
/// - [askRomaji]: the question shows a kana (or a word in kana) and
///   asks for its reading. The Learner types romaji (English letters).
/// - [askKana]: the question gives a reading (or asks "which one is
///   X?") and expects the Learner to produce the kana glyph. The
///   Learner still types ASCII romaji; we synthesize the kana live and
///   submit the kana.
///
/// Both directions use the same ASCII hardware keyboard — no system
/// Japanese IME is required (see [RomajiKanaComposer]).
enum AnswerDirection {
  /// Type the romaji reading of a shown kana/word. Plain ASCII field.
  askRomaji,

  /// Type the kana that matches a given reading. Live romaji→kana
  /// preview is shown; the synthesized kana is submitted.
  askKana,
}
