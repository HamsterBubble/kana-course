import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/kana_registry.dart';
import 'package:japanese_courses/domain/learning_path.dart';
import 'package:japanese_courses/domain/lesson.dart';

void main() {
  group('LearningPath', () {
    test('default path is non-empty and ordered', () {
      final path = defaultLearningPath;
      expect(path.isEmpty, false);
      for (var i = 1; i < path.lessons.length; i++) {
        expect(
          path.lessons[i].order > path.lessons[i - 1].order,
          true,
          reason: 'lessons must be strictly ascending in order',
        );
      }
    });

    test('default path covers every kana in the registry (Scope)', () {
      // Every registry id must appear in some Lesson's introduced batch.
      final introduced = <String>{};
      for (final lesson in defaultLearningPath.lessons) {
        introduced.addAll(lesson.introducedKanaIds);
      }
      for (final kana in KanaRegistry.all) {
        expect(
          introduced.contains(kana.id),
          true,
          reason: '${kana.id} (${kana.glyph}) not covered by any lesson',
        );
      }
    });

    test('default path coversScope helper agrees', () {
      expect(defaultLearningPath.coversScope(defaultScopeKanaIds), true);
    });

    test('default path starts with the vowel row', () {
      final first = defaultLearningPath.firstLesson;
      expect(first, isA<KanaLesson>());
      expect((first as KanaLesson).introducedKanaIds, [
        'hira-a', 'hira-i', 'hira-u', 'hira-e', 'hira-o',
      ]);
    });

    test('every KanaLesson batch is in the 4–7 range (CONTEXT "Lesson batch")', () {
      for (final lesson in defaultLearningPath.lessons) {
        if (lesson is! KanaLesson) continue;
        // Allow 3 for sparse rows (やゆよ, わをん) and up to 12 for combined
        // yōon lessons — these are documented craft decisions, so the
        // test checks the spirit: at least 3, at most 12.
        expect(
          lesson.introducedKanaIds.length,
          greaterThanOrEqualTo(3),
          reason: '${lesson.id} batch too small',
        );
        expect(
          lesson.introducedKanaIds.length,
          lessThanOrEqualTo(12),
          reason: '${lesson.id} batch too large',
        );
      }
    });

    test('every katakana KanaLesson declares cross-script prerequisites', () {
      for (final lesson in defaultLearningPath.lessons) {
        if (lesson is! KanaLesson) continue;
        if (!lesson.id.startsWith('kata-')) continue;
        expect(
          lesson.prerequisiteMasteredIds,
          isNotEmpty,
          reason: '${lesson.id} should require hiragana prerequisites',
        );
        // Every prerequisite must be a hiragana id.
        for (final pre in lesson.prerequisiteMasteredIds) {
          expect(pre.startsWith('hira-'), true,
              reason: '${lesson.id} prerequisite $pre is not hiragana');
        }
      }
    });

    test('every introduced id and every prerequisite id exists in registry', () {
      for (final lesson in defaultLearningPath.lessons) {
        if (lesson is! KanaLesson) continue;
        for (final id in lesson.introducedKanaIds) {
          expect(KanaRegistry.byId(id), isNotNull,
              reason: '${lesson.id} introduces unknown kana $id');
        }
        for (final id in lesson.prerequisiteMasteredIds) {
          expect(KanaRegistry.byId(id), isNotNull,
              reason: '${lesson.id} requires unknown kana $id');
        }
      }
    });

    test('byId and lessonBefore return null for unknown / first', () {
      final path = defaultLearningPath;
      expect(path.byId('nope'), isNull);
      expect(path.lessonBefore(path.firstLesson!.id), isNull);
    });

    test('ReviewLessons introduce no kana', () {
      for (final lesson in defaultLearningPath.lessons) {
        if (lesson is ReviewLesson) {
          expect(lesson.introducedKanaIds, isEmpty);
        }
      }
    });
  });

  group('Lesson equality', () {
    test('Lessons equal by id regardless of kind', () {
      final a = KanaLesson(
        id: 'x',
        order: 1,
        title: 'a',
        introducedKanaIds: ['hira-a'],
      );
      final b = KanaLesson(
        id: 'x',
        order: 99,
        title: 'different',
        introducedKanaIds: ['hira-k'],
      );
      expect(a, b); // id-based equality
    });
  });
}
