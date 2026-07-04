import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/study_stage.dart';

/// Shared kana-bearing content for Words and Phrases.
abstract class KanaCarrier {
  String get id;
  String get kana;
  String get romaji;
  String get meaningZh;
  List<String> get kanaIds;
  List<String> get acceptedRomaji;
}

/// One vocabulary Carrier from the Corpus. Kana form only — no kanji.
class CorpusWord implements KanaCarrier {
  @override
  final String id;
  @override
  final String kana;
  @override
  final String romaji;
  @override
  final String meaningZh;
  @override
  final List<String> kanaIds;
  @override
  final List<String> acceptedRomaji;

  const CorpusWord({
    required this.id,
    required this.kana,
    required this.romaji,
    required this.meaningZh,
    required this.kanaIds,
    this.acceptedRomaji = const [],
  });

  factory CorpusWord.fromJson(Map<String, dynamic> json) {
    final primary = json['romaji'] as String;
    final alt = (json['acceptedRomaji'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        const <String>[];
    return CorpusWord(
      id: json['id'] as String,
      kana: json['kana'] as String,
      romaji: primary,
      meaningZh: json['meaningZh'] as String,
      kanaIds: [
        for (final id in json['kanaIds'] as List<dynamic>) id as String,
      ],
      acceptedRomaji: alt,
    );
  }
}

/// Short phrase Carrier. Same shape as [CorpusWord].
class CorpusPhrase implements KanaCarrier {
  @override
  final String id;
  @override
  final String kana;
  @override
  final String romaji;
  @override
  final String meaningZh;
  @override
  final List<String> kanaIds;
  @override
  final List<String> acceptedRomaji;

  const CorpusPhrase({
    required this.id,
    required this.kana,
    required this.romaji,
    required this.meaningZh,
    required this.kanaIds,
    this.acceptedRomaji = const [],
  });

  factory CorpusPhrase.fromJson(Map<String, dynamic> json) {
    final primary = json['romaji'] as String;
    final alt = (json['acceptedRomaji'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        const <String>[];
    return CorpusPhrase(
      id: json['id'] as String,
      kana: json['kana'] as String,
      romaji: primary,
      meaningZh: json['meaningZh'] as String,
      kanaIds: [
        for (final id in json['kanaIds'] as List<dynamic>) id as String,
      ],
      acceptedRomaji: alt,
    );
  }
}

/// Whether every kana id belongs to the script prefix for [stage].
bool carrierMatchesStage(KanaCarrier carrier, StudyStage stage) =>
    switch (stage) {
      StudyStage.hiragana =>
        carrier.kanaIds.every((id) => id.startsWith('hira-')),
      StudyStage.katakana =>
        carrier.kanaIds.every((id) => id.startsWith('kata-')),
      StudyStage.mixed => true,
    };

class Corpus {
  final List<CorpusWord> words;
  final List<CorpusPhrase> phrases;

  const Corpus({
    required this.words,
    this.phrases = const [],
  });

  /// Words whose every kana id is unlocked and match [stage] script.
  List<CorpusWord> wordsUnlocked(
    Set<String> unlockedKanaIds,
    StudyStage stage,
  ) =>
      [
        for (final w in words)
          if (w.kanaIds.every(unlockedKanaIds.contains) &&
              carrierMatchesStage(w, stage))
            w,
      ];

  /// Phrases whose every kana id is unlocked and match [stage] script.
  List<CorpusPhrase> phrasesUnlocked(
    Set<String> unlockedKanaIds,
    StudyStage stage,
  ) =>
      [
        for (final p in phrases)
          if (p.kanaIds.every(unlockedKanaIds.contains) &&
              carrierMatchesStage(p, stage))
            p,
      ];
}

class CorpusRepository {
  Corpus? _cached;

  Future<Corpus> load() async {
    if (_cached != null) return _cached!;
    final wordsRaw = await rootBundle.loadString('assets/corpus/words.json');
    final wordsList = jsonDecode(wordsRaw) as List<dynamic>;
    final phrasesRaw =
        await rootBundle.loadString('assets/corpus/phrases.json');
    final phrasesList = jsonDecode(phrasesRaw) as List<dynamic>;
    _cached = Corpus(
      words: [
        for (final item in wordsList)
          CorpusWord.fromJson(item as Map<String, dynamic>),
      ],
      phrases: [
        for (final item in phrasesList)
          CorpusPhrase.fromJson(item as Map<String, dynamic>),
      ],
    );
    return _cached!;
  }
}
