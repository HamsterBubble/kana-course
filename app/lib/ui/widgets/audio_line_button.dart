import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../audio/lesson_audio_player.dart';
import '../../settings/app_settings.dart';

/// Plays a bundled spoken line from the active voice pack.
class AudioLineButton extends StatelessWidget {
  final String lineId;

  const AudioLineButton({super.key, required this.lineId});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      icon: const Icon(Icons.volume_up),
      tooltip: '播放',
      onPressed: () async {
        final settings = context.read<AppSettings>();
        final played = await context.read<LessonAudioPlayer>().playLine(
          voicePackId: settings.selectedVoicePackId,
          lineId: lineId,
        );
        if (!played && context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('无法播放音频：$lineId')));
        }
      },
    );
  }
}
