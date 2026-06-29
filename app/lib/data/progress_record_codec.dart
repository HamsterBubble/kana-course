import '../domain/kana_progress.dart';
import '../domain/progress_record.dart';
import '../domain/scheduled_review.dart';

/// JSON codec for [ProgressRecord] — used by Hive and Progress transfer.
class ProgressRecordCodec {
  static const version = 2;

  static Map<String, dynamic> toJson(ProgressRecord record) => {
        'version': version,
        'introducedKanaIds': [...record.kana.introducedIds]..sort(),
        'masteredKanaIds': [...record.kana.masteredIds]..sort(),
        'visitedReviewLessonIds': [...record.kana.visitedReviewLessonIds]
          ..sort(),
        'reviewItems': [
          for (final item in record.reviewItems.values) _reviewToJson(item),
        ],
      };

  static ProgressRecord fromJson(Map<String, dynamic> json) {
    final fileVersion = json['version'] as int? ?? 1;
    if (fileVersion != version) {
      throw FormatException('Unsupported progress version: $fileVersion');
    }
    final introducedSet = (json['introducedKanaIds'] as List<dynamic>? ?? [])
        .cast<String>();
    final masteredSet =
        (json['masteredKanaIds'] as List<dynamic>? ?? []).cast<String>();
    final kana = KanaProgress(
      introduced: {...introducedSet, ...masteredSet},
      mastered: masteredSet,
      visitedReviewLessons:
          (json['visitedReviewLessonIds'] as List<dynamic>? ?? [])
              .cast<String>(),
    );
    final reviews = <String, KanaReviewItem>{};
    for (final raw in json['reviewItems'] as List<dynamic>? ?? []) {
      if (raw is! Map) continue;
      final item = _reviewFromJson(Map<String, dynamic>.from(raw));
      reviews[item.kanaId] = item;
    }
    return ProgressRecord(kanaProgress: kana, reviewItems: reviews);
  }

  static Map<String, dynamic> _reviewToJson(KanaReviewItem item) => {
        'kanaId': item.kanaId,
        'boxLevel': item.boxLevel,
        'nextDueAt': item.nextDueAt.toUtc().toIso8601String(),
        'correctCount': item.correctCount,
        'wrongCount': item.wrongCount,
      };

  static KanaReviewItem _reviewFromJson(Map<String, dynamic> json) =>
      KanaReviewItem(
        kanaId: json['kanaId'] as String,
        boxLevel: json['boxLevel'] as int? ?? 0,
        nextDueAt: DateTime.parse(json['nextDueAt'] as String),
        correctCount: json['correctCount'] as int? ?? 0,
        wrongCount: json['wrongCount'] as int? ?? 0,
      );
}
