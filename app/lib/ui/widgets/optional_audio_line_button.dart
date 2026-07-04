import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../audio/audio_availability.dart';
import '../../audio/lesson_audio_player.dart';
import '../../settings/app_settings.dart';

/// Plays a bundled line when the MP3 exists; hidden otherwise.
class OptionalAudioLineButton extends StatefulWidget {
  final String lineId;
  final AudioAvailability availability;

  const OptionalAudioLineButton({
    super.key,
    required this.lineId,
    required this.availability,
  });

  @override
  State<OptionalAudioLineButton> createState() =>
      _OptionalAudioLineButtonState();
}

class _OptionalAudioLineButtonState extends State<OptionalAudioLineButton> {
  bool? _available;

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void didUpdateWidget(covariant OptionalAudioLineButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lineId != widget.lineId) {
      _check();
    }
  }

  Future<void> _check() async {
    final settings = context.read<AppSettings>();
    final ok = await widget.availability.hasLine(
      voicePackId: settings.selectedVoicePackId,
      lineId: widget.lineId,
    );
    if (mounted) setState(() => _available = ok);
  }

  @override
  Widget build(BuildContext context) {
    if (_available != true) return const SizedBox.shrink();

    return IconButton.filledTonal(
      icon: const Icon(Icons.volume_up),
      tooltip: '播放',
      onPressed: () async {
        final settings = context.read<AppSettings>();
        final played = await context.read<LessonAudioPlayer>().playLine(
          voicePackId: settings.selectedVoicePackId,
          lineId: widget.lineId,
        );
        if (!played && context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('无法播放音频：${widget.lineId}')));
        }
      },
    );
  }
}
