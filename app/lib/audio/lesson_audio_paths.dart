/// Resolves bundled voice pack asset paths. Pure Dart — testable without Flutter.
class LessonAudioPaths {
  /// Asset path for [lineId] in [voicePackId], e.g.
  /// `assets/audio/shikoku_metan_normal/line-001.mp3`.
  static String assetPath({
    required String voicePackId,
    required String lineId,
  }) =>
      'assets/audio/$voicePackId/$lineId.mp3';
}
