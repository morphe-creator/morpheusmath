import 'package:flutter/material.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';

/// 시간(X) × 정답률(Y) 4분면 진단 차트.
class GuardianQuadrantChart extends StatelessWidget {
  const GuardianQuadrantChart({
    super.key,
    required this.points,
  });

  final List<QuadrantPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Container(
        key: const ValueKey('guardian-quadrant-empty'),
        height: 150,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Text(
          '아직 문항 풀이 시간 기록이 없어요.\n문제를 풀면 풀이 속도 × 정답률 4분면 진단이 표시돼요.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.45,
            color: Color(0xFF64748B),
          ),
        ),
      );
    }

    return SizedBox(
      height: 165,
      width: double.infinity,
      child: CustomPaint(
        key: const ValueKey('guardian-quadrant-paint'),
        painter: _QuadrantPainter(points: points),
      ),
    );
  }
}

class _QuadrantPainter extends CustomPainter {
  const _QuadrantPainter({required this.points});

  final List<QuadrantPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    const padL = 28.0;
    const padR = 10.0;
    const padT = 10.0;
    const padB = 22.0;
    final rect = Rect.fromLTRB(
      padL,
      padT,
      size.width - padR,
      size.height - padB,
    );
    if (rect.width <= 20 || rect.height <= 20) return;

    // 기준선: X = 45초(빠름/느림), Y = 70%(낮음/높음)
    const maxSec = 120.0;
    final splitX = rect.left + rect.width * (45.0 / maxSec);
    final splitY = rect.bottom - rect.height * 0.70;

    // 4분면 배경
    canvas.drawRect(
      Rect.fromLTRB(rect.left, rect.top, splitX, splitY),
      Paint()..color = const Color(0xFFDCFCE7).withValues(alpha: 0.65),
    );
    canvas.drawRect(
      Rect.fromLTRB(splitX, rect.top, rect.right, splitY),
      Paint()..color = const Color(0xFFDBEAFE).withValues(alpha: 0.65),
    );
    canvas.drawRect(
      Rect.fromLTRB(rect.left, splitY, splitX, rect.bottom),
      Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: 0.7),
    );
    canvas.drawRect(
      Rect.fromLTRB(splitX, splitY, rect.right, rect.bottom),
      Paint()..color = const Color(0xFFFEE2E2).withValues(alpha: 0.65),
    );

    // 테두리 및 십자 기준선
    final borderPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRect(rect, borderPaint);

    final axisPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(splitX, rect.top), Offset(splitX, rect.bottom), axisPaint);
    canvas.drawLine(Offset(rect.left, splitY), Offset(rect.right, splitY), axisPaint);

    // 4분면 라벨
    _drawLabel(canvas, '빠르고 정확', Offset(rect.left + 4, rect.top + 3), const Color(0xFF166534));
    _drawLabel(canvas, '꼼꼼한 이해', Offset(splitX + 4, rect.top + 3), const Color(0xFF1E40AF));
    _drawLabel(canvas, '성급함·찍기 주의', Offset(rect.left + 4, rect.bottom - 15), const Color(0xFFB45309));
    _drawLabel(canvas, '개념 재학습 필요', Offset(splitX + 4, rect.bottom - 15), const Color(0xFF991B1B));

    // 축 라벨
    _drawLabel(canvas, '빠름', Offset(rect.left, rect.bottom + 4), const Color(0xFF64748B));
    _drawLabel(canvas, '풀이시간 → 느림', Offset(rect.right - 74, rect.bottom + 4), const Color(0xFF64748B));
    _drawLabel(canvas, '100%', Offset(1, rect.top), const Color(0xFF64748B));
    _drawLabel(canvas, '0%', Offset(8, rect.bottom - 10), const Color(0xFF64748B));

    // 측정된 과목 포인트
    for (final p in points) {
      final nx = (p.avgSeconds / maxSec).clamp(0.05, 0.95);
      final ny = (p.accuracyPercent / 100.0).clamp(0.05, 0.95);
      final pos = Offset(
        rect.left + rect.width * nx,
        rect.bottom - rect.height * ny,
      );
      canvas.drawCircle(pos, 5.5, Paint()..color = p.quadrant.color);
      canvas.drawCircle(pos, 2.3, Paint()..color = Colors.white);
      _drawLabel(
        canvas,
        p.labelKo,
        Offset((pos.dx + 7).clamp(rect.left, rect.right - 26), pos.dy - 6),
        const Color(0xFF0F172A),
        bold: true,
      );
    }
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset offset,
    Color color, {
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _QuadrantPainter oldDelegate) =>
      oldDelegate.points != points;
}
