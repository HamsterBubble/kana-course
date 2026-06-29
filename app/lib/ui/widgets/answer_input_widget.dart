import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/answer_direction.dart';
import '../../domain/kana.dart';
import '../../domain/romaji_kana_composer.dart';

/// Answer input for kana drills.
///
/// The input mode is fixed per question by [direction] — the Learner
/// cannot switch it. Two shapes:
///
/// - **[AnswerDirection.askRomaji]**: the Learner types Hepburn romaji;
///   [onSubmitted] receives the raw text. A live kana preview is shown
///   above the field in a fixed-height slot so layout does not shift.
/// - **[AnswerDirection.askKana]**: same ASCII typing; Enter submits the
///   synthesized kana. The preview uses the same fixed slot.
///
/// Both modes use the same hardware keyboard; the Learner does not
/// need a system Japanese IME.
///
/// Auto-focuses on build and whenever [resetSignal] changes. Enter in
/// the field submits; after [answered] is true, Enter calls [onAdvance].
class AnswerInputWidget extends StatefulWidget {
  /// Fixed input mode for this question — derived from the question
  /// type by the lesson assembler.
  final AnswerDirection direction;

  /// The script used for the live kana preview.
  final Script script;

  /// Called when the Learner presses Enter in the text field.
  final ValueChanged<String> onSubmitted;

  /// Called when the Learner presses Enter after the question is
  /// already answered — same as tapping 下一题.
  final VoidCallback? onAdvance;

  /// Disable input once the question is answered.
  final bool answered;

  /// Show an "incorrect" visual state (red border + helper text).
  final bool showWrong;

  /// Monotonically-increasing token; whenever it changes the field is
  /// cleared and re-focused.
  final int resetSignal;

  /// Hint shown when empty.
  final String hintText;

  const AnswerInputWidget({
    super.key,
    required this.direction,
    required this.script,
    required this.onSubmitted,
    this.onAdvance,
    this.answered = false,
    this.showWrong = false,
    this.resetSignal = 0,
    this.hintText = '回车提交',
  });

  @override
  State<AnswerInputWidget> createState() => _AnswerInputWidgetState();
}

class _AnswerInputWidgetState extends State<AnswerInputWidget> {
  static const _previewHeight = 56.0;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _advanceFocusNode = FocusNode();
  int? _lastReset;

  bool get _isKanaMode => widget.direction == AnswerDirection.askKana;

  String get _composed =>
      RomajiKanaComposer.compose(_controller.text, widget.script);

  @override
  void initState() {
    super.initState();
    _lastReset = widget.resetSignal;
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestInputFocus());
  }

  @override
  void didUpdateWidget(covariant AnswerInputWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.resetSignal != _lastReset) {
      _lastReset = widget.resetSignal;
      _controller.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) => _requestInputFocus());
    }
    if (widget.answered && !oldWidget.answered) {
      _focusNode.unfocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _advanceFocusNode.requestFocus();
      });
    }
    if (!widget.answered && oldWidget.answered) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _requestInputFocus());
    }
  }

  void _requestInputFocus() {
    if (mounted && !widget.answered) _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _advanceFocusNode.dispose();
    super.dispose();
  }

  void _submit(String value) {
    if (widget.answered) return;
    final payload =
        _isKanaMode ? RomajiKanaComposer.compose(value, widget.script) : value;
    widget.onSubmitted(payload);
  }

  KeyEventResult _onAdvanceKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final isEnter = event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!isEnter || !widget.answered) return KeyEventResult.ignored;
    widget.onAdvance?.call();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final composed = _composed;

    return Focus(
      focusNode: _advanceFocusNode,
      onKeyEvent: _onAdvanceKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _DirectionBadge(kanaMode: _isKanaMode),
            ),
          ),
          // Fixed-height kana preview — always reserved so typing never
          // shifts the field below. Shown in both romaji and kana modes.
          SizedBox(
            height: _previewHeight,
            child: Center(
              child: Text(
                composed,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: composed.isEmpty
                      ? theme.textTheme.headlineMedium?.color
                          ?.withValues(alpha: 0)
                      : null,
                ),
              ),
            ),
          ),
          if (!widget.answered)
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z']")),
              ],
              decoration: InputDecoration(
                hintText:
                    _isKanaMode ? '输入罗马音，自动转假名' : widget.hintText,
                border: const OutlineInputBorder(),
                errorText: widget.showWrong ? '答错了，再试一次' : null,
                errorBorder: widget.showWrong
                    ? const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      )
                    : null,
                focusedErrorBorder: widget.showWrong
                    ? const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: _submit,
            )
          else
            SizedBox(
              height: 56,
              child: Center(
                child: Icon(
                  widget.showWrong ? Icons.cancel : Icons.check_circle,
                  color: widget.showWrong ? Colors.red : Colors.green,
                  size: 32,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Read-only chip showing the required input kind for this question.
class _DirectionBadge extends StatelessWidget {
  final bool kanaMode;

  const _DirectionBadge({required this.kanaMode});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            kanaMode ? Icons.translate : Icons.abc,
            size: 14,
            color: theme.textTheme.bodySmall?.color,
          ),
          const SizedBox(width: 4),
          Text(
            kanaMode ? '输入日语假名' : '输入英文字母',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
