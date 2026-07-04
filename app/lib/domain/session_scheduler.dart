import '../audio/audio_line_ids.dart';
import '../content/corpus.dart';
import 'kana.dart';
import 'kana_fsrs.dart';
import 'kana_registry.dart';
import 'kana_row.dart';
import 'practice_item.dart';
import 'progress_record.dart';
import 'row_gate.dart';
import 'study_stage.dart';

/// Assembles a [Session] practice list. See CONTEXT.md "Session scheduler".
class SessionScheduler {
  final RowGate rowGate;
  final KanaFsrs fsrs;

  SessionScheduler({
    RowGate? rowGate,
    KanaFsrs? fsrs,
  })  : rowGate = rowGate ?? RowGate(),
        fsrs = fsrs ?? KanaFsrs();

  static const defaultMaxItems = 24;
  static const weakErrorWindow = Duration(days: 7);
  static const weakErrorCount = 3;
  static const _maxWeakKanaItems = 6;
  static const _maxNewKanaItems = 5;

  List<PracticeItem> buildSession({
    required ProgressRecord record,
    required Corpus corpus,
    DateTime? now,
    KanaRow? focusRow,
    int maxItems = defaultMaxItems,
  }) {
    final utc = (now ?? DateTime.now()).toUtc();
    final stage = record.stage;

    if (stage == StudyStage.mixed) {
      return _buildMixedSession(
        record: record,
        corpus: corpus,
        now: utc,
        maxItems: maxItems,
      );
    }

    final script = rowGate.scriptFor(stage);
    final unlocked = rowGate.unlockedKanaIds(
      stage: stage,
      cards: record.fsrsCards,
      now: utc,
    );
    final phrasesOk = rowGate.phrasesUnlocked(
      stage: stage,
      cards: record.fsrsCards,
      now: utc,
    );
    final items = <PracticeItem>[];
    final usedKana = <String>{};
    final usedWords = <String>{};
    final usedPhrases = <String>{};
    var weakAdded = 0;
    var newAdded = 0;

    int carrierCount() =>
        items.where((i) => i is WordItem || i is PhraseItem).length;

    void addKana(String kanaId) {
      if (items.length >= maxItems || usedKana.contains(kanaId)) return;
      usedKana.add(kanaId);
      items.add(SingleKanaItem(
        kanaId: kanaId,
        audioLineId: AudioLineIds.kana(kanaId),
      ));
    }

    void addWord(CorpusWord word) {
      if (items.length >= maxItems || usedWords.contains(word.id)) return;
      usedWords.add(word.id);
      items.add(WordItem(word));
    }

    void addPhrase(CorpusPhrase phrase) {
      if (items.length >= maxItems || usedPhrases.contains(phrase.id)) return;
      usedPhrases.add(phrase.id);
      items.add(PhraseItem(phrase));
    }

    void addCarriersUntilBudget() {
      final budget = _carrierBudget(
        stage: stage,
        record: record,
        corpus: corpus,
        unlocked: unlocked,
        now: utc,
      );
      if (budget <= carrierCount()) return;

      final words = corpus.wordsUnlocked(unlocked, stage)..shuffle();
      for (final word in words) {
        if (carrierCount() >= budget || items.length >= maxItems) break;
        addWord(word);
      }

      if (phrasesOk) {
        final phrases = corpus.phrasesUnlocked(unlocked, stage)..shuffle();
        for (final phrase in phrases) {
          if (carrierCount() >= budget || items.length >= maxItems) break;
          addPhrase(phrase);
        }
      }
    }

    bool inFocus(String kanaId) {
      if (focusRow == null) return true;
      return focusRow.kanaIdsFor(script).contains(kanaId);
    }

    // 1. Due FSRS reviews
    final due = <String>[];
    for (final id in unlocked) {
      final card = record.fsrsCards[id];
      if (card != null && fsrs.isDue(card, now: utc) && inFocus(id)) {
        due.add(id);
      }
    }
    due.sort();
    for (final id in due) {
      addKana(id);
    }

    // 2. Weak kana (capped so carriers get room)
    for (final id in _weakKanaIds(record, utc)) {
      if (weakAdded >= _maxWeakKanaItems) break;
      if (unlocked.contains(id) && inFocus(id)) {
        addKana(id);
        weakAdded++;
      }
    }

    // 3. New kana in current row (capped)
    final current = focusRow ??
        rowGate.currentRow(
          stage: stage,
          cards: record.fsrsCards,
          now: utc,
        );
    if (current != null) {
      for (final kana in current.kanaFor(script)) {
        if (newAdded >= _maxNewKanaItems) break;
        if (!record.fsrsCards.containsKey(kana.id) && inFocus(kana.id)) {
          addKana(kana.id);
          newAdded++;
        }
      }
    }

    // 4. Words and phrases — minimum quota scales with row progress
    addCarriersUntilBudget();

    // 5. More carriers if session still has capacity
    if (items.length < maxItems) {
      final words = corpus.wordsUnlocked(unlocked, stage)..shuffle();
      for (final word in words) {
        addWord(word);
        if (items.length >= maxItems) break;
      }
    }

    if (phrasesOk && items.length < maxItems) {
      final phrases = corpus.phrasesUnlocked(unlocked, stage)..shuffle();
      for (final phrase in phrases) {
        addPhrase(phrase);
        if (items.length >= maxItems) break;
      }
    }

    // 6. Fill remaining slots with kana review
    if (items.length < maxItems) {
      final fillers = unlocked.where((id) => !usedKana.contains(id)).toList()
        ..shuffle();
      for (final id in fillers) {
        addKana(id);
        if (items.length >= maxItems) break;
      }
    }

    return items;
  }

  List<PracticeItem> _buildMixedSession({
    required ProgressRecord record,
    required Corpus corpus,
    required DateTime now,
    required int maxItems,
  }) {
    final unlocked = rowGate.unlockedKanaIds(
      stage: StudyStage.mixed,
      cards: record.fsrsCards,
      now: now,
    );
    final weak = _weakKanaIds(record, now);
    final items = <PracticeItem>[];
    final usedKana = <String>{};
    final usedWords = <String>{};
    final usedPhrases = <String>{};

    void addKana(String kanaId) {
      if (items.length >= maxItems || usedKana.contains(kanaId)) return;
      usedKana.add(kanaId);
      items.add(SingleKanaItem(
        kanaId: kanaId,
        audioLineId: AudioLineIds.kana(kanaId),
      ));
    }

    void addContrast(String promptId, String answerId) {
      if (items.length >= maxItems) return;
      final key = '$promptId->$answerId';
      if (usedKana.contains(key)) return;
      usedKana.add(key);
      items.add(ScriptContrastItem(
        promptKanaId: promptId,
        answerKanaId: answerId,
      ));
    }

    void addWord(CorpusWord word) {
      if (items.length >= maxItems || usedWords.contains(word.id)) return;
      usedWords.add(word.id);
      items.add(WordItem(word));
    }

    void addPhrase(CorpusPhrase phrase) {
      if (items.length >= maxItems || usedPhrases.contains(phrase.id)) return;
      usedPhrases.add(phrase.id);
      items.add(PhraseItem(phrase));
    }

    int carrierCount() =>
        items.where((i) => i is WordItem || i is PhraseItem).length;

    // Due reviews (both scripts)
    for (final id in unlocked.toList()..sort()) {
      final card = record.fsrsCards[id];
      if (card != null && fsrs.isDue(card, now: now)) {
        addKana(id);
      }
    }

    // Weak kana → script contrast pairs (capped)
    final contrastPairs = _contrastPairsFor(weak);
    contrastPairs.shuffle();
    var contrastAdded = 0;
    for (final pair in contrastPairs) {
      if (contrastAdded >= 6) break;
      addContrast(pair.$1, pair.$2);
      contrastAdded++;
      if (items.length >= maxItems) break;
    }

    // More contrast from random seion sounds
    if (items.length < maxItems && contrastAdded < 6) {
      final seionHira =
          KanaRegistry.byClass(SoundClass.seion, Script.hiragana)..shuffle();
      for (final hira in seionHira.take(8)) {
        if (contrastAdded >= 6) break;
        final kata = KanaRegistry.counterpart(hira);
        if (kata == null) continue;
        final flip = items.length.isOdd;
        addContrast(
          flip ? hira.id : kata.id,
          flip ? kata.id : hira.id,
        );
        contrastAdded++;
        if (items.length >= maxItems) break;
      }
    }

    // Mixed words and phrases — at least half the session when available
    final mixedCarrierBudget = (maxItems / 2).ceil();
    final words = corpus.wordsUnlocked(unlocked, StudyStage.mixed)..shuffle();
    for (final word in words) {
      addWord(word);
      if (carrierCount() >= mixedCarrierBudget || items.length >= maxItems) {
        break;
      }
    }

    final phrases =
        corpus.phrasesUnlocked(unlocked, StudyStage.mixed)..shuffle();
    for (final phrase in phrases) {
      addPhrase(phrase);
      if (items.length >= maxItems) break;
    }

    // Extra carriers if room remains
    if (items.length < maxItems) {
      for (final word in words) {
        addWord(word);
        if (items.length >= maxItems) break;
      }
    }
    if (items.length < maxItems) {
      for (final phrase in phrases) {
        addPhrase(phrase);
        if (items.length >= maxItems) break;
      }
    }

    return items;
  }

  int _carrierBudget({
    required StudyStage stage,
    required ProgressRecord record,
    required Corpus corpus,
    required Set<String> unlocked,
    required DateTime now,
  }) {
    final words = corpus.wordsUnlocked(unlocked, stage);
    if (words.isEmpty) return 0;

    final (completed, _) = rowGate.rowProgress(
      stage: stage,
      cards: record.fsrsCards,
      now: now,
    );
    final mastery = rowGate.stageMasteryRatio(
      stage: stage,
      cards: record.fsrsCards,
      now: now,
    );

    if (completed == 0) return 3;
    if (completed < 3) return 5;
    if (mastery < 0.5) return 7;
    if (mastery < KanaRowCatalog.phraseUnlockRatio) return 9;
    return 12;
  }

  List<(String, String)> _contrastPairsFor(Set<String> kanaIds) {
    final pairs = <(String, String)>[];
    for (final id in kanaIds) {
      final kana = KanaRegistry.byId(id);
      if (kana == null) continue;
      final other = KanaRegistry.counterpart(kana);
      if (other == null) continue;
      pairs.add((kana.id, other.id));
      pairs.add((other.id, kana.id));
    }
    return pairs;
  }

  Set<String> _weakKanaIds(ProgressRecord record, DateTime now) {
    final since = now.subtract(weakErrorWindow);
    final errorCounts = <String, int>{};
    for (final e in record.errors) {
      if (!e.at.isBefore(since)) {
        errorCounts[e.kanaId] = (errorCounts[e.kanaId] ?? 0) + 1;
      }
    }

    final weak = <String>{};
    for (final entry in record.fsrsCards.entries) {
      final r = fsrs.retrievability(entry.value, now: now);
      if (r < KanaRowCatalog.weakRetrievability) {
        weak.add(entry.key);
      }
    }
    for (final entry in errorCounts.entries) {
      if (entry.value >= weakErrorCount) {
        weak.add(entry.key);
      }
    }
    return weak;
  }

  int dueCount(ProgressRecord record, {DateTime? now}) {
    final utc = (now ?? DateTime.now()).toUtc();
    final unlocked = rowGate.unlockedKanaIds(
      stage: record.stage,
      cards: record.fsrsCards,
      now: utc,
    );
    var count = 0;
    for (final id in unlocked) {
      final card = record.fsrsCards[id];
      if (card != null && fsrs.isDue(card, now: utc)) {
        count++;
      }
    }
    return count;
  }

  int weakCount(ProgressRecord record, {DateTime? now}) =>
      _weakKanaIds(record, (now ?? DateTime.now()).toUtc()).length;
}
