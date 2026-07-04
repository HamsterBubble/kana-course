"""Vocabulary carrier tables for corpus generation and coverage checks."""

from __future__ import annotations

import json
from pathlib import Path

from kana_registry import (
    glyph_for_id,
    hiragana_ids,
    kana_from_ids,
    katakana_ids,
    load_registry,
    validate_carrier,
)

ROOT = Path(__file__).resolve().parent.parent
CORPUS_DIR = ROOT / "app" / "assets" / "corpus"


def _entry(
    entry_id: str,
    romaji: str,
    meaning_zh: str,
    kana_ids: list[str],
    accepted_romaji: list[str] | None = None,
) -> dict:
    data = {
        "id": entry_id,
        "kana": kana_from_ids(kana_ids),
        "romaji": romaji,
        "meaningZh": meaning_zh,
        "kanaIds": kana_ids,
    }
    if accepted_romaji:
        data["acceptedRomaji"] = accepted_romaji
    return data


def _entry_text(
    entry_id: str,
    kana: str,
    romaji: str,
    meaning_zh: str,
    accepted_romaji: list[str] | None = None,
) -> dict:
    data = {
        "id": entry_id,
        "kana": kana,
        "romaji": romaji,
        "meaningZh": meaning_zh,
        "kanaIds": _kana_ids_from_text(kana),
    }
    if accepted_romaji:
        data["acceptedRomaji"] = accepted_romaji
    return data


def _kana_ids_from_text(kana: str) -> list[str]:
    glyph_to_id = {
        glyph_for_id(kana_id): kana_id
        for kana_id in load_registry()
    }
    glyphs = sorted(glyph_to_id, key=len, reverse=True)
    ids: list[str] = []
    index = 0
    while index < len(kana):
        for glyph in glyphs:
            if kana.startswith(glyph, index):
                ids.append(glyph_to_id[glyph])
                index += len(glyph)
                break
        else:
            raise ValueError(f"Cannot parse kana text {kana!r} at offset {index}")
    return ids


def legacy_words() -> list[dict]:
    words = json.loads((CORPUS_DIR / "words.json").read_text(encoding="utf-8"))
    return [
        word
        for word in words
        if not word["id"].startswith(("w-hira-", "w-kata-"))
    ]


def _fix_legacy_phrase_particles(phrases: list[dict]) -> list[dict]:
    """を must map to hira-wo, not hira-o."""
    fixed: list[dict] = []
    for phrase in phrases:
        entry = dict(phrase)
        ids = list(entry["kanaIds"])
        kana = entry["kana"]
        if "を" in kana and "hira-o" in ids:
            ids = ["hira-wo" if kid == "hira-o" else kid for kid in ids]
            entry["kanaIds"] = ids
        fixed.append(entry)
    return fixed


def legacy_phrases() -> list[dict]:
    phrases = json.loads((CORPUS_DIR / "phrases.json").read_text(encoding="utf-8"))
    legacy = [
        phrase
        for phrase in phrases
        if not phrase["id"].startswith(("p-hira-", "p-kata-", "p-mix-"))
    ]
    fixed: list[dict] = []
    for raw in legacy:
        entry = dict(raw)
        if entry["id"] == "p-konnbanwa":
            entry["kanaIds"] = [
                "hira-ko",
                "hira-n",
                "hira-ba",
                "hira-n",
                "hira-ha",
            ]
            entry["kana"] = kana_from_ids(entry["kanaIds"])
        if entry["id"] == "p-pan-kudasai":
            entry["kanaIds"] = [
                "kata-pa",
                "kata-n",
                "hira-wo",
                "hira-ku",
                "hira-da",
                "hira-sa",
                "hira-i",
            ]
            entry["kana"] = kana_from_ids(entry["kanaIds"])
            entry["romaji"] = "pan wo kudasai"
            entry["acceptedRomaji"] = ["panokudasai", "pan wo kudasai"]
        if entry["id"] == "p-koohii-kudasai":
            entry["kanaIds"] = [
                "kata-ko",
                "kata-choonpu",
                "kata-hi",
                "kata-choonpu",
                "hira-wo",
                "hira-ku",
                "hira-da",
                "hira-sa",
                "hira-i",
            ]
            entry["kana"] = kana_from_ids(entry["kanaIds"])
            entry["romaji"] = "koohii wo kudasai"
            entry["acceptedRomaji"] = [
                "kohiokudasai",
                "koohiiokudasai",
                "koohii wo kudasai",
            ]
        fixed.append(entry)
    return _fix_legacy_phrase_particles(fixed)


def expansion_hiragana_words() -> list[dict]:
    return [
        _entry("w-hira-gohan", "gohan", "米饭", ["hira-go", "hira-ha", "hira-n"]),
        _entry("w-hira-ringo", "ringo", "苹果", ["hira-ri", "hira-n", "hira-go"]),
        _entry("w-hira-tamago", "tamago", "鸡蛋", ["hira-ta", "hira-ma", "hira-go"]),
        _entry("w-hira-jitensha", "jitensha", "自行车", ["hira-ji", "hira-te", "hira-n", "hira-sha"]),
        _entry("w-hira-ryokou", "ryokou", "旅行", ["hira-ryo", "hira-ko", "hira-u"]),
        _entry("w-hira-shukudai", "shukudai", "作业", ["hira-shu", "hira-ku", "hira-da", "hira-i"]),
        _entry("w-hira-benkyou", "benkyou", "学习", ["hira-be", "hira-n", "hira-kyo", "hira-u"]),
        _entry("w-hira-kyoushitsu", "kyoushitsu", "教室", ["hira-kyo", "hira-u", "hira-shi", "hira-tsu"]),
        _entry("w-hira-byouin", "byouin", "医院", ["hira-byo", "hira-u", "hira-i", "hira-n"]),
        _entry("w-hira-ryuugaku", "ryuugaku", "留学", ["hira-ryu", "hira-u", "hira-ga", "hira-ku"]),
        _entry("w-hira-nyuugaku", "nyuugaku", "入学", ["hira-nyu", "hira-u", "hira-ga", "hira-ku"]),
        _entry("w-hira-ryouri", "ryouri", "料理", ["hira-ryo", "hira-u", "hira-ri"]),
        _entry("w-hira-kippu", "kippu", "车票", ["hira-ki", "hira-tsu-small", "hira-pu"]),
        _entry("w-hira-juusho", "juusho", "住址", ["hira-ju", "hira-u", "hira-sho"]),
        _entry("w-hira-jouzu", "jouzu", "擅长", ["hira-jo", "hira-u", "hira-zu"]),
        _entry("w-hira-gyuunyuu", "gyuunyuu", "牛奶", ["hira-gyu", "hira-u", "hira-nyu", "hira-u"]),
        _entry("w-hira-gyoza", "gyoza", "饺子", ["hira-gyo", "hira-za"]),
        _entry("w-hira-gyakuten", "gyakuten", "逆转", ["hira-gya", "hira-ku", "hira-te", "hira-n"]),
        _entry("w-hira-jagaimo", "jagaimo", "土豆", ["hira-ja", "hira-ga", "hira-i", "hira-mo"]),
        _entry("w-hira-kyuukei", "kyuukei", "休息", ["hira-kyu", "hira-u", "hira-ke", "hira-i"]),
        _entry("w-hira-kyaku", "kyaku", "客人", ["hira-kya", "hira-ku"]),
        _entry("w-hira-genki", "genki", "精神饱满", ["hira-ge", "hira-n", "hira-ki"]),
        _entry("w-hira-gunji", "gunji", "军事", ["hira-gu", "hira-n", "hira-ji"]),
        _entry("w-hira-hyakuen", "hyakuen", "一百日元", ["hira-hya", "hira-ku", "hira-e", "hira-n"]),
        _entry("w-hira-hyoushi", "hyoushi", "封面", ["hira-hyo", "hira-u", "hira-shi"]),
        _entry("w-hira-hyuu", "hyuu", "呼呼声", ["hira-hyu", "hira-u"]),
        _entry("w-hira-myouji", "myouji", "姓氏", ["hira-myo", "hira-u", "hira-ji"]),
        _entry("w-hira-myaku", "myaku", "脉搏", ["hira-mya", "hira-ku"]),
        _entry("w-hira-myuujikku", "myuujikku", "音乐", ["hira-myu", "hira-u", "hira-ji", "hira-tsu-small", "hira-ku"]),
        _entry("w-hira-nyanko", "nyanko", "小猫（昵称）", ["hira-nya", "hira-n", "hira-ko"]),
        _entry("w-hira-nyoki", "nyoki", "突然冒出（拟态）", ["hira-nyo", "hira-ki"]),
        _entry("w-hira-pyonpyon", "pyonpyon", "蹦蹦跳跳", ["hira-pyo", "hira-n", "hira-pyo", "hira-n"]),
        _entry("w-hira-pyuapyu", "pyuapyu", "纯净轻快（拟声）", ["hira-pyu", "hira-a", "hira-pyu"]),
        _entry("w-hira-pyatto", "pyatto", "一下子（拟态）", ["hira-pya", "hira-tsu-small", "hira-to"]),
        _entry("w-hira-byuubyu", "byuubyu", "呼呼大风声", ["hira-byu", "hira-u", "hira-byu"]),
        _entry("w-hira-byakku", "byakku", "背包（借词）", ["hira-bya", "hira-tsu-small", "hira-ku"]),
        _entry("w-hira-ryakugo", "ryakugo", "略语", ["hira-rya", "hira-ku", "hira-go"]),
        _entry("w-hira-famirii", "famirii", "家庭（借词）", ["hira-fa", "hira-mi", "hira-ri", "hira-i"]),
        _entry("w-hira-firumu", "firumu", "胶卷（借词）", ["hira-fi", "hira-ru", "hira-mu"]),
        _entry("w-hira-ferii", "ferii", "渡轮（借词）", ["hira-fe", "hira-ri", "hira-i"]),
        _entry("w-hira-fooku", "fooku", "叉子（借词）", ["hira-fo", "hira-o", "hira-ku"]),
        _entry("w-hira-disuku", "disuku", "磁盘（借词）", ["hira-di", "hira-su", "hira-ku"]),
        _entry("w-hira-dyuetto", "dyuetto", "二重唱（借词）", ["hira-du", "hira-e", "hira-tsu-small", "hira-to"]),
        _entry("w-hira-raamen", "raamen", "拉面", ["hira-ra", "hira-choonpu", "hira-me", "hira-n"]),
        _entry("w-hira-pochi", "pochi", "小费", ["hira-po", "hira-chi"]),
        _entry("w-hira-piano", "piano", "钢琴（借词）", ["hira-pi", "hira-a", "hira-no"]),
        _entry("w-hira-peke", "peke", "错误标记", ["hira-pe", "hira-ke"]),
        _entry("w-hira-paatii", "paatii", "派对（借词）", ["hira-pa", "hira-a", "hira-ta", "hira-i"]),
        _entry("w-hira-boushi", "boushi", "帽子", ["hira-bo", "hira-u", "hira-shi"]),
        _entry("w-hira-bekki", "bekki", "另外（数学/逻辑）", ["hira-be", "hira-tsu-small", "hira-ki"]),
        _entry("w-hira-biiru", "biiru", "啤酒（借词）", ["hira-bi", "hira-i", "hira-ru"]),
        _entry("w-hira-bunka", "bunka", "文化", ["hira-bu", "hira-n", "hira-ka"]),
        _entry("w-hira-zasshi", "zasshi", "杂志", ["hira-za", "hira-tsu-small", "hira-shi"]),
        _entry("w-hira-zenbu", "zenbu", "全部", ["hira-ze", "hira-n", "hira-bu"]),
        _entry("w-hira-zoo", "zoo", "大象", ["hira-zo", "hira-u"]),
        _entry("w-hira-doyoubi", "doyoubi", "星期六", ["hira-do", "hira-yo", "hira-u", "hira-bi"]),
        _entry("w-hira-chiisai", "chiisai", "小的", ["hira-chi", "hira-i", "hira-sa", "hira-i"]),
        _entry("w-hira-cha", "cha", "茶（口语）", ["hira-cha"]),
        _entry("w-hira-chotto", "chotto", "稍微", ["hira-cho", "hira-tsu-small", "hira-to"]),
        _entry("w-hira-chudoku", "chudoku", "中毒", ["hira-chu", "hira-do", "hira-ku"]),
        _entry("w-hira-yubiwa", "yubiwa", "戒指", ["hira-yu", "hira-bi", "hira-wa"]),
        _entry("w-hira-yoru", "yoru", "夜晚", ["hira-yo", "hira-ru"]),
        _entry("w-hira-yamanobe", "yamanobe", "山边（词组）", ["hira-ya", "hira-ma", "hira-no", "hira-be"]),
        _entry("w-hira-wotori", "wotori", "尾音助词练习词", ["hira-wo", "hira-to", "hira-ri"]),
        _entry("w-hira-uta", "uta", "歌曲", ["hira-u", "hira-ta"]),
        _entry("w-hira-hirune", "hirune", "午睡", ["hira-hi", "hira-ru", "hira-ne"]),
        _entry("w-hira-heya", "heya", "房间", ["hira-he", "hira-ya"]),
        _entry("w-hira-moji", "moji", "文字", ["hira-mo", "hira-ji"]),
        _entry("w-hira-mura", "mura", "村庄", ["hira-mu", "hira-ra"]),
        _entry("w-hira-noroi", "noroi", "缓慢", ["hira-no", "hira-ro", "hira-i"]),
        _entry("w-hira-nuno", "nuno", "布", ["hira-nu", "hira-no"]),
        _entry("w-hira-naifu", "naifu", "刀（借词）", ["hira-na", "hira-i", "hira-fu"]),
        _entry("w-hira-ookii", "ookii", "大的", ["hira-o", "hira-o", "hira-ki", "hira-i"]),
        _entry("w-hira-sushi", "sushi", "寿司", ["hira-su", "hira-shi"]),
        _entry("w-hira-sense", "sense", "感觉（借词）", ["hira-se", "hira-n", "hira-se"]),
        _entry("w-hira-sora", "sora", "天空", ["hira-so", "hira-ra"]),
        _entry("w-hira-kuruma", "kuruma", "车子", ["hira-ku", "hira-ru", "hira-ma"]),
        _entry("w-hira-kumo", "kumo", "云", ["hira-ku", "hira-mo"]),
    ]


def expansion_katakana_words() -> list[dict]:
    return [
        _entry("w-kata-aisu", "aisu", "冰淇淋", ["kata-a", "kata-i", "kata-su"]),
        _entry("w-kata-eakon", "eakon", "空调", ["kata-e", "kata-a", "kata-ko", "kata-n"]),
        _entry("w-kata-orenji", "orenji", "橙子", ["kata-o", "kata-re", "kata-n", "kata-ji"]),
        _entry("w-kata-kamera", "kamera", "相机", ["kata-ka", "kata-me", "kata-ra"]),
        _entry("w-kata-gitaa", "gitaa", "吉他", ["kata-gi", "kata-ta", "kata-a"]),
        _entry("w-kata-konpyuutaa", "konpyuutaa", "电脑", ["kata-ko", "kata-n", "kata-pyu", "kata-u", "kata-ta", "kata-a"]),
        _entry("w-kata-terebi", "terebi", "电视", ["kata-te", "kata-re", "kata-bi"]),
        _entry("w-kata-nooto", "nooto", "笔记本", ["kata-no", "kata-o", "kata-to"]),
        _entry("w-kata-pasokon", "pasokon", "个人电脑", ["kata-pa", "kata-so", "kata-ko", "kata-n"]),
        _entry("w-kata-depaato", "depaato", "百货商店", ["kata-de", "kata-pa", "kata-a", "kata-to"]),
        _entry("w-kata-baiku", "baiku", "摩托车", ["kata-ba", "kata-i", "kata-ku"]),
        _entry("w-kata-biiru", "biiru", "啤酒", ["kata-bi", "kata-i", "kata-ru"]),
        _entry("w-kata-bento", "bento", "便当", ["kata-be", "kata-n", "kata-to"]),
        _entry("w-kata-borupen", "borupen", "圆珠笔", ["kata-bo", "kata-ru", "kata-pe", "kata-n"]),
        _entry("w-kata-burashi", "burashi", "刷子", ["kata-bu", "kata-ra", "kata-shi"]),
        _entry("w-kata-byuffe", "byuffe", "自助餐", ["kata-byu", "kata-tsu-small", "kata-fe"]),
        _entry("w-kata-byouin", "byouin", "医院", ["kata-byo", "kata-u", "kata-i", "kata-n"]),
        _entry("w-kata-byakko", "byakko", "白虎", ["kata-bya", "kata-tsu-small", "kata-ko"]),
        _entry("w-kata-chaahan", "chaahan", "炒饭", ["kata-cha", "kata-a", "kata-ha", "kata-n"]),
        _entry("w-kata-cheesu", "cheesu", "奶酪（变体）", ["kata-chi", "kata-e", "kata-su"]),
        _entry("w-kata-choon", "choon", "长音", ["kata-cho", "kata-o", "kata-n"]),
        _entry("w-kata-chuuhai", "chuuhai", "烧酒高球", ["kata-chu", "kata-u", "kata-ha", "kata-i"]),
        _entry("w-kata-daasu", "daasu", "盒装巧克力", ["kata-da", "kata-a", "kata-su"]),
        _entry("w-kata-doa", "doa", "门", ["kata-do", "kata-a"]),
        _entry("w-kata-diinaa", "diinaa", "晚餐", ["kata-di", "kata-i", "kata-na", "kata-a"]),
        _entry("w-kata-dyuo", "dyuo", "二重奏", ["kata-du", "kata-o"]),
        _entry("w-kata-fairu", "fairu", "文件夹", ["kata-fa", "kata-i", "kata-ru"]),
        _entry("w-kata-fiirudo", "fiirudo", "领域", ["kata-fi", "kata-i", "kata-ru", "kata-do"]),
        _entry("w-kata-ferii", "ferii", "渡轮", ["kata-fe", "kata-ri", "kata-i"]),
        _entry("w-kata-fooku", "fooku", "叉子", ["kata-fo", "kata-o", "kata-ku"]),
        _entry("w-kata-furansu", "furansu", "法国", ["kata-fu", "kata-ra", "kata-n", "kata-su"]),
        _entry("w-kata-gaasu", "gaasu", "煤气", ["kata-ga", "kata-a", "kata-su"]),
        _entry("w-kata-gemu", "gemu", "游戏", ["kata-ge", "kata-mu"]),
        _entry("w-kata-geemu", "geemu", "游戏（长音）", ["kata-ge", "kata-choonpu", "kata-mu"]),
        _entry("w-kata-gooru", "gooru", "目标", ["kata-go", "kata-o", "kata-ru"]),
        _entry("w-kata-gurafu", "gurafu", "图表", ["kata-gu", "kata-ra", "kata-fu"]),
        _entry("w-kata-gyararii", "gyararii", "画廊", ["kata-gya", "kata-ra", "kata-ri", "kata-i"]),
        _entry("w-kata-gyuunyuu", "gyuunyuu", "牛奶", ["kata-gyu", "kata-u", "kata-nyu", "kata-u"]),
        _entry("w-kata-gyoza", "gyoza", "饺子", ["kata-gyo", "kata-za"]),
        _entry("w-kata-hambagu", "hanbaagu", "汉堡排", ["kata-ha", "kata-n", "kata-ba", "kata-a", "kata-gu"]),
        _entry("w-kata-hea", "hea", "头发造型", ["kata-he", "kata-a"]),
        _entry("w-kata-hiru", "hiru", "白天（借用写法）", ["kata-hi", "kata-ru"]),
        _entry("w-kata-hoteru", "hoteru", "酒店", ["kata-ho", "kata-te", "kata-ru"]),
        _entry("w-kata-hyakka", "hyakka", "百科", ["kata-hya", "kata-tsu-small", "kata-ka"]),
        _entry("w-kata-hyuuman", "hyuuman", "人类（human）", ["kata-hyu", "kata-u", "kata-ma", "kata-n"]),
        _entry("w-kata-hyoushi", "hyoushi", "封面", ["kata-hyo", "kata-u", "kata-shi"]),
        _entry("w-kata-jam", "jamu", "果酱", ["kata-ja", "kata-mu"]),
        _entry("w-kata-juusu", "juusu", "果汁", ["kata-ju", "kata-u", "kata-su"]),
        _entry("w-kata-jousu", "jousu", "高手（借音）", ["kata-jo", "kata-u", "kata-su"]),
        _entry("w-kata-kiwi", "kiwi", "奇异果", ["kata-ki", "kata-wa", "kata-i"]),
        _entry("w-kata-keshi", "keshi", "橡皮擦", ["kata-ke", "kata-shi"]),
        _entry("w-kata-kupon", "kupon", "优惠券", ["kata-ku", "kata-po", "kata-n"]),
        _entry("w-kata-kyaabeji", "kyaabeji", "卷心菜", ["kata-kya", "kata-a", "kata-be", "kata-ji"]),
        _entry("w-kata-kyuuri", "kyuuri", "黄瓜", ["kata-kyu", "kata-u", "kata-ri"]),
        _entry("w-kata-kyouto", "kyouto", "京都（外来读音）", ["kata-kyo", "kata-u", "kata-to"]),
        _entry("w-kata-mango", "mango", "芒果", ["kata-ma", "kata-n", "kata-go"]),
        _entry("w-kata-meeru", "meeru", "邮件", ["kata-me", "kata-e", "kata-ru"]),
        _entry("w-kata-mikusa", "mikusa", "混合沙拉（造词）", ["kata-mi", "kata-ku", "kata-sa"]),
        _entry("w-kata-moru", "moru", "购物中心（mall）", ["kata-mo", "kata-ru"]),
        _entry("w-kata-myuujikku", "myuujikku", "音乐", ["kata-myu", "kata-u", "kata-ji", "kata-tsu-small", "kata-ku"]),
        _entry("w-kata-myaku", "myaku", "脉搏", ["kata-mya", "kata-ku"]),
        _entry("w-kata-myouga", "myouga", "茗荷", ["kata-myo", "kata-u", "kata-ga"]),
        _entry("w-kata-naifu", "naifu", "刀", ["kata-na", "kata-i", "kata-fu"]),
        _entry("w-kata-neon", "neon", "霓虹", ["kata-ne", "kata-o", "kata-n"]),
        _entry("w-kata-ninjin", "ninjin", "胡萝卜", ["kata-ni", "kata-n", "kata-ji", "kata-n"]),
        _entry("w-kata-nori", "nori", "海苔（借写）", ["kata-no", "kata-ri"]),
        _entry("w-kata-nuudo", "nuudo", "裸色（nude）", ["kata-nu", "kata-o", "kata-do"]),
        _entry("w-kata-nyuusu", "nyuusu", "新闻", ["kata-nyu", "kata-u", "kata-su"]),
        _entry("w-kata-nyanko", "nyanko", "猫咪", ["kata-nya", "kata-n", "kata-ko"]),
        _entry("w-kata-nyokki", "nyokki", "意式团子（gnocchi）", ["kata-nyo", "kata-tsu-small", "kata-ki"]),
        _entry("w-kata-piiza", "piiza", "披萨", ["kata-pi", "kata-i", "kata-za"]),
        _entry("w-kata-purezento", "purezento", "礼物", ["kata-pu", "kata-re", "kata-ze", "kata-n", "kata-to"]),
        _entry("w-kata-pyon", "pyon", "蹦一下（拟声）", ["kata-pyo", "kata-n"]),
        _entry("w-kata-pyuua", "pyuua", "纯粹（pure）", ["kata-pyu", "kata-u", "kata-a"]),
        _entry("w-kata-pyano", "pyano", "钢琴（旧写）", ["kata-pya", "kata-no"]),
        _entry("w-kata-raibu", "raibu", "现场演出", ["kata-ra", "kata-i", "kata-bu"]),
        _entry("w-kata-rento", "rento", "租赁", ["kata-re", "kata-n", "kata-to"]),
        _entry("w-kata-risuto", "risuto", "列表", ["kata-ri", "kata-su", "kata-to"]),
        _entry("w-kata-robotto", "robotto", "机器人", ["kata-ro", "kata-bo", "kata-tsu-small", "kata-to"]),
        _entry("w-kata-rumen", "rumen", "路面", ["kata-ru", "kata-me", "kata-n"]),
        _entry("w-kata-ryokku", "ryokku", "锁（lock）", ["kata-ryo", "kata-tsu-small", "kata-ku"]),
        _entry("w-kata-ryuukku", "ryuukku", "背包（ruck）", ["kata-ryu", "kata-u", "kata-tsu-small", "kata-ku"]),
        _entry("w-kata-ryaato", "ryaato", "造词（rare）", ["kata-rya", "kata-a", "kata-to"]),
        _entry("w-kata-saabisu", "saabisu", "服务", ["kata-sa", "kata-a", "kata-bi", "kata-su"]),
        _entry("w-kata-seeta", "seetaa", "毛衣", ["kata-se", "kata-e", "kata-ta", "kata-a"]),
        _entry("w-kata-shatsu", "shatsu", "衬衫", ["kata-sha", "kata-tsu"]),
        _entry("w-kata-shiiru", "shiiru", "贴纸", ["kata-shi", "kata-i", "kata-ru"]),
        _entry("w-kata-shoppu", "shoppu", "商店", ["kata-sho", "kata-tsu-small", "kata-pu"]),
        _entry("w-kata-shuunen", "shuunen", "周年", ["kata-shu", "kata-u", "kata-ne", "kata-n"]),
        _entry("w-kata-sokkusu", "sokkusu", "袜子", ["kata-so", "kata-tsu-small", "kata-ku", "kata-su"]),
        _entry("w-kata-supuun", "supuun", "勺子", ["kata-su", "kata-pu", "kata-u", "kata-n"]),
        _entry("w-kata-taimu", "taimu", "时间", ["kata-ta", "kata-i", "kata-mu"]),
        _entry("w-kata-toire", "toire", "厕所", ["kata-to", "kata-i", "kata-re"]),
        _entry("w-kata-tsuna", "tsuna", "金枪鱼", ["kata-tsu", "kata-na"]),
        _entry("w-kata-uindo", "uindo", "窗口", ["kata-u", "kata-i", "kata-n", "kata-do"]),
        _entry("w-kata-waain", "waain", "葡萄酒", ["kata-wa", "kata-a", "kata-i", "kata-n"]),
        _entry("w-kata-woodo", "woodo", "木制（wood）", ["kata-wo", "kata-o", "kata-do"]),
        _entry("w-kata-yoguruto", "yoguruto", "酸奶", ["kata-yo", "kata-gu", "kata-ru", "kata-to"]),
        _entry("w-kata-yuuzaa", "yuuzaa", "用户", ["kata-yu", "kata-u", "kata-za", "kata-a"]),
        _entry("w-kata-yaado", "yaado", "码（yard）", ["kata-ya", "kata-a", "kata-do"]),
        _entry("w-kata-zasshi", "zasshi", "杂志", ["kata-za", "kata-tsu-small", "kata-shi"]),
        _entry("w-kata-zenbu", "zenbu", "全部", ["kata-ze", "kata-n", "kata-bu"]),
        _entry("w-kata-zonbi", "zonbi", "僵尸", ["kata-zo", "kata-n", "kata-bi"]),
        _entry("w-kata-zuumu", "zuumu", "变焦", ["kata-zu", "kata-u", "kata-mu"]),
    ]


def expansion_phrases() -> list[dict]:
    return [
        _entry("p-hira-asa-gohan", "asa gohan wo tabemasu", "早上吃早饭", ["hira-a", "hira-sa", "hira-go", "hira-ha", "hira-n", "hira-wo", "hira-ta", "hira-be", "hira-ma", "hira-su"]),
        _entry("p-hira-kyou-wa-hare", "kyou wa hare desu", "今天是晴天", ["hira-kyo", "hira-u", "hira-wa", "hira-ha", "hira-re", "hira-de", "hira-su"]),
        _entry("p-hira-jitensha-de-iku", "jitensha de iku", "骑自行车去", ["hira-ji", "hira-te", "hira-n", "hira-sha", "hira-de", "hira-i", "hira-ku"]),
        _entry("p-hira-ryokou-ni-iku", "ryokou ni iku", "去旅行", ["hira-ryo", "hira-ko", "hira-u", "hira-ni", "hira-i", "hira-ku"]),
        _entry("p-hira-benkyou-shiyou", "benkyou shiyou", "来学习吧", ["hira-be", "hira-n", "hira-kyo", "hira-u", "hira-shi", "hira-yo", "hira-u"]),
        _entry("p-hira-chotto-matte", "chotto matte", "请稍等", ["hira-cho", "hira-tsu-small", "hira-to", "hira-ma", "hira-tsu", "hira-te"]),
        _entry("p-hira-pyonpyon-haneru", "pyonpyon haneru", "蹦蹦跳跳", ["hira-pyo", "hira-n", "hira-pyo", "hira-n", "hira-ha", "hira-ne", "hira-ru"]),
        _entry("p-hira-myaku-ga-hayai", "myaku ga hayai", "脉搏很快", ["hira-mya", "hira-ku", "hira-ga", "hira-ha", "hira-ya", "hira-i"]),
        _entry("p-hira-fooku-to-naifu", "fooku to naifu", "叉子和刀", ["hira-fo", "hira-o", "hira-ku", "hira-to", "hira-na", "hira-i", "hira-fu"]),
        _entry("p-hira-dyuetto-wo-utau", "dyuetto wo utau", "唱二重唱", ["hira-du", "hira-e", "hira-tsu-small", "hira-to", "hira-wo", "hira-u", "hira-ta", "hira-u"]),
        _entry("p-kata-konpyuutaa-wo-tsukau", "konpyuutaa wo tsukau", "使用电脑", ["kata-ko", "kata-n", "kata-pyu", "kata-u", "kata-ta", "kata-a", "hira-wo", "hira-tsu", "hira-ka", "hira-u"]),
        _entry("p-kata-eakon-ga-tsuyoi", "eakon ga tsuyoi", "空调很强", ["kata-e", "kata-a", "kata-ko", "kata-n", "hira-ga", "hira-tsu", "hira-yo", "hira-i"]),
        _entry("p-kata-aisu-ga-suki", "aisu ga suki", "喜欢冰淇淋", ["kata-a", "kata-i", "kata-su", "hira-ga", "hira-su", "hira-ki"]),
        _entry("p-kata-gitaa-wo-hiku", "gitaa wo hiku", "弹吉他", ["kata-gi", "kata-ta", "kata-a", "hira-wo", "hira-hi", "hira-ku"]),
        _entry("p-kata-dyuo-no-ensou", "dyuo no ensou", "二重奏演奏", ["kata-du", "kata-o", "hira-no", "hira-e", "hira-n", "hira-so", "hira-u"]),
        _entry("p-kata-fairu-wo-miseru", "fairu wo miseru", "给你看文件", ["kata-fa", "kata-i", "kata-ru", "hira-wo", "hira-mi", "hira-se", "hira-ru"]),
        _entry("p-mix-rajio-de-nyuusu", "rajio de nyuusu", "用收音机听新闻", ["kata-ra", "kata-ji", "kata-o", "hira-de", "kata-nyu", "kata-u", "kata-su"]),
        _entry("p-mix-zasshi-to-hon", "zasshi to hon", "杂志和书", ["kata-za", "kata-tsu-small", "kata-shi", "hira-to", "hira-ho", "hira-n"]),
        _entry("p-mix-kamera-de-shashin", "kamera de shashin", "用相机拍照", ["kata-ka", "kata-me", "kata-ra", "hira-de", "hira-sha", "hira-shi", "hira-n"]),
        _entry("p-mix-shoppu-de-kaimono", "shoppu de kaimono", "在商店买东西", ["kata-sho", "kata-tsu-small", "kata-pu", "hira-de", "hira-ka", "hira-i", "hira-mo", "hira-no"]),
    ]


def additional_common_words() -> list[dict]:
    return [
        # High-frequency native words and adjectives.
        _entry_text("w-common-hira-ao", "あお", "ao", "蓝色", ["aoiro"]),
        _entry_text("w-common-hira-aka", "あか", "aka", "红色"),
        _entry_text("w-common-hira-kuro", "くろ", "kuro", "黑色"),
        _entry_text("w-common-hira-shiro", "しろ", "shiro", "白色"),
        _entry_text("w-common-hira-midori", "みどり", "midori", "绿色"),
        _entry_text("w-common-hira-okane", "おかね", "okane", "钱"),
        _entry_text("w-common-hira-denwa", "でんわ", "denwa", "电话"),
        _entry_text("w-common-hira-denki", "でんき", "denki", "电 / 电灯"),
        _entry_text("w-common-hira-kutsu", "くつ", "kutsu", "鞋"),
        _entry_text("w-common-hira-kasa", "かさ", "kasa", "伞"),
        _entry_text("w-common-hira-tsukue", "つくえ", "tsukue", "桌子"),
        _entry_text("w-common-hira-isu", "いす", "isu", "椅子"),
        _entry_text("w-common-hira-mado", "まど", "mado", "窗户"),
        _entry_text("w-common-hira-tokei", "とけい", "tokei", "钟表"),
        _entry_text("w-common-hira-enpitsu", "えんぴつ", "enpitsu", "铅笔"),
        _entry_text("w-common-hira-kaisha", "かいしゃ", "kaisha", "公司"),
        _entry_text("w-common-hira-shigoto", "しごと", "shigoto", "工作"),
        _entry_text("w-common-hira-yasumi", "やすみ", "yasumi", "休息 / 假日"),
        _entry_text("w-common-hira-hikouki", "ひこうき", "hikouki", "飞机", ["hikoki"]),
        _entry_text("w-common-hira-densha", "でんしゃ", "densha", "电车"),
        _entry_text("w-common-hira-chikatetsu", "ちかてつ", "chikatetsu", "地铁"),
        _entry_text("w-common-hira-kuukou", "くうこう", "kuukou", "机场", ["kuko"]),
        _entry_text("w-common-hira-kusuri", "くすり", "kusuri", "药"),
        _entry_text("w-common-hira-isha", "いしゃ", "isha", "医生"),
        _entry_text("w-common-hira-tegami", "てがみ", "tegami", "信"),
        _entry_text("w-common-hira-shashin", "しゃしん", "shashin", "照片"),
        _entry_text("w-common-hira-shinbun", "しんぶん", "shinbun", "报纸"),
        _entry_text("w-common-hira-tenki", "てんき", "tenki", "天气"),
        _entry_text("w-common-hira-atsui", "あつい", "atsui", "热的"),
        _entry_text("w-common-hira-samui", "さむい", "samui", "冷的"),
        _entry_text("w-common-hira-hayai", "はやい", "hayai", "快的 / 早的"),
        _entry_text("w-common-hira-osoi", "おそい", "osoi", "慢的 / 晚的"),
        _entry_text("w-common-hira-takai", "たかい", "takai", "高的 / 贵的"),
        _entry_text("w-common-hira-yasui", "やすい", "yasui", "便宜的"),
        _entry_text("w-common-hira-atarashii", "あたらしい", "atarashii", "新的"),
        _entry_text("w-common-hira-furui", "ふるい", "furui", "旧的"),
        _entry_text("w-common-hira-tanoshii", "たのしい", "tanoshii", "开心的"),
        _entry_text("w-common-hira-isogashii", "いそがしい", "isogashii", "忙的"),
        _entry_text("w-common-hira-benri", "べんり", "benri", "方便的"),
        _entry_text("w-common-hira-taihen", "たいへん", "taihen", "辛苦 / 不得了"),
        _entry_text("w-common-hira-kirei", "きれい", "kirei", "漂亮 / 干净"),
        _entry_text("w-common-hira-reizouko", "れいぞうこ", "reizouko", "冰箱", ["reizoko"]),
        _entry_text("w-common-hira-deguchi", "でぐち", "deguchi", "出口"),
        _entry_text("w-common-hira-iriguchi", "いりぐち", "iriguchi", "入口"),
        _entry_text("w-common-hira-otearai", "おてあらい", "otearai", "洗手间"),
        _entry_text("w-common-hira-kouen", "こうえん", "kouen", "公园", ["koen"]),
        _entry_text("w-common-hira-eiga", "えいが", "eiga", "电影"),
        _entry_text("w-common-hira-ongaku", "おんがく", "ongaku", "音乐"),
        _entry_text("w-common-hira-sensei", "せんせい", "sensei", "老师"),
        _entry_text("w-common-hira-gakusei", "がくせい", "gakusei", "学生"),
        _entry_text("w-common-hira-daigaku", "だいがく", "daigaku", "大学"),
        _entry_text("w-common-hira-kissaten", "きっさてん", "kissaten", "咖啡店"),
        _entry_text("w-common-hira-toshokan", "としょかん", "toshokan", "图书馆"),
        _entry_text("w-common-hira-doubutsuen", "どうぶつえん", "doubutsuen", "动物园", ["dobutsuen"]),
        _entry_text("w-common-hira-shokudou", "しょくどう", "shokudou", "食堂", ["shokudo"]),
        _entry_text("w-common-hira-jugyou", "じゅぎょう", "jugyou", "课 / 上课", ["jugyo"]),
        _entry_text("w-common-hira-shumi", "しゅみ", "shumi", "兴趣"),
        _entry_text("w-common-hira-kazoku", "かぞく", "kazoku", "家人"),
        _entry_text("w-common-hira-imouto", "いもうと", "imouto", "妹妹", ["imoto"]),
        _entry_text("w-common-hira-otouto", "おとうと", "otouto", "弟弟", ["ototo"]),
        _entry_text("w-common-hira-kyoudai", "きょうだい", "kyoudai", "兄弟姐妹", ["kyodai"]),
        # Common katakana loanwords.
        _entry_text("w-common-kata-basu", "バス", "basu", "公交车"),
        _entry_text("w-common-kata-takushii", "タクシー", "takushii", "出租车", ["takushi"]),
        _entry_text("w-common-kata-apaato", "アパート", "apaato", "公寓", ["apato"]),
        _entry_text("w-common-kata-resutoran", "レストラン", "resutoran", "餐厅"),
        _entry_text("w-common-kata-suupaa", "スーパー", "suupaa", "超市", ["supa"]),
        _entry_text("w-common-kata-konbini", "コンビニ", "konbini", "便利店"),
        _entry_text("w-common-kata-erebeetaa", "エレベーター", "erebeetaa", "电梯", ["erebeta"]),
        _entry_text("w-common-kata-esukareetaa", "エスカレーター", "esukareetaa", "自动扶梯", ["esukareta"]),
        _entry_text("w-common-kata-menyuu", "メニュー", "menyuu", "菜单", ["menyu"]),
        _entry_text("w-common-kata-teeburu", "テーブル", "teeburu", "桌子", ["teburu"]),
        _entry_text("w-common-kata-koppu", "コップ", "koppu", "杯子"),
        _entry_text("w-common-kata-kooto", "コート", "kooto", "外套", ["koto"]),
        _entry_text("w-common-kata-zubon", "ズボン", "zubon", "裤子"),
        _entry_text("w-common-kata-sukaato", "スカート", "sukaato", "裙子", ["sukato"]),
        _entry_text("w-common-kata-shawaa", "シャワー", "shawaa", "淋浴", ["shawa"]),
        _entry_text("w-common-kata-beddo", "ベッド", "beddo", "床"),
        _entry_text("w-common-kata-pen", "ペン", "pen", "笔"),
        _entry_text("w-common-kata-baggu", "バッグ", "baggu", "包"),
        _entry_text("w-common-kata-chiketto", "チケット", "chiketto", "票"),
        _entry_text("w-common-kata-intaanetto", "インターネット", "intaanetto", "互联网", ["intanetto"]),
        _entry_text("w-common-kata-sumaho", "スマホ", "sumaho", "智能手机"),
        _entry_text("w-common-kata-karee", "カレー", "karee", "咖喱", ["kare"]),
        _entry_text("w-common-kata-sarada", "サラダ", "sarada", "沙拉"),
        _entry_text("w-common-kata-suupu", "スープ", "suupu", "汤", ["supu"]),
        _entry_text("w-common-kata-soosu", "ソース", "soosu", "酱汁", ["sosu"]),
        _entry_text("w-common-kata-choko", "チョコ", "choko", "巧克力"),
        _entry_text("w-common-kata-keeki", "ケーキ", "keeki", "蛋糕", ["keki"]),
        _entry_text("w-common-kata-kukkii", "クッキー", "kukkii", "饼干", ["kukki"]),
        _entry_text("w-common-kata-chiizu", "チーズ", "chiizu", "奶酪", ["chizu"]),
        _entry_text("w-common-kata-bataa", "バター", "bataa", "黄油", ["bata"]),
        _entry_text("w-common-kata-miruku", "ミルク", "miruku", "牛奶"),
        _entry_text("w-common-kata-piano", "ピアノ", "piano", "钢琴"),
        _entry_text("w-common-kata-doramu", "ドラム", "doramu", "鼓"),
        _entry_text("w-common-kata-baiorin", "バイオリン", "baiorin", "小提琴"),
        _entry_text("w-common-kata-supootsu", "スポーツ", "supootsu", "运动", ["supotsu"]),
        _entry_text("w-common-kata-tenisu", "テニス", "tenisu", "网球"),
        _entry_text("w-common-kata-sakkaa", "サッカー", "sakkaa", "足球", ["sakka"]),
        _entry_text("w-common-kata-basuketto", "バスケット", "basuketto", "篮球"),
        _entry_text("w-common-kata-puuru", "プール", "puuru", "游泳池", ["puru"]),
        _entry_text("w-common-kata-biru", "ビル", "biru", "大楼"),
        _entry_text("w-common-kata-biza", "ビザ", "biza", "签证"),
        _entry_text("w-common-kata-pasupooto", "パスポート", "pasupooto", "护照", ["pasupoto"]),
        _entry_text("w-common-kata-kurasu", "クラス", "kurasu", "班级"),
        _entry_text("w-common-kata-tesuto", "テスト", "tesuto", "考试"),
        _entry_text("w-common-kata-peeji", "ページ", "peeji", "页", ["peji"]),
        _entry_text("w-common-kata-kaado", "カード", "kaado", "卡片", ["kado"]),
        _entry_text("w-common-kata-karendaa", "カレンダー", "karendaa", "日历", ["karenda"]),
        _entry_text("w-common-kata-posutaa", "ポスター", "posutaa", "海报", ["posuta"]),
        _entry_text("w-common-kata-kopii", "コピー", "kopii", "复印", ["kopi"]),
        _entry_text("w-common-kata-purinto", "プリント", "purinto", "讲义 / 打印"),
        _entry_text("w-common-kata-botan", "ボタン", "botan", "按钮"),
        _entry_text("w-common-kata-ruuru", "ルール", "ruuru", "规则", ["ruru"]),
        _entry_text("w-common-kata-chiimu", "チーム", "chiimu", "队伍", ["chimu"]),
        _entry_text("w-common-kata-guruupu", "グループ", "guruupu", "小组", ["gurupu"]),
        _entry_text("w-common-kata-pareedo", "パレード", "pareedo", "游行", ["paredo"]),
    ]


def additional_common_phrases() -> list[dict]:
    return [
        _entry_text("p-common-hira-aoi-kasa", "あおいかさです", "aoi kasa desu", "是蓝色的伞", ["aoikasadesu"]),
        _entry_text("p-common-hira-denwa-wo-shimasu", "でんわをします", "denwa wo shimasu", "打电话", ["denwaoshimasu"]),
        _entry_text("p-common-hira-densha-ni-norimasu", "でんしゃにのります", "densha ni norimasu", "坐电车", ["denshaninorimasu"]),
        _entry_text("p-common-hira-shashin-wo-torimasu", "しゃしんをとります", "shashin wo torimasu", "拍照片", ["shashinotorimasu"]),
        _entry_text("p-common-hira-tegami-wo-kakimasu", "てがみをかきます", "tegami wo kakimasu", "写信", ["tegamiokakimasu"]),
        _entry_text("p-common-hira-kusuri-wo-nomimasu", "くすりをのみます", "kusuri wo nomimasu", "吃药", ["kusurionomimasu"]),
        _entry_text("p-common-hira-kouen-de-asobimasu", "こうえんであそびます", "kouen de asobimasu", "在公园玩", ["koendeasobimasu", "kouendeasobimasu"]),
        _entry_text("p-common-hira-toshokan-ni-ikimasu", "としょかんにいきます", "toshokan ni ikimasu", "去图书馆", ["toshokanniikimasu"]),
        _entry_text("p-common-hira-eiga-wo-mimasu", "えいがをみます", "eiga wo mimasu", "看电影", ["eigaomimasu"]),
        _entry_text("p-common-hira-ongaku-wo-kikimasu", "おんがくをききます", "ongaku wo kikimasu", "听音乐", ["ongakuokikimasu"]),
        _entry_text("p-common-hira-shigoto-ni-ikimasu", "しごとにいきます", "shigoto ni ikimasu", "去工作", ["shigotoniikimasu"]),
        _entry_text("p-common-hira-yasumimasu", "やすみます", "yasumimasu", "休息"),
        _entry_text("p-common-kata-karee-wo-tabemasu", "カレーをたべます", "karee wo tabemasu", "吃咖喱", ["karewotabemasu", "kareeotabemasu"]),
        _entry_text("p-common-kata-basu-de-ikimasu", "バスでいきます", "basu de ikimasu", "坐公交去", ["basudeikimasu"]),
        _entry_text("p-common-kata-takushii-wo-yobimasu", "タクシーをよびます", "takushii wo yobimasu", "叫出租车", ["takushiowoyobimasu", "takushiiwoyobimasu"]),
        _entry_text("p-common-kata-apaato-ni-sumimasu", "アパートにすみます", "apaato ni sumimasu", "住在公寓", ["apatonisumimasu", "apaatonisumimasu"]),
        _entry_text("p-common-kata-suupaa-de-kaimasu", "スーパーでかいます", "suupaa de kaimasu", "在超市买", ["supadekaimasu", "suupaadekaimasu"]),
        _entry_text("p-common-kata-menyuu-wo-mimasu", "メニューをみます", "menyuu wo mimasu", "看菜单", ["menyuomimasu", "menyuuwomimasu"]),
        _entry_text("p-common-kata-teeburu-ni-okimasu", "テーブルにおきます", "teeburu ni okimasu", "放在桌上", ["teburuniokimasu", "teeburuniokimasu"]),
        _entry_text("p-common-kata-koppu-wo-tsukaimasu", "コップをつかいます", "koppu wo tsukaimasu", "使用杯子", ["koppuotsukaimasu"]),
        _entry_text("p-common-kata-sakkaa-wo-shimasu", "サッカーをします", "sakkaa wo shimasu", "踢足球", ["sakkaoshimasu", "sakkaawoshimasu"]),
        _entry_text("p-common-kata-tenisu-wo-shimasu", "テニスをします", "tenisu wo shimasu", "打网球", ["tenisuoshimasu"]),
        _entry_text("p-common-kata-kaado-wo-tsukaimasu", "カードをつかいます", "kaado wo tsukaimasu", "使用卡片", ["kadootsukaimasu", "kaadowotsukaimasu"]),
        _entry_text("p-common-kata-intaanetto-wo-mimasu", "インターネットをみます", "intaanetto wo mimasu", "看互联网内容", ["intanettoomimasu", "intaanettowomimasu"]),
    ]


def all_entries() -> list[dict]:
    entries = (
        legacy_words()
        + expansion_hiragana_words()
        + expansion_katakana_words()
        + additional_common_words()
        + legacy_phrases()
        + expansion_phrases()
        + additional_common_phrases()
    )
    for entry in entries:
        validate_carrier(entry)
    return entries


def assert_coverage() -> None:
    hira_seen: set[str] = set()
    kata_seen: set[str] = set()

    for entry in (
        legacy_words()
        + expansion_hiragana_words()
        + expansion_katakana_words()
        + additional_common_words()
        + legacy_phrases()
        + expansion_phrases()
        + additional_common_phrases()
    ):
        for kana_id in entry["kanaIds"]:
            if kana_id.startswith("hira-"):
                hira_seen.add(kana_id)
            elif kana_id.startswith("kata-"):
                kata_seen.add(kana_id)

    missing_hira = sorted(set(hiragana_ids()) - hira_seen)
    missing_kata = sorted(set(katakana_ids()) - kata_seen)
    if missing_hira or missing_kata:
        raise ValueError(
            "Coverage missing: "
            f"hiragana={missing_hira or 'none'}, "
            f"katakana={missing_kata or 'none'}"
        )


if __name__ == "__main__":
    assert_coverage()
    entries = all_entries()
    print(f"legacy words: {len(legacy_words())}")
    print(f"expansion hiragana words: {len(expansion_hiragana_words())}")
    print(f"expansion katakana words: {len(expansion_katakana_words())}")
    print(f"additional common words: {len(additional_common_words())}")
    print(f"legacy phrases: {len(legacy_phrases())}")
    print(f"expansion phrases: {len(expansion_phrases())}")
    print(f"additional common phrases: {len(additional_common_phrases())}")
    print(f"all entries (validated): {len(entries)}")
