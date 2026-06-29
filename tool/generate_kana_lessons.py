#!/usr/bin/env python3
"""Generate hiragana and katakana lesson JSON files for the Content bundle."""

from __future__ import annotations

import json
import random
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
LESSONS_DIR = REPO_ROOT / "app" / "assets" / "lessons"

# (hiragana, katakana, romaji, chinese note)
GOJUON_ROWS: list[tuple[str, list[tuple[str, str, str, str]]]] = [
    (
        "あ行",
        [
            ("あ", "ア", "a", "嘴张大，类似中文「啊」"),
            ("い", "イ", "i", "嘴角往两侧拉，类似中文「衣」"),
            ("う", "ウ", "u", "嘴唇向前突出，发音比中文「乌」更轻"),
            ("え", "エ", "e", "嘴自然张开，类似英文 bed 里的 e"),
            ("お", "オ", "o", "嘴唇收圆，类似中文「哦」"),
        ],
    ),
    (
        "か行",
        [
            ("か", "カ", "ka", "形状像力字加一撇，清音气流较强"),
            ("き", "キ", "ki", "上部像「キ」的钥匙形，记作 key"),
            ("く", "ク", "ku", "形状像开口的嘴巴"),
            ("け", "ケ", "ke", "形似「ケ」的剑（けん）"),
            ("こ", "コ", "ko", "两笔像角落的框"),
        ],
    ),
    (
        "さ行",
        [
            ("さ", "サ", "sa", "像一个人坐着挥手"),
            ("し", "シ", "shi", "片假名像吸管；平假名像「し」的尾巴"),
            ("す", "ス", "su", "平假名像游动的鱼"),
            ("せ", "セ", "se", "片假名像「セ」的节（せつ）"),
            ("そ", "ソ", "so", "片假名两笔，像「ソ」的索"),
        ],
    ),
    (
        "た行",
        [
            ("た", "タ", "ta", "片假名像「タ」的塔尖"),
            ("ち", "チ", "chi", "发音接近「qi」但更轻"),
            ("つ", "ツ", "tsu", "片假名三点像水滴；发音类似「茨」"),
            ("て", "テ", "te", "像桌子（てーぶる）的一角"),
            ("と", "ト", "to", "片假名像「ト」的刀锋"),
        ],
    ),
    (
        "な行",
        [
            ("な", "ナ", "na", "片假名像十字架加一横"),
            ("に", "ニ", "ni", "两横像「二」"),
            ("ぬ", "ヌ", "nu", "平假名像麻花绳"),
            ("ね", "ネ", "ne", "片假名像根（ね）的交叉"),
            ("の", "ノ", "no", "片假名一笔斜撇，最简洁"),
        ],
    ),
    (
        "は行",
        [
            ("は", "ハ", "ha", "作助词时读 wa"),
            ("ひ", "ヒ", "hi", "片假名像「ヒ」的火花"),
            ("ふ", "フ", "fu", "嘴唇轻吹，介于 fu 和 hu 之间"),
            ("へ", "ヘ", "he", "形状像山峰"),
            ("ほ", "ホ", "ho", "片假名像「ホ」的帆"),
        ],
    ),
    (
        "ま行",
        [
            ("ま", "マ", "ma", "片假名像「マ」的抹"),
            ("み", "ミ", "mi", "三横像「三」"),
            ("む", "ム", "mu", "片假名像牛的角"),
            ("め", "メ", "me", "片假名像「メ」的目"),
            ("も", "モ", "mo", "片假名像「モ」的模"),
        ],
    ),
    (
        "や行",
        [
            ("や", "ヤ", "ya", "这一行只有三个假名"),
            ("ゆ", "ユ", "yu", "片假名像「ユ」的弓"),
            ("よ", "ヨ", "yo", "片假名像「ヨ」的世"),
        ],
    ),
    (
        "ら行",
        [
            ("ら", "ラ", "ra", "日语 r 介于 l 和 r 之间，舌尖轻弹"),
            ("り", "リ", "ri", "两竖像「リ」的利"),
            ("る", "ル", "ru", "片假名像「ル」的路"),
            ("れ", "レ", "re", "片假名像「レ」的礼"),
            ("ろ", "ロ", "ro", "片假名像「ロ」的口"),
        ],
    ),
    (
        "わ行",
        [
            ("わ", "ワ", "wa", "わ 行只剩わ、を、ん三个常用字"),
            ("を", "ヲ", "wo", "多作助词，发音接近 o"),
            ("ん", "ン", "n", "唯一不能单独成音节的假名"),
        ],
    ),
]

ROW_SLUGS = [
    "a",
    "ka",
    "sa",
    "ta",
    "na",
    "ha",
    "ma",
    "ya",
    "ra",
    "wa",
]

RNG = random.Random(42)


def _shuffled_choices(answer: str, pool: list[str], count: int = 4) -> tuple[list[str], int]:
    others = [c for c in pool if c != answer]
    RNG.shuffle(others)
    choices = [answer] + others[: count - 1]
    RNG.shuffle(choices)
    return choices, choices.index(answer)


def _lesson_for_row(
    *,
    script: str,
    order: int,
    row_index: int,
    row_label: str,
    row_slug: str,
    cells: list[tuple[str, str, str, str]],
) -> dict:
    prefix = "hira" if script == "hiragana" else "kata"
    lesson_id = f"{prefix}-{row_index:02d}"
    kana_list = [c[0] if script == "hiragana" else c[1] for c in cells]
    title = " ".join(kana_list)

    blocks: list[dict] = [
        {"kind": "heading", "text": f"{row_label}（{'平假名' if script == 'hiragana' else '片假名'}）"},
        {
            "kind": "paragraph",
            "text": (
                f"这一课学习 {row_label} 的{'平假名' if script == 'hiragana' else '片假名'}。"
                "先看清字形，再听发音，最后在练习中巩固。"
            ),
        },
    ]

    spoken: dict[str, str] = {}
    review_items: list[dict] = []

    for i, (hira, kata, romaji, note) in enumerate(cells):
        kana = hira if script == "hiragana" else kata
        line_id = f"line-{i + 1:03d}"
        spoken[line_id] = kana
        blocks.append(
            {
                "kind": "example",
                "japanese": kana,
                "romaji": romaji,
                "note": note,
                "lineId": line_id,
            }
        )
        review_items.append(
            {
                "id": f"{lesson_id}-{romaji}",
                "prompt": kana,
                "romaji": romaji,
            }
        )

    drills: list[dict] = []
    for i, kana in enumerate(kana_list):
        line_id = f"line-{i + 1:03d}"
        choices, answer_index = _shuffled_choices(kana, kana_list)
        drills.append(
            {
                "kind": "listening",
                "prompt": "听到的假名是？",
                "audioLineId": line_id,
                "choices": choices,
                "answerIndex": answer_index,
            }
        )
        romaji = cells[i][2]
        choices2, answer_index2 = _shuffled_choices(kana, kana_list)
        drills.append(
            {
                "kind": "recognition",
                "prompt": f"哪个读作 {romaji}？",
                "choices": choices2,
                "answerIndex": answer_index2,
            }
        )

    check_questions: list[dict] = []
    for qi, kana in enumerate(kana_list):
        choices, answer_index = _shuffled_choices(kana, kana_list, count=min(4, len(kana_list)))
        check_questions.append(
            {
                "id": f"q{qi + 1}",
                "prompt": f"哪个是「{kana}」？",
                "choices": choices,
                "answerIndex": answer_index,
            }
        )

    return {
        "id": lesson_id,
        "order": order,
        "title": title,
        "explanation": {"blocks": blocks},
        "drills": drills,
        "check": {"questions": check_questions},
        "spokenLines": spoken,
        "reviewItems": review_items,
    }


def _review_lesson(*, script: str, order: int, all_cells: list[tuple[str, str, str, str]]) -> dict:
    prefix = "hira" if script == "hiragana" else "kata"
    lesson_id = f"{prefix}-review"
    kana_list = [c[0] if script == "hiragana" else c[1] for c in all_cells]
    label = "平假名" if script == "hiragana" else "片假名"

    blocks: list[dict] = [
        {"kind": "heading", "text": f"{label}总复习"},
        {
            "kind": "paragraph",
            "text": (
                f"本课不引入新假名，只复习已学过的全部 {label}。"
                "在练习和测验中随机辨认字形与读音，打牢五十音基础。"
            ),
        },
        {
            "kind": "paragraph",
            "text": f"共 {len(kana_list)} 个假名：" + " ".join(kana_list),
        },
    ]

    review_items = [
        {
            "id": f"{lesson_id}-{cells[2]}",
            "prompt": cells[0] if script == "hiragana" else cells[1],
            "romaji": cells[2],
        }
        for cells in all_cells
    ]

    drills: list[dict] = []
    sample = all_cells[:]
    RNG.shuffle(sample)
    for i, cells in enumerate(sample[:8]):
        kana = cells[0] if script == "hiragana" else cells[1]
        romaji = cells[2]
        choices, answer_index = _shuffled_choices(kana, kana_list)
        if i % 2 == 0:
            drills.append(
                {
                    "kind": "recognition",
                    "prompt": f"哪个是「{kana}」？",
                    "choices": choices,
                    "answerIndex": answer_index,
                }
            )
        else:
            drills.append(
                {
                    "kind": "recognition",
                    "prompt": f"哪个读作 {romaji}？",
                    "choices": choices,
                    "answerIndex": answer_index,
                }
            )

    check_questions: list[dict] = []
    RNG.shuffle(sample)
    for qi, cells in enumerate(sample[:8]):
        kana = cells[0] if script == "hiragana" else cells[1]
        choices, answer_index = _shuffled_choices(kana, kana_list)
        check_questions.append(
            {
                "id": f"q{qi + 1}",
                "prompt": f"哪个是「{kana}」？",
                "choices": choices,
                "answerIndex": answer_index,
            }
        )

    return {
        "id": lesson_id,
        "order": order,
        "title": f"{label}总复习",
        "explanation": {"blocks": blocks},
        "drills": drills,
        "check": {"questions": check_questions},
        "spokenLines": {},
        "reviewItems": review_items,
    }


def main() -> None:
    LESSONS_DIR.mkdir(parents=True, exist_ok=True)
    index_entries: list[dict] = []
    order = 1

    all_hira: list[tuple[str, str, str, str]] = []
    for row_index, (row_label, cells, slug) in enumerate(
        zip(
            [r[0] for r in GOJUON_ROWS],
            [r[1] for r in GOJUON_ROWS],
            ROW_SLUGS,
        ),
        start=1,
    ):
        all_hira.extend(cells)
        lesson = _lesson_for_row(
            script="hiragana",
            order=order,
            row_index=row_index,
            row_label=row_label,
            row_slug=slug,
            cells=cells,
        )
        path = LESSONS_DIR / f"hira-{order:02d}.json"
        path.write_text(json.dumps(lesson, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        index_entries.append({"id": lesson["id"], "path": f"assets/lessons/{path.name}"})
        order += 1

    hira_review = _review_lesson(script="hiragana", order=order, all_cells=all_hira)
    hira_review_path = LESSONS_DIR / "hira-review.json"
    hira_review_path.write_text(
        json.dumps(hira_review, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    index_entries.append({"id": hira_review["id"], "path": f"assets/lessons/{hira_review_path.name}"})
    order += 1

    all_kata: list[tuple[str, str, str, str]] = []
    for row_index, (row_label, cells, slug) in enumerate(
        zip(
            [r[0] for r in GOJUON_ROWS],
            [r[1] for r in GOJUON_ROWS],
            ROW_SLUGS,
        ),
        start=1,
    ):
        all_kata.extend(cells)
        lesson = _lesson_for_row(
            script="katakana",
            order=order,
            row_index=row_index,
            row_label=row_label,
            row_slug=slug,
            cells=cells,
        )
        path = LESSONS_DIR / f"kata-{row_index:02d}.json"
        path.write_text(json.dumps(lesson, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        index_entries.append({"id": lesson["id"], "path": f"assets/lessons/{path.name}"})
        order += 1

    kata_review = _review_lesson(script="katakana", order=order, all_cells=all_kata)
    kata_review_path = LESSONS_DIR / "kata-review.json"
    kata_review_path.write_text(
        json.dumps(kata_review, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    index_entries.append({"id": kata_review["id"], "path": f"assets/lessons/{kata_review_path.name}"})

    index = {"lessons": index_entries}
    (LESSONS_DIR / "index.json").write_text(
        json.dumps(index, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"Wrote {len(index_entries)} lessons to {LESSONS_DIR}")


if __name__ == "__main__":
    main()
