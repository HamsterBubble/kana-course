import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../application/progress_controller.dart';
import '../../audio/audio_line_ids.dart';
import '../../audio/audio_availability.dart';
import '../../audio/lesson_audio_player.dart';
import '../../content/corpus.dart';
import '../../domain/answer_direction.dart';
import '../../domain/kana.dart';
import '../../domain/kana_registry.dart';
import '../../domain/kana_row.dart';
import '../../domain/practice_item.dart';
import '../../domain/romaji_input.dart';
import '../../domain/word_answer_judge.dart';
import '../../settings/app_settings.dart';
import '../widgets/answer_input_widget.dart';
import '../widgets/kana_chart_widget.dart';
import '../widgets/practice_prompt_card.dart';
import '../theme/app_theme.dart';

class PracticeSessionScreen extends StatefulWidget {
  final List<PracticeItem> items;
  final KanaRow? focusRow;
  final VoidCallback onFinished;

  const PracticeSessionScreen({
    super.key,
    required this.items,
    this.focusRow,
    required this.onFinished,
  });

  @override
  State<PracticeSessionScreen> createState() => _PracticeSessionScreenState();
}

class _PracticeSessionScreenState extends State<PracticeSessionScreen> {
  late List<PracticeItem> _remaining;
  var _resetSignal = 0;
  var _answered = false;
  var _showWrong = false;
  var _sessionEnded = false;
  var _advancing = false;
  var _canAdvanceAfterWrong = true;
  var _canAdvanceAfterCorrectPlayback = true;
  var _chartVisible = false;
  Timer? _wrongAdvanceTimer;
  CarrierAlignmentResult? _alignment;
  String? _expectedKana;
  final _keyFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _remaining = List<PracticeItem>.from(widget.items);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _keyFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _wrongAdvanceTimer?.cancel();
    _keyFocusNode.dispose();
    super.dispose();
  }

  bool get _canAdvance =>
      _answered &&
      (_showWrong ? _canAdvanceAfterWrong : _canAdvanceAfterCorrectPlayback);

  String get _advanceButtonLabel {
    if (_showWrong && !_canAdvanceAfterWrong) return '下一题（2秒后）';
    if (!_showWrong && !_canAdvanceAfterCorrectPlayback) return '播放读音中…';
    return '下一题（Enter）';
  }

  void _syncWrongAdvanceLock(bool wrong) {
    _wrongAdvanceTimer?.cancel();
    if (!wrong) {
      _canAdvanceAfterWrong = true;
      return;
    }
    _canAdvanceAfterWrong = false;
    _wrongAdvanceTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _canAdvanceAfterWrong = true);
    });
  }

  PracticeItem? get _current => _remaining.isEmpty ? null : _remaining.first;

  Script _scriptFor(PracticeItem item) => switch (item) {
    SingleKanaItem(:final kanaId) => KanaRegistry.byId(kanaId)!.script,
    WordItem(:final word) => _scriptFromKanaIds(word.kanaIds),
    PhraseItem(:final phrase) => _scriptFromKanaIds(phrase.kanaIds),
    ScriptContrastItem(:final answerKanaId) => KanaRegistry.byId(
      answerKanaId,
    )!.script,
  };

  AnswerDirection _directionFor(PracticeItem item) => switch (item) {
    SingleKanaItem() => AnswerDirection.askRomaji,
    _ => AnswerDirection.askKana,
  };

  Script _scriptFromKanaIds(List<String> ids) {
    if (ids.every((id) => id.startsWith('kata-'))) return Script.katakana;
    return Script.hiragana;
  }

  List<String> _hintKanaIdsFor(PracticeItem item) => switch (item) {
    SingleKanaItem(:final kanaId) => [kanaId],
    ScriptContrastItem(:final answerKanaId) => [answerKanaId],
    WordItem(:final word) => word.kanaIds,
    PhraseItem(:final phrase) => phrase.kanaIds,
  };

  Set<String> _highlightKanaIdsFor(PracticeItem item, Script script) {
    final ids = _hintKanaIdsFor(item);
    return ids.map((id) {
      final kana = KanaRegistry.byId(id);
      if (kana == null) return id;
      if (kana.script == script) return id;
      return KanaRegistry.counterpart(kana)?.id ?? id;
    }).toSet();
  }

  Future<void> _recordPracticeHint(List<String> kanaIds) async {
    if (_answered || kanaIds.isEmpty) return;
    final progress = context.read<ProgressController>();
    await progress.recordAudioHint(kanaIds: kanaIds);
  }

  void _toggleChart() {
    if (_answered) return;
    final item = _current;
    if (item == null) return;
    final willShow = !_chartVisible;
    setState(() => _chartVisible = willShow);
    if (willShow) {
      _recordPracticeHint(_hintKanaIdsFor(item));
    }
  }

  ({String lineId, List<String> kanaIds})? _audioContextFor(
    PracticeItem item,
  ) => switch (item) {
    SingleKanaItem(:final kanaId, :final audioLineId) => (
      lineId: audioLineId,
      kanaIds: [kanaId],
    ),
    ScriptContrastItem(:final promptKanaId, :final answerKanaId) => (
      lineId: AudioLineIds.kana(promptKanaId),
      kanaIds: [answerKanaId],
    ),
    WordItem(:final word) => (
      lineId: AudioLineIds.word(word.id),
      kanaIds: word.kanaIds,
    ),
    PhraseItem(:final phrase) => (
      lineId: AudioLineIds.phrase(phrase.id),
      kanaIds: phrase.kanaIds,
    ),
  };

  Future<void> _requestAuxiliaryAudio() async {
    if (_answered) return;
    final item = _current;
    if (item == null) return;
    final ctx = _audioContextFor(item);
    if (ctx == null) return;

    final settings = context.read<AppSettings>();
    final availability = context.read<AudioAvailability>();
    final hasAudio = await availability.hasLine(
      voicePackId: settings.selectedVoicePackId,
      lineId: ctx.lineId,
    );
    if (!hasAudio || !mounted) return;

    final progress = context.read<ProgressController>();
    await progress.recordAudioHint(kanaIds: ctx.kanaIds);

    if (!mounted) return;
    final played = await context.read<LessonAudioPlayer>().playLine(
      voicePackId: settings.selectedVoicePackId,
      lineId: ctx.lineId,
    );
    if (!played && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('无法播放音频：${ctx.lineId}')));
    }
  }

  /// Reinforcement playback after a correct answer — no FSRS hint penalty.
  Future<void> _playReinforcementAudio(PracticeItem item) async {
    final ctx = _audioContextFor(item);
    if (ctx == null) return;

    final settings = context.read<AppSettings>();
    final availability = context.read<AudioAvailability>();
    final hasAudio = await availability.hasLine(
      voicePackId: settings.selectedVoicePackId,
      lineId: ctx.lineId,
    );
    if (!hasAudio || !mounted) return;

    await context.read<LessonAudioPlayer>().playLineToCompletion(
      voicePackId: settings.selectedVoicePackId,
      lineId: ctx.lineId,
    );
  }

  Future<void> _onAnswered({
    required bool correct,
    required PracticeItem item,
  }) async {
    setState(() {
      _answered = true;
      _showWrong = !correct;
      if (correct) _canAdvanceAfterCorrectPlayback = false;
    });
    _syncWrongAdvanceLock(!correct);

    if (!correct) return;

    await _playReinforcementAudio(item);
    if (mounted) {
      setState(() => _canAdvanceAfterCorrectPlayback = true);
    }
  }

  int get _currentIndex => widget.items.length - _remaining.length;

  String _itemKey(PracticeItem item) => switch (item) {
    SingleKanaItem(:final kanaId) => 'kana:$kanaId',
    WordItem(:final word) => 'word:${word.id}',
    PhraseItem(:final phrase) => 'phrase:${phrase.id}',
    ScriptContrastItem(:final promptKanaId, :final answerKanaId) =>
      'contrast:$promptKanaId->$answerKanaId',
  };

  void _finishSession() {
    if (_sessionEnded) return;
    _sessionEnded = true;
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining.isEmpty) {
      return const Scaffold(body: Center(child: Text('本次练习完成')));
    }

    final item = _current!;
    final settings = context.watch<AppSettings>();
    final progress = context.watch<ProgressController>();
    final script = _scriptFor(item);
    final highlightIds = _highlightKanaIdsFor(item, script);
    final allKanaIds = KanaRowCatalog.allKanaFor(
      script,
    ).map((k) => k.id).toSet();

    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.backquote):
            _PlayAuxiliaryAudioIntent(),
        SingleActivator(LogicalKeyboardKey.tab): _ToggleChartIntent(),
      },
      child: Actions(
        actions: {
          _PlayAuxiliaryAudioIntent: CallbackAction<_PlayAuxiliaryAudioIntent>(
            onInvoke: (_) {
              _requestAuxiliaryAudio();
              return null;
            },
          ),
          _ToggleChartIntent: CallbackAction<_ToggleChartIntent>(
            onInvoke: (_) {
              _toggleChart();
              return null;
            },
          ),
        },
        child: Focus(
          focusNode: _keyFocusNode,
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent) return KeyEventResult.ignored;
            if (event.logicalKey == LogicalKeyboardKey.tab) {
              _toggleChart();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                '练习 (${_currentIndex + 1}/${widget.items.length})',
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PromptSection(
                    key: ValueKey(_itemKey(item)),
                    item: item,
                    showRomaji: settings.showRomaji,
                    onPlayAudio: _requestAuxiliaryAudio,
                  ),
                  const SizedBox(height: 24),
                  AnswerInputWidget(
                    key: ValueKey('answer:${_itemKey(item)}'),
                    direction: _directionFor(item),
                    script: script,
                    answered: _answered,
                    showWrong: _showWrong,
                    resetSignal: _resetSignal,
                    alignment: _alignment,
                    expectedKana: _expectedKana,
                    onSubmitted: _onSubmitted,
                    onAdvance: _canAdvance ? _advance : null,
                    onToggleChart: _answered ? null : _toggleChart,
                    onPlayAudio: _answered ? null : _requestAuxiliaryAudio,
                  ),
                  const SizedBox(height: 8),
                  if (!_chartVisible && !_answered)
                    Text(
                      '按 Tab 显示五十音图',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.ink.withValues(alpha: 0.55),
                      ),
                    ),
                  if (_chartVisible) ...[
                    const SizedBox(height: 6),
                    Flexible(
                      fit: FlexFit.loose,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * 0.42,
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: KanaChartWidget(
                            script: script,
                            masteryPercentFor: progress.masteryPercentFor,
                            unlockedIds: allKanaIds,
                            showRomaji: true,
                            highlightIds: highlightIds,
                            practiceMode: true,
                          ),
                        ),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  if (_answered)
                    FilledButton(
                      onPressed: _canAdvance ? _advance : null,
                      child: Text(_advanceButtonLabel),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onSubmitted(String submitted) async {
    final item = _current!;
    final progress = context.read<ProgressController>();

    switch (item) {
      case SingleKanaItem(:final kanaId):
        final kana = KanaRegistry.byId(kanaId)!;
        final correct = RomajiInput.matches(submitted, kana.romaji);
        await progress.recordSingleKanaResult(kanaId: kanaId, correct: correct);
        setState(() {
          _expectedKana = correct ? null : kana.glyph;
          _alignment = null;
        });
        await _onAnswered(correct: correct, item: item);
      case WordItem(:final word):
        await _handleCarrier(progress, word, submitted);
      case PhraseItem(:final phrase):
        await _handleCarrier(progress, phrase, submitted);
      case ScriptContrastItem(:final answerKanaId):
        final answer = KanaRegistry.byId(answerKanaId)!;
        final correct = submitted == answer.glyph;
        await progress.recordScriptContrastResult(
          answerKanaId: answerKanaId,
          correct: correct,
        );
        setState(() {
          _expectedKana = correct ? null : answer.glyph;
          _alignment = null;
        });
        await _onAnswered(correct: correct, item: item);
    }
  }

  Future<void> _handleCarrier(
    ProgressController progress,
    KanaCarrier carrier,
    String submitted,
  ) async {
    final alignment = CarrierAnswerJudge.align(carrier, submitted);
    _expectedKana = carrier.kana;
    if (carrier is CorpusWord) {
      await progress.recordWordResult(word: carrier, submittedKana: submitted);
    } else if (carrier is CorpusPhrase) {
      await progress.recordPhraseResult(
        phrase: carrier,
        submittedKana: submitted,
      );
    }
    setState(() {
      _expectedKana = carrier.kana;
      _alignment = alignment;
    });
    await _onAnswered(correct: alignment.allCorrect, item: _current!);
  }

  void _advance() {
    if (!_canAdvance || _advancing || _sessionEnded) return;
    _wrongAdvanceTimer?.cancel();
    _advancing = true;

    final isLast = _remaining.length <= 1;
    setState(() {
      if (_remaining.isNotEmpty) _remaining.removeAt(0);
      _answered = false;
      _showWrong = false;
      _chartVisible = false;
      _canAdvanceAfterWrong = true;
      _canAdvanceAfterCorrectPlayback = true;
      _alignment = null;
      _expectedKana = null;
      _resetSignal++;
    });

    _advancing = false;

    if (isLast) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _finishSession();
      });
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _keyFocusNode.requestFocus();
    });
  }
}

class _PlayAuxiliaryAudioIntent extends Intent {
  const _PlayAuxiliaryAudioIntent();
}

class _ToggleChartIntent extends Intent {
  const _ToggleChartIntent();
}

class _PromptSection extends StatelessWidget {
  final PracticeItem item;
  final bool showRomaji;
  final VoidCallback onPlayAudio;

  const _PromptSection({
    super.key,
    required this.item,
    required this.showRomaji,
    required this.onPlayAudio,
  });

  @override
  Widget build(BuildContext context) {
    return switch (item) {
      SingleKanaItem(:final kanaId) => _SingleKanaPrompt(
        kanaId: kanaId,
        onPlayAudio: onPlayAudio,
      ),
      WordItem(:final word) => _CarrierPrompt(
        carrier: word,
        showRomaji: showRomaji,
        onPlayAudio: onPlayAudio,
      ),
      PhraseItem(:final phrase) => _CarrierPrompt(
        carrier: phrase,
        showRomaji: showRomaji,
        isPhrase: true,
        onPlayAudio: onPlayAudio,
      ),
      ScriptContrastItem(:final promptKanaId, :final answerKanaId) =>
        _ContrastPrompt(
          promptKanaId: promptKanaId,
          answerKanaId: answerKanaId,
          showRomaji: showRomaji,
          onPlayAudio: onPlayAudio,
        ),
    };
  }
}

class _SingleKanaPrompt extends StatelessWidget {
  final String kanaId;
  final VoidCallback onPlayAudio;

  const _SingleKanaPrompt({required this.kanaId, required this.onPlayAudio});

  @override
  Widget build(BuildContext context) {
    final kana = KanaRegistry.byId(kanaId)!;

    return PracticePromptCard(
      label: '看字输入',
      onPlayAudio: onPlayAudio,
      body: Center(
        child: Text(
          kana.glyph,
          style: Theme.of(
            context,
          ).textTheme.displayMedium?.copyWith(height: 1.1),
        ),
      ),
    );
  }
}

class _CarrierPrompt extends StatelessWidget {
  final KanaCarrier carrier;
  final bool showRomaji;
  final bool isPhrase;
  final VoidCallback onPlayAudio;

  const _CarrierPrompt({
    required this.carrier,
    required this.showRomaji,
    this.isPhrase = false,
    required this.onPlayAudio,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PracticePromptCard(
      label: isPhrase ? '短语' : '单词',
      onPlayAudio: onPlayAudio,
      romaji: carrier.romaji,
      showRomaji: showRomaji,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            carrier.meaningZh,
            style: theme.textTheme.titleLarge?.copyWith(height: 1.35),
          ),
          const SizedBox(height: 10),
          Text(
            carrier.kana,
            style: theme.textTheme.displaySmall?.copyWith(
              height: 1.2,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContrastPrompt extends StatelessWidget {
  final String promptKanaId;
  final String answerKanaId;
  final bool showRomaji;
  final VoidCallback onPlayAudio;

  const _ContrastPrompt({
    required this.promptKanaId,
    required this.answerKanaId,
    required this.showRomaji,
    required this.onPlayAudio,
  });

  @override
  Widget build(BuildContext context) {
    final prompt = KanaRegistry.byId(promptKanaId)!;
    final answer = KanaRegistry.byId(answerKanaId)!;
    final target = answer.script == Script.hiragana ? '平假名' : '片假名';
    final label = '看${prompt.script == Script.hiragana ? '平' : '片'}假名，写$target';

    return PracticePromptCard(
      label: label,
      onPlayAudio: onPlayAudio,
      romaji: prompt.romaji,
      showRomaji: showRomaji,
      body: Center(
        child: Text(
          prompt.glyph,
          style: Theme.of(
            context,
          ).textTheme.displayMedium?.copyWith(height: 1.1),
        ),
      ),
    );
  }
}
