import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_courses/domain/kana.dart';
import 'package:japanese_courses/domain/row_gate.dart';
import 'package:japanese_courses/domain/study_stage.dart';

void main() {
  final gate = RowGate();

  test('katakana chart locked during hiragana stage', () {
    final ids = gate.unlockedKanaIdsForScript(
      stage: StudyStage.hiragana,
      script: Script.katakana,
      cards: const {},
    );
    expect(ids, isEmpty);
  });

  test('mixed stage unlocks all kana ids', () {
    final ids = gate.unlockedKanaIds(
      stage: StudyStage.mixed,
      cards: const {},
    );
    expect(ids.any((id) => id.startsWith('hira-')), true);
    expect(ids.any((id) => id.startsWith('kata-')), true);
  });

  test('mixed stage has no current row', () {
    expect(
      gate.currentRow(stage: StudyStage.mixed, cards: const {}),
      isNull,
    );
  });
}
