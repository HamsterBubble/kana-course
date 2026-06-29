# Voice packs as bundled audio assets

Each VOICEVOX speaker the Learner can select is a **voice pack**: a complete set of pre-generated audio files for every spoken line in the curriculum, produced at build time and bundled under Flutter assets. Runtime never calls VOICEVOX. Voice selection picks which voice pack to play; switching speakers does not require network or a local VOICEVOX engine.

**Considered options:** runtime VOICEVOX via local HTTP (works on dev desktop only, not mobile); single default voice only; on-demand download of voice packs (rejected — local-only, no hosting).

**Consequences:** Adding a new VOICEVOX speaker multiplies audio asset size. The audio build script must generate all voice packs the app exposes. Default voice pack is 四国めたん ノーマル.
