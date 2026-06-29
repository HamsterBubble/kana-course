import 'package:flutter/material.dart';

import '../../content/lesson_assembler.dart';
import '../../domain/answer_judge.dart';
import '../../domain/check_passage.dart';
import '../../domain/kana.dart';
import '../../domain/kana_registry.dart';
import '../theme/app_theme.dart';
import '../widgets/answer_input_widget.dart';
import '../widgets/answer_toast.dart';

class CheckResult {
  final List<CheckAnswer> answers;
  final bool passageGranted;

  const CheckResult({required this.answers, required this.passageGranted});

  int get correctFirstTime => answers.where((a) => a.correct).length;
  int get total => answers.length;
}

class CheckScreen extends StatefulWidget {
  final List<CheckQuestion> questions;
  final void Function(CheckResult result) onFinished;
  final VoidCallback onAbandon;

  const CheckScreen({
    super.key,
    required this.questions,
    required this.onFinished,
    required this.onAbandon,
  });

  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  static const _passage = CheckPassage();

  int _current = 0;
  int? _selected;
  final _answers = <String, CheckAnswer>{};

  /// Tracks the last submitted input value's correctness so the input
  /// widget can show its wrong state. Reset on each question advance.
  var _inputWrong = false;

  /// Incremented on every question advance; drives the input widget's
  /// clear-and-refocus signal.
  var _resetSignal = 0;

  CheckQuestion get _question => widget.questions[_current];

  Script get _script {
    final glyph = _question.answerGlyph;
    for (final k in KanaRegistry.all) {
      if (k.glyph == glyph) return k.script;
    }
    return Script.hiragana;
  }

  // --- Choice path -------------------------------------------------------

  void _select(int i) {
    if (_selected != null) return;
    final correct = i == _question.answerIndex;
    _recordFirstAttempt(correct, selectedIndex: i);
  }

  // --- Input path --------------------------------------------------------

  void _onInputSubmitted(String value) {
    final currentAnswer = _answers[_question.id];
    if (currentAnswer == null) {
      // First attempt via typing.
      final correct = AnswerJudge.checkAccepts(_question, value);
      _recordFirstAttempt(correct, selectedIndex: correct ? _question.answerIndex : null);
      if (!correct) {
        setState(() => _inputWrong = true);
      }
      return;
    }
    if (!currentAnswer.eventuallyCorrect) {
      // Retry phase via typing: only the correct answer advances.
      final correct = AnswerJudge.checkAccepts(_question, value);
      if (correct) {
        _retryResolve();
      } else {
        showWrongAnswerToast(context);
        setState(() => _inputWrong = true);
      }
    }
  }

  // --- Shared first-attempt recorder ------------------------------------

  void _recordFirstAttempt(bool correct, {required int? selectedIndex}) {
    if (!correct) showWrongAnswerToast(context);
    setState(() {
      _selected = selectedIndex;
      _answers[_question.id] = CheckAnswer(
        questionId: _question.id,
        correct: correct,
      );
    });
  }

  void _retrySelect(int i) {
    if (i != _question.answerIndex) return;
    _retryResolve();
  }

  void _retryResolve() {
    setState(() {
      _selected = _question.answerIndex;
      _answers[_question.id] = CheckAnswer(
        questionId: _question.id,
        correct: false,
        retriedCorrect: true,
      );
      _inputWrong = false;
    });
  }

  void _next() {
    final currentAnswer = _answers[_question.id];
    if (currentAnswer == null) return;

    if (!currentAnswer.eventuallyCorrect) {
      // Missed item: must resolve (click or type) before moving on.
      return;
    }

    if (_current >= widget.questions.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _current += 1;
      _selected = null;
      _inputWrong = false;
      _resetSignal += 1;
    });
  }

  void _finish() {
    final ordered = [
      for (final q in widget.questions) _answers[q.id]!,
    ];
    widget.onFinished(
      CheckResult(
        answers: ordered,
        passageGranted: _passage.passes(ordered),
      ),
    );
  }

  // --- Build -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentAnswer = _answers[_question.id];
    final answered = currentAnswer != null;
    final answeredCorrect = currentAnswer?.eventuallyCorrect ?? false;
    final inRetry = answered && !answeredCorrect;

    return Scaffold(
      appBar: AppBar(
        title: Text('测验 ${_current + 1} / ${widget.questions.length}'),
        actions: [
          IconButton(
            tooltip: '退出',
            onPressed: widget.onAbandon,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_question.prompt, style: theme.textTheme.titleLarge),
              if (inRetry) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.vermillion.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.vermillion.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline,
                          size: 18, color: AppTheme.vermillion),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '答错了，点选或输入正确答案后继续',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.vermillion,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              for (var i = 0; i < _question.choices.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _choiceButton(
                    index: i,
                    label: _question.choices[i],
                    answered: answered,
                    answeredCorrect: answeredCorrect,
                    inRetry: inRetry,
                  ),
                ),
              const SizedBox(height: 16),
              // Input module at the bottom of every question.
              AnswerInputWidget(
                direction: _question.direction,
                script: _script,
                answered: answeredCorrect,
                showWrong: _inputWrong,
                resetSignal: _resetSignal,
                onSubmitted: _onInputSubmitted,
                onAdvance: _next,
              ),
              const Spacer(),
              if (answeredCorrect)
                FilledButton.icon(
                  onPressed: _next,
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(
                    _current >= widget.questions.length - 1
                        ? '完成测验'
                        : '下一题',
                  ),
                ),
            ],
          ),
        ),
    );
  }

  Widget _choiceButton({
    required int index,
    required String label,
    required bool answered,
    required bool answeredCorrect,
    required bool inRetry,
  }) {
    final isAnswer = index == _question.answerIndex;
    final isSelected = _selected == index;

    // Retry phase: only the correct answer is enabled, rendered as
    // highlighted so the Learner knows where to click.
    if (inRetry) {
      if (isAnswer) {
        return FilledButton.icon(
          onPressed: () => _retrySelect(index),
          icon: const Icon(Icons.check, size: 18),
          label: Text(label),
        );
      }
      return FilledButton.tonal(
        onPressed: null,
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.errorContainer
              .withValues(alpha: 0.3),
        ),
        child: Text(label),
      );
    }

    // First-attempt phase: every option is enabled until one is picked.
    if (answered && answeredCorrect) {
      // Already correct: show the correct pick as filled, others dim.
      return FilledButton.tonal(
        onPressed: null,
        style: isAnswer
            ? FilledButton.styleFrom(
                backgroundColor: AppTheme.moss.withValues(alpha: 0.2),
              )
            : null,
        child: Text(label),
      );
    }

    return FilledButton.tonal(
      onPressed: isSelected ? null : () => _select(index),
      style: isSelected && !isAnswer
          ? FilledButton.styleFrom(
              backgroundColor:
                  Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.4),
            )
          : null,
      child: Text(label),
    );
  }
}

class CheckFailedScreen extends StatelessWidget {
  final CheckResult result;
  final VoidCallback onRetake;
  final VoidCallback onExit;

  const CheckFailedScreen({
    super.key,
    required this.result,
    required this.onRetake,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('未通过测验')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 72,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                '首次正确率 ${result.correctFirstTime} / ${result.total}，需要 ≥ 80% 才能通过',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: onRetake, child: const Text('重新测验')),
              TextButton(onPressed: onExit, child: const Text('返回首页')),
            ],
          ),
        ),
      ),
    );
  }
}

class LessonCompleteScreen extends StatelessWidget {
  final int correctCount;
  final int totalQuestions;
  final VoidCallback onExit;

  const LessonCompleteScreen({
    super.key,
    required this.correctCount,
    required this.totalQuestions,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('课程完成')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.celebration, size: 72),
              const SizedBox(height: 16),
              Text(
                '首次正确 $correctCount / $totalQuestions',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: onExit, child: const Text('返回')),
            ],
          ),
        ),
      ),
    );
  }
}
