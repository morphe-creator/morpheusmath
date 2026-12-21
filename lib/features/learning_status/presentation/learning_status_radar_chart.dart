import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';

/// 6과목 육각형(n각형) 학습 스테이터스 레이더 차트.
/// - 바깥 옅은 면: 진도율
/// - 안쪽 진한 면: 숙련도(완성도)
/// - 점선 도형: 학년별 권장 평균
class LearningStatusRadarChart extends StatelessWidget {
  const LearningStatusRadarChart({
    super.key,
    required this.status,
    required this.selectedSubject,
    required this.onSelectSubject,
    this.guardianMetrics = false,
  });

  final GradeLearningStatus status;
  final StatusSubject selectedSubject;
  final ValueChanged<StatusSubject> onSelectSubject;

  /// 보호자 리포트용: 진도율 · 평균 정답률(반복 보정) · 종합 완성도 3개 다각형으로 그린다.
  /// false(기본)이면 생활기록부의 기존 진도율·숙련도 표시를 그대로 유지한다.
  final bool guardianMetrics;

  @override
  Widget build(BuildContext context) {
    final subjects = StatusSubject.values;
    final progressValues = [
      for (final s in subjects)
        (status.subjects[s]?.progressPercent ?? 0.0) / 100.0,
    ];
    final masteryValues = [
      for (final s in subjects)
        (status.subjects[s]?.masteryPercent ?? 0.0) / 100.0,
    ];
    final benchmarkRatio = (status.benchmarkPercent / 100.0).clamp(0.0, 1.0);
    final accuracyValues = [
      for (final s in subjects)
        ((status.subjects[s]?.reportAccuracyPercent ?? 0.0) / 100.0),
    ];
    final accuracyConfirmed = [
      for (final s in subjects)
        status.subjects[s]?.accuracyConfirmed ?? false,
    ];
    final completionValues = [
      for (final s in subjects)
        ((status.subjects[s]?.completionPercent ?? 0.0) / 100.0),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 280.0;
        final height =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 230.0;
        final size = math.min(width, height).clamp(150.0, 320.0);
        final radius = size * 0.31;
        final center = Offset(size / 2, size / 2);

        return Center(
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    key: const ValueKey('learning-status-radar-paint'),
                    painter: guardianMetrics
                        ? _GuardianRadarPainter(
                            progressValues: progressValues,
                            accuracyValues: accuracyValues,
                            accuracyConfirmed: accuracyConfirmed,
                            completionValues: completionValues,
                            benchmarkRatio: benchmarkRatio,
                            selectedIndex: subjects.indexOf(selectedSubject),
                            radius: radius,
                          )
                        : _HexRadarPainter(
                            progressValues: progressValues,
                            masteryValues: masteryValues,
                            benchmarkRatio: benchmarkRatio,
                            selectedIndex: subjects.indexOf(selectedSubject),
                            radius: radius,
                          ),
                  ),
                ),
                for (var i = 0; i < subjects.length; i++)
                  _buildVertexChip(
                    subject: subjects[i],
                    index: i,
                    total: subjects.length,
                    center: center,
                    labelRadius: radius + (size < 200 ? 24.0 : 30.0),
                    snapshot: status.subjects[subjects[i]],
                    compact: size < 210,
                    guardianMetrics: guardianMetrics,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVertexChip({
    required StatusSubject subject,
    required int index,
    required int total,
    required Offset center,
    required double labelRadius,
    required SubjectStatusSnapshot? snapshot,
    required bool compact,
    bool guardianMetrics = false,
  }) {
    final angle = -math.pi / 2 + (2 * math.pi * index / total);
    final dx = center.dx + math.cos(angle) * labelRadius;
    final dy = center.dy + math.sin(angle) * labelRadius;
    final isSelected = subject == selectedSubject;
    final mastery = guardianMetrics
        ? (snapshot?.completionPercent ?? 0).round()
        : (snapshot?.masteryPercent ?? 0).round();
    final chipW = compact ? 56.0 : 66.0;
    final chipH = compact ? 28.0 : 32.0;

    return Positioned(
      left: dx - chipW / 2,
      top: dy - chipH / 2,
      width: chipW,
      height: chipH,
      child: Material(
        color: isSelected
            ? const Color(0xFF1D3557)
            : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(10),
        elevation: isSelected ? 2 : 0,
        child: InkWell(
          key: ValueKey('radar-subject-${subject.id}'),
          borderRadius: BorderRadius.circular(10),
          onTap: () => onSelectSubject(subject),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF1D3557)
                    : subject.accentColor.withValues(alpha: 0.4),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${subject.labelKo} $mastery%',
                style: TextStyle(
                  fontSize: compact ? 10 : 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : const Color(0xFF1E2D3D),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HexRadarPainter extends CustomPainter {
  const _HexRadarPainter({
    required this.progressValues,
    required this.masteryValues,
    required this.benchmarkRatio,
    required this.selectedIndex,
    required this.radius,
  });

  final List<double> progressValues;
  final List<double> masteryValues;
  final double benchmarkRatio;
  final int selectedIndex;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final n = progressValues.length;
    if (n < 3) return;

    Offset pointAt(int i, double ratio) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      return Offset(
        center.dx + math.cos(angle) * radius * ratio,
        center.dy + math.sin(angle) * radius * ratio,
      );
    }

    Path polygonPath(List<double> ratios) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = pointAt(i, ratios[i].clamp(0.04, 1.0));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      return path;
    }

    // 1) 동심 육각형 그리드 (25%, 50%, 75%, 100%)
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final step in const [0.25, 0.5, 0.75, 1.0]) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = pointAt(i, step);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // 2) 축 방사선
    final spokePaint = Paint()
      ..color = const Color(0xFFD8E0EA)
      ..strokeWidth = 1.0;
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, pointAt(i, 1.0), spokePaint);
    }

    // 3) 바깥 옅은 면: 진도율
    final progressPath = polygonPath(progressValues);
    canvas.drawPath(
      progressPath,
      Paint()
        ..color = const Color(0xFF38A3A5).withValues(alpha: 0.22)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      progressPath,
      Paint()
        ..color = const Color(0xFF2B8A8C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 4) 안쪽 진한 면: 숙련도(완성도)
    final masteryPath = polygonPath(masteryValues);
    canvas.drawPath(
      masteryPath,
      Paint()
        ..color = const Color(0xFF1D3557).withValues(alpha: 0.36)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      masteryPath,
      Paint()
        ..color = const Color(0xFF1D3557)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // 5) 점선 도형: 학년 권장 평균
    final benchmarkPaint = Paint()
      ..color = const Color(0xFFD97706)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    for (var i = 0; i < n; i++) {
      final start = pointAt(i, benchmarkRatio);
      final end = pointAt((i + 1) % n, benchmarkRatio);
      _drawDashedLine(canvas, start, end, benchmarkPaint);
    }

    // 6) 꼭짓점 포인트 강조
    for (var i = 0; i < n; i++) {
      final p = pointAt(i, masteryValues[i].clamp(0.04, 1.0));
      final selected = i == selectedIndex;
      canvas.drawCircle(
        p,
        selected ? 5.0 : 3.2,
        Paint()..color = selected ? const Color(0xFFD97706) : const Color(0xFF1D3557),
      );
      if (selected) {
        canvas.drawCircle(
          p,
          2.2,
          Paint()..color = Colors.white,
        );
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    final total = (end - start).distance;
    if (total <= 0) return;
    const dashLen = 5.0;
    const gapLen = 4.0;
    final dir = (end - start) / total;
    var drawn = 0.0;
    while (drawn < total) {
      final segEnd = math.min(drawn + dashLen, total);
      canvas.drawLine(
        start + dir * drawn,
        start + dir * segEnd,
        paint,
      );
      drawn += dashLen + gapLen;
    }
  }

  @override
  bool shouldRepaint(covariant _HexRadarPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.benchmarkRatio != benchmarkRatio ||
        oldDelegate.radius != radius ||
        oldDelegate.progressValues != progressValues ||
        oldDelegate.masteryValues != masteryValues;
  }
}

/// 보호자 리포트 지표 색(범례와 차트가 같은 색을 쓴다).
abstract final class GuardianRadarColors {
  static const Color progress = Color(0xFF2B8A8C);
  static const Color accuracy = Color(0xFFC2610F);
  static const Color completion = Color(0xFF3F4FA8);
  static const Color benchmark = Color(0xFFD97706);
}

/// 보호자 리포트용 육각형 레이더: 진도율(청록 면) · 평균 정답률(주황 파선) ·
/// 종합 완성도(남보라 실선) · 권장 기준(호박색 점선).
class _GuardianRadarPainter extends CustomPainter {
  const _GuardianRadarPainter({
    required this.progressValues,
    required this.accuracyValues,
    required this.accuracyConfirmed,
    required this.completionValues,
    required this.benchmarkRatio,
    required this.selectedIndex,
    required this.radius,
  });

  final List<double> progressValues;
  final List<double> accuracyValues;
  final List<bool> accuracyConfirmed;
  final List<double> completionValues;
  final double benchmarkRatio;
  final int selectedIndex;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final n = progressValues.length;
    if (n < 3) return;

    Offset pointAt(int i, double ratio) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      return Offset(
        center.dx + math.cos(angle) * radius * ratio,
        center.dy + math.sin(angle) * radius * ratio,
      );
    }

    Path polygonPath(List<double> ratios) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = pointAt(i, ratios[i].clamp(0.03, 1.0));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      return path;
    }

    void dashedPolygon(List<double> ratios, Paint paint,
        {double dash = 5, double gap = 3.5}) {
      for (var i = 0; i < n; i++) {
        final a = pointAt(i, ratios[i].clamp(0.03, 1.0));
        final b = pointAt((i + 1) % n, ratios[(i + 1) % n].clamp(0.03, 1.0));
        _dash(canvas, a, b, paint, dash, gap);
      }
    }

    // 1) 그리드
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    for (final step in const [0.25, 0.5, 0.75, 1.0]) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = pointAt(i, step);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }
    final spokePaint = Paint()
      ..color = const Color(0xFFD8E0EA)
      ..strokeWidth = 1.0;
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, pointAt(i, 1.0), spokePaint);
    }

    // 2) 진도율: 청록 면 + 실선
    final progressPath = polygonPath(progressValues);
    canvas.drawPath(
      progressPath,
      Paint()
        ..color = GuardianRadarColors.progress.withValues(alpha: 0.18)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      progressPath,
      Paint()
        ..color = GuardianRadarColors.progress
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // 3) 종합 완성도: 남보라 면 + 굵은 실선
    final completionPath = polygonPath(completionValues);
    canvas.drawPath(
      completionPath,
      Paint()
        ..color = GuardianRadarColors.completion.withValues(alpha: 0.22)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      completionPath,
      Paint()
        ..color = GuardianRadarColors.completion
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // 4) 평균 정답률: 주황 파선(면 없음). 5단원 미만 과목 꼭짓점은 속 빈 원.
    dashedPolygon(
      accuracyValues,
      Paint()
        ..color = GuardianRadarColors.accuracy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    for (var i = 0; i < n; i++) {
      final p = pointAt(i, accuracyValues[i].clamp(0.03, 1.0));
      if (accuracyConfirmed[i]) {
        canvas.drawCircle(p, 3.0, Paint()..color = GuardianRadarColors.accuracy);
      } else {
        canvas.drawCircle(p, 3.4, Paint()..color = Colors.white);
        canvas.drawCircle(
          p,
          3.4,
          Paint()
            ..color = GuardianRadarColors.accuracy
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
    }

    // 5) 권장 기준선: 호박색 점선
    final benchPaint = Paint()
      ..color = GuardianRadarColors.benchmark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var i = 0; i < n; i++) {
      _dash(canvas, pointAt(i, benchmarkRatio), pointAt((i + 1) % n, benchmarkRatio),
          benchPaint, 3, 3);
    }

    // 6) 선택된 과목 축 강조
    if (selectedIndex >= 0 && selectedIndex < n) {
      canvas.drawLine(
        center,
        pointAt(selectedIndex, 1.0),
        Paint()
          ..color = const Color(0xFF1D3557).withValues(alpha: 0.35)
          ..strokeWidth = 2.0,
      );
    }
  }

  void _dash(Canvas canvas, Offset start, Offset end, Paint paint, double dash,
      double gap) {
    final total = (end - start).distance;
    if (total <= 0) return;
    final dir = (end - start) / total;
    var drawn = 0.0;
    while (drawn < total) {
      final segEnd = math.min(drawn + dash, total);
      canvas.drawLine(start + dir * drawn, start + dir * segEnd, paint);
      drawn += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _GuardianRadarPainter old) =>
      old.selectedIndex != selectedIndex ||
      old.benchmarkRatio != benchmarkRatio ||
      old.radius != radius ||
      old.progressValues != progressValues ||
      old.accuracyValues != accuracyValues ||
      old.completionValues != completionValues ||
      old.accuracyConfirmed != accuracyConfirmed;
}
