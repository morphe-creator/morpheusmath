import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/korean/presentation/korean_child_dialog.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/study_plan_from_diagnostic.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_exam_range_prerequisites.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/widgets/diagnostic_axis_bars.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/widgets/diagnostic_radar_chart.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_wizard_screen.dart';

class MathDiagnosticResultArgs {
  const MathDiagnosticResultArgs({
    required this.run,
    required this.card,
    this.previous,
  });

  final MathDiagnosticRun run;
  final MathDiagnosticScorecard card;
  final MathDiagnosticRun? previous;
}

class MathDiagnosticResultScreen extends ConsumerStatefulWidget {
  const MathDiagnosticResultScreen({super.key, required this.args});

  final MathDiagnosticResultArgs args;

  @override
  ConsumerState<MathDiagnosticResultScreen> createState() =>
      _MathDiagnosticResultScreenState();
}

class _MathDiagnosticResultScreenState
    extends ConsumerState<MathDiagnosticResultScreen> {
  MathDiagnosticAxis? _expanded;

  @override
  Widget build(BuildContext context) {
    final card = widget.args.card;
    final previous = widget.args.previous;
    final prevScores = previous == null
        ? null
        : {
            for (final e in previous.axisScores.entries)
              e.key: MathDiagnosticAxisScore(
                axis: e.key,
                count: 4,
                score: e.value,
              ),
          };
    final weakByAxis = <MathDiagnosticAxis, List<String>>{};
    for (final w in card.weakUnits) {
      final title = findSkillLevel(w.levelId)?.titleKo ?? w.levelId;
      weakByAxis.putIfAbsent(w.axis, () => []).add(title);
    }

    return MathDiagnosticPaperScaffold(
      title: '진단 결과',
      bottom: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('결과만 저장'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: _startPlan,
              child: const Text('이 계획으로 시작'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          MathDiagnosticPaperCard(
            child: Column(
              children: [
                Text(
                  '종합 ${card.overallScore.round()}점',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.args.run.kind.labelKo,
                  style: const TextStyle(color: SocialStudyChrome.inkSoft),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.args.run.kind.descriptionKo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                DiagnosticRadarChart(
                  scores: card.axisScores,
                  previousScores: prevScores,
                  speedScore: card.speed?.score,
                  previousSpeedScore: previous?.axisScores[MathDiagnosticAxis.speed],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          MathDiagnosticPaperCard(
            child: DiagnosticAxisBars(
              scores: card.axisScores,
              speed: card.speed,
              expandedAxis: _expanded,
              weakByAxis: weakByAxis,
              onToggle: (axis) {
                setState(() => _expanded = _expanded == axis ? null : axis);
              },
            ),
          ),
          if (card.speed != null) ...[
            const SizedBox(height: 14),
            MathDiagnosticPaperCard(
              child: Text(
                '계산 속도  문항당 평균 ${card.speed!.averageSeconds.toStringAsFixed(1)}초  ·  제한시간 안 정답 ${card.speed!.inTimeCount}/${card.speed!.count}',
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          if (widget.args.run.kind == MathDiagnosticKind.examRange) ...[
            const SizedBox(height: 14),
            MathDiagnosticPaperCard(
              child: _checkedPrerequisiteCard(widget.args.run),
            ),
          ],
          const SizedBox(height: 14),
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.args.run.kind == MathDiagnosticKind.examRange
                      ? '학년별 약한 선수 개념'
                      : '학년별 약한 단원',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                if (card.weakUnits.isEmpty)
                  const Text(
                    '약한 단원이 거의 없어요.',
                    style: TextStyle(color: SocialStudyChrome.inkSoft),
                  )
                else
                  ..._weakUnitsByGrade(card.weakUnits),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startPlan() async {
    final run = widget.args.run;
    final grade = gradeBandForTarget(run.target);
    final selected = selectedUnitIdsFromDiagnostic(
      weakUnits: widget.args.card.weakUnits,
      lanes: mathDiagnosticLanesFromTree(),
      pool: const [],
    );
    final statuses = statusesFromFullDiagnostic(
      card: widget.args.card,
      now: DateTime.now(),
    );
    if (!mounted) return;
    if (selected.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => KoreanChildDialog(
          title: '추천할 단원이 없어요',
          content: const Text('약한 단원이 없어서 추천 목록을 만들지 못했어요.'),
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
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudyPlanWizardScreen(
          prefillGradeBand: grade,
          prefillUnitIds: selected,
          prefillStatuses: statuses,
          skipDiagnostic: true,
        ),
      ),
    );
  }

  Widget _checkedPrerequisiteCard(MathDiagnosticRun run) {
    final groups = _groupLinesByGrade([
      for (final item in run.items)
        if (!item.speedBlock)
          _GradeLine(
            tab: item.tab,
            text:
                '${findSkillLevel(item.levelId)?.titleKo ?? item.levelId}  ·  ${item.laneTitle}',
          ),
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '확인한 이전 학년 개념',
          style: TextStyle(
            color: SocialStudyChrome.ink,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          '고른 시험 범위의 하위개념을 이전 학년부터 차례로 확인했어요.',
          style: TextStyle(color: SocialStudyChrome.inkSoft, height: 1.45),
        ),
        const SizedBox(height: 8),
        if (groups.isEmpty)
          const Text(
            '확인한 단원 기록이 없어요.',
            style: TextStyle(color: SocialStudyChrome.inkSoft),
          )
        else
          ...groups,
      ],
    );
  }

  List<Widget> _weakUnitsByGrade(List<MathDiagnosticWeakUnit> weakUnits) {
    return _groupLinesByGrade([
      for (final w in weakUnits)
        _GradeLine(
          tab: w.tab,
          text:
              '${findSkillLevel(w.levelId)?.titleKo ?? w.levelId}  ·  ${w.laneTitle}',
        ),
    ]);
  }

  List<Widget> _groupLinesByGrade(List<_GradeLine> lines) {
    final grouped = <int, List<_GradeLine>>{};
    for (final line in lines) {
      grouped
          .putIfAbsent(diagnosticGradeGroupOrder(line.tab), () => [])
          .add(line);
    }
    final orders = grouped.keys.toList()..sort();
    return [
      for (final order in orders) ...[
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 4),
          child: Text(
            diagnosticGradeGroupLabel(grouped[order]!.first.tab),
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        for (final line in grouped[order]!)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              line.text,
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                height: 1.4,
              ),
            ),
          ),
      ],
    ];
  }
}

class _GradeLine {
  const _GradeLine({required this.tab, required this.text});

  final CurriculumProgressTab tab;
  final String text;
}
