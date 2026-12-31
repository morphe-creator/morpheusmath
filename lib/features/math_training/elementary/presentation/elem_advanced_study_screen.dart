import 'dart:math';
import 'package:flutter/material.dart';

import '../data/elem_progress_store.dart';
import '../domain/elem_advanced.dart';
import '../domain/elem_advanced_study.dart';
import '../domain/elem_concept_ox.dart';
import '../domain/elem_course.dart';
import '../data/advanced/h1_circle_movement_hard_addon.dart';
import '../domain/elem_hard_relevel_progress.dart';
import '../domain/elem_stage_flow.dart';
import 'elem_widgets.dart';
import 'elem_coaching_screen.dart';
import 'elem_concept_screen.dart';
import 'elem_practice_screen.dart';
import 'elem_math_text.dart';
import 'package:morpheusmath/core/learning_nudge/mid_exit_support_dialog.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

class ElemAdvancedStudyScreen extends StatefulWidget {
  const ElemAdvancedStudyScreen({
    super.key,
    required this.base,
    required this.step,
    required this.plans,
    required this.store,
    required this.enableSound,
    required this.practiceCount,
    required this.levelLabel,
    required this.contentGrade,
    this.onAssessmentReward,
  });

  final ElemTree base;
  final ElemAdvancedStep step;
  final List<ElemAdvancedTypePlan> plans;
  final ElemProgressStore? store;
  final bool enableSound;
  final int practiceCount;
  final String levelLabel;
  final int contentGrade;
  final Future<String?> Function(bool passed)? onAssessmentReward;

  @override
  State<ElemAdvancedStudyScreen> createState() =>
      _ElemAdvancedStudyScreenState();
}

class _ElemAdvancedStudyScreenState extends State<ElemAdvancedStudyScreen> {
  final _practicePrompts = <String>{};

  Future<void> _type(int type, {required bool guided}) async {
    final plan = widget.plans[type];
    final title = widget.step.typeTitles[type];
    if (guided) {
      final startedAt = DateTime.now();
      final play = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => plan.coaching != null
              ? ElemCoachingScreen(
                  title: title,
                  script: plan.coaching!,
                  finishLabel: '문제풀기',
                )
              : ElemConceptScreen(
                  title: title,
                  screens: plan.guide,
                  finishLabel: '이 유형 문제 풀기',
                ),
        ),
      );
      if (!mounted) return;
      if (play != true) {
        await maybeShowMidExitSupportDialog(
          context,
          completed: false,
          stayed: DateTime.now().difference(startedAt),
          recommendations: () =>
              LowerContentMapper.forMath(treeId: widget.base.id),
        );
        return;
      }
    }
    final completed = await _play(
      ElemAdvancedStudy.practice(
        widget.base,
        widget.step,
        type,
        plan,
        onPrompt: _practicePrompts.add,
      ),
    );
    if (completed && plan.ox.isNotEmpty && mounted) {
      await _play(
        ElemConceptOx.advancedTree(
          base: widget.base,
          step: widget.step,
          typeIndex: type,
          items: plan.ox,
        ),
        assessment: (r) => ElemConceptOx.buildSet(plan.ox, r),
        countOverride: plan.ox.length,
      );
    }
  }

  Future<bool> _play(
    ElemTree tree, {
    List<ElemProblem> Function(Random)? assessment,
    bool isAssessment = false,
    int? countOverride,
  }) async {
    final startedAt = DateTime.now();
    final exitFlag = LearningExitFlag();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ElemPracticeScreen(
          tree: tree,
          exitFlag: exitFlag,
          stageIndex: 0,
          store: widget.store,
          enableSound: widget.enableSound,
          skipTypeGuidance: true,
          questionCount: countOverride ?? widget.practiceCount,
          problemSet: assessment,
          contentGrade: widget.contentGrade,
          onRunReward: isAssessment ? widget.onAssessmentReward : null,
          mirrorStageId: isAssessment
              ? ElemAdvanced.stageId(widget.base.id, widget.step.level.number)
              : null,
        ),
      ),
    );
    if (mounted) setState(() {});
    if (!exitFlag.completed && mounted) {
      await maybeShowMidExitSupportDialog(
        context,
        completed: false,
        stayed: DateTime.now().difference(startedAt),
        recommendations: () =>
            LowerContentMapper.forMath(treeId: widget.base.id),
      );
    }
    return exitFlag.completed;
  }

  bool get _showPreservedCircle310 {
    if (widget.base.id != ElemHardRelevelProgress.circle310TreeId ||
        widget.step.level.number != ElemHardRelevelProgress.circle310Level) {
      return false;
    }
    final store = widget.store;
    if (store == null) return false;
    const id = ElemHardRelevelProgress.circle310ProgressId;
    const ox = ElemHardRelevelProgress.circle310OxId;
    return store.attempted(id) ||
        store.attempted(ox) ||
        store.bestGrade(id) != null ||
        store.bestGrade(ox) != null;
  }

  Future<void> _preservedCircle310({required bool guided}) async {
    if (guided) {
      final startedAt = DateTime.now();
      final play = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => const ElemCoachingScreen(
            title: ElemHardRelevelProgress.circle310Title,
            script: h1CircleCoach10,
            finishLabel: '문제풀기',
          ),
        ),
      );
      if (!mounted) return;
      if (play != true) {
        await maybeShowMidExitSupportDialog(
          context,
          completed: false,
          stayed: DateTime.now().difference(startedAt),
          recommendations: () =>
              LowerContentMapper.forMath(treeId: widget.base.id),
        );
        return;
      }
    }
    await _play(
      ElemAdvancedStudy.preservedCircle310Practice(
        widget.base,
        widget.step,
        generate: (random) => h1CircleHardGenLv2(random).problem,
      ),
    );
  }

  Widget _preservedCircle310Card() {
    final store = widget.store!;
    const id = ElemHardRelevelProgress.circle310ProgressId;
    final record = store.stage(id);
    final grade = store.bestGrade(id);
    final ox = store.stage(ElemHardRelevelProgress.circle310OxId);
    final summary = <String>[
      if (record != null)
        '${record.passed ? '통과' : '학습 기록 있음'} · 최고 정답 ${record.bestCorrect}개',
      if (grade != null) '최고 등급 ${grade.label}',
      if (ox != null) 'OX ${ox.passed ? '통과' : '학습 기록 있음'}',
    ];
    return Padding(
      key: const ValueKey('elem-advanced-preserved-h1_cir_hd_10'),
      padding: const EdgeInsets.only(bottom: 8),
      child: EyPaperCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            elemMathText(
              '이전 학습 복습 · ${ElemHardRelevelProgress.circle310Title}',
              style: const TextStyle(
                color: EyChrome.ink,
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              summary.isEmpty ? '기존 학습 기록이 있어요.' : summary.join(' · '),
              style: const TextStyle(color: EyChrome.inkSoft),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('elem-advanced-preserved-guide'),
                  style: elemOutlined(),
                  onPressed: () => _preservedCircle310(guided: true),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('설명듣기'),
                ),
                FilledButton.icon(
                  key: const ValueKey('elem-advanced-preserved-direct'),
                  style: elemFilled(),
                  onPressed: () => _preservedCircle310(guided: false),
                  icon: const Icon(Icons.edit_note_rounded),
                  label: const Text('문제풀기'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.plans.length;
    final examCount = ElemAdvancedStudy.assessmentQuestionCount(count);
    final evalId = ElemAdvancedStudy.assessmentId(widget.base, widget.step);
    final levelId = ElemAdvanced.stageId(widget.base.id, widget.step.level.number);
    final evalGrade = widget.store?.bestGrade(evalId);
    final levelGrade = widget.store?.bestGrade(levelId);
    final bestGrade = evalGrade == null
        ? levelGrade
        : (levelGrade == null || ElemStageFlow.isBetter(evalGrade, levelGrade))
            ? evalGrade
            : levelGrade;
    final score = bestGrade?.label;
    return Theme(
      data: EyChrome.theme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: EyChrome.paper,
        appBar: AppBar(
          backgroundColor: EyChrome.paper,
          foregroundColor: EyChrome.ink,
          elevation: 0,
          title: Text(
            '${widget.base.title} · ${widget.levelLabel}',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            const Text(
              '유형별 학습',
              style: TextStyle(
                color: EyChrome.ink,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              '호롱이와 단계별 유추 코칭(설명듣기)을 듣거나, 바로 문제풀기를 시작해 보세요.',
              style: TextStyle(color: EyChrome.inkSoft, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < count; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: EyPaperCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      elemMathText(
                        '${i + 1}. ${widget.step.typeTitles[i]}',
                        style: const TextStyle(
                          color: EyChrome.ink,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            key: ValueKey('elem-advanced-study-guide-$i'),
                            style: elemOutlined(),
                            onPressed: () => _type(i, guided: true),
                            icon: const Icon(Icons.menu_book_outlined),
                            label: const Text('설명듣기'),
                          ),
                          FilledButton.icon(
                            key: ValueKey('elem-advanced-study-direct-$i'),
                            style: elemFilled(),
                            onPressed: () => _type(i, guided: false),
                            icon: const Icon(Icons.edit_note_rounded),
                            label: const Text('문제풀기'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            if (_showPreservedCircle310) _preservedCircle310Card(),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 6),
            Text(
              '$count개 유형 · 총 $examCount문제 · 순서 섞기${score == null ? '' : ' · 최고 등급 $score'}',
              style: const TextStyle(color: EyChrome.inkSoft, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const ValueKey('elem-advanced-study-assessment'),
                style: elemFilled(),
                onPressed: () => _play(
                  ElemAdvancedStudy.assessment(widget.base, widget.step),
                  assessment: (random) => ElemAdvancedStudy.assessmentSet(
                    random,
                    widget.step,
                    widget.plans,
                    practicePrompts: _practicePrompts,
                  ),
                  isAssessment: true,
                ),
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text(ElemAdvancedStudy.assessmentTitle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
