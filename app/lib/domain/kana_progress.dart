/// Lifecycle of a single Kana from the Learner's perspective.
///
/// notIntroduced → introduced → mastered. Monotonic — see ADR-0004 and
/// CONTEXT.md "Introduced kana" / "Mastered kana". Mastered never reverts;
/// only the per-kana Scheduled review box level moves up or down.
enum KanaLifeCycle { notIntroduced, introduced, mastered }

/// All persisted state about which kana the Learner has reached. See
/// ADR-0004 — this replaces the legacy `completedLessonIds` model for
/// KanaLessons. ReviewLessons introduce no kana, so their "completion" is
/// tracked separately as a visited-ids set.
///
/// Invariants maintained by every mutator:
/// - Mastered ⊆ Introduced always.
/// - Both sets only ever grow (monotonic forward, Q22).
/// - visitedReviewLessonIds only ever grows.
/// - Idempotent: re-marking an already-introduced/mastered/visited id
///   returns an equal instance and changes nothing.
class KanaProgress {
  final Set<String> _introduced;
  final Set<String> _mastered;
  final Set<String> _visitedReviewLessons;

  const KanaProgress._({
    required Set<String> introduced,
    required Set<String> mastered,
    required Set<String> visitedReviewLessons,
  })  : _introduced = introduced,
        _mastered = mastered,
        _visitedReviewLessons = visitedReviewLessons;

  factory KanaProgress.empty() => const KanaProgress._(
        introduced: {},
        mastered: {},
        visitedReviewLessons: {},
      );

  factory KanaProgress({
    required Iterable<String> introduced,
    required Iterable<String> mastered,
    Iterable<String> visitedReviewLessons = const [],
  }) {
    final i = Set<String>.of(introduced);
    // Mastered ⊆ Introduced invariant: silently promote any orphaned
    // mastered ids into introduced. This guards against corrupt snapshots
    // on deserialization.
    final m = Set<String>.of(mastered)..removeWhere((id) => !i.contains(id));
    return KanaProgress._(
      introduced: i,
      mastered: m,
      visitedReviewLessons: Set<String>.of(visitedReviewLessons),
    );
  }

  Set<String> get introducedIds => Set<String>.unmodifiable(_introduced);
  Set<String> get masteredIds => Set<String>.unmodifiable(_mastered);
  Set<String> get visitedReviewLessonIds =>
      Set<String>.unmodifiable(_visitedReviewLessons);

  bool isIntroduced(String kanaId) => _introduced.contains(kanaId);
  bool isMastered(String kanaId) => _mastered.contains(kanaId);

  KanaLifeCycle lifeCycleOf(String kanaId) {
    if (_mastered.contains(kanaId)) return KanaLifeCycle.mastered;
    if (_introduced.contains(kanaId)) return KanaLifeCycle.introduced;
    return KanaLifeCycle.notIntroduced;
  }

  int get introducedCount => _introduced.length;
  int get masteredCount => _mastered.length;

  /// Marks [kanaIds] as Introduced. Idempotent; monotonic (already-mastered
  /// kana stay mastered).
  KanaProgress markIntroduced(Iterable<String> kanaIds) {
    if (kanaIds.isEmpty) return this;
    final next = Set<String>.of(_introduced)..addAll(kanaIds);
    if (next.length == _introduced.length) return this;
    return KanaProgress._(
      introduced: next,
      mastered: _mastered,
      visitedReviewLessons: _visitedReviewLessons,
    );
  }

  /// Marks [kanaIds] as Mastered. Implies Introduced. Idempotent. Used on
  /// Check passage — see CONTEXT.md "Mastered kana".
  KanaProgress markMastered(Iterable<String> kanaIds) {
    if (kanaIds.isEmpty) return this;
    final newIntroduced = Set<String>.of(_introduced)..addAll(kanaIds);
    final newMastered = Set<String>.of(_mastered)..addAll(kanaIds);
    if (newIntroduced.length == _introduced.length &&
        newMastered.length == _mastered.length) {
      return this;
    }
    return KanaProgress._(
      introduced: newIntroduced,
      mastered: newMastered,
      visitedReviewLessons: _visitedReviewLessons,
    );
  }

  /// Marks [lessonId] as a visited ReviewLesson. ReviewLessons have no
  /// kana batch, so their completion cannot be derived from Mastered —
  /// the Learner must explicitly visit them. See CONTEXT.md "Review
  /// Lesson" (strictly linear path, no skipping).
  KanaProgress markReviewLessonVisited(String lessonId) {
    if (_visitedReviewLessons.contains(lessonId)) return this;
    return KanaProgress._(
      introduced: _introduced,
      mastered: _mastered,
      visitedReviewLessons: {..._visitedReviewLessons, lessonId},
    );
  }

  bool isReviewLessonVisited(String lessonId) =>
      _visitedReviewLessons.contains(lessonId);

  /// Whether every kana in [kanaIds] is Introduced — the Carrier
  /// eligibility predicate (CONTEXT.md "Word" / "Sentence").
  bool allIntroduced(Iterable<String> kanaIds) =>
      kanaIds.every(_introduced.contains);

  /// Whether every kana in [kanaIds] is Mastered — used by Progress gate
  /// cross-script rules (CONTEXT.md: katakana Lessons require the matching
  /// hiragana to be Mastered).
  bool allMastered(Iterable<String> kanaIds) =>
      kanaIds.every(_mastered.contains);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KanaProgress &&
          _setEq(_introduced, other._introduced) &&
          _setEq(_mastered, other._mastered) &&
          _setEq(_visitedReviewLessons, other._visitedReviewLessons);

  @override
  int get hashCode => Object.hash(
        Object.hashAll(_introduced.toList()..sort()),
        Object.hashAll(_mastered.toList()..sort()),
        Object.hashAll(_visitedReviewLessons.toList()..sort()),
      );

  static bool _setEq(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);
}
