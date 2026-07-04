import 'package:flutter/foundation.dart';

import '../audio/voice_pack.dart';
import '../data/settings_store.dart';

/// Learner-controlled settings shown to the UI. See CONTEXT.md.
class AppSettings extends ChangeNotifier {
  final SettingsStore _store;

  bool _showRomaji = false;
  String _selectedVoicePackId = VoicePackCatalog.defaultPackId;
  var _loaded = false;

  AppSettings(this._store);

  bool get showRomaji => _showRomaji;
  String get selectedVoicePackId => _selectedVoicePackId;
  VoicePack get selectedVoicePack =>
      VoicePackCatalog.byId(_selectedVoicePackId) ??
      VoicePackCatalog.defaultPack;

  Future<void> load() async {
    if (_loaded) return;
    final snapshot = await _store.load();
    _showRomaji = snapshot.showRomaji;
    _selectedVoicePackId = snapshot.selectedVoicePackId;
    _loaded = true;
    notifyListeners();
  }

  set showRomaji(bool value) {
    if (_showRomaji == value) return;
    _showRomaji = value;
    notifyListeners();
    _persist();
  }

  Future<void> setSelectedVoicePackId(String id) async {
    if (!VoicePackCatalog.isValid(id) || _selectedVoicePackId == id) return;
    _selectedVoicePackId = id;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    await _store.save(AppSettingsSnapshot(
      showRomaji: _showRomaji,
      selectedVoicePackId: _selectedVoicePackId,
    ));
  }
}
