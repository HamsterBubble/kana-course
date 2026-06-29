import 'dart:convert';

import 'package:flutter/services.dart';

/// One vocabulary Carrier from the Corpus. Kana form only — no kanji.
class CorpusWord {
  final String id;
  final String kana;
  final String romaji;
  final String meaningZh;
  final List<String> kanaIds;

  /// Alternative acceptable spellings the Learner may type. Includes
  /// macron forms, doubled-vowel forms, and common non-Hepburn variants.
  /// Always non-empty — at minimum contains [romaji].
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

class Corpus {
  final List<CorpusWord> words;

  const Corpus({required this.words});

  /// Words whose every kana is in [introducedIds].
  List<CorpusWord> wordsEligible(Set<String> introducedIds) => [
        for (final w in words)
          if (w.kanaIds.every(introducedIds.contains)) w,
      ];
}

class CorpusRepository {
  Corpus? _cached;

  Future<Corpus> load() async {
    if (_cached != null) return _cached!;
    final raw = await rootBundle.loadString('assets/corpus/words.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _cached = Corpus(
      words: [
        for (final item in list) CorpusWord.fromJson(item as Map<String, dynamic>),
      ],
    );
    return _cached!;
  }
}
