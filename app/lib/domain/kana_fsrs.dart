import 'package:fsrs/fsrs.dart';

import 'kana_row.dart';

/// FSRS wrapper for per-kana scheduling. See CONTEXT.md "Mastery" and ADR-0008.
class KanaFsrs {
  final Scheduler scheduler;

  KanaFsrs({Scheduler? scheduler})
      : scheduler = scheduler ??
            Scheduler(
              desiredRetention: KanaRowCatalog.masteryThreshold,
            );

  static int cardIdFor(String kanaId) => kanaId.hashCode & 0x7fffffff;

  Card newCard(String kanaId, {DateTime? now}) {
    final utc = (now ?? DateTime.now()).toUtc();
    return Card(
      cardId: cardIdFor(kanaId),
      due: utc,
    );
  }

  Card cardFor(String kanaId, Map<String, Card> cards, {DateTime? now}) =>
      cards[kanaId] ?? newCard(kanaId, now: now);

  double retrievability(Card card, {DateTime? now}) {
    if (card.lastReview == null) return 0;
    return scheduler.getCardRetrievability(
      card,
      currentDateTime: (now ?? DateTime.now()).toUtc(),
    );
  }

  int masteryPercent(Card card, {DateTime? now}) =>
      (retrievability(card, now: now) * 100).round();

  bool isDue(Card card, {DateTime? now}) {
    final utc = (now ?? DateTime.now()).toUtc();
    return !card.due.isAfter(utc);
  }

  bool meetsMastery(Card card, {DateTime? now}) =>
      retrievability(card, now: now) >= KanaRowCatalog.masteryThreshold;

  ({Card card, ReviewLog log}) reviewCorrect(Card card, {DateTime? now}) {
    final result = scheduler.reviewCard(
      card,
      Rating.good,
      reviewDateTime: (now ?? DateTime.now()).toUtc(),
    );
    return (card: result.card, log: result.reviewLog);
  }

  ({Card card, ReviewLog log}) reviewWrong(Card card, {DateTime? now}) {
    final result = scheduler.reviewCard(
      card,
      Rating.again,
      reviewDateTime: (now ?? DateTime.now()).toUtc(),
    );
    return (card: result.card, log: result.reviewLog);
  }
}
