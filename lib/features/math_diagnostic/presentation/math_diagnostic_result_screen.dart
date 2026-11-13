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
          const SizedBox(height: 14),
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '약한 단원',
                  style: TextStyle(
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
                  for (final w in card.weakUnits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '${findSkillLevel(w.levelId)?.titleKo ?? w.levelId}  ·  ${w.laneTitle}  ·  ${w.tab.labelKo}',
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          height: 1.4,
                        ),
                      ),
                    ),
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
}
