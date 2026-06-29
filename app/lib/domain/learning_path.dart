import 'kana_registry.dart';
import 'lesson.dart';

/// The ordered sequence of all Lessons covering the Scope. Strictly linear
/// — no skipping ahead. See CONTEXT.md "Learning path".
///
/// Lookups by id and "lesson before" are O(1)-ish. Unlock decisions live in
/// ProgressGate, not here.
class LearningPath {
  final List<Lesson> _ordered;

  LearningPath({required List<Lesson> lessons})
      : _ordered = List<Lesson>.unmodifiable(
          List<Lesson>.from(lessons)
            ..sort((a, b) => a.order.compareTo(b.order)),
        );

  List<Lesson> get lessons => _ordered;
  bool get isEmpty => _ordered.isEmpty;
  int get length => _ordered.length;

  Lesson? byId(String id) {
    final i = _ordered.indexWhere((l) => l.id == id);
    return i < 0 ? null : _ordered[i];
  }

  Lesson? get firstLesson => _ordered.isEmpty ? null : _ordered.first;

  /// The Lesson immediately preceding [lessonId] on the path, or null if
  /// [lessonId] is the first lesson or not on the path.
  Lesson? lessonBefore(String lessonId) {
    final i = _ordered.indexWhere((l) => l.id == lessonId);
    if (i <= 0) return null;
    return _ordered[i - 1];
  }

  /// True if every kana the Learner needs to know (the full Scope) is
  /// covered by some Lesson's introduced batch. Used in tests to keep the
  /// default curriculum honest.
  bool coversScope(Iterable<String> scopeKanaIds) {
    final introduced = <String>{};
    for (final lesson in _ordered) {
      introduced.addAll(lesson.introducedKanaIds);
    }
    return introduced.containsAll(scopeKanaIds);
  }
}

/// Default curriculum: hiragana first (seion → dakuten/handakuten → yōon +
/// sokuon/choonpu), then katakana mirroring the same order with the
/// cross-script prerequisite rule. Batch sizes stay in the 4–7 range per
/// CONTEXT.md "Lesson batch".
///
/// The order is curated, not algorithmic — pacing decisions (which kana to
/// group, where to insert review lessons) are craft calls per Q18 and the
/// "vowel-first then consonants" rule.
final LearningPath defaultLearningPath = LearningPath(lessons: _defaultLessons);

final List<Lesson> _defaultLessons = [
  // === Hiragana — seion ===
  // 1. Vowel row first.
  KanaLesson(
    id: 'hira-01',
    order: 1,
    title: '平假名 1：あいうえお',
    introducedKanaIds: ['hira-a', 'hira-i', 'hira-u', 'hira-e', 'hira-o'],
  ),
  // 2–4. Easy consonant rows: k, s, t.
  KanaLesson(
    id: 'hira-02',
    order: 2,
    title: '平假名 2：かきくけこ',
    introducedKanaIds: ['hira-ka', 'hira-ki', 'hira-ku', 'hira-ke', 'hira-ko'],
  ),
  KanaLesson(
    id: 'hira-03',
    order: 3,
    title: '平假名 3：さしすせそ',
    introducedKanaIds: ['hira-sa', 'hira-shi', 'hira-su', 'hira-se', 'hira-so'],
  ),
  KanaLesson(
    id: 'hira-04',
    order: 4,
    title: '平假名 4：たちつてと',
    introducedKanaIds: ['hira-ta', 'hira-chi', 'hira-tsu', 'hira-te', 'hira-to'],
  ),
  // 5. Review after the first four rows.
  ReviewLesson(id: 'hira-05', order: 5, title: '复习 1：清音 前 4 行'),
  // 6–9. n, h, m, y rows.
  KanaLesson(
    id: 'hira-06',
    order: 6,
    title: '平假名 5：なにぬねの',
    introducedKanaIds: ['hira-na', 'hira-ni', 'hira-nu', 'hira-ne', 'hira-no'],
  ),
  KanaLesson(
    id: 'hira-07',
    order: 7,
    title: '平假名 6：はひふへほ',
    introducedKanaIds: ['hira-ha', 'hira-hi', 'hira-fu', 'hira-he', 'hira-ho'],
  ),
  KanaLesson(
    id: 'hira-08',
    order: 8,
    title: '平假名 7：まみむめも',
    introducedKanaIds: ['hira-ma', 'hira-mi', 'hira-mu', 'hira-me', 'hira-mo'],
  ),
  KanaLesson(
    id: 'hira-09',
    order: 9,
    title: '平假名 8：やゆよ',
    introducedKanaIds: ['hira-ya', 'hira-yu', 'hira-yo'],
  ),
  // 10–11. r, w+n rows.
  KanaLesson(
    id: 'hira-10',
    order: 10,
    title: '平假名 9：らりるれろ',
    introducedKanaIds: ['hira-ra', 'hira-ri', 'hira-ru', 'hira-re', 'hira-ro'],
  ),
  KanaLesson(
    id: 'hira-11',
    order: 11,
    title: '平假名 10：わをん',
    introducedKanaIds: ['hira-wa', 'hira-wo', 'hira-n'],
  ),
  ReviewLesson(id: 'hira-12', order: 12, title: '复习 2：清音全部'),

  // === Hiragana — dakuten/handakuten ===
  KanaLesson(
    id: 'hira-13',
    order: 13,
    title: '浊音 1：がぎぐげご・ざじずぜぞ',
    introducedKanaIds: [
      'hira-ga', 'hira-gi', 'hira-gu', 'hira-ge', 'hira-go',
      'hira-za', 'hira-ji', 'hira-zu', 'hira-ze', 'hira-zo',
    ],
  ),
  KanaLesson(
    id: 'hira-14',
    order: 14,
    title: '浊音 2：だぢづでど・ばびぶべぼ',
    introducedKanaIds: [
      'hira-da', 'hira-di', 'hira-du', 'hira-de', 'hira-do',
      'hira-ba', 'hira-bi', 'hira-bu', 'hira-be', 'hira-bo',
    ],
  ),
  KanaLesson(
    id: 'hira-15',
    order: 15,
    title: '半浊音：ぱぴぷぺぽ',
    introducedKanaIds: ['hira-pa', 'hira-pi', 'hira-pu', 'hira-pe', 'hira-po'],
  ),
  ReviewLesson(id: 'hira-16', order: 16, title: '复习 3：浊音/半浊音'),

  // === Hiragana — yōon + sokuon/choonpu ===
  // Sokuon/choonpu are taught alongside the first yōon batch (they appear
  // together in real words like きって, コーヒー).
  KanaLesson(
    id: 'hira-17',
    order: 17,
    title: '拗音与促音 1：きゃきゅきょ・しゃしゅしょ・促音・长音',
    introducedKanaIds: [
      'hira-kya', 'hira-kyu', 'hira-kyo',
      'hira-sha', 'hira-shu', 'hira-sho',
      'hira-tsu-small',
      'hira-choonpu',
    ],
  ),
  KanaLesson(
    id: 'hira-18',
    order: 18,
    title: '拗音 2：ちゃちゅちょ・にゃにゅにょ・ひゃひゅひょ',
    introducedKanaIds: [
      'hira-cha', 'hira-chu', 'hira-cho',
      'hira-nya', 'hira-nyu', 'hira-nyo',
      'hira-hya', 'hira-hyu', 'hira-hyo',
    ],
  ),
  KanaLesson(
    id: 'hira-19',
    order: 19,
    title: '拗音 3：みゃみゅみょ・りゃりゅりょ',
    introducedKanaIds: [
      'hira-mya', 'hira-myu', 'hira-myo',
      'hira-rya', 'hira-ryu', 'hira-ryo',
    ],
  ),
  KanaLesson(
    id: 'hira-20',
    order: 20,
    title: '浊音拗音：ぎゃぎゅぎょ・じゃじゅじょ・びゃびゅびょ・ぴゃぴゅぴょ',
    introducedKanaIds: [
      'hira-gya', 'hira-gyu', 'hira-gyo',
      'hira-ja', 'hira-ju', 'hira-jo',
      'hira-bya', 'hira-byu', 'hira-byo',
      'hira-pya', 'hira-pyu', 'hira-pyo',
    ],
  ),
  KanaLesson(
    id: 'hira-21',
    order: 21,
    title: '外来语拗音：ふぁふぃふぇふぉ',
    introducedKanaIds: ['hira-fa', 'hira-fi', 'hira-fe', 'hira-fo'],
  ),
  ReviewLesson(id: 'hira-22', order: 22, title: '复习 4：平假名全部完成'),

  // === Katakana — mirrors hiragana with cross-script prerequisites ===
  // Every katakana lesson's prerequisiteMasteredIds lists the matching
  // hiragana romaji as Mastered, per CONTEXT.md "Kata after hira".
  KanaLesson(
    id: 'kata-01',
    order: 23,
    title: '片假名 1：アイウエオ',
    introducedKanaIds: ['kata-a', 'kata-i', 'kata-u', 'kata-e', 'kata-o'],
    prerequisiteMasteredIds: ['hira-a', 'hira-i', 'hira-u', 'hira-e', 'hira-o'],
  ),
  KanaLesson(
    id: 'kata-02',
    order: 24,
    title: '片假名 2：カキクケコ',
    introducedKanaIds: ['kata-ka', 'kata-ki', 'kata-ku', 'kata-ke', 'kata-ko'],
    prerequisiteMasteredIds: ['hira-ka', 'hira-ki', 'hira-ku', 'hira-ke', 'hira-ko'],
  ),
  KanaLesson(
    id: 'kata-03',
    order: 25,
    title: '片假名 3：サシスセソ',
    introducedKanaIds: ['kata-sa', 'kata-shi', 'kata-su', 'kata-se', 'kata-so'],
    prerequisiteMasteredIds: ['hira-sa', 'hira-shi', 'hira-su', 'hira-se', 'hira-so'],
  ),
  KanaLesson(
    id: 'kata-04',
    order: 26,
    title: '片假名 4：タチツテト',
    introducedKanaIds: ['kata-ta', 'kata-chi', 'kata-tsu', 'kata-te', 'kata-to'],
    prerequisiteMasteredIds: ['hira-ta', 'hira-chi', 'hira-tsu', 'hira-te', 'hira-to'],
  ),
  ReviewLesson(id: 'kata-05', order: 27, title: '复习 5：片假名清音 前 4 行'),
  KanaLesson(
    id: 'kata-06',
    order: 28,
    title: '片假名 5：ナニヌネノ',
    introducedKanaIds: ['kata-na', 'kata-ni', 'kata-nu', 'kata-ne', 'kata-no'],
    prerequisiteMasteredIds: ['hira-na', 'hira-ni', 'hira-nu', 'hira-ne', 'hira-no'],
  ),
  KanaLesson(
    id: 'kata-07',
    order: 29,
    title: '片假名 6：ハヒフヘホ',
    introducedKanaIds: ['kata-ha', 'kata-hi', 'kata-fu', 'kata-he', 'kata-ho'],
    prerequisiteMasteredIds: ['hira-ha', 'hira-hi', 'hira-fu', 'hira-he', 'hira-ho'],
  ),
  KanaLesson(
    id: 'kata-08',
    order: 30,
    title: '片假名 7：マミムメモ',
    introducedKanaIds: ['kata-ma', 'kata-mi', 'kata-mu', 'kata-me', 'kata-mo'],
    prerequisiteMasteredIds: ['hira-ma', 'hira-mi', 'hira-mu', 'hira-me', 'hira-mo'],
  ),
  KanaLesson(
    id: 'kata-09',
    order: 31,
    title: '片假名 8：ヤユヨ',
    introducedKanaIds: ['kata-ya', 'kata-yu', 'kata-yo'],
    prerequisiteMasteredIds: ['hira-ya', 'hira-yu', 'hira-yo'],
  ),
  KanaLesson(
    id: 'kata-10',
    order: 32,
    title: '片假名 9：ラリルレロ',
    introducedKanaIds: ['kata-ra', 'kata-ri', 'kata-ru', 'kata-re', 'kata-ro'],
    prerequisiteMasteredIds: ['hira-ra', 'hira-ri', 'hira-ru', 'hira-re', 'hira-ro'],
  ),
  KanaLesson(
    id: 'kata-11',
    order: 33,
    title: '片假名 10：ワヲン',
    introducedKanaIds: ['kata-wa', 'kata-wo', 'kata-n'],
    prerequisiteMasteredIds: ['hira-wa', 'hira-wo', 'hira-n'],
  ),
  ReviewLesson(id: 'kata-12', order: 34, title: '复习 6：片假名清音全部'),
  KanaLesson(
    id: 'kata-13',
    order: 35,
    title: '片假名浊音 1：ガギグゲゴ・ザジズゼゾ',
    introducedKanaIds: [
      'kata-ga', 'kata-gi', 'kata-gu', 'kata-ge', 'kata-go',
      'kata-za', 'kata-ji', 'kata-zu', 'kata-ze', 'kata-zo',
    ],
    prerequisiteMasteredIds: [
      'hira-ga', 'hira-gi', 'hira-gu', 'hira-ge', 'hira-go',
      'hira-za', 'hira-ji', 'hira-zu', 'hira-ze', 'hira-zo',
    ],
  ),
  KanaLesson(
    id: 'kata-14',
    order: 36,
    title: '片假名浊音 2：ダヂヅデド・バビブベボ',
    introducedKanaIds: [
      'kata-da', 'kata-di', 'kata-du', 'kata-de', 'kata-do',
      'kata-ba', 'kata-bi', 'kata-bu', 'kata-be', 'kata-bo',
    ],
    prerequisiteMasteredIds: [
      'hira-da', 'hira-di', 'hira-du', 'hira-de', 'hira-do',
      'hira-ba', 'hira-bi', 'hira-bu', 'hira-be', 'hira-bo',
    ],
  ),
  KanaLesson(
    id: 'kata-15',
    order: 37,
    title: '片假名半浊音：パピプペポ',
    introducedKanaIds: ['kata-pa', 'kata-pi', 'kata-pu', 'kata-pe', 'kata-po'],
    prerequisiteMasteredIds: ['hira-pa', 'hira-pi', 'hira-pu', 'hira-pe', 'hira-po'],
  ),
  ReviewLesson(id: 'kata-16', order: 38, title: '复习 7：片假名浊音/半浊音'),
  KanaLesson(
    id: 'kata-17',
    order: 39,
    title: '片假名拗音与促音 1：キャキュキョ・シャシュショ・ッ・ー',
    introducedKanaIds: [
      'kata-kya', 'kata-kyu', 'kata-kyo',
      'kata-sha', 'kata-shu', 'kata-sho',
      'kata-tsu-small',
      'kata-choonpu',
    ],
    prerequisiteMasteredIds: [
      'hira-kya', 'hira-kyu', 'hira-kyo',
      'hira-sha', 'hira-shu', 'hira-sho',
      'hira-tsu-small', 'hira-choonpu',
    ],
  ),
  KanaLesson(
    id: 'kata-18',
    order: 40,
    title: '片假名拗音 2：チャチュチョ・ニャニュニョ・ヒャヒュヒョ',
    introducedKanaIds: [
      'kata-cha', 'kata-chu', 'kata-cho',
      'kata-nya', 'kata-nyu', 'kata-nyo',
      'kata-hya', 'kata-hyu', 'kata-hyo',
    ],
    prerequisiteMasteredIds: [
      'hira-cha', 'hira-chu', 'hira-cho',
      'hira-nya', 'hira-nyu', 'hira-nyo',
      'hira-hya', 'hira-hyu', 'hira-hyo',
    ],
  ),
  KanaLesson(
    id: 'kata-19',
    order: 41,
    title: '片假名拗音 3：ミャミュミョ・リャリュリョ',
    introducedKanaIds: [
      'kata-mya', 'kata-myu', 'kata-myo',
      'kata-rya', 'kata-ryu', 'kata-ryo',
    ],
    prerequisiteMasteredIds: [
      'hira-mya', 'hira-myu', 'hira-myo',
      'hira-rya', 'hira-ryu', 'hira-ryo',
    ],
  ),
  KanaLesson(
    id: 'kata-20',
    order: 42,
    title: '片假名浊音拗音：ギャギュギョ・ジャジュジョ・ビャビュビョ・ピャピュピョ',
    introducedKanaIds: [
      'kata-gya', 'kata-gyu', 'kata-gyo',
      'kata-ja', 'kata-ju', 'kata-jo',
      'kata-bya', 'kata-byu', 'kata-byo',
      'kata-pya', 'kata-pyu', 'kata-pyo',
    ],
    prerequisiteMasteredIds: [
      'hira-gya', 'hira-gyu', 'hira-gyo',
      'hira-ja', 'hira-ju', 'hira-jo',
      'hira-bya', 'hira-byu', 'hira-byo',
      'hira-pya', 'hira-pyu', 'hira-pyo',
    ],
  ),
  KanaLesson(
    id: 'kata-21',
    order: 43,
    title: '片假名外来语拗音：ファフィフェフォ',
    introducedKanaIds: ['kata-fa', 'kata-fi', 'kata-fe', 'kata-fo'],
    prerequisiteMasteredIds: ['hira-fa', 'hira-fi', 'hira-fe', 'hira-fo'],
  ),
  ReviewLesson(id: 'kata-22', order: 44, title: '复习 8：全部完成 🎉'),
];

/// Kana ids that the default Learning path must cover (every entry in the
/// registry). Used by tests to verify curriculum completeness.
final List<String> defaultScopeKanaIds = [
  for (final k in KanaRegistry.all) k.id,
];
