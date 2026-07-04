import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../content/corpus.dart';
import '../data/progress_record_codec.dart';
import '../data/progress_store.dart';
import '../data/progress_transfer.dart';
import '../domain/kana.dart';
import '../domain/kana_fsrs.dart';
import '../domain/kana_row.dart';
import '../domain/practice_item.dart';
import '../domain/progress_record.dart';
import '../domain/row_gate.dart';
import '../domain/session_scheduler.dart';
import '../domain/word_answer_judge.dart';

class ProgressController extends ChangeNotifier {
  final ProgressStore _store;
  final RowGate _rowGate;
  final KanaFsrs _fsrs;
  final SessionScheduler _scheduler;
  Future<void> Function(ProgressRecord record)? onRecordSaved;

  ProgressRecord _record = ProgressRecord.empty();
  Corpus? _corpus;
  var _loaded = false;

  ProgressController(
    this._store, {
    RowGate? rowGate,
    KanaFsrs? fsrs,
    SessionScheduler? scheduler,
  }) : _rowGate = rowGate ?? RowGate(),
       _fsrs = fsrs ?? KanaFsrs(),
       _scheduler = scheduler ?? SessionScheduler(rowGate: rowGate, fsrs: fsrs);

  ProgressRecord get record => _record;
  RowGate get rowGate => _rowGate;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    _record = await _store.load();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setCorpus(Corpus corpus) async {
    _corpus = corpus;
  }

  Corpus get corpus {
    final c = _corpus;
    if (c == null) {
      throw StateError('Corpus not loaded');
    }
    return c;
  }

  List<PracticeItem> buildSession({DateTime? now, KanaRow? focusRow}) =>
      _scheduler.buildSession(
        record: _record,
        corpus: corpus,
        now: now,
        focusRow: focusRow,
      );

  int get dueCount => _scheduler.dueCount(_record);
  int get weakCount => _scheduler.weakCount(_record);

  bool get phrasesUnlocked =>
      _rowGate.phrasesUnlocked(stage: _record.stage, cards: _record.fsrsCards);

  KanaRow? get currentRow =>
      _rowGate.currentRow(stage: _record.stage, cards: _record.fsrsCards);

  (int completed, int total) get rowProgress =>
      _rowGate.rowProgress(stage: _record.stage, cards: _record.fsrsCards);

  Set<String> get unlockedKanaIds =>
      _rowGate.unlockedKanaIds(stage: _record.stage, cards: _record.fsrsCards);

  Set<String> unlockedKanaIdsFor(Script script) =>
      _rowGate.unlockedKanaIdsForScript(
        stage: _record.stage,
        script: script,
        cards: _record.fsrsCards,
      );

  double retrievabilityFor(String kanaId, {DateTime? now}) {
    final card = _record.fsrsCards[kanaId];
    if (card == null) return 0;
    return _fsrs.retrievability(card, now: now);
  }

  int masteryPercentFor(String kanaId, {DateTime? now}) =>
      (retrievabilityFor(kanaId, now: now) * 100).round();

  /// Learner used optional audio during a question — penalize silently.
  Future<void> recordAudioHint({required List<String> kanaIds}) async {
    if (kanaIds.isEmpty) return;
    final now = DateTime.now().toUtc();
    for (final kanaId in kanaIds) {
      var card = _fsrs.cardFor(kanaId, _record.fsrsCards, now: now);
      card = _fsrs.reviewWrong(card, now: now).card;
      _record = _record.upsertCard(kanaId, card);
    }
    _record = _record.appendErrors(kanaIds, now);
    _record = _rowGate.advanceStageIfReady(_record, now: now);
    await _persist();
  }

  Future<void> recordSingleKanaResult({
    required String kanaId,
    required bool correct,
  }) async {
    final now = DateTime.now().toUtc();
    var card = _fsrs.cardFor(kanaId, _record.fsrsCards, now: now);
    if (correct) {
      card = _fsrs.reviewCorrect(card, now: now).card;
    } else {
      card = _fsrs.reviewWrong(card, now: now).card;
      _record = _record.appendErrors([kanaId], now);
    }
    _record = _record.upsertCard(kanaId, card);
    _record = _rowGate.advanceStageIfReady(_record, now: now);
    await _persist();
  }

  Future<void> recordScriptContrastResult({
    required String answerKanaId,
    required bool correct,
  }) async {
    await recordSingleKanaResult(kanaId: answerKanaId, correct: correct);
  }

  Future<void> recordWordResult({
    required CorpusWord word,
    required String submittedKana,
  }) async {
    await _recordCarrierResult(carrier: word, submittedKana: submittedKana);
  }

  Future<void> recordPhraseResult({
    required CorpusPhrase phrase,
    required String submittedKana,
  }) async {
    await _recordCarrierResult(carrier: phrase, submittedKana: submittedKana);
  }

  Future<void> _recordCarrierResult({
    required KanaCarrier carrier,
    required String submittedKana,
  }) async {
    final alignment = CarrierAnswerJudge.align(carrier, submittedKana);
    final now = DateTime.now().toUtc();

    if (alignment.allCorrect) {
      for (final kanaId in carrier.kanaIds) {
        var card = _fsrs.cardFor(kanaId, _record.fsrsCards, now: now);
        card = _fsrs.reviewCorrect(card, now: now).card;
        _record = _record.upsertCard(kanaId, card);
      }
    } else {
      final wrong = alignment.wrongKanaIds.toSet();
      final right = carrier.kanaIds.where((id) => !wrong.contains(id));
      for (final kanaId in right) {
        var card = _fsrs.cardFor(kanaId, _record.fsrsCards, now: now);
        card = _fsrs.reviewCorrect(card, now: now).card;
        _record = _record.upsertCard(kanaId, card);
      }
      for (final kanaId in wrong) {
        var card = _fsrs.cardFor(kanaId, _record.fsrsCards, now: now);
        card = _fsrs.reviewWrong(card, now: now).card;
        _record = _record.upsertCard(kanaId, card);
      }
      _record = _record.appendErrors(wrong, now);
    }

    _record = _rowGate.advanceStageIfReady(_record, now: now);
    await _persist();
  }

  String exportProgressJsonPretty() => const JsonEncoder.withIndent(
    '  ',
  ).convert(ProgressRecordCodec.toJson(_record));

  Future<void> importProgressJson(String json) async {
    final map = ProgressTransfer.validateAndParse(json);
    _record = ProgressRecordCodec.fromJson(map);
    await _persist();
  }

  Future<void> replaceFromSync(ProgressRecord record) async {
    _record = record;
    await _persist(notifySync: false);
  }

  Future<void> _persist({bool notifySync = true}) async {
    await _store.save(_record);
    notifyListeners();
    if (notifySync) {
      final callback = onRecordSaved;
      if (callback != null) unawaited(callback(_record));
    }
  }
}
