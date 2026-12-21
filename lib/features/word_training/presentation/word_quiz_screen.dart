import 'package:morpheusmath/templates/response/paper_tokens.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_notebook.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_control_bar.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/cloze_quiz_explanation_panel.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/prep_adverb_contrast_card.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/cloze_sentence_text.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_mc_quiz_panel.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_study_font_scale.dart';
import 'package:morpheusmath/features/word_training/data/cloze_surface_form.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/word_training/domain/word_theme_progression.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_wrong_repository.dart';
import 'package:morpheusmath/features/word_training/domain/cloze_blank_display.dart';
import 'package:morpheusmath/features/word_training/domain/word_distractor_generator.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_grading_policy.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 주관식 스펠링 힌트: 첫 글자 + 글자 수 (동의·유의어 구분)
/// 공백·하이픈 제외한 영문 글자만 센다. 예: enable → e·····  (6글자)
String wordSpellingHint(String en) {
  final letters = en.replaceAll(RegExp(r'[^A-Za-z]'), '');
  if (letters.isEmpty) return '';
  final first = letters[0].toLowerCase();
  final n = letters.length;
  final dots = List.filled(n - 1, '·').join();
  return '$first$dots  ($n글자)';
}

class WordQuizScreen extends ConsumerStatefulWidget {
  const WordQuizScreen({
    super.key,
    required this.themeId,
    required this.count,
    this.isWrongPoolMode = false,
    this.vocabMode = WordVocabMode.basic,
    this.testFormat = WordTestFormat.subjective,

    /// 종합테스트: 여러 단어장 id (비어 있지 않으면 병합 퀴즈)
    this.themeIds = const [],
  });

  final String themeId;
  final int count;
  final bool isWrongPoolMode;
  final WordVocabMode vocabMode;
  final WordTestFormat testFormat;
  final List<String> themeIds;

  @override
  ConsumerState<WordQuizScreen> createState() => _WordQuizScreenState();
}

class _WordQuizScreenState extends ConsumerState<WordQuizScreen> {
  List<WordQuizQuestion>? _questions;
  var _loadFailed = false;
  var _index = 0;
  var _correct = 0;
  var _answered = false;

  /// 객관식 연타·이중 제출 방지 (async 햅틱/저장 전에 잠금)
  var _resolving = false;

  /// 객관식에서 사용자가 고른 보기 (오답 하이라이트용)
  String? _selectedChoice;

  /// 문제 패널 상단의 보기·해설 탭 상태. 문제마다 보기 탭으로 초기화한다.
  bool _showExplanationTab = false;
  var _finished = false;
  int? _currentStreak;
  final Stopwatch _timer = Stopwatch();
  final List<int> _attemptElapsedMs = [];
  var _questionStartedMs = 0;
  var _scoreRecorded = false;
  String _inkAnswer = '';
  String? _agreementHint;
  bool? _lastAnswerCorrect;
  WordTheme? _theme;

  /// 종합테스트 등 점수 저장 키 (병합 단어장 조합 반영)
  String? _scoreThemeId;
  final List<_WordWrongItem> _wrongItems = [];
  Timer? _timerTicker;
  var _elapsedDisplay = '0.0';
  var _clozeTranslationExpanded = false;
  GlobalKey<AnswerInkPadState> _clozeInkKey = GlobalKey<AnswerInkPadState>();

  /// 연산 레슨과 동일: 테스트 시작 시 별 차감, A/S 시 환급
  var _starCharged = false;
  var _starRefunded = false;
  var _blockedNoStars = false;

  /// 결과 화면에 보여 줄 호롱의 구슬 안내(S등급 보상 · 내 학년 안내).
  String? _orbNotice;
  var _orbEarned = false;

  bool get _isPracticeTest =>
      widget.themeId == 'practice_test' ||
      widget.themeIds.length > 1 ||
      (_theme?.id == 'practice_test');

  Future<void> _chargeStarForTest() async {
    if (widget.isWrongPoolMode || _starCharged || _blockedNoStars) return;
    final ok = await WalletStarGate.spendForWordTest(ref);
    if (!mounted) return;
    if (!ok) {
      setState(() => _blockedNoStars = true);
      return;
    }
    setState(() => _starCharged = true);
  }

  Future<void> _exchangeThenEnter() async {
    final enter = await WalletStarGate.exchangeThenAskEnter(
      context: context,
      ref: ref,
      target: StarKind.blue,
    );
    if (!mounted) return;
    if (!enter) return;
    await _resumeTestAfterTopUp();
  }

  Future<void> _openShopAndRetry() async {
    await context.push(AppRoutes.shop);
    if (!mounted) return;
    final blue = ref.read(gamificationRepositoryProvider).blueStars;
    if (blue < StarEconomy.wordTestAttemptCost) return;
    await _resumeTestAfterTopUp();
  }

  Future<void> _resumeTestAfterTopUp() async {
    setState(() => _blockedNoStars = false);
    await _chargeStarForTest();
    if (!mounted || _blockedNoStars || !_starCharged) return;
    if (!_timer.isRunning) {
      _startTiming();
      _startQuestionTiming();
    }
  }

  Future<void> _refundStarIfHighGrade(MathGrade grade) async {
    if (!_starCharged || _starRefunded || widget.isWrongPoolMode) return;
    if (grade != MathGrade.s && grade != MathGrade.a) return;
    _starRefunded = true;
    await WalletStarGate.refundWordTestOnHighGrade(ref);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timerTicker?.cancel();
    super.dispose();
  }

  void _refreshWrongPoolUi() {
    ref.read(wordWrongRefreshProvider.notifier).refresh();
  }

  void _startTiming() {
    _timer
      ..reset()
      ..start();
    _attemptElapsedMs.clear();
    _questionStartedMs = 0;
  }

  void _startQuestionTiming() {
    _questionStartedMs = _timer.elapsedMilliseconds;
    _elapsedDisplay = '0.0';
    _timerTicker?.cancel();
    _timerTicker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _answered || _finished) return;
      setState(() {
        _elapsedDisplay =
            ((_timer.elapsedMilliseconds - _questionStartedMs) / 1000)
                .toStringAsFixed(1);
      });
    });
  }

  void _recordAnswerElapsed() {
    final elapsed = _timer.elapsedMilliseconds - _questionStartedMs;
    _attemptElapsedMs.add(elapsed.clamp(0, 3600000));
  }

  Future<void> _load() async {
    try {
      if (widget.isWrongPoolMode) {
        final wrongRepo = ref.read(wordWrongRepositoryProvider);
        final records = wrongRepo.loadAll();
        if (!mounted) return;
        if (records.isEmpty) {
          setState(() => _loadFailed = true);
          return;
        }
        final distractors = await wordRepository.allEnglishChoices();
        final questions = wordRepository.buildWrongPoolQuiz(
          records,
          distractors,
        );
        if (!mounted) return;
        setState(() {
          _questions = questions;
          _loadFailed = false;
          _index = 0;
          _correct = 0;
          _answered = false;
          _finished = false;
          _currentStreak = null;
          _scoreRecorded = false;
          _wrongItems.clear();
          _scoreThemeId = null;
        });
        // 오답풀이: 별 미차감
        _startTiming();
        _startQuestionTiming();
        return;
      }

      // 종합테스트: 여러 단어장 병합
      if (widget.themeIds.length > 1 ||
          (widget.themeIds.length == 1 && widget.themeId == 'practice_test') ||
          widget.themeId == 'practice_test') {
        final ids = widget.themeIds.isNotEmpty
            ? widget.themeIds
            : [widget.themeId];
        final sources = <WordTheme>[];
        for (final id in ids) {
          if (id == 'practice_test') continue;
          final t = await wordRepository.themeById(id);
          if (t != null && t.words.isNotEmpty) sources.add(t);
        }
        if (!mounted) return;
        if (sources.isEmpty) {
          setState(() => _loadFailed = true);
          return;
        }
        final theme = wordRepository.practiceTestTheme(sources);
        final questions = wordRepository.buildPracticeTestQuiz(
          sources,
          widget.count,
        );
        if (!mounted) return;
        if (questions.isEmpty) {
          setState(() => _loadFailed = true);
          return;
        }
        final scoreKeyIds = sources.map((t) => t.id).toList()..sort();
        setState(() {
          _questions = questions;
          _theme = theme;
          _scoreThemeId = 'practice_test:${scoreKeyIds.join(',')}';
          _loadFailed = false;
          _index = 0;
          _correct = 0;
          _answered = false;
          _finished = false;
          _currentStreak = null;
          _scoreRecorded = false;
          _wrongItems.clear();
        });
        await _chargeStarForTest();
        if (!mounted || _blockedNoStars) return;
        _startTiming();
        _startQuestionTiming();
        return;
      }

      final theme = await wordRepository.themeById(widget.themeId);
      if (!mounted) return;
      if (theme == null || theme.words.isEmpty) {
        setState(() => _loadFailed = true);
        return;
      }
      final questions = wordRepository.buildQuiz(
        theme,
        widget.count,
        vocabMode: widget.vocabMode,
        testFormat: widget.testFormat,
      );
      if (!mounted) return;
      if (questions.isEmpty) {
        setState(() => _loadFailed = true);
        return;
      }
      setState(() {
        _questions = questions;
        _theme = theme;
        _scoreThemeId = theme.id;
        _loadFailed = false;
        _index = 0;
        _correct = 0;
        _answered = false;
        _finished = false;
        _currentStreak = null;
        _scoreRecorded = false;
        _wrongItems.clear();
      });
      await _chargeStarForTest();
      if (!mounted || _blockedNoStars) return;
      _startTiming();
      _startQuestionTiming();
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadFailed = true);
    }
  }

  Future<void> _resolveAnswer(String choice) async {
    if (_answered || _resolving || _questions == null) return;
    _resolving = true;

    final q = _questions![_index];
    final wrongRepo = ref.read(wordWrongRepositoryProvider);
    final isMc = widget.testFormat == WordTestFormat.multipleChoice;
    // 객관식·주관식 모두 대소문자·공백 완화 채점 (선택지는 원문 유지)
    final isCorrect = _matchesQuestionAnswer(q, choice);

    // await 전에 동기 잠금 — 연타 시 이중 채점·문항 스킵 방지
    _answered = true;
    _lastAnswerCorrect = isCorrect;
    _selectedChoice = choice;
    _recordAnswerElapsed();
    if (isCorrect) {
      _correct++;
    } else {
      final alreadyListed = _wrongItems.any(
        (w) =>
            WordWrongRecord.normalizeToken(w.correctEn) ==
                WordWrongRecord.normalizeToken(q.correctEn) &&
            WordWrongRecord.normalizeToken(w.promptKo) ==
                WordWrongRecord.normalizeToken(q.promptKo),
      );
      if (!alreadyListed) {
        _wrongItems.add(
          _WordWrongItem(
            promptKo: q.promptKo,
            correctEn: q.correctEn,
            userAnswer: choice.trim().isEmpty ? '—' : choice.trim(),
          ),
        );
      }
    }
    if (mounted) setState(() {});

    try {
      if (widget.isWrongPoolMode) {
        if (isCorrect) {
          final removed = await wrongRepo.recordCorrectInWrongPool(
            themeId: q.themeId,
            en: q.correctEn,
          );
          if (!removed) {
            final record = wrongRepo
                .loadAll()
                .where((r) => r.isSameWord(themeId: q.themeId, en: q.correctEn))
                .firstOrNull;
            _currentStreak = record?.correctStreak;
          } else {
            _currentStreak = WordWrongRepository.streakToRemove;
          }
          await ref.read(hapticServiceProvider).correct();
          if (ref.read(soundEffectsEnabledProvider)) {
            unawaited(ref.read(quizSoundServiceProvider).playCorrect());
          }
        } else {
          await wrongRepo.recordWrongInWrongPool(
            themeId: q.themeId,
            en: q.correctEn,
          );
          _currentStreak = 0;
          await ref.read(hapticServiceProvider).wrong();
          if (ref.read(soundEffectsEnabledProvider)) {
            unawaited(ref.read(quizSoundServiceProvider).playWrong());
          }
        }
        _refreshWrongPoolUi();
      } else {
        if (isCorrect) {
          await ref.read(hapticServiceProvider).correct();
          if (ref.read(soundEffectsEnabledProvider)) {
            unawaited(ref.read(quizSoundServiceProvider).playCorrect());
          }
        } else {
          // 종합테스트: 원 테마 id가 practice_test 이므로 오답 풀에 기록 유지
          await wrongRepo.addWrong(
            themeId: q.themeId,
            en: q.correctEn,
            ko: q.promptKo,
          );
          _refreshWrongPoolUi();
          await ref.read(hapticServiceProvider).wrong();
          if (ref.read(soundEffectsEnabledProvider)) {
            unawaited(ref.read(quizSoundServiceProvider).playWrong());
          }
        }
      }

      if (mounted) setState(() {});

      // 객관식 정답: 잠깐 초록 표시 후 다음 (즉시 스킵되면 피드백이 안 보임)
      if (isCorrect && isMc && mounted) {
        await Future<void>.delayed(const Duration(milliseconds: 480));
        if (mounted) _next();
      }
    } finally {
      // 오답 시 다음 문항까지 잠금 유지, 정답 자동 이동 시 _next에서 해제
      if (!isCorrect || !isMc) {
        _resolving = false;
      }
    }
  }

  Future<void> _pick(String choice) => _resolveAnswer(choice);

  Future<void> _submitInk() async {
    if (_inkAnswer.trim().isEmpty || _answered) return;
    final q = _questions![_index];
    if (!_matchesQuestionAnswer(q, _inkAnswer)) {
      final lemma = q.targetLemma ?? q.correctEn;
      final group = _theme?.groupFor(lemma);
      final cloze = group?.cloze;
      if (cloze != null && group != null) {
        final forms = ClozeSurfaceForm.formsForLemma(
          lemma: lemma,
          essentialLemma: group.essentialEn,
          template: cloze.verbForms,
        );
        final hint = ClozeSurfaceForm.agreementHint(
          typed: _inkAnswer,
          correct: q.correctEn,
          forms: forms,
          agreement: cloze.agreement,
          sentence: cloze.sentence,
        );
        if (hint != null) {
          setState(() => _agreementHint = hint);
          return;
        }
      }
    }
    setState(() => _agreementHint = null);
    await _resolveAnswer(_inkAnswer);
  }

  bool _matchesQuestionAnswer(WordQuizQuestion question, String answer) {
    if (ClozeSurfaceForm.matchesAnswer(answer, question.correctEn)) return true;
    if (widget.testFormat != WordTestFormat.subjective) return false;
    return WordGradingPolicy.subjectiveAlternativesFor(
      question.correctEn,
    ).any((alternative) => ClozeSurfaceForm.matchesAnswer(answer, alternative));
  }

  void _next() {
    if (_questions == null) return;
    if (_index + 1 >= _questions!.length) {
      _timer.stop();
      _recordWordScoreIfNeeded(_questions!);
      final score = _buildScore(_questions!);
      unawaited(_refundStarIfHighGrade(score.grade));
      setState(() {
        _finished = true;
        _resolving = false;
        _selectedChoice = null;
      });
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _resolving = false;
      _selectedChoice = null;
      _showExplanationTab = false;
      _currentStreak = null;
      _inkAnswer = '';
      _agreementHint = null;
      _lastAnswerCorrect = null;
      _clozeTranslationExpanded = false;
      _clozeInkKey = GlobalKey<AnswerInkPadState>();
    });
    _startQuestionTiming();
  }

  WordGroup? _groupForQuestion(WordQuizQuestion q) {
    final lemma = q.targetLemma ?? q.correctEn;
    return _theme?.groupFor(lemma);
  }

  /// 객관식 보기가 비었을 때 합성 오답으로 4지선다 채움
  WordQuizQuestion _ensureMcChoices(WordQuizQuestion q) {
    final correct = q.correctEn.trim();
    if (correct.isEmpty) return q;
    final gen = WordDistractorGenerator();
    final pool = <String>{correct};
    for (final c in q.choices) {
      if (c.trim().isNotEmpty) pool.add(c.trim());
    }
    for (final c in gen.englishChoices(correct)) {
      pool.add(c);
      if (pool.length >= 4) break;
    }
    var i = 1;
    while (pool.length < 4) {
      pool.add('$correct$i');
      i++;
    }
    final list = pool.toList()..shuffle();
    // 정답이 반드시 포함
    if (!list.any((e) => e.toLowerCase() == correct.toLowerCase())) {
      list[0] = correct;
    }
    return WordQuizQuestion(
      themeId: q.themeId,
      promptKo: q.promptKo,
      correctEn: q.correctEn,
      choices: list.take(4).toList(),
      quizType: WordQuizType.meaningChoice,
      exampleKo: q.exampleKo,
      exampleEn: q.exampleEn,
      targetLemma: q.targetLemma,
      pos: q.pos,
    );
  }

  void _recordWordScoreIfNeeded(List<WordQuizQuestion> questions) {
    if (_scoreRecorded || widget.isWrongPoolMode) return;
    _scoreRecorded = true;
    final score = _buildScore(questions);
    final themeKey = _scoreThemeId ?? widget.themeId;
    unawaited(
      ref
          .read(wordScoreRepositoryProvider)
          .recordIfBest(themeKey, score.totalScore, grade: score.grade),
    );
    ref.read(cloudSyncServiceProvider).schedulePush();
    unawaited(_awardWordSOrbIfEligible(score.grade));
    unawaited(
      ref
          .read(assignmentRepositoryProvider)
          .checkOpenAssignmentsAndNotify(
            stageId: themeKey,
            subject: 'word',
            score: score.totalScore,
          ),
    );
  }

  /// S등급을 받으면 단어장 하나당 한 번 호롱의 구슬을 준다(내 학년 기준 단계만).
  Future<void> _awardWordSOrbIfEligible(MathGrade grade) async {
    if (grade != MathGrade.s || widget.isWrongPoolMode || !mounted) return;
    final theme = _theme;
    if (theme == null || _isPracticeTest || isUserOwnedWordTheme(theme.id))
      return;
    final tier = theme.gradeBand;
    final prefs = ref.read(sharedPreferencesProvider);
    if (!GradeRewardPolicy.wordTierEligible(prefs, tier)) {
      setState(() {
        _orbNotice = GradeRewardPolicy.wordTierNote;
        _orbEarned = false;
      });
      return;
    }
    final earned = await ref
        .read(horongOrbControllerProvider.notifier)
        .earn(
          HorongOrbRewards.wordSGrade,
          reason: HorongOrbRewards.wordSGradeReason,
          dedupeKey: GradeRewardPolicy.wordSOrbDedupeKey(tier, theme.id),
        );
    if (!earned || !mounted) return;
    setState(() {
      _orbNotice = '호롱의 구슬 +${HorongOrbRewards.wordSGrade} 획득!';
      _orbEarned = true;
    });
  }

  Widget _orbNoticeBanner() {
    final color = _orbEarned ? Colors.amber : Colors.blueGrey;
    return Container(
      key: const ValueKey('word-orb-notice'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Icon(
            _orbEarned ? Icons.auto_awesome : Icons.info_outline,
            color: _orbEarned ? Colors.amberAccent : Colors.white70,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _orbNotice ?? '',
              style: TextStyle(
                color: Colors.white,
                fontWeight: _orbEarned ? FontWeight.w800 : FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _WordQuizScore _buildScore(List<WordQuizQuestion> questions) {
    final total = questions.length;
    final answeredMs = _attemptElapsedMs.fold<int>(0, (sum, ms) => sum + ms);
    final fallbackMs = _timer.elapsedMilliseconds;
    final totalMs = answeredMs > 0 ? answeredMs : fallbackMs;
    final wrongCount = total - _correct;
    final sSec = WordGradingPolicy.sGradeSecondsFor(widget.testFormat);
    final stepSec = WordGradingPolicy.gradeStepSecondsFor(widget.testFormat);
    final adjustedAverage = GradingCalculator.adjustedAverageSeconds(
      totalElapsedSeconds: totalMs / 1000,
      problemCount: total,
      sGradeSeconds: sSec,
      gradeStepSeconds: stepSec,
      wrongCount: wrongCount,
    );
    final timeScore = GradingCalculator.timeScoreFromAdjustedAverage(
      adjustedAverageSeconds: adjustedAverage,
      sGradeSeconds: sSec,
      gradeStepSeconds: stepSec,
    );
    final accuracyScore = GradingCalculator.accuracyScoreFromCorrect(
      correctCount: _correct,
      totalCount: total,
    );
    final totalScore = timeScore + accuracyScore;
    return _WordQuizScore(
      totalCount: total,
      correctCount: _correct,
      totalElapsedMs: totalMs,
      averageMsPerQuestion: total == 0 ? 0 : totalMs / total,
      timeScore: timeScore,
      accuracyScore: accuracyScore,
      totalScore: totalScore,
      grade: GradingCalculator.gradeFromTotalScore(totalScore),
    );
  }

  void _handleBack(BuildContext context) {
    _refreshWrongPoolUi();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.wordTraining);
    }
  }

  Widget _backButton(BuildContext context) {
    return StarBurstButton(
      onPressed: () => _handleBack(context),
      padding: const EdgeInsets.all(8),
      borderRadius: 10,
      child: const Icon(Icons.arrow_back, size: 20),
    );
  }

  Widget _noStarsBody(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.star_rounded, size: 64, color: Colors.amberAccent),
            const Text(
              '×0',
              style: TextStyle(
                color: Colors.amberAccent,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '별이 모두 소진되었어요',
              style: TextStyle(
                color: Colors.white,
                fontSize: scaledFont(context, 22),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '단어 테스트는 시작 시 하늘 별 ${StarEconomy.wordTestAttemptCost}개가 필요합니다.\n'
              '(A·S 등급이면 하늘 별이 다시 돌아옵니다)\n'
              '만능 1개 → 하늘 ${StarEconomy.redToBlueRate}개 교환 · 광고 시 만능 ${StarEconomy.adRewardRedStars}개',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: scaledFont(context, 14),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 28),
            StarBurstButton(
              onPressed: () => _exchangeThenEnter(),
              child: const Text('만능별교환'),
            ),
            const SizedBox(height: 12),
            StarBurstButton(
              onPressed: _openShopAndRetry,
              child: const Text('매점으로 이동'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => _handleBack(context),
              child: const Text('단어학습소로'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final questions = _questions;
    ref.watch(gamificationRepositoryProvider);

    if (_blockedNoStars) {
      return PopScope(
        canPop: context.canPop(),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(AppRoutes.wordTraining);
        },
        child: WordLibraryBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              leading: _backButton(context),
              actions: const [WalletStarAppBarAction(focus: StarKind.blue)],
            ),
            body: _noStarsBody(context),
          ),
        ),
      );
    }

    if (_loadFailed) {
      return PopScope(
        canPop: context.canPop(),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(AppRoutes.wordTraining);
        },
        child: WordLibraryBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(leading: _backButton(context)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.isWrongPoolMode
                          ? l10n.wordWrongPoolEmpty
                          : l10n.levelNotFound,
                      style: const TextStyle(color: Colors.white70),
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
            ),
          ),
        ),
      );
    }

    if (questions == null) {
      return const WordLibraryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_finished) {
      final score = _buildScore(questions);
      final totalSec = (score.totalElapsedMs / 1000).toStringAsFixed(1);
      final avgSec = (score.averageMsPerQuestion / 1000).toStringAsFixed(1);
      final isHigh = score.grade == MathGrade.s || score.grade == MathGrade.a;
      final starMsg = widget.isWrongPoolMode || !_starCharged
          ? null
          : (isHigh
                ? '등급이 A또는 S임으로 하늘 별이 소진되지 않습니다!'
                : '등급이 B이하임으로 하늘 별이 1개 소모됩니다...');
      return PopScope(
        canPop: context.canPop(),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(AppRoutes.wordTraining);
        },
        child: WordLibraryBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              leading: _backButton(context),
              title: Text(
                widget.isWrongPoolMode
                    ? l10n.wordWrongPoolComplete
                    : l10n.wordQuizComplete,
              ),
              actions: const [WalletStarAppBarAction(focus: StarKind.blue)],
            ),
            body: Center(
              child: SingleChildScrollView(
                padding: scaledInsetsAll(context, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (MediaQuery.sizeOf(context).width * 0.9)
                        .clamp(320.0, 760.0)
                        .toDouble(),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (starMsg != null) ...[
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: (isHigh ? Colors.green : Colors.orange)
                                .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: (isHigh ? Colors.green : Colors.orange)
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: isHigh
                                    ? Colors.amber
                                    : Colors.orange.shade200,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  starMsg,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (_orbNotice != null) _orbNoticeBanner(),
                      ChalkboardFrame(
                        padding: scaledInsetsAll(context, 18),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        l10n.gradeLabel,
                                        style: AppTypography.chalkLabel(
                                          context,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        score.grade.label,
                                        style: AppTypography.gradeLetter(
                                          context,
                                          color: _wordGradeColor(score.grade),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: responsiveScaled(
                                    context,
                                    phone: 120,
                                    tablet: 168,
                                  ),
                                  color: Colors.white.withValues(alpha: 0.18),
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        l10n.totalScore,
                                        style: AppTypography.chalkLabel(
                                          context,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${score.totalScore}',
                                        style: AppTypography.gradeScore(
                                          context,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        l10n.wordCorrectCount(
                                          score.correctCount,
                                          score.totalCount,
                                        ),
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: responsiveScaled(
                                            context,
                                            phone: 16,
                                            tablet: 18,
                                          ),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _WordScoreRow(
                              label: l10n.timeScore,
                              value: '${score.timeScore}',
                            ),
                            _WordScoreRow(
                              label: l10n.accuracyScore,
                              value: '${score.accuracyScore}',
                            ),
                            _WordScoreRow(
                              label: l10n.totalTime,
                              value: '${totalSec}s',
                            ),
                            _WordScoreRow(
                              label: l10n.averageTime,
                              value: '${avgSec}s',
                              showDivider: false,
                            ),
                          ],
                        ),
                      ),
                      if (widget.isWrongPoolMode) ...[
                        const SizedBox(height: 12),
                        Text(
                          l10n.wordWrongPoolStreakHint,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      if (_isPracticeTest && _theme?.subtitleKo != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _theme!.subtitleKo!,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      if (_wrongItems.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '오답 ${_wrongItems.length}개',
                            style: const TextStyle(
                              color: Colors.orangeAccent,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ..._wrongItems.map(
                          (w) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.12),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    w.promptKo,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '정답: ${w.correctEn}',
                                    style: const TextStyle(
                                      color: Colors.lightGreenAccent,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '내 답: ${w.userAnswer}',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.55,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '틀린 단어는 오답 모아풀기에 저장됩니다.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ] else if (!widget.isWrongPoolMode) ...[
                        const SizedBox(height: 14),
                        Text(
                          '모두 맞혔습니다!',
                          style: TextStyle(
                            color: Colors.lightGreenAccent.withValues(
                              alpha: 0.9,
                            ),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      StarBurstButton(
                        onPressed: () => _handleBack(context),
                        child: Text(l10n.back),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    var q = questions[_index];
    // 객관식인데 보기가 비면(데이터 이상) 최소 4지 보정
    if (widget.testFormat == WordTestFormat.multipleChoice &&
        q.choices.length < 2) {
      final filled = _ensureMcChoices(q);
      q = filled;
      questions[_index] = filled;
    }
    final streak = _currentStreak;
    final useMc = widget.testFormat == WordTestFormat.multipleChoice;
    final isCloze = q.isClozeHandwriting && !useMc;
    final isMeaningInk = !useMc && !isCloze;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.wordTraining);
      },
      child: WordNotebook(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: BackButton(onPressed: () => _handleBack(context)),
            title: Text(
              widget.isWrongPoolMode
                  ? l10n.wordWrongPoolProgress(_index + 1, questions.length)
                  : (_theme?.id == 'practice_test'
                        ? '실전 ${_index + 1} / ${questions.length}'
                        : '${_index + 1} / ${questions.length}'),
            ),
            actions: [
              const WalletStarAppBarAction(focus: StarKind.blue),
              if (!_answered)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        color: PaperTokens.inkMuted,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_elapsedDisplay}s',
                        key: const ValueKey('word-quiz-elapsed'),
                        style: _notebookSecondary(context, baseFontSize: 13),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                responsiveScaled(
                  context,
                  phone: useMc ? 12 : 16,
                  tablet: useMc ? 28 : 32,
                ),
                responsiveScaled(
                  context,
                  phone: useMc ? 4 : 8,
                  tablet: useMc ? 10 : 14,
                ),
                responsiveScaled(
                  context,
                  phone: useMc ? 12 : 16,
                  tablet: useMc ? 28 : 32,
                ),
                scaledSpacing(context, 10),
              ),
              child: isCloze
                  ? _buildClozeQuizBody(
                      context,
                      l10n: l10n,
                      q: q,
                      streak: streak,
                      questionsLength: questions.length,
                      digitalInkSupported: digitalInkSupported,
                    )
                  : isMeaningInk
                  ? _buildMeaningSubjectiveBody(
                      context,
                      l10n: l10n,
                      q: q,
                      digitalInkSupported: digitalInkSupported,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildQuizPanelTabs(
                          context,
                          canShowExplanation: _answered,
                        ),
                        Expanded(
                          child: _showExplanationTab
                              ? _buildWordAnswerExplanation(context, q: q)
                              : WordMcQuizPanel(
                                  question: q,
                                  promptLabel: widget.isWrongPoolMode
                                      ? l10n.wordWrongPoolPrompt
                                      : l10n.wordQuizPrompt,
                                  answered: _answered,
                                  selectedChoice: _selectedChoice,
                                  onPick: _pick,
                                  splitLayout: true,
                                ),
                        ),
                        // 오답 시 하단 고정 — 정답은 자동 다음, 오답만 수동 이동
                        if (_answered && _lastAnswerCorrect != true)
                          SafeArea(
                            top: false,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: StarBurstButton(
                                onPressed: _next,
                                expandWidth: true,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: Text(
                                  _index + 1 >= questions.length
                                      ? l10n.viewResults
                                      : l10n.nextProblem,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// 주관식 의미 테스트: 한국어 뜻 → 영어 단어 필기
  /// (오답노트 기본 모드 포함)
  Widget _buildMeaningSubjectiveBody(
    BuildContext context, {
    required AppLocalizations l10n,
    required WordQuizQuestion q,
    required bool digitalInkSupported,
  }) {
    final metrics = WordStudyMetrics(context, ref);
    final inkHeight = responsiveScaled(context, phone: 140, tablet: 230);
    final spellingHint = wordSpellingHint(q.correctEn);
    final ink = _clozeInkKey.currentState;
    final isPracticeTest = _isPracticeTest;

    Widget inkPanel;
    if (digitalInkSupported) {
      inkPanel = SizedBox(
        height: inkHeight,
        child: AnswerInkPad(
          key: _clozeInkKey,
          enabled: !_answered,
          expand: true,
          hideHeaderBar: true,
          strokeColor: PaperTokens.ink,
          recognitionMode: InkRecognitionMode.letters,
          onRecognized: (text) {
            setState(() {
              _inkAnswer = text;
              _agreementHint = null;
            });
          },
          onInkChanged: () {
            if (mounted) setState(() {});
          },
        ),
      );
    } else {
      inkPanel = _notebookKeyboardInput(_submitMeaningInk);
    }

    final meaningText = Text(
      q.promptKo,
      style: TextStyle(
        color: PaperTokens.ink,
        fontSize: metrics.fs(20),
        fontWeight: FontWeight.bold,
        height: 1.25,
      ),
      textAlign: isPracticeTest ? TextAlign.left : TextAlign.center,
    );
    final hintCard = !_answered && spellingHint.isNotEmpty
        ? Container(
            padding: EdgeInsets.symmetric(
              horizontal: metrics.sp(14),
              vertical: metrics.sp(8),
            ),
            decoration: BoxDecoration(
              color: PaperTokens.socialAccent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: PaperTokens.socialAccent.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '스펠링 힌트',
                  style: TextStyle(
                    color: PaperTokens.socialAccent,
                    fontSize: metrics.fs(11),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: metrics.sp(4)),
                Text(
                  spellingHint,
                  style: TextStyle(
                    color: PaperTokens.ink,
                    fontSize: metrics.fs(20),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        : null;

    final promptAndHint = isPracticeTest && hintCard != null
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 3, child: meaningText),
              SizedBox(width: quizPaneGap(context)),
              Flexible(flex: 2, child: hintCard),
            ],
          )
        : Column(
            children: [
              meaningText,
              SizedBox(height: quizSpacing(context, 8)),
              PrepAdverbQuestionHint(
                lemma: q.targetLemma ?? q.correctEn,
                pos: q.pos,
                clozeSentence: q.clozeSentence,
                fontSize: metrics.fs(12),
              ),
              if (hintCard != null) ...[
                SizedBox(height: quizSpacing(context, 12)),
                hintCard,
              ],
            ],
          );

    final sections = <Widget>[
      Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 16),
        child: Column(
          children: [
            promptAndHint,
            if (isPracticeTest) ...[
              SizedBox(height: quizSpacing(context, 8)),
              PrepAdverbQuestionHint(
                lemma: q.targetLemma ?? q.correctEn,
                pos: q.pos,
                clozeSentence: q.clozeSentence,
                fontSize: metrics.fs(12),
              ),
            ],
            if (_answered) ...[
              SizedBox(height: quizSpacing(context, 12)),
              Text(
                _lastAnswerCorrect == true ? '정답!' : '오답',
                style: TextStyle(
                  color: _lastAnswerCorrect == true
                      ? PaperTokens.correctInk
                      : PaperTokens.wrongInk,
                  fontWeight: FontWeight.w800,
                  fontSize: metrics.fs(16),
                ),
              ),
              SizedBox(height: quizSpacing(context, 6)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      '정답: ${q.correctEn}',
                      style: TextStyle(
                        color: PaperTokens.ink,
                        fontSize: metrics.fs(20),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: quizSpacing(context, 12)),
                  Flexible(
                    child: Text(
                      q.promptKo,
                      style: TextStyle(
                        color: PaperTokens.inkMuted,
                        fontSize: metrics.fs(14),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: quizSpacing(context, 10)),
              PrepAdverbContrastCard(
                lemma: q.targetLemma ?? q.correctEn,
                pos: q.pos,
                clozeSentence: q.clozeSentence,
                metrics: metrics,
                compact: true,
              ),
            ],
          ],
        ),
      ),
      if (!_answered) ...[
        if (digitalInkSupported && _inkAnswer.trim().isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: quizSpacing(context, 4)),
            child: Text(
              '인식: $_inkAnswer',
              style: _notebookSecondary(context, baseFontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
        inkPanel,
        SizedBox(height: quizSpacing(context, 4)),
        // 인식 · 지우기 · 정답 확인 (필기 내용 삭제 포함)
        if (digitalInkSupported)
          AnswerInkControlBar(
            recognizing: ink?.recognizing ?? false,
            hasInk: ink?.hasInk ?? false,
            enabled: true,
            onRecognize: () async {
              await _clozeInkKey.currentState?.recognizeNow();
              if (mounted) setState(() {});
            },
            onClear: () {
              _clozeInkKey.currentState?.clear();
              setState(() {
                _inkAnswer = '';
                _agreementHint = null;
              });
            },
            trailing: AnswerConfirmButton(
              enabled: _inkAnswer.trim().isNotEmpty,
              onPressed: _submitMeaningInk,
              label: l10n.confirm,
              compact: true,
            ),
            paper: true,
          )
        else
          Padding(
            padding: EdgeInsets.only(top: quizSpacing(context, 4)),
            child: AnswerConfirmButton(
              enabled: _inkAnswer.trim().isNotEmpty,
              onPressed: _submitMeaningInk,
              label: l10n.confirm,
            ),
          ),
      ],
      if (_answered)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: StarBurstButton(
            onPressed: _next,
            expandWidth: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              _index + 1 >= (_questions?.length ?? 0)
                  ? l10n.viewResults
                  : l10n.nextProblem,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 620 &&
            MediaQuery.textScalerOf(context).scale(16) <= 22;
        if (_answered) return ListView(children: sections);
        final prompt = ListView(children: [sections.first]);
        final inputs = sections.skip(1).toList();
        final answer = digitalInkSupported
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final input in inputs)
                    if (identical(input, inkPanel))
                      Flexible(child: input)
                    else
                      input,
                ],
              )
            : ListView(children: inputs);
        if (!wide) {
          if (!digitalInkSupported) return ListView(children: sections);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 2, child: prompt),
              Flexible(flex: 3, child: answer),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: prompt),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: answer),
          ],
        );
      },
    );
  }

  Future<void> _submitMeaningInk() async {
    if (_inkAnswer.trim().isEmpty || _answered) return;
    await _resolveAnswer(_inkAnswer.trim());
  }

  Widget _buildQuizPanelTabs(
    BuildContext context, {
    required bool canShowExplanation,
  }) {
    final tabFont = responsiveScaled(context, phone: 12, tablet: 15);
    final tabPadding = EdgeInsets.symmetric(
      horizontal: responsiveScaled(context, phone: 10, tablet: 16),
      vertical: responsiveScaled(context, phone: 6, tablet: 9),
    );

    Widget tab({
      required String label,
      required bool selected,
      required VoidCallback? onPressed,
    }) {
      return TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected
              ? PaperTokens.socialAccent
              : canShowExplanation
              ? PaperTokens.inkMuted
              : PaperTokens.inkMuted,
          backgroundColor: selected
              ? PaperTokens.socialAccent.withValues(alpha: 0.2)
              : Colors.transparent,
          side: BorderSide(
            color: selected ? PaperTokens.socialAccent : PaperTokens.border,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: tabPadding,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: tabFont, fontWeight: FontWeight.w700),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: scaledSpacing(context, 8)),
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 4,
        children: [
          tab(
            label: '보기',
            selected: !_showExplanationTab,
            onPressed: () => setState(() => _showExplanationTab = false),
          ),
          SizedBox(width: scaledSpacing(context, 6)),
          tab(
            label: '해설',
            selected: _showExplanationTab,
            onPressed: canShowExplanation
                ? () => setState(() => _showExplanationTab = true)
                : null,
          ),
          SizedBox(width: scaledSpacing(context, 8)),
          WordStudyFontScaleControls(compact: false),
        ],
      ),
    );
  }

  Widget _buildWordAnswerExplanation(
    BuildContext context, {
    required WordQuizQuestion q,
  }) {
    final metrics = WordStudyMetrics(context, ref);
    final isCorrect = _lastAnswerCorrect == true;
    return SingleChildScrollView(
      padding: EdgeInsets.all(metrics.sp(12)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: PaperTokens.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: (isCorrect ? PaperTokens.correctInk : PaperTokens.wrongInk)
                .withValues(alpha: 0.45),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(metrics.sp(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isCorrect ? '정답' : '정답 · 해설',
                style: TextStyle(
                  color: isCorrect
                      ? PaperTokens.correctInk
                      : PaperTokens.wrongInk,
                  fontSize: metrics.fs(16),
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: metrics.sp(10)),
              Text(
                q.correctEn,
                style: TextStyle(
                  color: PaperTokens.ink,
                  fontSize: metrics.fs(24),
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: metrics.sp(8)),
              Text(
                q.promptKo,
                style: TextStyle(
                  color: PaperTokens.inkMuted,
                  fontSize: metrics.fs(16),
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              if ((q.exampleEn ?? '').trim().isNotEmpty ||
                  (q.exampleKo ?? '').trim().isNotEmpty) ...[
                SizedBox(height: metrics.sp(16)),
                Text(
                  '예문',
                  style: TextStyle(
                    color: PaperTokens.socialAccent,
                    fontSize: metrics.fs(14),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: metrics.sp(6)),
                if ((q.exampleEn ?? '').trim().isNotEmpty)
                  Text(
                    q.exampleEn!.trim(),
                    style: TextStyle(
                      color: PaperTokens.ink,
                      fontSize: metrics.fs(15),
                      height: 1.4,
                    ),
                  ),
                if ((q.exampleKo ?? '').trim().isNotEmpty) ...[
                  SizedBox(height: metrics.sp(4)),
                  Text(
                    q.exampleKo!.trim(),
                    style: TextStyle(
                      color: PaperTokens.inkMuted,
                      fontSize: metrics.fs(14),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
              SizedBox(height: metrics.sp(16)),
              PrepAdverbContrastCard(
                lemma: q.targetLemma ?? q.correctEn,
                pos: q.pos,
                clozeSentence: q.clozeSentence,
                metrics: metrics,
                compact: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClozeQuizBody(
    BuildContext context, {
    required AppLocalizations l10n,
    required WordQuizQuestion q,
    required int? streak,
    required int questionsLength,
    required bool digitalInkSupported,
  }) {
    final metrics = WordStudyMetrics(context, ref);
    final group = _answered ? _groupForQuestion(q) : null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 620 &&
            MediaQuery.textScalerOf(context).scale(16) <= 22;
        final isPhone = !wide;
        final inkHeight = (constraints.maxHeight * .44).clamp(108.0, 216.0);
        Widget inkPanel;
        if (digitalInkSupported) {
          inkPanel = SizedBox(
            height: inkHeight,
            child: AnswerInkPad(
              key: _clozeInkKey,
              enabled: !_answered,
              expand: true,
              hideHeaderBar: true,
              strokeColor: PaperTokens.ink,
              recognitionMode: InkRecognitionMode.letters,
              onRecognized: (text) {
                setState(() {
                  _inkAnswer = text;
                  _agreementHint = null;
                });
              },
              onInkChanged: () {
                if (mounted) setState(() {});
              },
            ),
          );
        } else {
          inkPanel = _notebookKeyboardInput(_submitInk);
        }
        final showSummary = _answered;
        final isCorrect = _lastAnswerCorrect == true;

        Widget summaryPanel;
        if (!showSummary) {
          summaryPanel = const SizedBox.shrink();
        } else if (group != null) {
          summaryPanel = ClozeQuizExplanationPanel(
            group: group,
            wordEn: q.correctEn,
            wordKo: q.promptKo,
            isCorrect: isCorrect,
            metrics: metrics,
          );
        } else {
          summaryPanel = _buildSimpleWrongAnswerSummary(
            context,
            metrics: metrics,
            wordEn: q.correctEn,
            wordKo: q.promptKo,
            isCorrect: isCorrect,
            pos: q.pos,
            clozeSentence: q.clozeSentence,
            targetLemma: q.targetLemma,
          );
        }

        final prompt = Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: _buildClozePromptSection(
            context,
            l10n: l10n,
            q: q,
            streak: streak,
            metrics: metrics,
            isPhone: isPhone,
          ),
        );
        final answer = <Widget>[
          if (!_answered && !digitalInkSupported) inkPanel,
          if (showSummary)
            SizedBox(
              height: 220,
              child: group != null
                  ? summaryPanel
                  : SingleChildScrollView(child: summaryPanel),
            ),
          if (_agreementHint != null)
            Text(
              _agreementHint!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: WordNotebook.goldInk),
            ),
        ];
        final bottom = _buildClozeBottomBar(
          context,
          l10n: l10n,
          questionsLength: questionsLength,
          isPhone: isPhone,
          digitalInkSupported: digitalInkSupported,
        );
        final writing = !_answered && digitalInkSupported;
        final details = writing
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(child: inkPanel),
                  if (answer.isNotEmpty)
                    Flexible(child: ListView(children: answer)),
                ],
              )
            : ListView(children: answer);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: ListView(children: [prompt])),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: details),
                      ],
                    )
                  : writing
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 2, child: ListView(children: [prompt])),
                        Flexible(flex: 3, child: details),
                      ],
                    )
                  : ListView(children: [prompt, ...answer]),
            ),
            bottom,
          ],
        );
      },
    );
  }

  Widget _notebookKeyboardInput(Future<void> Function() submit) {
    return TextFormField(
      key: ValueKey('word-notebook-answer-$_index'),
      initialValue: _inkAnswer,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      decoration: const InputDecoration(
        labelText: '영어 답안',
        hintText: '영어로 답을 입력하세요',
        border: OutlineInputBorder(),
        filled: true,
      ),
      onChanged: (text) => setState(() {
        _inkAnswer = text;
        _agreementHint = null;
      }),
      onFieldSubmitted: (_) => submit(),
    );
  }

  TextStyle _notebookSecondary(
    BuildContext context, {
    double baseFontSize = 14,
    Color color = PaperTokens.inkMuted,
  }) =>
      quizSecondaryTextStyle(context, baseFontSize: baseFontSize, color: color);

  Widget _buildClozeBottomBar(
    BuildContext context, {
    required AppLocalizations l10n,
    required int questionsLength,
    required bool isPhone,
    required bool digitalInkSupported,
  }) {
    final ink = _clozeInkKey.currentState;

    // 답 제출 후에는 필기 도구 대신 전체 폭 「다음 문제」 바 (오답 시 버튼 유실 방지)
    if (_answered) {
      return SizedBox(
        width: double.infinity,
        child: StarBurstButton(
          onPressed: _next,
          expandWidth: true,
          padding: EdgeInsets.symmetric(vertical: isPhone ? 12 : 14),
          child: Text(
            _index + 1 >= questionsLength ? l10n.viewResults : l10n.nextProblem,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: isPhone ? 15 : 16,
            ),
          ),
        ),
      );
    }

    if (!digitalInkSupported) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: AnswerConfirmButton(
          label: l10n.wordClozeSubmitAnswer,
          enabled: _inkAnswer.trim().isNotEmpty,
          onPressed: _submitInk,
        ),
      );
    }
    return AnswerInkControlBar(
      paper: true,
      recognizing: ink?.recognizing ?? false,
      hasInk: ink?.hasInk ?? false,
      enabled: true,
      onRecognize: () async {
        await _clozeInkKey.currentState?.recognizeNow();
        if (mounted) setState(() {});
      },
      onClear: () {
        _clozeInkKey.currentState?.clear();
        setState(() {
          _inkAnswer = '';
          _agreementHint = null;
        });
      },
      trailing: AnswerConfirmButton(
        label: l10n.wordClozeSubmitAnswer,
        enabled: _inkAnswer.trim().isNotEmpty,
        onPressed: _submitInk,
        compact: true,
      ),
    );
  }

  Widget _buildClozePromptSection(
    BuildContext context, {
    required AppLocalizations l10n,
    required WordQuizQuestion q,
    required int? streak,
    required WordStudyMetrics metrics,
    required bool isPhone,
  }) {
    final showTranslation =
        !isPhone || _clozeTranslationExpanded || q.exampleKo == null;
    final translationToggle = q.exampleKo != null && isPhone
        ? TextButton.icon(
            onPressed: () => setState(
              () => _clozeTranslationExpanded = !_clozeTranslationExpanded,
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: metrics.sp(8),
                vertical: metrics.sp(4),
              ),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: Icon(
              showTranslation ? Icons.expand_less : Icons.translate_outlined,
              size: 18,
              color: PaperTokens.socialAccent,
            ),
            label: Text(
              showTranslation
                  ? l10n.wordClozeHideTranslation
                  : l10n.wordClozeShowTranslation,
              style: TextStyle(
                color: PaperTokens.socialAccent,
                fontSize: metrics.fs(12),
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.isWrongPoolMode) ...[
          Text(
            l10n.wordWrongPoolPrompt,
            style: _notebookSecondary(context, baseFontSize: 13),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: quizSpacing(context, 6)),
        ],
        if (widget.isWrongPoolMode && streak != null && _answered) ...[
          Text(
            streak >= WordWrongRepository.streakToRemove
                ? l10n.wordWrongPoolRemoved
                : l10n.wordWrongPoolStreakCount(
                    streak,
                    WordWrongRepository.streakToRemove,
                  ),
            style: _notebookSecondary(
              context,
              baseFontSize: 13,
              color: streak >= WordWrongRepository.streakToRemove
                  ? PaperTokens.correctInk
                  : WordNotebook.goldInk,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: quizSpacing(context, 6)),
        ],
        if (q.clozeSentence != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: ClozeSentenceText(
                  template: q.clozeSentence!,
                  answerWord: q.correctEn,
                  userAnswer: _inkAnswer,
                  answered: _answered,
                  isCorrect: _lastAnswerCorrect,
                  fontSize: metrics.fs(isPhone ? 17 : 19),
                ),
              ),
              if (translationToggle != null) ...[
                SizedBox(width: quizSpacing(context, 6)),
                translationToggle,
              ],
            ],
          ),
        if (q.exampleKo != null && showTranslation) ...[
          SizedBox(height: quizSpacing(context, 4)),
          Text(
            q.exampleKo!,
            style: TextStyle(
              color: PaperTokens.inkMuted,
              fontSize: metrics.fs(isPhone ? 10.5 : 11),
              height: 1.35,
            ),
            textAlign: TextAlign.left,
          ),
        ],
        SizedBox(height: quizSpacing(context, 6)),
        // 주관식: 정답 글자 수와 뜻을 한 행에 표시한다.
        Builder(
          builder: (context) {
            final n = ClozeBlankDisplay.letterCount(q.correctEn);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (n > 0) ...[
                  Text(
                    l10n.wordAnswerLetterCount(n),
                    style: TextStyle(
                      color: WordNotebook.goldInk.withValues(alpha: 0.95),
                      fontSize: metrics.fs(isPhone ? 14 : 15),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(width: quizSpacing(context, 10)),
                ],
                Expanded(
                  child: Text(
                    q.promptKo,
                    style: TextStyle(
                      color: PaperTokens.socialAccent,
                      fontSize: metrics.fs(12),
                      height: 1.35,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
              ],
            );
          },
        ),
        SizedBox(height: quizSpacing(context, 6)),
        PrepAdverbQuestionHint(
          lemma: q.targetLemma ?? q.correctEn,
          pos: q.pos,
          clozeSentence: q.clozeSentence,
          fontSize: metrics.fs(isPhone ? 11.5 : 12),
        ),
      ],
    );
  }

  /// 그룹 해설이 없을 때 간단 정답 표시 (오른쪽 정리)
  Widget _buildSimpleWrongAnswerSummary(
    BuildContext context, {
    required WordStudyMetrics metrics,
    required String wordEn,
    required String wordKo,
    bool isCorrect = false,
    String? pos,
    String? clozeSentence,
    String? targetLemma,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PaperTokens.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCorrect
              ? PaperTokens.correctInk.withValues(alpha: 0.35)
              : PaperTokens.wrongInk.withValues(alpha: 0.35),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(metrics.sp(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isCorrect ? '정답' : '정답 · 정리',
              style: TextStyle(
                color: isCorrect
                    ? PaperTokens.correctInk
                    : PaperTokens.wrongInk,
                fontSize: metrics.fs(12),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: metrics.sp(6)),
            Text(
              '$wordEn — $wordKo',
              style: TextStyle(
                color: PaperTokens.ink,
                fontSize: metrics.fs(14),
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
            SizedBox(height: metrics.sp(10)),
            PrepAdverbContrastCard(
              lemma: targetLemma ?? wordEn,
              pos: pos,
              clozeSentence: clozeSentence,
              metrics: metrics,
              compact: true,
            ),
          ],
        ),
      ),
    );
  }
}

Color _wordGradeColor(MathGrade grade) => switch (grade) {
  MathGrade.s => const Color(0xFFFFD54F),
  MathGrade.a => const Color(0xFF81C784),
  MathGrade.b => const Color(0xFF64B5F6),
  MathGrade.c => const Color(0xFFE57373),
};

class _WordWrongItem {
  const _WordWrongItem({
    required this.promptKo,
    required this.correctEn,
    required this.userAnswer,
  });

  final String promptKo;
  final String correctEn;
  final String userAnswer;
}

class _WordQuizScore {
  const _WordQuizScore({
    required this.totalCount,
    required this.correctCount,
    required this.totalElapsedMs,
    required this.averageMsPerQuestion,
    required this.timeScore,
    required this.accuracyScore,
    required this.totalScore,
    required this.grade,
  });

  final int totalCount;
  final int correctCount;
  final int totalElapsedMs;
  final double averageMsPerQuestion;
  final int timeScore;
  final int accuracyScore;
  final int totalScore;
  final MathGrade grade;
}

class _WordScoreRow extends StatelessWidget {
  const _WordScoreRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: AppTypography.statLabel(context)),
              ),
              Text(value, style: AppTypography.statValue(context)),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.white.withValues(alpha: 0.1),
          ),
      ],
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
