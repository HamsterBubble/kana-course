import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/kana_progress.dart';

void main() {
  group('KanaProgress', () {
    test('starts empty', () {
      final p = KanaProgress.empty();
      expect(p.introducedCount, 0);
      expect(p.masteredCount, 0);
      expect(p.isIntroduced('hira-a'), false);
      expect(p.isMastered('hira-a'), false);
      expect(p.lifeCycleOf('hira-a'), KanaLifeCycle.notIntroduced);
    });

    test('markIntroduced transitions notIntroduced → introduced', () {
      final p = KanaProgress.empty().markIntroduced(['hira-a', 'hira-i']);
      expect(p.isIntroduced('hira-a'), true);
      expect(p.isIntroduced('hira-i'), true);
      expect(p.isMastered('hira-a'), false);
      expect(p.lifeCycleOf('hira-a'), KanaLifeCycle.introduced);
    });

    test('markMastered transitions introduced → mastered and implies introduced', () {
      final p = KanaProgress.empty().markMastered(['hira-a']);
      expect(p.isIntroduced('hira-a'), true);
      expect(p.isMastered('hira-a'), true);
      expect(p.lifeCycleOf('hira-a'), KanaLifeCycle.mastered);
    });

    test('markIntroduced is idempotent and monotonic', () {
      final p1 = KanaProgress.empty().markIntroduced(['hira-a']);
      final p2 = p1.markIntroduced(['hira-a']);
      expect(p2, p1);
    });

    test('markMastered is idempotent', () {
      final p1 = KanaProgress.empty().markMastered(['hira-a']);
      final p2 = p1.markMastered(['hira-a']);
      expect(p2, p1);
    });

    test('Mastered never reverts — markIntroduced after Mastered is a no-op', () {
      final mastered = KanaProgress.empty().markMastered(['hira-a']);
      final reintroduced = mastered.markIntroduced(['hira-a']);
      expect(reintroduced, mastered);
      expect(reintroduced.isMastered('hira-a'), true);
    });

    test('batch markMastered moves the whole Lesson batch atomically', () {
      final p = KanaProgress.empty().markMastered(['hira-a', 'hira-i', 'hira-u']);
      expect(p.masteredCount, 3);
      expect(p.introducedCount, 3); // also all introduced
    });

    test('allIntroduced is the Carrier eligibility predicate', () {
      final p = KanaProgress.empty().markIntroduced(['hira-a', 'hira-i']);
      expect(p.allIntroduced(['hira-a', 'hira-i']), true);
      expect(p.allIntroduced(['hira-a', 'hira-u']), false);
      expect(p.allIntroduced([]), true); // vacuously true
    });

    test('allMastered gates katakana Lessons', () {
      final p = KanaProgress.empty().markMastered(['hira-a', 'hira-i']);
      expect(p.allMastered(['hira-a', 'hira-i']), true);
      expect(p.allMastered(['hira-a', 'hira-u']), false);
    });

    test('Mastered ⊆ Introduced invariant enforced at construction', () {
      // Mastered id without introduced id: silently dropped (no orphan).
      final p = KanaProgress(introduced: [], mastered: ['hira-a']);
      expect(p.masteredCount, 0);
      expect(p.introducedCount, 0);
    });

    test('equality and hashCode by set contents', () {
      final a = KanaProgress.empty().markMastered(['hira-a']);
      final b = KanaProgress.empty().markMastered(['hira-a']);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
