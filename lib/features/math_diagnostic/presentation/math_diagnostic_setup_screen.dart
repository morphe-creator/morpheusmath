import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/korean/presentation/korean_child_dialog.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/data/math_diagnostic_item_builder.dart';
import 'package:morpheusmath/features/math_diagnostic/data/math_diagnostic_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_blueprint.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_exam_range_prerequisites.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_result_screen.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/quiz_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

class MathDiagnosticSetupScreen extends ConsumerStatefulWidget {
  const MathDiagnosticSetupScreen({super.key});

  @override
  ConsumerState<MathDiagnosticSetupScreen> createState() =>
      _MathDiagnosticSetupScreenState();
}

class _MathDiagnosticSetupScreenState
    extends ConsumerState<MathDiagnosticSetupScreen> {
  MathDiagnosticKind _kind = MathDiagnosticKind.reviewAllPrior;
  MathDiagnosticTarget _target = MathDiagnosticTarget.m2;
  MathDiagnosticLength _length = MathDiagnosticLength.standard;
  final _areas = <MathDiagnosticAxis>{};
  final _units = <String>{};
  var _busy = false;
  final _generator = MathProblemGenerator();

  @override
  void initState() {
    super.initState();
    final grade = ref.read(learnerGradeRepositoryProvider).load();
    final target = grade?.diagnosticTarget;
    if (target != null) {
      _target = target;
      _length = MathDiagnosticLength.suggestedFor(target);
    }
  }

  MathExamRangePrerequisiteScope? _examScope() {
    if (_kind != MathDiagnosticKind.examRange) return null;
    return resolveExamRangePrerequisites(
      levels: allSkillLevels,
      lanes: mathDiagnosticLanesFromTree(),
      target: _target,
      selectedUnitIds: _units,
      areaFilters: _areas,
    );
  }

  List<MathDiagnosticCandidate> _candidates() {
    if (_kind == MathDiagnosticKind.examRange) {
      return _examScope()!.candidates;
    }
    return collectDiagnosticCandidates(
      levels: allSkillLevels,
      lanes: mathDiagnosticLanesFromTree(),
      kind: _kind,
      target: _target,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pool = _candidates();
    final firstFree =
        !(ref.watch(mathDiagnosticRepositoryProvider).load().hasUsedFreeDiagnostic);
    final cost = mathDiagnosticStarCost(
      questionCount: _length.questionCount,
      isFirstFree: firstFree,
    );

    return MathDiagnosticPaperScaffold(
      title: '수학 진단평가',
      bottom: FilledButton(
        onPressed: _busy || pool.isEmpty ? null : () => _start(pool, cost, firstFree),
        child: Text(_busy ? '문항을 준비하고 있어요…' : '시작하기'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '어떤 진단을 할까요?',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final kind in MathDiagnosticKind.values)
                      ChoiceChip(
                        label: Text(kind.labelKo),
                        selected: _kind == kind,
                        onSelected: (_) => setState(() => _kind = kind),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _kind.descriptionKo,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '학년',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in MathDiagnosticTarget.values)
                      ChoiceChip(
                        label: Text(t.labelKo),
                        selected: _target == t,
                        onSelected: (_) => setState(() {
                          _target = t;
                          _length = MathDiagnosticLength.suggestedFor(t);
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  '문항 수',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final len in MathDiagnosticLength.values)
                      ChoiceChip(
                        label: Text(
                          '${switch (len) {
                            MathDiagnosticLength.quick => '빠른',
                            MathDiagnosticLength.standard => '표준',
                            MathDiagnosticLength.precise => '정밀',
                          }} ${len.questionCount}',
                        ),
                        selected: _length == len,
                        onSelected: (_) => setState(() => _length = len),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  firstFree
                      ? '첫 진단은 무료예요. ${_poolHint(pool.length)}'
                      : '노랑별 $cost개가 필요해요. ${_poolHint(pool.length)}',
                  style: const TextStyle(color: SocialStudyChrome.inkSoft),
                ),
              ],
            ),
          ),
          if (_kind == MathDiagnosticKind.examRange) ...[
            const SizedBox(height: 12),
            MathDiagnosticPaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '시험 영역',
                    style: TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '정규교과과정에서 시험 범위 단원을 고르면, 그 단원을 배우기 전에 꼭 알아야 할 이전 학년 하위개념만 연결해서 확인해요. 영역을 고르면 그 영역에 해당하는 시험 범위 단원의 하위개념만 봐요.',
                    style: TextStyle(color: SocialStudyChrome.inkSoft, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final axis in MathDiagnosticAxis.values.where(
                        (a) => a != MathDiagnosticAxis.speed,
                      ))
                        FilterChip(
                          label: Text(axis.labelKo),
                          selected: _areas.contains(axis),
                          onSelected: (on) => setState(() {
                            if (on) {
                              _areas.add(axis);
                            } else {
                              _areas.remove(axis);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '시험 범위 (정규교과과정)',
                    style: TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _examRangePreview(),
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._lanePickers(),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _poolHint(int count) {
    if (_kind == MathDiagnosticKind.examRange) {
      return '이전 학년 하위개념 단원 $count개.';
    }
    return '이전 교육과정 단원 $count개.';
  }

  String _examRangePreview() {
    final scope = _examScope();
    if (scope == null) return '';
    final grades = scope.gradeChainLabels;
    final chain = grades.isEmpty ? '' : '확인 순서: ${grades.join(' → ')}. ';
    if (scope.fallback == MathExamRangeFallback.rangeLowestUnits) {
      return '$chain' '연결된 이전 학년 하위개념이 없어, 고른 범위의 가장 앞 단원부터 확인해요.';
    }
    return '$chain' '이전 학년 개념부터 차례로 확인해요.';
  }

  List<Widget> _lanePickers() {
    final current = currentTabsFor(_target).toSet();
    final byTab = <CurriculumProgressTab, List<MathDiagnosticLane>>{};
    for (final lane in mathDiagnosticLanesFromTree()) {
      if (!current.contains(lane.tab)) continue;
      byTab.putIfAbsent(lane.tab, () => []).add(lane);
    }
    final tabs = byTab.keys.toList()..sort((a, b) => a.index.compareTo(b.index));
    return [
      for (final tab in tabs)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(
            tab.labelKo,
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          children: [
            for (final lane in byTab[tab]!)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(lane.title),
                value: lane.levelIds.every(_units.contains) &&
                    lane.levelIds.isNotEmpty,
                onChanged: (on) => setState(() {
                  if (on == true) {
                    _units.addAll(lane.levelIds);
                  } else {
                    _units.removeAll(lane.levelIds);
                  }
                }),
              ),
          ],
        ),
    ];
  }

  Future<void> _start(
    List<MathDiagnosticCandidate> pool,
    int cost,
    bool firstFree,
  ) async {
    if (_kind == MathDiagnosticKind.examRange &&
        _units.isEmpty &&
        _areas.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => KoreanChildDialog(
          title: '범위를 골라 주세요',
          content: const Text('정규교과과정에서 시험 범위 단원이나 영역을 고르면, 그 단원의 이전 학년 하위개념을 확인해요.'),
          actions: [
            TextButton(
              style: KoreanChildDialog.filledButtonStyle(),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('확인'),
            ),
          ],
        ),
      );
      return;
    }
    if (cost > 0) {
      final agreed = await showDialog<bool>(
        context: context,
        builder: (ctx) => KoreanChildDialog(
          title: '진단을 시작할까요?',
          content: Text('노랑별 $cost개가 사용돼요. 중간에 나가면 별은 돌려주지 않아요.'),
          actions: [
            TextButton(
              style: KoreanChildDialog.textButtonStyle(),
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('취소'),
            ),
            FilledButton(
              style: KoreanChildDialog.filledButtonStyle(),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('시작'),
            ),
          ],
        ),
      );
      if (agreed != true || !mounted) return;
      final spent = await WalletStarGate.trySpend(
        context: context,
        ref: ref,
        cost: cost,
        actionLabel: '수학 진단평가',
        kind: StarKind.yellow,
        requireConfirm: false,
        category: StarLedgerCategory.mathLesson,
        contentId: 'math-diagnostic',
      );
      if (!spent || !mounted) return;
    }

    setState(() => _busy = true);
    try {
      final blueprint = buildDiagnosticBlueprint(
        candidates: pool,
        target: _target,
        questionCount: _length.questionCount,
        seed: DateTime.now().millisecondsSinceEpoch,
        orderByGradeProgression: _kind == MathDiagnosticKind.examRange,
      );
      final items = await buildDiagnosticItems(
        assignments: blueprint.items,
        generate: (id, count) async {
          if (id.startsWith('M-') || id.startsWith('H-')) {
            return _generator.generateAsync(id, count);
          }
          return _generator.generate(id, count);
        },
        random: Random(),
      );
      if (!mounted) return;
      if (items.isEmpty) {
        setState(() => _busy = false);
        await showDialog<void>(
          context: context,
          builder: (ctx) => KoreanChildDialog(
            title: '문항을 만들지 못했어요',
            content: const Text('이 범위에서는 출제할 문항을 준비하지 못했어요. 범위를 조금 넓혀 보세요.'),
            actions: [
              TextButton(
                style: KoreanChildDialog.filledButtonStyle(),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('확인'),
              ),
            ],
          ),
        );
        return;
      }
      final attempts = await Navigator.of(context).push<List<ProblemAttempt>>(
        MaterialPageRoute(
          builder: (_) => QuizScreen(
            levelId: items.first.levelId,
            problemCount: items.length,
            retryProblems: [for (final item in items) item.problem],
            isDiagnosticMode: true,
            diagnosticSpeedCount:
                items.takeWhile((e) => e.speedBlock).length,
            diagnosticLevelIds: [for (final item in items) item.levelId],
          ),
        ),
      );
      if (!mounted) return;
      if (attempts == null) {
        setState(() => _busy = false);
        return;
      }
      await _storeAndShowResult(items, attempts, firstFree, cost);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _storeAndShowResult(
    List<MathDiagnosticPreparedItem> items,
    List<ProblemAttempt> attempts,
    bool firstFree,
    int cost,
  ) async {
    final byIndex = <int, ProblemAttempt>{
      for (final a in attempts) a.problemIndex: a,
    };
    final itemResults = <MathDiagnosticItemResult>[];
    for (var i = 0; i < items.length; i++) {
      final prepared = items[i];
      final attempt = byIndex[i];
      itemResults.add(
        MathDiagnosticItemResult(
          levelId: prepared.levelId,
          axis: prepared.assignment.axis,
          tab: prepared.assignment.candidate.tab,
          laneTitle: prepared.assignment.candidate.laneTitle,
          difficulty: prepared.assignment.candidate.difficulty,
          correct: attempt?.isCorrect ?? false,
          elapsedMs: attempt?.elapsedMs ?? 0,
          speedBlock: prepared.speedBlock,
        ),
      );
    }
    final axesInRange = {
      for (final item in items)
        if (!item.speedBlock) item.assignment.axis,
    };
    final card = scoreDiagnostic(
      items: itemResults,
      axesInRange: axesInRange,
      thresholdsFor: (id) {
        final level = findSkillLevel(id);
        if (level == null) {
          return const MathDiagnosticSpeedThresholds(
            sSeconds: 8,
            cSeconds: 16,
            aSeconds: 12,
          );
        }
        return MathDiagnosticSpeedThresholds.fromLevel(level);
      },
    );

    final axisMap = <MathDiagnosticAxis, double>{
      for (final e in card.axisScores.entries)
        if (e.value.score != null) e.key: e.value.score!,
    };
    if (card.speed != null) {
      axisMap[MathDiagnosticAxis.speed] = card.speed!.score;
    }
    final run = MathDiagnosticRun(
      id: 'diag-${DateTime.now().millisecondsSinceEpoch}',
      completedAtMs: DateTime.now().millisecondsSinceEpoch,
      kind: _kind,
      target: _target,
      questionCount: itemResults.length,
      items: itemResults,
      axisScores: axisMap,
      overallScore: card.overallScore,
      examUnitIds: _units,
      examAreaFilters: _areas,
      starCost: firstFree ? 0 : cost,
      isFirstFree: firstFree,
    );
    final repo = ref.read(mathDiagnosticRepositoryProvider);
    final previous = repo.load().latest;
    await repo.recordRun(run);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MathDiagnosticResultScreen(
          args: MathDiagnosticResultArgs(
            run: run,
            card: card,
            previous: previous,
          ),
        ),
      ),
    );
  }
}
