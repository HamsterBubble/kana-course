"""Parse kana ids and glyphs from kana_registry.dart."""

from __future__ import annotations

import re
from functools import lru_cache
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
KANA_REGISTRY = REPO_ROOT / "app" / "lib" / "domain" / "kana_registry.dart"

KANA_RE = re.compile(
    r"Kana\(id: '([^']+)', romaji: '([^']*)', soundClass: [^,]+, script: _(?:hira|kata), "
    r"hiragana: '([^']*)', katakana: '([^']*)'",
)


@lru_cache(maxsize=1)
def load_registry() -> dict[str, dict[str, str]]:
    text = KANA_REGISTRY.read_text(encoding="utf-8")
    registry: dict[str, dict[str, str]] = {}
    for match in KANA_RE.finditer(text):
        kana_id, romaji, hira, kata = match.groups()
        registry[kana_id] = {
            "romaji": romaji,
            "hiragana": hira,
            "katakana": kata,
        }
    if not registry:
        raise ValueError(f"No kana parsed from {KANA_REGISTRY}")
    return registry


def glyph_for_id(kana_id: str) -> str:
    entry = load_registry()[kana_id]
    if kana_id.startswith("hira-"):
        return entry["hiragana"]
    if kana_id.startswith("kata-"):
        return entry["katakana"]
    raise ValueError(f"Unknown kana id prefix: {kana_id}")


def all_kana_ids() -> list[str]:
    return sorted(load_registry().keys())


def hiragana_ids() -> list[str]:
    return [kid for kid in all_kana_ids() if kid.startswith("hira-")]


def katakana_ids() -> list[str]:
    return [kid for kid in all_kana_ids() if kid.startswith("kata-")]


def kana_from_ids(kana_ids: list[str]) -> str:
    return "".join(glyph_for_id(kid) for kid in kana_ids)


def validate_carrier(entry: dict) -> None:
    expected = kana_from_ids(entry["kanaIds"])
    if entry["kana"] != expected:
        raise ValueError(
            f"{entry['id']}: kana {entry['kana']!r} != joined glyphs {expected!r} "
            f"from {entry['kanaIds']}"
        )
