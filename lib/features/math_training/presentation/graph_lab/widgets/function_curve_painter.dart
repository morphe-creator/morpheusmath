import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/graph_lab_models.dart';
import 'package:morpheusmath/features/math_training/domain/polynomial_graph_lab.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_chrome.dart';

class FunctionCurvePainter extends CustomPainter {
  FunctionCurvePainter({
    required this.kind,
    required this.params,
    this.ghost,
    this.ghostOpacity = 0,
    this.showGuide = true,
    this.showInverse = false,
    this.revealAfter = true,
    this.compact = false,
    this.referenceParams,
    this.showTickLabels = true,
    this.showMarks = true,
    this.showDerivative = false,
  });

  final GraphLabKind kind;
  final GraphLabParams params;
  final GraphLabParams? ghost;
  final double ghostOpacity;
  final bool showGuide;
  final bool showInverse;
  final bool revealAfter;

  /// 허브 카드용. 눈금 숫자와 강조 점을 생략한다.
  final bool compact;
  final GraphLabParams? referenceParams;
  final bool showTickLabels;
  final bool showMarks;

  /// 삼차·사차함수에서 도함수 y = f′(x) 를 겹쳐 그리고 극대·극소 점을 표시한다.
  final bool showDerivative;

  static const double view = 8;

  /// 좌표면 바깥 여백. 작은 화면에서는 줄이고 큰 화면에서도 22를 넘기지 않는다.
  static double plotPadding(Size size) =>
      (math.min(size.width, size.height) * 0.04).clamp(8.0, 22.0);

  /// 실제로 그려지는 정사각 좌표면 한 변.
  static double plotSide(Size size) {
    final pad = plotPadding(size);
    return math.max(0.0, math.min(size.width - pad * 2, size.height - pad * 2));
  }

  /// 눈금 숫자 크기. 한 칸(unit)에 맞춰 9~13 사이.
  double _tickFont = 9;

  @override
  void paint(Canvas canvas, Size size) {
    final pad = compact ? 6.0 : plotPadding(size);
    final side = math.max(
      0.0,
      math.min(size.width - pad * 2, size.height - pad * 2),
    );
    if (side <= 0) return;
    final ox = (size.width - side) / 2;
    final oy = (size.height - side) / 2;
    final unit = side / (view * 2);
    _tickFont = (unit * 0.42).clamp(9.0, 13.0);

    Offset toS(double x, double y) =>
        Offset(ox + (x + view) * unit, oy + side - (y + view) * unit);

    final clip = Rect.fromLTWH(ox, oy, side, side);
    canvas.save();
    canvas.clipRect(clip);

    _drawGrid(canvas, toS);
    _drawAxes(canvas, toS);

    if (referenceParams != null && !_sameCurve(params, referenceParams!)) {
      _drawCurve(
        canvas,
        toS,
        referenceParams!,
        const Color(0x80FFFFFF),
        dashed: true,
        dashPattern: const [4, 5],
        stroke: 1.65,
      );
    }

    if (showGuide) {
      _drawCurve(
        canvas,
        toS,
        _guideParams(),
        const Color(0x66FFFFFF),
        dashed: true,
        stroke: 1.6,
      );
    }

    if (showInverse) {
      final inverse = params.inverseCurve(kind);
      if (inverse != null) {
        _drawIdentity(canvas, toS);
        _drawCurve(
          canvas,
          toS,
          inverse.params,
          GraphLabChrome.inverse,
          dashed: true,
          stroke: 2.1,
          asKind: inverse.kind,
        );
      }
    }

    if (ghost != null && ghostOpacity > 0.04) {
      _drawCurve(
        canvas,
        toS,
        ghost!,
        GraphLabChrome.ghost.withValues(alpha: 0.28 + 0.45 * ghostOpacity),
        dashed: true,
        stroke: 2.4,
      );
    }

    final polyCoeffs = params.polyCoeffs(kind);
    final derivativeOn =
        showDerivative && !compact && revealAfter && polyCoeffs.length >= 4;
    if (derivativeOn) {
      _drawDerivative(canvas, toS, polyCoeffs);
    }

    if (revealAfter) {
      if (kind == GraphLabKind.rational &&
          params.rationalPole.isFinite &&
          params.rationalLevel.isFinite) {
        _drawAsymptotes(canvas, toS, params);
      }
      if (kind == GraphLabKind.exponential) {
        _dashedHLine(canvas, toS, params.expLogQ);
      }
      if (kind == GraphLabKind.log) {
        _dashedVLine(canvas, toS, params.expLogP);
      }
      if (kind == GraphLabKind.trig && params.trigKind != TrigKind.tan) {
        _dashedHLine(canvas, toS, params.q);
      }
      _drawCurve(
        canvas,
        toS,
        params,
        GraphLabChrome.curve,
        stroke: compact ? 2.2 : 3.0,
      );
      if (!compact && showMarks) _drawMarks(canvas, toS);
      if (derivativeOn) _drawExtrema(canvas, toS, polyCoeffs);
    }

    canvas.restore();

    if (!compact && showTickLabels) _drawTickLabels(canvas, toS);
  }

  GraphLabParams _guideParams() {
    switch (kind) {
      case GraphLabKind.linear:
        return const GraphLabParams(a: 1, b: 0);
      case GraphLabKind.quadratic:
        return const GraphLabParams(
          a: 1,
          p: 0,
          q: 0,
          quadShape: QuadraticShape.vertex,
        );
      case GraphLabKind.cubic:
      case GraphLabKind.quartic:
        return const GraphLabParams(a: 1);
      case GraphLabKind.absolute:
        return const GraphLabParams(a: 1, p: 0, q: 0);
      case GraphLabKind.rational:
        return const GraphLabParams(a: 1, rationalShape: RationalShape.basic);
      case GraphLabKind.radical:
        return const GraphLabParams(
          a: 1,
          p: 0,
          q: 0,
          radicalShape: RadicalShape.start,
        );
      case GraphLabKind.exponential:
        return const GraphLabParams(a: 2, shiftShape: ExpLogShape.basic);
      case GraphLabKind.log:
        return const GraphLabParams(a: 2, shiftShape: ExpLogShape.basic);
      case GraphLabKind.trig:
        return GraphLabParams(
          a: 1,
          b: 1,
          trigKind: params.trigKind,
          trigShape: TrigShape.phase,
        );
      case GraphLabKind.circle:
        return const GraphLabParams(a: 1, circleShape: CircleShape.standard);
    }
  }

  void _drawGrid(Canvas canvas, Offset Function(double, double) toS) {
    final minor = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = 1;
    final major = Paint()
      ..color = const Color(0x28FFFFFF)
      ..strokeWidth = 1;
    for (var i = -view.toInt(); i <= view.toInt(); i++) {
      final p = i.abs() % 2 == 0 ? major : minor;
      canvas.drawLine(toS(i.toDouble(), -view), toS(i.toDouble(), view), p);
      canvas.drawLine(toS(-view, i.toDouble()), toS(view, i.toDouble()), p);
    }
  }

  void _drawAxes(Canvas canvas, Offset Function(double, double) toS) {
    final axis = Paint()
      ..color = const Color(0xB3FFFFFF)
      ..strokeWidth = 1.6;
    canvas.drawLine(toS(-view, 0), toS(view, 0), axis);
    canvas.drawLine(toS(0, -view), toS(0, view), axis);
  }

  void _drawIdentity(Canvas canvas, Offset Function(double, double) toS) {
    final paint = Paint()
      ..color = GraphLabChrome.mirror
      ..strokeWidth = 1.3;
    var on = true;
    for (var t = -view; t < view; t += 0.45) {
      if (on) {
        final end = math.min(view, t + 0.28);
        canvas.drawLine(toS(t, t), toS(end, end), paint);
      }
      on = !on;
    }
  }

  void _drawCurve(
    Canvas canvas,
    Offset Function(double, double) toS,
    GraphLabParams p,
    Color color, {
    bool dashed = false,
    List<double> dashPattern = const [7, 5],
    required double stroke,
    GraphLabKind? asKind,
  }) {
    final curveKind = asKind ?? kind;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    void strokePath(Path path) {
      if (dashed) {
        canvas.drawPath(_dashPath(path, dashPattern), paint);
      } else {
        canvas.drawPath(path, paint);
      }
    }

    Path sample(double x0, double x1, {int steps = 280}) {
      final path = Path();
      var started = false;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = x0 + (x1 - x0) * t;
        final y = p.eval(curveKind, x);
        if (y.isNaN || y.isInfinite || y < -view * 1.4 || y > view * 1.4) {
          started = false;
          continue;
        }
        final pt = toS(x, y);
        if (!started) {
          path.moveTo(pt.dx, pt.dy);
          started = true;
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      return path;
    }

    if (curveKind == GraphLabKind.circle) {
      final g = p.circleGeometry;
      if (g == null) return;
      final center = toS(g.cx, g.cy);
      if (g.r < 1e-6) {
        canvas.drawCircle(
          center,
          3.4,
          Paint()
            ..color = color
            ..style = PaintingStyle.fill,
        );
        return;
      }
      final edge = toS(g.cx + g.r, g.cy);
      final radius = (edge.dx - center.dx).abs();
      strokePath(
        Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      );
      return;
    }
    if (curveKind == GraphLabKind.rational) {
      final pole = p.rationalPole;
      if (!pole.isFinite) {
        strokePath(sample(-view, view));
        return;
      }
      strokePath(sample(-view, pole - 0.05));
      strokePath(sample(pole + 0.05, view));
      return;
    }
    if (curveKind == GraphLabKind.log) {
      strokePath(sample(p.expLogP + 0.04, view, steps: 360));
      return;
    }
    if (curveKind == GraphLabKind.trig && p.trigKind == TrigKind.tan) {
      final poles = p.tanPoles(-view, view);
      var prev = -view;
      for (final pole in poles) {
        strokePath(sample(prev + 0.05, pole - 0.05, steps: 80));
        prev = pole;
      }
      strokePath(sample(prev + 0.05, view, steps: 80));
      return;
    }
    strokePath(
      sample(-view, view, steps: curveKind == GraphLabKind.trig ? 560 : 420),
    );
  }

  /// 도함수 y = f′(x) 를 다른 색(주황)으로 겹쳐 그린다.
  void _drawDerivative(
    Canvas canvas,
    Offset Function(double, double) toS,
    List<double> coeffs,
  ) {
    final d = graphLabPolyDerivative(coeffs);
    final paint = Paint()
      ..color = GraphLabChrome.derivative
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final path = Path();
    var started = false;
    const steps = 420;
    for (var i = 0; i <= steps; i++) {
      final x = -view + (view * 2) * i / steps;
      final y = graphLabPolyEval(d, x);
      if (y.isNaN || y.isInfinite || y < -view * 1.4 || y > view * 1.4) {
        started = false;
        continue;
      }
      final pt = toS(x, y);
      if (!started) {
        path.moveTo(pt.dx, pt.dy);
        started = true;
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  /// 극대·극소 점. f′(x) = 0 인 x 에서 f 위의 점과, 도함수 그래프가 x축을 지나는 점을 이어 보인다.
  void _drawExtrema(
    Canvas canvas,
    Offset Function(double, double) toS,
    List<double> coeffs,
  ) {
    final fill = Paint()..color = GraphLabChrome.extremum;
    final ring = Paint()
      ..color = const Color(0xFF12182C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final hollow = Paint()
      ..color = GraphLabChrome.derivative
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final link = Paint()
      ..color = GraphLabChrome.derivative.withValues(alpha: 0.55)
      ..strokeWidth = 1.2;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (final e in graphLabExtrema(coeffs)) {
      if (e.x.abs() > view) continue;
      final onAxis = toS(e.x, 0);
      canvas.drawCircle(onAxis, 4.6, hollow);
      if (e.y.abs() > view) continue;
      final o = toS(e.x, e.y);
      // x축 점과 f 위의 점을 점선으로 잇는다.
      final dy = onAxis.dy - o.dy;
      final len = dy.abs();
      var t = 0.0;
      while (t < len) {
        final from = Offset(o.dx, o.dy + dy.sign * t);
        final to = Offset(o.dx, o.dy + dy.sign * math.min(len, t + 4));
        canvas.drawLine(from, to, link);
        t += 8;
      }
      canvas.drawCircle(o, 5.2, fill);
      canvas.drawCircle(o, 5.2, ring);
      tp.text = TextSpan(
        text: e.isMax ? '극대' : '극소',
        style: TextStyle(
          color: GraphLabChrome.extremum,
          fontSize: _tickFont + 1,
          fontWeight: FontWeight.w900,
        ),
      );
      tp.layout();
      final above = e.isMax;
      tp.paint(
        canvas,
        Offset(o.dx + 7, above ? o.dy - tp.height - 4 : o.dy + 4),
      );
    }
  }

  void _drawAsymptotes(
    Canvas canvas,
    Offset Function(double, double) toS,
    GraphLabParams p,
  ) {
    _dashedVLine(canvas, toS, p.rationalPole);
    _dashedHLine(canvas, toS, p.rationalLevel);
  }

  void _drawMarks(Canvas canvas, Offset Function(double, double) toS) {
    final fill = Paint()..color = const Color(0xFFFFF176);
    final ring = Paint()
      ..color = const Color(0xFF12182C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    void dot(double x, double y) {
      if (x.abs() > view || y.abs() > view) return;
      final o = toS(x, y);
      canvas.drawCircle(o, 4.2, fill);
      canvas.drawCircle(o, 4.2, ring);
    }

    switch (kind) {
      case GraphLabKind.linear:
        dot(0, params.b.toDouble());
        if (params.a != 0) {
          final xi = -params.b / params.a;
          dot(xi, 0);
        }
      case GraphLabKind.quadratic:
        if (params.a == 0) {
          dot(0, params.eval(kind, 0));
          break;
        }
        final vx = params.quadShape == QuadraticShape.vertex
            ? params.p.toDouble()
            : -params.b / (2 * params.a);
        final vy = params.eval(kind, vx);
        _dashedVLine(canvas, toS, vx);
        dot(vx, vy);
        dot(0, params.eval(kind, 0));
      case GraphLabKind.cubic:
        dot(0, params.d.toDouble());
      case GraphLabKind.quartic:
        dot(0, params.e.toDouble());
      case GraphLabKind.absolute:
        if (params.p.abs() > 1e-9) _dashedVLine(canvas, toS, params.p);
        dot(params.p, params.q);
      case GraphLabKind.rational:
        break;
      case GraphLabKind.radical:
        final sx = params.radicalStartX;
        if (sx != null) {
          dot(sx, params.q);
        }
      case GraphLabKind.exponential:
        dot(params.expLogP, 1 + params.expLogQ);
      case GraphLabKind.log:
        dot(params.expLogP + 1, params.expLogQ);
      case GraphLabKind.trig:
        if (params.trigKind == TrigKind.tan) {
          for (final pole in params.tanPoles(-view, view)) {
            _dashedVLine(canvas, toS, pole);
          }
        }
        final sx = params.trigStartX;
        if (sx != null) {
          dot(sx, params.eval(kind, sx));
        }
      case GraphLabKind.circle:
        final g = params.circleGeometry;
        if (g == null) break;
        dot(g.cx, g.cy);
    }
  }

  void _dashedHLine(
    Canvas canvas,
    Offset Function(double, double) toS,
    double y,
  ) {
    final paint = Paint()
      ..color = const Color(0x72FFF176)
      ..strokeWidth = 1.3;
    var on = true;
    for (var x = -view; x < view; x += 0.45) {
      if (on) {
        canvas.drawLine(toS(x, y), toS(math.min(view, x + 0.28), y), paint);
      }
      on = !on;
    }
  }

  void _dashedVLine(
    Canvas canvas,
    Offset Function(double, double) toS,
    double x,
  ) {
    final paint = Paint()
      ..color = const Color(0x72FFF176)
      ..strokeWidth = 1.3;
    var on = true;
    for (var y = -view; y < view; y += 0.45) {
      if (on) {
        canvas.drawLine(toS(x, y), toS(x, math.min(view, y + 0.28)), paint);
      }
      on = !on;
    }
  }

  void _drawTickLabels(Canvas canvas, Offset Function(double, double) toS) {
    final tp = TextPainter(textDirection: TextDirection.ltr);
    if (kind == GraphLabKind.trig) {
      final labels = <(double, String)>[
        (-2 * math.pi, '−2π'),
        (-math.pi, '−π'),
        (math.pi, 'π'),
        (2 * math.pi, '2π'),
      ];
      for (final item in labels) {
        tp.text = TextSpan(
          text: item.$2,
          style: TextStyle(
            color: const Color(0x99FFFFFF),
            fontSize: _tickFont,
            fontWeight: FontWeight.w700,
          ),
        );
        tp.layout();
        final xPt = toS(item.$1, 0);
        tp.paint(canvas, Offset(xPt.dx - tp.width / 2, xPt.dy + 4));
      }
      for (final i in const [-6, -4, -2, 2, 4, 6]) {
        tp.text = TextSpan(
          text: '$i',
          style: TextStyle(
            color: const Color(0x99FFFFFF),
            fontSize: _tickFont,
            fontWeight: FontWeight.w700,
          ),
        );
        tp.layout();
        final yPt = toS(0, i.toDouble());
        tp.paint(canvas, Offset(yPt.dx + 5, yPt.dy - tp.height / 2));
      }
      return;
    }
    for (final i in const [-6, -4, -2, 2, 4, 6]) {
      tp.text = TextSpan(
        text: '$i',
        style: TextStyle(
          color: const Color(0x99FFFFFF),
          fontSize: _tickFont,
          fontWeight: FontWeight.w700,
        ),
      );
      tp.layout();
      final xPt = toS(i.toDouble(), 0);
      tp.paint(canvas, Offset(xPt.dx - tp.width / 2, xPt.dy + 4));
      final yPt = toS(0, i.toDouble());
      tp.paint(canvas, Offset(yPt.dx + 5, yPt.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant FunctionCurvePainter old) {
    return old.kind != kind ||
        old.params != params ||
        old.ghost != ghost ||
        old.ghostOpacity != ghostOpacity ||
        old.showGuide != showGuide ||
        old.showInverse != showInverse ||
        old.revealAfter != revealAfter ||
        old.compact != compact ||
        old.referenceParams != referenceParams ||
        old.showTickLabels != showTickLabels ||
        old.showMarks != showMarks ||
        old.showDerivative != showDerivative;
  }
}

bool _sameCurve(GraphLabParams left, GraphLabParams right) {
  for (var x = -8.0; x <= 8.0; x += 0.5) {
    final a = left.eval(GraphLabKind.quadratic, x);
    final b = right.eval(GraphLabKind.quadratic, x);
    if ((a - b).abs() > 1e-6) return false;
  }
  return true;
}

Path _dashPath(Path source, List<double> pattern) {
  final dest = Path();
  var di = 0;
  for (final metric in source.computeMetrics()) {
    var distance = 0.0;
    var draw = true;
    while (distance < metric.length) {
      final len = pattern[di % pattern.length];
      di++;
      if (draw) {
        dest.addPath(
          metric.extractPath(distance, math.min(metric.length, distance + len)),
          Offset.zero,
        );
      }
      distance += len;
      draw = !draw;
    }
  }
  return dest;
}
