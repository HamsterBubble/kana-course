import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/answer_direction.dart';
import '../../domain/kana.dart';
import '../../domain/romaji_kana_composer.dart';
import '../../domain/word_answer_judge.dart';
import 'kana_answer_surface.dart';

/// Answer input for kana drills.
///
/// Romaji is typed in a slim field below; composed kana (or romaji) lives
/// in a fixed-height [KanaAnswerSurface] so layout stays stable while typing.
class AnswerInputWidget extends StatefulWidget {
  final AnswerDirection direction;
  final Script script;
  final Future<void> Function(String submitted) onSubmitted;
  final VoidCallback? onAdvance;
  final VoidCallback? onToggleChart;
  final Future<void> Function()? onPlayAudio;
  final bool answered;
  final bool showWrong;
  final int resetSignal;
  final String hintText;
  final CarrierAlignmentResult? alignment;
  final String? expectedKana;

  const AnswerInputWidget({
    super.key,
    required this.direction,
    required this.script,
    required this.onSubmitted,
    this.onAdvance,
    this.onToggleChart,
    this.onPlayAudio,
    this.answered = false,
    this.showWrong = false,
    this.resetSignal = 0,
    this.hintText = '回车提交',
    this.alignment,
    this.expectedKana,
  });

  @override
  State<AnswerInputWidget> createState() => _AnswerInputWidgetState();
}

class _AnswerInputWidgetState extends State<AnswerInputWidget> {
  static const _fieldRadius = 10.0;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _advanceFocusNode = FocusNode();
  int? _lastReset;
  var _submitting = false;

  bool get _isKanaMode => widget.direction == AnswerDirection.askKana;

  String get _composed =>
      RomajiKanaComposer.compose(_controller.text, widget.script);

  String get _surfaceText => _composed;

  @override
  void initState() {
    super.initState();
    _lastReset = widget.resetSignal;
    _focusNode.onKeyEvent = _onInputKey;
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
    _focusNode.onKeyEvent = null;
    _controller.dispose();
    _focusNode.dispose();
    _advanceFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit(String value) async {
    if (widget.answered || _submitting) return;
    final payload = _isKanaMode
        ? RomajiKanaComposer.compose(value, widget.script)
        : value;
    _submitting = true;
    try {
      await widget.onSubmitted(payload);
    } finally {
      _submitting = false;
    }
  }

  KeyEventResult _onInputKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.tab &&
        !widget.answered &&
        widget.onToggleChart != null) {
      widget.onToggleChart!();
      return KeyEventResult.handled;
    }
    if (_isAudioShortcut(event) &&
        !widget.answered &&
        widget.onPlayAudio != null) {
      unawaited(widget.onPlayAudio!());
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  bool _isAudioShortcut(KeyEvent event) =>
      event.logicalKey == LogicalKeyboardKey.backquote ||
      event.physicalKey == PhysicalKeyboardKey.backquote ||
      event.character == '`';

  KeyEventResult _onAdvanceKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final isEnter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!isEnter || !widget.answered) return KeyEventResult.ignored;
    widget.onAdvance?.call();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Focus(
      focusNode: _advanceFocusNode,
      onKeyEvent: _onAdvanceKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _DirectionBadge(kanaMode: _isKanaMode),
          ),
          const SizedBox(height: 10),
          KanaAnswerSurface(
            displayText: _surfaceText,
            isKanaMode: _isKanaMode,
            answered: widget.answered,
            showWrong: widget.showWrong,
            alignment: widget.alignment,
            expectedKana: widget.expectedKana,
          ),
          const SizedBox(height: 10),
          if (!widget.answered)
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z']")),
              ],
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: _isKanaMode ? '输入罗马音，自动转假名' : widget.hintText,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(_fieldRadius),
                  borderSide: BorderSide(
                    color: scheme.outline.withValues(alpha: 0.9),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(_fieldRadius),
                  borderSide: BorderSide(
                    color: scheme.outline.withValues(alpha: 0.9),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(_fieldRadius),
                  borderSide: BorderSide(color: scheme.primary, width: 1.5),
                ),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (value) => unawaited(_submit(value)),
            ),
        ],
      ),
    );
  }
}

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
