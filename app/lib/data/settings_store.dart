/// Persists Learner settings (Romaji toggle, Voice selection).
abstract class SettingsStore {
  Future<AppSettingsSnapshot> load();
  Future<void> save(AppSettingsSnapshot snapshot);
}

/// Serializable settings state.
class AppSettingsSnapshot {
  final bool showRomaji;
  final String selectedVoicePackId;

  const AppSettingsSnapshot({
    this.showRomaji = false,
    required this.selectedVoicePackId,
  });
}

/// In-memory [SettingsStore] for tests.
class InMemorySettingsStore implements SettingsStore {
  AppSettingsSnapshot _snapshot;

  InMemorySettingsStore({AppSettingsSnapshot? initial})
      : _snapshot = initial ??
            const AppSettingsSnapshot(
              selectedVoicePackId: 'shikoku_metan_normal',
            );

  @override
  Future<AppSettingsSnapshot> load() async => _snapshot;

  @override
  Future<void> save(AppSettingsSnapshot snapshot) async {
    _snapshot = snapshot;
  }
}
