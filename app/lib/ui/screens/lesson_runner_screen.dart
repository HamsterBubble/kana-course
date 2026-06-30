import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../application/progress_controller.dart';
import '../../content/lesson_assembler.dart';
import '../../domain/kana_registry.dart';
import '../../domain/romaji_input.dart';
import '../../domain/lesson.dart';
import '../../lesson_runner/lesson_runner_state.dart';
import '../../settings/app_settings.dart';
import '../keyboard/primary_action_keyboard.dart';
import 'check_screen.dart';
import 'drill_screen.dart';
import 'explanation_screen.dart';

class LessonRunnerScreen extends StatefulWidget {
  final String lessonId;
  final VoidCallback onComplete;
  final VoidCallback onAbandon;

  const LessonRunnerScreen({
    super.key,
    required this.lessonId,
    required this.onComplete,
    required this.onAbandon,
  });

  @override
  State<LessonRunnerScreen> createState() => _LessonRunnerScreenState();
}

class _LessonRunnerScreenState extends State<LessonRunnerScreen> {
  AssembledLesson? _assembled;
  LessonRunnerState _state = LessonRunnerState.initial();
  var _checkAttempt = 0;
  var _explanationMarked = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final progress = context.read<ProgressController>();
    final assembled = progress.assembleLesson(widget.lessonId);
    if (!mounted) return;
    setState(() => _assembled = assembled);
    if (!_explanationMarked) {
      _explanationMarked = true;
      await progress.onExplanationShown(widget.lessonId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final assembled = _assembled;
    if (assembled == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    switch (_state.phase) {
      case LessonPhase.explanation:
        return ExplanationScreen(
          blocks: assembled.explanation,
          onStartDrills: () => setState(() => _state = _state.startDrills()),
        );
      case LessonPhase.drill:
        return DrillScreen(
          drills: assembled.drills,
          onAllComplete: () =>
              setState(() => _state = _state.finishDrills()),
        );
      case LessonPhase.check:
        return CheckScreen(
          key: ValueKey('check-$_checkAttempt'),
          questions: assembled.checkQuestions,
          onFinished: (result) => _onCheckFinished(assembled.lesson, result),
          onAbandon: widget.onAbandon,
        );
      case LessonPhase.complete:
        // Modal LessonCompleteScreen is pushed in _onCheckFinished; this
        // branch is a brief filler while the push is in flight.
        return const Scaffold(body: SizedBox.shrink());
    }
  }

  Future<void> _onCheckFinished(Lesson lesson, CheckResult result) async {
    final navigator = Navigator.of(context);
    final progress = context.read<ProgressController>();

    if (!result.passageGranted) {
      await navigator.push<void>(
        MaterialPageRoute(
          builder: (_) => CheckFailedScreen(
            result: result,
            onRetake: () {
              navigator.pop();
              setState(() => _checkAttempt += 1);
            },
            onExit: () {
              navigator.pop();
              widget.onAbandon();
            },
          ),
        ),
      );
      return;
    }

    if (lesson is KanaLesson) {
      await progress.onKanaLessonPassed(lesson.id);
    } else if (lesson is ReviewLesson) {
      await progress.onReviewLessonPassed(lesson.id);
    }

    setState(() => _state = _state.advanceCheck());

    if (!context.mounted) return;
    await navigator.push<void>(
      MaterialPageRoute(
        builder: (_) => LessonCompleteScreen(
          correctCount: result.correctFirstTime,
          totalQuestions: result.total,
          onExit: widget.onComplete,
        ),
      ),
    );
  }
}

class KanaReviewScreen extends StatefulWidget {
  final String kanaId;
  final VoidCallback onDone;

  const KanaReviewScreen({
    super.key,
    required this.kanaId,
    required this.onDone,
  });

  @override
  State<KanaReviewScreen> createState() => _KanaReviewScreenState();
}

class _KanaReviewScreenState extends State<KanaReviewScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  var _answered = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kana = KanaRegistry.byId(widget.kanaId);
    if (kana == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('假名不存在')),
      );
    }
    final showRomaji = context.watch<AppSettings>().showRomaji;

    return PrimaryActionKeyboard(
      enabled: _answered,
      onAction: _finish,
      child: Scaffold(
        appBar: AppBar(title: const Text('复习')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('输入下列假名的罗马音', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  kana.glyph,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
              if (showRomaji && _answered)
                Center(child: Text(kana.romaji)),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                enabled: !_answered,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: '罗马音（Enter 提交）',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: _submit,
              ),
              const Spacer(),
              FilledButton(
                onPressed: _answered ? _finish : () => _submit(_controller.text),
                child: Text(_answered ? '继续（Enter）' : '确认'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit(String value) async {
    final kana = KanaRegistry.byId(widget.kanaId)!;
    final correct = RomajiInput.matches(value, kana.romaji);
    await context.read<ProgressController>().onReviewResult(
          kanaId: widget.kanaId,
          correct: correct,
        );
    if (!mounted) return;
    setState(() => _answered = true);
    if (!correct) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('正确答案是 ${kana.romaji}')),
      );
    }
  }

  void _finish() => widget.onDone();
}
