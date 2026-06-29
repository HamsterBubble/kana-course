import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/kana.dart';
import 'package:japanese_courses/domain/kana_registry.dart';

void main() {
  group('KanaRegistry', () {
    test('every kana has a unique id', () {
      final ids = <String>{};
      for (final k in KanaRegistry.all) {
        expect(ids.add(k.id), true, reason: 'duplicate id ${k.id}');
      }
    });

    test('every kana has non-empty hiragana, katakana, romaji', () {
      for (final k in KanaRegistry.all) {
        expect(k.hiragana, isNotEmpty, reason: k.id);
        expect(k.katakana, isNotEmpty, reason: k.id);
        expect(k.romaji, isNotEmpty, reason: k.id);
      }
    });

    test('seion covers all 46 sounds in both scripts (92 entries)', () {
      expect(KanaRegistry.count(SoundClass.seion, Script.hiragana), 46);
      expect(KanaRegistry.count(SoundClass.seion, Script.katakana), 46);
    });

    test('dakuten covers all 20 voiced sounds in both scripts', () {
      expect(KanaRegistry.count(SoundClass.dakuten, Script.hiragana), 20);
      expect(KanaRegistry.count(SoundClass.dakuten, Script.katakana), 20);
    });

    test('handakuten covers all 5 semi-voiced sounds in both scripts', () {
      expect(KanaRegistry.count(SoundClass.handakuten, Script.hiragana), 5);
      expect(KanaRegistry.count(SoundClass.handakuten, Script.katakana), 5);
    });

    test('yoon covers the practical Duolingo subset (37 sounds × 2 scripts)', () {
      expect(KanaRegistry.count(SoundClass.yoon, Script.hiragana), 37);
      expect(KanaRegistry.count(SoundClass.yoon, Script.katakana), 37);
    });

    test('sokuon and choonpu exist in both scripts', () {
      expect(KanaRegistry.count(SoundClass.sokuon, Script.hiragana), 1);
      expect(KanaRegistry.count(SoundClass.sokuon, Script.katakana), 1);
      expect(KanaRegistry.count(SoundClass.choonpu, Script.hiragana), 1);
      expect(KanaRegistry.count(SoundClass.choonpu, Script.katakana), 1);
    });

    test('byId round-trips for hiragana あ and katakana ア', () {
      final hiraA = KanaRegistry.byId('hira-a');
      expect(hiraA, isNotNull);
      expect(hiraA!.hiragana, 'あ');
      expect(hiraA.katakana, 'ア');
      expect(hiraA.romaji, 'a');
      expect(hiraA.script, Script.hiragana);

      final kataA = KanaRegistry.byId('kata-a');
      expect(kataA, isNotNull);
      expect(kataA!.glyph, 'ア');
      expect(kataA.script, Script.katakana);
    });

    test('counterpartId links hira-a ↔ kata-a', () {
      final hiraA = KanaRegistry.byId('hira-a')!;
      expect(hiraA.counterpartId(), 'kata-a');
      expect(KanaRegistry.counterpart(hiraA)!.id, 'kata-a');

      final kataA = KanaRegistry.byId('kata-a')!;
      expect(kataA.counterpartId(), 'hira-a');
    });

    test('Hepburn quirks: し=shi, ち=chi, つ=tsu, ふ=fu, じ=ji', () {
      expect(KanaRegistry.byId('hira-shi')!.romaji, 'shi');
      expect(KanaRegistry.byId('hira-chi')!.romaji, 'chi');
      expect(KanaRegistry.byId('hira-tsu')!.romaji, 'tsu');
      expect(KanaRegistry.byId('hira-fu')!.romaji, 'fu');
      expect(KanaRegistry.byId('hira-ji')!.romaji, 'ji');
    });

    test('ぢ and づ share romaji with じ and ず but have distinct ids', () {
      final ji = KanaRegistry.byId('hira-ji')!;
      final di = KanaRegistry.byId('hira-di')!;
      expect(ji.id, isNot(di.id));
      expect(ji.romaji, di.romaji); // both 'ji'
      expect(ji.hiragana, isNot(di.hiragana)); // じ vs ぢ

      final zu = KanaRegistry.byId('hira-zu')!;
      final du = KanaRegistry.byId('hira-du')!;
      expect(zu.id, isNot(du.id));
      expect(zu.romaji, du.romaji); // both 'zu'
    });

    test('byId returns null for unknown ids', () {
      expect(KanaRegistry.byId('does-not-exist'), isNull);
    });

    test('byRomaji returns null for unknown romaji', () {
      expect(KanaRegistry.byRomaji('xyz', Script.hiragana), isNull);
    });
  });
}
