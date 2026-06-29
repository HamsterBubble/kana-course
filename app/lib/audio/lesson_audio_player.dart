import 'package:just_audio/just_audio.dart';

import 'lesson_audio_paths.dart';

/// Plays Lesson audio from bundled voice pack assets via [just_audio].
class LessonAudioPlayer {
  final AudioPlayer _player = AudioPlayer();

  Future<void> playLine({
    required String voicePackId,
    required String lineId,
  }) async {
    try {
      await _player.stop();
      await _player.setAsset(
        LessonAudioPaths.assetPath(voicePackId: voicePackId, lineId: lineId),
      );
      await _player.play();
    } catch (_) {
      // Audio asset may not be bundled yet — drills still work without sound.
    }
  }

  Future<void> dispose() => _player.dispose();
}
