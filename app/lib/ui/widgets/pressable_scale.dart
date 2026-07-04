import 'package:flutter/material.dart';

/// Tactile press feedback — scale to 0.96 on pointer down.
class PressableScale extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool enabled;

  const PressableScale({
    super.key,
    required this.onPressed,
    required this.child,
    this.enabled = true,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  var _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final child = AnimatedScale(
      scale: _pressed ? 0.96 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: widget.child,
    );

    if (!widget.enabled || widget.onPressed == null) return child;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) {
          _setPressed(false);
          widget.onPressed!();
        },
        onTapCancel: () => _setPressed(false),
        child: child,
      ),
    );
  }
}
