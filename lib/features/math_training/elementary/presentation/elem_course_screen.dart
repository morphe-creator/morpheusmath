/// 초등 학년 과정 화면: 학기별로 대단원 노드 옆에 소단원 노드를 한 줄로 이어 두고,
/// 소단원 노드를 누르면 팝업에서 개념정리·유형 예제·연산·문장제 유형을 하나씩 진행한다.
/// 유형을 모두 통과하면 소단원 총괄평가가 열린다. 대단원 노드를 누르면 이어서 할 소단원 팝업이 열린다.
///
/// 트리 칸의 단원 id·단계 id·진도 키(`elem_course_v1`)는 바꾸지 않는다.
/// 앞 단계를 통과하지 않은 단계도 확인 뒤 열 수 있다(잠금은 안내만).
/// 호롱 포인트(수수께끼·다음 유형 힌트·단원 축하)는 [ElemHollong.points] 로 끈다.
///
/// 심화 사다리가 등록된 대단원([ElemAdvancedRegistry])은 줄 오른쪽에
/// `[응용 Lv 2] → [심화 Lv 3] → [최상위 Lv 4] → [대단원 평가]` 노드를 더 잇는다.
/// 레벨 노드는 ① 개념정리(호롱이 풀이 요령) ② 문제풀이를 고르는 시트를, 대단원 평가는 난이도(하 · 중 · 상, 20문제) 선택을 연다.
/// 기본 소단원 진도 · stage id · 하늘 별은 그대로이고, 심화 · 평가는 하늘 별을 쓰지 않는다.
///
/// 준비 개념([ElemPrereqChecklist])이 있는 대단원(초5~고2)은 노드 아래 「준비 n/m」 단추로 체크리스트를 연다.
/// 아직 시작하지 않은 대단원이 있으면 맵 위에 안내 띠를 한 번 보인다. 체크 상태는 `elem_prereq_v1` 키에만 저장한다.
library;

import 'dart:math' show Random;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart' show LearningPassDistributionNotice;
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_final_shard_rewards.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_lab_star.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_checklist.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_crystal_wallet.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_geo_unit_rewards.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_study_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_rewards.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_ai_unit_rewards.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_ai_core_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_unit_complete_rewards.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_approved_type_review.dart';
import '../data/h1_astra_batch_review.dart';
import 'h1_astra_review_screen.dart';
import '../data/middle_review_catalog.dart';
import '../data/middle_review_data.g.dart';
import 'middle_review_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/math_mock_sampler.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/math_mock_short_answer.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/math_range_mock_setup.dart';
import 'package:morpheusmath/core/exam/range_mock.dart';

import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_ladder_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/h1_movement_bonus_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_drill_source.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_ox_bank.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_stage_flow.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_drill_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_prereq_checklist_sheet.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_popup.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/templates/prereq/prereq_review_ask.dart';
import 'package:morpheusmath/core/learning_nudge/mid_exit_support_dialog.dart';

class ElemCourseScreen extends ConsumerStatefulWidget {
  const ElemCourseScreen({
    super.key,
    required this.grade,
    this.store,
    this.enableSound = true,
    this.initialUnitId,
    this.initialTreeId,
    this.h3AiOnly = false,
    this.subject,
    this.mapHeader,
    this.onMapBack,
    this.onPracticeCompleted,
  }) : assert(!h3AiOnly || grade == 12),
       assert(!h3AiOnly || subject == null);

  /// 5층 정보교실의 보조 입구. 학습소 화면·시험 범위만 좁힌다.
  final bool h3AiOnly;

  /// Limits visible units and mock-exam scope, without changing progress keys.
  final ElemHighSubject? subject;

  /// Optional navigation supplied by the classroom hosting this map.
  final Widget? mapHeader;
  final VoidCallback? onMapBack;
  final ValueChanged<String>? onPracticeCompleted;

  final int grade;
  final ElemProgressStore? store;
  final bool enableSound;

  /// 열자마자 이 대단원의 이어서 할 소단원 팝업을 연다(결과 화면 「아랫단계로」에서 온 경우).
  final String? initialUnitId;

  /// [initialUnitId] 와 함께 주면 그 대단원의 이 소단원 팝업을 연다(준비 개념 「배우러 가기」에서 온 경우).
  final String? initialTreeId;

  @override
  ConsumerState<ElemCourseScreen> createState() => _ElemCourseScreenState();
}

class _ElemCourseScreenState extends ConsumerState<ElemCourseScreen> {

  ElemProgressStore? _store;
  final _vScroll = ScrollController();
  final _hScroll = ScrollController();

  /// 한 회 문항 수(10·20·30). 기기에 저장한다.
  int get _count => _countOverride ?? _store?.questionCount ?? 10;
  int? _countOverride;
  static const _riddleHiddenKey = 'math_course_riddle_hidden';
  bool _riddleHidden = false;
  bool _riddleToggled = false;

  Future<void> _toggleRiddle() async {
    setState(() {
      _riddleToggled = true;
      _riddleHidden = !_riddleHidden;
    });
    final prefs = _prefsCache ?? await _prefs();
    await prefs.setBool(_riddleHiddenKey, _riddleHidden);
  }

  void _setCount(int n) {
    setState(() => _countOverride = n);
    _store?.setQuestionCount(n);
  }

  ElemGradeCourse? get _course => ElemCourses.forGrade(widget.grade);

  // Do not use this projection for progress, gates or rewards: those still
  // resolve against the canonical grade course, just like the main math entry.
  ElemGradeCourse? get _visibleCourse {
    final course = _course;
    final subject = widget.subject;
    if (course == null || (!widget.h3AiOnly && subject == null)) return course;
    assert(subject == null || subject.grade == course.grade);
    return ElemGradeCourse(
      grade: course.grade,
      units: [
        for (final unit in course.units)
          if (widget.h3AiOnly
              ? H3AiCoreExam.supports(unit.id)
              : subject!.unitIds.contains(unit.id))
            unit,
      ],
    );
  }

  Future<SharedPreferences> _prefs() async {
    SharedPreferences? fromRef;
    try {
      fromRef = ref.read(sharedPreferencesProvider);
    } catch (_) {
      // ProviderScope에 prefs가 없으면 기기(또는 테스트 목) 값을 쓴다.
    }
    return fromRef ?? await SharedPreferences.getInstance();
  }

  Future<_StarCtx> _starCtx() async {
    final prefs = await _prefs();
    final mastery = LessonMasteryStore(prefs);
    return _StarCtx(
      prefs: prefs,
      mastery: mastery,
      wallet: GamificationRepository(prefs),
      admin: ContentProgression.unlockAll(prefs),
      teacher: mastery.teacherToolsActive,
    );
  }

  int _entryCost(_StarCtx ctx, ElemTree tree, ElemLabEntryKind kind, {required bool alreadyOpened}) {
    return ElemLabStarPolicy.entryCost(
      kind: kind,
      treeOwned: ctx.mastery.ownsElemLabTree(tree.id),
      adminBypass: ctx.admin,
      teacherTools: ctx.teacher,
      alreadyOpened: alreadyOpened,
      firstFree: ElemLabStarPolicy.isFirstFreeTree(_course, tree.id),
    );
  }

  bool _conceptAlready(_StarCtx ctx, ElemTree tree) =>
      ctx.mastery.conceptCharged(tree.id) || (_store?.conceptSeen(tree.id) ?? false);

  bool _unitDrillWaived(_StarCtx ctx, ElemUnit unit) {
    if (ctx.admin) return true;
    return unit.trees.every(
      (t) =>
          ctx.mastery.ownsElemLabTree(t.id) ||
          ElemLabStarPolicy.isFirstFreeTree(_course, t.id),
    );
  }

  Future<bool> _charge({
    required int cost,
    required String labelKo,
    required String contentId,
    StarKind kind = StarKind.blue,
  }) async {
    if (cost <= 0) return true;
    final prefs = await _prefs();
    if (!mounted) return false;
    var wallet = GamificationRepository(prefs);
    if (wallet.starsOf(kind) < cost) {
      var recovered = false;
      try {
        ref.read(sharedPreferencesProvider);
        recovered = await WalletStarGate.ensureEnough(
          context: context,
          ref: ref,
          kind: kind,
          needed: cost,
        );
      } catch (_) {
        recovered = false;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${kind.labelKo}이 부족해요.')),
          );
        }
      }
      if (!recovered || !mounted) return false;
      wallet = GamificationRepository(await _prefs());
      if (wallet.starsOf(kind) < cost) return false;
    }
    final ok = await wallet.spendStars(
      kind,
      cost,
      category: StarLedgerCategory.mathLesson,
      labelKo: labelKo,
      contentId: contentId,
    );
    if (ok) {
      try {
        ref.invalidate(gamificationRepositoryProvider);
      } catch (_) {}
    }
    return ok;
  }

  Future<bool> _gate(
    ElemTree tree,
    ElemLabEntryKind kind, {
    required String label,
    String? stageId,
  }) async {
    final ctx = await _starCtx();
    if (!mounted) return false;
    final already = switch (kind) {
      ElemLabEntryKind.concept => _conceptAlready(ctx, tree),
      ElemLabEntryKind.practice ||
      ElemLabEntryKind.finalTest => _store?.passed(stageId ?? '') ?? false,
      ElemLabEntryKind.drill => false,
    };
    final cost = _entryCost(ctx, tree, kind, alreadyOpened: already);
    final ok = await _charge(cost: cost, labelKo: label, contentId: tree.id);
    if (ok && kind == ElemLabEntryKind.concept && cost > 0) {
      await ctx.mastery.markConceptCharged(tree.id);
    }
    return ok;
  }

  Future<bool> _gateUnitDrill(ElemUnit unit) async {
    final ctx = await _starCtx();
    if (!mounted) return false;
    final cost = _unitDrillWaived(ctx, unit)
        ? 0
        : (ctx.admin ? 0 : StarEconomy.elemLabPracticeBlueCost);
    return _charge(cost: cost, labelKo: '${unit.title} 연산 연습', contentId: unit.id);
  }

  Future<ElemLabStarOffer> _offerFor(ElemTree tree) async {
    final ctx = await _starCtx();
    final owned = ctx.mastery.ownsElemLabTree(tree.id);
    int cost(ElemLabEntryKind kind, bool already) =>
        _entryCost(ctx, tree, kind, alreadyOpened: already);
    return ElemLabStarOffer(
      owned: owned,
      passRedCost: StarEconomy.elemLabTreePassRedCost(widget.grade),
      redStars: ctx.wallet.redStars,
      adminBypass: ctx.admin,
      conceptCost: cost(ElemLabEntryKind.concept, _conceptAlready(ctx, tree)),
      oxCost: cost(ElemLabEntryKind.practice, _store?.passed(ElemConceptOx.stageId(tree.id)) ?? false),
      examplesCost: cost(ElemLabEntryKind.concept, _conceptAlready(ctx, tree)),
      stageCosts: [
        for (final stage in tree.stages)
          cost(ElemLabEntryKind.practice, _store?.passed(stage.id) ?? false),
      ],
      drillCost: cost(ElemLabEntryKind.drill, false),
      finalCost: cost(
        ElemLabEntryKind.finalTest,
        _store?.passed(ElemFinalAssessment.stageId(tree)) ?? false,
      ),
      onBuy: ctx.admin ? null : () => _buyTree(tree),
    );
  }

  Future<bool> _buyTree(ElemTree tree) async {
    final ctx = await _starCtx();
    if (!mounted) return false;
    if (ctx.admin || ctx.mastery.ownsElemLabTree(tree.id)) return true;
    final cost = StarEconomy.elemLabTreePassRedCost(widget.grade);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('mathTreePassDialog'),
        backgroundColor: EyChrome.paperCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: EyChrome.line),
        ),
        scrollable: true,
        title: elemMathText(
          '${tree.title} 학습 자유이용권',
          style: const TextStyle(color: EyChrome.ink, fontSize: 19, fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '만능별 $cost개로 이 소단원의 개념·연습·연산 연습·총괄평가를 별 소모 없이 이용할 수 있어요.\n\n'
              '현재 보유: 만능별 ${ctx.wallet.redStars}개',
              style: const TextStyle(color: EyChrome.ink, height: 1.45),
            ),
            const SizedBox(height: 10),
            const LearningPassDistributionNotice(ink: EyChrome.ink),
          ],
        ),
        actions: [
          OutlinedButton(
            style: elemOutlined(),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            style: elemFilled(),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('만능별 $cost개로 열기'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return false;
    if (ctx.wallet.redStars < cost) {
      var recovered = false;
      try {
        ref.read(sharedPreferencesProvider);
        recovered = await WalletStarGate.ensureEnough(
          context: context,
          ref: ref,
          kind: StarKind.red,
          needed: cost,
        );
      } catch (_) {
        recovered = false;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('만능별이 부족해요.')),
          );
        }
      }
      if (!recovered || !mounted) return false;
    }
    final prefs = await _prefs();
    if (!mounted) return false;
    final wallet = GamificationRepository(prefs);
    final mastery = LessonMasteryStore(prefs);
    final bought = await mastery.purchaseElemLabTree(
      treeId: tree.id,
      title: tree.title,
      grade: widget.grade,
      wallet: wallet,
    );
    if (bought) {
      try {
        ref.read(cloudSyncServiceProvider).pushTreePasses().ignore();
      } catch (_) {}
      try {
        ref.invalidate(gamificationRepositoryProvider);
      } catch (_) {}
      if (mounted) setState(() {});
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('만능별이 부족해요.')),
      );
    }
    return bought;
  }

  /// 맵을 그릴 때 쓰는 prefs(개발자 여부 · 학년 보상 판정). 처음 한 번 읽어 둔다.
  SharedPreferences? _prefsCache;

  @override
  void initState() {
    super.initState();
    _prefs().then((p) {
      if (mounted) {
        setState(() {
          _prefsCache = p;
          if (!_riddleToggled) _riddleHidden = p.getBool(_riddleHiddenKey) ?? false;
        });
      }
    });
    _store = widget.store;
    if (_store == null) {
      ElemProgressStore.open().then((s) {
        if (!mounted) return;
        setState(() => _store = s);
        _openInitialUnit();
      });
    } else {
      _openInitialUnit();
    }
  }

  var _initialOpened = false;

  /// [ElemCourseScreen.initialUnitId] 가 있으면 첫 화면이 그려진 뒤 그 대단원 팝업을 연다.
  void _openInitialUnit() {
    final id = widget.initialUnitId;
    if (id == null || _initialOpened) return;
    _initialOpened = true;
    ElemUnit? unit;
    for (final u in _course?.units ?? const <ElemUnit>[]) {
      if (u.id == id) unit = u;
    }
    if (unit == null) return;
    final target = unit;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openSubunit(target, _treeOrNext(target, widget.initialTreeId));
    });
  }

  @override
  void dispose() {
    _vScroll.dispose();
    _hScroll.dispose();
    super.dispose();
  }

  bool _passed(ElemStage s) => _store?.passed(s.id) ?? false;

  bool _treeDone(ElemTree t) => t.stages.every(_passed);

  bool _foundationDone(ElemUnit u) => u.trees.every(_treeDone);

  /// 표시용 별(0~3). 저장 키는 바꾸지 않고 기존 통과·개념 열람만 본다.
  /// 손대지 않은 단원은 null(빈 별 윤곽만), 일부 진행 1, 1순환 완료 2, 단원 전체 완료 3.
  int? _unitStars(ElemUnit u) {
    final seen = u.allTrees.any((t) => _store?.conceptSeen(t.id) ?? false);
    final anyPassed = u.allTrees.any((t) => t.stages.any(_passed));
    if (!seen && !anyPassed) return null;
    if (_foundationDone(u) && _treeDone(u.applied)) return 3;
    if (_foundationDone(u)) return 2;
    return 1;
  }

  Future<bool> _push(Widget screen) async {
    final r = await Navigator.of(context).push<Object?>(MaterialPageRoute<Object?>(builder: (_) => screen));
    if (mounted) setState(() {});
    return r == true;
  }

  void _rememberLast({ElemUnit? unit, ElemTree? tree, String activity = ''}) {
    final store = _store;
    if (store == null) return;
    final u = unit ?? (tree == null ? null : _course?.unitOfTree(tree.id));
    unawaited(
      store.saveLastLab(
        ElemLabRecent(
          grade: widget.grade,
          unitId: u?.id ?? '',
          treeId: tree?.id ?? '',
          activity: activity,
        ),
      ),
    );
  }

  /// 개념정리 → (유형 예제) → 연산 반복 첫 단계.
  Future<void> _openConcept(ElemTree tree) async {
    if (!await _gate(tree, ElemLabEntryKind.concept, label: '${tree.title} 개념 보기')) return;
    if (!mounted) return;
    _rememberLast(tree: tree, activity: '개념정리');
    final startedAt = DateTime.now();
    final done = await _push(ElemConceptScreen(
      title: tree.title,
      screens: tree.screens,
      finishLabel: tree.examples.isNotEmpty ? '유형 예제 보기' : '이 유형으로 연습',
    ));
    if (!mounted) return;
    if (!done) {
      await _midExitNudge(startedAt, completed: false, treeId: tree.id);
      return;
    }
    await _store?.markConceptSeen(tree.id);
    if (tree.examples.isNotEmpty) {
      await _openExamples(tree);
    } else {
      await _runPractice(tree, 0);
    }
  }

  Future<void> _openExamples(ElemTree tree) async {
    if (!await _gate(tree, ElemLabEntryKind.concept, label: '${tree.title} 유형 예제')) return;
    if (!mounted) return;
    _rememberLast(tree: tree, activity: '유형 예제');
    final startedAt = DateTime.now();
    final done = await _push(ElemConceptScreen(
      title: '${tree.title} 유형 예제',
      screens: tree.examples,
      finishLabel: '이 유형으로 연습',
    ));
    if (!mounted) return;
    if (done) {
      await _runPractice(tree, 0);
    } else {
      await _midExitNudge(startedAt, completed: false, treeId: tree.id);
    }
  }

  /// 학습을 끝내지 않고 나왔을 때, 간헐 규칙에 맞으면 아랫단원 추천 팝업을 띄운다.
  Future<void> _midExitNudge(
    DateTime startedAt, {
    required bool completed,
    String? treeId,
    String? unitId,
  }) async {
    if (completed || !mounted) return;
    await maybeShowMidExitSupportDialog(
      context,
      completed: completed,
      stayed: DateTime.now().difference(startedAt),
      recommendations: () => LowerContentMapper.forMath(treeId: treeId, unitId: unitId),
    );
  }

  /// 연습 화면이 다른 단계 번호를 돌려주면 이어서 연다.
  Future<void> _runPractice(ElemTree tree, int first, {bool skipFirstGuidance = false}) async {
    final unit = _course?.unitOfTree(tree.id);
    final wasDone = unit != null && _foundationDone(unit) && _treeDone(unit.applied);
    var goFinal = false;
    int? next = first;
    while (next != null && mounted) {
      final idx = next;
      final stage = tree.stages[idx];
      if (!await _gate(
        tree,
        ElemLabEntryKind.practice,
        label: '${tree.title} ${stage.title}',
        stageId: stage.id,
      )) {
        return;
      }
      if (!mounted) return;
      _rememberLast(tree: tree, activity: stage.title);
      final startedAt = DateTime.now();
      final exitFlag = LearningExitFlag();
      final r = await Navigator.of(context).push<Object?>(
        MaterialPageRoute<Object?>(
          builder: (_) => ElemPracticeScreen(
            tree: tree,
            stageIndex: idx,
            skipTypeGuidance: idx == first && skipFirstGuidance,
            exitFlag: exitFlag,
            store: _store,
            enableSound: widget.enableSound,
            questionCount: _count,
            offerFinalWhenDone: ElemFinalAssessment.exists(tree),
          ),
        ),
      );
      if (exitFlag.completed && unit != null) {
        widget.onPracticeCompleted?.call(unit.id);
      }
      _countOverride = null;
      if (mounted) setState(() {});
      next = r is int ? r : null;
      if (r is ElemGoFinal) {
        goFinal = true;
        break;
      }
      if (r is ElemGoUnit) {
        await _goUnit(r);
        return;
      }
      if (r == null && next == null && !exitFlag.completed) {
        await _midExitNudge(startedAt, completed: false, treeId: tree.id);
      }
    }
    // 유형을 모두 통과해 결과 화면에서 「총괄평가로」를 고르면 바로 이어서 연다.
    if (goFinal && mounted) await _openFinal(tree);
    if (!mounted || unit == null || wasDone || !ElemHollong.points) return;
    if (_foundationDone(unit) && _treeDone(unit.applied)) {
      await _showUnitDone(unit);
    }
  }

  Future<void> _showUnitDone(ElemUnit unit) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Theme(
        data: EyChrome.theme(Theme.of(ctx)),
        child: AlertDialog(
          backgroundColor: EyChrome.paperCard,
          content: Row(
            key: const ValueKey('elem-hollong-celebrate-dialog'),
            children: [
              const ElemHollongAvatar(size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '「${unit.title}」을 모두 해냈어요. 정말 잘했어요!',
                  style: const TextStyle(color: EyChrome.ink, fontSize: 18, fontWeight: FontWeight.w800, height: 1.35),
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              key: const ValueKey('elem-hollong-celebrate-ok'),
              style: elemFilled(),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('좋아요'),
            ),
          ],
        ),
      ),
    );
  }

  // Unscored, independently reviewed content-only entry. Existing
  // practice remains exactly as before. Completing review returns here.
  Future<bool> _middleReviewMenu(String title, List<MiddleReviewEntry> entries, String route, {required bool advanced}) async {
    if(entries.isEmpty) return true;
    while(mounted){
      final picked=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(
        title:Text(title),scrollable:true,
        content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          for(final e in entries) OutlinedButton(
            key:ValueKey('middle-entry-$route-${e.typeId}'),
            onPressed:()=>Navigator.of(ctx).pop(e.typeId),
            child:Text('① 유형정리 · ${e.title}')),
          const Text('유형정리는 무점수 학습이며 기존 진도와 별개입니다.'),
        ]),
        actions:[FilledButton(
          key:ValueKey('middle-existing-$route'),onPressed:()=>Navigator.of(ctx).pop('existing'),
          child:Text(advanced?'② 기존 학습·문제풀이':'② 문제풀이'))]));
      if(!mounted||picked==null)return false;
      if(picked=='existing')return true;
      final entry=entries.firstWhere((e)=>e.typeId==picked);
      final done=await _push(MiddleReviewScreen(entry:entry));
      if(!mounted)return false;
      if(!done)return false;
    }
    return false;
  }

  /// 유형은 앞선 유형의 통과 여부와 관계없이 시작할 수 있다.
  Future<void> _openStage(ElemTree tree, int i) async {
    if (!mounted) return;
    final stage = tree.stages[i];
    if(widget.grade==7||widget.grade==8||widget.grade==9){
      final middle=middleReviewCatalog.direct(grade:widget.grade,tree:tree.id,stage:stage.id,type:stage.typeId);
      if(!await _middleReviewMenu(stage.title,middle,stage.id,advanced:false)||!mounted)return;
    }
    final reviews = h1ReviewsForStage(stage.id);
    if (reviews.isEmpty) {
      await _runPractice(tree, i);
      return;
    }
    // Same existing stage; only the display-level entry choice is new.
    final pick = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(stage.title),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final review in reviews)
              OutlinedButton(
                key: ValueKey('elem-basic-review-${stage.id}-${review.code}'),
                onPressed: () => Navigator.of(ctx).pop(review.code),
                child: Text(reviews.length == 1
                    ? '① 유형정리'
                    : '① 유형정리 · ${review.title}'),
              ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: ValueKey('elem-basic-practice-${stage.id}'),
              onPressed: () => Navigator.of(ctx).pop('practice'),
              child: const Text('② 문제풀이'),
            ),
          ),
        ],
      ),
    );
    if (!mounted || pick == null) return;
    var skipGuidance = h1SkipLegacyGuidance(stage.id);
    if (pick != 'practice') {
      final review = reviews.firstWhere((r) => r.code == pick);
      final astra = h1AstraReviewFor(stage.id, review.code);
      final go = await _push(astra != null ? H1AstraReviewScreen(review: astra) : ElemConceptScreen(
        title: '${review.title} · ${review.difficulty} 유형정리',
        screens: review.screens,
        wrapChoices: true,
        useTreeRecap: false,
        finishLabel: '문제풀이 시작',
      ));
      if (!mounted || !go) return;
      // F2 is the introductory lesson. If PRM-1's F4 lesson was not
      // selected, preserve the existing adjacency-specific practice guide.
      if (review.code == 'F2') skipGuidance = false;
    }
    await _runPractice(tree, i, skipFirstGuidance: skipGuidance);
  }

  ElemFinalState _finalState(ElemTree t) {
    if (!ElemFinalAssessment.exists(t)) return ElemFinalState.none;
    if (_store?.passed(ElemFinalAssessment.stageId(t)) ?? false) return ElemFinalState.passed;
    return ElemFinalState.open;
  }

  /// 소단원 개념 OX 퀴즈(`<treeId>/ox`). 기존 `<treeId>/check` 키와 분리해 저장한다.
  Future<void> _openConceptOx(ElemTree tree) async {
    final bank = ElemConceptOxBank.of(tree.id);
    if (bank.isEmpty || !mounted) return;
    final oxId = ElemConceptOx.stageId(tree.id);
    if (!await _gate(
      tree,
      ElemLabEntryKind.practice,
      label: '${tree.title} ${ElemConceptOx.title}',
      stageId: oxId,
    )) {
      return;
    }
    if (!mounted) return;
    _rememberLast(tree: tree, activity: ElemConceptOx.title);
    final qCount = _count < bank.length ? _count : bank.length;
    final startedAt = DateTime.now();
    final exitFlag = LearningExitFlag();
    final r = await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => ElemPracticeScreen(
          tree: ElemConceptOx.treeFor(tree, bank),
          stageIndex: 0,
          store: _store,
          enableSound: widget.enableSound,
          skipTypeGuidance: true,
          questionCount: qCount,
          problemSet: (random) => ElemConceptOx.buildSet(bank, random, count: qCount),
          contentGrade: widget.grade,
          exitFlag: exitFlag,
        ),
      ),
    );
    _countOverride = null;
    if (mounted) setState(() {});
    if (r is ElemGoUnit && mounted) {
      await _goUnit(r);
      return;
    }
    if (!exitFlag.completed && mounted) {
      await _midExitNudge(startedAt, completed: false, treeId: tree.id);
    }
  }

  /// 소단원 총괄평가도 유형 완료와 관계없이 도전할 수 있다.
  Future<void> _openFinal(ElemTree tree) async {
    if (!ElemFinalAssessment.exists(tree) || !mounted) return;
    _rememberLast(tree: tree, activity: '총괄평가');
    final r = await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => ElemPracticeScreen(
          tree: ElemFinalAssessment.treeFor(tree),
          subunitShardContentGrade: widget.grade,
          stageIndex: 0,
          store: _store,
          enableSound: widget.enableSound,
          questionCount: _count,
        ),
      ),
    );
    _countOverride = null;
    if (mounted) setState(() {});
    if (r is ElemGoUnit && mounted) await _goUnit(r);
  }

  /// 결과 화면에서 고른 아랫단계 대단원으로 간다. 같은 학년이면 그 대단원 팝업을 바로 열고,
  /// 다른 학년이면 그 학년 과정 화면을 열어 같은 팝업을 띄운다.
  Future<void> _goUnit(ElemGoUnit go) async {
    if (!mounted) return;
    if (go.grade == widget.grade) {
      ElemUnit? unit;
      for (final u in _course?.units ?? const <ElemUnit>[]) {
        if (u.id == go.unitId) unit = u;
      }
      if (unit != null) await _openSubunit(unit, _treeOrNext(unit, go.treeId));
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ElemCourseScreen(
          grade: go.grade,
          store: _store,
          enableSound: widget.enableSound,
          initialUnitId: go.unitId,
          initialTreeId: go.treeId,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  /// 소단원의 연산 연습에 쓸 기존 연산 레벨(없으면 빈 목록 → 입구 숨김).
  List<String> _drillIdsOfTree(ElemTree t) =>
      t.cycle == ElemCycle.applied ? const [] : ElemDrillSource.usableIds(t.legacyLevelIds);

  /// 대단원의 연산 연습에 쓸 레벨: 1순환 소단원들의 연산 레벨을 모은다.
  List<String> _drillIdsOfUnit(ElemUnit u) =>
      ElemDrillSource.usableIds([for (final t in u.trees) ...t.legacyLevelIds]);

  Future<void> _openDrill(String recordId, String title, List<String> ids) async {
    if (ids.isEmpty || !mounted) return;
    ElemUnit? unit;
    final course = _course;
    if (course != null) {
      for (final u in course.units) {
        if (u.id == recordId) {
          unit = u;
          break;
        }
      }
    }
    final tree = course?.treeById(recordId);
    if (unit != null) {
      if (!await _gateUnitDrill(unit)) return;
    } else if (tree != null) {
      if (!await _gate(tree, ElemLabEntryKind.drill, label: '$title 연산 연습')) return;
    }
    if (!mounted) return;
    _rememberLast(unit: unit, tree: tree, activity: '연산 연습');
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => ElemDrillScreen(
          recordId: recordId,
          title: title,
          levelIds: ids,
          store: _store,
          enableSound: widget.enableSound,
          questionCount: _count,
        ),
      ),
    );
    _countOverride = null;
    if (mounted) setState(() {});
  }
  /// [treeId] 소단원(이 대단원에 있을 때), 없으면 이어서 할 소단원.
  ElemTree _treeOrNext(ElemUnit u, String? treeId) {
    if (treeId != null) {
      for (final t in u.allTrees) {
        if (t.id == treeId) return t;
      }
    }
    return _nextSubunit(u);
  }

  // ── 준비 개념 체크리스트 ──────────────────────────────────────────

  ElemPrereqChecklistStore? get _prereqStore {
    final p = _prefsCache;
    return p == null ? null : ElemPrereqChecklistStore(p);
  }

  /// 준비 개념 체크리스트를 연다. 「배우러 가기」는 그 소단원으로, 「이 단원 시작하기」는 이어서 할 소단원 팝업으로.
  Future<void> _openPrereq(ElemUnit unit) async {
    _prefsCache ??= await _prefs();
    if (!mounted) return;
    final pre = ElemPrereqChecklistStore(_prefsCache!);
    await pre.markBannerDone(unit.id);
    await PrereqAskStore(_prefsCache!).markAsked(unit.id);
    if (!mounted) return;
    final choice = await showElemPrereqChecklist(
      context: context,
      unit: unit,
      grade: widget.grade,
      store: pre,
    );
    if (!mounted) return;
    setState(() {});
    switch (choice) {
      case ElemPrereqGo(:final target):
        _rememberLast(unit: unit, activity: '준비 개념');
        await _goUnit(target.go);
      case ElemPrereqStart():
        await _openSubunit(unit, _nextSubunit(unit));
      case null:
        break;
    }
  }

  Widget? _prereqChip(ElemUnit unit) {
    final total = ElemPrereqChecklist.forUnit(unit.id).length;
    if (total == 0) return null;
    return ElemPrereqChip(
      unit: unit,
      known: _prereqStore?.knownCount(unit.id) ?? 0,
      total: total,
      onTap: () => _openPrereq(unit),
    );
  }

  /// 개념정리 「시작」: 준비 개념이 있는 대단원이면 호롱이가 먼저 「관련 개념을 복습하고 갈까요?」를 O/X 로 묻는다
  /// (대단원마다 한 번, 공용 템플릿 lib/templates/prereq). 예전 맵 위 노란 안내 띠를 대신한다.
  /// O → 준비 개념 체크리스트 → 「이 단원 시작하기」 · 닫기면 개념정리, 「배우러 가기」면 그 소단원으로(true 를 돌려준다).
  /// X → 바로 개념정리. 창 바깥을 누르면 아무것도 하지 않는다(다음에 다시 묻는다).
  Future<bool> _conceptWithPrereqAsk(ElemUnit unit, ElemTree tree) async {
    _prefsCache ??= await _prefs();
    if (!mounted) return true;
    final prefs = _prefsCache!;
    final pre = ElemPrereqChecklistStore(prefs);
    final ask = PrereqAskStore(prefs);
    final count = ElemPrereqChecklist.forUnit(unit.id).length;
    if (count == 0 || ask.asked(unit.id) || pre.allKnown(unit.id)) {
      await _openConcept(tree);
      return false;
    }
    final review = await showPrereqReviewAsk(context: context, unitId: unit.id, unitTitle: unit.title, count: count);
    if (!mounted || review == null) return false;
    await ask.markAsked(unit.id);
    await pre.markBannerDone(unit.id);
    if (!mounted) return true;
    if (!review) {
      await _openConcept(tree);
      return false;
    }
    final choice = await showElemPrereqChecklist(context: context, unit: unit, grade: widget.grade, store: pre);
    if (!mounted) return true;
    setState(() {});
    switch (choice) {
      case ElemPrereqGo(:final target):
        _rememberLast(unit: unit, activity: '준비 개념');
        await _goUnit(target.go);
        return true;
      case ElemPrereqStart():
      case null:
        await _openConcept(tree);
        return false;
    }
  }

  /// 대단원 노드를 눌렀을 때 이어서 열 소단원: 아직 다 못 한 첫 소단원, 없으면 응용·심화.
  ElemTree _nextSubunit(ElemUnit u) {
    for (final t in u.trees) {
      if (!_treeDone(t)) return t;
    }
    return u.applied;
  }

  bool _passedId(String id) => _store?.passed(id) ?? false;

  bool get _adminNow {
    final p = _prefsCache;
    return p != null && ContentProgression.unlockAll(p);
  }

  StarlightCrystalWallet? _crystalWalletOrNull() {
    try {
      return ref.read(starlightCrystalControllerProvider);
    } catch (_) {
      // ProviderScope에 prefs가 없으면(일부 테스트) 받음 표시만 생략한다.
      return null;
    }
  }

  /// 대단원 [unit]의 심화 노드(Lv 2~4) 칸.
  List<ElemAdvancedRow> _advancedRowsFor(ElemUnit unit, ElemAdvancedLadder ladder) {
    final crystals = _crystalWalletOrNull();
    return elemAdvancedRows(
      grade: widget.grade,
      unit: unit,
      ladder: ladder,
      passed: _passedId,
      admin: _adminNow,
      allowDirectEntry: true,
      claimed: (lv) =>
          crystals?.hasClaimed(StarlightCrystalRewards.advancedDedupeKey(lv, ladder.treeId)) ?? false,
      rewardEligible: GradeRewardPolicy.eligibleForId(_prefsCache, ladder.treeId),
      bestGrade: (lv) => _store?.bestGrade(ElemAdvanced.stageId(ladder.treeId, lv))?.label,
    );
  }

  /// 심화 레벨 노드: ① 개념정리(호롱이 풀이 요령) ② 문제풀이를 고르게 한다.
  /// 먼저 풀어야 하는 레벨은 없고 보상 기준은 바꾸지 않는다.
  Future<void> _openAdvancedLevel(ElemUnit unit, ElemAdvancedLadder ladder, int level) async {
    final step = ladder.step(level);
    final base = _course?.treeById(ladder.treeId);
    if (step == null || base == null || !mounted) return;
    _prefsCache ??= await _prefs();
    if (!mounted) return;
    final row = _advancedRowsFor(unit, ladder).firstWhere((r) => r.level.number == level);
    if((widget.grade==7||widget.grade==8||widget.grade==9)&&!row.locked){
      final route=ElemAdvanced.stageId(base.id,level);
      final middle=middleReviewCatalog.advanced(grade:widget.grade,unit:unit.id,
          tree:base.id,level:level,slots:step.typeTitles.length);
      if(!await _middleReviewMenu('${unit.title} · ${step.displayDifficulty ?? step.level.badge}',middle,route,advanced:true)||!mounted)return;
    }
    final guide = step.guideScreens;
    final plans = ElemAdvancedStudyCatalog.plans(unit.id, step);
    if (!row.locked && plans != null && !step.directTypeReview && plans.any((p) => p.coaching != null)) {
      _rememberLast(unit: unit, tree: base, activity: step.displayDifficulty ?? step.level.badge);
      await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) =>
        ElemAdvancedStudyScreen(base: base, step: step, plans: plans,
          store: _store, enableSound: widget.enableSound, practiceCount: _count,
          contentGrade: widget.grade,
          levelLabel: step.level.badgeForGrade(widget.grade),
          onAssessmentReward: (ok) => _claimAdvancedReward(ladder.treeId, step.level.number, ok))));
      if (mounted) setState(() {});
      return;
    }
    final pick = await showElemAdvancedLevelSheet(
      context: context,
      unitTitle: unit.title,
      row: row,
      step: step,
      lockedWhy: '',
      hasGuide: guide.isNotEmpty,
      hasTypeStudy: plans != null && !step.directTypeReview,
      directTypeReview: step.directTypeReview,
    );
    if (pick == null || !mounted) return;
    _rememberLast(unit: unit, tree: base, activity: step.displayDifficulty ?? step.level.badge);
    if (pick == ElemAdvancedEntry.types && plans != null && !row.locked && !step.directTypeReview) {
      await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) =>
        ElemAdvancedStudyScreen(base: base, step: step, plans: plans,
          store: _store, enableSound: widget.enableSound, practiceCount: _count,
          contentGrade: widget.grade,
          levelLabel: step.level.badgeForGrade(widget.grade),
          onAssessmentReward: (ok) => _claimAdvancedReward(ladder.treeId, step.level.number, ok))));
      if (mounted) setState(() {});
      return;
    }
    if (pick == ElemAdvancedEntry.concept) {
      final startedAt = DateTime.now();
      final go = await _push(ElemConceptScreen(
        title: '${unit.title} · ${step.displayDifficulty ?? step.level.badge} ${step.directTypeReview ? '유형정리' : '개념정리'}',
        screens: guide,
        wrapChoices: step.directTypeReview,
        useTreeRecap: !step.directTypeReview,
        finishLabel: row.locked ? '닫기' : '문제풀이 시작',
      ));
      if (!mounted) return;
      if (!go) {
        await _midExitNudge(startedAt, completed: false, unitId: unit.id, treeId: base.id);
        return;
      }
      if (row.locked) return;
    }
    await _runAdvancedPractice(unit, base, ladder, step);
  }

  Future<void> _runAdvancedPractice(
    ElemUnit unit,
    ElemTree base,
    ElemAdvancedLadder ladder,
    ElemAdvancedStep step,
  ) async {
    final level = step.level.number;
    final nextStep = ladder.step(level + 1);
    final startedAt = DateTime.now();
    final exitFlag = LearningExitFlag();
    final r = await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => ElemPracticeScreen(
          tree: ElemAdvanced.treeFor(base, step),
          skipTypeGuidance: step.directTypeReview,
          exitFlag: exitFlag,
          stageIndex: 0,
          store: _store,
          enableSound: widget.enableSound,
          questionCount: _count,
          onRunReward: (ok) => _claimAdvancedReward(ladder.treeId, level, ok),
          nextLevel: nextStep?.level.number,
          nextLevelLabel: nextStep == null ? null : '다음: ${nextStep.badgeForGrade(widget.grade)}',
        ),
      ),
    );
    _countOverride = null;
    if (mounted) setState(() {});
    if (r is ElemGoUnit && mounted) await _goUnit(r);
    // 통과 후 「다음 레벨」을 고르면 그 레벨 시트(개념정리 · 문제풀이)를 이어서 연다.
    if (r is ElemGoNextLevel && mounted) await _openAdvancedLevel(unit, ladder, r.level);
    if (r == null && !exitFlag.completed && mounted) {
      await _midExitNudge(startedAt, completed: false, unitId: unit.id, treeId: base.id);
    }
  }

  /// 심화 Lv 3·4 최초 클리어 보상(별빛 결정). 받았으면 결과 화면 배지 글을 돌려준다.
  /// 내 학년보다 아래 학년 콘텐츠면 지급하지 않고 「복습 전용」 안내를 돌려준다.
  Future<String?> _claimAdvancedReward(String treeId, int level, bool passed) async {
    try {
      final prefs = await _prefs();
      return await ElemAdvancedRewards.claim(
        prefs: prefs,
        crystals: ref.read(starlightCrystalControllerProvider.notifier),
        treeId: treeId,
        level: level,
        passed: passed,
      );
    } catch (_) {
      return null;
    }
  }

  Set<ElemExamDifficulty> _examPassed(ElemAdvancedLadder ladder) => {
        for (final d in ElemExamDifficulty.values)
          if (_passedId(ElemUnitExam.stageId(ladder.treeId, d))) d,
      };

  /// 대단원 평가는 난이도(하 · 중 · 상)를 고르면 바로 시작한다.
  Future<void> _openUnitExam(ElemUnit unit, ElemAdvancedLadder ladder) async {
    final base = _course?.treeById(ladder.treeId);
    if (base == null || !mounted) return;
    _prefsCache ??= await _prefs();
    if (!mounted) return;
    if (H3AiCoreExam.supports(unit.id)) {
      final corePassed = _passedId(H3AiCoreExam.stageId(base.id));
      final core = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          key: const ValueKey('h3-ai-assessment-picker'),
          title: Text('${unit.title} · 대단원 평가'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  key: const ValueKey('h3-ai-pick-core'),
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(corePassed ? '내신 필수 · 통과' : '내신 필수 · 20문제'),
                ),
                const Text('2022 개정 핵심 범위로 출제해요. 별빛 보상은 없어요.'),
                const SizedBox(height: 12),
                OutlinedButton(
                  key: const ValueKey('h3-ai-pick-enrichment'),
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('선택 심화 · 하 · 중 · 상'),
                ),
                const Text('기존 대단원 평가예요. 필수·응용이 섞이며 기존 진도와 보상은 그대로예요.'),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('닫기')),
          ],
        ),
      );
      if (core == null || !mounted) return;
      if (core) {
        _rememberLast(unit: unit, tree: base, activity: H3AiCoreExam.title);
        final result = await Navigator.of(context).push<Object?>(
          MaterialPageRoute<Object?>(
            builder: (_) => ElemPracticeScreen(
              tree: H3AiCoreExam.treeFor(unit, base),
              stageIndex: 0,
              store: _store,
              enableSound: widget.enableSound,
              questionCount: H3AiCoreExam.questionCount,
            ),
          ),
        );
        if (mounted) setState(() {});
        if (result is ElemGoUnit && mounted) await _goUnit(result);
        return;
      }
    }
    final crystals = _crystalWalletOrNull();
    final passed = _examPassed(ladder);
    final picked = await showElemUnitExamPicker(
      context: context,
      unitTitle: unit.title,
      locked: false,
      rewardBlocked: !GradeRewardPolicy.eligibleForId(_prefsCache, ladder.treeId),
      options: [
        for (final d in ElemExamDifficulty.values)
          ElemExamOption(
            difficulty: d,
            passed: passed.contains(d),
            claimed: crystals?.hasClaimed(StarlightCrystalRewards.unitExamDedupeKey(d.id, ladder.treeId)) ?? false,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    final d = picked;
    _rememberLast(unit: unit, tree: base, activity: '${ElemUnitExam.title} ${d.labelKo}');
    final r = await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => ElemPracticeScreen(
          tree: ElemUnitExam.treeFor(unit, ladder, base, d),
          stageIndex: 0,
          store: _store,
          enableSound: widget.enableSound,
          questionCount: ElemUnitExam.questionCount,
          onRunReward: (ok) => _claimExamRewardWithAi(ladder.treeId, d, ok),
        ),
      ),
    );
    if (mounted) setState(() {});
    if (r is ElemGoUnit && mounted) await _goUnit(r);
  }

  /// 고3 기하 단원 완료 보상 훅(h3_geo_unit_rewards.dart): 기존 대단원 평가 보상을 그대로 받은 뒤,
  /// 기하 단원(이차곡선 · 평면벡터 · 공간도형과 공간좌표)을 중 · 상으로 처음 통과하면 호롱의 구슬을 더 준다(단원별 한 번).
  Future<String?> _claimExamRewardWithGeo(String treeId, ElemExamDifficulty d, bool passed) async {
    final base = await _claimExamReward(treeId, d, passed);
    if (!H3GeoUnitRewards.covers(treeId) || !mounted) return base;
    try {
      final prefs = await _prefs();
      if (!mounted) return base;
      final geoNote = await H3GeoUnitRewards.claimUnitClear(
        treeId: treeId,
        passed: passed && d != ElemExamDifficulty.low,
        earnOrb: ref.read(horongOrbControllerProvider.notifier).earn,
        eligible: GradeRewardPolicy.eligible(prefs, GradeRewardPolicy.contentGradeOfId(treeId)),
      );
      return H3GeoUnitRewards.join(base, geoNote);
    } catch (_) {
      return base;
    }
  }
  /// 고3 인공지능 수학 단원 완료 보상 훅(h3_ai_unit_rewards.dart): 기존 대단원 평가 보상(미적분Ⅱ · 기하 훅 포함)을 그대로 받은 뒤,
  /// 인공지능 수학 단원을 중 · 상으로 처음 통과하면 호롱의 구슬(+ 공용 플레이 아이템, 인벤토리가 생기면)을 더 준다(단원별 한 번).
  Future<String?> _claimExamRewardWithAi(String treeId, ElemExamDifficulty d, bool passed) async {
    final base = await _claimExamRewardWithGeo(treeId, d, passed);
    if (!H3AiUnitRewards.covers(treeId) || !mounted) return base;
    try {
      final prefs = await _prefs();
      if (!mounted) return base;
      final aiNote = await H3AiUnitRewards.claimUnitClear(
        treeId: treeId,
        passed: passed && d != ElemExamDifficulty.low,
        earnOrb: ref.read(horongOrbControllerProvider.notifier).earn,
        eligible: GradeRewardPolicy.eligible(prefs, GradeRewardPolicy.contentGradeOfId(treeId)),
      );
      return H3AiUnitRewards.join(base, aiNote);
    } catch (_) {
      return base;
    }
  }

  Future<String?> _claimExamReward(String treeId, ElemExamDifficulty d, bool passed) async {
    try {
      final prefs = await _prefs();
      final base = await ElemAdvancedRewards.claimExam(
        prefs: prefs,
        crystals: ref.read(starlightCrystalControllerProvider.notifier),
        treeId: treeId,
        difficulty: d,
        passed: passed,
      );
      // 대단원 완료(평가 중 · 상 첫 통과) → 호롱의 구슬 + 공용 플레이 아이템 드랍(미적분Ⅱ 단원만, elem_unit_complete_rewards.dart).
      final extra = await ElemUnitCompleteRewards.onExamFinished(
        treeId: treeId,
        difficultyId: d.id,
        passed: passed,
        eligible: (id) => GradeRewardPolicy.eligibleForId(prefs, id),
        earnOrb: ref.read(horongOrbControllerProvider.notifier).earn,
      );
      return ElemUnitCompleteRewards.merge(base, extra);
    } catch (_) {
      return null;
    }
  }

  /// 소단원 팝업을 열고, 고른 유형을 하고 오면 다시 팝업으로 돌아온다(닫기를 누를 때까지).
  Future<void> _openSubunit(ElemUnit unit, ElemTree tree) async {
    while (true) {
      if (!mounted) return;
      _rememberLast(unit: unit, tree: tree);
      final offer = await _offerFor(tree);
      if (!mounted) return;
      final choice = await showElemSubunitPopup(
        context: context,
        unit: unit,
        tree: tree,
        store: _store,
        unitDone: _foundationDone(unit) && _treeDone(unit.applied),
        drillAvailable: _drillIdsOfTree(tree).isNotEmpty,
        starOffer: offer,
        finalShardNote: ElemFinalAssessment.exists(tree)
            ? ElemFinalShardRewards.mapNote(_prefsCache, widget.grade, ElemFinalAssessment.stageId(tree))
            : null,
      );
      if (choice == null || !mounted) return;
      await Future<void>.delayed(Duration.zero);
      if (!mounted) return;
      switch (choice.step) {
        case ElemSubunitStep.concept:
          if (await _conceptWithPrereqAsk(unit, tree)) return;
        case ElemSubunitStep.oxQuiz:
          await _openConceptOx(tree);
        case ElemSubunitStep.examples:
          await _openExamples(tree);
        case ElemSubunitStep.stage:
          await _openStage(tree, choice.index);
        case ElemSubunitStep.finalTest:
          await _openFinal(tree);
        case ElemSubunitStep.legacy:
          await context.push<Object?>('${AppRoutes.mathQuiz}?levelId=${tree.legacyLevelIds.first}&count=10');
        case ElemSubunitStep.quickDrill:
          await _openDrill(tree.id, tree.title, _drillIdsOfTree(tree));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = _visibleCourse;
    if (course == null) {
      return ElemPageScaffold(
        title: elemCourseTitle(widget.grade),
        body: const Center(
          child: Text('이 학년은 준비 중이에요.', style: TextStyle(color: EyChrome.ink, fontSize: 20)),
        ),
      );
    }
    final riddle = ElemHollong.points && !widget.h3AiOnly
        ? elemTodaysRiddle(course, passed: (id) => _store?.passed(id) ?? false)
        : null;
    return ElemPageScaffold(
      title: widget.h3AiOnly
          ? '고3 인공지능 수학'
          : '${widget.subject?.label ?? elemCourseTitle(course.grade)} · 개념정리와 연산',
      onBack: widget.onMapBack,
      trailing: TextButton.icon(
        key: const ValueKey('math-range-mock-open'),
        onPressed: course.units.isEmpty ? null : () => _openRangeMock(course),
        icon: const Icon(Icons.assignment_outlined, size: 18),
        label: const Text('모의시험'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.mapHeader case final header?) header,
          _toolbar(hasRiddle: riddle != null),
          if (!_riddleHidden && riddle != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ElemRiddleBanner(
                pick: riddle,
                onStart: () => _openStage(riddle.tree, riddle.stageIndex),
              ),
            ),
          Expanded(child: _treeMap(course)),
        ],
      ),
    );
  }

  Future<void> _openRangeMock(ElemGradeCourse course) async {
    final pools = <String, MathMockPool>{};
    final seed = Random().nextInt(1 << 30);
    MathMockPool poolFor(Set<String> ids, MathMockFormat format) {
      final idKey = '${format.name}:${(ids.toList()..sort()).join('|')}';
      // Long range editing should not retain a separate bank for every earlier combination.
      if (pools.length >= 10 && !pools.containsKey(idKey)) pools.remove(pools.keys.first);
      return pools.putIfAbsent(
        idKey,
        () => MathMockPool.sample(
          units: course.units,
          unitIds: {for (final unit in course.units)
            if (unit.trees.any((tree) => ids.contains(tree.id))) unit.id},
          treeIds: ids,
          random: Random(seed),
          selectItem: format == MathMockFormat.written
              ? mathMockShortAnswer
              : (item) => item.choices != null && !item.isOx ? item : null,
        ),
      );
    }
    final selection = await showMathRangeMockSetup(
      context,
      groups: [
        for (final unit in course.units)
          if (unit.trees.any((tree) => tree.stages.isNotEmpty))
            MathMockScopeGroup(
              id: unit.id,
              label: '${unit.term}학기 · ${unit.title}',
              subunits: [
                for (final tree in unit.trees)
                  if (tree.stages.isNotEmpty) MockUnit(id: tree.id, label: tree.title),
              ],
            ),
      ],
      capacity: (ids, format) => poolFor(ids, format).capacity,
    );
    if (!mounted || selection == null) return;
    final quota = selection.quota;
    final items = poolFor(selection.treeIds, selection.format).pick({
      for (final band in MockBand.values) band: quota.forBand(band),
    });
    if (items == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('선택한 난이도별 문항 수를 중복 없이 채울 수 없어요. 범위를 넓히거나 문항 수를 줄여 주세요.'),
      ));
      return;
    }

    final prefix = course.grade <= 6 ? '초' : course.grade <= 9 ? '중' : '고';
    final suffix = widget.subject == null ? '' : '-${widget.subject!.name}';
    final id = '$prefix-range-mock-${course.grade}$suffix';
    final tree = ElemTree(
      id: id,
      title: widget.subject?.label ?? elemCourseTitle(course.grade),
      cycle: ElemCycle.foundation,
      achievementCodes: const [],
      summary: '선택한 범위의 모의시험',
      screens: const [],
      stages: [MathMockStage(
        id: '$id/exam',
        items: items,
        secondsPerQuestion: 60,
      )],
    );
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ElemPracticeScreen(
          tree: tree,
          stageIndex: 0,
          questionCount: items.length,
          mockGrade: course.grade,
          enableSound: false,
        ),
      ),
    );
  }

  Widget _toolbar({required bool hasRiddle}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ElemCountPicker(value: _count, onChanged: _setCount, compact: true),
          if (hasRiddle)
            TextButton(
              key: const ValueKey('elem-riddle-toggle'),
              onPressed: _toggleRiddle,
              child: Text(_riddleHidden ? '수수께끼 보이기' : '수수께끼 숨기기'),
            ),
          Text(
            '90% 이상 맞히면 통과(${[for (final n in ElemCountPicker.options) '$n문제 ${ElemPassPolicy.needFor(n)}개'].join(' · ')})',
            style: const TextStyle(
              color: EyChrome.inkSoft,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _treeMap(ElemGradeCourse course) {
    final term1 = course.unitsForTerm(1);
    final term2 = course.unitsForTerm(2);
    return KeyedSubtree(
      key: const ValueKey('elem-unit-list'),
      child: LayoutBuilder(
        builder: (context, c) {
          final row1 = _termWidthOf(term1);
          final row2 = _termWidthOf(term2);
          final canvasW = [c.maxWidth, row1, row2].reduce((a, b) => a > b ? a : b);
          return Scrollbar(
            controller: _vScroll,
            thumbVisibility: true,
            child: SingleChildScrollView(
              key: const ValueKey('elem-unit-tree-v-scroll'),
              controller: _vScroll,
              scrollDirection: Axis.vertical,
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
              child: Scrollbar(
                controller: _hScroll,
                thumbVisibility: true,
                notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                child: SingleChildScrollView(
                  key: const ValueKey('elem-unit-tree-h-scroll'),
                  controller: _hScroll,
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: canvasW, minHeight: c.maxHeight),
                    child: KeyedSubtree(
                      key: const ValueKey('elem-unit-tree'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (term1.isNotEmpty) _termLane(1, term1),
                          if (term1.isNotEmpty && term2.isNotEmpty) const SizedBox(height: 22),
                          if (term2.isNotEmpty) _termLane(2, term2),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// 대단원 한 줄의 너비: 대단원 노드 + (소단원 노드 + 응용·심화 노드) 줄.
  double _unitRowWidth(ElemUnit u) =>
      16 +
      ElemUnitMapNode.width +
      (u.trees.length + 1) * (ElemChainLink.width + ElemSubunitNode.width) +
      (_drillIdsOfUnit(u).isEmpty ? 0 : ElemChainLink.width + ElemSubunitNode.width) +
      _advancedNodeCount(u) * (ElemChainLink.width + ElemSubunitNode.width);

  /// 대단원 줄 오른쪽에 붙는 심화 노드 수(Lv 2~4 + 대단원 평가). 사다리가 없으면 0.
  int _advancedNodeCount(ElemUnit u) {
    final ladder = ElemAdvancedRegistry.forUnit(u.id);
    return ladder == null ? 0 : ladder.steps.length + 1 + (u.id == 'h1-movement' ? 1 : 0);
  }

  double _termWidthOf(List<ElemUnit> units) =>
      units.fold<double>(0, (m, u) => _unitRowWidth(u) > m ? _unitRowWidth(u) : m);

  Widget _termLane(int term, List<ElemUnit> units) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: ElemPaneLabel('$term학기'),
        ),
        for (var i = 0; i < units.length; i++) _unitRow(units[i], i + 1),
      ],
    );
  }

  /// 대단원 노드 → 소단원 노드 … → 응용·심화 노드를 한 줄로 잇는다.
  Widget _unitRow(ElemUnit unit, int index) {
    final ladder = ElemAdvancedRegistry.forUnit(unit.id);
    return Padding(
      key: ValueKey('elem-unit-row-${unit.id}'),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElemUnitMapNode(
            id: unit.id,
            title: unit.title,
            index: index,
            stars: _unitStars(unit),
            onTap: () => _openSubunit(unit, _nextSubunit(unit)),
            prereq: _prereqChip(unit),
          ),
          for (var i = 0; i < unit.trees.length; i++) ...[
            const ElemChainLink(),
            _subunitNode(unit, unit.trees[i], '${i + 1}'),
          ],
          const ElemChainLink(),
          _subunitNode(unit, unit.applied, ladder == null ? '심화' : '2순환'),
          if (_drillIdsOfUnit(unit).isNotEmpty) ...[
            const ElemChainLink(),
            ElemDrillNode(
              nodeKey: ValueKey('elem-drill-${unit.id}'),
              subtitle: _drillSubtitle(unit.id),
              onTap: () => _openDrill(unit.id, unit.title, _drillIdsOfUnit(unit)),
            ),
          ],
          if (ladder != null) ...[
            for (final row in _advancedRowsFor(unit, ladder)) ...[
              const ElemChainLink(),
              ElemAdvancedMapNode(
                unitId: unit.id,
                row: row,
                onTap: () => _openAdvancedLevel(unit, ladder, row.level.number),
              ),
              if (unit.id == 'h1-movement' && row.level == ElemAdvancedLevel.top) ...[
                const ElemChainLink(),
                SizedBox(
                  width: ElemSubunitNode.width,
                  child: TextButton(
                    key: const ValueKey('elem-bonus-h1-movement'),
                    onPressed: !row.passed ? null : () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(builder: (_) => const H1MovementBonusScreen()),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(row.passed ? Icons.games_outlined : Icons.lock_outline),
                        const Text('보너스 게임', textAlign: TextAlign.center),
                        Text(row.passed ? '선택 활동' : '심화 Lv2 통과 후', textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ],
            ],
            const ElemChainLink(),
            ElemUnitExamMapNode(
              unitId: unit.id,
              locked: false,
              splitAiCore: H3AiCoreExam.supports(unit.id),
              passed: _examPassed(ladder),
              onTap: () => _openUnitExam(unit, ladder),
            ),
          ],
        ],
      ),
    );
  }

  String _drillSubtitle(String id) {
    final r = _store?.drill(id);
    return r == null ? '단원 전체' : '최고 ${r.correct}/${r.count} · ${r.averageSeconds.toStringAsFixed(1)}초';
  }

  Widget _subunitNode(ElemUnit unit, ElemTree tree, String label) {
    final applied = tree.cycle == ElemCycle.applied;
    return ElemSubunitNode(
      nodeKey: ValueKey('elem-subunit-${tree.id}'),
      label: label,
      title: applied ? (ElemAdvancedRegistry.hasUnit(unit.id) ? '기본 마무리' : '응용·심화') : tree.title,
      passed: tree.stages.where(_passed).length,
      total: tree.stages.length,
      finalState: _finalState(tree),
      applied: applied,
      onTap: () => _openSubunit(unit, tree),
    );
  }


}

class _StarCtx {
  const _StarCtx({
    required this.prefs,
    required this.mastery,
    required this.wallet,
    required this.admin,
    required this.teacher,
  });

  final SharedPreferences prefs;
  final LessonMasteryStore mastery;
  final GamificationRepository wallet;
  final bool admin;
  final bool teacher;
}
