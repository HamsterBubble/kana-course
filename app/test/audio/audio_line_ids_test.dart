import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/audio/audio_line_ids.dart';

void main() {
  test('AudioLineIds stable prefixes', () {
    expect(AudioLineIds.kana('hira-a'), 'kana-hira-a');
    expect(AudioLineIds.word('w-001'), 'word-w-001');
    expect(AudioLineIds.phrase('p-hello'), 'phrase-p-hello');
  });
}
