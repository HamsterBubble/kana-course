import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/kana.dart';
import 'package:japanese_courses/domain/kana_registry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Set<String> hiraIds;
  late Set<String> kataIds;
  late Set<String> corpusHira;
  late Set<String> corpusKata;

  setUpAll(() async {
    hiraIds = KanaRegistry.all
        .where((k) => k.script == Script.hiragana)
        .map((k) => k.id)
        .toSet();
    kataIds = KanaRegistry.all
        .where((k) => k.script == Script.katakana)
        .map((k) => k.id)
        .toSet();

    final wordsRaw = await rootBundle.loadString('assets/corpus/words.json');
    final phrasesRaw = await rootBundle.loadString('assets/corpus/phrases.json');
    final words = jsonDecode(wordsRaw) as List<dynamic>;
    final phrases = jsonDecode(phrasesRaw) as List<dynamic>;

    corpusHira = {};
    corpusKata = {};
    for (final item in [...words, ...phrases]) {
      final map = item as Map<String, dynamic>;
      final kana = map['kana'] as String;
      final ids = [
        for (final id in map['kanaIds'] as List<dynamic>) id as String,
      ];
      final joined = ids.map((id) => KanaRegistry.byId(id)!.glyph).join();
      expect(kana, joined, reason: 'kanaIds must match kana for ${map['id']}');

      for (final id in ids) {
        if (id.startsWith('hira-')) corpusHira.add(id);
        if (id.startsWith('kata-')) corpusKata.add(id);
      }
    }
  });

  test('corpus covers every hiragana id', () {
    expect(corpusHira, hiraIds);
  });

  test('corpus covers every katakana id', () {
    expect(corpusKata, kataIds);
  });

  test('corpus has substantial word and phrase counts', () {
    expect(corpusHira.length, greaterThanOrEqualTo(110));
    expect(corpusKata.length, greaterThanOrEqualTo(110));
  });
}
