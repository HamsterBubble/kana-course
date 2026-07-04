import 'package:fsrs/fsrs.dart';

import '../domain/progress_record.dart';
import '../domain/study_stage.dart';

/// JSON codec for [ProgressRecord] — used by Hive and Progress transfer.
class ProgressRecordCodec {
  static const version = 3;

  static Map<String, dynamic> toJson(ProgressRecord record) => {
        'version': version,
        'stage': record.stage.name,
        'fsrsCards': {
          for (final e in record.fsrsCards.entries) e.key: e.value.toMap(),
        },
        'errors': [for (final e in record.errors) e.toJson()],
      };

  static ProgressRecord fromJson(Map<String, dynamic> json) {
    final fileVersion = json['version'] as int? ?? 0;
    if (fileVersion != version) {
      throw FormatException('Unsupported progress version: $fileVersion');
    }
    final stageName = json['stage'] as String? ?? StudyStage.hiragana.name;
    final stage = StudyStage.values.firstWhere(
      (s) => s.name == stageName,
      orElse: () => StudyStage.hiragana,
    );
    final cards = <String, Card>{};
    final rawCards = json['fsrsCards'];
    if (rawCards is Map) {
      for (final entry in rawCards.entries) {
        if (entry.value is! Map) continue;
        cards[entry.key as String] =
            Card.fromMap(Map<String, dynamic>.from(entry.value as Map));
      }
    }
    final errors = <KanaErrorEntry>[];
    for (final raw in json['errors'] as List<dynamic>? ?? []) {
      if (raw is! Map) continue;
      errors.add(KanaErrorEntry.fromJson(Map<String, dynamic>.from(raw)));
    }
    return ProgressRecord(stage: stage, fsrsCards: cards, errors: errors);
  }
}
