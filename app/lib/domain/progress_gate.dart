import 'kana_progress.dart';
import 'learning_path.dart';
import 'lesson.dart';

/// Decides whether a Lesson is reachable given the Learner's [KanaProgress].
/// See CONTEXT.md "Progress gate". Two predicates are ANDed:
///
/// - **Linear precedence**: every kana introduced by the prior Lesson on
///   the path is Mastered.
/// - **Cross-script / composition prerequisites**: for KanaLessons, every
///   id in `prerequisiteMasteredIds` is Mastered. This is what enforces
///   "kata after hira" — a katakana Lesson lists its hiragana counterparts
///   as prerequisites.
///
/// Lesson completion is **derived**, not stored: a Lesson is "passed" when
/// every kana in its `introducedKanaIds` is Mastered (see ADR-0004).
class ProgressGate {
  final LearningPath _path;

  ProgressGate(this._path);

  /// True iff [lessonId] is currently reachable for the Learner.
  bool isUnlocked({required String lessonId, required KanaProgress progress}) {
    final lesson = _path.byId(lessonId);
    if (lesson == null) return false;

    // First lesson has no prior-precedence requirement, but still must
    // satisfy its own composition prerequisites (rare for lesson 1, but
    // possible).
    final prior = _path.lessonBefore(lessonId);
    if (prior != null && !_isPassed(prior, progress)) {
      return false;
    }
    return _prerequisitesSatisfied(lesson, progress);
  }

  /// The first Lesson on the path that is neither passed nor locked, or
  /// null if the Learner has finished the entire path.
  Lesson? nextUnlocked(KanaProgress progress) {
    Lesson? candidate;
    for (final lesson in _path.lessons) {
      if (_isPassed(lesson, progress)) continue;
      if (isUnlocked(lessonId: lesson.id, progress: progress)) {
        candidate = lesson;
      }
      // The first locked OR unlocked unpassed lesson terminates the walk:
      // path is linear, nothing beyond a locked lesson is reachable.
      return candidate;
    }
    return null;
  }

  /// A Lesson is "passed" iff every kana it introduces is Mastered. For
  /// ReviewLessons (which introduce nothing), "passed" means the Learner
  /// has explicitly visited them — see CONTEXT.md "Review Lesson"
  /// (strictly linear path, no skipping). The Learner's visit is recorded
  /// as a separate visited-ids set in KanaProgress.
  bool _isPassed(Lesson lesson, KanaProgress progress) {
    if (lesson.introducedKanaIds.isEmpty) {
      return progress.isReviewLessonVisited(lesson.id);
    }
    return progress.allMastered(lesson.introducedKanaIds);
  }

  bool _prerequisitesSatisfied(Lesson lesson, KanaProgress progress) {
    if (lesson is! KanaLesson) return true;
    return progress.allMastered(lesson.prerequisiteMasteredIds);
  }
}
