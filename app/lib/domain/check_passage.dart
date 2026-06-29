/// One answered Check question. See CONTEXT.md "Check passage" and
/// "Missed item".
///
/// A question is eventually-correct if the Learner got it right on the
/// first attempt OR retried the missed item until correct. The `correct`
/// flag captures first-attempt correctness; `retriedCorrect` is set when
/// the Learner recovered from a wrong first attempt.
class CheckAnswer {
  final String questionId;
  final bool correct;
  final bool retriedCorrect;

  const CheckAnswer({
    required this.questionId,
    required this.correct,
    this.retriedCorrect = false,
  });

  /// True iff the Learner has resolved this question by the end of the
  /// Check — either first-try or via retry.
  bool get eventuallyCorrect => correct || retriedCorrect;
}

/// Computes whether a Check attempt grants passage. Pure Dart, no Flutter.
///
/// Passage rule (CONTEXT.md "Check passage"): at least 80% correct on the
/// FIRST attempt AND every Missed item retried until correct.
///
/// `passes` returns false in two distinct situations:
/// - First-attempt score below 80% — the Learner must retake the Check.
/// - First-attempt score ≥ 80% but some Missed item still unretried — the
///   Learner must finish retrying those items within the same Check.
class CheckPassage {
  const CheckPassage();

  static const _passageThreshold = 0.80;

  bool passes(List<CheckAnswer> answers) {
    if (answers.isEmpty) return false;
    final firstAttemptCorrect = answers.where((a) => a.correct).length;
    final ratio = firstAttemptCorrect / answers.length;
    if (ratio < _passageThreshold) return false;
    return answers.every((a) => a.eventuallyCorrect);
  }

  /// Convenience: first-attempt correct count, for progress display.
  int firstAttemptCorrect(List<CheckAnswer> answers) =>
      answers.where((a) => a.correct).length;

  /// Convenience: Missed items not yet retried correctly, for the
  /// "must retry these" UI affordance.
  List<String> outstandingMissedIds(List<CheckAnswer> answers) => [
        for (final a in answers)
          if (!a.correct && !a.retriedCorrect) a.questionId,
      ];
}
