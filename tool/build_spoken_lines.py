#!/usr/bin/env python3
"""Build spoken_lines.json from kana registry, words, and phrases.

Output: app/assets/corpus/spoken_lines.json
Used by tool/generate_voice_pack.py for VOICEVOX synthesis.

Run from repository root:
  python tool/build_spoken_lines.py
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
CORPUS_DIR = REPO_ROOT / "app" / "assets" / "corpus"
KANA_REGISTRY = REPO_ROOT / "app" / "lib" / "domain" / "kana_registry.dart"
OUTPUT = CORPUS_DIR / "spoken_lines.json"

KANA_RE = re.compile(
    r"Kana\(id: '([^']+)', romaji: '[^']*', soundClass: [^,]+, script: _(?:hira|kata), "
    r"hiragana: '([^']*)', katakana: '([^']*)'",
)


def load_json_list(path: Path) -> list[dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, list):
        raise ValueError(f"{path}: expected JSON array")
    return data


def kana_lines_from_registry() -> dict[str, str]:
    text = KANA_REGISTRY.read_text(encoding="utf-8")
    lines: dict[str, str] = {}
    for match in KANA_RE.finditer(text):
        kana_id, hira, kata = match.group(1), match.group(2), match.group(3)
        if kana_id.startswith("hira-"):
            glyph = hira
        elif kana_id.startswith("kata-"):
            glyph = kata
        else:
            raise ValueError(f"Unexpected kana id prefix: {kana_id}")
        line_id = f"kana-{kana_id}"
        if line_id in lines and lines[line_id] != glyph:
            raise ValueError(f"Duplicate conflicting line {line_id}")
        lines[line_id] = glyph
    if not lines:
        raise ValueError(f"No kana entries parsed from {KANA_REGISTRY}")
    return lines


def carrier_lines(items: list[dict], prefix: str) -> dict[str, str]:
    lines: dict[str, str] = {}
    for item in items:
        entry_id = item["id"]
        kana = item["kana"]
        line_id = f"{prefix}-{entry_id}"
        if line_id in lines:
            raise ValueError(f"Duplicate line id {line_id}")
        lines[line_id] = kana
    return lines


def build_spoken_lines() -> dict[str, str]:
    merged: dict[str, str] = {}
    merged.update(kana_lines_from_registry())
    merged.update(carrier_lines(load_json_list(CORPUS_DIR / "words.json"), "word"))
    merged.update(carrier_lines(load_json_list(CORPUS_DIR / "phrases.json"), "phrase"))
    return dict(sorted(merged.items()))


def main() -> None:
    lines = build_spoken_lines()
    OUTPUT.write_text(
        json.dumps(lines, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"Wrote {len(lines)} spoken line(s) to {OUTPUT}", file=sys.stderr)


if __name__ == "__main__":
    main()
