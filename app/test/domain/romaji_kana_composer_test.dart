import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/kana.dart';
import 'package:japanese_courses/domain/romaji_kana_composer.dart';

void main() {
  group('RomajiKanaComposer.compose — single kana', () {
    test('vowels', () {
      expect(RomajiKanaComposer.compose('a', Script.hiragana), 'あ');
      expect(RomajiKanaComposer.compose('i', Script.hiragana), 'い');
      expect(RomajiKanaComposer.compose('u', Script.katakana), 'ウ');
      expect(RomajiKanaComposer.compose('e', Script.katakana), 'エ');
      expect(RomajiKanaComposer.compose('o', Script.katakana), 'オ');
    });

    test('basic consonant rows', () {
      expect(RomajiKanaComposer.compose('ka', Script.hiragana), 'か');
      expect(RomajiKanaComposer.compose('ki', Script.hiragana), 'き');
      expect(RomajiKanaComposer.compose('ko', Script.hiragana), 'こ');
      expect(RomajiKanaComposer.compose('te', Script.katakana), 'テ');
      expect(RomajiKanaComposer.compose('yo', Script.katakana), 'ヨ');
    });

    test('Hepburn irregulars', () {
      expect(RomajiKanaComposer.compose('shi', Script.hiragana), 'し');
      expect(RomajiKanaComposer.compose('chi', Script.hiragana), 'ち');
      expect(RomajiKanaComposer.compose('tsu', Script.hiragana), 'つ');
      expect(RomajiKanaComposer.compose('fu', Script.katakana), 'フ');
      expect(RomajiKanaComposer.compose('ji', Script.katakana), 'ジ');
    });

    test('yōon', () {
      expect(RomajiKanaComposer.compose('kya', Script.hiragana), 'きゃ');
      expect(RomajiKanaComposer.compose('shu', Script.hiragana), 'しゅ');
      expect(RomajiKanaComposer.compose('cho', Script.hiragana), 'ちょ');
      expect(RomajiKanaComposer.compose('gyo', Script.katakana), 'ギョ');
      expect(RomajiKanaComposer.compose('pya', Script.katakana), 'ピャ');
    });

    test('foreign-loan yōon fa/fi/fe/fo', () {
      expect(RomajiKanaComposer.compose('fa', Script.katakana), 'ファ');
      expect(RomajiKanaComposer.compose('fi', Script.katakana), 'フィ');
      expect(RomajiKanaComposer.compose('fe', Script.katakana), 'フェ');
      expect(RomajiKanaComposer.compose('fo', Script.katakana), 'フォ');
    });
  });

  group('RomajiKanaComposer.compose — sequences', () {
    test('concatenates syllables', () {
      expect(RomajiKanaComposer.compose('a-i-u-e-o', Script.hiragana),
          'あいうえお');
      expect(RomajiKanaComposer.compose('sakura', Script.hiragana), 'さくら');
      expect(RomajiKanaComposer.compose('konnichiha', Script.hiragana),
          'こんにちは');
    });

    test('sokuon via doubled consonant', () {
      expect(RomajiKanaComposer.compose('gakko', Script.hiragana), 'がっこ');
      expect(RomajiKanaComposer.compose('matte', Script.hiragana), 'まって');
      expect(RomajiKanaComposer.compose('nippon', Script.katakana), 'ニッポン');
    });

    test('sokuon before chi (tch) and shi (ssh)', () {
      expect(RomajiKanaComposer.compose('matcha', Script.hiragana), 'まっちゃ');
      // "ssh" → っし + ゅ? Actually "sshu" → っしゅ.
      expect(RomajiKanaComposer.compose('asshu', Script.katakana), 'アッシュ');
    });

    test('double-n produces standalone ん', () {
      expect(RomajiKanaComposer.compose('anna', Script.hiragana), 'あんな');
    });

    test('particle は accepts ha', () {
      expect(RomajiKanaComposer.compose('ha', Script.hiragana), 'は');
    });

    test('trailing n commits to ん (matches Duolingo submit semantics)', () {
      // While typing, the Learner's final 'n' has nothing after it; we
      // commit it to ん so the submitted text is well-formed.
      expect(RomajiKanaComposer.compose('n', Script.hiragana), 'ん');
      expect(RomajiKanaComposer.compose('hon', Script.hiragana), 'ほん');
    });

    test('n followed by consonant → standalone ん', () {
      expect(RomajiKanaComposer.compose('sanma', Script.hiragana), 'さんま');
      // No long-vowel marker is synthesized; "konpyuta" → コンピュタ.
      expect(RomajiKanaComposer.compose('konpyuta', Script.katakana),
          'コンピュタ');
      // "kon" alone commits trailing n to ン.
      expect(RomajiKanaComposer.compose('kon', Script.katakana), 'コン');
    });

    test('case insensitive', () {
      expect(RomajiKanaComposer.compose('SAKURA', Script.hiragana), 'さくら');
      expect(RomajiKanaComposer.compose(' GaKkO ', Script.hiragana), 'がっこ');
    });

    test('empty input', () {
      expect(RomajiKanaComposer.compose('', Script.hiragana), '');
      expect(RomajiKanaComposer.compose('   ', Script.hiragana), '');
    });
  });
}
