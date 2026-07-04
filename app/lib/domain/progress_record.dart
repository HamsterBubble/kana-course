import 'package:fsrs/fsrs.dart';

import 'study_stage.dart';

/// Timestamped wrong-kana event for Weak/Stubborn detection.
class KanaErrorEntry {
  final String kanaId;
  final DateTime at;

  const KanaErrorEntry({required this.kanaId, required this.at});

  Map<String, dynamic> toJson() => {
        'kanaId': kanaId,
        'at': at.toUtc().toIso8601String(),
      };

  factory KanaErrorEntry.fromJson(Map<String, dynamic> json) => KanaErrorEntry(
        kanaId: json['kanaId'] as String,
        at: DateTime.parse(json['at'] as String),
      );
}

/// All persisted Learner state. See CONTEXT.md "Progress record" and ADR-0008.
class ProgressRecord {
  final StudyStage stage;
  final Map<String, Card> fsrsCards;
  final List<KanaErrorEntry> errors;

  const ProgressRecord({
    this.stage = StudyStage.hiragana,
    this.fsrsCards = const {},
    this.errors = const [],
  });

  factory ProgressRecord.empty() => const ProgressRecord();

  Card? cardFor(String kanaId) => fsrsCards[kanaId];

  ProgressRecord copyWith({
    StudyStage? stage,
    Map<String, Card>? fsrsCards,
    List<KanaErrorEntry>? errors,
  }) =>
      ProgressRecord(
        stage: stage ?? this.stage,
        fsrsCards: fsrsCards ?? this.fsrsCards,
        errors: errors ?? this.errors,
      );

  ProgressRecord upsertCard(String kanaId, Card card) =>
      copyWith(fsrsCards: {...fsrsCards, kanaId: card});

  ProgressRecord appendErrors(Iterable<String> kanaIds, DateTime at) {
    if (kanaIds.isEmpty) return this;
    return copyWith(
      errors: [
        ...errors,
        for (final id in kanaIds) KanaErrorEntry(kanaId: id, at: at),
      ],
    );
  }
}
