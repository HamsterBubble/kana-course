import 'package:hive_flutter/hive_flutter.dart';

import '../audio/voice_pack.dart';
import 'settings_store.dart';

/// Hive-backed [SettingsStore]. Works on Web (IndexedDB) and desktop.
class HiveSettingsStore implements SettingsStore {
  static const boxName = 'settings';
  static const snapshotKey = 'snapshot';

  Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<dynamic>(boxName);
    }
  }

  Box<dynamic> get _box => Hive.box<dynamic>(boxName);

  @override
  Future<AppSettingsSnapshot> load() async {
    final raw = _box.get(snapshotKey);
    if (raw == null) {
      return AppSettingsSnapshot(
        selectedVoicePackId: VoicePackCatalog.defaultPackId,
      );
    }
    if (raw is! Map) {
      throw FormatException('Corrupt settings snapshot in Hive');
    }
    final map = Map<String, dynamic>.from(raw);
    final voiceId = map['selectedVoicePackId'] as String? ??
        VoicePackCatalog.defaultPackId;
    return AppSettingsSnapshot(
      showRomaji: map['showRomaji'] as bool? ?? false,
      selectedVoicePackId: VoicePackCatalog.isValid(voiceId)
          ? voiceId
          : VoicePackCatalog.defaultPackId,
    );
  }

  @override
  Future<void> save(AppSettingsSnapshot snapshot) async {
    await _box.put(snapshotKey, {
      'showRomaji': snapshot.showRomaji,
      'selectedVoicePackId': snapshot.selectedVoicePackId,
    });
  }
}
