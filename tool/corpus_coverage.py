#!/usr/bin/env python3
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
registry = (ROOT / "app/lib/domain/kana_registry.dart").read_text(encoding="utf-8")
ids = re.findall(r"id: '(hira-[^']+|kata-[^']+)'", registry)
corpus_dir = ROOT / "app/assets/corpus"
words = json.loads((corpus_dir / "words.json").read_text(encoding="utf-8"))
phrases = json.loads((corpus_dir / "phrases.json").read_text(encoding="utf-8"))

allk: set[str] = set()
for it in words + phrases:
    allk.update(it["kanaIds"])

hira_all = {i for i in ids if i.startswith("hira-")}
kata_all = {i for i in ids if i.startswith("kata-")}
missing_hira = sorted(hira_all - allk)
missing_kata = sorted(kata_all - allk)

print(f"registry: {len(ids)} kana ({len(hira_all)} hira, {len(kata_all)} kata)")
print(f"corpus: {len(words)} words, {len(phrases)} phrases")
print(f"corpus kana: {len(allk)} ({len(allk & hira_all)} hira, {len(allk & kata_all)} kata)")
print(f"missing: {len(missing_hira)} hira, {len(missing_kata)} kata")
print("missing hira:", ", ".join(missing_hira))
print("missing kata:", ", ".join(missing_kata))
