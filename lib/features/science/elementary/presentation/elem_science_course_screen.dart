/// 초등 과학 한 학년의 단원 트리(수학 새 학습소 과정 화면과 같은 연결 방식).
///
/// 단원 노드 → 개념 탐색 → 미니게임 → 연습 트리들 → 단원 확인 평가를
/// [ElemChainLink]로 한 줄에 잇는다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/elem_science_adapter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_progress.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_concept_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_minigame_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_practice_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_mission_screen.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ElemScienceCourseScreen extends ConsumerStatefulWidget {
  const ElemScienceCourseScreen({
    super.key,
    required this.course,
    this.focusUnitId,
  });

  final ElemScienceCourse course;

  /// 최근 학습 단원이면 해당 줄이 보이도록 스크롤한다.
  final String? focusUnitId;

  @override
  ConsumerState<ElemScienceCourseScreen> createState() =>
      _ElemScienceCourseScreenState();
}

class _ElemScienceCourseScreenState
    extends ConsumerState<ElemScienceCourseScreen> {
  static const _nodeW = 116.0;
  static const _nodeStackH = 92.0;

  ElemScienceProgress? _progress;
  final _hScroll = ScrollController();
  final _vScroll = ScrollController();

  ElemScienceCourse get course => widget.course;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _hScroll.dispose();
    _vScroll.dispose();
    super.dispose();
  }

  Future<SharedPreferences> _prefs() async {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      return prefs;
    } catch (_) {
      // 시험처럼 설정 저장소가 없으면 기기 기본값을 쓴다.
    }
    return SharedPreferences.getInstance();
  }

  Future<void> _load() async {
    final p = ElemScienceProgress(await _prefs());
    if (mounted) setState(() => _progress = p);
  }

  Future<void> _record(
    ElemScienceUnit unit,
    ElemSciStage stage,
    int stars, [
    String? treeId,
  ]) async {
    final p = _progress ?? ElemScienceProgress(await _prefs());
    await p.record(ElemScienceProgress.stageId(unit, stage, treeId), stars);
    await p.rememberLast(course.grade, unit.id);
    if (mounted) setState(() => _progress = p);
  }

  Route<void> _route(Widget child) =>
      MaterialPageRoute<void>(builder: (_) => child);

  Future<void> _open(ElemScienceUnit unit, Widget screen) async {
    // 학습 자유이용권(초등 단원 60 · 전단원 1단원 할인). 맛보기 1단원 · 이미 시작한 단원은 바로 연다.
    final started =
        _progress?.isDone(
          ElemScienceProgress.stageId(unit, ElemSciStage.concept),
        ) ??
        false;
    final ok = await ensureLearningPassUnit(
      context,
      subject: LearningPassSubjects.elemScience(course.grade),
      unitId: unit.id,
      started: started,
      accent: Color(unit.accent),
    );
    if (!ok || !mounted) return;
    await _progress?.rememberLast(course.grade, unit.id);
    if (!mounted) return;
    await Navigator.of(context).push(_route(screen));
    if (mounted) unawaited(_load());
  }

  Widget _concept(ElemScienceUnit unit) => ElemScienceConceptScreen(
    unit: unit,
    onFinished: () {
      unawaited(_record(unit, ElemSciStage.concept, 3));
      Navigator.of(context).pushReplacement(_route(_game(unit)));
    },
  );

  Widget _game(ElemScienceUnit unit) => ElemScienceMiniGameScreen(
    unit: unit,
    onFinished: (s) => unawaited(_record(unit, ElemSciStage.game, s)),
    onGoPractice: () => Navigator.of(
      context,
    ).pushReplacement(_route(_tree(unit, unit.trees.first))),
  );

  Widget _tree(ElemScienceUnit unit, ElemScienceTree t) =>
      ElemSciencePracticeScreen(
        unit: unit,
        wrongNoteSubject: LearningPassSubjects.elemScience(course.grade).id,
        tree: t,
        onFinished: (s) => unawaited(_record(unit, ElemSciStage.tree, s, t.id)),
      );

  Widget _check(ElemScienceUnit unit) => ElemSciencePracticeScreen(
    unit: unit,
    wrongNoteSubject: LearningPassSubjects.elemScience(course.grade).id,
    tree: unit.checkTree,
    isCheck: true,
    onFinished: (s) => unawaited(_record(unit, ElemSciStage.check, s)),
  );

  /// 단원 원을 누르면 아직 안 한 첫 단계로 간다.
  void _openNext(ElemScienceUnit unit) {
    final p = _progress;
    bool done(ElemSciStage s, [String? id]) =>
        p?.isDone(ElemScienceProgress.stageId(unit, s, id)) ?? false;
    if (!done(ElemSciStage.concept)) {
      unawaited(_open(unit, _concept(unit)));
      return;
    }
    if (!done(ElemSciStage.game)) {
      unawaited(_open(unit, _game(unit)));
      return;
    }
    for (final t in unit.trees) {
      if (!done(ElemSciStage.tree, t.id)) {
        unawaited(_open(unit, _tree(unit, t)));
        return;
      }
    }
    unawaited(_open(unit, _check(unit)));
  }

  @override
  Widget build(BuildContext context) {
    return ElemPageScaffold(
      title: '초${course.grade} 기초 과학 · 개념 탐색과 연습',
      right: '개념 → 미니게임 → 연습 → 확인 평가',
      showLeftScale: false,
      showRightScale: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                const ElemPaneLabel('단원 트리'),
                // 초3 「식물의 한살이」와 이어지는 「매일 화분 키우기」 장기 미션 진입 단추.
                if (course.grade == 3) const ElemSciPlantMissionEntryButton(),
                LearningTreeActions(
                  subject: LearningPassSubjects.elemScience(course.grade),
                  accent: EyChrome.seal,
                  mockKey: ValueKey('elem-sci-mock-${course.grade}'),
                  loadUnits: (_) async =>
                      elementaryScienceWorksheetUnits(course),
                  onPassChanged: () => unawaited(_load()),
                  unitStarted: (_, id) {
                    for (final unit in course.units) {
                      if (unit.id == id) {
                        return _progress?.isDone(
                              ElemScienceProgress.stageId(
                                unit,
                                ElemSciStage.concept,
                              ),
                            ) ??
                            false;
                      }
                    }
                    return false;
                  },
                ),
              ],
            ),
          ),
          Expanded(child: _treeMap()),
        ],
      ),
    );
  }

  Widget _treeMap() {
    return KeyedSubtree(
      key: const ValueKey('elem-sci-unit-tree'),
      child: LayoutBuilder(
        builder: (context, c) {
          final width = course.units.fold<double>(c.maxWidth, (m, u) {
            final w = _rowWidth(u);
            return w > m ? w : m;
          });
          return Scrollbar(
            controller: _vScroll,
            thumbVisibility: true,
            child: SingleChildScrollView(
              key: const ValueKey('elem-sci-unit-tree-v-scroll'),
              controller: _vScroll,
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
              child: Scrollbar(
                controller: _hScroll,
                thumbVisibility: true,
                notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                child: SingleChildScrollView(
                  key: const ValueKey('elem-sci-unit-tree-h-scroll'),
                  controller: _hScroll,
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: width,
                      minHeight: c.maxHeight,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [for (final u in course.units) _unitRow(u)],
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

  double _rowWidth(ElemScienceUnit u) =>
      16 +
      _nodeW +
      (u.trees.length + 3) * (ElemChainLink.width + ElemSubunitNode.width);

  Widget _unitRow(ElemScienceUnit unit) {
    final p = _progress;
    final conceptDone =
        p?.isDone(ElemScienceProgress.stageId(unit, ElemSciStage.concept)) ??
        false;
    final gameDone =
        p?.isDone(ElemScienceProgress.stageId(unit, ElemSciStage.game)) ??
        false;
    final checkDone =
        p?.isDone(ElemScienceProgress.stageId(unit, ElemSciStage.check)) ??
        false;
    return Padding(
      key: ValueKey('elem-sci-unit-row-${unit.id}'),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _UnitNode(
            unit: unit,
            stars: p?.unitStars(unit) ?? 0,
            onTap: () => _openNext(unit),
          ),
          const ElemChainLink(),
          _stageNode(
            unit: unit,
            id: 'concept',
            label: '개념',
            title: '개념 탐색',
            done: conceptDone,
            onTap: () => unawaited(_open(unit, _concept(unit))),
          ),
          const ElemChainLink(),
          _stageNode(
            unit: unit,
            id: 'game',
            label: '놀이',
            title: unit.game.title,
            done: gameDone,
            onTap: () => unawaited(_open(unit, _game(unit))),
          ),
          for (var i = 0; i < unit.trees.length; i++) ...[
            const ElemChainLink(),
            _stageNode(
              unit: unit,
              id: unit.trees[i].id,
              label: '${i + 1}',
              title: unit.trees[i].title,
              done:
                  p?.isDone(
                    ElemScienceProgress.stageId(
                      unit,
                      ElemSciStage.tree,
                      unit.trees[i].id,
                    ),
                  ) ??
                  false,
              onTap: () => unawaited(_open(unit, _tree(unit, unit.trees[i]))),
            ),
          ],
          const ElemChainLink(),
          _stageNode(
            unit: unit,
            id: 'check',
            label: '평가',
            title: '단원 확인 평가',
            done: checkDone,
            finalState: checkDone ? ElemFinalState.passed : ElemFinalState.open,
            onTap: () => unawaited(_open(unit, _check(unit))),
          ),
        ],
      ),
    );
  }

  Widget _stageNode({
    required ElemScienceUnit unit,
    required String id,
    required String label,
    required String title,
    required bool done,
    required VoidCallback onTap,
    ElemFinalState finalState = ElemFinalState.none,
  }) {
    return ElemSubunitNode(
      nodeKey: ValueKey('elem-sci-stage-${unit.id}-$id'),
      label: label,
      title: title,
      passed: done ? 1 : 0,
      total: 1,
      finalState: finalState,
      onTap: onTap,
    );
  }
}

class _UnitNode extends StatelessWidget {
  const _UnitNode({
    required this.unit,
    required this.stars,
    required this.onTap,
  });

  final ElemScienceUnit unit;
  final int stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = stars == 3;
    return SizedBox(
      width: _ElemScienceCourseScreenState._nodeW,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('elem-sci-unit-${unit.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              SizedBox(
                width: _ElemScienceCourseScreenState._nodeW,
                height: _ElemScienceCourseScreenState._nodeStackH,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(unit.accent).withValues(alpha: 0.12),
                        border: Border.all(
                          color: done ? EyChrome.seal : Color(unit.accent),
                          width: done ? 3 : 2,
                        ),
                      ),
                      child: done
                          ? const Icon(
                              Icons.check_rounded,
                              color: EyChrome.seal,
                              size: 30,
                            )
                          : Text(
                              '${unit.number}',
                              style: TextStyle(
                                color: Color(unit.accent),
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                              ),
                            ),
                    ),
                    Positioned(
                      top: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            Icon(
                              i < stars
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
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
                '${unit.emoji} ${unit.title}',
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
