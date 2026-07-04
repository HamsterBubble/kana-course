import 'package:flutter/services.dart';

import 'lesson_audio_paths.dart';

/// Checks whether a voice pack line exists in the Flutter asset bundle.
class AudioAvailability {
  AssetManifest? _manifest;

  Future<void> warmUp() async {
    _manifest ??= await AssetManifest.loadFromAssetBundle(rootBundle);
  }

  Future<bool> hasLine({
    required String voicePackId,
    required String lineId,
  }) async {
    await warmUp();
    final path = LessonAudioPaths.assetPath(
      voicePackId: voicePackId,
      lineId: lineId,
    );
    final assets = _manifest!.listAssets();
    return assets.contains(path);
  }
}
