#!/usr/bin/env python3
"""Generate bundled voice pack MP3s from Content bundle spoken lines.

Calls a local VOICEVOX Engine (Docker on the developer machine):
  POST /audio_query  -> POST /synthesis (WAV)
Then converts WAV to MP3 with ffmpeg.

Not invoked by the Learner app or CI. See tool/README.md.

Credit: Audio generated with VOICEVOX. When publishing content that uses
四国めたん, credit "VOICEVOX:四国めたん" per the VOICEVOX voice library terms.
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import requests

REPO_ROOT = Path(__file__).resolve().parent.parent
LESSONS_DIR = REPO_ROOT / "app" / "assets" / "lessons"
AUDIO_ROOT = REPO_ROOT / "app" / "assets" / "audio"

VOICE_PACKS: dict[str, dict[str, object]] = {
    "shikoku_metan_normal": {
        "display_name": "四国めたん ノーマル",
        "speaker_name": "四国めたん",
        "style_name": "ノーマル",
        "fallback_speaker_id": 2,
    },
}


def load_spoken_lines() -> dict[str, str]:
    """Collect lineId -> Japanese text from all lessons in index.json."""
    index_path = LESSONS_DIR / "index.json"
    index = json.loads(index_path.read_text(encoding="utf-8"))

    lines: dict[str, str] = {}
    for entry in index.get("lessons", []):
        rel_path = entry.get("path", "")
        lesson_file = REPO_ROOT / "app" / rel_path
        if not lesson_file.exists():
            raise FileNotFoundError(f"Lesson file not found: {lesson_file}")

        lesson = json.loads(lesson_file.read_text(encoding="utf-8"))
        spoken = lesson.get("spokenLines", {})
        if not isinstance(spoken, dict):
            raise ValueError(f"{lesson_file}: spokenLines must be an object")

        for line_id, text in spoken.items():
            text = str(text)
            if line_id in lines and lines[line_id] != text:
                raise ValueError(
                    f"Conflicting text for {line_id}: "
                    f"{lines[line_id]!r} vs {text!r}"
                )
            lines[line_id] = text

    return dict(sorted(lines.items()))


def resolve_speaker_id(
    base_url: str,
    speaker_name: str,
    style_name: str,
    fallback: int,
) -> int:
    try:
        response = requests.get(f"{base_url}/speakers", timeout=10)
        response.raise_for_status()
    except requests.RequestException as exc:
        print(
            f"Warning: could not fetch /speakers ({exc}); "
            f"using fallback speaker id {fallback}",
            file=sys.stderr,
        )
        return fallback

    for speaker in response.json():
        if speaker.get("name") != speaker_name:
            continue
        for style in speaker.get("styles", []):
            if style.get("name") == style_name:
                return int(style["id"])

    print(
        f"Warning: {speaker_name} / {style_name} not found; "
        f"using fallback speaker id {fallback}",
        file=sys.stderr,
    )
    return fallback


def synthesize_wav(base_url: str, speaker_id: int, text: str) -> bytes:
    query_response = requests.post(
        f"{base_url}/audio_query",
        params={"speaker": speaker_id, "text": text},
        timeout=60,
    )
    query_response.raise_for_status()
    query = query_response.json()

    synth_response = requests.post(
        f"{base_url}/synthesis",
        params={"speaker": speaker_id},
        json=query,
        timeout=120,
    )
    synth_response.raise_for_status()
    return synth_response.content


def wav_to_mp3(wav_bytes: bytes, mp3_path: Path) -> None:
    ffmpeg = shutil.which("ffmpeg")
    if ffmpeg is None:
        raise RuntimeError(
            "ffmpeg not found on PATH. Install ffmpeg to convert WAV to MP3."
        )

    with tempfile.TemporaryDirectory() as tmp:
        wav_path = Path(tmp) / "line.wav"
        wav_path.write_bytes(wav_bytes)
        subprocess.run(
            [ffmpeg, "-y", "-loglevel", "error", "-i", str(wav_path), str(mp3_path)],
            check=True,
        )


def generate_pack(
    voice_pack_id: str,
    *,
    base_url: str,
    force: bool,
) -> None:
    if voice_pack_id not in VOICE_PACKS:
        known = ", ".join(sorted(VOICE_PACKS))
        raise SystemExit(f"Unknown voice pack {voice_pack_id!r}. Known: {known}")

    config = VOICE_PACKS[voice_pack_id]
    out_dir = AUDIO_ROOT / voice_pack_id
    out_dir.mkdir(parents=True, exist_ok=True)

    speaker_id = resolve_speaker_id(
        base_url,
        str(config["speaker_name"]),
        str(config["style_name"]),
        int(config["fallback_speaker_id"]),
    )
    lines = load_spoken_lines()

    print(
        f"Generating {voice_pack_id} ({config['display_name']}) "
        f"with speaker={speaker_id}, {len(lines)} line(s)"
    )

    for line_id, text in lines.items():
        mp3_path = out_dir / f"{line_id}.mp3"
        if mp3_path.exists() and not force:
            print(f"  skip {line_id} (already exists)")
            continue

        print(f"  synth {line_id}: {text!r}")
        wav_bytes = synthesize_wav(base_url, speaker_id, text)
        wav_to_mp3(wav_bytes, mp3_path)

    print(f"Done. Output: {out_dir}")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Generate voice pack MP3s from Content bundle spoken lines."
    )
    parser.add_argument(
        "--voice-pack",
        default="shikoku_metan_normal",
        help="Voice pack id (default: shikoku_metan_normal)",
    )
    parser.add_argument(
        "--base-url",
        default="http://127.0.0.1:50021",
        help="VOICEVOX Engine base URL (default: http://127.0.0.1:50021)",
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Regenerate MP3s even when output files already exist",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="List spoken lines that would be synthesized, then exit",
    )
    args = parser.parse_args()

    if args.dry_run:
        for line_id, text in load_spoken_lines().items():
            print(f"{line_id}\t{text}")
        return

    try:
        generate_pack(
            args.voice_pack,
            base_url=args.base_url.rstrip("/"),
            force=args.force,
        )
    except requests.RequestException as exc:
        raise SystemExit(
            "VOICEVOX Engine request failed. Is Docker running?\n"
            "  docker run --rm -p 127.0.0.1:50021:50021 voicevox/voicevox_engine:cpu-latest\n"
            f"Details: {exc}"
        ) from exc


if __name__ == "__main__":
    main()
