import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/cloze_blank_display.dart';
import 'package:morpheusmath/features/word_training/domain/middle_grammar_theme_utils.dart';
import 'package:morpheusmath/features/word_training/domain/word_distractor_generator.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/syn_ant_entry_tile.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_verb_forms_summary.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_priority_stars.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_study_font_scale.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/prep_adverb_contrast_card.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

enum _StudyStep { learnKorean, recallEnglish }

class WordStudyScreen extends ConsumerStatefulWidget {
  const WordStudyScreen({
    super.key,
    required this.themeId,
    required this.count,
    this.vocabMode = WordVocabMode.basic,
  });

  final String themeId;
  final int count;
  final WordVocabMode vocabMode;

  @override
  ConsumerState<WordStudyScreen> createState() => _WordStudyScreenState();
}

class _WordStudyScreenState extends ConsumerState<WordStudyScreen> {
  static const _flashInterval = Duration(milliseconds: 500);
  static const _flashTimes = 3;

  final _distractors = WordDistractorGenerator();

  List<WordEntry>? _words;
  WordTheme? _fullTheme;
  var _themeGrade = GradeBand.middle;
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
  var _lastAnswerCorrect = false;
  Timer? _flashTimer;
  var _flashPulse = 0;
  var _speechSerial = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _speechSerial++;
    unawaited(ref.read(wordTtsServiceProvider).stop());
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final theme = await wordRepository.themeById(widget.themeId);
      if (!mounted) return;
      if (theme == null) {
        setState(() => _loadFailed = true);
        return;
      }
      final pool = List<WordEntry>.from(
        wordRepository.studyPoolFor(theme, widget.vocabMode),
      )..shuffle();
      if (pool.isEmpty) {
        setState(() => _loadFailed = true);
        return;
      }
      final selected = pool.take(widget.count.clamp(1, pool.length)).toList();
      setState(() {
        _words = selected;
        _fullTheme = theme;
        _themeGrade = theme.gradeBand;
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

  WordGroup? get _currentGroup {
    final w = _current;
    final t = _fullTheme;
    if (w == null || t == null) return null;
    return t.groupFor(w.en);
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
      _lastAnswerCorrect = false;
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
    unawaited(_speakForCurrentStep(word));
  }

  Future<void> _speakForCurrentStep(WordEntry word) async {
    final serial = ++_speechSerial;
    final tts = ref.read(wordTtsServiceProvider);
    if (_step == _StudyStep.learnKorean) {
      await tts.speakEnglish(word.en);
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!mounted || serial != _speechSerial) return;
      await tts.speakKorean(word.ko);
      return;
    }

    await tts.speakKorean(word.ko);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted || serial != _speechSerial) return;
    await tts.speakEnglish(word.en);
  }

  void _speakEnglishManual(String text) {
    _speechSerial++;
    unawaited(ref.read(wordTtsServiceProvider).speakEnglish(text));
  }

  void _speakKoreanManual(String text) {
    _speechSerial++;
    unawaited(ref.read(wordTtsServiceProvider).speakKorean(text));
  }

  void _speakSynAnt(SynAntEntry entry) {
    final serial = ++_speechSerial;
    final tts = ref.read(wordTtsServiceProvider);
    unawaited(() async {
      await tts.speakWordAndMeaning(en: entry.en, ko: entry.ko);
      if (!mounted || serial != _speechSerial) return;
    }());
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
    setState(() {
      _answered = true;
      _lastAnswerCorrect = ok;
    });
    if (ok) {
      await ref.read(hapticServiceProvider).correct();
      if (ref.read(soundEffectsEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).playCorrect());
      }
    } else {
      await ref.read(hapticServiceProvider).wrong();
      if (ref.read(soundEffectsEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).playWrong());
      }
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
      return const WordLibraryBackground(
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
    final metrics = WordStudyMetrics(context, ref);

    return _scaffold(
      context,
      title: l10n.wordStudyProgress(_currentStepNumber, _totalSteps),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          metrics.sp(16),
          metrics.sp(8),
          metrics.sp(16),
          metrics.sp(12),
        ),
        // 다음 문제 버튼은 항상 화면 하단에 고정 (오답 시 본문에 밀려 안 보이는 문제 방지)
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = useSideBySideLearningLayout(context, constraints.maxWidth);
                  final displayFlex =
                      (55 * metrics.scale).round().clamp(45, 65);
                  final choicesFlex =
                      (35 * metrics.scale).round().clamp(28, 40);
                  final panel = _StudyPanel(
                    step: _step,
                    word: word,
                    wordGroup: _currentGroup,
                    affixIntro: _fullTheme?.affixIntro,
                    conceptIntro: _fullTheme?.conceptIntro,
                    showAffixIntro: _wordIndex == 0,
                    themeId: widget.themeId,
                    gradeBand: _themeGrade,
                    flashing: _flashing,
                    flashVisible: _flashVisible,
                    showChoices: _showChoices,
                    choices: _choices,
                    correctChoice: _correctChoice,
                    answered: _answered,
                    answerCorrect: _lastAnswerCorrect,
                    onPick: _pick,
                    onSpeakEnglish: () => _speakEnglishManual(word.en),
                    onSpeakKorean: () => _speakKoreanManual(word.ko),
                    onSpeakSynAnt: _speakSynAnt,
                    l10n: l10n,
                    metrics: metrics,
                  );

                  if (!wide) {
                    return Column(
                      children: [
                        Expanded(
                          flex: displayFlex,
                          child: panel.displayColumn,
                        ),
                        SizedBox(height: metrics.sp(10)),
                        Expanded(
                          flex: choicesFlex,
                          child: panel.choicesColumn,
                        ),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: displayFlex,
                        child: panel.displayColumn,
                      ),
                      SizedBox(width: metrics.sp(12)),
                      Expanded(
                        flex: choicesFlex,
                        child: panel.choicesColumn,
                      ),
                    ],
                  );
                },
              ),
            ),
            if (_answered) _afterAnswerBar(l10n, metrics),
          ],
        ),
      ),
    );
  }

  Widget _afterAnswerBar(AppLocalizations l10n, WordStudyMetrics metrics) {
    final wrong = !_lastAnswerCorrect;
    final correctLabel = _correctChoice?.trim();
    return Padding(
      padding: EdgeInsets.only(top: metrics.sp(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (wrong && correctLabel != null && correctLabel.isNotEmpty) ...[
            Text(
              '${l10n.correctColon} $correctLabel',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.lightGreenAccent.withValues(alpha: 0.95),
                fontSize: metrics.fs(14),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: metrics.sp(8)),
          ],
          StarBurstButton(
            onPressed: _advance,
            expandWidth: true,
            padding: EdgeInsets.symmetric(vertical: metrics.sp(12)),
            child: Text(
              l10n.nextProblem,
              style: TextStyle(
                fontSize: metrics.fs(16),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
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
      child: WordLibraryBackground(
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
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 8),
                child: WordStudyFontScaleControls(),
              ),
            ],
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
    this.wordGroup,
    this.affixIntro,
    this.conceptIntro,
    this.showAffixIntro = false,
    required this.themeId,
    required this.gradeBand,
    required this.flashing,
    required this.flashVisible,
    required this.showChoices,
    required this.choices,
    required this.correctChoice,
    required this.answered,
    required this.answerCorrect,
    required this.onPick,
    required this.onSpeakEnglish,
    required this.onSpeakKorean,
    required this.onSpeakSynAnt,
    required this.l10n,
    required this.metrics,
  });

  final _StudyStep step;
  final WordEntry word;
  final WordGroup? wordGroup;
  final WordAffixIntro? affixIntro;
  final WordAffixIntro? conceptIntro;
  /// 첫 단어 학습 단계에서만 접두·접미·개념 도입 배너 표시
  final bool showAffixIntro;
  final String themeId;
  final GradeBand gradeBand;
  final bool flashing;
  final bool flashVisible;
  final bool showChoices;
  final List<String> choices;
  final String? correctChoice;
  final bool answered;
  final bool answerCorrect;
  final ValueChanged<String> onPick;
  final VoidCallback onSpeakEnglish;
  final VoidCallback onSpeakKorean;
  final ValueChanged<SynAntEntry> onSpeakSynAnt;
  final AppLocalizations l10n;
  final WordStudyMetrics metrics;

  Widget get displayColumn => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _buildDisplay()),
        SizedBox(height: metrics.sp(8)),
        Row(
          children: [
            Expanded(
              child: StarBurstButton(
                onPressed: onSpeakEnglish,
                padding: EdgeInsets.symmetric(vertical: metrics.sp(8)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.volume_up, size: metrics.sp(18)),
                    SizedBox(width: metrics.sp(6)),
                    Flexible(
                      child: Text(
                        l10n.wordPlayWord,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: metrics.fs(13)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: metrics.sp(8)),
            Expanded(
              child: StarBurstButton(
                onPressed: onSpeakKorean,
                padding: EdgeInsets.symmetric(vertical: metrics.sp(8)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.record_voice_over, size: metrics.sp(18)),
                    SizedBox(width: metrics.sp(6)),
                    Flexible(
                      child: Text(
                        l10n.wordPlayMeaning,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: metrics.fs(13)),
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
            style: TextStyle(color: Colors.white54, fontSize: metrics.fs(14)),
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
            style: TextStyle(
              color: Colors.amber,
              fontWeight: FontWeight.w600,
              fontSize: metrics.fs(14),
            ),
          ),
          SizedBox(height: metrics.sp(6)),
          Expanded(
            child: ListView.separated(
              itemCount: choices.length,
              separatorBuilder: (_, _) => SizedBox(height: metrics.sp(4)),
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
                  padding: EdgeInsets.symmetric(
                    horizontal: metrics.sp(10),
                    vertical: metrics.sp(6),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: metrics.sp(28)),
                    child: Center(
                      child: Text(
                        c,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: metrics.fs(14),
                          height: 1.2,
                        ),
                      ),
                    ),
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
    if (answered) {
      return _answeredExampleDisplay();
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 개념·접두·접미 도입 (첫 단어·뜻 맞추기 단계)
          if (step == _StudyStep.learnKorean &&
              showAffixIntro &&
              conceptIntro != null &&
              !conceptIntro!.isEmpty) ...[
            _affixIntroBanner(conceptIntro!),
            SizedBox(height: metrics.sp(10)),
          ],
          if (step == _StudyStep.learnKorean &&
              showAffixIntro &&
              affixIntro != null &&
              !affixIntro!.isEmpty) ...[
            _affixIntroBanner(affixIntro!),
            SizedBox(height: metrics.sp(10)),
          ],
          Center(
            child: WordPriorityStars(
              priority: word.priority,
              size: metrics.sp(20),
            ),
          ),
          SizedBox(height: metrics.sp(10)),
          _flashWordPairLine(),
          SizedBox(height: metrics.sp(12)),
          _studyExampleSection(useBlank: step == _StudyStep.recallEnglish),
          if (step == _StudyStep.learnKorean) ...[
            SizedBox(height: metrics.sp(10)),
            PrepAdverbContrastCard(
              lemma: word.en,
              pos: word.pos,
              metrics: metrics,
            ),
            SizedBox(height: metrics.sp(10)),
            _meaningStepContext(),
          ],
        ],
      ),
    );
  }

  Widget _affixIntroBanner(WordAffixIntro intro) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        metrics.sp(10),
        metrics.sp(8),
        metrics.sp(10),
        metrics.sp(8),
      ),
      decoration: BoxDecoration(
        color: WordLibraryPalette.moon.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: WordLibraryPalette.moon.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            intro.form.isEmpty
                ? '형태소 안내'
                : '${intro.form}  ·  ${intro.meaningKo}',
            style: TextStyle(
              color: WordLibraryPalette.moon,
              fontWeight: FontWeight.w800,
              fontSize: metrics.fs(13),
            ),
          ),
          if (intro.noteKo != null && intro.noteKo!.trim().isNotEmpty) ...[
            SizedBox(height: metrics.sp(4)),
            Text(
              intro.noteKo!,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: metrics.fs(11.5),
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 뜻 맞추기 → 영어 유지 / 영어 맞추기 → 한글 유지 (점멸 후)
  /// 단어·뜻이 길면 줄바꿈하고 높이를 키워 예문 등이 아래로 밀리게 함
  Widget _flashWordPairLine() {
    final persistEnglish = step == _StudyStep.learnKorean;
    final persistKorean = step == _StudyStep.recallEnglish;

    bool partVisible(bool persist) {
      if (answered) return true;
      if (flashing) return flashVisible;
      return persist;
    }

    final enVisible = partVisible(persistEnglish);
    final koVisible = partVisible(persistKorean);
    final showPair = (answered || (flashing && flashVisible)) ||
        (enVisible && koVisible);

    final enStyle = TextStyle(
      color: Colors.white,
      fontSize: metrics.fs(26),
      fontWeight: FontWeight.bold,
      height: 1.25,
    );
    final koStyle = TextStyle(
      color: WordLibraryPalette.goldLight,
      fontSize: metrics.fs(22),
      fontWeight: FontWeight.w800,
      height: 1.25,
    );
    final pairStyle = TextStyle(
      color: Colors.white,
      fontSize: metrics.fs(24),
      fontWeight: FontWeight.bold,
      height: 1.25,
    );
    final pairKoStyle = pairStyle.copyWith(
      color: WordLibraryPalette.goldLight,
      fontWeight: FontWeight.w800,
    );

    Widget fadeLayer({
      required bool visible,
      required Widget child,
    }) {
      return IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 80),
          child: child,
        ),
      );
    }

    // 전체 쌍(영—한)을 높이 기준으로 삼아 줄바꿈 시 예문이 아래로 밀림
    // (점멸 중 짧은 한 쪽만 보일 때도 레이아웃이 흔들리지 않도록)
    final heightDriver = Text.rich(
      textAlign: TextAlign.center,
      softWrap: true,
      TextSpan(
        children: [
          TextSpan(text: word.en, style: pairStyle),
          TextSpan(
            text: ' — ',
            style: pairStyle.copyWith(color: Colors.white38),
          ),
          TextSpan(text: word.ko, style: pairKoStyle),
        ],
      ),
    );

    return SizedBox(
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 실제 높이 확보 (투명) — 고정 높이 대신 내용 기반
          Opacity(opacity: 0, child: heightDriver),
          fadeLayer(
            visible: showPair,
            child: Text.rich(
              textAlign: TextAlign.center,
              softWrap: true,
              TextSpan(
                children: [
                  TextSpan(text: word.en, style: pairStyle),
                  TextSpan(
                    text: ' — ',
                    style: pairStyle.copyWith(color: Colors.white38),
                  ),
                  TextSpan(text: word.ko, style: pairKoStyle),
                ],
              ),
            ),
          ),
          fadeLayer(
            visible: !showPair && enVisible,
            child: Text(
              word.en,
              textAlign: TextAlign.center,
              softWrap: true,
              style: enStyle,
            ),
          ),
          fadeLayer(
            visible: !showPair && koVisible,
            child: Text(
              word.ko,
              textAlign: TextAlign.center,
              softWrap: true,
              style: koStyle,
            ),
          ),
        ],
      ),
    );
  }

  /// 뜻 맞추기: 형태소(있을 때) + 유의어·반의어 (예문 없음)
  Widget _meaningStepContext() {
    final group = wordGroup;
    if (group == null) return const SizedBox.shrink();

    final children = <Widget>[];
    final morpheme = group.morpheme;
    if (morpheme != null && morpheme.structureKo.isNotEmpty) {
      children.addAll([
        _contextSectionTitle('형태 분석'),
        SizedBox(height: metrics.sp(4)),
        _contextBody(morpheme.structureKo),
        if (morpheme.parts.isNotEmpty) ...[
          SizedBox(height: metrics.sp(6)),
          Wrap(
            spacing: metrics.sp(6),
            runSpacing: metrics.sp(6),
            alignment: WrapAlignment.center,
            children: [
              for (final p in morpheme.parts)
                _morphemeChip('${p.form}(${p.meaningKo})'),
            ],
          ),
        ],
        SizedBox(height: metrics.sp(10)),
      ]);
    }

    final verbForms = WordVerbFormsSummary.formsForDisplay(
      word: word,
      cloze: group.cloze,
    );
    if (verbForms != null) {
      children.addAll([
        _contextSectionTitle('3단 변화'),
        SizedBox(height: metrics.sp(4)),
        Align(
          alignment: Alignment.center,
          child: WordVerbFormsSummary(
            forms: verbForms,
            fontSize: metrics.fs(12),
            spacing: metrics.sp(6),
            runSpacing: metrics.sp(4),
          ),
        ),
        SizedBox(height: metrics.sp(10)),
      ]);
    }

    if (group.synonyms.isNotEmpty || group.antonyms.isNotEmpty) {
      children.addAll([
        SynAntTwoColumn(
          synonyms: group.synonyms,
          antonyms: group.antonyms,
          onSpeak: onSpeakSynAnt,
          titleStyle: TextStyle(
            color: WordLibraryPalette.moonLight,
            fontWeight: FontWeight.w800,
            fontSize: metrics.fs(12),
          ),
          itemStyle: TextStyle(
            color: Colors.white70,
            fontSize: metrics.fs(13),
            height: 1.35,
          ),
          titleSpacing: metrics.sp(4),
          columnSpacing: metrics.sp(10),
          itemSpacing: metrics.sp(2),
          iconSize: metrics.sp(14),
        ),
      ]);
    }

    if (children.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  /// 예문 — 영어 맞추기는 빈칸 `( A )`, 뜻 맞추기는 완성 문장
  Widget _studyExampleSection({required bool useBlank}) {
    final examples = _examplesForStudyRecall(word, wordGroup);
    if (examples.isEmpty) return const SizedBox.shrink();
    final blankForm = useBlank ? _studyBlankForm(word, wordGroup) : null;
    return Column(
      children: [
        for (final example in examples) ...[
          _ExampleBubble(
            example: example,
            metrics: metrics,
            blankForm: blankForm,
            showFilled: useBlank && answered && answerCorrect,
          ),
          SizedBox(height: metrics.sp(8)),
        ],
      ],
    );
  }

  Widget _contextSectionTitle(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: WordLibraryPalette.moonLight,
        fontWeight: FontWeight.w800,
        fontSize: metrics.fs(12),
      ),
    );
  }

  Widget _contextBody(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Colors.white70,
        fontSize: metrics.fs(13),
        height: 1.35,
      ),
    );
  }

  Widget _morphemeChip(String text) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.sp(8),
        vertical: metrics.sp(4),
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(metrics.sp(8)),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: WordLibraryPalette.goldLight,
          fontSize: metrics.fs(12),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _answeredExampleDisplay() {
    final group = wordGroup;
    if (group != null && _isEssentialInGroup(word, group)) {
      return _richGroupAnswerDisplay(group);
    }

    // 유의·반의어: 자신의 뜻 + (가능하면) 치환된 예문
    final examples = _examplesForWord(word, themeId: themeId);
    if (examples.isEmpty && (word.exampleEn == null || word.exampleEn!.isEmpty)) {
      return _wordMeaningOnlyDisplay();
    }

    final bubbles = <_WordExample>[
      if (word.exampleEn != null && word.exampleEn!.trim().isNotEmpty)
        _WordExample(
          label: '',
          english: word.exampleEn!,
          korean: word.exampleKo?.trim() ?? '',
        ),
      ...examples.where(
        (e) =>
            word.exampleEn == null ||
            e.english.toLowerCase() != word.exampleEn!.toLowerCase(),
      ),
    ];
    if (bubbles.isEmpty) return _wordMeaningOnlyDisplay();

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              word.ko,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: WordLibraryPalette.goldLight,
                fontSize: metrics.fs(20),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: metrics.sp(14)),
            for (final example in bubbles) ...[
              _ExampleBubble(
                example: example,
                metrics: metrics,
                blankForm: word.en,
                showFilled: answerCorrect,
              ),
              SizedBox(height: metrics.sp(10)),
            ],
            PrepAdverbContrastCard(
              lemma: word.en,
              pos: word.pos,
              metrics: metrics,
            ),
          ],
        ),
      ),
    );
  }

  bool _isEssentialInGroup(WordEntry entry, WordGroup group) =>
      entry.en.toLowerCase() == group.essentialEn.toLowerCase();

  Widget _wordMeaningOnlyDisplay() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WordPriorityStars(priority: word.priority, size: metrics.sp(18)),
            SizedBox(height: metrics.sp(6)),
            Text(
              word.en,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: metrics.fs(26),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: metrics.sp(10)),
            Text(
              word.ko,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: WordLibraryPalette.goldLight,
                fontSize: metrics.fs(20),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: metrics.sp(12)),
            PrepAdverbContrastCard(
              lemma: word.en,
              pos: word.pos,
              metrics: metrics,
            ),
          ],
        ),
      ),
    );
  }

  Widget _richGroupAnswerDisplay(WordGroup group) {
    final sectionStyle = TextStyle(
      color: WordLibraryPalette.rose,
      fontWeight: FontWeight.bold,
      fontSize: metrics.fs(14),
    );
    final itemStyle = TextStyle(
      color: Colors.white,
      fontSize: metrics.fs(15),
      height: 1.4,
    );
    final subStyle = itemStyle.copyWith(color: Colors.white70);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: metrics.sp(4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('1. 단어와 뜻', style: sectionStyle),
            SizedBox(height: metrics.sp(6)),
            Align(
              alignment: Alignment.centerLeft,
              child: WordPriorityStars(priority: word.priority, size: metrics.sp(16)),
            ),
            SizedBox(height: metrics.sp(4)),
            Text(
              '${word.en} — ${word.ko}',
              style: itemStyle.copyWith(fontWeight: FontWeight.w700),
            ),
            if (group.morpheme != null &&
                group.morpheme!.structureKo.isNotEmpty) ...[
              SizedBox(height: metrics.sp(12)),
              Text('형태 분석', style: sectionStyle),
              SizedBox(height: metrics.sp(6)),
              Text(group.morpheme!.structureKo, style: itemStyle),
            ],
            if (word.exampleEn != null && word.exampleEn!.trim().isNotEmpty) ...[
              SizedBox(height: metrics.sp(12)),
              Text('예문', style: sectionStyle),
              SizedBox(height: metrics.sp(6)),
              Text(word.exampleEn!, style: itemStyle),
              if (word.exampleKo != null && word.exampleKo!.trim().isNotEmpty) ...[
                SizedBox(height: metrics.sp(4)),
                Text(word.exampleKo!, style: subStyle),
              ],
              if ((group.colloquialKo ?? '').trim().isNotEmpty) ...[
                SizedBox(height: metrics.sp(6)),
                Text('구어 표현', style: sectionStyle),
                SizedBox(height: metrics.sp(4)),
                Text(group.colloquialKo!.trim(), style: subStyle),
              ],
            ],
            SizedBox(height: metrics.sp(14)),
            SynAntTwoColumn(
              synonyms: group.synonyms,
              antonyms: group.antonyms,
              onSpeak: onSpeakSynAnt,
              sectionPrefix: '2. ',
              titleStyle: sectionStyle,
              itemStyle: itemStyle,
              titleSpacing: metrics.sp(6),
              columnSpacing: metrics.sp(10),
              itemSpacing: metrics.sp(2),
              iconSize: metrics.sp(14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(metrics.sp(12)),
        border: Border.all(color: Colors.white24),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          metrics.sp(12),
          metrics.sp(10),
          metrics.sp(12),
          metrics.sp(12),
        ),
        child: child,
      ),
    );
  }
}

class _WordExample {
  const _WordExample({
    required this.label,
    required this.english,
    required this.korean,
  });

  final String label;
  final String english;
  final String korean;
}

List<_WordExample> _examplesForStudyRecall(WordEntry word, WordGroup? group) {
  if (group != null && group.mainExample.trim().isNotEmpty) {
    return [
      _WordExample(
        label: '예문',
        english: group.mainExample,
        korean: group.exampleKo?.trim() ?? '',
      ),
    ];
  }
  return _examplesForWord(word);
}

List<_WordExample> _examplesForWord(
  WordEntry word, {
  String? themeId,
}) {
  final customEn = word.exampleEn?.trim();
  if (customEn == null || customEn.isEmpty) {
    return const [];
  }
  final label = grammarThemeExampleLabel(themeId) ?? '예문';
  return [
    _WordExample(
      label: label,
      english: customEn,
      korean: word.exampleKo?.trim() ?? '',
    ),
  ];
}

String _studyBlankForm(WordEntry word, WordGroup? group) {
  final cloze = group?.cloze;
  if (cloze != null && cloze.blankForm.trim().isNotEmpty) {
    return cloze.blankForm;
  }
  return word.en;
}

class _ExampleBubble extends StatelessWidget {
  const _ExampleBubble({
    required this.example,
    required this.metrics,
    this.blankForm,
    this.showFilled = false,
  });

  final _WordExample example;
  final WordStudyMetrics metrics;
  final String? blankForm;
  final bool showFilled;

  String get _englishText {
    final form = blankForm;
    if (form == null || form.trim().isEmpty) return example.english;
    return ClozeBlankDisplay.blankWordInSentence(
      sentence: example.english,
      answerWord: form,
      answeredCorrect: showFilled ? true : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(metrics.sp(12)),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(metrics.sp(14)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            example.label,
            style: TextStyle(
              color: WordLibraryPalette.moonLight,
              fontSize: metrics.fs(12),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: metrics.sp(5)),
          Text(
            _englishText,
            style: TextStyle(
              color: showFilled ? const Color(0xFF81C784) : Colors.white,
              fontSize: metrics.fs(15),
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          SizedBox(height: metrics.sp(5)),
          Text(
            example.korean,
            style: TextStyle(
              color: Colors.white70,
              fontSize: metrics.fs(13),
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
