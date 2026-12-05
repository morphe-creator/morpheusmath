/// 중등 과학 남은 단원(rest) 개념 흐름용 그림 틀 — 과학 폴더 안 전용, 공용 틀은 건드리지 않는다.
///
/// 단원마다 그림 그리기 코드를 새로 쓰지 않고 자료(spec)만 적어 등록한다.
/// - `<p>_photo:<i>` 단원 사진(기존 StudyImage 자산)
/// - `<p>_graph:<이름>` 그래프(실제로 휘는 양은 smooth: true → 매끄러운 곡선, 곧은 비례는 직선)
/// - `<p>_bars:<이름>` 막대그래프
/// - `<p>_diagram:<이름>` 상자 · 원 · 화살표 · 글로 그린 모식도(설계 400 × h)
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';

import 'sci_fig_kit.dart';

/// 그래프 선 하나. [pts] 는 자료 좌표. [smooth] 면 매끄러운 곡선.
class SciSeries {
  const SciSeries(this.label, this.color, this.pts, {this.smooth = false, this.labelAt, this.dashed = false, this.dots = false});
  final String label;
  final Color color;
  final List<Offset> pts;
  final bool smooth, dashed, dots;
  final Offset? labelAt;
}

class SciGraphSpec {
  const SciGraphSpec({
    required this.xLabel,
    required this.yLabel,
    required this.xMax,
    required this.yMax,
    this.xMin = 0,
    this.yMin = 0,
    required this.xTicks,
    required this.yTicks,
    required this.series,
    this.marks = const [],
    this.note,
    this.h = 250,
  });
  final String xLabel, yLabel;
  final double xMin, xMax, yMin, yMax, h;
  final List<double> xTicks, yTicks;
  final List<SciSeries> series;

  /// (자료 좌표, 글, 색) 점 표시.
  final List<(Offset, String, Color)> marks;
  final String? note;
}

String _num(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

class SciGraphPainter extends CustomPainter {
  const SciGraphPainter(this.g, this.acc);
  final SciGraphSpec g;
  final Color acc;
  @override
  void paint(Canvas c, Size s) {
    final o = Offset(58, g.h - 40);
    const w = 300.0;
    final h = g.h - 80;
    Offset pt(Offset d) => o + Offset((d.dx - g.xMin) / (g.xMax - g.xMin) * w, -(d.dy - g.yMin) / (g.yMax - g.yMin) * h);
    for (final y in g.yTicks) {
      c.drawLine(pt(Offset(g.xMin, y)), pt(Offset(g.xMax, y)), sciStroke(kSciSoft.withValues(alpha: .22), 1));
      sciText(c, _num(y), pt(Offset(g.xMin, y)) - const Offset(16, 0), size: 10, color: kSciSoft);
    }
    for (final x in g.xTicks) {
      sciText(c, _num(x), pt(Offset(x, g.yMin)) + const Offset(0, 11), size: 10, color: kSciSoft);
    }
    c.drawLine(o, o + const Offset(w + 8, 0), sciStroke(kSciInk, 1.6));
    c.drawLine(o, o - Offset(0, h + 8), sciStroke(kSciInk, 1.6));
    sciText(c, g.xLabel, o + Offset(w - 30, 28), size: 11, color: kSciSoft);
    sciText(c, g.yLabel, o - Offset(-10, h + 20), size: 11, color: kSciSoft, maxW: 200);
    for (final sr in g.series) {
      final p = [for (final d in sr.pts) pt(d)];
      final path = sr.smooth ? sciSmoothPath(p) : (Path()..addPolygon(p, false));
      if (sr.dashed) {
        for (final m in path.computeMetrics()) {
          for (var d = 0.0; d < m.length; d += 10) {
            c.drawPath(m.extractPath(d, (d + 5).clamp(0, m.length)), sciStroke(sr.color, 2.4));
          }
        }
      } else {
        c.drawPath(path, sciStroke(sr.color, 3));
      }
      if (sr.dots) {
        for (final q in p) {
          c.drawCircle(q, 3.5, sciFill(sr.color));
        }
      }
      if (sr.labelAt != null) sciText(c, sr.label, pt(sr.labelAt!), size: 11, color: sr.color, maxW: 160);
    }
    for (final (d, t, col) in g.marks) {
      c.drawCircle(pt(d), 4.5, sciFill(col));
      if (t.isNotEmpty) sciPill(c, t, pt(d) + const Offset(0, -18), col, size: 11);
    }
    if (g.note != null) sciText(c, g.note!, Offset(200, g.h - 8), size: 10, color: kSciSoft);
  }

  @override
  bool shouldRepaint(covariant SciGraphPainter o) => o.g != g;
}

class SciBarsSpec {
  const SciBarsSpec({required this.items, required this.max, this.unit = '', this.title, this.h = 250});
  final List<(String, double, Color)> items;
  final double max;
  final String unit;
  final String? title;
  final double h;
}

class SciBarsPainter extends CustomPainter {
  const SciBarsPainter(this.b, this.acc);
  final SciBarsSpec b;
  final Color acc;
  @override
  void paint(Canvas c, Size s) {
    final base = b.h - 40;
    final top = b.title == null ? 26.0 : 44.0;
    c.drawLine(Offset(30, base), Offset(380, base), sciStroke(kSciInk, 1.4));
    final n = b.items.length;
    final gap = 350 / n;
    final bw = (gap * .55).clamp(18.0, 64.0);
    for (var i = 0; i < n; i++) {
      final (name, v, col) = b.items[i];
      final x = 30 + gap * (i + .5);
      final y = base - (base - top - 14) * (v / b.max).clamp(0.0, 1.0);
      sciBox(c, Rect.fromLTRB(x - bw / 2, y, x + bw / 2, base), col, radius: 4);
      sciText(c, '${_num(v)}${b.unit.isEmpty ? '' : ' ${b.unit}'}', Offset(x, y - 11), size: 11, color: kSciInk, maxW: gap);
      sciText(c, name, Offset(x, base + 15), size: 11, color: kSciInk, maxW: gap);
    }
    if (b.title != null) sciText(c, b.title!, const Offset(200, 16), size: 12, color: acc);
  }

  @override
  bool shouldRepaint(covariant SciBarsPainter o) => o.b != b;
}

/// 모식도 조각.
sealed class SciPart {
  const SciPart();
}

/// 상자(가운데 at, 너비 w, 높이 h). filled 면 색을 채우고 흰 글.
class SciBoxPart extends SciPart {
  const SciBoxPart(this.label, this.at, this.color, {this.w = 96, this.h = 34, this.filled = false, this.size = 12});
  final String label;
  final Offset at;
  final Color color;
  final double w, h, size;
  final bool filled;
}

class SciCirclePart extends SciPart {
  const SciCirclePart(this.at, this.r, this.color, {this.label = '', this.filled = true, this.size = 11});
  final Offset at;
  final double r, size;
  final Color color;
  final String label;
  final bool filled;
}

class SciArrowPart extends SciPart {
  const SciArrowPart(this.from, this.to, this.color, {this.label = '', this.w = 2.6});
  final Offset from, to;
  final Color color;
  final String label;
  final double w;
}

class SciTextPart extends SciPart {
  const SciTextPart(this.text, this.at, {this.color = kSciInk, this.size = 12, this.maxW = 380});
  final String text;
  final Offset at;
  final Color color;
  final double size, maxW;
}

/// 매끄러운 선(곡선 경로 · 궤도 등).
class SciCurvePart extends SciPart {
  const SciCurvePart(this.pts, this.color, {this.w = 2.6, this.closed = false, this.fill});
  final List<Offset> pts;
  final Color color;
  final double w;
  final bool closed;
  final Color? fill;
}

class SciRectPart extends SciPart {
  const SciRectPart(this.rect, this.color, {this.line, this.radius = 6});
  final Rect rect;
  final Color color;
  final Color? line;
  final double radius;
}

class SciDiagramSpec {
  const SciDiagramSpec(this.parts, {this.h = 250});
  final List<SciPart> parts;
  final double h;
}

class SciDiagramPainter extends CustomPainter {
  const SciDiagramPainter(this.d);
  final SciDiagramSpec d;
  @override
  void paint(Canvas c, Size s) {
    for (final p in d.parts) {
      switch (p) {
        case SciRectPart(:final rect, :final color, :final line, :final radius):
          sciBox(c, rect, color, line: line, radius: radius);
        case SciCurvePart(:final pts, :final color, :final w, :final closed, :final fill):
          final path = sciSmoothPath(closed ? [...pts, pts.first] : pts);
          if (fill != null) c.drawPath(path, sciFill(fill));
          c.drawPath(path, sciStroke(color, w));
        case SciBoxPart(:final label, :final at, :final color, :final w, :final h, :final filled, :final size):
          final r = Rect.fromCenter(center: at, width: w, height: h);
          sciBox(c, r, filled ? color : Colors.white, line: color, radius: 8, w: 2);
          sciText(c, label, at, size: size, color: filled ? Colors.white : color, maxW: w - 8);
        case SciCirclePart(:final at, :final r, :final color, :final label, :final filled, :final size):
          if (filled) {
            c.drawCircle(at, r, sciFill(color));
          } else {
            c.drawCircle(at, r, sciStroke(color, 2));
          }
          if (label.isNotEmpty) sciText(c, label, at, size: size, color: filled ? Colors.white : color, maxW: r * 2 + 40);
        case SciArrowPart(:final from, :final to, :final color, :final label, :final w):
          sciArrow(c, from, to, color, w: w);
          if (label.isNotEmpty) {
            // 세로에 가까운 화살표는 글을 오른쪽 옆에, 가로 화살표는 위에 둔다(선과 겹치지 않게).
            final mid = Offset.lerp(from, to, .5)!;
            final vertical = (to.dy - from.dy).abs() > (to.dx - from.dx).abs();
            final dx = (label.length * 6.0 + 10).clamp(16.0, 70.0);
            // 비스듬한 화살표는 선에 수직으로 위쪽에 띄운다.
            final d = to - from;
            var n = Offset(d.dy, -d.dx) / (d.distance == 0 ? 1 : d.distance);
            if (n.dy > 0) n = -n;
            final slant = d.dx.abs() > 1 && d.dy.abs() > 1;
            sciText(c, label, mid + (vertical ? Offset(dx, 0) : (slant ? n * (14 + (n.dx.abs() * label.length * 4.5)) : const Offset(0, -11))), size: 11, color: color, maxW: 140);
          }
        case SciTextPart(:final text, :final at, :final color, :final size, :final maxW):
          sciText(c, text, at, size: size, color: color, maxW: maxW);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SciDiagramPainter o) => o.d != d;
}

/// 단원 사진(StudyImage 자산). 그림 칸 안에 비율을 지켜 넣는다.
class SciPhoto extends StatelessWidget {
  const SciPhoto(this.asset, {super.key});
  final String asset;
  @override
  Widget build(BuildContext context) => Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(asset, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox(width: 200, height: 120, child: ColoredBox(color: Color(0x14000000)))),
        ),
      );
}

/// 단원 그림을 한 번에 등록한다. 이름 목록(테스트용)을 돌려준다.
List<String> sciRegisterConcept(
  String prefix,
  Color acc, {
  List<String> photos = const [],
  Map<String, SciGraphSpec> graphs = const {},
  Map<String, SciBarsSpec> bars = const {},
  Map<String, SciDiagramSpec> diagrams = const {},
}) {
  final names = <String>[];
  if (photos.isNotEmpty) {
    ElemExternalFigures.register('${prefix}_photo', (c, f) => SciPhoto(photos[sciInt(f, 0, 0).clamp(0, photos.length - 1)]));
    names.add('${prefix}_photo');
  }
  if (graphs.isNotEmpty) {
    ElemExternalFigures.register('${prefix}_graph', (c, f) {
      final g = graphs[sciArg(f, 0, '')]!;
      return SciStill(painter: SciGraphPainter(g, acc), h: g.h);
    });
    names.add('${prefix}_graph');
  }
  if (bars.isNotEmpty) {
    ElemExternalFigures.register('${prefix}_bars', (c, f) {
      final b = bars[sciArg(f, 0, '')]!;
      return SciStill(painter: SciBarsPainter(b, acc), h: b.h);
    });
    names.add('${prefix}_bars');
  }
  if (diagrams.isNotEmpty) {
    ElemExternalFigures.register('${prefix}_diagram', (c, f) {
      final d = diagrams[sciArg(f, 0, '')]!;
      return SciStill(painter: SciDiagramPainter(d), h: d.h);
    });
    names.add('${prefix}_diagram');
  }
  return names;
}

/// 단원 그림 id 목록에서 각 spec 이름이 실제로 있는지 확인하는 데 쓴다(테스트).
bool sciConceptHas(ElemExternalFigure f, Map<String, Object> m) => m.containsKey(sciArg(f, 0, ''));

/// 단원 끝 연관 지도(`<p>_links:<보일 수>`). 노드: (이름, 좁은 칸 위치, 넓은 칸 위치, 종류 0 앞 · 1 이 단원 · 2 다음).
String sciRegisterLinks(String prefix, Color acc, List<(String, Offset, Offset, int)> nodes, List<(int, int)> links) {
  ElemExternalFigures.register('${prefix}_links', (c, f) => ElemFigureStageAdaptive(
      painter: (w) => SciLinksPainter(nodes: nodes, links: links, revealed: sciInt(f, 0, nodes.length), acc: acc, wide: w)));
  return '${prefix}_links';
}

/// 연관 지도 표준 자리(11칸): 0 가운데 · 1~5 이 단원 · 6~7 앞 · 8~10 다음/고등.
const kSciLinkNarrow = [
  Offset(200, 130), Offset(90, 70), Offset(310, 70), Offset(310, 190), Offset(90, 190), Offset(200, 236),
  Offset(72, 130), Offset(200, 24), Offset(330, 130), Offset(334, 236), Offset(66, 236),
];
const kSciLinkWide = [
  Offset(320, 110), Offset(196, 36), Offset(444, 36), Offset(444, 184), Offset(196, 184), Offset(320, 196),
  Offset(62, 80), Offset(62, 140), Offset(580, 40), Offset(580, 110), Offset(580, 180),
];

/// 이름 11개와 종류(6~7 앞 0, 8~10 다음 2)로 표준 연관 지도 노드를 만든다.
List<(String, Offset, Offset, int)> sciLinkNodes(List<String> names, {List<int>? kinds}) => [
      for (var i = 0; i < names.length; i++) (names[i], kSciLinkNarrow[i], kSciLinkWide[i], kinds?[i] ?? (i <= 5 ? 1 : (i <= 7 ? 0 : 2))),
    ];

/// 표준 연결: 가운데-이 단원 5개, 1→6, 2→7, 3→8, 4→9, 5→10.
const kSciStdLinks = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (2, 7), (3, 8), (4, 9), (5, 10)];
