import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';

enum CoordinateGridMode { regionSelect, plotPoint, slopeGraph }

/// 여러 직선(①~⑤)과 보기 번호를 같은 색으로 맞출 때 사용.
const kFunctionGraphLineColors = [
  Color(0xFF64B5F6),
  Color(0xFF81C784),
  Color(0xFFFFB74D),
  Color(0xFFBA68C8),
  Color(0xFFF06292),
];

Color functionGraphLineColor(int oneBasedIndex) {
  final i = (oneBasedIndex - 1) % kFunctionGraphLineColors.length;
  return kFunctionGraphLineColors[i < 0 ? 0 : i];
}

class CoordinateGrid extends StatelessWidget {
  const CoordinateGrid({
    super.key,
    required this.mode,
    this.minCoord = -10,
    this.maxCoord = 10,
    this.userPoint,
    this.hintPoints = const [],
    this.slopeNumerator,
    this.slopeDenominator,
    this.showDeltaHints = false,
    this.enabled = true,
    this.feedbackRegion,
    this.feedbackCorrect,
    this.answerRegion,
    this.correctPoint,
    this.yIntercept,
    this.latticePoints = const [],
    this.showLatticeDots = false,
    this.workOverlayText,
    this.workOverlayRegion,
    this.graphLines = const [],
    this.parabolas = const [],
    this.hyperbolaProducts = const [],
    this.showPointCoordinates = false,
    this.xIntercept,
    this.onRegionSelected,
    this.onPointPlotted,
  });

  final CoordinateGridMode mode;
  final int minCoord;
  final int maxCoord;
  final GridPoint? userPoint;

  /// 오답 시 표시할 정답 좌표
  final GridPoint? correctPoint;
  final List<GridPoint> hintPoints;
  final int? slopeNumerator;
  final int? slopeDenominator;
  final bool showDeltaHints;
  final bool enabled;
  final PlaneRegion? feedbackRegion;
  final bool? feedbackCorrect;
  final PlaneRegion? answerRegion;
  final int? yIntercept;
  final List<GridPoint> latticePoints;
  final bool showLatticeDots;
  final String? workOverlayText;
  final PlaneRegion? workOverlayRegion;
  final List<GraphLineDescriptor> graphLines;
  final List<ParabolaDescriptor> parabolas;

  /// xy = a 인 반비례(쌍곡선) 곡선. 예: [6] → y=6/x.
  final List<int> hyperbolaProducts;
  final bool showPointCoordinates;
  final int? xIntercept;
  final ValueChanged<PlaneRegion>? onRegionSelected;
  final ValueChanged<GridPoint>? onPointPlotted;

  static const _axisHitUnits = 0.55;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapDown: enabled
              ? (d) => _handleTap(d.localPosition, constraints.biggest)
              : null,
          child: CustomPaint(
            painter: _CoordinateGridPainter(
              minCoord: minCoord,
              maxCoord: maxCoord,
              mode: mode,
              userPoint: userPoint,
              hintPoints: hintPoints,
              slopeNumerator: slopeNumerator,
              slopeDenominator: slopeDenominator,
              showDeltaHints: showDeltaHints,
              feedbackRegion: feedbackRegion,
              feedbackCorrect: feedbackCorrect,
              answerRegion: answerRegion,
              correctPoint: correctPoint,
              yIntercept: yIntercept,
              latticePoints: latticePoints,
              showLatticeDots: showLatticeDots,
              workOverlayText: workOverlayText,
              workOverlayRegion: workOverlayRegion,
              graphLines: graphLines,
              parabolas: parabolas,
              hyperbolaProducts: hyperbolaProducts,
              showPointCoordinates: showPointCoordinates,
              xIntercept: xIntercept,
            ),
            size: Size.infinite,
          ),
        );
      },
    );
  }

  void _handleTap(Offset local, Size size) {
    final mapper = _GridMapper(
      minCoord: minCoord,
      maxCoord: maxCoord,
      size: size,
    );
    if (mode == CoordinateGridMode.regionSelect) {
      final region = _hitRegion(mapper, local);
      if (region != null) onRegionSelected?.call(region);
      return;
    }
    if (mode == CoordinateGridMode.plotPoint) {
      final point = mapper.snapPoint(local);
      if (point != null) onPointPlotted?.call(point);
    }
  }

  /// 표준 수학 좌표계 사분면 (Ⅰ:+,+  Ⅱ:-,+  Ⅲ:-,-  Ⅳ:+,-)
  PlaneRegion? _hitRegion(_GridMapper mapper, Offset local) {
    final grid = mapper.toGrid(local);
    if (grid == null) return null;
    final (gx, gy) = grid;

    if (gx.abs() <= _axisHitUnits && gy.abs() <= _axisHitUnits) {
      return PlaneRegion.origin;
    }
    if (gy.abs() <= _axisHitUnits && gx.abs() > _axisHitUnits) {
      return PlaneRegion.xAxis;
    }
    if (gx.abs() <= _axisHitUnits && gy.abs() > _axisHitUnits) {
      return PlaneRegion.yAxis;
    }
    if (gx > 0 && gy > 0) return PlaneRegion.q1;
    if (gx < 0 && gy > 0) return PlaneRegion.q2;
    if (gx < 0 && gy < 0) return PlaneRegion.q3;
    if (gx > 0 && gy < 0) return PlaneRegion.q4;
    return null;
  }
}

class _GridMapper {
  _GridMapper({
    required this.minCoord,
    required this.maxCoord,
    required this.size,
  });

  final int minCoord;
  final int maxCoord;
  final Size size;

  late final double _padding = 18;
  late final double _span = (maxCoord - minCoord).toDouble();
  late final double _cell =
      math.min(size.width - _padding * 2, size.height - _padding * 2) / _span;
  late final Offset _origin = Offset(
    _padding + (-minCoord) * _cell,
    size.height - _padding - (-minCoord) * _cell,
  );

  Offset toPixel(int x, int y) =>
      Offset(_origin.dx + x * _cell, _origin.dy - y * _cell);

  Offset toPixelD(double x, double y) =>
      Offset(_origin.dx + x * _cell, _origin.dy - y * _cell);

  (double, double)? toGrid(Offset local) {
    final gx = (local.dx - _origin.dx) / _cell;
    final gy = (_origin.dy - local.dy) / _cell;
    if (gx < minCoord - 0.5 ||
        gx > maxCoord + 0.5 ||
        gy < minCoord - 0.5 ||
        gy > maxCoord + 0.5) {
      return null;
    }
    return (gx, gy);
  }

  GridPoint? snapPoint(Offset local) {
    final grid = toGrid(local);
    if (grid == null) return null;
    final x = grid.$1.round().clamp(minCoord, maxCoord);
    final y = grid.$2.round().clamp(minCoord, maxCoord);
    return GridPoint(x, y);
  }
}

class _CoordinateGridPainter extends CustomPainter {
  _CoordinateGridPainter({
    required this.minCoord,
    required this.maxCoord,
    required this.mode,
    required this.userPoint,
    required this.hintPoints,
    required this.slopeNumerator,
    required this.slopeDenominator,
    required this.showDeltaHints,
    required this.feedbackRegion,
    required this.feedbackCorrect,
    required this.answerRegion,
    required this.correctPoint,
    required this.yIntercept,
    required this.latticePoints,
    required this.showLatticeDots,
    required this.workOverlayText,
    required this.workOverlayRegion,
    required this.graphLines,
    required this.parabolas,
    required this.hyperbolaProducts,
    required this.showPointCoordinates,
    required this.xIntercept,
  });

  final int minCoord;
  final int maxCoord;
  final CoordinateGridMode mode;
  final GridPoint? userPoint;
  final GridPoint? correctPoint;
  final List<GridPoint> hintPoints;
  final int? slopeNumerator;
  final int? slopeDenominator;
  final int? yIntercept;
  final List<GridPoint> latticePoints;
  final bool showLatticeDots;
  final bool showDeltaHints;
  final PlaneRegion? feedbackRegion;
  final bool? feedbackCorrect;
  final PlaneRegion? answerRegion;
  final String? workOverlayText;
  final PlaneRegion? workOverlayRegion;
  final List<GraphLineDescriptor> graphLines;
  final List<ParabolaDescriptor> parabolas;
  final List<int> hyperbolaProducts;
  final bool showPointCoordinates;
  final int? xIntercept;

  static const _multiLineColors = kFunctionGraphLineColors;

  @override
  void paint(Canvas canvas, Size size) {
    final mapper = _GridMapper(
      minCoord: minCoord,
      maxCoord: maxCoord,
      size: size,
    );
    _drawGrid(canvas, mapper);
    _drawAxes(canvas, mapper);
    if (mode == CoordinateGridMode.plotPoint) {
      _drawAxisTickLabels(canvas, mapper);
    }
    if (mode == CoordinateGridMode.regionSelect) {
      _drawQuadrantLabels(canvas, mapper);
    }
    if (mode == CoordinateGridMode.slopeGraph) {
      // 좌표를 읽을 수 있어야 이론 참고 그래프가 타당하다
      _drawAxisTickLabels(canvas, mapper);
      if (parabolas.isNotEmpty) {
        for (var i = 0; i < parabolas.length; i++) {
          _drawParabola(
            canvas,
            mapper,
            parabolas[i],
            _multiLineColors[i % _multiLineColors.length],
          );
        }
      }
      if (graphLines.isNotEmpty) {
        for (var i = 0; i < graphLines.length; i++) {
          final line = graphLines[i];
          _drawGraphLine(
            canvas,
            mapper,
            line.slopeNumerator,
            line.slopeDenominator,
            line.yIntercept,
            /* color by 1-based index; if unset (0) use list order */
            (line.index >= 1
                    ? functionGraphLineColor(line.index)
                    : functionGraphLineColor(i + 1)),
          );
          final anchor = _lineLabelAnchorAtRightEnd(
            line.slopeNumerator.toDouble(),
            line.slopeDenominator.toDouble(),
            line.yIntercept.toDouble(),
          );
          final colorIndex = line.index >= 1 ? line.index : i + 1;
          final mark = graphChoiceMark(colorIndex);
          if (anchor != null && mark != null) {
            _drawText(
              canvas,
              mark,
              mapper.toPixelD(anchor.$1, anchor.$2) + const Offset(8, -10),
              color: functionGraphLineColor(colorIndex),
              fontSize: 14,
            );
          }
        }
      } else if (parabolas.isEmpty && hyperbolaProducts.isEmpty) {
        // 포물선·쌍곡선만 있을 때 일차 직선을 겹쳐 그리지 않음
        _drawGraphLine(
          canvas,
          mapper,
          slopeNumerator,
          slopeDenominator,
          yIntercept ?? 0,
          Colors.lightBlueAccent.withValues(alpha: 0.9),
        );
      }
      if (hyperbolaProducts.isNotEmpty) {
        for (var i = 0; i < hyperbolaProducts.length; i++) {
          _drawHyperbola(
            canvas,
            mapper,
            hyperbolaProducts[i],
            _multiLineColors[i % _multiLineColors.length],
          );
        }
      }
      if (xIntercept != null && yIntercept != null && yIntercept != 0) {
        final xPt = GridPoint(xIntercept!, 0);
        final yPt = GridPoint(0, yIntercept!);
        _drawMarker(canvas, mapper.toPixel(xPt.x, xPt.y), Colors.cyanAccent, 8);
        _drawMarker(canvas, mapper.toPixel(yPt.x, yPt.y), Colors.cyanAccent, 8);
        if (showPointCoordinates) {
          _drawPointCoordinateLabel(canvas, mapper, xPt, Colors.cyanAccent);
          _drawPointCoordinateLabel(canvas, mapper, yPt, Colors.cyanAccent);
        }
      }
      // 명시 점(graphPoint/hint) — 이차 참고점·두 점 직선 등
      // showLatticeDots 와 독립적으로 그림 (x절편 전용 마커와 중복될 때만 스킵)
      if (hintPoints.isNotEmpty && xIntercept == null) {
        final num = slopeNumerator;
        final den = slopeDenominator;
        final b = yIntercept ?? 0;
        final filterByLine = num != null && den != null && den != 0;
        for (final point in hintPoints) {
          if (filterByLine &&
              !gridPointOnLine(
                point,
                slopeNumerator: num,
                slopeDenominator: den,
                yIntercept: b,
              )) {
            continue;
          }
          _drawMarker(
            canvas,
            mapper.toPixel(point.x, point.y),
            Colors.amberAccent,
            7,
          );
          if (showPointCoordinates) {
            _drawPointCoordinateLabel(
              canvas,
              mapper,
              point,
              Colors.amberAccent,
            );
          }
        }
      }
      if (showLatticeDots) {
        final num = slopeNumerator;
        final den = slopeDenominator;
        final b = yIntercept ?? 0;
        final filterByLine = num != null && den != null && den != 0;
        for (final point in latticePoints) {
          // 직선 기울기가 있을 때만 직선 위 점 필터 (이차 참고점 표시 시 필터 생략)
          if (filterByLine &&
              !gridPointOnLine(
                point,
                slopeNumerator: num,
                slopeDenominator: den,
                yIntercept: b,
              )) {
            continue;
          }
          _drawMarker(
            canvas,
            mapper.toPixel(point.x, point.y),
            Colors.redAccent,
            5,
          );
          if (showPointCoordinates) {
            _drawPointCoordinateLabel(canvas, mapper, point, Colors.redAccent);
          }
        }
      }
      if (showDeltaHints && hintPoints.length >= 2) {
        _drawDeltaHints(canvas, mapper, hintPoints[0], hintPoints[1]);
      }
      if (yIntercept != null && yIntercept != 0) {
        final yPt = GridPoint(0, yIntercept!);
        _drawMarker(
          canvas,
          mapper.toPixel(0, yIntercept!),
          Colors.amberAccent.withValues(alpha: 0.85),
          6,
        );
        if (showPointCoordinates) {
          _drawPointCoordinateLabel(
            canvas,
            mapper,
            yPt,
            Colors.amberAccent.withValues(alpha: 0.9),
          );
        }
      }
      if (showPointCoordinates &&
          yIntercept == 0 &&
          slopeNumerator != null &&
          graphLines.isEmpty) {
        final origin = const GridPoint(0, 0);
        _drawPointCoordinateLabel(canvas, mapper, origin, Colors.white70);
      }
    }
    if (mode == CoordinateGridMode.plotPoint && feedbackCorrect == false) {
      if (correctPoint != null) {
        _drawPlotCoordinateGuides(
          canvas,
          mapper,
          correctPoint!,
          Colors.lightGreenAccent,
        );
      }
      if (userPoint != null &&
          (correctPoint == null || userPoint != correctPoint)) {
        _drawPlotCoordinateGuides(
          canvas,
          mapper,
          userPoint!,
          Colors.redAccent.withValues(alpha: 0.75),
        );
      }
    }
    if (correctPoint != null) {
      _drawMarker(
        canvas,
        mapper.toPixel(correctPoint!.x, correctPoint!.y),
        Colors.lightGreenAccent,
        9,
        ring: true,
      );
    }
    if (userPoint != null) {
      final color = feedbackCorrect == null
          ? Colors.amberAccent
          : feedbackCorrect!
          ? Colors.lightGreenAccent
          : Colors.redAccent;
      _drawMarker(canvas, mapper.toPixel(userPoint!.x, userPoint!.y), color, 8);
    }
    if (answerRegion != null && feedbackCorrect == false) {
      _drawRegionFeedback(canvas, mapper, answerRegion!, correct: true);
    }
    if (feedbackRegion != null && feedbackCorrect != null) {
      _drawRegionFeedback(
        canvas,
        mapper,
        feedbackRegion!,
        correct: feedbackCorrect!,
      );
    }
    if (workOverlayText != null && workOverlayRegion != null) {
      _drawWorkOverlay(canvas, mapper, workOverlayRegion!, workOverlayText!);
    }
  }

  void _drawGrid(Canvas canvas, _GridMapper mapper) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    for (var i = minCoord; i <= maxCoord; i++) {
      final x = mapper.toPixel(i, 0).dx;
      canvas.drawLine(
        Offset(x, mapper.toPixel(0, maxCoord).dy),
        Offset(x, mapper.toPixel(0, minCoord).dy),
        paint,
      );
      final y = mapper.toPixel(0, i).dy;
      canvas.drawLine(
        Offset(mapper.toPixel(minCoord, 0).dx, y),
        Offset(mapper.toPixel(maxCoord, 0).dx, y),
        paint,
      );
    }
  }

  void _drawQuadrantLabels(Canvas canvas, _GridMapper mapper) {
    const labels = {
      PlaneRegion.q1: 'I',
      PlaneRegion.q2: 'II',
      PlaneRegion.q3: 'III',
      PlaneRegion.q4: 'IV',
    };
    final centers = {
      PlaneRegion.q1: mapper.toPixelD(3.5, 3.5),
      PlaneRegion.q2: mapper.toPixelD(-3.5, 3.5),
      PlaneRegion.q3: mapper.toPixelD(-3.5, -3.5),
      PlaneRegion.q4: mapper.toPixelD(3.5, -3.5),
    };
    for (final entry in labels.entries) {
      _drawText(
        canvas,
        entry.value,
        centers[entry.key]! + const Offset(-6, -6),
        color: Colors.white.withValues(alpha: 0.35),
      );
    }
  }

  void _drawAxes(Canvas canvas, _GridMapper mapper) {
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 2;
    final origin = mapper.toPixel(0, 0);
    canvas.drawLine(
      mapper.toPixel(minCoord, 0),
      mapper.toPixel(maxCoord, 0),
      axisPaint,
    );
    canvas.drawLine(
      mapper.toPixel(0, minCoord),
      mapper.toPixel(0, maxCoord),
      axisPaint,
    );
    _drawText(canvas, 'O', origin + const Offset(-10, 8));
    _drawText(canvas, 'x', mapper.toPixel(maxCoord, 0) + const Offset(6, 8));
    _drawText(canvas, 'y', mapper.toPixel(0, maxCoord) + const Offset(-10, -8));
  }

  /// 좌표 찍기: x축·y축에 눈금 숫자 표시
  void _drawAxisTickLabels(Canvas canvas, _GridMapper mapper) {
    final tickColor = Colors.white.withValues(alpha: 0.6);
    final tickPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.2;

    for (var i = minCoord; i <= maxCoord; i++) {
      if (i == 0) continue;

      final onX = mapper.toPixel(i, 0);
      canvas.drawLine(
        onX + const Offset(0, -5),
        onX + const Offset(0, 5),
        tickPaint,
      );
      _drawText(
        canvas,
        '$i',
        onX + Offset(i > 0 ? -5 : -10, 10),
        color: tickColor,
        fontSize: 10,
      );

      final onY = mapper.toPixel(0, i);
      canvas.drawLine(
        onY + const Offset(-5, 0),
        onY + const Offset(5, 0),
        tickPaint,
      );
      _drawText(
        canvas,
        '$i',
        onY + const Offset(-22, -6),
        color: tickColor,
        fontSize: 10,
      );
    }
  }

  /// 오답 시 점의 x·y를 축에서 읽도록 화살표·눈금선 표시
  void _drawPlotCoordinateGuides(
    Canvas canvas,
    _GridMapper mapper,
    GridPoint point,
    Color color,
  ) {
    final p = mapper.toPixel(point.x, point.y);
    final footX = mapper.toPixel(point.x, 0);
    final footY = mapper.toPixel(0, point.y);

    final guide = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    _drawMarker(canvas, footX, color.withValues(alpha: 0.85), 4);
    _drawMarker(canvas, footY, color.withValues(alpha: 0.85), 4);

    // x축 → 점 (세로): x좌표
    _drawArrowSegment(canvas, footX, p, guide, arrowAtEnd: true);
    // y축 → 점 (가로): y좌표
    _drawArrowSegment(canvas, footY, p, guide, arrowAtEnd: true);

    _drawText(
      canvas,
      'x = ${point.x}',
      Offset((footX.dx + p.dx) / 2 - 14, footX.dy + 10),
      color: color,
      fontSize: 11,
      fontWeight: FontWeight.w700,
    );
    _drawText(
      canvas,
      'y = ${point.y}',
      Offset(footY.dx - 38, (footY.dy + p.dy) / 2 - 6),
      color: color,
      fontSize: 11,
      fontWeight: FontWeight.w700,
    );
  }

  void _drawArrowSegment(
    Canvas canvas,
    Offset from,
    Offset to,
    Paint paint, {
    required bool arrowAtEnd,
  }) {
    canvas.drawLine(from, to, paint);
    final delta = to - from;
    if (delta.distance < 6) return;
    final dir = Offset(delta.dx / delta.distance, delta.dy / delta.distance);
    final tip = arrowAtEnd ? to : from;
    final back = tip - dir * 9;
    final wing = Offset(-dir.dy, dir.dx) * 5;
    canvas.drawLine(tip, back + wing, paint);
    canvas.drawLine(tip, back - wing, paint);
  }

  void _drawGraphLine(
    Canvas canvas,
    _GridMapper mapper,
    int? num,
    int? den,
    int interceptInt,
    Color color,
  ) {
    if (num == null || den == null || den == 0) return;

    final intercept = interceptInt.toDouble();
    final endpoints = _clipLinearLineToGrid(
      num.toDouble(),
      den.toDouble(),
      intercept,
    );
    if (endpoints.length < 2) return;

    final paint = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      mapper.toPixelD(endpoints[0].$1, endpoints[0].$2),
      mapper.toPixelD(endpoints[1].$1, endpoints[1].$2),
      paint,
    );
  }

  /// y = a/x (a≠0). 양·음 x 분지를 따로 그려 축을 건너지 않게 한다.
  void _drawHyperbola(
    Canvas canvas,
    _GridMapper mapper,
    int a,
    Color color,
  ) {
    if (a == 0) return;
    final lo = minCoord.toDouble();
    final hi = maxCoord.toDouble();
    final paint = Paint()
      ..color = color.withValues(alpha: 0.92)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    void drawBranch(double xStart, double xEnd) {
      final path = Path();
      var started = false;
      const samples = 160;
      for (var i = 0; i <= samples; i++) {
        final x = xStart + (xEnd - xStart) * i / samples;
        if (x.abs() < 0.12) {
          started = false;
          continue;
        }
        final y = a / x;
        if (y < lo - 1.0 || y > hi + 1.0) {
          started = false;
          continue;
        }
        final p = mapper.toPixelD(x, y.clamp(lo - 0.05, hi + 0.05));
        if (!started) {
          path.moveTo(p.dx, p.dy);
          started = true;
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(path, paint);
    }

    if (hi > 0.12) drawBranch(0.12, hi);
    if (lo < -0.12) drawBranch(lo, -0.12);
  }

  void _drawParabola(
    Canvas canvas,
    _GridMapper mapper,
    ParabolaDescriptor parabola,
    Color color,
  ) {
    final path = Path();
    var started = false;
    final lo = minCoord.toDouble();
    final hi = maxCoord.toDouble();
    // 격자 확장 후에도 부드러운 곡선 — 샘플 밀도 증가
    final samples = math.max(160, ((hi - lo) * 24).round());
    for (var i = 0; i <= samples; i++) {
      final x = lo + (hi - lo) * i / samples;
      final y = parabola.yAt(x);
      // 살짝 밖까지 그려 끊김을 줄임 (완전 밖이면 세그먼트 끊기)
      if (y < lo - 1.0 || y > hi + 1.0) {
        started = false;
        continue;
      }
      final drawY = y.clamp(lo - 0.05, hi + 0.05);
      final p = mapper.toPixelD(x, drawY);
      if (!started) {
        path.moveTo(p.dx, p.dy);
        started = true;
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    final paint = Paint()
      ..color = color.withValues(alpha: 0.92)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);

    // x절편 마커 (판별식·교점 학습용)
    for (final r in parabola.realRoots()) {
      if (r < lo - 0.05 || r > hi + 0.05) continue;
      final pt = mapper.toPixelD(r, 0);
      _drawMarker(canvas, pt, Colors.cyanAccent, 5.5);
      final rLabel = (r - r.roundToDouble()).abs() < 1e-9
          ? r.round().toString()
          : r.toStringAsFixed(1);
      _drawText(
        canvas,
        '($rLabel,0)',
        pt + const Offset(-6, 10),
        color: Colors.cyanAccent,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      );
    }

    // ①~⑤ 라벨: 격자 안 곡선 위 점을 찾아 붙임 (화면 밖이면 꼭짓점 근처)
    Offset? labelPos;
    for (final tryX in const [
      2.0, -2.0, 1.5, -1.5, 3.0, -3.0, 0.5, -0.5, 0.0, 4.0, -4.0,
    ]) {
      if (tryX < lo || tryX > hi) continue;
      final ty = parabola.yAt(tryX);
      if (ty >= lo && ty <= hi) {
        labelPos = mapper.toPixelD(tryX, ty) + const Offset(6, -12);
        break;
      }
    }
    if (labelPos == null) {
      final vx = parabola.vertexX.clamp(lo, hi);
      final vy = parabola.yAt(vx);
      if (vy >= lo - 0.5 && vy <= hi + 0.5) {
        labelPos = mapper.toPixelD(vx, vy.clamp(lo, hi)) + const Offset(8, -14);
      }
    }
    if (labelPos != null &&
        parabola.index >= 1 &&
        parabola.index <= 5) {
      _drawText(
        canvas,
        '①②③④⑤'[parabola.index - 1],
        labelPos,
        color: color,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      );
    }

    if (parabola.showVertex) {
      final vx = parabola.vertexX;
      final vy = parabola.vertexY;
      // 꼭짓점이 격자 살짝 밖이어도 축 근처면 표시
      if (vx >= lo - 0.5 &&
          vx <= hi + 0.5 &&
          vy >= lo - 0.5 &&
          vy <= hi + 0.5) {
        final drawVx = vx.clamp(lo, hi);
        final drawVy = vy.clamp(lo, hi);
        final vertex = mapper.toPixelD(drawVx, drawVy);
        _drawMarker(canvas, vertex, Colors.amberAccent, 5.5, ring: true);
        // 대칭축
        final axisPaint = Paint()
          ..color = Colors.amberAccent.withValues(alpha: 0.55)
          ..strokeWidth = 1.4
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          mapper.toPixelD(drawVx, lo),
          mapper.toPixelD(drawVx, hi),
          axisPaint,
        );
        final xLabel = vx == vx.roundToDouble()
            ? vx.round().toString()
            : vx.toStringAsFixed(1);
        final yLabel = vy == vy.roundToDouble()
            ? vy.round().toString()
            : vy.toStringAsFixed(1);
        _drawText(
          canvas,
          '꼭짓점 ($xLabel,$yLabel)',
          vertex + const Offset(8, -26),
          color: Colors.amberAccent,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        );
        final aVal = parabola.aValue;
        final extremum = aVal > 0 ? '최솟값' : '최댓값';
        _drawText(
          canvas,
          '$extremum $yLabel',
          vertex + const Offset(8, -10),
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        );
      }
    }
  }

  (double, double)? _lineLabelAnchorAtRightEnd(
    double num,
    double den,
    double b,
  ) {
    final endpoints = _clipLinearLineToGrid(num, den, b);
    if (endpoints.length < 2) return null;
    return endpoints.reduce((a, c) {
      if (c.$1 > a.$1) return c;
      if (c.$1 == a.$1 && c.$2 > a.$2) return c;
      return a;
    });
  }

  /// y = (num/den)·x + b 와 격자 [minCoord, maxCoord]² 교점 2개
  List<(double, double)> _clipLinearLineToGrid(
    double num,
    double den,
    double b,
  ) {
    final lo = minCoord.toDouble();
    final hi = maxCoord.toDouble();
    final hits = <(double, double)>[];

    void tryPoint(double x, double y) {
      if (x >= lo && x <= hi && y >= lo && y <= hi) {
        hits.add((x, y));
      }
    }

    tryPoint(lo, num * lo / den + b);
    tryPoint(hi, num * hi / den + b);
    if (num != 0) {
      tryPoint((lo - b) * den / num, lo);
      tryPoint((hi - b) * den / num, hi);
    }

    final seen = <String>{};
    final unique = <(double, double)>[];
    for (final (x, y) in hits) {
      final key = '${x.toStringAsFixed(6)},${y.toStringAsFixed(6)}';
      if (seen.add(key)) unique.add((x, y));
    }
    if (unique.length < 2) return const [];

    var bestI = 0;
    var bestJ = 1;
    var bestDist = 0.0;
    for (var i = 0; i < unique.length; i++) {
      for (var j = i + 1; j < unique.length; j++) {
        final dx = unique[i].$1 - unique[j].$1;
        final dy = unique[i].$2 - unique[j].$2;
        final dist = dx * dx + dy * dy;
        if (dist > bestDist) {
          bestDist = dist;
          bestI = i;
          bestJ = j;
        }
      }
    }
    return [unique[bestI], unique[bestJ]];
  }

  void _drawPointCoordinateLabel(
    Canvas canvas,
    _GridMapper mapper,
    GridPoint point,
    Color color,
  ) {
    final pixel = mapper.toPixel(point.x, point.y);
    const markerRadius = 6.0;
    const gap = 2.0;
    final text = '(${point.x}, ${point.y})';
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    late Offset anchor;
    if (point.x == 0 && point.y == 0) {
      anchor = pixel + Offset(6, 6);
    } else if (point.y >= 0) {
      final top = pixel.dy - markerRadius - gap - painter.height;
      anchor = point.x >= 0
          ? Offset(pixel.dx + markerRadius + gap, top)
          : Offset(pixel.dx - markerRadius - gap - painter.width, top);
    } else {
      final bottom = pixel.dy + markerRadius + gap;
      anchor = point.x >= 0
          ? Offset(pixel.dx + markerRadius + gap, bottom)
          : Offset(pixel.dx - markerRadius - gap - painter.width, bottom);
    }
    painter.paint(canvas, anchor);
  }

  void _drawDeltaHints(
    Canvas canvas,
    _GridMapper mapper,
    GridPoint a,
    GridPoint b,
  ) {
    final p1 = mapper.toPixel(a.x, a.y);
    final p2 = mapper.toPixel(b.x, b.y);
    final corner = mapper.toPixel(b.x, a.y);
    final dash = Paint()
      ..color = Colors.amber.withValues(alpha: 0.85)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(p1, corner, dash);
    canvas.drawLine(corner, p2, dash);
    final dxLabel = 'Δx=${b.x - a.x}';
    final dyLabel = 'Δy=${b.y - a.y}';
    _drawText(
      canvas,
      dxLabel,
      Offset(
        (p1.dx + corner.dx) / 2 - dxLabel.length * 2.5,
        (p1.dy + corner.dy) / 2 + 2,
      ),
      color: Colors.amber.shade100,
      fontSize: 10,
      fontWeight: FontWeight.w600,
    );
    _drawText(
      canvas,
      dyLabel,
      Offset((corner.dx + p2.dx) / 2 + 4, (corner.dy + p2.dy) / 2 - 6),
      color: Colors.amber.shade100,
      fontSize: 10,
      fontWeight: FontWeight.w600,
    );
  }

  void _drawMarker(
    Canvas canvas,
    Offset center,
    Color color,
    double radius, {
    bool ring = false,
  }) {
    if (ring) {
      canvas.drawCircle(
        center,
        radius + 3,
        Paint()
          ..color = color.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
    canvas.drawCircle(center, radius, Paint()..color = color);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _drawRegionFeedback(
    Canvas canvas,
    _GridMapper mapper,
    PlaneRegion region, {
    required bool correct,
  }) {
    final fill = correct
        ? Colors.lightGreenAccent.withValues(alpha: 0.22)
        : Colors.redAccent.withValues(alpha: 0.18);
    final stroke = correct ? Colors.lightGreenAccent : Colors.redAccent;

    if (region == PlaneRegion.origin) {
      final center = mapper.toPixel(0, 0);
      canvas.drawCircle(center, 10, Paint()..color = fill);
      canvas.drawCircle(
        center,
        10,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      return;
    }

    if (region == PlaneRegion.xAxis || region == PlaneRegion.yAxis) {
      final rect = _regionRect(mapper, region);
      if (rect == null) return;
      canvas.drawRect(rect, Paint()..color = fill);
      canvas.drawRect(
        rect,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      return;
    }

    final rect = _regionRect(mapper, region);
    if (rect == null) return;
    canvas.drawRect(rect, Paint()..color = fill);
    canvas.drawRect(
      rect,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  void _drawWorkOverlay(
    Canvas canvas,
    _GridMapper mapper,
    PlaneRegion region,
    String text,
  ) {
    final rect = _regionRect(mapper, region);
    if (rect == null) return;
    final inset = rect.deflate(8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(inset, const Radius.circular(8)),
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );
    final lines = text.split('\n');
    var y = inset.top + 6;
    for (final line in lines) {
      _drawText(
        canvas,
        line,
        Offset(inset.left + 6, y),
        color: Colors.white.withValues(alpha: 0.92),
        fontSize: 11,
      );
      y += 14;
    }
  }

  Rect? _regionRect(_GridMapper mapper, PlaneRegion region) {
    final origin = mapper.toPixel(0, 0);
    final topRight = mapper.toPixel(maxCoord, maxCoord);
    final bottomLeft = mapper.toPixel(minCoord, minCoord);
    final topLeft = mapper.toPixel(minCoord, maxCoord);
    final bottomRight = mapper.toPixel(maxCoord, minCoord);
    final band = CoordinateGrid._axisHitUnits;
    final xBandLeft = mapper.toPixelD(-band, 0).dx;
    final xBandRight = mapper.toPixelD(band, 0).dx;
    final yBandTop = mapper.toPixelD(0, band).dy;
    final yBandBottom = mapper.toPixelD(0, -band).dy;

    return switch (region) {
      // Flutter Rect: top <= bottom (화면 y는 아래로 증가)
      PlaneRegion.q1 => Rect.fromLTRB(
        origin.dx,
        topRight.dy,
        topRight.dx,
        origin.dy,
      ),
      PlaneRegion.q2 => Rect.fromLTRB(
        topLeft.dx,
        topLeft.dy,
        origin.dx,
        origin.dy,
      ),
      PlaneRegion.q3 => Rect.fromLTRB(
        bottomLeft.dx,
        bottomLeft.dy,
        origin.dx,
        origin.dy,
      ),
      PlaneRegion.q4 => Rect.fromLTRB(
        origin.dx,
        bottomRight.dy,
        bottomRight.dx,
        origin.dy,
      ),
      PlaneRegion.xAxis => Rect.fromLTRB(
        mapper.toPixel(minCoord, 0).dx,
        yBandTop,
        mapper.toPixel(maxCoord, 0).dx,
        yBandBottom,
      ),
      PlaneRegion.yAxis => Rect.fromLTRB(
        xBandLeft,
        mapper.toPixel(0, maxCoord).dy,
        xBandRight,
        mapper.toPixel(0, minCoord).dy,
      ),
      PlaneRegion.origin => Rect.fromLTRB(
        xBandLeft,
        yBandTop,
        xBandRight,
        yBandBottom,
      ),
    };
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset at, {
    Color color = Colors.white70,
    double fontSize = 11,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _CoordinateGridPainter oldDelegate) => true;
}
