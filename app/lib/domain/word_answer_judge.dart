import 'package:characters/characters.dart';

import '../content/corpus.dart';

/// Per-character alignment for carrier answers. See CONTEXT.md "Word alignment".
class CarrierAlignmentResult {
  final bool allCorrect;
  final List<int> wrongIndices;
  final List<String> wrongKanaIds;

  const CarrierAlignmentResult({
    required this.allCorrect,
    required this.wrongIndices,
    required this.wrongKanaIds,
  });
}

class CarrierAnswerJudge {
  const CarrierAnswerJudge._();

  static CarrierAlignmentResult align(KanaCarrier carrier, String submittedKana) {
    final expected = carrier.kana.characters.toList();
    final submitted = submittedKana.characters.toList();
    final wrongIndices = <int>[];
    final wrongKanaIds = <String>[];

    if (expected.length != submitted.length) {
      return CarrierAlignmentResult(
        allCorrect: false,
        wrongIndices: List.generate(expected.length, (i) => i),
        wrongKanaIds: List<String>.from(carrier.kanaIds),
      );
    }

    for (var i = 0; i < expected.length; i++) {
      if (expected[i] != submitted[i]) {
        wrongIndices.add(i);
        if (i < carrier.kanaIds.length) {
          wrongKanaIds.add(carrier.kanaIds[i]);
        }
      }
    }

    return CarrierAlignmentResult(
      allCorrect: wrongIndices.isEmpty,
      wrongIndices: wrongIndices,
      wrongKanaIds: wrongKanaIds,
    );
  }
}

/// @deprecated Use [CarrierAnswerJudge].
typedef WordAlignmentResult = CarrierAlignmentResult;

/// @deprecated Use [CarrierAnswerJudge].
typedef WordAnswerJudge = CarrierAnswerJudge;
