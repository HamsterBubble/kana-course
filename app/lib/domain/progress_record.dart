import 'kana_progress.dart';
import 'scheduled_review.dart';

/// All persisted Learner state. See CONTEXT.md "Progress record".
class ProgressRecord {
  final KanaProgress kanaProgress;
  final Map<String, KanaReviewItem> reviewItems;

  const ProgressRecord({
    required this.kanaProgress,
    this.reviewItems = const {},
  });

  factory ProgressRecord.empty() => ProgressRecord(
        kanaProgress: KanaProgress.empty(),
      );

  KanaProgress get kana => kanaProgress;

  Map<String, KanaReviewItem> get reviews =>
      Map<String, KanaReviewItem>.unmodifiable(reviewItems);

  KanaReviewItem? reviewItem(String kanaId) => reviewItems[kanaId];

  ProgressRecord copyWith({
    KanaProgress? kanaProgress,
    Map<String, KanaReviewItem>? reviewItems,
  }) =>
      ProgressRecord(
        kanaProgress: kanaProgress ?? this.kanaProgress,
        reviewItems: reviewItems ?? this.reviewItems,
      );

  ProgressRecord updateKana(KanaProgress next) =>
      copyWith(kanaProgress: next);

  ProgressRecord upsertReview(KanaReviewItem item) =>
      copyWith(reviewItems: {...reviewItems, item.kanaId: item});
}
