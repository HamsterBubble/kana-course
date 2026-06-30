import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Listens for Enter and activates [onAction] when enabled.
class PrimaryActionKeyboard extends StatelessWidget {
  final bool enabled;
  final VoidCallback onAction;
  final Widget child;

  const PrimaryActionKeyboard({
    super.key,
    required this.enabled,
    required this.onAction,
    required this.child,
  });

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !enabled) return KeyEventResult.ignored;
    final isEnter = event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!isEnter) return KeyEventResult.ignored;
    onAction();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: child,
    );
  }
}
