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
      onPressed: () {
        final settings = context.read<AppSettings>();
        context.read<LessonAudioPlayer>().playLine(
              voicePackId: settings.selectedVoicePackId,
              lineId: lineId,
            );
      },
    );
  }
}
