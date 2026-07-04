import 'kana.dart';

/// Script phase order: Hiragana → Katakana → Mixed. See CONTEXT.md "Stage".
enum StudyStage {
  hiragana,
  katakana,
  mixed,
}

extension StudyStageX on StudyStage {
  String get labelZh => switch (this) {
        StudyStage.hiragana => '平假名',
        StudyStage.katakana => '片假名',
        StudyStage.mixed => '混合',
      };

  /// Primary script practiced in this Stage (mixed uses both).
  Script get primaryScript => switch (this) {
        StudyStage.hiragana => Script.hiragana,
        StudyStage.katakana => Script.katakana,
        StudyStage.mixed => Script.hiragana,
      };

  StudyStage? get next => switch (this) {
        StudyStage.hiragana => StudyStage.katakana,
        StudyStage.katakana => StudyStage.mixed,
        StudyStage.mixed => null,
      };
}
