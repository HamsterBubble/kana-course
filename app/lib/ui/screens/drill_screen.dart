import 'package:flutter/material.dart';

import '../../content/lesson_assembler.dart';
import '../../domain/answer_direction.dart';
import '../../domain/answer_judge.dart';
import '../../domain/kana.dart';
import '../../domain/kana_registry.dart';
import '../keyboard/choice_keyboard_handler.dart';
import '../theme/app_theme.dart';
import '../widgets/answer_input_widget.dart';
import '../widgets/answer_toast.dart';

class DrillScreen extends StatefulWidget {
  final List<DrillItem> drills;
  final VoidCallback onAllComplete;

  const DrillScreen({
    super.key,
    required this.drills,
    required this.onAllComplete,
  });

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  var _index = 0;
  var _answered = false;
  var _wrong = false;
  var _resetSignal = 0;

  /// Per-question selected choice index, when the Learner clicks a
  /// choice button. Reset on advancing.
  int? _selectedChoice;

  DrillItem get _drill => widget.drills[_index];
  bool get _isLast => _index >= widget.drills.length - 1;

  Script get _script {
    final drill = _drill;
    if (drill is TypingDrill) {
      // Best-effort: infer script from the displayed glyph via the
      // registry; default to hiragana if unknown.
      final kana = KanaRegistry.all.firstWhere(
        (k) => k.glyph == drill.displayText,
        orElse: () => KanaRegistry.all.first,
      );
      return kana.script;
    }
    if (drill is RecognitionDrill) {
      final glyph = drill.answerGlyph;
      for (final k in KanaRegistry.all) {
        if (k.glyph == glyph) return k.script;
      }
    }
    return Script.hiragana;
  }

  /// The fixed input direction for the current question — set by the
  /// lesson assembler per question type.
  AnswerDirection get _direction => switch (_drill) {
        TypingDrill(:final direction) => direction,
        RecognitionDrill(:final direction) => direction,
      };

  /// Romaji→kana recognition: pick from choices only — no typing.
  bool get _isChoiceOnly =>
      _drill is RecognitionDrill &&
      _direction == AnswerDirection.askKana;

  void _onCorrect() => setState(() {
        _answered = true;
        _wrong = false;
      });

  void _onWrong() {
    showWrongAnswerToast(context);
    setState(() {
      _wrong = true;
      _answered = false;
    });
  }

  void _next() {
    if (_isLast) {
      widget.onAllComplete();
      return;
    }
    setState(() {
      _index += 1;
      _answered = false;
      _wrong = false;
      _selectedChoice = null;
      _resetSignal += 1;
    });
  }

  void _onChoiceTap(int i, RecognitionDrill drill) {
    if (_answered) return;
    setState(() => _selectedChoice = i);
    if (i == drill.answerIndex) {
      _onCorrect();
    } else {
      _onWrong();
    }
  }

  void _onInputSubmitted(String value) {
    if (_answered) return;
    final correct = AnswerJudge.drillAccepts(_drill, value);
    if (correct) {
      _onCorrect();
    } else {
      _onWrong();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final drill = _drill;
    final recognition = drill is RecognitionDrill ? drill : null;

    return Scaffold(
      appBar: AppBar(
        title: Text('练习 ${_index + 1} / ${widget.drills.length}'),
      ),
      body: _isChoiceOnly && recognition != null
          ? ChoiceKeyboardHandler(
              choiceCount: recognition.choices.length,
              choicesEnabled: !_answered,
              canAdvance: _answered,
              resetSignal: _resetSignal,
              onConfirm: (i) => _onChoiceTap(i, recognition),
              onAdvance: _next,
              builder: (context, focusedIndex) =>
                  _buildBody(theme, drill, recognition, focusedIndex),
            )
          : _buildBody(theme, drill, recognition, null),
    );
  }

  Widget _buildBody(
    ThemeData theme,
    DrillItem drill,
    RecognitionDrill? recognition,
    int? focusedIndex,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_prompt(drill), style: theme.textTheme.titleLarge),
          if (drill is TypingDrill) ...[
            const SizedBox(height: 12),
            Center(
              child: Text(
                drill.displayText,
                style: theme.textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 16),
          ] else if (drill is RecognitionDrill && _isGlyphChoice(drill)) ...[
            const SizedBox(height: 8),
          ],
          if (recognition != null) ...[
            if (focusedIndex != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '↑↓ 切换选项，Enter 确认',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ..._choiceButtons(recognition, focusedIndex),
          ],
          if (!_isChoiceOnly) ...[
            const SizedBox(height: 16),
            AnswerInputWidget(
              direction: _direction,
              script: _script,
              answered: _answered,
              showWrong: _wrong,
              resetSignal: _resetSignal,
              onSubmitted: _onInputSubmitted,
              onAdvance: _next,
            ),
          ],
          const Spacer(),
          if (_answered)
            FilledButton.icon(
              onPressed: _next,
              icon: const Icon(Icons.arrow_forward),
              label: Text(_isLast ? '进入测验' : '下一题'),
            ),
        ],
      ),
    );
  }

  bool _isGlyphChoice(RecognitionDrill drill) {
    // A glyph-choice recognition drill shows kana as options; a
    // romaji-choice drill shows romaji. We detect by whether the first
    // choice is in the kana registry.
    final first = drill.choices.firstOrNull;
    if (first == null) return false;
    return KanaRegistry.all.any((k) => k.glyph == first);
  }

  String _prompt(DrillItem drill) => switch (drill) {
        RecognitionDrill(:final prompt) => prompt,
        TypingDrill(:final prompt) => prompt,
      };

  List<Widget> _choiceButtons(RecognitionDrill drill, int? focusedIndex) {
    return [
      for (var i = 0; i < drill.choices.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: _choiceButton(drill, i, focusedIndex),
        ),
    ];
  }

  Widget _choiceButton(RecognitionDrill drill, int i, int? focusedIndex) {
    final isSelected = _selectedChoice == i;
    final isAnswer = i == drill.answerIndex;
    final isKeyboardFocused =
        focusedIndex != null && focusedIndex == i && !_answered;
    final wrapForKeyboard = focusedIndex != null;

    if (_answered && isAnswer) {
      return _maybeWrapChoice(
        wrapForKeyboard,
        FilledButton.icon(
          onPressed: null,
          icon: const Icon(Icons.check, size: 18),
          label: Text(drill.choices[i]),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.moss.withValues(alpha: 0.2),
          ),
        ),
      );
    }
    if (_answered) {
      return _maybeWrapChoice(
        wrapForKeyboard,
        FilledButton.tonal(
          onPressed: null,
          child: Text(drill.choices[i]),
        ),
      );
    }
    return _maybeWrapChoice(
      wrapForKeyboard,
      FilledButton.tonal(
        onPressed: () => _onChoiceTap(i, drill),
        style: _choiceButtonStyle(
          isKeyboardFocused: isKeyboardFocused,
          isWrongSelection: isSelected && !isAnswer,
        ),
        child: Text(drill.choices[i]),
      ),
    );
  }

  Widget _maybeWrapChoice(bool wrap, Widget child) =>
      wrap ? ChoiceOption(child: child) : child;

  ButtonStyle? _choiceButtonStyle({
    required bool isKeyboardFocused,
    required bool isWrongSelection,
  }) {
    if (isWrongSelection) {
      return FilledButton.styleFrom(
        backgroundColor: Theme.of(context)
            .colorScheme
            .errorContainer
            .withValues(alpha: 0.4),
      ).merge(choiceKeyboardFocusStyle(context, isKeyboardFocused));
    }
    return choiceKeyboardFocusStyle(context, isKeyboardFocused);
  }
}
