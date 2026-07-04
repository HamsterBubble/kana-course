import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'desktop_audio_asset_path.dart';
import 'lesson_audio_paths.dart';
import 'native_audio_file_player.dart';

/// Plays Lesson audio from bundled voice pack assets via [just_audio].
class LessonAudioPlayer {
  AudioPlayer? _player;
  var _lastPlaybackNative = false;

  AudioPlayer get _justAudioPlayer => _player ??= AudioPlayer();

  Future<bool> playLine({
    required String voicePackId,
    required String lineId,
  }) async {
    try {
      await _startLine(voicePackId: voicePackId, lineId: lineId);
      return true;
    } catch (e) {
      // Audio asset may not be bundled yet — drills still work without sound.
      debugPrint('Audio playback failed for $voicePackId/$lineId: $e');
      return false;
    }
  }

  /// Plays a line and resolves when playback finishes. Does not throw.
  Future<bool> playLineToCompletion({
    required String voicePackId,
    required String lineId,
  }) async {
    try {
      final duration = await _startLine(
        voicePackId: voicePackId,
        lineId: lineId,
      );
      final timeout =
          (duration ?? const Duration(seconds: 5)) + const Duration(seconds: 2);
      if (_lastPlaybackNative) {
        await Future<void>.delayed(_nativeWaitDuration(duration));
        return true;
      }

      await _justAudioPlayer.playerStateStream
          .firstWhere(
            (state) => state.processingState == ProcessingState.completed,
          )
          .timeout(timeout);
      return true;
    } on TimeoutException {
      await _player?.stop();
      await stopNativeAudioFile();
      debugPrint('Audio playback timed out for $voicePackId/$lineId');
      return false;
    } catch (e) {
      debugPrint('Audio playback failed for $voicePackId/$lineId: $e');
      return false;
    }
  }

  Future<Duration?> _startLine({
    required String voicePackId,
    required String lineId,
  }) async {
    final assetPath = LessonAudioPaths.assetPath(
      voicePackId: voicePackId,
      lineId: lineId,
    );
    final filePath = desktopAudioAssetPath(assetPath);

    await _player?.stop();
    if (filePath != null && supportsNativeAudioFilePlayer) {
      _lastPlaybackNative = true;
      return playNativeAudioFile(filePath);
    }

    _lastPlaybackNative = false;
    await stopNativeAudioFile();
    final duration = await _justAudioPlayer.setAsset(assetPath);
    await _justAudioPlayer.play();
    return duration;
  }

  Future<void> dispose() async {
    await stopNativeAudioFile();
    await _player?.dispose();
  }

  Duration _nativeWaitDuration(Duration? duration) {
    if (duration == null || duration < const Duration(milliseconds: 900)) {
      return const Duration(milliseconds: 900);
    }
    return duration + const Duration(milliseconds: 150);
  }
}
