import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/check_passage.dart';

void main() {
  const passage = CheckPassage();

  CheckAnswer a(String id, {bool correct = false, bool retried = false}) =>
      CheckAnswer(
        questionId: id,
        correct: correct,
        retriedCorrect: retried,
      );

  group('CheckPassage', () {
    test('empty answer list does not pass', () {
      expect(passage.passes([]), false);
    });

    test('all correct first attempt passes', () {
      expect(
        passage.passes([a('q1', correct: true), a('q2', correct: true)]),
        true,
      );
    });

    test('below 80% first-attempt fails even with retries', () {
      // 1/3 = 33% first-attempt.
      expect(
        passage.passes([
          a('q1', correct: true),
          a('q2', correct: false, retried: true),
          a('q3', correct: false, retried: true),
        ]),
        false,
      );
    });

    test('exactly 80% first-attempt with all retried passes', () {
      // 4/5 = 80%, the 1 missed retried correctly.
      expect(
        passage.passes([
          a('q1', correct: true),
          a('q2', correct: true),
          a('q3', correct: true),
          a('q4', correct: true),
          a('q5', correct: false, retried: true),
        ]),
        true,
      );
    });

    test('80% first-attempt but missed item NOT retried fails', () {
      expect(
        passage.passes([
          a('q1', correct: true),
          a('q2', correct: true),
          a('q3', correct: true),
          a('q4', correct: true),
          a('q5', correct: false, retried: false),
        ]),
        false,
      );
    });

    test('just above 80% with one missed-not-retried fails', () {
      // 5/6 = 83%, but q6 missed and not retried.
      expect(
        passage.passes([
          a('q1', correct: true),
          a('q2', correct: true),
          a('q3', correct: true),
          a('q4', correct: true),
          a('q5', correct: true),
          a('q6', correct: false, retried: false),
        ]),
        false,
      );
    });

    test('firstAttemptCorrect counts only first-try correct', () {
      final answers = [
        a('q1', correct: true),
        a('q2', correct: false, retried: true),
      ];
      expect(passage.firstAttemptCorrect(answers), 1);
    });

    test('outstandingMissedIds lists missed-but-not-retried items', () {
      final answers = [
        a('q1', correct: true),
        a('q2', correct: false, retried: true),
        a('q3', correct: false, retried: false),
      ];
      expect(passage.outstandingMissedIds(answers), ['q3']);
    });

    test('boundary: 79% first-attempt fails', () {
      // 79/100.
      final answers = [
        for (var i = 0; i < 79; i++) a('q$i', correct: true),
        for (var i = 79; i < 100; i++) a('q$i', correct: false, retried: true),
      ];
      expect(passage.passes(answers), false);
    });
  });
}
