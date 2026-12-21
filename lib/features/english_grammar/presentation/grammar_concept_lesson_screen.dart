/// 영문법 호롱이 설명 수업 화면(2026-12-17, 장휘님 t3823u).
///
/// 흐름: 인트로(왜 이 문법이 필요할까?) → 장면별 왼쪽 「기억할 개념」 보드 + 오른쪽 호롱 대화
/// → [별도 화면] 개념 O/X → [별도 화면] 개념 객관식 → 기존 영작 연습(compose/complete).
/// 개념 대화는 공용 스텝 개념 틀, 퀴즈는 공용 O/X · 실전 화면(두 번 터치 확정 · 해설 탭 · 글자 크기)을 쓴다.
/// 진도 · 별 · 숙제 처리는 기존 개념 화면(GrammarTheoryScreen)과 같다.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/english_grammar/data/lessons/grammar_lesson_registry.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_lesson_spec.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_concept_board.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_lesson_plan.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

class GrammarConceptLessonScreen extends ConsumerStatefulWidget {
  const GrammarConceptLessonScreen({super.key, required this.levelId});

  final String levelId;

  @override
  ConsumerState<GrammarConceptLessonScreen> createState() => _GrammarConceptLessonScreenState();
}

class _GrammarConceptLessonScreenState extends ConsumerState<GrammarConceptLessonScreen> {
  late final GrammarLessonSpec _spec = grammarLessonFor(widget.levelId)!;
  late final ElemLessonPlan _plan = grammarLessonPlan(_spec);
  var _starCharged = false;
  var _starChargeStarted = false;
  var _quizRunning = false;

  @override
  void initState() {
    super.initState();
    registerGrammarBoardPage();
    WidgetsBinding.instance.addPostFrameCallback((_) => _chargeConceptStar());
  }

  Future<void> _chargeConceptStar() async {
    if (!mounted || _starCharged || _starChargeStarted) return;
    final store = ref.read(lessonMasteryStoreProvider);
    final plan = lessonEntryPlan(
      store: store,
      track: LessonTrack.enGrammar,
      levelId: widget.levelId,
      stage: LessonStage.concept,
    );
    if (plan.cost <= 0) {
      setState(() => _starCharged = true);
      return;
    }
    if (ref.read(gamificationRepositoryProvider).blueStars < plan.cost) return;
    _starChargeStarted = true;
    final ok = await chargeLessonEntry(
      store: store,
      wallet: ref.read(gamificationRepositoryProvider),
      track: LessonTrack.enGrammar,
      levelId: widget.levelId,
      stage: LessonStage.concept,
      category: StarLedgerCategory.enGrammar,
      labelKo: '영어 문법 개념',
    );
    if (ok) ref.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    if (ok) {
      setState(() => _starCharged = true);
    } else {
      _starChargeStarted = false;
    }
  }

  /// 개념 O/X → 개념 객관식을 각각 별도 화면으로 띄운다. 둘 다 끝내면 개념 완료 처리.
  Future<void> _runConceptQuiz() async {
    if (_quizRunning) return;
    _quizRunning = true;
    try {
      final nav = Navigator.of(context);
      var oxDone = false;
      await nav.push<void>(
        MaterialPageRoute<void>(
          builder: (_) => AssessmentScreen(
            key: const ValueKey('grammar-concept-ox'),
            unit: '영문법 · ${_spec.title}',
            heading: '개념 O/X · 영작 전에 개념부터 확인해요',
            mode: AssessmentMode.ox,
            items: grammarOxItems(_spec),
            subjectAccent: kGrammarAccent,
            subjectBadge: '영문법',
            exitLabel: '개념 객관식으로',
            onCompleted: (_, _) => oxDone = true,
          ),
        ),
      );
      if (!mounted || !oxDone) return;
      var choiceDone = false;
      await nav.push<void>(
        MaterialPageRoute<void>(
          builder: (_) => AssessmentScreen(
            key: const ValueKey('grammar-concept-choice'),
            unit: '영문법 · ${_spec.title}',
            heading: '개념 객관식 · 개념을 정확히 골라요',
            mode: AssessmentMode.practice1,
            items: grammarChoiceItems(_spec),
            subjectAccent: kGrammarAccent,
            subjectBadge: '영문법',
            exitLabel: '영작 연습으로',
            onCompleted: (_, _) => choiceDone = true,
          ),
        ),
      );
      if (!mounted || !choiceDone) return;
      await _completeTheory();
    } finally {
      _quizRunning = false;
    }
  }

  Future<void> _completeTheory() async {
    final container = lessonContainerOf(context);
    await ref.read(grammarScoreRepositoryProvider).markTheoryComplete(widget.levelId);
    await ref.read(lessonMasteryStoreProvider).recordBest(
          track: LessonTrack.enGrammar,
          chapterKey: lessonChapterKey(LessonTrack.enGrammar, widget.levelId),
          stage: LessonStage.concept,
          stars: 3,
        );
    try {
      container?.invalidate(grammarScoreRepositoryProvider);
      container?.invalidate(lessonMasteryStoreProvider);
    } catch (error) {
      debugPrint('GrammarConceptLessonScreen.invalidate: $error');
    }
    ref.read(cloudSyncServiceProvider).schedulePush();
    await ref.read(assignmentRepositoryProvider).checkOpenAssignmentsAndNotify(
          stageId: widget.levelId,
          subject: 'grammar',
          score: 100,
        );
    if (!mounted) return;
    final next = grammarPracticeAfter(widget.levelId);
    if (next != null) {
      context.pushReplacement('${AppRoutes.grammarTraining}/practice?levelId=${next.id}');
      return;
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final blueStars = ref.watch(gamificationRepositoryProvider).blueStars;
    final lessonCost = lessonEntryPlan(
      store: ref.watch(lessonMasteryStoreProvider),
      track: LessonTrack.enGrammar,
      levelId: widget.levelId,
      stage: LessonStage.concept,
    ).cost;
    if (!_starCharged && lessonCost > 0 && blueStars < lessonCost) {
      return const StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: BlueStarDepletedPanel(
            homeRoute: AppRoutes.classroomEnglish,
            leaveRoute: AppRoutes.grammarTraining,
            kind: StarKind.blue,
            message: '개념 정리와 연습문제는 하늘 별이 필요합니다.\n'
                '만능별로 교환하거나 상점에서 충전하세요.',
          ),
        ),
      );
    }
    return ElemStepConceptView(
      key: ValueKey('grammar-concept-lesson-${widget.levelId}'),
      title: _spec.title,
      plan: _plan,
      finishLabel: '개념 퀴즈 풀기',
      onFinish: _runConceptQuiz,
      showRightScale: false,
      koreanSteps: true,
      wideChoices: true,
      wrapChoices: true,
      twoTapConfirm: true,
      accumulateDialogue: true,
    );
  }
}

/// 개념 노드 다음에 이어지는 영작 연습 노드(같은 묶음의 -P, 없으면 다음 본줄기 연습).
GrammarLevel? grammarPracticeAfter(String theoryLevelId) {
  final levels = grammarBasicUnit1Levels;
  final idx = levels.indexWhere((l) => l.id == theoryLevelId);
  if (idx < 0) return null;
  final cur = levels[idx];
  final practiceId = '${cur.familyId}-P';
  for (final cand in levels) {
    if (cand.id == practiceId && cand.isPractice) return cand;
  }
  for (var i = idx + 1; i < levels.length; i++) {
    final cand = levels[i];
    if (cand.branchFromUnitIndex != null) continue;
    if (cand.isPractice && cand.unitIndex > cur.unitIndex) return cand;
  }
  return null;
}
