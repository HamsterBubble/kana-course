import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/scheduled_review.dart';

void main() {
  const scheduler = KanaReviewScheduler();
  // A fixed "now" so intervals are deterministic.
  final now = DateTime.utc(2026, 6, 25, 12);

  group('KanaReviewScheduler', () {
    test('seed creates a box-0 item due immediately', () {
      final item = scheduler.seed(kanaId: 'hira-a', now: now);
      expect(item.kanaId, 'hira-a');
      expect(item.boxLevel, 0);
      expect(item.nextDueAt, now);
      expect(item.isDueAt(now), true);
    });

    test('correct recall advances box and schedules next interval', () {
      final seeded = scheduler.seed(kanaId: 'hira-a', now: now);
      final after1 = scheduler.recordResult(
        item: seeded,
        correct: true,
        now: now,
      );
      expect(after1.boxLevel, 1);
      expect(after1.nextDueAt, now.add(KanaReviewScheduler.intervals[1]));
      expect(after1.correctCount, 1);

      final after2 = scheduler.recordResult(
        item: after1,
        correct: true,
        now: now,
      );
      expect(after2.boxLevel, 2);
      expect(after2.correctCount, 2);
    });

    test('correct recall at max box stays at max box', () {
      var item = KanaReviewItem(
        kanaId: 'hira-a',
        boxLevel: KanaReviewScheduler.maxBoxLevel,
        nextDueAt: now,
      );
      final next = scheduler.recordResult(item: item, correct: true, now: now);
      expect(next.boxLevel, KanaReviewScheduler.maxBoxLevel);
      expect(next.correctCount, 1);
    });

    test('wrong recall resets to box 0 and is due immediately', () {
      var item = KanaReviewItem(
        kanaId: 'hira-a',
        boxLevel: 3,
        nextDueAt: now.add(const Duration(days: 100)),
        correctCount: 5,
      );
      final after = scheduler.recordResult(item: item, correct: false, now: now);
      expect(after.boxLevel, 0);
      expect(after.nextDueAt, now);
      expect(after.wrongCount, 1);
      // correctCount unchanged.
      expect(after.correctCount, 5);
    });

    test('wrong recall never decrements correctCount', () {
      var item = KanaReviewItem(
        kanaId: 'hira-a',
        boxLevel: 2,
        nextDueAt: now,
        correctCount: 4,
        wrongCount: 1,
      );
      final after = scheduler.recordResult(item: item, correct: false, now: now);
      expect(after.correctCount, 4);
      expect(after.wrongCount, 2);
    });

    test('dueItems returns only items at or before now', () {
      final a = scheduler.seed(kanaId: 'hira-a', now: now); // due now
      final b = KanaReviewItem(
        kanaId: 'hira-i',
        boxLevel: 5,
        nextDueAt: now.add(const Duration(days: 7)),
      );
      final later = now.add(const Duration(hours: 1));
      final due = scheduler.dueItems(items: [a, b], now: later);
      expect(due.length, 1);
      expect(due.first.kanaId, 'hira-a');
    });

    test('item due exactly at now is considered due (inclusive)', () {
      final at = KanaReviewItem(
        kanaId: 'hira-u',
        boxLevel: 0,
        nextDueAt: now,
      );
      expect(at.isDueAt(now), true);
      expect(at.isDueAt(now.subtract(const Duration(seconds: 1))), false);
    });

    test('intervals are strictly increasing', () {
      final ivs = KanaReviewScheduler.intervals;
      for (var i = 1; i < ivs.length; i++) {
        expect(ivs[i] > ivs[i - 1], true, reason: 'box $i should be longer');
      }
    });
  });
}
