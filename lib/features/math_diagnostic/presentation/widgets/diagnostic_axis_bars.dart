import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

class DiagnosticAxisBars extends StatelessWidget {
  const DiagnosticAxisBars({
    super.key,
    required this.scores,
    this.speed,
    this.expandedAxis,
    this.onToggle,
    this.weakByAxis = const {},
  });

  final Map<MathDiagnosticAxis, MathDiagnosticAxisScore> scores;
  final MathDiagnosticSpeedScore? speed;
  final MathDiagnosticAxis? expandedAxis;
  final ValueChanged<MathDiagnosticAxis>? onToggle;
  final Map<MathDiagnosticAxis, List<String>> weakByAxis;

  @override
  Widget build(BuildContext context) {
    final axes = [
      ...MathDiagnosticAxis.values.where((a) => a.isUnderstanding),
      MathDiagnosticAxis.speed,
      MathDiagnosticAxis.data,
    ];
    return Column(
      children: [
        for (final axis in axes)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Bar(
              axis: axis,
              score: axis == MathDiagnosticAxis.speed
                  ? (speed == null
                      ? const MathDiagnosticAxisScore(
                          axis: MathDiagnosticAxis.speed,
                          count: 0,
                          missing: true,
                        )
                      : MathDiagnosticAxisScore(
                          axis: MathDiagnosticAxis.speed,
                          count: speed!.count,
                          score: speed!.score,
                          insufficient: speed!.count < 4,
                        ))
                  : scores[axis],
              expanded: expandedAxis == axis,
              onToggle: onToggle == null ? null : () => onToggle!(axis),
              weakLabels: weakByAxis[axis] ?? const [],
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.axis,
    required this.score,
    required this.expanded,
    this.onToggle,
    this.weakLabels = const [],
  });

  final MathDiagnosticAxis axis;
  final MathDiagnosticAxisScore? score;
  final bool expanded;
  final VoidCallback? onToggle;
  final List<String> weakLabels;

  @override
  Widget build(BuildContext context) {
    final s = score;
    final missing = s == null || s.missing;
    final value = missing ? 0.0 : ((s.score ?? 0) / 100).clamp(0.0, 1.0);
    final color = Color(axis.barColorValue);
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    axis.labelKo,
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      children: [
                        Container(height: 18, color: SocialStudyChrome.paperDeep),
                        FractionallySizedBox(
                          widthFactor: value,
                          child: Container(
                            height: 18,
                            color: missing
                                ? SocialStudyChrome.line
                                : color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 72,
                  child: Text(
                    missing
                        ? '없음'
                        : '${(s.score ?? 0).round()} · ${s.labelKo}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            if (s != null && !missing)
              Padding(
                padding: const EdgeInsets.only(left: 96, top: 2),
                child: Text(
                  s.insufficient ? '측정 부족 · ${s.count}문항' : '${s.count}문항',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 11,
                  ),
                ),
              ),
            if (expanded && weakLabels.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 96, top: 6),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final label in weakLabels)
                      Chip(
                        label: Text(label),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: SocialStudyChrome.paper,
                        side: const BorderSide(color: SocialStudyChrome.line),
                        labelStyle: const TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
