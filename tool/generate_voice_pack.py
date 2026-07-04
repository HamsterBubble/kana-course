#!/usr/bin/env python3
"""Generate bundled voice pack MP3s from spoken_lines.json.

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
SPOKEN_LINES = REPO_ROOT / "app" / "assets" / "corpus" / "spoken_lines.json"
AUDIO_ROOT = REPO_ROOT / "app" / "assets" / "audio"

# VOICEVOX default volumeScale is 1.0; bundled assets are boosted for practice playback.
DEFAULT_VOLUME_SCALE = 1.5

VOICE_PACKS: dict[str, dict[str, object]] = {
    "shikoku_metan_normal": {
        "display_name": "四国めたん ノーマル",
        "speaker_name": "四国めたん",
        "style_name": "ノーマル",
        "fallback_speaker_id": 2,
    },
}


def load_spoken_lines() -> dict[str, str]:
    if not SPOKEN_LINES.exists():
        raise FileNotFoundError(
            f"{SPOKEN_LINES} not found. Run: python tool/build_spoken_lines.py"
        )
    data = json.loads(SPOKEN_LINES.read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError(f"{SPOKEN_LINES}: expected JSON object")
    return {str(k): str(v) for k, v in data.items()}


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


def synthesize_wav(
    base_url: str,
    speaker_id: int,
    text: str,
    *,
    volume_scale: float = DEFAULT_VOLUME_SCALE,
) -> bytes:
    query_response = requests.post(
        f"{base_url}/audio_query",
        params={"speaker": speaker_id, "text": text},
        timeout=60,
    )
    query_response.raise_for_status()
    query = query_response.json()
    query["volumeScale"] = volume_scale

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
        try:
            import imageio_ffmpeg

            ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
        except ImportError as exc:
            raise RuntimeError(
                "ffmpeg not found on PATH. Install ffmpeg or run "
                "`pip install -r tool/requirements.txt` to use imageio-ffmpeg."
            ) from exc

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
    only_prefix: str | None,
    volume_scale: float,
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
    if only_prefix:
        lines = {k: v for k, v in lines.items() if k.startswith(only_prefix)}

    print(
        f"Generating {voice_pack_id} ({config['display_name']}) "
        f"with speaker={speaker_id}, volumeScale={volume_scale}, "
        f"{len(lines)} line(s)"
    )

    created = 0
    skipped = 0
    for line_id, text in lines.items():
        mp3_path = out_dir / f"{line_id}.mp3"
        if mp3_path.exists() and not force:
            skipped += 1
            continue

        print(f"  synth {line_id}: {text!r}")
        wav_bytes = synthesize_wav(
            base_url, speaker_id, text, volume_scale=volume_scale
        )
        wav_to_mp3(wav_bytes, mp3_path)
        created += 1

    print(f"Done. Created {created}, skipped {skipped}. Output: {out_dir}")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Generate voice pack MP3s from spoken_lines.json."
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
        "--only",
        metavar="PREFIX",
        help="Only lines whose id starts with PREFIX (e.g. word-, phrase-)",
    )
    parser.add_argument(
        "--volume",
        type=float,
        default=DEFAULT_VOLUME_SCALE,
        metavar="SCALE",
        help=(
            "VOICEVOX volumeScale multiplier "
            f"(default: {DEFAULT_VOLUME_SCALE})"
        ),
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="List spoken lines that would be synthesized, then exit",
    )
    args = parser.parse_args()

    if args.dry_run:
        for line_id, text in load_spoken_lines().items():
            if args.only and not line_id.startswith(args.only):
                continue
            print(f"{line_id}\t{text}")
        return

    try:
        generate_pack(
            args.voice_pack,
            base_url=args.base_url.rstrip("/"),
            force=args.force,
            only_prefix=args.only,
            volume_scale=args.volume,
        )
    except requests.RequestException as exc:
        raise SystemExit(
            "VOICEVOX Engine request failed. Is Docker running?\n"
            "  docker run --rm -p 127.0.0.1:50021:50021 voicevox/voicevox_engine:cpu-latest\n"
            f"Details: {exc}"
        ) from exc


if __name__ == "__main__":
    main()
