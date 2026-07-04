import 'kana.dart';
import 'kana_registry.dart';

/// One gojūon (or equivalent) row within a Stage. See CONTEXT.md "Row gate".
///
/// Rows are defined by hiragana kana ids; katakana counterparts are resolved
/// at runtime so duplicate romaji (ぢ/じ) never collide.
class KanaRow {
  final String id;
  final String label;
  final SoundClass soundClass;

  /// Hiragana [Kana.id] values for each cell in chart order.
  final List<String> hiraKanaIds;

  const KanaRow({
    required this.id,
    required this.label,
    required this.soundClass,
    required this.hiraKanaIds,
  });

  List<Kana> kanaFor(Script script) => [
        for (final hiraId in hiraKanaIds) _resolve(hiraId, script),
      ];

  List<String> kanaIdsFor(Script script) =>
      kanaFor(script).map((k) => k.id).toList();

  static Kana _resolve(String hiraId, Script script) {
    final hira = KanaRegistry.byId(hiraId);
    if (hira == null) {
      throw StateError('Unknown hiragana id: $hiraId');
    }
    if (script == Script.hiragana) return hira;
    return KanaRegistry.counterpart(hira) ?? hira;
  }
}

/// Ordered Row gates per script. See ADR-0007.
class KanaRowCatalog {
  KanaRowCatalog._();

  static const masteryThreshold = 0.85;
  static const phraseUnlockRatio = 0.80;
  static const weakRetrievability = 0.70;

  static final List<KanaRow> _rows = [
    ..._seionRows,
    ..._dakutenRows,
    _handakutenRow,
    ..._yoonRows,
    _sokuonRow,
    _choonpuRow,
  ];

  static List<KanaRow> rowsFor(Script script) => _rows;

  static List<Kana> allKanaFor(Script script) =>
      _rows.expand((r) => r.kanaFor(script)).toList();

  static KanaRow? byId(String id) {
    for (final r in _rows) {
      if (r.id == id) return r;
    }
    return null;
  }

  static const _seionRows = <KanaRow>[
    KanaRow(
      id: 'seion-a',
      label: 'あ行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-a', 'hira-i', 'hira-u', 'hira-e', 'hira-o'],
    ),
    KanaRow(
      id: 'seion-ka',
      label: 'か行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-ka', 'hira-ki', 'hira-ku', 'hira-ke', 'hira-ko'],
    ),
    KanaRow(
      id: 'seion-sa',
      label: 'さ行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-sa', 'hira-shi', 'hira-su', 'hira-se', 'hira-so'],
    ),
    KanaRow(
      id: 'seion-ta',
      label: 'た行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-ta', 'hira-chi', 'hira-tsu', 'hira-te', 'hira-to'],
    ),
    KanaRow(
      id: 'seion-na',
      label: 'な行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-na', 'hira-ni', 'hira-nu', 'hira-ne', 'hira-no'],
    ),
    KanaRow(
      id: 'seion-ha',
      label: 'は行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-ha', 'hira-hi', 'hira-fu', 'hira-he', 'hira-ho'],
    ),
    KanaRow(
      id: 'seion-ma',
      label: 'ま行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-ma', 'hira-mi', 'hira-mu', 'hira-me', 'hira-mo'],
    ),
    KanaRow(
      id: 'seion-ya',
      label: 'や行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-ya', 'hira-yu', 'hira-yo'],
    ),
    KanaRow(
      id: 'seion-ra',
      label: 'ら行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-ra', 'hira-ri', 'hira-ru', 'hira-re', 'hira-ro'],
    ),
    KanaRow(
      id: 'seion-wa',
      label: 'わ行',
      soundClass: SoundClass.seion,
      hiraKanaIds: ['hira-wa', 'hira-wo', 'hira-n'],
    ),
  ];

  static const _dakutenRows = <KanaRow>[
    KanaRow(
      id: 'daku-ga',
      label: 'が行',
      soundClass: SoundClass.dakuten,
      hiraKanaIds: ['hira-ga', 'hira-gi', 'hira-gu', 'hira-ge', 'hira-go'],
    ),
    KanaRow(
      id: 'daku-za',
      label: 'ざ行',
      soundClass: SoundClass.dakuten,
      hiraKanaIds: ['hira-za', 'hira-ji', 'hira-zu', 'hira-ze', 'hira-zo'],
    ),
    KanaRow(
      id: 'daku-da',
      label: 'だ行',
      soundClass: SoundClass.dakuten,
      hiraKanaIds: ['hira-da', 'hira-di', 'hira-du', 'hira-de', 'hira-do'],
    ),
    KanaRow(
      id: 'daku-ba',
      label: 'ば行',
      soundClass: SoundClass.dakuten,
      hiraKanaIds: ['hira-ba', 'hira-bi', 'hira-bu', 'hira-be', 'hira-bo'],
    ),
  ];

  static const _handakutenRow = KanaRow(
    id: 'handaku-pa',
    label: 'ぱ行',
    soundClass: SoundClass.handakuten,
    hiraKanaIds: ['hira-pa', 'hira-pi', 'hira-pu', 'hira-pe', 'hira-po'],
  );

  static final _yoonRows = <KanaRow>[
    for (final spec in _yoonSpecs)
      KanaRow(
        id: spec.$1,
        label: spec.$2,
        soundClass: SoundClass.yoon,
        hiraKanaIds: spec.$3,
      ),
  ];

  static const _yoonSpecs = <(String, String, List<String>)>[
    ('yoon-k', 'きゃ行', ['hira-kya', 'hira-kyu', 'hira-kyo']),
    ('yoon-s', 'しゃ行', ['hira-sha', 'hira-shu', 'hira-sho']),
    ('yoon-t', 'ちゃ行', ['hira-cha', 'hira-chu', 'hira-cho']),
    ('yoon-n', 'にゃ行', ['hira-nya', 'hira-nyu', 'hira-nyo']),
    ('yoon-h', 'ひゃ行', ['hira-hya', 'hira-hyu', 'hira-hyo']),
    ('yoon-m', 'みゃ行', ['hira-mya', 'hira-myu', 'hira-myo']),
    ('yoon-r', 'りゃ行', ['hira-rya', 'hira-ryu', 'hira-ryo']),
    ('yoon-g', 'ぎゃ行', ['hira-gya', 'hira-gyu', 'hira-gyo']),
    ('yoon-j', 'じゃ行', ['hira-ja', 'hira-ju', 'hira-jo']),
    ('yoon-b', 'びゃ行', ['hira-bya', 'hira-byu', 'hira-byo']),
    ('yoon-p', 'ぴゃ行', ['hira-pya', 'hira-pyu', 'hira-pyo']),
    ('yoon-f', 'ふぁ行', ['hira-fa', 'hira-fi', 'hira-fe', 'hira-fo']),
  ];

  static const _sokuonRow = KanaRow(
    id: 'sokuon',
    label: '促音',
    soundClass: SoundClass.sokuon,
    hiraKanaIds: ['hira-tsu-small'],
  );

  static const _choonpuRow = KanaRow(
    id: 'choonpu',
    label: '長音',
    soundClass: SoundClass.choonpu,
    hiraKanaIds: ['hira-choonpu'],
  );
}
