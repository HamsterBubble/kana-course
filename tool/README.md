# Tooling

Developer-only scripts. Not invoked by the Learner app or CI.

## Voice pack generation (VOICEVOX)

Generates bundled MP3s under `app/assets/audio/{voice_pack_id}/` from every
`spokenLines` entry in the Content bundle (`app/assets/lessons/`).

Default voice pack: **shikoku_metan_normal** (四国めたん ノーマル, VOICEVOX speaker style id 2).

### Prerequisites

1. **Docker** — run VOICEVOX Engine locally:

   ```bash
   docker run --rm -p 127.0.0.1:50021:50021 voicevox/voicevox_engine:cpu-latest
   ```

2. **Python 3.10+** with dependencies:

   ```bash
   pip install -r tool/requirements.txt
   ```

3. **ffmpeg** on `PATH` — converts VOICEVOX WAV output to MP3 for Flutter assets.

### Generate audio

From the repository root:

```bash
python tool/generate_voice_pack.py
```

Options:

- `--voice-pack shikoku_metan_normal` — voice pack id (default)
- `--base-url http://127.0.0.1:50021` — VOICEVOX Engine URL
- `--force` — regenerate all lines even when MP3s already exist

The script is **idempotent**: existing MP3s are skipped unless `--force` is passed.

After generation, assets are already wired in `app/pubspec.yaml`:

```yaml
assets:
  - assets/audio/shikoku_metan_normal/
```

Commit generated MP3s before a release, or run this script on the release machine.

### Placeholder audio (no VOICEVOX)

The repo may ship silent placeholder MP3s so the app runs without VOICEVOX.
Replace them with real synthesis before release:

```bash
python tool/generate_voice_pack.py --force
```

### VOICEVOX credit

Audio synthesized with [VOICEVOX](https://voicevox.hiroshiba.jp/).

When publishing or sharing content that uses 四国めたん's voice library, credit:

**VOICEVOX:四国めたん**

See also `app/assets/audio/CREDITS.md` and the VOICEVOX voice library terms.
