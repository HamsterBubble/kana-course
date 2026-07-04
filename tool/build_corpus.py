#!/usr/bin/env python3
"""Build app/assets/corpus/words.json and phrases.json from vocabulary tables.

Run from repository root:
  python tool/build_corpus.py
  python tool/build_spoken_lines.py
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

from corpus_vocab import (
    additional_common_phrases,
    additional_common_words,
    assert_coverage,
    expansion_hiragana_words,
    expansion_katakana_words,
    expansion_phrases,
    legacy_phrases,
    legacy_words,
)
from kana_registry import validate_carrier

REPO_ROOT = Path(__file__).resolve().parent.parent
CORPUS_DIR = REPO_ROOT / "app" / "assets" / "corpus"


def _dedupe(entries: list[dict]) -> list[dict]:
    by_id: dict[str, dict] = {}
    for entry in entries:
        entry_id = entry["id"]
        if entry_id in by_id:
            raise ValueError(f"Duplicate carrier id: {entry_id}")
        validate_carrier(entry)
        by_id[entry_id] = entry
    return [by_id[k] for k in sorted(by_id.keys())]


def build_words() -> list[dict]:
    return _dedupe(
        legacy_words()
        + expansion_hiragana_words()
        + expansion_katakana_words()
        + additional_common_words()
    )


def build_phrases() -> list[dict]:
    return _dedupe(legacy_phrases() + expansion_phrases() + additional_common_phrases())


def main() -> None:
    assert_coverage()
    words = build_words()
    phrases = build_phrases()

    words_path = CORPUS_DIR / "words.json"
    phrases_path = CORPUS_DIR / "phrases.json"
    words_path.write_text(
        json.dumps(words, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    phrases_path.write_text(
        json.dumps(phrases, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    print(
        f"Wrote {len(words)} word(s) to {words_path}",
        file=sys.stderr,
    )
    print(
        f"Wrote {len(phrases)} phrase(s) to {phrases_path}",
        file=sys.stderr,
    )


if __name__ == "__main__":
    main()
