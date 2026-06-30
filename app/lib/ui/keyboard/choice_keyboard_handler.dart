import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Captures ↑/↓ to move among choices and Enter to confirm or advance.
///
/// Wrap question screens so Learners can answer without a mouse.
class ChoiceKeyboardHandler extends StatefulWidget {
  final int choiceCount;
  final bool choicesEnabled;
  final bool canAdvance;

  /// When false, the handler listens for keys but does not steal focus
  /// from a sibling input field (e.g. romaji typing on the same screen).
  final bool captureFocus;

  /// When set, keyboard focus stays on this index (e.g. retry phase).
  final int? lockedFocusIndex;

  /// Bumps focus back to [lockedFocusIndex] or 0 when this changes.
  final int resetSignal;

  final ValueChanged<int> onConfirm;
  final VoidCallback? onAdvance;
  final Widget Function(BuildContext context, int focusedIndex) builder;

  const ChoiceKeyboardHandler({
    super.key,
    required this.choiceCount,
    required this.choicesEnabled,
    required this.canAdvance,
    required this.onConfirm,
    required this.builder,
    this.onAdvance,
    this.captureFocus = true,
    this.lockedFocusIndex,
    this.resetSignal = 0,
  });

  @override
  State<ChoiceKeyboardHandler> createState() => _ChoiceKeyboardHandlerState();
}

class _ChoiceKeyboardHandlerState extends State<ChoiceKeyboardHandler> {
  final _focusNode = FocusNode(skipTraversal: true);
  var _focusedIndex = 0;
  int? _lastReset;

  @override
  void initState() {
    super.initState();
    _lastReset = widget.resetSignal;
    _focusedIndex = _initialFocus();
    _scheduleRefocus();
  }

  @override
  void didUpdateWidget(covariant ChoiceKeyboardHandler oldWidget) {
    super.didUpdateWidget(oldWidget);
    final resetChanged = widget.resetSignal != _lastReset ||
        widget.choiceCount != oldWidget.choiceCount;
    if (resetChanged) {
      _lastReset = widget.resetSignal;
      _focusedIndex = _initialFocus();
    } else if (widget.lockedFocusIndex != oldWidget.lockedFocusIndex) {
      _focusedIndex = _initialFocus();
    }
    _clampFocus();

    if (resetChanged ||
        widget.choicesEnabled != oldWidget.choicesEnabled ||
        widget.canAdvance != oldWidget.canAdvance ||
        widget.captureFocus != oldWidget.captureFocus) {
      _scheduleRefocus();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  int _initialFocus() => widget.lockedFocusIndex ?? 0;

  void _clampFocus() {
    if (widget.choiceCount <= 0) {
      _focusedIndex = 0;
      return;
    }
    if (_focusedIndex >= widget.choiceCount) {
      _focusedIndex = widget.choiceCount - 1;
    }
  }

  void _scheduleRefocus() {
    if (!widget.captureFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.captureFocus) return;
      if (!widget.choicesEnabled && !widget.canAdvance) return;
      _focusNode.requestFocus();
    });
  }

  void _moveFocus(int delta) {
    if (!widget.choicesEnabled || widget.choiceCount <= 0) return;
    if (widget.lockedFocusIndex != null) {
      setState(() => _focusedIndex = widget.lockedFocusIndex!);
      return;
    }
    setState(() {
      _focusedIndex = (_focusedIndex + delta) % widget.choiceCount;
      if (_focusedIndex < 0) _focusedIndex += widget.choiceCount;
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !widget.captureFocus) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp) {
      _moveFocus(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _moveFocus(1);
      return KeyEventResult.handled;
    }

    final isEnter = key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    if (!isEnter) return KeyEventResult.ignored;

    if (widget.choicesEnabled && widget.choiceCount > 0) {
      widget.onConfirm(_focusedIndex);
      _scheduleRefocus();
      return KeyEventResult.handled;
    }
    if (widget.canAdvance) {
      widget.onAdvance?.call();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: widget.captureFocus,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: widget.builder(context, _focusedIndex),
    );
  }
}

/// Keeps [FilledButton] clicks working while preventing it from stealing
/// keyboard focus from [ChoiceKeyboardHandler].
class ChoiceOption extends StatelessWidget {
  final Widget child;

  const ChoiceOption({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      child: child,
    );
  }
}

/// Outline for the option currently highlighted by ↑/↓.
ButtonStyle? choiceKeyboardFocusStyle(BuildContext context, bool focused) {
  if (!focused) return null;
  return FilledButton.styleFrom(
    side: BorderSide(
      color: Theme.of(context).colorScheme.primary,
      width: 2,
    ),
  );
}
