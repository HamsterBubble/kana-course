import 'package:flutter/material.dart';

import '../../domain/study_queue.dart';
import 'lesson_runner_screen.dart';

class StudySessionScreen extends StatefulWidget {
  final List<StudyQueueItem> queue;
  final VoidCallback onFinished;

  const StudySessionScreen({
    super.key,
    required this.queue,
    required this.onFinished,
  });

  @override
  State<StudySessionScreen> createState() => _StudySessionScreenState();
}

class _StudySessionScreenState extends State<StudySessionScreen> {
  late List<StudyQueueItem> _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = List<StudyQueueItem>.from(widget.queue);
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onFinished());
      return const Scaffold(
        body: Center(child: Text('今日学习完成')),
      );
    }

    final item = _remaining.first;
    return switch (item.kind) {
      StudyQueueItemKind.kanaReview => KanaReviewScreen(
          key: ValueKey('review-${item.id}'),
          kanaId: item.id,
          onDone: _advance,
        ),
      StudyQueueItemKind.lesson => LessonRunnerScreen(
          key: ValueKey('lesson-${item.id}'),
          lessonId: item.id,
          onComplete: _advance,
          onAbandon: () => Navigator.of(context).pop(),
        ),
    };
  }

  void _advance() {
    if (!mounted) return;
    setState(() {
      if (_remaining.isNotEmpty) _remaining.removeAt(0);
    });
    if (_remaining.isEmpty) {
      widget.onFinished();
    }
  }
}
