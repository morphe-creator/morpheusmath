import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'elem_ink.dart';

enum ElemProbabilityReference {
  overlap(
    '겹치는 사건을 한 번만 세기',
    '두 원 전체가 합사건 A ∪ B이고, 가운데 진한 부분이 교집합 A ∩ B예요.',
    'A와 B를 따로 더하면 교집합을 두 번 세요. 그래서 P(A ∪ B) = P(A) + P(B) − P(A ∩ B)예요.',
  ),
  conditional(
    '조건에 맞는 결과만 남기기',
    'A를 조건으로 정하면 분모는 원 전체 A예요. 그 안에서 B에도 속하는 부분은 A ∩ B예요.',
    '같은 확률의 결과로 세면 이 그림에서는 4개 중 2개예요. 일반적으로 P(A) > 0일 때 P(B|A) = P(A ∩ B) ÷ P(A)예요.',
  ),
  positions(
    '성공하는 자리 먼저 고르기',
    '세 번 중 두 번 성공하는 순서는 성공·성공·실패, 성공·실패·성공, 실패·성공·성공이에요.',
    '성공 확률 p가 매번 같고 시행들이 독립이면 각 줄은 p²(1 − p)예요. 자리가 3가지라 전부 3p²(1 − p)예요.',
  ),
  density(
    '정규분포는 구간의 넓이로 읽기',
    '평균 m을 중심으로 좌우가 대칭인 종 모양이에요. a와 b 사이에 칠한 넓이가 P(a ≤ X ≤ b)예요.',
    '곡선 아래 전체 넓이는 1이에요. 한 점의 넓이는 0이라 구간 끝점을 포함해도 확률은 같아요.',
  );

  const ElemProbabilityReference(
    this.title,
    this.diagramLabel,
    this.explanation,
  );
  final String title;
  final String diagramLabel;
  final String explanation;
}

ElemProbabilityReference? elemProbabilityReferenceFor(
  String treeId,
  String title,
) {
  if (treeId == '고3-확률-02' &&
      (title.contains('합사건과 곱사건') || title.contains('덧셈정리:'))) {
    return ElemProbabilityReference.overlap;
  }
  if (treeId == '고3-확률-03' && title.contains('조건부확률:')) {
    return ElemProbabilityReference.conditional;
  }
  if (treeId == '고3-확률-05' && title.contains('공식 유도:')) {
    return ElemProbabilityReference.positions;
  }
  if (treeId == '고3-통계-03' &&
      (title.contains('연속확률변수와 확률밀도함수') || title.contains('종 모양'))) {
    return ElemProbabilityReference.density;
  }
  return null;
}

class ElemProbabilityReferenceButton extends StatelessWidget {
  const ElemProbabilityReferenceButton({super.key, required this.reference});

  final ElemProbabilityReference reference;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      key: const ValueKey('elem-probability-reference'),
      style: elemInkToolStyle(active: false),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(reference.title),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  image: true,
                  label: reference.diagramLabel,
                  child: AspectRatio(
                    aspectRatio: 400 / 150,
                    child: CustomPaint(painter: _ReferencePainter(reference)),
                  ),
                ),
                const SizedBox(height: 12),
                ExcludeSemantics(child: Text(reference.diagramLabel)),
                const SizedBox(height: 8),
                Text(reference.explanation),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('닫기'),
            ),
          ],
        ),
      ),
      child: const Text('참고자료'),
    );
  }
}

class _ReferencePainter extends CustomPainter {
  const _ReferencePainter(this.reference);

  final ElemProbabilityReference reference;
  static const _ink = Color(0xff193644);
  static const _blue = Color(0xff235872);
  static const _tint = Color(0xffdceef2);
  static const _orange = Color(0xffae532e);

  Paint fill(Color color) => Paint()..color = color;
  Paint stroke(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  void label(Canvas c, String text, double x, double y, {Color color = _ink}) {
    final p = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(c, Offset(x - p.width / 2, y - p.height / 2));
    p.dispose();
  }

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 400, size.height / 150);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(1, 1, 398, 148),
        const Radius.circular(12),
      ),
      fill(const Color(0xfff4f8f6)),
    );
    switch (reference) {
      case ElemProbabilityReference.overlap:
      case ElemProbabilityReference.conditional:
        final condition = reference == ElemProbabilityReference.conditional;
        const a = Offset(164, 72);
        const b = Offset(236, 72);
        const radius = 57.0;
        c.drawCircle(a, radius, fill(_tint));
        if (!condition) c.drawCircle(b, radius, fill(_tint));
        c.save();
        c.clipPath(Path()..addOval(Rect.fromCircle(center: a, radius: radius)));
        c.drawCircle(b, radius, fill(_blue));
        c.restore();
        c.drawCircle(a, radius, stroke(_blue));
        c.drawCircle(b, radius, stroke(condition ? _orange : _blue));
        label(c, 'A', 144, 45);
        label(c, 'B', 255, 45);
        if (condition) {
          for (final x in [137.0, 197.0, 252.0]) {
            for (final y in [74.0, 97.0]) {
              c.drawCircle(
                Offset(x, y),
                4,
                fill(x == 197 ? Colors.white : _ink),
              );
            }
          }
        } else {
          label(c, '∩', 200, 78, color: Colors.white);
        }
      case ElemProbabilityReference.positions:
        for (var fail = 0; fail < 3; fail++) {
          for (var i = 0; i < 3; i++) {
            final x = 116.0 + i * 54;
            final y = 34.0 + (2 - fail) * 41;
            c.drawCircle(Offset(x, y), 15, fill(i == fail ? _orange : _blue));
            label(c, i == fail ? '×' : '✓', x, y, color: Colors.white);
          }
          label(c, 'p²(1 − p)', 300, 34.0 + (2 - fail) * 41);
        }
      case ElemProbabilityReference.density:
        double y(double z) => 117 - 92 * math.exp(-z * z / 2);
        double x(double z) => 200 + 48 * z;
        final area = Path()..moveTo(x(-0.8), 117);
        for (var i = 0; i <= 40; i++) {
          final z = -0.8 + 1.95 * i / 40;
          area.lineTo(x(z), y(z));
        }
        area.lineTo(x(1.15), 117);
        area.close();
        c.drawPath(area, fill(const Color(0xff72b5c1)));
        final curve = Path()..moveTo(x(-3.25), y(-3.25));
        for (var i = 1; i <= 100; i++) {
          final z = -3.25 + 6.5 * i / 100;
          curve.lineTo(x(z), y(z));
        }
        c.drawPath(curve, stroke(_blue));
        c.drawLine(const Offset(37, 117), const Offset(363, 117), stroke(_ink));
        for (final (z, name) in [(-0.8, 'a'), (0.0, 'm'), (1.15, 'b')]) {
          c.drawLine(Offset(x(z), 114), Offset(x(z), 121), stroke(_ink));
          label(c, name, x(z), 133);
        }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_ReferencePainter oldDelegate) =>
      oldDelegate.reference != reference;
}
