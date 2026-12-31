/// 안내 그래프(개념 화면 왼쪽 판): 눈금 범위를 잘라 보이고 선분 · 색칠한 삼각형 · 직각 표시 · 글 · 소수 점을 그린다.
///
/// [ElemPlaneFigure.view] 가 있으면(또는 선분 · 삼각형 · 글 · 점이 있으면) 이 그림이 쓰인다.
/// 칸 크기에 맞춰 글자 크기를 정하고(폰은 작게, 태블릿은 크게), FittedBox 로 줄이지 않아 글자가 작아지지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const Color _ink = Color(0xFF2A241C);
const Color _soft = Color(0xFF8A7B66);
const Color _grid = Color(0xFFE6DAC4);
const List<Color> kElemGuideColors = [
  Color(0xFF3F7CC4),
  Color(0xFFE28A1A),
  Color(0xFF3E8A5A),
  Color(0xFFD84343),
  Color(0xFF7A4FD0),
  Color(0xFF2A241C),
];

/// 안내 그래프 위젯: 주어진 칸을 가득 쓴다.
class ElemPlaneGuideView extends StatelessWidget {
  const ElemPlaneGuideView(this.figure, {super.key});

  final ElemPlaneFigure figure;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(key: const ValueKey('elem-plane-guide'), painter: ElemPlaneGuidePainter(figure)),
    );
  }
}

/// (xmin, xmax, ymin, ymax): [ElemPlaneFigure.view] 가 없으면 눈금 범위 전체.
(double, double, double, double) elemGuideView(ElemPlaneFigure f) {
  final v = f.view;
  if (v != null) return v;
  final r = f.range.toDouble();
  return (-r, r, -r, r);
}

class ElemPlaneGuidePainter extends CustomPainter {
  ElemPlaneGuidePainter(this.f);

  final ElemPlaneFigure f;

  TextPainter _tp(String t, double size, Color color, {bool bold = true}) => TextPainter(
        text: TextSpan(text: t, style: TextStyle(fontFamily: f.labelFontFamily, fontSize: size, color: color, fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();

  static const String _subs = '₀₁₂₃₄₅₆₇₈₉';
  static const String _sups = '⁰¹²³⁴⁵⁶⁷⁸⁹';

  /// 글을 조각(보통 · 아래첨자 · 위첨자)과 근호 막대 자리로 나눠 배치한다. 첨자 숫자는 글꼴에 기대지 않고
  /// 작은 숫자를 아래 · 위로 옮겨 직접 그린다.
  _Rich _layout(String s, double size, Color color, bool bold) {
    final pieces = <_Piece>[];
    final radicals = <(double, double, double)>[]; // (기호 시작 x, 안쪽 시작 x, 끝 x)
    var x = 0.0;
    final baseH = _tp('가', size, color, bold: bold).height;
    final sign = size * 0.55;
    void run(String t) {
      final buf = StringBuffer();
      void flush() {
        if (buf.isEmpty) return;
        final tp = _tp(buf.toString(), size, color, bold: bold);
        pieces.add(_Piece(tp, x, 0));
        x += tp.width;
        buf.clear();
      }
      for (final ch in t.split('')) {
        final si = _subs.indexOf(ch), pi = _sups.indexOf(ch);
        if (si >= 0 || pi >= 0) {
          flush();
          final tp = _tp(si >= 0 ? '$si' : '$pi', size * 0.68, color, bold: bold);
          pieces.add(_Piece(tp, x, si >= 0 ? size * 0.34 : -size * 0.3));
          x += tp.width;
        } else {
          buf.write(ch);
        }
      }
      flush();
    }
    var last = 0;
    for (final m in RegExp(r'√\{([^{}]+)\}').allMatches(s)) {
      if (m.start > last) run(s.substring(last, m.start));
      final start = x;
      x += sign + 2;
      final inner = x;
      run(m[1]!);
      x += 2;
      radicals.add((start, inner, x));
      last = m.end;
    }
    if (last < s.length) run(s.substring(last));
    return _Rich(pieces, radicals, x, baseH, size);
  }

  /// 근호 `√{…}` · 첨자 숫자가 든 글을 가운데 맞춤으로 그린다(근호 기호 + 안을 덮는 가로 막대).
  Size paintRich(Canvas c, String s, Offset at, {required double size, required Color color, bool bold = true}) {
    final r = _layout(s, size, color, bold);
    final left = at.dx - r.w / 2;
    final top = at.dy - r.h / 2;
    for (final p in r.pieces) {
      p.tp.paint(c, Offset(left + p.x, top + size * 0.25 + p.dy));
    }
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size / 14).clamp(1.2, 2.4)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final sign = size * 0.55;
    for (final (x0, _, x1) in r.radicals) {
      final barY = top + size * 0.25 - size * 0.12;
      final bottom = top + size * 0.25 + r.baseH * 0.92;
      final ys = top + size * 0.25;
      c.drawPath(
        Path()
          ..moveTo(left + x0 + 1, ys + (bottom - ys) * 0.62)
          ..lineTo(left + x0 + sign * 0.3, ys + (bottom - ys) * 0.52)
          ..lineTo(left + x0 + sign * 0.62, bottom)
          ..lineTo(left + x0 + sign, barY)
          ..lineTo(left + x1, barY),
        pen,
      );
    }
    return Size(r.w, r.h);
  }

  Size richSize(String s, double size) {
    final r = _layout(s, size, _ink, true);
    return Size(r.w, r.h);
  }

  static void _dash(Canvas canvas, Offset a, Offset b, Paint p) {
    final d = b - a;
    final len = d.distance;
    if (len == 0) return;
    final u = d / len;
    var t = 0.0;
    while (t < len) {
      final e = math.min(t + 7, len);
      canvas.drawLine(a + u * t, a + u * e, p);
      t = e + 5;
    }
  }

  @override
  void paint(Canvas canvas, Size s) {
    final (x0, x1, y0, y1) = elemGuideView(f);
    final fs = (s.shortestSide / 17).clamp(13.0, 18.0);
    final left = fs * 1.6, right = fs * 1.3, top = fs * 1.2, bottom = fs * 1.7;
    final spanX = x1 - x0, spanY = y1 - y0;
    final unit = math.min((s.width - left - right) / spanX, (s.height - top - bottom) / spanY);
    final independent=f.functionPlotAxisScale && f.circles.isEmpty && f.rights.isEmpty && !f.numberLine;
    final axisRatio=independent?f.functionPlotAxisRatioCap.clamp(6.0,18.0):6.0;
    final unitX=independent?math.min((s.width-left-right)/spanX,unit*axisRatio):unit;
    final unitY=independent?math.min((s.height-top-bottom)/spanY,unit*axisRatio):unit;
    final w = unitX * spanX, h = unitY * spanY;
    final ox = left + (s.width - left - right - w) / 2;
    final oy = top + (s.height - top - bottom - h) / 2;
    Offset p(num x, num y) => Offset(ox + (x - x0) * unitX, oy + (y1 - y) * unitY);
    final colors = kElemGuideColors;

    final nl = f.numberLine;
    // 바탕 모눈(수직선은 없음)
    final stepX = math.max(spanX > 11 ? 2 : 1, (fs * 1.5 / unitX).ceil());
    final stepY = math.max(spanY > 11 ? 2 : 1, (fs * 1.2 / unitY).ceil());
    final sparse=independent && f.functionPlotSparseGrid;
    final grid = Paint()
      ..color = _grid
      ..strokeWidth = 1;
    for (var k = x0.ceil(); !nl && k <= x1.floor(); k++) {
      if(!sparse || k%stepX==0) canvas.drawLine(p(k, y0), p(k, y1), grid);
    }
    for (var k = y0.ceil(); !nl && k <= y1.floor(); k++) {
      if(!sparse || k%stepY==0) canvas.drawLine(p(x0, k), p(x1, k), grid);
    }
    // 색칠한 삼각형
    for (final t in f.tris) {
      final c = colors[t.color % colors.length];
      final path = Path()
        ..moveTo(p(t.x1, t.y1).dx, p(t.x1, t.y1).dy)
        ..lineTo(p(t.x2, t.y2).dx, p(t.x2, t.y2).dy)
        ..lineTo(p(t.x3, t.y3).dx, p(t.x3, t.y3).dy)
        ..close();
      canvas.drawPath(path, Paint()..color = c.withValues(alpha: 0.16));
    }
    // 축(0이 범위 밖이면 가장자리에 둔다)
    final ax = (x0 <= 0 && 0 <= x1) ? 0.0 : x0;
    final ay = (y0 <= 0 && 0 <= y1) ? 0.0 : y0;
    final axis = Paint()
      ..color = _ink
      ..strokeWidth = 2.2;
    final dxExt=independent?math.min(0.15,3/unitX):0.15;
    final dyExt=independent?math.min(0.15,3/unitY):0.15;
    canvas.drawLine(p(x0 - dxExt, ay), p(x1 + dxExt, ay), axis);
    if (!nl) canvas.drawLine(p(ax, y0 - dyExt), p(ax, y1 + dyExt), axis);
    if (nl) {
      for (var k = x0.ceil(); k <= x1.floor(); k++) {
        canvas.drawLine(p(k, ay) + const Offset(0, -6), p(k, ay) + const Offset(0, 6), axis..strokeWidth = 1.8);
      }
    }
    final head = Paint()..color = _ink;
    final hs = fs * 0.45;
    final ex = p(x1 + dxExt, ay), ey = p(ax, y1 + dyExt);
    canvas.drawPath(Path()..moveTo(ex.dx + hs, ex.dy)..lineTo(ex.dx - hs * 0.3, ex.dy - hs * 0.55)..lineTo(ex.dx - hs * 0.3, ex.dy + hs * 0.55)..close(), head);
    if (!nl) {
      canvas.drawPath(Path()..moveTo(ey.dx, ey.dy - hs)..lineTo(ey.dx - hs * 0.55, ey.dy + hs * 0.3)..lineTo(ey.dx + hs * 0.55, ey.dy + hs * 0.3)..close(), head);
      _tp('y', fs, _ink).paint(canvas, ey + Offset(fs * 0.45, -fs * 1.1));
    }
    _tp('x', fs, _ink).paint(canvas, ex + Offset(hs + 2, -fs * 0.55));
    // 눈금 글자
    // 눈금 글자끼리 겹치지 않게: 칸이 작아 눈금 간격(unit)이 글자보다 좁으면 건너뛰며 쓴다.


    for (var k = x0.ceil(); k <= x1.floor(); k++) {
      if ((k == 0 && !nl && !independent) || k % stepX != 0) continue;
      final t = _tp(k < 0 ? '−${-k}' : '$k', fs * 0.82, _soft);
      t.paint(canvas, p(k, independent?y0:ay) + Offset(-t.width / 2, nl ? 9 : 4));
    }
    for (var k = y0.ceil(); !nl && k <= y1.floor(); k++) {
      if ((k == 0 && !independent) || k % stepY != 0) continue;
      final t = _tp(k < 0 ? '−${-k}' : '$k', fs * 0.82, _soft);
      t.paint(canvas, p(independent?x0:ax, k) + Offset(-t.width - 5, -t.height / 2));
    }
    if (!nl && !independent && x0 <= 0 && 0 <= x1 && y0 <= 0 && 0 <= y1) {
      final t = _tp('O', fs * 0.82, _soft);
      t.paint(canvas, p(0, 0) + Offset(-t.width - 4, 3));
    }
    // 기본 그래프(원 · 직선 · 포물선 · 유리/무리/지수/로그 곡선): 안내 그래프 위에도 같이 그린다.
    {
      canvas.save();
      canvas.clipRect(Rect.fromPoints(p(x0, y1), p(x1, y0)).inflate(2));
      var ci = 0;
      Paint pen() => Paint()
        ..color = colors[ci++ % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final (cx, cy, r) in f.circles) {
        final o = p(cx, cy);
        canvas.drawCircle(o, r * unit, pen());
      }
      for (final (a, b) in f.lines) {
        canvas.drawLine(p(x0 - 1, a * (x0 - 1) + b), p(x1 + 1, a * (x1 + 1) + b), pen());
      }
      for (final a in f.slopes) {
        canvas.drawLine(p(x0 - 1, a * (x0 - 1)), p(x1 + 1, a * (x1 + 1)), pen());
      }
      for (final v in f.verticals) {
        canvas.drawLine(p(v, y0 - 1), p(v, y1 + 1), pen());
      }
      void sample(double? Function(double) fn, Paint pn) {
        final n = (w / 2).clamp(80, 500).toInt();
        final path = Path();
        var started = false;
        double? prev;
        for (var i = 0; i <= n; i++) {
          final x = x0 + spanX * i / n;
          final y = fn(x);
          if (y == null || !y.isFinite || (y - y0).abs() > spanY * 6 || (prev != null && (y - prev).abs() > spanY * 1.2)) {
            started = false;
            prev = y;
            continue;
          }
          final o = p(x, y);
          if (!started) {
            path.moveTo(o.dx, o.dy);
            started = true;
          } else {
            path.lineTo(o.dx, o.dy);
          }
          prev = y;
        }
        canvas.drawPath(path, pn);
      }
      for (final pa in f.parabolas) {
        sample((x) => pa.at(x), pen());
      }
      for (final c in f.curves) {
        if (c.kind == ElemPlaneCurveKind.sideways) {
          final pn = pen();
          final path = Path();
          var started = false;
          const n = 240;
          for (var i = 0; i <= n; i++) {
            final y = y0 + spanY * i / n;
            final x = c.k * (y - c.q) * (y - c.q) + c.p;
            final o = p(x, y);
            if (!started) {
              path.moveTo(o.dx, o.dy);
              started = true;
            } else {
              path.lineTo(o.dx, o.dy);
            }
          }
          canvas.drawPath(path, pn);
          continue;
        }
        final pn = pen();
        sample(c.at, pn);
        if (c.asymptotes) {
          final dp = Paint()
            ..color = _soft
            ..strokeWidth = 1.8;
          if (c.kind == ElemPlaneCurveKind.rational) {
            _dash(canvas, p(c.p, y0 - 1), p(c.p, y1 + 1), dp);
            _dash(canvas, p(x0 - 1, c.q), p(x1 + 1, c.q), dp);
          } else if (c.kind == ElemPlaneCurveKind.exp) {
            _dash(canvas, p(x0 - 1, c.q), p(x1 + 1, c.q), dp);
          } else if (c.kind == ElemPlaneCurveKind.log) {
            _dash(canvas, p(c.p, y0 - 1), p(c.p, y1 + 1), dp);
          }
        }
        if (c.startDot && c.kind == ElemPlaneCurveKind.root) {
          canvas.drawCircle(p(c.p, c.q), 5, Paint()..color = _ink);
        }
      }
      canvas.restore();
    }
    // 선분
    final labelJobs = <(ElemPlaneSeg, Offset, Offset)>[];
    canvas.save();
    canvas.clipRect(Rect.fromPoints(p(x0, y1), p(x1, y0)).inflate(fs * 0.9));
    for (final g in f.segs) {
      final c = colors[g.color % colors.length];
      final pen = Paint()
        ..color = c
        ..strokeWidth = g.style == ElemSegStyle.bold ? 4.4 : 2.6
        ..strokeCap = StrokeCap.round;
      final a = p(g.x1, g.y1), b = p(g.x2, g.y2);
      if (g.style == ElemSegStyle.dash) {
        _dash(canvas, a, b, pen);
      } else {
        canvas.drawLine(a, b, pen);
      }
      if (g.label.isNotEmpty) labelJobs.add((g, a, b));
    }
    canvas.restore();
    // 직각 표시
    for (final (x, y, dx, dy) in f.rights) {
      final q = 0.32;
      final a = p(x + dx * q, y), b = p(x + dx * q, y + dy * q), c = p(x, y + dy * q);
      canvas.drawPath(
        Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy)..lineTo(c.dx, c.dy),
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    // 이름표 자리 고르기용: 선분 · 축과 겹치는 개수를 센다(안 겹치는 자리를 고르려는 것).
    final obstacles = <(Offset, Offset)>[
      if (!nl) (p(x0, ay), p(x1, ay)),
      if (!nl) (p(ax, y0), p(ax, y1)),
      if (!nl)
        for (final g in f.segs) (p(g.x1, g.y1), p(g.x2, g.y2)),
    ];
    final usedLabels = <Rect>[];
    int hits(Rect r) {
      final box = r.inflate(1.5);
      var n = 0;
      for (final (a, b) in obstacles) {
        final len = (b - a).distance;
        final steps = math.max(2, (len / 3).ceil());
        for (var i = 0; i <= steps; i++) {
          if (box.contains(Offset.lerp(a, b, i / steps)!)) {
            n++;
            break;
          }
        }
      }
      return n;
    }

    // 점(정수 점 + 소수 점)
    void dot(String name, double x, double y, int color, bool hollow) {
      final o = p(x, y);
      final c = colors[color % colors.length];
      if (hollow) {
        canvas.drawCircle(o, 5.5, Paint()..color = Colors.white);
        canvas.drawCircle(o, 5.5, Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2);
      } else {
        canvas.drawCircle(o, 5.5, Paint()..color = c);
      }
      if (name.isNotEmpty) {
        final t = _tp(name, fs, c.computeLuminance() > 0.4 ? _ink : c);
        // 점이 그림 오른쪽 끝에 가까우면 이름을 왼쪽에 둔다.
        final toLeft = o.dx + 8 + t.width > s.width - 2;
        final toBottom = o.dy - t.height - 4 < 0;
        final first = Offset(toLeft ? o.dx - 8 - t.width : o.dx + 8, toBottom ? o.dy + 4 : o.dy - t.height - 2);
        var at = first;
        if (!nl) {
          // 이름이 선분 · 축에 겹치면 오른쪽 위 → 오른쪽 아래 → 왼쪽 위 → 왼쪽 아래 순으로 안 겹치는 자리를 고른다.
          final cands = <Offset>[
            first,
            Offset(o.dx + 8, o.dy + 4),
            Offset(o.dx - 8 - t.width, o.dy - t.height - 2),
            Offset(o.dx - 8 - t.width, o.dy + 4),
          ];
          var best = double.infinity;
          for (final cand in cands) {
            final r = cand & t.size;
            final inside = r.left >= 0 && r.top >= 0 && r.right <= s.width && r.bottom <= s.height;
            final sc = hits(r) * 2.0 + (inside ? 0 : 5) + usedLabels.where((u) => u.overlaps(r)).length * 3;
            if (sc < best - 1e-9) {
              best = sc;
              at = cand;
            }
          }
        }
        usedLabels.add((at & t.size).inflate(1));
        t.paint(canvas, at);
      }
    }
    for (final (name, x, y) in f.points) {
      dot(name, x.toDouble(), y.toDouble(), 3, false);
    }
    for (final d in f.dots) {
      dot(d.name, d.x, d.y, d.color, d.hollow);
    }
    // 글
    for (final (text, x, y, color) in f.notes) {
      paintRich(canvas, text, p(x, y), size: fs, color: colors[color % colors.length]);
    }
    // 선분 이름표(흰 바탕)
    for (final (g, a, b) in labelJobs) {
      final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
      final d = b - a;
      final len = d.distance == 0 ? 1.0 : d.distance;
      // 진행 방향의 왼쪽(화면에서 위쪽) 법선
      var n = Offset(d.dy / len, -d.dx / len);
      if (n.dy > 0) n = -n; // 늘 위쪽으로
      // 이름표가 그림보다 넓으면 글자를 줄여 그림 안에 넣는다(좁은 칸에서 clamp 범위가 뒤집히지 않게).
      var ls = fs;
      var sz = richSize(g.label, ls);
      if (sz.width > s.width - 12) {
        ls = fs * (s.width - 12) / sz.width;
        sz = richSize(g.label, ls);
      }
      double fit(double v, double lo, double hi) => lo > hi ? (lo + hi) / 2 : v.clamp(lo, hi);
      Offset place(double side) {
        final off = g.labelAt == 0 ? Offset.zero : n * (side * (math.min(sz.width, 90) * 0.12 + sz.height * 0.75));
        // 수직선: 눈금 글자 아래에 이름표를 둔다.
        final raw = f.numberLine ? Offset(mid.dx, mid.dy + fs * 2.3) : mid + off;
        return Offset(fit(raw.dx, sz.width / 2 + 2, s.width - sz.width / 2 - 2), fit(raw.dy, sz.height / 2 + 2, s.height - sz.height / 2 - 2));
      }

      // 이름표가 축(또는 다른 점 이름)을 덮으면(흰 바탕이 축을 끊는다) 반대쪽에 둔다.
      double clash(Offset c) {
        final r = Rect.fromCenter(center: c, width: sz.width + 8, height: sz.height + 2);
        var sc = usedLabels.where((u) => u.overlaps(r)).length * 3.0;
        for (final (a, b) in obstacles.take(2)) {
          if (r.inflate(1.5).overlaps(Rect.fromPoints(a, b).inflate(1))) sc += 2;
        }
        return sc;
      }

      var o = place(g.labelAt.sign.toDouble());
      if (!f.numberLine && g.labelAt != 0) {
        final alt = place(-g.labelAt.sign.toDouble());
        if (clash(alt) < clash(o)) o = alt;
      }
      final box = Rect.fromCenter(center: o, width: sz.width + 8, height: sz.height + 2);
      if (f.numberLine) canvas.drawLine(Offset(mid.dx, mid.dy + 14), Offset(mid.dx, o.dy - sz.height / 2 - 1), Paint()..color = colors[g.color % colors.length]..strokeWidth = 1.4);
      canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(4)), Paint()..color = const Color(0xE6FFFFFF));
      paintRich(canvas, g.label, o, size: ls, color: colors[g.color % colors.length]);
    }
  }

  @override
  bool shouldRepaint(covariant ElemPlaneGuidePainter old) => old.f != f;
}

class _Piece {
  _Piece(this.tp, this.x, this.dy);
  final TextPainter tp;
  final double x;
  final double dy;
}

class _Rich {
  _Rich(this.pieces, this.radicals, this.w, this.baseH, double size) : h = baseH + size * 0.5;
  final List<_Piece> pieces;
  final List<(double, double, double)> radicals;
  final double w;
  final double baseH;
  final double h;
}
