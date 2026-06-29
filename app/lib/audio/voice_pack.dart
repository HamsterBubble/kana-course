/// One bundled VOICEVOX voice pack. See CONTEXT.md and ADR-0002.
class VoicePack {
  final String id;
  final String displayName;

  const VoicePack({required this.id, required this.displayName});
}

/// Bundled voice packs exposed in Voice selection.
class VoicePackCatalog {
  static const defaultPackId = 'shikoku_metan_normal';

  static const packs = <VoicePack>[
    VoicePack(id: defaultPackId, displayName: '四国めたん ノーマル'),
  ];

  static VoicePack get defaultPack =>
      packs.firstWhere((p) => p.id == defaultPackId);

  static VoicePack? byId(String id) {
    for (final pack in packs) {
      if (pack.id == id) return pack;
    }
    return null;
  }

  static bool isValid(String id) => byId(id) != null;
}
