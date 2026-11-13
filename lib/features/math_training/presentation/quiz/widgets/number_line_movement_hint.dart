import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 중등 음수 선 위의 이동용 (start, end, move, isRight) 추출.
/// 예: `( ) + 5 =` / `3 − ( ) =`. 실패하면 본문에서 식을 다시 찾는다.
/// 실패 시 null.
({int start, int end, int move, bool isRight})? _middleAddSubLineFrom(
  String? aRaw,
  String? op,
  String? bRaw,
) {
  final a = int.tryParse(aRaw ?? '');
  final b = int.tryParse(bRaw ?? '');
  if (a == null || b == null || op == null) return null;
  final end = op == '+' ? a + b : a - b;
  final delta = end - a;
  return (
    start: a,
    end: end,
    move: delta.abs(),
    isRight: delta >= 0,
  );
}

({int start, int end, int move, bool isRight})? parseMiddleIntegerNumberLine({
  required String question,
  required String answer,
  required String levelId,
}) {
  if (levelId.startsWith('M-INT-')) {
    final end = int.tryParse(answer.trim());
    if (end == null || end == 0 || end.abs() > 20) return null;
    return (
      start: 0,
      end: end,
      move: end.abs(),
      isRight: end >= 0,
    );
  }
  final isAdd = levelId.startsWith('M-ADD-');
  final isSub = levelId.startsWith('M-SUB-');
  if (!isAdd && !isSub) return null;
  final n = int.tryParse(levelId.length >= 7 ? levelId.substring(6) : '');
  if (n == null || n < 1 || n > 4) return null;

  final q = question.trim();
  final stem = q.split(RegExp(r'\n\s*1\.')).first.trim();
  // 괄호 없는 연합식 M-ADD-04: 그 이동을 수직선에 그린다.
  if (levelId == 'M-ADD-04') {
    final compact = stem.replaceAll(' ', '');
    final m = RegExp(r'^(-?\d+)([+\-])(-?\d+)').firstMatch(compact);
    if (m != null) {
      return _middleAddSubLineFrom(m.group(1), m.group(2), m.group(3));
    }
  }
  // Lv1~2: 본문만 a±b. 객관식 보기의 5+3 같은 식은 무시.
  if (n == 1) {
    final pair = RegExp(
      r'\(?(-?\d+)\)?\s*([+\-])\s*\(?(-?\d+)\)?',
    ).firstMatch(stem);
    return _middleAddSubLineFrom(
      pair?.group(1),
      pair?.group(2),
      pair?.group(3),
    );
  }
  final binary = RegExp(
    r'^\(?(-?\d+)\)?\s*([+\-])\s*\(?(-?\d+)\)?\s*=',
  ).firstMatch(q);
  if (binary != null) {
    return _middleAddSubLineFrom(binary.group(1), binary.group(2), binary.group(3));
  }

  final first = RegExp(r'^\(?(-?\d+)\)?').firstMatch(q);
  final endVal = int.tryParse(answer.trim());
  if (first == null || endVal == null) return null;
  final start = int.tryParse(first.group(1)!);
  if (start == null) return null;
  final delta = endVal - start;
  if (delta.abs() > 40) return null;
  return (
    start: start,
    end: endVal,
    move: delta.abs(),
    isRight: delta >= 0,
  );
}

/// A−B 뺄셈 수직선. 시작값·정답을 포함해 [tickCount]개 눈금이 보이도록 범위 계산.
(int, int) computeNumberLineFocusedRange(
  int start,
  int end, {
  int tickCount = 15,
}) {
  final low = math.min(start, end);
  final high = math.max(start, end);
  final innerTicks = high - low + 1;
  final pad = tickCount - innerTicks;

  if (pad >= 0) {
    final padBefore = pad ~/ 2;
    final padAfter = pad - padBefore;
    var minV = low - padBefore;
    var maxV = high + padAfter;
    if (minV < 0) {
      maxV -= minV;
      minV = 0;
    }
    while (maxV - minV + 1 < tickCount) {
      maxV++;
    }
    while (maxV - minV + 1 > tickCount) {
      maxV--;
    }
    return (minV, maxV);
  }

  var minV = low;
  var maxV = high;
  while (maxV - minV + 1 > tickCount) {
    if (minV < start) {
      minV++;
    } else if (maxV > start) {
      maxV--;
    } else if (maxV > end) {
      maxV--;
    } else {
      minV++;
    }
  }
  return (minV, maxV);
}

class NumberLineMovementHint extends StatelessWidget {
  const NumberLineMovementHint({
    super.key,
    required this.start,
    required this.end,
    required this.move,
    this.isAddition = true,
    this.earlyAdditionStyle = false,
    this.useFocusedRange = false,
  });

  final int start;
  final int end;
  final int move;
  final bool isAddition;
  final bool earlyAdditionStyle;
  /// 두 자리 − 한 자리 뺄셈: A와 정답이 들어가도록 15칸 수직선.
  final bool useFocusedRange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // 음수 선 안내 수직선. 중등 다른 영역(좌표·범위)과 안 겹치도록 너무 넓지 않게.
    // scaledFont로 태블릿 비율에 맞춰 글자 크기 축소.
    final headerFont = scaledFont(context, 9.5);
    final labelBase = scaledFont(context, 9);
    final stepBase = scaledFont(context, 8);
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB0BEC5), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            earlyAdditionStyle && isAddition
                ? '0~10 수직선에서 $start + $move : 이 선으로 한 칸씩 (오른쪽)'
                : '수직선으로 생각하기: $start에서 ${isAddition ? "오른쪽으로" : "왼쪽으로"} $move칸 이동',
            style: theme.textTheme.labelMedium?.copyWith(
              color: const Color(0xFF455A64),
              fontWeight: FontWeight.w800,
              fontSize: headerFont,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: useFocusedRange ? 118 : 112,
            child: CustomPaint(
              painter: _NumberLineMovementPainter(
                start: start,
                end: end,
                move: move,
                isAddition: isAddition,
                earlyAdditionStyle: earlyAdditionStyle,
                useFocusedRange: useFocusedRange,
                labelFontSize: labelBase,
                stepFontSize: stepBase,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberLineMovementPainter extends CustomPainter {
  const _NumberLineMovementPainter({
    required this.start,
    required this.end,
    required this.move,
    required this.isAddition,
    required this.earlyAdditionStyle,
    required this.useFocusedRange,
    required this.labelFontSize,
    required this.stepFontSize,
  });

  final int start;
  final int end;
  final int move;
  final bool isAddition;
  final bool earlyAdditionStyle;
  final bool useFocusedRange;
  final double labelFontSize;
  final double stepFontSize;

  @override
  void paint(Canvas canvas, Size size) {
    if (earlyAdditionStyle && isAddition && start >= 0 && end <= 10 && move > 0 && start + move == end) {
      // Early elementary a + b visual: fixed 0~10 line, two blue curves, ? at answer position.
      // Builds inductive reasoning: see the path to the sum, guess the ? 
      final minValue = 0;
      final maxValue = 10;
      final span = (maxValue - minValue).toDouble();
      final left = 18.0;
      final right = size.width - 18.0;
      final axisY = size.height * 0.58;
      final usableWidth = right - left;

      double xFor(int value) => left + (value - minValue) / span * usableWidth;

      final axisPaint = Paint()
        ..color = const Color(0xFF546E7A)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(left, axisY), Offset(right, axisY), axisPaint);

      final tickPaint = Paint()
        ..color = const Color(0xFF78909C)
        ..strokeWidth = 1.4;
      final labelStyle = TextStyle(
        color: Color(0xFF455A64),
        fontSize: labelFontSize,
        fontWeight: FontWeight.w700,
      );
      for (var value = 0; value <= 10; value++) {
        final x = xFor(value);
        final tickHeight = (value == 0 || value == 10) ? 16.0 : 10.0;
        canvas.drawLine(
          Offset(x, axisY - tickHeight / 2),
          Offset(x, axisY + tickHeight / 2),
          tickPaint,
        );
        _drawCenteredText(canvas, '$value', Offset(x, axisY + 18), labelStyle);
      }

      final accent = const Color(0xFF2F6FED);
      final curvePaint = Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;

      // first curve: 0 to a (start), label "a" above
      final x0 = xFor(0);
      final xa = xFor(start);
      final ctrlY1 = axisY - 30;
      final path1 = Path()
        ..moveTo(x0, axisY - 8)
        ..quadraticBezierTo((x0 + xa) / 2, ctrlY1, xa, axisY - 8);
      canvas.drawPath(path1, curvePaint);
      _drawCenteredText(
        canvas,
        '$start',
        Offset((x0 + xa) / 2, axisY - 46),
        labelStyle.copyWith(color: accent, fontWeight: FontWeight.bold, fontSize: labelFontSize + 1),
      );

      // second curve: a to end (a+b), label "+b" above
      final xb = xFor(end);
      final ctrlY2 = axisY - 30;
      final path2 = Path()
        ..moveTo(xa, axisY - 8)
        ..quadraticBezierTo((xa + xb) / 2, ctrlY2, xb, axisY - 8);
      canvas.drawPath(path2, curvePaint);
      _drawCenteredText(
        canvas,
        '+$move',
        Offset((xa + xb) / 2, axisY - 46),
        labelStyle.copyWith(color: accent, fontWeight: FontWeight.bold, fontSize: stepFontSize + 2),
      );

      // ? at the answer position (end), to induce the sum
      final qStyle = labelStyle.copyWith(
        color: Colors.redAccent,
        fontSize: labelFontSize + 7,
        fontWeight: FontWeight.bold,
      );
      _drawCenteredText(canvas, '?', Offset(xb, axisY - 40), qStyle);

      // small dot at end
      final dotPaint = Paint()..color = accent;
      canvas.drawCircle(Offset(xb, axisY), 5, dotPaint);

      // arrow at end of second curve
      _drawArrowHead(canvas, Offset(xb, axisY - 8), true, curvePaint);

      return;
    }

    // 일반 수직선 / 두 자리−한 자리 뺄셈(15칸 집중 범위)
    final int minValue;
    final int maxValue;
    if (useFocusedRange) {
      final range = computeNumberLineFocusedRange(start, end);
      minValue = range.$1;
      maxValue = range.$2;
    } else {
      minValue = math.min(-10, math.min(start, end) - 1);
      maxValue = math.max(10, math.max(start, end) + 1);
    }
    final span = (maxValue - minValue).toDouble();
    final left = 18.0;
    final right = size.width - 18.0;
    final axisY = size.height * 0.56;
    final usableWidth = right - left;

    double xFor(int value) => left + (value - minValue) / span * usableWidth;

    final axisPaint = Paint()
      ..color = const Color(0xFF546E7A)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left, axisY), Offset(right, axisY), axisPaint);

    final arrowPaint = Paint()
      ..color = const Color(0xFF546E7A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    _drawArrowHead(canvas, Offset(right, axisY), true, arrowPaint);

    final tickPaint = Paint()
      ..color = const Color(0xFF78909C)
      ..strokeWidth = 1.4;
    final labelStyle = TextStyle(
      color: Color(0xFF455A64),
      fontSize: labelFontSize,
      fontWeight: FontWeight.w700,
    );
    for (var value = minValue; value <= maxValue; value++) {
      final x = xFor(value);
      final isEndpoint = value == start || value == end;
      final tickHeight = value == 0 || isEndpoint ? 16.0 : 10.0;
      canvas.drawLine(
        Offset(x, axisY - tickHeight / 2),
        Offset(x, axisY + tickHeight / 2),
        tickPaint,
      );
      final showLabel = useFocusedRange ||
          value == 0 ||
          isEndpoint ||
          (!useFocusedRange && value.isEven);
      if (showLabel) {
        final labelStyleForValue = isEndpoint
            ? labelStyle.copyWith(
                fontWeight: FontWeight.w900,
                color: value == start
                    ? const Color(0xFFE65100)
                    : const Color(0xFF0D47A1),
              )
            : labelStyle;
        _drawCenteredText(
          canvas,
          '$value',
          Offset(x, axisY + 20),
          labelStyleForValue,
        );
      }
    }

    final movementPaint = Paint()
      ..color = const Color(0xFF1976D2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final startX = xFor(start);
    final endX = xFor(end);
    final controlY = axisY - 34;
    final path = Path()
      ..moveTo(startX, axisY - 10)
      ..quadraticBezierTo((startX + endX) / 2, controlY, endX, axisY - 10);
    canvas.drawPath(path, movementPaint);
    _drawArrowHead(
      canvas,
      Offset(endX, axisY - 10),
      endX >= startX,
      movementPaint,
    );

    final startPaint = Paint()..color = const Color(0xFF1565C0);
    final endPaint = Paint()..color = const Color(0xFF1976D2);
    canvas.drawCircle(Offset(startX, axisY), 6.5, startPaint);
    canvas.drawCircle(Offset(endX, axisY), 7.5, endPaint);

    // 힌트 숫자가 눈금과 겹치지 않게 이동 곡선 위에 +a / −a 표시.
    final maxStepDots = useFocusedRange ? 9 : 6;
    if (move >= 1 && move <= maxStepDots) {
      final stepPaint = Paint()
        ..color = const Color(0xFF42A5F5)
        ..style = PaintingStyle.fill;
      final dir = isAddition ? 1 : -1;
      for (int step = 1; step < move; step++) {
        final interVal = start + step * dir;
        canvas.drawCircle(Offset(xFor(interVal), axisY), 3.2, stepPaint);
      }
    }

    if (move > 0) {
      final deltaLabel = isAddition ? '+$move' : '??move';
      _drawCenteredText(
        canvas,
        deltaLabel,
        Offset((startX + endX) / 2, axisY - 48),
        labelStyle.copyWith(
          color: const Color(0xFF1565C0),
          fontWeight: FontWeight.w900,
          fontSize: labelFontSize + 2,
        ),
      );
    }
  }

  void _drawArrowHead(
    Canvas canvas,
    Offset tip,
    bool pointsRight,
    Paint paint,
  ) {
    final direction = pointsRight ? -1.0 : 1.0;
    canvas.drawLine(tip, tip + Offset(direction * 9, -6), paint);
    canvas.drawLine(tip, tip + Offset(direction * 9, 6), paint);
  }

  void _drawCenteredText(
    Canvas canvas,
    String text,
    Offset center,
    TextStyle style,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _NumberLineMovementPainter oldDelegate) {
    return start != oldDelegate.start ||
        end != oldDelegate.end ||
        move != oldDelegate.move ||
        isAddition != oldDelegate.isAddition ||
        earlyAdditionStyle != oldDelegate.earlyAdditionStyle ||
        useFocusedRange != oldDelegate.useFocusedRange ||
        labelFontSize != oldDelegate.labelFontSize ||
        stepFontSize != oldDelegate.stepFontSize;
  }
}
