import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 레이더에 그리는 6축 순서.
const kDiagnosticRadarAxes = <MathDiagnosticAxis>[
  MathDiagnosticAxis.number,
  MathDiagnosticAxis.expression,
  MathDiagnosticAxis.equation,
  MathDiagnosticAxis.function,
  MathDiagnosticAxis.geometry,
  MathDiagnosticAxis.speed,
];

Offset diagnosticRadarPoint({
  required Size size,
  required int index,
  required int axisCount,
  required double ratio,
  double inset = 36,
}) {
  final center = Offset(size.width / 2, size.height / 2);
  final radius = (math.min(size.width, size.height) / 2 - inset).clamp(8.0, 400.0);
  final angle = -math.pi / 2 + (2 * math.pi * index / axisCount);
  return Offset(
    center.dx + radius * ratio * math.cos(angle),
    center.dy + radius * ratio * math.sin(angle),
  );
}

class DiagnosticRadarChart extends StatelessWidget {
  const DiagnosticRadarChart({
    super.key,
    required this.scores,
    this.previousScores,
    this.speedScore,
    this.previousSpeedScore,
    this.size = 260,
  });

  final Map<MathDiagnosticAxis, MathDiagnosticAxisScore> scores;
  final Map<MathDiagnosticAxis, MathDiagnosticAxisScore>? previousScores;
  final double? speedScore;
  final double? previousSpeedScore;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: DiagnosticRadarPainter(
              scores: scores,
              previousScores: previousScores,
              speedScore: speedScore,
              previousSpeedScore: previousSpeedScore,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 4,
          children: [
            for (final axis in kDiagnosticRadarAxes)
              Text(
                axis.labelKo,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class DiagnosticRadarPainter extends CustomPainter {
  const DiagnosticRadarPainter({
    required this.scores,
    this.previousScores,
    this.speedScore,
    this.previousSpeedScore,
  });

  final Map<MathDiagnosticAxis, MathDiagnosticAxisScore> scores;
  final Map<MathDiagnosticAxis, MathDiagnosticAxisScore>? previousScores;
  final double? speedScore;
  final double? previousSpeedScore;

  double _ratioFor(MathDiagnosticAxis axis, bool previous) {
    if (axis == MathDiagnosticAxis.speed) {
      final v = previous ? previousSpeedScore : speedScore;
      return ((v ?? 0) / 100).clamp(0.0, 1.0);
    }
    final map = previous ? previousScores : scores;
    final s = map?[axis];
    if (s == null || s.missing) return 0;
    return ((s.score ?? 0) / 100).clamp(0.0, 1.0);
  }

  bool _insufficient(MathDiagnosticAxis axis) {
    if (axis == MathDiagnosticAxis.speed) {
      return speedScore == null;
    }
    return scores[axis]?.insufficient ?? false;
  }

  bool _missing(MathDiagnosticAxis axis) {
    if (axis == MathDiagnosticAxis.speed) return speedScore == null;
    return scores[axis]?.missing ?? true;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const axes = kDiagnosticRadarAxes;
    final center = Offset(size.width / 2, size.height / 2);
    final n = axes.length;

    Path ring(double ratio) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = diagnosticRadarPoint(size: size, index: i, axisCount: n, ratio: ratio);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      return path;
    }

    final grid = Paint()
      ..color = SocialStudyChrome.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(ring(1), grid);
    final guide50 = Paint()
      ..color = SocialStudyChrome.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(ring(0.5), guide50);
    final guide80 = Paint()
      ..color = SocialStudyChrome.seal.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(ring(0.8), guide80);

    for (var i = 0; i < n; i++) {
      final edge = diagnosticRadarPoint(size: size, index: i, axisCount: n, ratio: 1);
      canvas.drawLine(center, edge, grid);
    }

    if (previousScores != null || previousSpeedScore != null) {
      final prev = Path();
      for (var i = 0; i < n; i++) {
        final p = diagnosticRadarPoint(
          size: size,
          index: i,
          axisCount: n,
          ratio: _ratioFor(axes[i], true),
        );
        if (i == 0) {
          prev.moveTo(p.dx, p.dy);
        } else {
          prev.lineTo(p.dx, p.dy);
        }
      }
      prev.close();
      canvas.drawPath(
        prev,
        Paint()
          ..color = SocialStudyChrome.inkSoft
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    final now = Path();
    for (var i = 0; i < n; i++) {
      final axis = axes[i];
      final ratio = _missing(axis) ? 0.0 : _ratioFor(axis, false);
      final p = diagnosticRadarPoint(size: size, index: i, axisCount: n, ratio: ratio);
      if (i == 0) {
        now.moveTo(p.dx, p.dy);
      } else {
        now.lineTo(p.dx, p.dy);
      }
    }
    now.close();
    canvas.drawPath(
      now,
      Paint()
        ..color = const Color(0x66287BC1)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      now,
      Paint()
        ..color = const Color(0xFF287BC1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    for (var i = 0; i < n; i++) {
      final axis = axes[i];
      final p = diagnosticRadarPoint(size: size, index: i, axisCount: n, ratio: 1);
      if (_insufficient(axis) || _missing(axis)) {
        final inner = diagnosticRadarPoint(size: size, index: i, axisCount: n, ratio: 0.12);
        canvas.drawLine(
          inner,
          p,
          Paint()
            ..color = _missing(axis)
                ? SocialStudyChrome.line
                : SocialStudyChrome.inkSoft
            ..strokeWidth = 1.4
            ..style = PaintingStyle.stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant DiagnosticRadarPainter oldDelegate) {
    return oldDelegate.scores != scores ||
        oldDelegate.previousScores != previousScores ||
        oldDelegate.speedScore != speedScore ||
        oldDelegate.previousSpeedScore != previousSpeedScore;
  }
}
