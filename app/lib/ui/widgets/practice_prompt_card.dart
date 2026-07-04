import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'pressable_scale.dart';

/// Elevated prompt card for practice questions — meaning, kana, audio target.
class PracticePromptCard extends StatelessWidget {
  final String label;
  final Widget body;
  final VoidCallback onPlayAudio;
  final String? romaji;
  final bool showRomaji;

  const PracticePromptCard({
    super.key,
    required this.label,
    required this.body,
    required this.onPlayAudio,
    this.romaji,
    this.showRomaji = false,
  });

  static const _outerRadius = 20.0;
  static const _innerRadius = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_outerRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LabelChip(label: label),
            const SizedBox(height: 14),
            PressableScale(
              onPressed: onPlayAudio,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.paper,
                  borderRadius: BorderRadius.circular(_innerRadius),
                ),
                child: body,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '点击或按 ` 听发音',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (showRomaji && romaji != null) ...[
              const SizedBox(height: 8),
              Text(
                romaji!,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  final String label;

  const _LabelChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.vermillion.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.vermillion,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
