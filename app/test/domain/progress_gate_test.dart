import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/kana_progress.dart';
import 'package:japanese_courses/domain/learning_path.dart';
import 'package:japanese_courses/domain/lesson.dart';
import 'package:japanese_courses/domain/progress_gate.dart';

void main() {
  // A tiny path used for gate tests — keeps the assertions localized.
  final path = LearningPath(lessons: [
    KanaLesson(
      id: 'h-1',
      order: 1,
      title: 'hira vowels',
      introducedKanaIds: ['hira-a', 'hira-i'],
    ),
    ReviewLesson(id: 'h-2', order: 2, title: 'review 1'),
    KanaLesson(
      id: 'k-1',
      order: 3,
      title: 'kata vowels',
      introducedKanaIds: ['kata-a', 'kata-i'],
      // Cross-script prerequisite: hira counterparts must be Mastered.
      prerequisiteMasteredIds: ['hira-a', 'hira-i'],
    ),
    KanaLesson(
      id: 'k-2',
      order: 4,
      title: 'kata k row',
      introducedKanaIds: ['kata-ka', 'kata-ki'],
      prerequisiteMasteredIds: ['hira-ka', 'hira-ki'],
    ),
  ]);
  final gate = ProgressGate(path);

  group('ProgressGate', () {
    test('first lesson is unlocked with empty progress', () {
      expect(
        gate.isUnlocked(lessonId: 'h-1', progress: KanaProgress.empty()),
        true,
      );
    });

    test('second lesson (review) unlocked once prior batch is Mastered, not passed until visited', () {
      // h-2 is a ReviewLesson. It unlocks when h-1 (prior) is passed.
      expect(
        gate.isUnlocked(
          lessonId: 'h-2',
          progress: KanaProgress.empty(),
        ),
        false,
      );
      final mastered = KanaProgress.empty().markMastered(['hira-a', 'hira-i']);
      expect(gate.isUnlocked(lessonId: 'h-2', progress: mastered), true);
    });

    test('katakana lesson locked until hiragana counterparts Mastered', () {
      // Even after the prior review lesson (h-2) is visited, katakana
      // requires hiragana mastery as cross-script prerequisite.
      final hiraMasteredVisited = KanaProgress.empty()
          .markMastered(['hira-a', 'hira-i'])
          .markReviewLessonVisited('h-2');
      // h-2 visited AND hiragana mastered → k-1 unlocks.
      expect(
        gate.isUnlocked(lessonId: 'k-1', progress: hiraMasteredVisited),
        true,
      );

      // k-2 requires hira-ka/hira-ki, which are not on this test path and
      // not mastered. Remains locked.
      expect(
        gate.isUnlocked(lessonId: 'k-2', progress: hiraMasteredVisited),
        false,
      );

      // Also locked without visiting h-2 (review-lesson gate is strict).
      final notVisited = KanaProgress.empty().markMastered(['hira-a', 'hira-i']);
      expect(gate.isUnlocked(lessonId: 'k-1', progress: notVisited), false);
    });

    test('nextUnlocked returns first unpassed unlocked lesson', () {
      expect(gate.nextUnlocked(KanaProgress.empty())?.id, 'h-1');

      // After h-1 mastered, h-2 review unlocks (h-1 passed → h-2 unlocked).
      // h-2 is NOT yet passed (review lessons require explicit visit).
      final afterFirst = KanaProgress.empty().markMastered(['hira-a', 'hira-i']);
      expect(gate.nextUnlocked(afterFirst)?.id, 'h-2');

      // After visiting h-2, the next is k-1 (kata-a/kata-i not yet
      // mastered, so k-1 is unpassed but unlocked thanks to hiragana
      // mastery).
      final afterReview = afterFirst.markReviewLessonVisited('h-2');
      expect(gate.nextUnlocked(afterReview)?.id, 'k-1');
    });

    test('nextUnlocked returns null when path fully completed', () {
      final all = KanaProgress.empty()
          .markMastered([
            'hira-a', 'hira-i',
            'kata-a', 'kata-i',
            'hira-ka', 'hira-ki',
            'kata-ka', 'kata-ki',
          ])
          .markReviewLessonVisited('h-2');
      expect(gate.nextUnlocked(all), isNull);
    });

    test('cross-script prerequisite gates even when linear precedence passes', () {
      // Construct a state where kata-a/kata-i are mastered (so k-1 is
      // passed) but hira-ka/hira-ki are NOT mastered. k-2 should remain
      // locked due to its cross-script prerequisite.
      final partial = KanaProgress.empty().markMastered([
        'hira-a', 'hira-i',
        'kata-a', 'kata-i',
      ]);
      expect(gate.isUnlocked(lessonId: 'k-2', progress: partial), false);

      // Adding hira-ka/hira-ki mastery unlocks k-2.
      final ready = partial.markMastered(['hira-ka', 'hira-ki']);
      expect(gate.isUnlocked(lessonId: 'k-2', progress: ready), true);
    });

    test('isUnlocked returns false for unknown lesson id', () {
      expect(
        gate.isUnlocked(lessonId: 'nope', progress: KanaProgress.empty()),
        false,
      );
    });
  });
}
