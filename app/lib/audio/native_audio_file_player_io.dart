import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

typedef _MciSendStringNative =
    Uint32 Function(
      Pointer<Utf16> command,
      Pointer<Utf16> returnString,
      Uint32 returnLength,
      IntPtr callback,
    );

typedef _MciSendStringDart =
    int Function(
      Pointer<Utf16> command,
      Pointer<Utf16> returnString,
      int returnLength,
      int callback,
    );

typedef _MciGetErrorStringNative =
    Int32 Function(Uint32 error, Pointer<Utf16> buffer, Uint32 bufferLength);

typedef _MciGetErrorStringDart =
    int Function(int error, Pointer<Utf16> buffer, int bufferLength);

final _winmm = Platform.isWindows ? DynamicLibrary.open('winmm.dll') : null;
final _mciSendString = _winmm
    ?.lookupFunction<_MciSendStringNative, _MciSendStringDart>(
      'mciSendStringW',
    );
final _mciGetErrorString = _winmm
    ?.lookupFunction<_MciGetErrorStringNative, _MciGetErrorStringDart>(
      'mciGetErrorStringW',
    );

String? _currentAlias;
var _nextAliasId = 0;

bool get supportsNativeAudioFilePlayer => Platform.isWindows;

Future<Duration?> playNativeAudioFile(String filePath) async {
  if (!supportsNativeAudioFilePlayer) return null;

  await stopNativeAudioFile();

  final alias = 'kana_audio_${_nextAliasId++}';
  final normalizedPath = filePath.replaceAll('"', '');

  _sendMci('open "$normalizedPath" type mpegvideo alias $alias');
  _currentAlias = alias;

  final duration = _statusDuration(alias);
  _sendMci('play $alias');

  return duration;
}

Future<void> stopNativeAudioFile() async {
  final alias = _currentAlias;
  _currentAlias = null;
  if (alias == null) return;

  try {
    _sendMci('stop $alias');
  } catch (_) {
    // The clip may already have finished.
  }
  try {
    _sendMci('close $alias');
  } catch (_) {
    // Closing a missing alias is harmless for our short one-shot clips.
  }
}

Duration? _statusDuration(String alias) {
  final buffer = calloc<Uint16>(64);
  try {
    final command = 'status $alias length'.toNativeUtf16();
    try {
      final code = _mciSendString!(command, buffer.cast<Utf16>(), 64, 0);
      if (code != 0) return null;
    } finally {
      calloc.free(command);
    }

    final millis = int.tryParse(buffer.cast<Utf16>().toDartString());
    return millis == null ? null : Duration(milliseconds: millis);
  } finally {
    calloc.free(buffer);
  }
}

void _sendMci(String commandText) {
  final command = commandText.toNativeUtf16();
  try {
    final code = _mciSendString!(command, nullptr, 0, 0);
    if (code != 0) {
      throw StateError('MCI command failed ($code): ${_errorText(code)}');
    }
  } finally {
    calloc.free(command);
  }
}

String _errorText(int code) {
  final getError = _mciGetErrorString;
  if (getError == null) return 'unknown error';

  final buffer = calloc<Uint16>(256);
  try {
    final ok = getError(code, buffer.cast<Utf16>(), 256);
    return ok == 0 ? 'unknown error' : buffer.cast<Utf16>().toDartString();
  } finally {
    calloc.free(buffer);
  }
}
