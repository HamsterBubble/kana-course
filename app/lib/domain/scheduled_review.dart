/// Persisted Scheduled-review state for one Kana. See CONTEXT.md
/// "Scheduled review".
///
/// Lifecycle: a Kana enters Scheduled review the moment its Lesson passes
/// Check (it becomes Mastered). It then moves up Leitner boxes on each
/// correct recall and resets to box 0 on a wrong recall — but its
/// *Mastered* status never reverts (ADR-0004, Q22).
class KanaReviewItem {
  final String kanaId;

  /// Leitner box level. 0 = newest/reset; intervals defined by
  /// [KanaReviewScheduler.intervals].
  final int boxLevel;

  /// Wall-clock time when this item becomes due again.
  final DateTime nextDueAt;

  /// Total correct recalls (for stats / display).
  final int correctCount;

  /// Total wrong recalls (for stats / display).
  final int wrongCount;

  const KanaReviewItem({
    required this.kanaId,
    required this.boxLevel,
    required this.nextDueAt,
    this.correctCount = 0,
    this.wrongCount = 0,
  });

  KanaReviewItem copyWith({
    int? boxLevel,
    DateTime? nextDueAt,
    int? correctCount,
    int? wrongCount,
  }) =>
      KanaReviewItem(
        kanaId: kanaId,
        boxLevel: boxLevel ?? this.boxLevel,
        nextDueAt: nextDueAt ?? this.nextDueAt,
        correctCount: correctCount ?? this.correctCount,
        wrongCount: wrongCount ?? this.wrongCount,
      );

  bool isDueAt(DateTime now) => !nextDueAt.isAfter(now);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KanaReviewItem &&
          kanaId == other.kanaId &&
          boxLevel == other.boxLevel &&
          nextDueAt == other.nextDueAt &&
          correctCount == other.correctCount &&
          wrongCount == other.wrongCount;

  @override
  int get hashCode =>
      Object.hash(kanaId, boxLevel, nextDueAt, correctCount, wrongCount);
}

/// Leitner-style scheduling for per-kana review. Pure Dart — testable
/// without Flutter. See CONTEXT.md "Scheduled review" and ADR-0004.
class KanaReviewScheduler {
  const KanaReviewScheduler();

  /// Intervals after a correct recall at each box level. Index 0 is the
  /// initial state right after Mastery; each correct answer advances to
  /// the next interval. The last entry is the "graduated" cadence.
  static const intervals = <Duration>[
    Duration(hours: 4),
    Duration(days: 1),
    Duration(days: 2),
    Duration(days: 4),
    Duration(days: 7),
    Duration(days: 14),
    Duration(days: 30),
  ];

  /// Maximum box level — items at this level stay here on further correct
  /// recalls.
  static int get maxBoxLevel => intervals.length - 1;

  /// Creates a fresh review item for [kanaId], due immediately, at box 0.
  /// Called when a Kana transitions to Mastered.
  KanaReviewItem seed({required String kanaId, required DateTime now}) =>
      KanaReviewItem(
        kanaId: kanaId,
        boxLevel: 0,
        nextDueAt: now,
      );

  /// All items due at or before [now], in stable insertion-iteration
  /// order (callers typically sort further by priority).
  List<KanaReviewItem> dueItems({
    required Iterable<KanaReviewItem> items,
    required DateTime now,
  }) =>
      [for (final i in items) if (i.isDueAt(now)) i];

  /// Updates an item after a recall attempt. Correct → advance box +
  /// schedule next interval; wrong → reset to box 0 + due immediately.
  KanaReviewItem recordResult({
    required KanaReviewItem item,
    required bool correct,
    required DateTime now,
  }) {
    if (correct) {
      final newBox =
          item.boxLevel >= maxBoxLevel ? maxBoxLevel : item.boxLevel + 1;
      return item.copyWith(
        boxLevel: newBox,
        nextDueAt: now.add(intervals[newBox]),
        correctCount: item.correctCount + 1,
      );
    }
    return item.copyWith(
      boxLevel: 0,
      nextDueAt: now,
      wrongCount: item.wrongCount + 1,
    );
  }
}
