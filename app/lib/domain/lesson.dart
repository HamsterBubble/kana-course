/// One Lesson on the Learning path. See CONTEXT.md "Lesson".
///
/// Sealed so the Progress gate can branch on kind without runtime type
/// strings: a KanaLesson's gate is "prior lesson passed + cross-script
/// prerequisites Mastered"; a ReviewLesson's gate is simply "prior lesson
/// passed".
sealed class Lesson {
  final String id;
  final int order;
  final String title;

  const Lesson({
    required this.id,
    required this.order,
    required this.title,
  });

  /// Kana ids this Lesson will introduce to the Learner. Empty for
  /// ReviewLessons; non-empty for KanaLessons. The Progress gate uses this
  /// to compute cross-script prerequisites and Check passage uses it to
  /// mark the batch Mastered.
  List<String> get introducedKanaIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Lesson && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Lesson($id, order=$order, $title)';
}

/// A Lesson that introduces a batch of 4–7 new Kana. See CONTEXT.md
/// "Lesson batch". The Explanation is hand-authored (carried elsewhere);
/// this type only carries the kana batch that the rest of the system
/// reasons about.
final class KanaLesson extends Lesson {
  @override
  final List<String> introducedKanaIds;

  /// Kana ids that must already be Mastered before this Lesson unlocks.
  /// Empty for early hiragana Lessons; populated for katakana Lessons
  /// (cross-script rule — see CONTEXT.md "Kata after hira") and for any
  /// Lesson that composes yōon from already-taught base kana.
  final List<String> prerequisiteMasteredIds;

  const KanaLesson({
    required super.id,
    required super.order,
    required super.title,
    required this.introducedKanaIds,
    this.prerequisiteMasteredIds = const [],
  });
}

/// A Lesson that consolidates kana from several prior Lessons without
/// introducing any new material. See CONTEXT.md "Review Lesson".
final class ReviewLesson extends Lesson {
  @override
  List<String> get introducedKanaIds => const [];

  const ReviewLesson({
    required super.id,
    required super.order,
    required super.title,
  });
}
