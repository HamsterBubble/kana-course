import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/application/progress_controller.dart';
import 'package:japanese_courses/content/corpus.dart';
import 'package:japanese_courses/data/progress_store.dart';
import 'package:japanese_courses/domain/learning_path.dart';

void main() {
  test('explanation marks introduced and check pass marks mastered', () async {
    final store = InMemoryProgressStore();
    final controller = ProgressController(store);
    await controller.load();
    await controller.setCorpus(const Corpus(words: []));

    const lessonId = 'hira-01';
    final lesson = defaultLearningPath.byId(lessonId)!;

    await controller.onExplanationShown(lessonId);
    expect(controller.introducedCount, lesson.introducedKanaIds.length);
    expect(controller.masteredCount, 0);

    await controller.onKanaLessonPassed(lessonId);
    expect(controller.masteredCount, lesson.introducedKanaIds.length);
    expect(
      controller.record.reviewItems.keys,
      containsAll(lesson.introducedKanaIds),
    );
  });
}
