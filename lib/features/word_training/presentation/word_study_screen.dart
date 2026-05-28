import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_distractor_generator.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

enum _StudyStep { learnKorean, recallEnglish }

class WordStudyScreen extends ConsumerStatefulWidget {
  const WordStudyScreen({
    super.key,
    required this.themeId,
    required this.count,
  });

  final String themeId;
  final int count;

  @override
  ConsumerState<WordStudyScreen> createState() => _WordStudyScreenState();
}

class _WordStudyScreenState extends ConsumerState<WordStudyScreen> {
  static const _flashInterval = Duration(milliseconds: 500);
  static const _flashTimes = 3;

  final _distractors = WordDistractorGenerator();

  List<WordEntry>? _words;
  var _loadFailed = false;
  var _wordIndex = 0;
  _StudyStep _step = _StudyStep.learnKorean;
  var _finished = false;

  var _flashing = false;
  var _flashVisible = true;
  var _showChoices = false;
  List<String> _choices = [];
  String? _correctChoice;
  var _answered = false;
  Timer? _flashTimer;
  var _flashPulse = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final theme = await wordRepository.themeById(widget.themeId);
      if (!mounted) return;
      if (theme == null || theme.words.isEmpty) {
        setState(() => _loadFailed = true);
        return;
      }
      final pool = List<WordEntry>.from(theme.words)..shuffle();
      final selected =
          pool.take(widget.count.clamp(1, pool.length)).toList();
      setState(() {
        _words = selected;
        _loadFailed = false;
      });
      _beginStep();
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  WordEntry? get _current {
    final words = _words;
    if (words == null || _wordIndex >= words.length) return null;
    return words[_wordIndex];
  }

  int get _totalSteps {
    final n = _words?.length ?? 0;
    return n * 2;
  }

  int get _currentStepNumber {
    return _wordIndex * 2 + (_step == _StudyStep.recallEnglish ? 2 : 1);
  }

  void _beginStep() {
    _flashTimer?.cancel();
    final word = _current;
    if (word == null) return;

    setState(() {
      _flashing = true;
      _flashVisible = true;
      _showChoices = false;
      _answered = false;
      _choices = [];
      _correctChoice = null;
      _flashPulse = 0;
    });

    if (_step == _StudyStep.learnKorean) {
      _correctChoice = word.ko;
      _choices = _distractors.koreanChoices(word.ko);
    } else {
      _correctChoice = word.en;
      _choices = _distractors.englishChoices(word.en);
    }

    _runFlash();
  }

  void _runFlash() {
    _flashTimer?.cancel();
    _flashTimer = Timer.periodic(_flashInterval, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _flashPulse++;
        _flashVisible = !_flashVisible;
      });
      if (_flashPulse >= _flashTimes * 2) {
        timer.cancel();
        setState(() {
          _flashing = false;
          _flashVisible = true;
          _showChoices = true;
        });
      }
    });
  }

  Future<void> _pick(String choice) async {
    if (!_showChoices || _answered || _correctChoice == null) return;
    final ok = choice == _correctChoice;
    setState(() => _answered = true);
    if (ok) {
      await ref.read(hapticServiceProvider).correct();
    } else {
      await ref.read(hapticServiceProvider).wrong();
    }
  }

  void _advance() {
    _flashTimer?.cancel();
    if (_step == _StudyStep.learnKorean) {
      setState(() => _step = _StudyStep.recallEnglish);
      _beginStep();
      return;
    }

    if (_wordIndex + 1 >= (_words?.length ?? 0)) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _wordIndex++;
      _step = _StudyStep.learnKorean;
    });
    _beginStep();
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.wordTraining);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final words = _words;

    if (_loadFailed) {
      return _scaffold(
        context,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.levelNotFound,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              StarBurstButton(
                onPressed: () => _handleBack(context),
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      );
    }

    if (words == null) {
      return const StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_finished) {
      return _scaffold(
        context,
        title: l10n.wordStudyComplete,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.wordStudyFinishedMessage(words.length),
                style: const TextStyle(color: Colors.white, fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              StarBurstButton(
                onPressed: () => _handleBack(context),
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      );
    }

    final word = _current!;

    return _scaffold(
      context,
      title: l10n.wordStudyProgress(_currentStepNumber, _totalSteps),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 560;
            final panel = _StudyPanel(
              step: _step,
              word: word,
              flashing: _flashing,
              flashVisible: _flashVisible,
              showChoices: _showChoices,
              choices: _choices,
              correctChoice: _correctChoice,
              answered: _answered,
              onPick: _pick,
              onSpeakEnglish: () =>
                  ref.read(wordTtsServiceProvider).speakEnglish(word.en),
              onSpeakKorean: () =>
                  ref.read(wordTtsServiceProvider).speakKorean(word.ko),
              l10n: l10n,
            );

            if (!wide) {
              return Column(
                children: [
                  Expanded(flex: 5, child: panel.displayColumn),
                  const SizedBox(height: 10),
                  Expanded(flex: 4, child: panel.choicesColumn),
                  if (_answered) _nextBar(l10n),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: panel.displayColumn),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: panel.choicesColumn),
                      if (_answered) _nextBar(l10n),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _nextBar(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: StarBurstButton(
        onPressed: _advance,
        child: Text(l10n.nextProblem),
      ),
    );
  }

  Widget _scaffold(
    BuildContext context, {
    String? title,
    required Widget body,
  }) {
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.wordTraining);
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: StarBurstButton(
              onPressed: () => _handleBack(context),
              padding: const EdgeInsets.all(8),
              borderRadius: 10,
              child: const Icon(Icons.arrow_back, size: 20),
            ),
            title: title != null ? Text(title) : null,
          ),
          body: SafeArea(child: body),
        ),
      ),
    );
  }
}

class _StudyPanel {
  const _StudyPanel({
    required this.step,
    required this.word,
    required this.flashing,
    required this.flashVisible,
    required this.showChoices,
    required this.choices,
    required this.correctChoice,
    required this.answered,
    required this.onPick,
    required this.onSpeakEnglish,
    required this.onSpeakKorean,
    required this.l10n,
  });

  final _StudyStep step;
  final WordEntry word;
  final bool flashing;
  final bool flashVisible;
  final bool showChoices;
  final List<String> choices;
  final String? correctChoice;
  final bool answered;
  final ValueChanged<String> onPick;
  final VoidCallback onSpeakEnglish;
  final VoidCallback onSpeakKorean;
  final AppLocalizations l10n;

  Widget get displayColumn => _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              step == _StudyStep.learnKorean
                  ? l10n.wordStudyLearnTitle
                  : l10n.wordStudyRecallTitle,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Expanded(child: _buildDisplay()),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StarBurstButton(
                    onPressed: onSpeakEnglish,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.volume_up, size: 18),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.wordPlayWord,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StarBurstButton(
                    onPressed: onSpeakKorean,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.record_voice_over, size: 18),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.wordPlayMeaning,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget get choicesColumn {
    if (!showChoices) {
      return _card(
        child: Center(
          child: Text(
            l10n.wordStudyWaitChoices,
            style: const TextStyle(color: Colors.white54),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final prompt = step == _StudyStep.learnKorean
        ? l10n.wordPickMeaning
        : l10n.wordPickEnglish;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            prompt,
            style: const TextStyle(
              color: Colors.amber,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              itemCount: choices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final c = choices[i];
                Color? bg;
                if (answered && correctChoice != null) {
                  if (c == correctChoice) {
                    bg = Colors.green.withValues(alpha: 0.35);
                  } else {
                    bg = Colors.red.withValues(alpha: 0.2);
                  }
                }
                return StarBurstButton(
                  onPressed: answered ? null : () => onPick(c),
                  backgroundColor: bg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Text(
                    c,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisplay() {
    if (step == _StudyStep.learnKorean) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _textLine(word.en, 28, alwaysShow: true),
          const SizedBox(height: 20),
          _textLine(word.ko, 26, alwaysShow: false),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _textLine(word.ko, 26, alwaysShow: true),
        const SizedBox(height: 20),
        _textLine(word.en, 28, alwaysShow: false),
      ],
    );
  }

  Widget _textLine(
    String text,
    double size, {
    required bool alwaysShow,
  }) {
    final visible = alwaysShow || !flashing || flashVisible;
    return AnimatedOpacity(
      opacity: visible ? 1 : 0.15,
      duration: const Duration(milliseconds: 80),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: size,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}
