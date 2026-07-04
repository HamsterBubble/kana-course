import 'dart:io';

String? desktopAudioAssetPath(String assetPath) {
  if (!Platform.isWindows) return null;

  final executable = File(Platform.resolvedExecutable);
  final runnerDir = executable.parent.path;
  final relativeAssetPath = assetPath.replaceAll('/', Platform.pathSeparator);
  final file = File(
    '$runnerDir${Platform.pathSeparator}data'
    '${Platform.pathSeparator}flutter_assets'
    '${Platform.pathSeparator}$relativeAssetPath',
  );

  return file.existsSync() ? file.path : null;
}
