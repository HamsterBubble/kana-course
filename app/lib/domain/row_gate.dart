import 'package:fsrs/fsrs.dart';

import 'kana.dart';
import 'kana_fsrs.dart';
import 'kana_row.dart';
import 'progress_record.dart';
import 'study_stage.dart';

/// Row gate and Stage progression predicates. See CONTEXT.md "Row gate".
class RowGate {
  final KanaFsrs fsrs;

  RowGate({KanaFsrs? fsrs}) : fsrs = fsrs ?? KanaFsrs();

  Script scriptFor(StudyStage stage) => stage.primaryScript;

  List<KanaRow> rowsFor(StudyStage stage) {
    if (stage == StudyStage.mixed) return const [];
    return KanaRowCatalog.rowsFor(scriptFor(stage));
  }

  List<Kana> allKanaFor(StudyStage stage) {
    if (stage == StudyStage.mixed) {
      return [
        ...KanaRowCatalog.allKanaFor(Script.hiragana),
        ...KanaRowCatalog.allKanaFor(Script.katakana),
      ];
    }
    return KanaRowCatalog.allKanaFor(scriptFor(stage));
  }

  /// Unlocked ids for chart display of [script] given current [record.stage].
  Set<String> unlockedKanaIdsForScript({
    required StudyStage stage,
    required Script script,
    required Map<String, Card> cards,
    DateTime? now,
  }) {
    if (script == Script.hiragana) {
      if (stage == StudyStage.hiragana) {
        return unlockedKanaIds(stage: stage, cards: cards, now: now);
      }
      return KanaRowCatalog.allKanaFor(Script.hiragana).map((k) => k.id).toSet();
    }
    if (stage == StudyStage.hiragana) return {};
    if (stage == StudyStage.katakana) {
      return unlockedKanaIds(stage: stage, cards: cards, now: now);
    }
    return KanaRowCatalog.allKanaFor(Script.katakana).map((k) => k.id).toSet();
  }

  bool rowComplete({
    required KanaRow row,
    required StudyStage stage,
    required Map<String, Card> cards,
    DateTime? now,
  }) {
    for (final kana in row.kanaFor(scriptFor(stage))) {
      final card = cards[kana.id];
      if (card == null || !fsrs.meetsMastery(card, now: now)) {
        return false;
      }
    }
    return true;
  }

  /// First incomplete row, or null when every row in [stage] is complete.
  KanaRow? currentRow({
    required StudyStage stage,
    required Map<String, Card> cards,
    DateTime? now,
  }) {
    if (stage == StudyStage.mixed) return null;
    for (final row in rowsFor(stage)) {
      if (!rowComplete(row: row, stage: stage, cards: cards, now: now)) {
        return row;
      }
    }
    return null;
  }

  /// Kana ids from all completed rows plus the active row.
  Set<String> unlockedKanaIds({
    required StudyStage stage,
    required Map<String, Card> cards,
    DateTime? now,
  }) {
    if (stage == StudyStage.mixed) {
      return allKanaFor(stage).map((k) => k.id).toSet();
    }
    final script = scriptFor(stage);
    final ids = <String>{};
    for (final row in rowsFor(stage)) {
      ids.addAll(row.kanaIdsFor(script));
      if (!rowComplete(row: row, stage: stage, cards: cards, now: now)) {
        break;
      }
    }
    return ids;
  }

  /// Completed row count / total rows in [stage].
  (int completed, int total) rowProgress({
    required StudyStage stage,
    required Map<String, Card> cards,
    DateTime? now,
  }) {
    if (stage == StudyStage.mixed) {
      final total = rowsFor(StudyStage.hiragana).length +
          rowsFor(StudyStage.katakana).length;
      return (total, total);
    }
    final rows = rowsFor(stage);
    var done = 0;
    for (final row in rows) {
      if (rowComplete(row: row, stage: stage, cards: cards, now: now)) {
        done++;
      } else {
        break;
      }
    }
    return (done, rows.length);
  }

  double stageMasteryRatio({
    required StudyStage stage,
    required Map<String, Card> cards,
    DateTime? now,
  }) {
    final all = allKanaFor(stage);
    if (all.isEmpty) return 0;
    var mastered = 0;
    for (final kana in all) {
      final card = cards[kana.id];
      if (card != null && fsrs.meetsMastery(card, now: now)) {
        mastered++;
      }
    }
    return mastered / all.length;
  }

  bool phrasesUnlocked({
    required StudyStage stage,
    required Map<String, Card> cards,
    DateTime? now,
  }) =>
      stageMasteryRatio(stage: stage, cards: cards, now: now) >=
      KanaRowCatalog.phraseUnlockRatio;

  /// Advance [record.stage] when every row in the current stage is complete.
  ProgressRecord advanceStageIfReady(ProgressRecord record, {DateTime? now}) {
    final current = record.stage;
    final allDone = currentRow(stage: current, cards: record.fsrsCards, now: now) ==
        null;
    if (!allDone) return record;
    final next = current.next;
    if (next == null) return record;
    return record.copyWith(stage: next);
  }
}
