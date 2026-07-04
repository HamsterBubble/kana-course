import 'package:characters/characters.dart';
import 'package:flutter/material.dart';

import '../../domain/word_answer_judge.dart';
import '../theme/app_theme.dart';

/// Textarea-like surface for live kana composition and post-answer review.
class KanaAnswerSurface extends StatelessWidget {
  final String displayText;
  final bool isKanaMode;
  final bool answered;
  final bool showWrong;
  final CarrierAlignmentResult? alignment;
  final String? expectedKana;

  const KanaAnswerSurface({
    super.key,
    required this.displayText,
    required this.isKanaMode,
    required this.answered,
    this.showWrong = false,
    this.alignment,
    this.expectedKana,
  });

  static const _minHeight = 128.0;
  static const _radius = 14.0;

  static const _errorFill = Color(0xFFFFF0EE);
  static const _errorBorder = Color(0xFFE05245);
  static const _successFill = Color(0xFFEEF6F0);
  static const _successBorder = Color(0xFF4F8F5C);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEmpty = displayText.isEmpty;

    final (fillColor, borderColor, borderWidth) = switch ((answered, showWrong)) {
      (true, true) => (_errorFill, _errorBorder, 2.5),
      (true, false) => (_successFill, _successBorder, 2.5),
      _ => (Colors.white, scheme.outline.withValues(alpha: 0.9), 1.0),
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      constraints: const BoxConstraints(minHeight: _minHeight),
      width: double.infinity,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: (showWrong && answered ? _errorBorder : Colors.black)
                .withValues(alpha: answered ? 0.14 : 0.04),
            blurRadius: answered ? 16 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Align(
              alignment: Alignment.topLeft,
              child: _buildContent(context),
            ),
          ),
          if (answered)
            Positioned(
              top: 10,
              right: 10,
              child: _StatusBadge(showWrong: showWrong),
            ),
          if (isEmpty && !answered)
            Positioned(
              left: 18,
              top: 16,
              child: Text(
                '输入的日语假名将显示在这里',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (answered && showWrong && expectedKana != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AlignedKanaText(
            submitted: displayText,
            expected: expectedKana!,
          ),
          const SizedBox(height: 12),
          Text(
            '正确答案：$expectedKana',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _successBorder,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      );
    }

    if (displayText.isEmpty) return const SizedBox.shrink();

    final style = Theme.of(context).textTheme.headlineMedium?.copyWith(
          height: 1.45,
          letterSpacing: 0.5,
          fontWeight: answered ? FontWeight.w600 : FontWeight.w500,
          color: switch ((answered, showWrong)) {
            (true, true) => _errorBorder,
            (true, false) => _successBorder,
            _ => AppTheme.ink,
          },
        );

    return Text(displayText, style: style);
  }
}

class _StatusBadge extends StatelessWidget {
  final bool showWrong;

  const _StatusBadge({required this.showWrong});

  @override
  Widget build(BuildContext context) {
    final color = showWrong ? KanaAnswerSurface._errorBorder : KanaAnswerSurface._successBorder;
    final icon = showWrong ? Icons.close_rounded : Icons.check_rounded;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.5),
      ),
      child: Icon(icon, size: 22, color: color),
    );
  }
}

class _AlignedKanaText extends StatelessWidget {
  final String submitted;
  final String expected;

  const _AlignedKanaText({
    required this.submitted,
    required this.expected,
  });

  @override
  Widget build(BuildContext context) {
    final submittedChars = submitted.characters.toList();
    final expectedChars = expected.characters.toList();
    final base = Theme.of(context).textTheme.headlineMedium?.copyWith(
          height: 1.45,
          letterSpacing: 0.5,
          fontWeight: FontWeight.w600,
        );

    return Wrap(
      spacing: 2,
      runSpacing: 4,
      children: [
        for (var i = 0; i < submittedChars.length; i++)
          Text(
            submittedChars[i],
            style: base?.copyWith(
              color: _isWrongAt(i, submittedChars, expectedChars)
                  ? KanaAnswerSurface._errorBorder
                  : KanaAnswerSurface._successBorder,
            ),
          ),
      ],
    );
  }

  bool _isWrongAt(int i, List<String> submitted, List<String> expected) {
    if (i >= expected.length) return true;
    if (i >= submitted.length) return true;
    return submitted[i] != expected[i];
  }
}
