import 'package:flutter/material.dart';

import '../../content/lesson_assembler.dart';
import '../../settings/app_settings.dart';
import '../keyboard/primary_action_keyboard.dart';
import '../widgets/audio_line_button.dart';
import 'package:provider/provider.dart';

class ExplanationScreen extends StatelessWidget {
  final List<ExplanationBlock> blocks;
  final VoidCallback onStartDrills;

  const ExplanationScreen({
    super.key,
    required this.blocks,
    required this.onStartDrills,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showRomaji = context.watch<AppSettings>().showRomaji;

    return PrimaryActionKeyboard(
      onAction: onStartDrills,
      enabled: true,
      child: Scaffold(
        appBar: AppBar(title: const Text('讲解')),
        body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final block in blocks) ...[
            switch (block) {
              HeadingBlock(:final text) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(text, style: theme.textTheme.titleLarge),
                ),
              ParagraphBlock(:final text) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(text, style: theme.textTheme.bodyLarge),
                ),
              KanaExampleBlock(
                :final glyph,
                :final romaji,
                :final note,
                :final audioLineId,
              ) =>
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          glyph,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontSize: 40,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (showRomaji)
                                Text(romaji, style: theme.textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text(note, style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                        AudioLineButton(lineId: audioLineId),
                      ],
                    ),
                  ),
                ),
              WordExampleBlock(
                :final kana,
                :final romaji,
                :final meaningZh,
              ) =>
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(kana, style: theme.textTheme.titleLarge),
                    subtitle: Text(
                      showRomaji ? '$romaji · $meaningZh' : meaningZh,
                    ),
                  ),
                ),
            },
          ],
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: onStartDrills,
            icon: const Icon(Icons.fitness_center),
            label: const Text('开始练习（Enter）'),
          ),
        ],
        ),
      ),
    );
  }
}
