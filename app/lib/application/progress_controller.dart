import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../content/corpus.dart';
import '../content/lesson_assembler.dart';
import '../data/progress_record_codec.dart';
import '../data/progress_store.dart';
import '../data/progress_transfer.dart';
import '../domain/kana_registry.dart';
import '../domain/learning_path.dart';
import '../domain/lesson.dart';
import '../domain/progress_record.dart';
import '../domain/scheduled_review.dart';
import '../domain/study_queue.dart';

class ProgressController extends ChangeNotifier {
  final ProgressStore _store;
  final LearningPath _path;
  final StudyQueueAssembler _queueAssembler;
  final KanaReviewScheduler _reviewScheduler;
  final LessonAssembler _lessonAssembler;

  ProgressRecord _record = ProgressRecord.empty();
  Corpus? _corpus;
  var _loaded = false;

  ProgressController(
    this._store, {
    LearningPath? path,
    LessonAssembler? lessonAssembler,
  })  : _path = path ?? defaultLearningPath,
        _queueAssembler = StudyQueueAssembler(path ?? defaultLearningPath),
        _reviewScheduler = const KanaReviewScheduler(),
        _lessonAssembler = lessonAssembler ?? LessonAssembler();

  ProgressRecord get record => _record;
  LearningPath get path => _path;
  bool get isLoaded => _loaded;

  int get totalKanaCount => KanaRegistry.all.length;
  int get masteredCount => _record.kana.masteredCount;
  int get introducedCount => _record.kana.introducedCount;

  Future<void> load() async {
    _record = await _store.load();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setCorpus(Corpus corpus) async {
    _corpus = corpus;
  }

  Corpus get corpus {
    final c = _corpus;
    if (c == null) {
      throw StateError('Corpus not loaded');
    }
    return c;
  }

  List<StudyQueueItem> studyQueue({DateTime? now}) =>
      _queueAssembler.assemble(progress: _record, now: now ?? DateTime.now());

  Lesson? lessonById(String id) => _path.byId(id);

  AssembledLesson assembleLesson(String lessonId) {
    final lesson = _path.byId(lessonId);
    if (lesson == null) {
      throw ArgumentError('Unknown lesson: $lessonId');
    }
    return _lessonAssembler.assemble(
      lesson: lesson,
      introducedIds: _record.kana.introducedIds,
      corpus: corpus,
    );
  }

  /// Call when Explanation is shown — marks batch Introduced.
  Future<void> onExplanationShown(String lessonId) async {
    final lesson = _path.byId(lessonId);
    if (lesson == null) return;
    if (lesson.introducedKanaIds.isEmpty) return;
    _record = _record.updateKana(
      _record.kana.markIntroduced(lesson.introducedKanaIds),
    );
    await _persist();
  }

  /// Check passage for a KanaLesson — Mastered batch + seed review.
  Future<void> onKanaLessonPassed(String lessonId) async {
    final lesson = _path.byId(lessonId);
    if (lesson is! KanaLesson) return;
    final now = DateTime.now();
    final kana = _record.kana.markMastered(lesson.introducedKanaIds);
    final reviews = Map<String, KanaReviewItem>.from(_record.reviewItems);
    for (final id in lesson.introducedKanaIds) {
      reviews.putIfAbsent(
        id,
        () => _reviewScheduler.seed(kanaId: id, now: now),
      );
    }
    _record = ProgressRecord(kanaProgress: kana, reviewItems: reviews);
    await _persist();
  }

  /// Review lesson completed — mark visited.
  Future<void> onReviewLessonPassed(String lessonId) async {
    _record = _record.updateKana(
      _record.kana.markReviewLessonVisited(lessonId),
    );
    await _persist();
  }

  Future<void> onReviewResult({
    required String kanaId,
    required bool correct,
  }) async {
    final existing = _record.reviewItems[kanaId];
    if (existing == null) return;
    final updated = _reviewScheduler.recordResult(
      item: existing,
      correct: correct,
      now: DateTime.now(),
    );
    _record = _record.upsertReview(updated);
    await _persist();
  }

  String exportProgressJsonPretty() => const JsonEncoder.withIndent('  ').convert(
        ProgressRecordCodec.toJson(_record),
      );

  Future<void> importProgressJson(String json) async {
    final map = ProgressTransfer.validateAndParse(json);
    _record = ProgressRecordCodec.fromJson(map);
    await _persist();
  }

  Future<void> _persist() async {
    await _store.save(_record);
    notifyListeners();
  }
}
