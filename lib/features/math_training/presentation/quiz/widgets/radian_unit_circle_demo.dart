import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 호도법(고등 H-GEO-01 'Lv1 삼각비(호도법)') 이해를 위한 단위원(r=1) 인터랙티브 데모
/// (중등 M-GEO-50에서 고등 도형 탭으로 이동)
/// - 시초선(양의 x축) 기준으로 동경(ray) 회전
/// - 각 증가(15° 단위) 시 호(arc)와 호의 길이(θ) 시각화
/// - r=1이므로 호의 길이 = 라디안 각도값
class RadianUnitCircleDemo extends StatefulWidget {
  const RadianUnitCircleDemo({super.key});

  @override
  State<RadianUnitCircleDemo> createState() => _RadianUnitCircleDemoState();
}

class _RadianUnitCircleDemoState extends State<RadianUnitCircleDemo> {
  double _angleDeg = 0.0; // 현재 각도 (도)

  void _changeAngle(double delta) {
    setState(() {
      _angleDeg = (_angleDeg + delta) % 360;
      if (_angleDeg < 0) _angleDeg += 360;
    });
  }

  void _reset() {
    setState(() {
      _angleDeg = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rad = _angleDeg * math.pi / 180;
    final radStr = rad.toStringAsFixed(2);
    final piStr = (_angleDeg / 180).toStringAsFixed(2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: scaled(context, 220).clamp(160.0, 400.0),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black26),
          ),
          child: CustomPaint(
            painter: _UnitCirclePainter(
              angleDeg: _angleDeg,
              labelFontSize: scaledFont(context, 11),
              unitFontSize: scaledFont(context, 11),
              initFontSize: scaledFont(context, 10),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '현재 각도: ${_angleDeg.toStringAsFixed(1)}° = ${piStr}π rad ≈ $radStr rad',
          style: TextStyle(fontSize: scaledFont(context, 13), fontWeight: FontWeight.bold, color: Colors.black87),
          textAlign: TextAlign.center,
        ),
        Text(
          '호의 길이 (r=1): θ = $radStr (단위원에서 호 길이 = 라디안 값)',
          style: TextStyle(fontSize: scaledFont(context, 12), color: Colors.blueGrey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: () => _changeAngle(-15),
              icon: const Icon(Icons.remove),
              label: const Text('-15°'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade700),
            ),
            ElevatedButton.icon(
              onPressed: () => _changeAngle(15),
              icon: const Icon(Icons.add),
              label: const Text('+15°'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
            ),
            OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              label: const Text('초기화 (0°)'),
            ),
            // 빠른 설정 예
            for (final deg in [30, 45, 90, 180, 270])
              TextButton(
                onPressed: () => setState(() => _angleDeg = deg.toDouble()),
                child: Text('${deg}°'),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '※ 반지름 1인 원에서 호의 길이는 라디안 각도와 같습니다. 각을 늘려보며 호 길이 변화를 관찰하세요!',
          style: TextStyle(fontSize: scaledFont(context, 11), color: Colors.black54),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _UnitCirclePainter extends CustomPainter {
  final double angleDeg;
  final double labelFontSize;
  final double unitFontSize;
  final double initFontSize;

  _UnitCirclePainter({
    required this.angleDeg,
    required this.labelFontSize,
    required this.unitFontSize,
    required this.initFontSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 10; // 약간 아래로
    final r = (size.height * 0.32).clamp(50.0, 140.0); // 단위원 반지름, 태블릿에서 비례 확대

    final axisPaint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 1.5;

    // 축
    canvas.drawLine(Offset(cx - r - 15, cy), Offset(cx + r + 15, cy), axisPaint);
    canvas.drawLine(Offset(cx, cy - r - 15), Offset(cx, cy + r + 15), axisPaint);

    // 원
    final circlePaint = Paint()
      ..color = Colors.blueGrey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(cx, cy), r, circlePaint);

    // 단위 원 라벨
    final textPainter = TextPainter(
      text: TextSpan(text: 'r=1', style: TextStyle(fontSize: unitFontSize, color: Colors.blueGrey)),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(cx + r + 2, cy - 10));

    // 시초선 (양의 x축) 표시
    final initPaint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 2;
    canvas.drawLine(Offset(cx, cy), Offset(cx + r, cy), initPaint);

    // 현재 동경 (ray)
    final rad = angleDeg * math.pi / 180;
    final px = cx + r * math.cos(rad);
    final py = cy - r * math.sin(rad); // 수학 y up -> canvas y down

    final rayPaint = Paint()
      ..color = Colors.deepOrange
      ..strokeWidth = 2.5;
    canvas.drawLine(Offset(cx, cy), Offset(px, py), rayPaint);

    // 호 (arc) - 0 to θ
    if (angleDeg > 0) {
      final arcPaint = Paint()
        ..color = Colors.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
      // startAngle 0 (양 x), sweepAngle rad (시계 반대)
      canvas.drawArc(rect, 0, -rad, false, arcPaint); // - because y flip? Wait adjust
      // 실제 flutter drawArc 는 시계방향? 테스트 위해 부호 조정
      // 간단히 path 로 다시 그림
    }

    // 호를 path로 정확히 (시계 반대 방향)
    if (angleDeg > 0) {
      final arcPath = Path();
      final startAngle = 0.0;
      final sweep = -rad; // canvas y down 고려
      arcPath.addArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), startAngle, sweep);
      final arcP = Paint()
        ..color = Colors.green.shade600
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(arcPath, arcP);
    }

    // 원 위 점
    final dotPaint = Paint()..color = Colors.deepOrange;
    canvas.drawCircle(Offset(px, py), 4, dotPaint);

    // 라벨
    final labelStyle = TextStyle(fontSize: labelFontSize, color: Colors.black87, fontWeight: FontWeight.bold);
    final tp = TextPainter(text: TextSpan(text: 'θ', style: labelStyle), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, Offset(px + 5, py - 5));

    // 시초선 라벨
    final initLabel = TextPainter(text: TextSpan(text: '시초선', style: TextStyle(fontSize: initFontSize, color: Colors.redAccent)), textDirection: TextDirection.ltr)..layout();
    initLabel.paint(canvas, Offset(cx + r - 5, cy + 5));
  }

  @override
  bool shouldRepaint(covariant _UnitCirclePainter oldDelegate) {
    return oldDelegate.angleDeg != angleDeg;
  }
}
