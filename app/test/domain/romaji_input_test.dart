import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/romaji_input.dart';

void main() {
  group('RomajiInput.normalize', () {
    test('lowercases and strips whitespace/hyphens', () {
      expect(RomajiInput.normalize('  A-I  '), 'ai');
      expect(RomajiInput.normalize('ko-hi-'), 'kohi');
    });

    test('folds macron vowels to doubled ascii', () {
      // T-ō-k-y-ō → t-oo-k-y-oo
      expect(RomajiInput.normalize('Tōkyō'), 'tookyoo');
      expect(RomajiInput.normalize('ū'), 'uu');
      expect(RomajiInput.normalize('ā'), 'aa');
      expect(RomajiInput.normalize('ī'), 'ii');
      expect(RomajiInput.normalize('ē'), 'ee');
    });

    test('strips long-vowel marker and apostrophe', () {
      // The ASCII long-vowel marker is stripped; kana chars are not.
      expect(RomajiInput.normalize('aーb'), 'ab');
      expect(RomajiInput.normalize("o'n"), 'on');
    });
  });

  group('RomajiInput.matches', () {
    test('single expected form', () {
      expect(RomajiInput.matches('a', 'a'), isTrue);
      expect(RomajiInput.matches('A', 'a'), isTrue);
      expect(RomajiInput.matches('shi', 'shi'), isTrue);
      expect(RomajiInput.matches('si', 'shi'), isFalse);
    });
  });

  group('RomajiInput.matchesAny', () {
    test('accepts any of several spellings', () {
      expect(RomajiInput.matchesAny('koohii', ['koohii', 'kohi']), isTrue);
      expect(RomajiInput.matchesAny('kohi', ['koohii', 'kohi']), isTrue);
      expect(RomajiInput.matchesAny('kōhī', ['koohii', 'kohi']), isTrue);
      expect(RomajiInput.matchesAny('kohhi', ['koohii', 'kohi']), isFalse);
    });
  });
}
