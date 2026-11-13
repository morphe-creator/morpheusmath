import 'package:morpheusmath/features/social/data/school_record_service.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_concept_notes.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_quiz_grading.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/features/history/presentation/history_concept_note_save.dart';
import 'package:morpheusmath/features/history/presentation/history_stage_result.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_concept_book.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';

class HistoryTopicScreen extends ConsumerStatefulWidget {
  const HistoryTopicScreen({super.key, required this.levelId});

  final String levelId;

  @override
  ConsumerState<HistoryTopicScreen> createState() => _HistoryTopicScreenState();
}

class _HistoryTopicScreenState extends ConsumerState<HistoryTopicScreen> {
  var _pageIndex = 0;
  var _practiceIndex = 0;
  int? _practiceSelected;
  var _practiceAnswered = false;
  var _showPracticeResult = false;
  var _starCharged = false;
  var _starChargeStarted = false;
  var _resultOpening = false;

  /// 별 저장(recordBest + 입구 화면 갱신)의 마지막 작업. 결과 화면·이탈은 이것을 기다린다.
  Future<void> _starSave = Future<void>.value();
  String? _boundLevelId;
  late List<SciencePredictItem> _practiceItems;
  ScienceMemoryPack? _memory;

  bool get _isPractice {
    final level = HistoryForest.byId(widget.levelId);
    return level?.isQuiz ?? widget.levelId.endsWith('-P');
  }

  @override
  void initState() {
    super.initState();
    _bindLevel(widget.levelId);
    WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
  }

  LessonStage get _stage =>
      _isPractice ? LessonStage.practice : LessonStage.concept;

  Future<void> _chargeStar() async {
    if (!mounted || _starCharged || _starChargeStarted) return;
    final store = ref.read(lessonMasteryStoreProvider);
    final plan = lessonEntryPlan(
      store: store,
      track: LessonTrack.history,
      levelId: widget.levelId,
      stage: _stage,
    );
    if (plan.cost <= 0) {
      setState(() => _starCharged = true);
      return;
    }
    if (ref.read(gamificationRepositoryProvider).blueStars < plan.cost) {
      return;
    }
    _starChargeStarted = true;
    final ok = await chargeLessonEntry(
      store: store,
      wallet: ref.read(gamificationRepositoryProvider),
      track: LessonTrack.history,
      levelId: widget.levelId,
      stage: _stage,
      category: StarLedgerCategory.historyLesson,
      labelKo: _isPractice ? '역사 연습' : '역사 개념',
    );
    if (ok) ref.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    if (ok) {
      setState(() => _starCharged = true);
    } else {
      _starChargeStarted = false;
    }
  }

  @override
  void didUpdateWidget(covariant HistoryTopicScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bindLevel(widget.levelId);
  }

  /// 보기 섞기는 단원을 열 때 한 번만. build마다 다시 섞으면 탭할 때마다 자리가 바뀐다.
  void _bindLevel(String levelId) {
    if (_boundLevelId == levelId) return;
    _boundLevelId = levelId;
    _recordQuiz.clear();
    _recordPractice.clear();
    _practiceItems = HistoryPractice.forLevelIdShuffled(levelId);
    _memory = HistoryMemory.forTopicShuffled(HistoryForest.topicIdOf(levelId));
    _pageIndex = 0;
    _practiceIndex = 0;
    _practiceSelected = null;
    _practiceAnswered = false;
    _showPracticeResult = false;
    _starCharged = false;
    _starChargeStarted = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
  }

  final Map<int, bool> _recordQuiz = {};
  final Map<int, bool> _recordPractice = {};

  void _captureHistoryWrong({
    required SciencePredictItem item,
    required int? pickedIndex,
    required bool correct,
  }) {
    final classroom = HistoryWrongClassroom.ofLevelId(widget.levelId);
    if (classroom == null) return;
    unawaited(
      ref.read(historyWrongRepositoryProvider).applyOne(
            classroom: classroom,
            item: item,
            pickedIndex: pickedIndex,
            correct: correct,
            levelId: widget.levelId,
          ),
    );
  }
  void _recordAnswer(bool correct, {bool practice = false, int total = 0}) {
    final memory = _memory;
    final count = practice ? total : memory?.quizzes.length ?? 0;
    final index = practice
        ? _practiceIndex
        : _pageIndex - HistoryPages.forLevelId(widget.levelId).length - 1;
    if (index < 0 || index >= count) return;
    final answers = practice ? _recordPractice : _recordQuiz;
    answers[index] = correct;
    if (answers.length < count) return;
    final correctCount = answers.values.where((v) => v).length;
    final isHighSchoolPractice = practice && widget.levelId.startsWith('HST1-');
    final stars = isHighSchoolPractice
        ? HistoryQuizGrading.starsFromWrongs(count - correctCount)
        : practice
        ? LessonStarPolicy.starsFromAccuracy(
            correct: correctCount,
            total: count,
          )
        : LessonStarPolicy.starsFromWrongs(count - correctCount);
    final store = ref.read(lessonMasteryStoreProvider);
    final container = lessonContainerOf(context);
    final chapterKey = lessonChapterKey(LessonTrack.history, widget.levelId);
    final stage = practice ? LessonStage.practice : LessonStage.concept;
    // 저장을 순서대로 이어 붙이고, 끝나면 store provider를 무효화해
    // 입구(역사학습소 맵)가 watch로 즉시 다시 그리게 한다.
    _starSave = _starSave.then((_) async {
      try {
        await store.recordBest(
          track: LessonTrack.history,
          chapterKey: chapterKey,
          stage: stage,
          stars: stars,
        );
      } catch (e) {
        debugPrint('history recordBest: $e');
      }
      try {
        container?.invalidate(lessonMasteryStoreProvider);
      } catch (_) {
        // 컨테이너가 이미 닫혔으면 무시.
      }
    });
    unawaited(
      recordSchoolLesson(
        ref,
        subject: 'history',
        stageId: widget.levelId,
        correct: correctCount,
        total: count,
      ),
    );
  }

  /// 진행 중인 별 저장이 끝날 때까지 기다린다. 결과 화면·이탈 전에 호출.
  Future<void> _flushStarSave() async {
    try {
      await _starSave;
    } catch (_) {}
  }

  Future<void> _showResultAfterStarSave() async {
    if (_resultOpening) return;
    _resultOpening = true;
    try {
      await _flushStarSave();
    } finally {
      _resultOpening = false;
    }
    if (!mounted) return;
    setState(() => _showPracticeResult = true);
  }

  Future<void> _leave() async {
    await _flushStarSave();
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.historyTraining);
    }
  }

  String? get _nextLevelId => HistoryForest.nextPlayableId(widget.levelId);

  Future<void> _goNextUnit() async {
    final nextId = _nextLevelId;
    if (nextId == null) {
      await _leave();
      return;
    }
    await _flushStarSave();
    if (!mounted) return;
    context.go('${AppRoutes.historyTopic}?levelId=$nextId');
  }

  void _playAnswerSound(bool correct) {
    final effectsEnabled = ref.read(soundEffectsEnabledProvider);
    if (!effectsEnabled) return;
    final sound = ref.read(quizSoundServiceProvider);
    if (correct) {
      unawaited(sound.playCorrect());
    } else {
      unawaited(sound.playWrong());
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = HistoryForest.byId(widget.levelId);
    final title = level == null
        ? '역사'
        : '${level.kindLabelKo} · ${level.titleKo}';
    final isPractice = _isPractice;
    final blueStars = ref.watch(gamificationRepositoryProvider).blueStars;
    final lessonCost = lessonEntryPlan(
      store: ref.watch(lessonMasteryStoreProvider),
      track: LessonTrack.history,
      levelId: widget.levelId,
      stage: _stage,
    ).cost;
    if (!_starCharged && lessonCost > 0 && blueStars < lessonCost) {
      return const StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: BlueStarDepletedPanel(
            homeRoute: AppRoutes.classroomHistory,
            leaveRoute: AppRoutes.historyTraining,
            kind: StarKind.blue,
            message: '개념 정리와 연습문제는 하늘 별이 필요합니다.\n'
                '만능별로 교환하거나 상점에서 충전하세요.',
          ),
        ),
      );
    }
    if (!_starCharged) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
    }

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.appBarTitle(context),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _leave,
          ),
          actions: [
            const WalletStarAppBarAction(focus: StarKind.blue),
            if (historyHasConceptNote(widget.levelId))
              HistoryConceptNoteButton(levelId: widget.levelId),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(
              scaledSpacing(
                context,
                deviceLayoutOf(context) == DeviceLayout.tablet ? 10 : 6,
              ),
            ),
            child: isPractice ? _practice() : _concept(level),
          ),
        ),
      ),
    );
  }

  Widget _concept(ScienceLevel? level) {
    return ScienceConceptBook(
      pages: HistoryPages.forLevelId(widget.levelId),
      pageIndex: _pageIndex,
      onPageChanged: (i) => setState(() => _pageIndex = i),
      header: level?.subtitleKo ?? '중등한국사',
      onFinished: _leave,
      onBackToList: _leave,
      onNextUnit: _goNextUnit,
      hasNextUnit: _nextLevelId != null,
      nextUnitLabel: HistoryForest.nextCtaLabel(widget.levelId),
      memory: _memory,
      onQuizResult: (correct) {
        _playAnswerSound(correct);
        _recordAnswer(correct);
      },
      onQuizAnswered: (item, selected, correct) {
        _captureHistoryWrong(
          item: item,
          pickedIndex: selected,
          correct: correct,
        );
      },
    );
  }

  Widget _practice() {
    final items = _practiceItems;
    final level = HistoryForest.byId(widget.levelId);
    if (_showPracticeResult && items.isNotEmpty) {
      final correct = _recordPractice.values.where((v) => v).length;
      final wrong = items.length - correct;
      return HistoryStageResult(
        title: '연습 · ${level?.titleKo ?? '역사'}',
        correct: correct,
        total: items.length,
        grade: HistoryQuizGrading.gradeFromWrongs(wrong),
        stars: HistoryQuizGrading.starsFromWrongs(wrong),
        onNextUnit: _goNextUnit,
        hasNextUnit: _nextLevelId != null,
        nextUnitLabel: HistoryForest.nextCtaLabel(widget.levelId),
        onBackToList: _leave,
      );
    }
    return SciencePracticeBook(
      title: '연습 · ${level?.titleKo ?? '역사'}',
      items: items,
      itemIndex: _practiceIndex,
      selected: _practiceSelected,
      answered: _practiceAnswered,
      onSelect: (i) {
        setState(() {
          if (_practiceAnswered) return;
          _practiceSelected = i;
        });
      },
      onPrev: () {
        setState(() {
          _practiceIndex = (_practiceIndex - 1).clamp(0, items.length - 1);
          _practiceSelected = null;
          _practiceAnswered = false;
        });
      },
      onNext: () {
        setState(() {
          if (!_practiceAnswered) {
            _practiceAnswered = true;
            if (items.isNotEmpty) {
              final item = items[_practiceIndex.clamp(0, items.length - 1)];
              _playAnswerSound(_practiceSelected == item.correctIndex);
              final practiceCorrect = _practiceSelected == item.correctIndex;
              _recordAnswer(
                practiceCorrect,
                practice: true,
                total: items.length,
              );
              _captureHistoryWrong(
                item: item,
                pickedIndex: _practiceSelected,
                correct: practiceCorrect,
              );
            }
            return;
          }
          if (_practiceIndex >= items.length - 1) {
            return;
          }
          _practiceIndex += 1;
          _practiceSelected = null;
          _practiceAnswered = false;
        });
      },
      onBackToList: _leave,
      onNextUnit: _goNextUnit,
      hasNextUnit: _nextLevelId != null,
      nextUnitLabel: HistoryForest.nextCtaLabel(widget.levelId),
      onShowResult: widget.levelId.startsWith('HST1-')
          ? _showResultAfterStarSave
          : null,
    );
  }
}
