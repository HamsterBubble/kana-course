import 'learning_path.dart';
import 'lesson.dart';
import 'progress_gate.dart';
import 'progress_record.dart';
import 'scheduled_review.dart';

enum StudyQueueItemKind { kanaReview, lesson }

class StudyQueueItem {
  final String id;
  final StudyQueueItemKind kind;

  const StudyQueueItem({required this.id, required this.kind});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudyQueueItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          kind == other.kind;

  @override
  int get hashCode => Object.hash(id, kind);
}

/// Assembles the Study queue: due kana reviews first, then the next
/// unlocked Lesson. See CONTEXT.md "Study queue".
class StudyQueueAssembler {
  final LearningPath _path;
  final ProgressGate _gate;
  final KanaReviewScheduler _scheduler;

  StudyQueueAssembler(
    this._path, {
    KanaReviewScheduler scheduler = const KanaReviewScheduler(),
  })  : _gate = ProgressGate(_path),
        _scheduler = scheduler;

  List<StudyQueueItem> assemble({
    required ProgressRecord progress,
    required DateTime now,
  }) {
    final dueReviews = _scheduler.dueItems(
      items: progress.reviewItems.values,
      now: now,
    );

    final reviewQueue = [
      for (final item in dueReviews)
        StudyQueueItem(id: item.kanaId, kind: StudyQueueItemKind.kanaReview),
    ];

    final nextLesson = _gate.nextUnlocked(progress.kana);
    final lessonQueue = nextLesson == null
        ? <StudyQueueItem>[]
        : [
            StudyQueueItem(id: nextLesson.id, kind: StudyQueueItemKind.lesson),
          ];

    return [...reviewQueue, ...lessonQueue];
  }

  Lesson? lessonById(String id) => _path.byId(id);
}
