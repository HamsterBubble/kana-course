# Audio credits

Practice audio is pre-generated from `app/assets/corpus/spoken_lines.json`
using [VOICEVOX](https://voicevox.hiroshiba.jp/) at build time. The Learner app
does not call VOICEVOX at runtime.

Regenerate the manifest with `python tool/build_spoken_lines.py`, then MP3s with
`python tool/generate_voice_pack.py` (see `tool/README.md`).

## 四国めたん ノーマル (`shikoku_metan_normal`)

Voice library: 四国めたん (Shikoku Metan), ノーマル style.

When publishing or sharing recordings that use this voice pack, include the credit:

**VOICEVOX:四国めたん**

Regenerate files with `python tool/generate_voice_pack.py` (see `tool/README.md`).
