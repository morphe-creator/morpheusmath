/// 벤 다이어그램([ElemVennFigure]) 그리기(고1 집합).
///
/// 원 1~3개를 전체집합 직사각형 안에 두고, 영역마다 원소 글을 적고, [ElemVennFigure.shaded] 영역만 칠한다.
/// 영역 모양은 원 경로를 교집합 · 차집합으로 합쳐 만든다(그림 파일 없음).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const Color _vennInk = Color(0xFF2A241C);
const Color _vennShade = Color(0x664A90C8);
const Color _vennPaper = Color(0xFFFFFFFF);
const List<Color> _vennRing = [Color(0xFFD84343), Color(0xFF3F6FB5), Color(0xFF3D8B4F)];

class ElemVennView extends StatelessWidget {
  const ElemVennView(this.figure, {super.key});

  final ElemVennFigure figure;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 320,
        height: 240,
        child: CustomPaint(painter: ElemVennPainter(figure)),
      );
}

/// 원 배치 · 영역 글자 자리(320×240 기준).
class ElemVennLayout {
  ElemVennLayout._(this.centers, this.radius, this.anchors);

  factory ElemVennLayout.of(ElemVennFigure f) {
    final s = f.sets;
    switch (s.length) {
      case 1:
        return ElemVennLayout._(
          const [Offset(160, 125)],
          80,
          {s[0]: const Offset(160, 125), '': const Offset(42, 215)},
        );
      case 2:
        final a = s[0], b = s[1];
        return ElemVennLayout._(
          const [Offset(125, 125), Offset(195, 125)],
          72,
          {
            a: const Offset(95, 125),
            '$a$b': const Offset(160, 125),
            b: const Offset(225, 125),
            '': const Offset(36, 218),
          },
        );
      default:
        final a = s[0], b = s[1], c = s[2];
        return ElemVennLayout._(
          const [Offset(130, 100), Offset(190, 100), Offset(160, 152)],
          62,
          {
            a: const Offset(103, 84),
            b: const Offset(217, 84),
            c: const Offset(160, 190),
            '$a$b': const Offset(160, 74),
            '$a$c': const Offset(126, 142),
            '$b$c': const Offset(194, 142),
            '$a$b$c': const Offset(160, 118),
            '': const Offset(34, 222),
          },
        );
    }
  }

  final List<Offset> centers;
  final double radius;
  final Map<String, Offset> anchors;
}

class ElemVennPainter extends CustomPainter {
  const ElemVennPainter(this.figure);

  final ElemVennFigure figure;

  static const Rect _box = Rect.fromLTWH(8, 22, 304, 212);

  Path _circle(Offset c, double r) => Path()..addOval(Rect.fromCircle(center: c, radius: r));

  /// 영역 이름 → 그 영역 경로.
  Path _region(ElemVennLayout l, String code) {
    final sets = figure.sets;
    final inside = <int>[];
    final outside = <int>[];
    var rest = code;
    for (var i = 0; i < sets.length; i++) {
      if (rest.startsWith(sets[i])) {
        inside.add(i);
        rest = rest.substring(sets[i].length);
      } else {
        outside.add(i);
      }
    }
    var path = inside.isEmpty ? (Path()..addRect(_box)) : _circle(l.centers[inside.first], l.radius);
    for (final i in inside.skip(1)) {
      path = Path.combine(PathOperation.intersect, path, _circle(l.centers[i], l.radius));
    }
    for (final i in outside) {
      path = Path.combine(PathOperation.difference, path, _circle(l.centers[i], l.radius));
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final l = ElemVennLayout.of(figure);
    canvas.drawRect(_box, Paint()..color = _vennPaper);
    for (final code in figure.shaded) {
      if (!l.anchors.containsKey(code)) continue;
      canvas.drawPath(_region(l, code), Paint()..color = _vennShade);
    }
    canvas.drawRect(
      _box,
      Paint()
        ..color = _vennInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    if (figure.universe.isNotEmpty) {
      _text(canvas, figure.universe, const Offset(20, 10), 18, bold: true);
    }
    for (var i = 0; i < figure.sets.length; i++) {
      final c = l.centers[i];
      canvas.drawCircle(
        c,
        l.radius,
        Paint()
          ..color = _vennRing[i % _vennRing.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      // 집합 이름은 원 바깥 위쪽(셋째 원은 아래쪽)에 적는다.
      final dy = i == 2 ? l.radius + 12 : -l.radius - 10;
      final dx = figure.sets.length == 1
          ? 0.0
          : i == 0
              ? -l.radius * 0.55
              : i == 1
                  ? l.radius * 0.55
                  : l.radius * 0.8;
      _text(canvas, figure.sets[i], c + Offset(dx, dy), 18, bold: true, color: _vennRing[i % _vennRing.length]);
    }
    for (final e in figure.regions.entries) {
      final at = l.anchors[e.key];
      if (at == null || e.value.isEmpty) continue;
      _items(canvas, e.value, at);
    }
  }

  /// 원소 여러 개는 한 줄에 최대 3개씩 줄을 바꿔 적는다.
  void _items(Canvas canvas, List<String> items, Offset at) {
    final lines = <String>[];
    for (var i = 0; i < items.length; i += 3) {
      lines.add(items.sublist(i, i + 3 > items.length ? items.length : i + 3).join(', '));
    }
    const h = 17.0;
    final top = at.dy - (lines.length - 1) * h / 2;
    for (var i = 0; i < lines.length; i++) {
      _text(canvas, lines[i], Offset(at.dx, top + i * h), 15);
    }
  }

  void _text(Canvas canvas, String s, Offset center, double size, {bool bold = false, Color color = _vennInk}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(color: color, fontSize: size, fontWeight: bold ? FontWeight.w900 : FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant ElemVennPainter old) => elemFigureKey(old.figure) != elemFigureKey(figure);
}
