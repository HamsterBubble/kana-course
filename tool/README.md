# Tooling

Developer-only scripts. Not invoked by the Learner app or CI.

## Corpus build

`app/assets/corpus/words.json` and `phrases.json` are generated from
vocabulary tables in `tool/corpus_vocab.py`. Regenerate when adding carriers
or fixing kana coverage:

```bash
python tool/build_corpus.py
python tool/build_spoken_lines.py
```

Coverage check:

```bash
python tool/corpus_coverage.py
```

## Spoken lines manifest

`app/assets/corpus/spoken_lines.json` maps stable line ids to Japanese text for
VOICEVOX synthesis. Regenerate whenever kana registry, `words.json`, or
`phrases.json` change:

```bash
python tool/build_spoken_lines.py
```

Line id convention:

- `kana-{kanaId}` — single kana glyph (hiragana or katakana entry)
- `word-{id}` — word kana from `words.json`
- `phrase-{id}` — phrase kana from `phrases.json`

## Voice pack generation (VOICEVOX)

Generates bundled MP3s under `app/assets/audio/{voice_pack_id}/` from
`spoken_lines.json`.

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
python tool/build_spoken_lines.py
python tool/generate_voice_pack.py
```

Options:

- `--voice-pack shikoku_metan_normal` — voice pack id (default)
- `--base-url http://127.0.0.1:50021` — VOICEVOX Engine URL
- `--force` — regenerate all lines even when MP3s already exist
- `--only word-` — prefix filter (e.g. words only)
- `--volume 1.5` — VOICEVOX `volumeScale` (default `1.5`, engine default is `1.0`)

The script is **idempotent**: existing MP3s are skipped unless `--force` is passed.

After generation, assets are already wired in `app/pubspec.yaml`:

```yaml
assets:
  - assets/audio/shikoku_metan_normal/
```

Commit generated MP3s before a release, or run this script on the release machine.

### Placeholder audio (no VOICEVOX)

The app runs without bundled MP3s: kana prompts still show a play button (playback
fails silently); word/phrase play buttons appear only when the asset exists.

Replace placeholders with real synthesis before release:

```bash
python tool/build_spoken_lines.py
python tool/generate_voice_pack.py --force
```

### VOICEVOX credit

Audio synthesized with [VOICEVOX](https://voicevox.hiroshiba.jp/).

When publishing or sharing content that uses 四国めたん's voice library, credit:

**VOICEVOX:四国めたん**

See also `app/assets/audio/CREDITS.md` and the VOICEVOX voice library terms.
