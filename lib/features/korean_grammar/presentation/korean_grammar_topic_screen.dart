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
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_catalog.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_memory.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_manuscripts.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_word_export.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_wrong_note.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_concept_book.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';

/// 개념 DualPane → 핵심 기억 → 암기 퀴즈 / 연습 객관식.
class KoreanGrammarTopicScreen extends ConsumerStatefulWidget {
  const KoreanGrammarTopicScreen({super.key, required this.levelId});

  final String levelId;

  @override
  ConsumerState<KoreanGrammarTopicScreen> createState() =>
      _KoreanGrammarTopicScreenState();
}

class _KoreanGrammarTopicScreenState
    extends ConsumerState<KoreanGrammarTopicScreen> {
  var _pageIndex = 0;
  var _practiceIndex = 0;
  int? _practiceSelected;
  var _practiceAnswered = false;
  var _starCharged = false;
  var _starChargeStarted = false;

  /// 별 저장(recordBest + 입구 화면 갱신)의 마지막 작업. 이탈 전에 기다린다.
  Future<void> _starSave = Future<void>.value();

  final Map<int, bool> _recordQuiz = {};
  final Map<int, bool> _recordPractice = {};

  /// 이번 풀이(시도)의 보기 배치. 다시 그리거나 앞뒤로 오가도 그대로이고,
  /// 끝까지 풀고 처음으로 돌아가는 새 시도에서만 다시 섞는다.
  List<SciencePredictItem>? _attemptItems;

  List<SciencePredictItem> get _practiceItems =>
      _attemptItems ??= KoreanGrammarPractice.attemptForLevelId(widget.levelId);

  bool get _isPractice {
    final level = KoreanGrammarForest.byId(widget.levelId);
    return level?.isQuiz ?? widget.levelId.endsWith('-P');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
  }

  LessonStage get _stage =>
      _isPractice ? LessonStage.practice : LessonStage.concept;

  Future<void> _chargeStar() async {
    if (!mounted || _starCharged || _starChargeStarted) return;
    final store = ref.read(lessonMasteryStoreProvider);
    final plan = lessonEntryPlan(
      store: store,
      track: LessonTrack.koreanGrammar,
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
      track: LessonTrack.koreanGrammar,
      levelId: widget.levelId,
      stage: _stage,
      category: StarLedgerCategory.koreanGrammar,
      labelKo: _isPractice ? '국어 문법 연습' : '국어 문법 개념',
    );
    if (ok) ref.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    if (ok) {
      setState(() => _starCharged = true);
    } else {
      _starChargeStarted = false;
    }
  }

  void _recordAnswer(bool correct, {bool practice = false, int total = 0}) {
    final memory = KoreanGrammarMemory.forTopic(
      KoreanGrammarForest.topicIdOf(widget.levelId),
    );
    final count = practice ? total : memory?.quizzes.length ?? 0;
    final index = practice
        ? _practiceIndex
        : _pageIndex - KoreanGrammarPages.forLevelId(widget.levelId).length - 1;
    if (index < 0 || index >= count) return;
    final answers = practice ? _recordPractice : _recordQuiz;
    answers[index] = correct;
    if (answers.length < count) return;
    final correctCount = answers.values.where((v) => v).length;
    final stars = practice
        ? LessonStarPolicy.starsFromAccuracy(
            correct: correctCount,
            total: count,
          )
        : LessonStarPolicy.starsFromWrongs(count - correctCount);
    final store = ref.read(lessonMasteryStoreProvider);
    final container = lessonContainerOf(context);
    final chapterKey = lessonChapterKey(
      LessonTrack.koreanGrammar,
      widget.levelId,
    );
    final stage = practice ? LessonStage.practice : LessonStage.concept;
    // 저장을 순서대로 이어 붙이고, 끝나면 store provider를 무효화해
    // 입구(국어 문법 맵)가 watch로 즉시 다시 그리게 한다.
    _starSave = _starSave.then((_) async {
      try {
        await store.recordBest(
          track: LessonTrack.koreanGrammar,
          chapterKey: chapterKey,
          stage: stage,
          stars: stars,
        );
      } catch (e) {
        debugPrint('korean grammar recordBest: $e');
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
        subject: 'korean',
        stageId: widget.levelId,
        correct: correctCount,
        total: count,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant KoreanGrammarTopicScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.levelId != widget.levelId) {
      _recordQuiz.clear();
      _recordPractice.clear();
      _attemptItems = null;
      _pageIndex = 0;
      _practiceIndex = 0;
      _practiceSelected = null;
      _practiceAnswered = false;
      _starCharged = false;
      _starChargeStarted = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
    }
  }

  Future<void> _leave() async {
    try {
      await _starSave;
    } catch (_) {}
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.koreanGrammar);
    }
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
    final level = KoreanGrammarForest.byId(widget.levelId);
    final title = level == null
        ? '국어 문법'
        : '${level.kindLabelKo} · ${level.titleKo}';
    final isPractice = _isPractice;
    final blueStars = ref.watch(gamificationRepositoryProvider).blueStars;
    final lessonCost = lessonEntryPlan(
      store: ref.watch(lessonMasteryStoreProvider),
      track: LessonTrack.koreanGrammar,
      levelId: widget.levelId,
      stage: _stage,
    ).cost;
    if (!_starCharged && lessonCost > 0 && blueStars < lessonCost) {
      return const StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: BlueStarDepletedPanel(
            homeRoute: AppRoutes.classroomKorean,
            leaveRoute: AppRoutes.koreanGrammar,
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
            if (koreanGrammarHasManuscript(widget.levelId))
              KoreanGrammarWordSaveButton(
                onPressed: () => showKoreanGrammarWordDialog(
                  context,
                  levelId: widget.levelId,
                ),
              ),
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
      pages: KoreanGrammarPages.forLevelId(widget.levelId),
      pageIndex: _pageIndex,
      onPageChanged: (i) => setState(() => _pageIndex = i),
      header: level?.subtitleKo ?? '국어 문법',
      pointsLabel: '외울 핵심',
      storyLabel: '풀어 읽기',
      onFinished: _leave,
      memory: KoreanGrammarMemory.forTopic(
        KoreanGrammarForest.topicIdOf(widget.levelId),
      ),
      onQuizResult: (correct) {
        _playAnswerSound(correct);
        _recordAnswer(correct);
      },
    );
  }

  Widget _practice() {
    final items = _practiceItems;
    final level = KoreanGrammarForest.byId(widget.levelId);
    return SciencePracticeBook(
      title: '${level?.kindLabelKo ?? '연습'} · ${level?.titleKo ?? '국어 문법'}',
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
              if (_practiceSelected != null && _practiceSelected != item.correctIndex) {
                unawaited(savePredictWrong('korean_grammar_mid', level?.titleKo ?? '국어 문법', item).catchError((Object _) {
                  if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                    const SnackBar(content: Text('오답 기록을 저장하지 못했어요.')),
                  );
                }));
              }
              _recordAnswer(
                _practiceSelected == item.correctIndex,
                practice: true,
                total: items.length,
              );
            }
            return;
          }
          if (_practiceIndex >= items.length - 1) {
            _practiceIndex = 0;
            _attemptItems = null;
          } else {
            _practiceIndex += 1;
          }
          _practiceSelected = null;
          _practiceAnswered = false;
        });
      },
    );
  }
}
