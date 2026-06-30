import 'package:flutter/material.dart';

import '../../content/lesson_assembler.dart';
import '../../domain/check_passage.dart';
import '../keyboard/choice_keyboard_handler.dart';
import '../keyboard/primary_action_keyboard.dart';
import '../theme/app_theme.dart';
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

  CheckQuestion get _question => widget.questions[_current];

  // --- Choice path -------------------------------------------------------

  void _select(int i) {
    if (_selected != null) return;
    final correct = i == _question.answerIndex;
    _recordFirstAttempt(correct, selectedIndex: i);
  }

  void _onChoiceKey(int i) {
    final currentAnswer = _answers[_question.id];
    if (currentAnswer == null) {
      _select(i);
    } else if (!currentAnswer.eventuallyCorrect) {
      _retrySelect(i);
    }
  }

  // --- Input path (unused: check questions are choice-only) -----------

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
    });
  }

  void _next() {
    final currentAnswer = _answers[_question.id];
    if (currentAnswer == null) return;

    if (!currentAnswer.eventuallyCorrect) {
      // Missed item: must pick the correct answer before moving on.
      return;
    }

    if (_current >= widget.questions.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _current += 1;
      _selected = null;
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
      body: ChoiceKeyboardHandler(
        choiceCount: _question.choices.length,
        choicesEnabled: !answeredCorrect,
        canAdvance: answeredCorrect,
        resetSignal: _current,
        lockedFocusIndex: inRetry ? _question.answerIndex : null,
        onConfirm: _onChoiceKey,
        onAdvance: _next,
        builder: (context, focusedIndex) => Padding(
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
                          '答错了，↑↓ 选择正确答案，Enter 确认',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.vermillion,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                '↑↓ 切换选项，Enter 确认',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < _question.choices.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _choiceButton(
                    index: i,
                    label: _question.choices[i],
                    focusedIndex: focusedIndex,
                    answered: answered,
                    answeredCorrect: answeredCorrect,
                    inRetry: inRetry,
                  ),
                ),
              const Spacer(),
              if (answeredCorrect)
                ChoiceOption(
                  child: FilledButton.icon(
                    onPressed: _next,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(
                      _current >= widget.questions.length - 1
                          ? '完成测验'
                          : '下一题',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choiceButton({
    required int index,
    required String label,
    required int focusedIndex,
    required bool answered,
    required bool answeredCorrect,
    required bool inRetry,
  }) {
    final isAnswer = index == _question.answerIndex;
    final isSelected = _selected == index;
    final isKeyboardFocused = focusedIndex == index && !answeredCorrect;

    // Retry phase: only the correct answer is enabled, rendered as
    // highlighted so the Learner knows where to click.
    if (inRetry) {
      if (isAnswer) {
        return ChoiceOption(
          child: FilledButton.icon(
            onPressed: () => _retrySelect(index),
            icon: const Icon(Icons.check, size: 18),
            label: Text(label),
            style: choiceKeyboardFocusStyle(context, isKeyboardFocused),
          ),
        );
      }
      return ChoiceOption(
        child: FilledButton.tonal(
          onPressed: null,
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.errorContainer
                .withValues(alpha: 0.3),
          ),
          child: Text(label),
        ),
      );
    }

    if (answered && answeredCorrect) {
      return ChoiceOption(
        child: FilledButton.tonal(
          onPressed: null,
          style: isAnswer
              ? FilledButton.styleFrom(
                  backgroundColor: AppTheme.moss.withValues(alpha: 0.2),
                )
              : null,
          child: Text(label),
        ),
      );
    }

    ButtonStyle? style;
    if (isSelected && !isAnswer) {
      style = FilledButton.styleFrom(
        backgroundColor: Theme.of(context)
            .colorScheme
            .errorContainer
            .withValues(alpha: 0.4),
      );
    }
    final focusStyle = choiceKeyboardFocusStyle(context, isKeyboardFocused);
    if (style != null && focusStyle != null) {
      style = style.merge(focusStyle);
    } else {
      style ??= focusStyle;
    }

    return ChoiceOption(
      child: FilledButton.tonal(
        onPressed: isSelected ? null : () => _select(index),
        style: style,
        child: Text(label),
      ),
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
    return PrimaryActionKeyboard(
      enabled: true,
      onAction: onRetake,
      child: Scaffold(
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
                FilledButton(
                  onPressed: onRetake,
                  child: const Text('重新测验（Enter）'),
                ),
                TextButton(onPressed: onExit, child: const Text('返回首页')),
              ],
            ),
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
    return PrimaryActionKeyboard(
      enabled: true,
      onAction: onExit,
      child: Scaffold(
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
                FilledButton(
                  onPressed: onExit,
                  child: const Text('返回（Enter）'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
