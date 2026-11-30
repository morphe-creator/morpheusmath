/// 초등 학년 과정 화면: 학기별로 대단원 노드 옆에 소단원 노드를 한 줄로 이어 두고,
/// 소단원 노드를 누르면 팝업에서 개념정리·유형 예제·연산·문장제 유형을 하나씩 진행한다.
/// 유형을 모두 통과하면 소단원 총괄평가가 열린다. 대단원 노드를 누르면 이어서 할 소단원 팝업이 열린다.
///
/// 트리 칸의 단원 id·단계 id·진도 키(`elem_course_v1`)는 바꾸지 않는다.
/// 앞 단계를 통과하지 않은 단계도 확인 뒤 열 수 있다(잠금은 안내만).
/// 호롱 포인트(수수께끼·다음 유형 힌트·단원 축하)는 [ElemHollong.points] 로 끈다.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_lab_star.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_drill_source.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_drill_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_popup.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

class ElemCourseScreen extends ConsumerStatefulWidget {
  const ElemCourseScreen({
    super.key,
    required this.grade,
    this.store,
    this.enableSound = true,
    this.initialUnitId,
  });

  final int grade;
  final ElemProgressStore? store;
  final bool enableSound;

  /// 열자마자 이 대단원의 이어서 할 소단원 팝업을 연다(결과 화면 「아랫단계로」에서 온 경우).
  final String? initialUnitId;

  @override
  ConsumerState<ElemCourseScreen> createState() => _ElemCourseScreenState();
}

class _ElemCourseScreenState extends ConsumerState<ElemCourseScreen> {
  static const _nodeW = 116.0;
  static const _nodeStackH = 92.0;

  ElemProgressStore? _store;
  final _vScroll = ScrollController();
  final _hScroll = ScrollController();

  /// 한 회 문항 수(10·20·30). 기기에 저장한다.
  int get _count => _countOverride ?? _store?.questionCount ?? 10;
  int? _countOverride;

  void _setCount(int n) {
    setState(() => _countOverride = n);
    _store?.setQuestionCount(n);
  }

  ElemGradeCourse? get _course => ElemCourses.forGrade(widget.grade);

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
        title: Text('${tree.title} 트리 이용권'),
        content: Text(
          '만능별 $cost개로 이 소단원의 개념·연습·연산 연습·총괄평가를 별 소모 없이 이용할 수 있어요.\n\n'
          '현재 보유: 만능별 ${ctx.wallet.redStars}개',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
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

  @override
  void initState() {
    super.initState();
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
      if (mounted) _openSubunit(target, _nextSubunit(target));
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

  Future<bool> _confirmLocked(String why) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Theme(
        data: EyChrome.theme(Theme.of(ctx)),
        child: AlertDialog(
          backgroundColor: EyChrome.paperCard,
          content: Text(why, style: const TextStyle(color: EyChrome.ink, fontSize: 18, fontWeight: FontWeight.w700)),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  key: const ValueKey('elem-lock-cancel'),
                  style: elemOutlined(),
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('돌아가기'),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  key: const ValueKey('elem-lock-go'),
                  style: elemFilled(),
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('그래도 해 보기'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return ok ?? false;
  }

  Future<bool> _push(Widget screen) async {
    final r = await Navigator.of(context).push<Object?>(MaterialPageRoute<Object?>(builder: (_) => screen));
    if (mounted) setState(() {});
    return r == true;
  }

  /// 개념정리 → (유형 예제) → 연산 반복 첫 단계.
  Future<void> _openConcept(ElemTree tree) async {
    if (!await _gate(tree, ElemLabEntryKind.concept, label: '${tree.title} 개념 보기')) return;
    if (!mounted) return;
    final done = await _push(ElemConceptScreen(
      title: tree.title,
      screens: tree.screens,
      finishLabel: tree.examples.isNotEmpty ? '유형 예제 보기' : '이 유형으로 연습',
    ));
    if (!done || !mounted) return;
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
    final done = await _push(ElemConceptScreen(
      title: '${tree.title} 유형 예제',
      screens: tree.examples,
      finishLabel: '이 유형으로 연습',
    ));
    if (done && mounted) await _runPractice(tree, 0);
  }

  /// 연습 화면이 다른 단계 번호를 돌려주면 이어서 연다.
  Future<void> _runPractice(ElemTree tree, int first) async {
    final unit = _course?.unitOfTree(tree.id);
    final wasDone = unit != null && _foundationDone(unit) && _treeDone(unit.applied);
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
      final r = await Navigator.of(context).push<Object?>(
        MaterialPageRoute<Object?>(
          builder: (_) => ElemPracticeScreen(
            tree: tree,
            stageIndex: idx,
            store: _store,
            enableSound: widget.enableSound,
            questionCount: _count,
          ),
        ),
      );
      _countOverride = null;
      if (mounted) setState(() {});
      next = r is int ? r : null;
      if (r is ElemGoUnit) {
        await _goUnit(r);
        return;
      }
    }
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

  String? _lockReason(ElemUnit unit, ElemTree tree, int i) {
    if (tree.cycle == ElemCycle.applied && !_foundationDone(unit)) {
      return '「${unit.title}」 기초 연산(1순환)을 다 통과하면 열리는 응용·심화예요. 그래도 해 볼까요?';
    }
    if (i > 0 && !_passed(tree.stages[i - 1])) {
      return '앞 단계 「${tree.stages[i - 1].title}」를 아직 통과하지 않았어요. 그래도 해 볼까요?';
    }
    return null;
  }

  /// 유형 하나를 연다. 잠겨 있으면 확인을 받고, 확인에서 돌아섰으면 true.
  Future<bool> _openStage(ElemUnit unit, ElemTree tree, int i) async {
    final why = _lockReason(unit, tree, i);
    if (why != null && !await _confirmLocked(why)) return true;
    if (!mounted) return false;
    await _runPractice(tree, i);
    return false;
  }

  bool _finalOpen(ElemTree t) => ElemFinalAssessment.unlocked(t, (id) => _store?.passed(id) ?? false);

  ElemFinalState _finalState(ElemTree t) {
    if (!ElemFinalAssessment.exists(t)) return ElemFinalState.none;
    if (_store?.passed(ElemFinalAssessment.stageId(t)) ?? false) return ElemFinalState.passed;
    return _finalOpen(t) ? ElemFinalState.open : ElemFinalState.locked;
  }

  /// 소단원 총괄평가: 그 소단원 유형을 모두 통과하면 열린다(잠금은 안내만).
  Future<void> _openFinal(ElemTree tree) async {
    if (!ElemFinalAssessment.exists(tree)) return;
    if (!_finalOpen(tree) &&
        !await _confirmLocked('「${tree.title}」 유형을 모두 통과하면 열리는 총괄평가예요. 그래도 해 볼까요?')) {
      return;
    }
    if (!mounted) return;
    final r = await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => ElemPracticeScreen(
          tree: ElemFinalAssessment.treeFor(tree),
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
      if (unit != null) await _openSubunit(unit, _nextSubunit(unit));
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ElemCourseScreen(
          grade: go.grade,
          store: _store,
          enableSound: widget.enableSound,
          initialUnitId: go.unitId,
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
  /// 대단원 노드를 눌렀을 때 이어서 열 소단원: 아직 다 못 한 첫 소단원, 없으면 응용·심화.
  ElemTree _nextSubunit(ElemUnit u) {
    for (final t in u.trees) {
      if (!_treeDone(t)) return t;
    }
    return u.applied;
  }

  /// 소단원 팝업을 열고, 고른 유형을 하고 오면 다시 팝업으로 돌아온다(닫기를 누를 때까지).
  Future<void> _openSubunit(ElemUnit unit, ElemTree tree) async {
    while (true) {
      if (!mounted) return;
      final offer = await _offerFor(tree);
      if (!mounted) return;
      final choice = await showElemSubunitPopup(
        context: context,
        unit: unit,
        tree: tree,
        store: _store,
        stageLocked: (i) => _stageLocked(unit, tree, i),
        unitDone: _foundationDone(unit) && _treeDone(unit.applied),
        showHint: _firstHintTreeId(unit) == tree.id,
        drillAvailable: _drillIdsOfTree(tree).isNotEmpty,
        starOffer: offer,
      );
      if (choice == null || !mounted) return;
      await Future<void>.delayed(Duration.zero);
      if (!mounted) return;
      switch (choice.step) {
        case ElemSubunitStep.concept:
          await _openConcept(tree);
        case ElemSubunitStep.examples:
          await _openExamples(tree);
        case ElemSubunitStep.stage:
          await _openStage(unit, tree, choice.index);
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
    final course = _course;
    if (course == null) {
      return ElemPageScaffold(
        title: elemCourseTitle(widget.grade),
        body: const Center(
          child: Text('이 학년은 준비 중이에요.', style: TextStyle(color: EyChrome.ink, fontSize: 20)),
        ),
      );
    }
    return ElemPageScaffold(
      title: '${elemCourseTitle(course.grade)} · 개념정리와 연산',
      right: '1순환 기초 → 2순환 응용·심화',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _toolbar(),
          if (ElemHollong.points) _riddleBanner(),
          Expanded(child: _treeMap(course)),
        ],
      ),
    );
  }

  Widget _toolbar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
      child: Row(
        children: [
          ElemCountPicker(value: _count, onChanged: _setCount),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '90% 이상 맞히면 통과(${[for (final n in ElemCountPicker.options) '$n문제 ${ElemPassPolicy.needFor(n)}개'].join(' · ')})',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: EyChrome.inkSoft, fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _riddleBanner() {
    final course = _course;
    if (course == null) return const SizedBox.shrink();
    final pick = elemTodaysRiddle(course, passed: (id) => _store?.passed(id) ?? false);
    if (pick == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ElemRiddleBanner(
        pick: pick,
        onStart: () => _openStage(pick.unit, pick.tree, pick.stageIndex),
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
      _nodeW +
      (u.trees.length + 1) * (ElemChainLink.width + ElemSubunitNode.width) +
      (_drillIdsOfUnit(u).isEmpty ? 0 : ElemChainLink.width + ElemSubunitNode.width);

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
    return Padding(
      key: ValueKey('elem-unit-row-${unit.id}'),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _UnitNode(
            unit: unit,
            index: index,
            stars: _unitStars(unit),
            onTap: () => _openSubunit(unit, _nextSubunit(unit)),
          ),
          for (var i = 0; i < unit.trees.length; i++) ...[
            const ElemChainLink(),
            _subunitNode(unit, unit.trees[i], '${i + 1}'),
          ],
          const ElemChainLink(),
          _subunitNode(unit, unit.applied, '심화'),
          if (_drillIdsOfUnit(unit).isNotEmpty) ...[
            const ElemChainLink(),
            ElemDrillNode(
              nodeKey: ValueKey('elem-drill-${unit.id}'),
              subtitle: _drillSubtitle(unit.id),
              onTap: () => _openDrill(unit.id, unit.title, _drillIdsOfUnit(unit)),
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
      title: applied ? '응용·심화' : tree.title,
      passed: tree.stages.where(_passed).length,
      total: tree.stages.length,
      finalState: _finalState(tree),
      applied: applied,
      onTap: () => _openSubunit(unit, tree),
    );
  }

  bool _stageLocked(ElemUnit unit, ElemTree tree, int i) {
    return (tree.cycle == ElemCycle.applied && !_foundationDone(unit)) ||
        (i > 0 && !_passed(tree.stages[i - 1]));
  }

  bool _showNextHint(ElemUnit unit, ElemTree tree) {
    if (tree.stages.isEmpty) return false;
    if (tree.cycle == ElemCycle.applied && !_foundationDone(unit)) return true;
    return tree.stages.asMap().keys.any((i) => !_passed(tree.stages[i]) && _stageLocked(unit, tree, i));
  }

  String? _firstHintTreeId(ElemUnit unit) {
    for (final t in unit.allTrees) {
      if (_showNextHint(unit, t)) return t.id;
    }
    return null;
  }

}

class _UnitNode extends StatelessWidget {
  const _UnitNode({
    required this.unit,
    required this.index,
    required this.stars,
    required this.onTap,
  });

  final ElemUnit unit;
  final int index;
  final int? stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final filled = stars ?? 0;
    final done = stars == 3;
    final ring = done ? EyChrome.seal : EyChrome.line;
    return SizedBox(
      width: _ElemCourseScreenState._nodeW,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('elem-unit-${unit.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              SizedBox(
                width: _ElemCourseScreenState._nodeW,
                height: _ElemCourseScreenState._nodeStackH,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      key: ValueKey('elem-unit-circle-${unit.id}'),
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: EyChrome.paperCard.withValues(alpha: done ? 0.7 : 1),
                        border: Border.all(color: ring, width: done ? 3 : 1.5),
                      ),
                      child: done
                          ? const Icon(Icons.check_rounded, color: EyChrome.seal, size: 30)
                          : Text(
                              '$index',
                              style: const TextStyle(
                                color: EyChrome.seal,
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                              ),
                            ),
                    ),
                    Positioned(
                      top: 0,
                      child: Row(
                        key: ValueKey('elem-unit-stars-${unit.id}'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            Icon(
                              i < filled ? Icons.star_rounded : Icons.star_border_rounded,
                              size: 13,
                              color: const Color(0xFFE0A106),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                unit.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: EyChrome.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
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
