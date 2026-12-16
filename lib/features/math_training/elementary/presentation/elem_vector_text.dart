/// 벡터 이름 위에 화살표를 그리는 글 조각(고3 기하). `a⃗` · `AB⃗`처럼 글자 뒤 화살표 결합 문자(U+20D7)로 쓴 벡터를
/// [elemMathText]가 이 위젯으로 바꿔, 두 글자 벡터(AB⃗)도 글자 전체 위에 화살표 하나를 긋는다(교과서 표기).
library;

import 'package:flutter/material.dart';

class ElemVectorText extends StatelessWidget {
  const ElemVectorText(this.name, {super.key});

  /// 벡터 이름(`a`, `AB`, `OP`).
  final String name;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final size = base.fontSize ?? 16;
    final color = base.color ?? const Color(0xFF222222);
    final style = base.copyWith(decoration: TextDecoration.none, height: 1.0);
    return Padding(
      padding: EdgeInsets.only(top: size * 0.32, left: 0.5, right: 1.5),
      child: CustomPaint(
        foregroundPainter: _VectorArrowPainter(color, size),
        child: Text(name, style: style, softWrap: false),
      ),
    );
  }
}

class _VectorArrowPainter extends CustomPainter {
  _VectorArrowPainter(this.color, this.fontSize);

  final Color color;
  final double fontSize;

  @override
  void paint(Canvas canvas, Size s) {
    final y = -fontSize * 0.06;
    final pen = Paint()
      ..color = color
      ..strokeWidth = (fontSize / 16).clamp(1.0, 2.2)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final x0 = s.width * 0.08, x1 = s.width - 0.5;
    canvas.drawLine(Offset(x0, y), Offset(x1, y), pen);
    final h = fontSize * 0.2;
    canvas.drawPath(
      Path()
        ..moveTo(x1 - h, y - h * 0.55)
        ..lineTo(x1, y)
        ..lineTo(x1 - h, y + h * 0.55),
      pen,
    );
  }

  @override
  bool shouldRepaint(covariant _VectorArrowPainter old) => old.color != color || old.fontSize != fontSize;
}
