import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

class GeometryDiagramPanel extends StatelessWidget {
  const GeometryDiagramPanel({
    super.key,
    required this.extras,
    this.expand = false,
  });

  final GeometryDiagramExtras extras;

  /// true이면 오른쪽 그래프 탭 등 가용 높이를 채움.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: Colors.black.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
    );
    // 논리 좌표계로 그린 뒤 FittedBox로 가용 영역에 맞춤 → overflow·잘림 완화
    final paintChild = LayoutBuilder(
      builder: (context, constraints) {
        final isCoordDiv =
            extras.kind == GeometryDiagramKind.coordinateDivision;
        final w = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : 280.0;
        final h = constraints.maxHeight.isFinite && constraints.maxHeight > 0
            ? constraints.maxHeight
            : 160.0;
        // 좌표 내분·외분: 가용 영역을 더 크게 채워 눈금·점이 잘 보이게
        final paintW = isCoordDiv
            ? w.clamp(160.0, 560.0)
            : w.clamp(120.0, 400.0);
        final paintH = isCoordDiv
            ? h.clamp(160.0, 420.0)
            : h.clamp(100.0, 280.0);
        return FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.center,
          child: SizedBox(
            width: paintW,
            height: paintH,
            child: CustomPaint(
              painter: _GeometryDiagramPainter(extras),
              child: const SizedBox.expand(),
            ),
          ),
        );
      },
    );
    if (expand) {
      return Container(
        margin: scaledInsetsAll(context, 8),
        decoration: decoration,
        clipBehavior: Clip.hardEdge,
        child: paintChild,
      );
    }
    // 고정 높이로 왼쪽 문제 영역 overflow 방지 (입체·합동은 소폭 여유)
    final isLimitGraph =
        extras.kind == GeometryDiagramKind.rationalLimitGraph ||
        extras.kind == GeometryDiagramKind.rateCompareGraph ||
        extras.kind == GeometryDiagramKind.trigSinGraph ||
        extras.kind == GeometryDiagramKind.calcCurve;
    final isCoordDiv = extras.kind == GeometryDiagramKind.coordinateDivision;
    final isPrism =
        extras.kind == GeometryDiagramKind.rectangularPrism ||
        (extras.kind == GeometryDiagramKind.middleSolid &&
            (extras.labels.isEmpty ||
                extras.labels.first == 'prism' ||
                extras.labels.first == 'cube' ||
                extras.labels.first == 'sphere' ||
                extras.labels.first == 'cylinder'));
    final isCongruence =
        extras.kind == GeometryDiagramKind.triangleCongruence ||
        extras.kind == GeometryDiagramKind.rightTriangleCongruence;
    final isCircumcenter =
        extras.kind == GeometryDiagramKind.circumcenterProof ||
        extras.kind == GeometryDiagramKind.circumcenterAngle;
    final isDual =
        extras.markedSides.isNotEmpty && extras.markedSides.first == 'comp2';
    final height = isLimitGraph
        ? responsiveValue(
            context: context,
            phone: isDual ? 200.0 : 170.0,
            tablet: isDual ? 260.0 : 220.0,
          )
        : isCoordDiv
        ? responsiveValue(context: context, phone: 280.0, tablet: 360.0)
        : isPrism
        ? responsiveValue(context: context, phone: 140.0, tablet: 168.0)
        : isCircumcenter
        ? responsiveValue(context: context, phone: 200.0, tablet: 260.0)
        : isCongruence
        ? responsiveValue(context: context, phone: 168.0, tablet: 200.0)
        : responsiveValue(context: context, phone: 148.0, tablet: 180.0);
    return Container(
      height: height,
      width: double.infinity,
      margin: EdgeInsets.only(bottom: scaledSpacing(context, 8)),
      decoration: decoration,
      clipBehavior: Clip.hardEdge,
      child: paintChild,
    );
  }
}

/// 벤 두 원의 이름. labels[2]가 왼쪽, labels[3]이 오른쪽이다.
/// 없거나 비어 있으면 A, B.
(String, String) vennCircleNames(List<String> labels) {
  String pick(int index, String fallback) {
    if (index >= labels.length) return fallback;
    final name = labels[index].trim();
    return name.isEmpty ? fallback : name;
  }

  return (pick(2, 'A'), pick(3, 'B'));
}

/// 서로소 벤의 두 원. 겹치지 않고 전체집합 사각형 안에 들어간다.
({double radius, double halfSeparation}) vennDisjointCircles({
  required double universeWidth,
  required double universeHeight,
  double inset = 12,
  double gap = 10,
}) {
  final innerW = math.max(0.0, universeWidth - inset * 2);
  final innerH = math.max(0.0, universeHeight - inset * 2);
  final radius = math.max(0.0, math.min((innerW - gap) / 4, innerH / 2));
  return (radius: radius, halfSeparation: radius + gap / 2);
}

class _GeometryDiagramPainter extends CustomPainter {
  _GeometryDiagramPainter(this.extras);

  final GeometryDiagramExtras extras;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    switch (extras.kind) {
      case GeometryDiagramKind.lineSegment:
        _drawLineSegment(canvas, size, paint);
      case GeometryDiagramKind.segmentDistance:
        _drawSegmentDistance(canvas, size, paint);
      case GeometryDiagramKind.numberLineDistance:
        _drawNumberLineDistance(canvas, size, paint);
      case GeometryDiagramKind.numberLineInternalDivision:
        _drawNumberLineInternalDivision(canvas, size, paint);
      case GeometryDiagramKind.verticalAngles:
        _drawVerticalAngles(canvas, size, paint);
      case GeometryDiagramKind.basicAngle:
        _drawBasicAngle(canvas, size, paint);
      case GeometryDiagramKind.pointLinePlane:
        _drawPointLinePlane(canvas, size, paint);
      case GeometryDiagramKind.linePlaneIntersection:
        _drawLinePlaneIntersection(canvas, size, paint);
      case GeometryDiagramKind.spatialLineRelations:
        _drawSpatialLineRelations(canvas, size, paint);
      case GeometryDiagramKind.rectangularPrism:
        _drawRectangularPrism(canvas, size, paint);
      case GeometryDiagramKind.tetrahedron:
        _drawTetrahedron(canvas, size, paint);
      case GeometryDiagramKind.triangularPrism:
        _drawTriangularPrism(canvas, size, paint);
      case GeometryDiagramKind.planeIntersection:
        _drawPlaneIntersection(canvas, size, paint);
      case GeometryDiagramKind.planeLinesIntersect:
        _drawPlaneLinesIntersect(canvas, size, paint);
      case GeometryDiagramKind.perpendicularFoot:
        _drawPerpendicularFoot(canvas, size, paint);
      case GeometryDiagramKind.linearPairAngles:
        _drawLinearPairAngles(canvas, size, paint);
      case GeometryDiagramKind.anglePositions:
        _drawAnglePositions(canvas, size, paint);
      case GeometryDiagramKind.basicConstruction:
        _drawBasicConstruction(canvas, size, paint);
      case GeometryDiagramKind.bisectorConstruction:
        _drawBisectorConstruction(canvas, size, paint);
      case GeometryDiagramKind.triangleConstruction:
        _drawTriangleConstruction(canvas, size, paint);
      case GeometryDiagramKind.lineThroughPoint:
        _drawLineThroughPoint(canvas, size, paint);
      case GeometryDiagramKind.parallelAngles:
        _drawParallelAngles(canvas, size, paint);
      case GeometryDiagramKind.parallelTriangleAngles:
        _drawParallelTriangleAngles(canvas, size, paint);
      case GeometryDiagramKind.triangleCongruence:
        _drawCongruenceChoices(canvas, size, paint);
      case GeometryDiagramKind.rightTriangleCongruence:
        _drawRightTriangle(canvas, size, paint);
      case GeometryDiagramKind.isoscelesTriangle:
        _drawIsosceles(canvas, size, paint);
      case GeometryDiagramKind.circumcenterProof:
        _drawCircumcenter(canvas, size, paint);
      case GeometryDiagramKind.circumcenterAngle:
        _drawCircleAngles(canvas, size, paint);
      case GeometryDiagramKind.incenter:
        _drawIncenter(canvas, size, paint);
      case GeometryDiagramKind.middleQuadrilateral:
        _drawMiddleQuadrilateral(canvas, size, paint);
      case GeometryDiagramKind.middleCircleProperty:
        _drawMiddleCircleProperty(canvas, size, paint);
      case GeometryDiagramKind.middleSolid:
        _drawMiddleSolid(canvas, size, paint);
      case GeometryDiagramKind.centroidMedian:
        _drawCentroidMedian(canvas, size, paint);
      case GeometryDiagramKind.centroidSixAreas:
        _drawCentroidSixAreas(canvas, size, paint);
      case GeometryDiagramKind.centroidMidsegmentAreas:
        _drawCentroidMidsegmentAreas(canvas, size, paint);
      case GeometryDiagramKind.coordinateDivision:
        _drawCoordinateDivision(canvas, size, paint);
      case GeometryDiagramKind.vennDiagram:
        _drawVennDiagram(canvas, size, paint);
      case GeometryDiagramKind.perpendicularLines:
        _drawPerpendicularLines(canvas, size, paint);
      case GeometryDiagramKind.pointLineDistance:
        _drawPointLineDistance(canvas, size, paint);
      case GeometryDiagramKind.circleEquation:
        _drawCircleEquation(canvas, size, paint);
      case GeometryDiagramKind.circleLineRelation:
        _drawCircleLineRelation(canvas, size, paint);
      case GeometryDiagramKind.twoCircles:
        _drawTwoCircles(canvas, size, paint);
      case GeometryDiagramKind.rationalLimitGraph:
        _drawRationalLimitGraph(canvas, size, paint);
      case GeometryDiagramKind.rateCompareGraph:
        _drawRateCompareGraph(canvas, size, paint);
      case GeometryDiagramKind.trigSinGraph:
        _drawTrigSinGraph(canvas, size, paint);
      case GeometryDiagramKind.calcCurve:
        _drawCalcCurve(canvas, size, paint);
      case GeometryDiagramKind.generalAngle:
        _drawGeneralAngle(canvas, size, paint);
      case GeometryDiagramKind.elementarySquare:
        _drawElementarySquare(canvas, size, paint);
      case GeometryDiagramKind.elementaryRectangle:
        _drawElementaryRectangle(canvas, size, paint);
      case GeometryDiagramKind.elementaryParallelogram:
        _drawElementaryParallelogram(canvas, size, paint);
      case GeometryDiagramKind.elementaryTrapezoid:
        _drawElementaryTrapezoid(canvas, size, paint);
      case GeometryDiagramKind.elementaryTrianglePerimeter:
        _drawElementaryTrianglePerimeter(canvas, size, paint);
      case GeometryDiagramKind.elementaryEquilateralTriangle:
        _drawElementaryEquilateralTriangle(canvas, size, paint);
      case GeometryDiagramKind.elementaryIsoscelesTriangle:
        _drawElementaryIsoscelesTriangle(canvas, size, paint);
      case GeometryDiagramKind.elementaryTriangleArea:
        _drawElementaryTriangleArea(canvas, size, paint);
      case GeometryDiagramKind.elementaryRightTriangle:
        _drawElementaryRightTriangle(canvas, size, paint);
      case GeometryDiagramKind.elementaryCircle:
        _drawElementaryCircle(canvas, size, paint);
      case GeometryDiagramKind.elementaryTriangleExterior:
        _drawElementaryTriangleExterior(canvas, size, paint);
      case GeometryDiagramKind.relationSketch:
        _drawRelationSketch(canvas, size, paint);
    }
  }

  /// 함수1. 같은 x에 점이 둘인지 그림으로 본다.
  void _drawRelationSketch(Canvas canvas, Size size, Paint paint) {
    final id = extras.labels.isEmpty ? 'circle' : extras.labels.first;
    final caption = extras.labels.length > 1 ? extras.labels[1] : id;
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.2;
    final ox = size.width / 2;
    final oy = size.height / 2;
    canvas.drawLine(Offset(16, oy), Offset(size.width - 16, oy), axis);
    canvas.drawLine(Offset(ox, 16), Offset(ox, size.height - 28), axis);
    final curve = Paint()
      ..color = const Color(0xFFFFE082)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    double xOf(double u) => ox + u * size.width * 0.08;
    double yOf(double v) => oy - v * size.height * 0.08;
    void poly(List<Offset> points) {
      if (points.length < 2) return;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, curve);
    }

    List<Offset> sample(
      double Function(double t) u,
      double Function(double t) v,
    ) {
      return [
        for (var i = 0; i <= 48; i++) Offset(xOf(u(i / 48)), yOf(v(i / 48))),
      ];
    }

    switch (id) {
      case 'vline':
        canvas.drawLine(
          Offset(xOf(1.4), yOf(-3.1)),
          Offset(xOf(1.4), yOf(3.1)),
          curve,
        );
      case 'sideParabola':
        poly(
          sample(
            (t) => 0.22 * _lerp(-3.2, 3.2, t) * _lerp(-3.2, 3.2, t),
            (t) => _lerp(-3.2, 3.2, t),
          ),
        );
      case 'ellipse':
        poly(sample((t) => 2.5 * _cos(t), (t) => 1.5 * _sin(t)));
      case 'absY':
        poly([Offset(xOf(0), yOf(0)), Offset(xOf(2.8), yOf(2.8))]);
        poly([Offset(xOf(0), yOf(0)), Offset(xOf(2.8), yOf(-2.8))]);
      case 'crossLines':
        poly([Offset(xOf(-2.6), yOf(-2.6)), Offset(xOf(2.6), yOf(2.6))]);
        poly([Offset(xOf(-2.6), yOf(2.6)), Offset(xOf(2.6), yOf(-2.6))]);
      case 'vsegment':
        canvas.drawLine(
          Offset(xOf(0.6), yOf(-1.4)),
          Offset(xOf(0.6), yOf(1.8)),
          curve,
        );
      case 'twoPoints':
        canvas.drawCircle(Offset(xOf(0), yOf(1.3)), 5, curve);
        canvas.drawCircle(Offset(xOf(0), yOf(-1.5)), 5, curve);
      case 'sideS':
        poly(
          sample((t) {
            final v = _lerp(-2.8, 2.8, t);
            return 0.35 * v + 1.1 * _sin(t * 2);
          }, (t) => _lerp(-2.8, 2.8, t)),
        );
      case 'line':
        poly([Offset(xOf(-2.8), yOf(-2.2)), Offset(xOf(2.8), yOf(2.4))]);
      case 'upParabola':
        poly(
          sample(
            (t) {
              final u = _lerp(-2.6, 2.6, t);
              return u;
            },
            (t) {
              final u = _lerp(-2.6, 2.6, t);
              return 0.42 * u * u - 1.4;
            },
          ),
        );
      case 'absX':
        poly([Offset(xOf(-2.6), yOf(2.6)), Offset(xOf(0), yOf(0))]);
        poly([Offset(xOf(0), yOf(0)), Offset(xOf(2.6), yOf(2.6))]);
      case 'hline':
        canvas.drawLine(
          Offset(xOf(-2.8), yOf(1.3)),
          Offset(xOf(2.8), yOf(1.3)),
          curve,
        );
      case 'pointsOk':
        canvas.drawCircle(Offset(xOf(-1.8), yOf(0.6)), 5, curve);
        canvas.drawCircle(Offset(xOf(0.2), yOf(1.6)), 5, curve);
        canvas.drawCircle(Offset(xOf(1.8), yOf(-0.4)), 5, curve);
      case 'sqrtRay':
        poly(
          sample(
            (t) => _lerp(0, 3.0, t),
            (t) => 1.7 * math.sqrt(_lerp(0, 3.0, t)),
          ),
        );
      case 'cubic':
        poly(
          sample(
            (t) {
              final u = _lerp(-2.1, 2.1, t);
              return u;
            },
            (t) {
              final u = _lerp(-2.1, 2.1, t);
              return 0.28 * u * u * u;
            },
          ),
        );
      case 'step':
        canvas.drawLine(
          Offset(xOf(-2.6), yOf(1.5)),
          Offset(xOf(-0.9), yOf(1.5)),
          curve,
        );
        canvas.drawLine(
          Offset(xOf(-0.6), yOf(0)),
          Offset(xOf(0.8), yOf(0)),
          curve,
        );
        canvas.drawLine(
          Offset(xOf(1.1), yOf(-1.4)),
          Offset(xOf(2.6), yOf(-1.4)),
          curve,
        );
      case 'onePoint':
        canvas.drawCircle(Offset(xOf(0.8), yOf(1.1)), 5, curve);
      case 'rayLine':
        canvas.drawLine(
          Offset(xOf(0), yOf(0)),
          Offset(xOf(2.8), yOf(2.2)),
          curve,
        );
        canvas.drawCircle(Offset(xOf(0), yOf(0)), 4.5, curve);
      case 'twoParabolas':
        poly(
          sample(
            (t) {
              final u = _lerp(-2.6, 2.6, t);
              return u;
            },
            (t) {
              final u = _lerp(-2.6, 2.6, t);
              return 0.28 * u * u + 1.15;
            },
          ),
        );
        poly(
          sample(
            (t) {
              final u = _lerp(-2.6, 2.6, t);
              return u;
            },
            (t) {
              final u = _lerp(-2.6, 2.6, t);
              return -0.28 * u * u - 1.15;
            },
          ),
        );
      case 'zigZag':
        poly([
          Offset(xOf(-2.6), yOf(-1.2)),
          Offset(xOf(-1.0), yOf(1.4)),
          Offset(xOf(0.4), yOf(-0.6)),
          Offset(xOf(2.6), yOf(1.8)),
        ]);
      case 'gapPoints':
        canvas.drawCircle(Offset(xOf(-2.0), yOf(1.2)), 5, curve);
        canvas.drawCircle(Offset(xOf(-0.2), yOf(-0.8)), 5, curve);
        canvas.drawCircle(Offset(xOf(1.6), yOf(0.9)), 5, curve);
      case 'holeLine':
        canvas.drawLine(
          Offset(xOf(-2.8), yOf(-1.6)),
          Offset(xOf(-0.35), yOf(0.05)),
          curve,
        );
        canvas.drawLine(
          Offset(xOf(0.35), yOf(0.55)),
          Offset(xOf(2.8), yOf(2.2)),
          curve,
        );
        canvas.drawCircle(Offset(xOf(0), yOf(0.3)), 4.2, curve);
      case 'twoRays':
        poly([Offset(xOf(0), yOf(0)), Offset(xOf(2.8), yOf(2.4))]);
        poly([Offset(xOf(0), yOf(0)), Offset(xOf(2.8), yOf(-2.4))]);
      case 'circle':
      default:
        poly(sample((t) => 2.15 * _cos(t), (t) => 2.15 * _sin(t)));
    }
    final tp = TextPainter(
      text: TextSpan(
        text: caption,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 24);
    tp.paint(canvas, Offset(12, size.height - tp.height - 6));
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  double _cos(double t) => math.cos(t * math.pi * 2);

  double _sin(double t) => math.sin(t * math.pi * 2);

  /// 점 A, B 두 점만으로 선분·반직선·직선을 구분해 표시.
  void _drawLineSegment(Canvas canvas, Size size, Paint paint) {
    final y = size.height * 0.52;
    final a = Offset(size.width * 0.30, y);
    final b = Offset(size.width * 0.62, y);
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'segment';
    final firstLabel = extras.labels.length > 1 ? extras.labels[1] : 'A';
    final secondLabel = extras.labels.length > 2 ? extras.labels[2] : 'B';
    final stroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    switch (mode) {
      case 'ray':
        // 반직선 AB: A에서 시작, B를 지나 한 방향으로 연장
        final rayEnd = Offset(size.width * 0.90, y);
        canvas.drawLine(a, rayEnd, stroke);
        _drawArrowHead(canvas, b, rayEnd, Colors.amberAccent);
        _drawEndpoint(canvas, a, filled: true);
        canvas.drawCircle(b, 4, Paint()..color = Colors.lightGreenAccent);
      case 'line':
        // 직선 AB: A, B를 지나 양방향 무한
        final left = Offset(size.width * 0.08, y);
        final right = Offset(size.width * 0.92, y);
        canvas.drawLine(left, right, stroke);
        _drawArrowHead(
          canvas,
          Offset(size.width * 0.50, y),
          right,
          Colors.white70,
        );
        _drawArrowHead(
          canvas,
          Offset(size.width * 0.50, y),
          left,
          Colors.white70,
        );
        _drawEndpoint(canvas, a, filled: true);
        _drawEndpoint(canvas, b, filled: true);
      default: // segment
        canvas.drawLine(a, b, stroke);
        _drawEndpoint(canvas, a, filled: true);
        _drawEndpoint(canvas, b, filled: true);
    }
    _text(canvas, firstLabel, a + const Offset(-10, 14), Colors.amberAccent);
    _text(
      canvas,
      secondLabel,
      b + const Offset(-6, 14),
      Colors.lightGreenAccent,
    );
  }

  void _drawEndpoint(Canvas canvas, Offset p, {required bool filled}) {
    if (filled) {
      canvas.drawCircle(p, 5, Paint()..color = Colors.amberAccent);
    } else {
      canvas.drawCircle(
        p,
        5,
        Paint()
          ..color = Colors.lightGreenAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _drawArrowHead(Canvas canvas, Offset from, Offset to, Color color) {
    final dir = to - from;
    if (dir.distance < 1) return;
    final u = dir / dir.distance;
    final left = Offset(-u.dy, u.dx);
    final tip = to;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(
        tip.dx - u.dx * 12 + left.dx * 5,
        tip.dy - u.dy * 12 + left.dy * 5,
      )
      ..lineTo(
        tip.dx - u.dx * 12 - left.dx * 5,
        tip.dy - u.dy * 12 - left.dy * 5,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawSegmentDistance(Canvas canvas, Size size, Paint paint) {
    final twoSegments = extras.labels.contains('twoSegments');
    final isRatio = extras.labels.contains('ratio');
    final isInternalRatio = extras.labels.contains('ratioInternal');
    final isMidpoint = extras.labels.contains('midpoint');
    final lens = extras.markedAngles; // 길이 식 라벨

    if (twoSegments) {
      // AB = lens[0], CD = lens[1] — 서로 다른 두 선분 (AB=CD 유형)
      final y1 = size.height * 0.38;
      final y2 = size.height * 0.70;
      final a = Offset(size.width * 0.16, y1);
      final b = Offset(size.width * 0.52, y1);
      final c = Offset(size.width * 0.48, y2);
      final d = Offset(size.width * 0.86, y2);
      canvas.drawLine(a, b, paint);
      canvas.drawLine(c, d, paint);
      for (final p in [a, b, c, d]) {
        canvas.drawCircle(p, 4.5, Paint()..color = Colors.lightGreenAccent);
      }
      _text(canvas, 'A', a + const Offset(-10, 12), Colors.amberAccent);
      _text(canvas, 'B', b + const Offset(2, 12), Colors.amberAccent);
      _text(canvas, 'C', c + const Offset(-10, 12), Colors.lightBlueAccent);
      _text(canvas, 'D', d + const Offset(2, 12), Colors.lightBlueAccent);

      final abLen = lens.isNotEmpty ? lens[0] : 'AB';
      final cdLen = lens.length > 1 ? lens[1] : 'CD';
      _drawSegmentLengthLabel(
        canvas,
        a,
        b,
        abLen,
        Colors.amberAccent,
        above: true,
      );
      _drawSegmentLengthLabel(
        canvas,
        c,
        d,
        cdLen,
        Colors.lightBlueAccent,
        above: true,
      );
      _drawSegmentPhrase(
        canvas,
        Offset(size.width * 0.38, size.height * 0.88),
        Colors.white54,
        12,
        const ['AB', '=', 'CD'],
      );
      return;
    }

    // 일직선 A–B–C 또는 선분 A–M–B(중점·주어진 비)
    final y = size.height * 0.52;
    final a = Offset(size.width * 0.12, y);
    final b = Offset(size.width * 0.46, y);
    final c = Offset(size.width * 0.86, y);
    canvas.drawLine(a, c, paint..strokeWidth = 2.4);
    for (final p in [a, b, c]) {
      canvas.drawCircle(p, 4.5, Paint()..color = Colors.lightGreenAccent);
    }
    _text(canvas, 'A', a + const Offset(-10, 14), Colors.amberAccent);
    _text(
      canvas,
      isMidpoint || isInternalRatio ? 'M' : 'B',
      b + const Offset(-6, 14),
      Colors.lightGreenAccent,
    );
    _text(
      canvas,
      isMidpoint || isInternalRatio ? 'B' : 'C',
      c + const Offset(2, 14),
      Colors.lightBlueAccent,
    );

    final abLen = lens.isNotEmpty ? lens[0] : 'AB';
    final bcLen = lens.length > 1 ? lens[1] : 'BC';
    final acLen = lens.length > 2 ? lens[2] : null;

    // AB, BC 길이는 선분 위쪽
    _drawSegmentLengthLabel(
      canvas,
      a,
      b,
      abLen,
      Colors.amberAccent,
      above: true,
    );
    _drawSegmentLengthLabel(
      canvas,
      b,
      c,
      bcLen,
      Colors.lightBlueAccent,
      above: true,
    );
    // AC 전체 길이는 아래쪽 (겹침 방지)
    if (acLen != null) {
      _drawSegmentLengthLabel(
        canvas,
        a,
        c,
        isMidpoint || isInternalRatio ? 'AB=$acLen' : 'AC=$acLen',
        Colors.white70,
        above: false,
        dist: 28,
      );
    }
    if (isMidpoint) {
      final tickPaint = Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.2;
      final leftTickX = (a.dx + b.dx) / 2;
      final rightTickX = (b.dx + c.dx) / 2;
      for (final x in [leftTickX, rightTickX]) {
        canvas.drawLine(Offset(x - 3, y - 7), Offset(x + 3, y + 7), tickPaint);
      }
      _drawSegmentPhrase(
        canvas,
        Offset(size.width * 0.36, size.height * 0.86),
        Colors.white54,
        12,
        const ['AM', '=', 'MB'],
      );
    } else if (isRatio || isInternalRatio) {
      final m = extras.labels.length > 1 ? extras.labels[1] : '?';
      final n = extras.labels.length > 2 ? extras.labels[2] : '?';
      _drawSegmentPhrase(
        canvas,
        Offset(size.width * 0.32, size.height * 0.86),
        Colors.white54,
        12,
        isInternalRatio
            ? ['AM', ':', 'MB', '=', m, ':', n]
            : ['AB', ':', 'BC', '=', m, ':', n],
      );
    }
  }

  /// 선분 중점 위/아래에 길이 라벨
  void _drawSegmentLengthLabel(
    Canvas canvas,
    Offset p1,
    Offset p2,
    String label,
    Color color, {
    required bool above,
    double dist = 18,
  }) {
    final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
    final dy = above ? -dist : dist;
    // 대략 중앙 정렬 (글자 수에 비례한 보정)
    final dx = -label.length * 3.2;
    _text(
      canvas,
      label,
      Offset(mid.dx + dx, mid.dy + dy - 6),
      color,
      fontSize: 12,
    );
    // 짧은 보조 틱 (길이 표시 느낌)
    final tickPaint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1.2;
    final tickY = mid.dy + (above ? -6 : 6);
    canvas.drawLine(Offset(p1.dx, tickY), Offset(p2.dx, tickY), tickPaint);
  }

  /// 수직선 내분점 (표시용 — 터치 UI는 NumberLineDivisionTouchPanel)
  /// markedSides: [a, b, m, n, p, lineMin, lineMax]
  void _drawNumberLineInternalDivision(Canvas canvas, Size size, Paint paint) {
    int parse(int i, int fallback) {
      if (i >= extras.markedSides.length) return fallback;
      return int.tryParse(extras.markedSides[i].trim()) ?? fallback;
    }

    final a = parse(0, 0);
    final b = parse(1, 6);
    final m = parse(2, 1);
    final n = parse(3, 1);
    final p = parse(4, 3);
    final lineMin = parse(5, math.min(a, b) - 1);
    final lineMax = parse(6, math.max(a, b) + 1);
    final left = size.width * 0.08;
    final right = size.width * 0.92;
    final y = size.height * 0.5;
    final span = math.max(1, lineMax - lineMin).toDouble();
    double xOf(int v) => left + (right - left) * ((v - lineMin) / span);

    canvas.drawLine(
      Offset(left, y),
      Offset(right, y),
      paint
        ..color = Colors.white.withValues(alpha: 0.9)
        ..strokeWidth = 2.2,
    );
    for (var v = lineMin; v <= lineMax; v++) {
      final x = xOf(v);
      canvas.drawLine(
        Offset(x, y - 6),
        Offset(x, y + 6),
        Paint()
          ..color = Colors.white54
          ..strokeWidth = 1.2,
      );
      _text(canvas, '$v', Offset(x - 5, y + 10), Colors.white54, fontSize: 10);
    }
    void endPoint(int v, String label, Color c) {
      final x = xOf(v);
      canvas.drawCircle(Offset(x, y), 8, Paint()..color = c);
      _text(canvas, label, Offset(x - 5, y - 26), c, fontSize: 13);
    }

    endPoint(a, 'A', Colors.lightBlueAccent);
    endPoint(b, 'B', Colors.orangeAccent);
    endPoint(p, 'P', Colors.greenAccent);
    final cap = extras.labels.length > 2 ? extras.labels[2] : 'AP:PB = $m:$n';
    if (cap.isNotEmpty) {
      final ratio = RegExp(
        r'^([A-Z]{2})\s*:\s*([A-Z]{2})\s*=\s*(.+)$',
      ).firstMatch(cap);
      if (ratio != null) {
        _drawSegmentPhrase(
          canvas,
          Offset(size.width * 0.5 - 52, size.height * 0.12),
          Colors.amberAccent,
          12,
          [ratio.group(1)!, ':', ratio.group(2)!, '=', ratio.group(3)!],
        );
      } else {
        _text(
          canvas,
          cap,
          Offset(size.width * 0.5 - 40, size.height * 0.12),
          Colors.amberAccent,
          fontSize: 12,
        );
      }
    }
  }

  /// 수직선 위 두 점 A, B 거리 (labels: [coordA, coordB])
  void _drawNumberLineDistance(Canvas canvas, Size size, Paint paint) {
    final nums = <int>[];
    var dir = '';
    var hideLen = false;
    for (final lab in extras.labels) {
      final n = int.tryParse(lab);
      if (n != null) {
        nums.add(n);
      } else if (lab == 'R' || lab == 'L' || lab == 'right' || lab == 'left') {
        dir = lab;
      } else if (RegExp(r'^t\d$').hasMatch(lab)) {
        hideLen = true;
      }
    }
    final aVal = nums.isNotEmpty ? nums[0] : -2;
    final bVal = nums.length > 1 ? nums[1] : null;
    final dist = bVal == null ? null : (bVal - aVal).abs();
    final low = bVal == null ? aVal : math.min(aVal, bVal);
    final high = bVal == null ? aVal : math.max(aVal, bVal);
    // 눈금 범위: 양 끝 여유 1~2
    var minV = low - 2;
    var maxV = high + 2;
    if (bVal == null) {
      minV = aVal - 5;
      maxV = aVal + 5;
    }
    // 너무 좁으면 최소 6칸, 너무 넓으면 12칸 정도 보이도록
    if (maxV - minV < 6) {
      final pad = 6 - (maxV - minV);
      minV -= pad ~/ 2;
      maxV += pad - pad ~/ 2;
    }
    if (maxV - minV > 14) {
      minV = low - 1;
      maxV = high + 1;
    }

    final left = size.width * 0.08;
    final right = size.width * 0.92;
    final y = size.height * 0.48;
    final span = (maxV - minV).clamp(1, 100);
    double xOf(int v) => left + (right - left) * ((v - minV) / span);

    // 축
    final axis = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left, y), Offset(right, y), axis);
    // 화살표
    final tip = Offset(right, y);
    final arrow = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - 10, tip.dy - 5)
      ..lineTo(tip.dx - 10, tip.dy + 5)
      ..close();
    canvas.drawPath(
      arrow,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );

    // 눈금 + 숫자
    for (var v = minV; v <= maxV; v++) {
      final x = xOf(v);
      final isMajor = v == 0 || v == aVal || v == bVal;
      canvas.drawLine(
        Offset(x, y - (isMajor ? 9 : 6)),
        Offset(x, y + (isMajor ? 9 : 6)),
        Paint()
          ..color = Colors.white.withValues(alpha: isMajor ? 0.95 : 0.55)
          ..strokeWidth = isMajor ? 2 : 1.2,
      );
      _text(
        canvas,
        '$v',
        Offset(x - 6, y + 12),
        Colors.white.withValues(alpha: 0.75),
        fontSize: 11,
      );
    }

    final xA = xOf(aVal);
    void drawPoint(double x, String name, Color color) {
      canvas.drawCircle(Offset(x, y), 7, Paint()..color = color);
      canvas.drawCircle(
        Offset(x, y),
        7,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      _text(canvas, name, Offset(x - 5, y - 28), color, fontSize: 14);
    }

    if (bVal != null) {
      final xB = xOf(bVal);
      final xL = math.min(xA, xB);
      final xR = math.max(xA, xB);
      final highlightY = y - 22;
      final hi = Paint()
        ..color = const Color(0xFF4FC3F7).withValues(alpha: 0.85)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(xL, highlightY), Offset(xR, highlightY), hi);
      canvas.drawLine(
        Offset(xL, highlightY - 6),
        Offset(xL, highlightY + 6),
        hi,
      );
      canvas.drawLine(
        Offset(xR, highlightY - 6),
        Offset(xR, highlightY + 6),
        hi,
      );
      if (!hideLen && dist != null) {
        final midX = (xL + xR) / 2;
        _text(
          canvas,
          'AB = $dist',
          Offset(midX - 22, highlightY - 22),
          const Color(0xFF4FC3F7),
          fontSize: 13,
        );
      }
      drawPoint(xA, 'A', const Color(0xFF69F0AE));
      drawPoint(xB, 'B', const Color(0xFFFFB74D));
      final aText = aVal < 0 ? '($aVal)' : '$aVal';
      final bText = bVal < 0 ? '($bVal)' : '$bVal';
      _text(
        canvas,
        hideLen ? 'AB = |B − A|' : 'AB = |$bText − $aText| = $dist',
        Offset(size.width * 0.18, size.height * 0.78),
        Colors.white.withValues(alpha: 0.9),
        fontSize: 13,
      );
    } else {
      drawPoint(xA, 'A', const Color(0xFF69F0AE));
      final rightDir = dir == 'R' || dir == 'right';
      final leftDir = dir == 'L' || dir == 'left';
      if (rightDir || leftDir) {
        final xTip = xOf(rightDir ? aVal + 3 : aVal - 3);
        final arrowPaint = Paint()
          ..color = const Color(0xFFFFB74D)
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(xA, y - 22), Offset(xTip, y - 22), arrowPaint);
        _text(
          canvas,
          rightDir ? '오른쪽' : '왼쪽',
          Offset((xA + xTip) / 2 - 16, y - 44),
          const Color(0xFFFFB74D),
          fontSize: 12,
        );
      }
      _text(
        canvas,
        'AB = |B − A|',
        Offset(size.width * 0.18, size.height * 0.78),
        Colors.white.withValues(alpha: 0.9),
        fontSize: 13,
      );
    }
  }

  void _drawBasicAngle(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels[0] : 'acute';
    final degree = extras.labels.length > 1
        ? (double.tryParse(extras.labels[1]) ?? 45)
        : switch (mode) {
            'right' => 90.0,
            'obtuse' => 125.0,
            'straight' => 180.0,
            _ => 45.0,
          };
    final aLabel = extras.labels.length > 2 ? extras.labels[2] : 'A';
    final oLabel = extras.labels.length > 3 ? extras.labels[3] : 'B';
    final bLabel = extras.labels.length > 4 ? extras.labels[4] : 'C';
    final o = Offset(size.width * 0.43, size.height * 0.68);
    final ray = size.width * 0.34;
    final a = Offset(o.dx + ray, o.dy);
    final rad = -degree * math.pi / 180;
    final b = Offset(o.dx + ray * math.cos(rad), o.dy + ray * math.sin(rad));
    canvas.drawLine(o, a, paint);
    canvas.drawLine(o, b, paint..color = Colors.lightGreenAccent);
    _drawArrowHead(canvas, o, a, Colors.white70);
    _drawArrowHead(canvas, o, b, Colors.lightGreenAccent);
    canvas.drawCircle(o, 4, Paint()..color = Colors.amberAccent);
    if (mode == 'right') {
      const s = 12.0;
      canvas.drawPath(
        Path()
          ..moveTo(o.dx + s, o.dy)
          ..lineTo(o.dx + s, o.dy - s)
          ..lineTo(o.dx, o.dy - s),
        Paint()
          ..color = Colors.amberAccent
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    } else if (mode != 'straight') {
      _drawAngleArcBetween(
        canvas,
        o,
        a,
        b,
        radius: 25,
        color: Colors.amberAccent,
      );
    }
    _text(canvas, aLabel, a + const Offset(5, -4), Colors.white);
    _text(canvas, oLabel, o + const Offset(-15, 7), Colors.amberAccent);
    _text(canvas, bLabel, b + const Offset(-4, -18), Colors.lightGreenAccent);
    final angleLabel = extras.markedAngles.isNotEmpty
        ? extras.markedAngles.first
        : '${degree.round()}°';
    _text(
      canvas,
      angleLabel,
      Offset(o.dx + 28, o.dy - 34),
      Colors.amberAccent,
      fontSize: 11,
    );
  }

  void _drawAnglePositions(Canvas canvas, Size size, Paint paint) {
    final topL = Offset(size.width * 0.08, size.height * 0.28);
    final topR = Offset(size.width * 0.92, size.height * 0.35);
    final bottomL = Offset(size.width * 0.08, size.height * 0.74);
    final bottomR = Offset(size.width * 0.92, size.height * 0.62);
    final tTop = Offset(size.width * 0.25, size.height * 0.06);
    final tBottom = Offset(size.width * 0.70, size.height * 0.94);

    Offset intersection(Offset a, Offset b, Offset c, Offset d) {
      final r = b - a;
      final s = d - c;
      final cross = r.dx * s.dy - r.dy * s.dx;
      final ca = c - a;
      final u = (ca.dx * s.dy - ca.dy * s.dx) / cross;
      return a + r * u;
    }

    final p = intersection(topL, topR, tTop, tBottom);
    final q = intersection(bottomL, bottomR, tTop, tBottom);
    canvas.drawLine(topL, topR, paint..color = Colors.white);
    canvas.drawLine(bottomL, bottomR, paint..color = Colors.lightGreenAccent);
    canvas.drawLine(tTop, tBottom, paint..color = Colors.white70);
    _drawArrowHead(canvas, p, topR, Colors.white70);
    _drawArrowHead(canvas, q, bottomR, Colors.lightGreenAccent);
    _text(canvas, 'l', topR + const Offset(-4, -18), Colors.white);
    _text(
      canvas,
      'm',
      bottomR + const Offset(-4, -18),
      Colors.lightGreenAccent,
    );
    _text(canvas, 't', tTop + const Offset(-14, 0), Colors.white70);
    final type = extras.labels.contains('alternate')
        ? 'alternate'
        : extras.labels.contains('consecutive')
        ? 'consecutive'
        : 'corresponding';
    final firstLabel = extras.markedAngles.isNotEmpty
        ? extras.markedAngles[0]
        : 'α';
    final secondLabel = extras.markedAngles.length > 1
        ? extras.markedAngles[1]
        : 'β';
    switch (type) {
      case 'alternate':
        _drawHighlightedParallelAngle(canvas, p, q, topL, firstLabel);
        _drawHighlightedParallelAngle(canvas, q, tTop, bottomR, secondLabel);
      case 'consecutive':
        _drawHighlightedParallelAngle(canvas, p, q, topL, firstLabel);
        _drawHighlightedParallelAngle(canvas, q, tTop, bottomL, secondLabel);
      default:
        _drawHighlightedParallelAngle(canvas, p, tTop, topR, firstLabel);
        _drawHighlightedParallelAngle(canvas, q, tTop, bottomR, secondLabel);
    }
  }

  void _drawVerticalAngles(Canvas canvas, Size size, Paint paint) {
    // 두 직선 l, m이 O에서 교차 — 맞꼭지 쌍에 문제 각 식 표시
    final o = Offset(size.width * 0.50, size.height * 0.52);
    final degRaw = _parseMarkedDeg(extras.markedSides, fallback: 50);
    // 한 직선을 가로에 가깝게, 다른 직선은 교각 deg 만큼 기울여 의미 있는 배치
    final a1 = -0.18; // l 방향 (라디안)
    final a2 = a1 + degRaw * math.pi / 180.0; // m 방향
    final half = math.min(size.width, size.height) * 0.42;

    Offset ray(double ang, double t) =>
        Offset(o.dx + math.cos(ang) * t, o.dy + math.sin(ang) * t);

    // 직선 l, m (양방향 연장)
    final lPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(ray(a1, -half), ray(a1, half), lPaint);
    canvas.drawLine(ray(a2, -half), ray(a2, half), lPaint);

    // 교점 P
    canvas.drawCircle(o, 3.5, Paint()..color = Colors.lightBlueAccent);

    final labL = extras.labels.isNotEmpty ? extras.labels[0] : 'l';
    final labM = extras.labels.length > 1 ? extras.labels[1] : 'm';
    final labO = extras.labels.length > 2 ? extras.labels[2] : 'P';
    _text(
      canvas,
      labL,
      ray(a1, half * 0.92) + const Offset(4, -10),
      Colors.white70,
    );
    _text(
      canvas,
      labM,
      ray(a2, half * 0.92) + const Offset(4, -10),
      Colors.white70,
    );
    _text(
      canvas,
      labO,
      o + const Offset(6, 10),
      Colors.lightBlueAccent,
      fontSize: 11,
    );

    // 맞꼭지각 쌍: (a1→a2) 구역과 반대 (a1+π → a2+π)
    final e1 = extras.markedAngles.isNotEmpty ? extras.markedAngles[0] : 'α';
    final e2 = extras.markedAngles.length > 1 ? extras.markedAngles[1] : 'γ';

    final t1 = ray(a1, 48);
    final t2 = ray(a2, 48);
    final t1opp = ray(a1 + math.pi, 48);
    final t2opp = ray(a2 + math.pi, 48);

    // 표시된 맞꼭지 쌍 (같은 색 호)
    _drawAngleArcBetween(
      canvas,
      o,
      t1,
      t2,
      radius: 26,
      color: Colors.amberAccent,
    );
    _drawAngleArcBetween(
      canvas,
      o,
      t1opp,
      t2opp,
      radius: 26,
      color: Colors.amberAccent,
    );
    final pos1 = _angleLabelOffset(o, t1, t2, 40);
    final pos2 = _angleLabelOffset(o, t1opp, t2opp, 40);
    _text(
      canvas,
      e1,
      pos1 + const Offset(-18, -8),
      Colors.amberAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      e2,
      pos2 + const Offset(-18, -8),
      Colors.amberAccent,
      fontSize: 11,
    );

    // 다른 맞꼭지 쌍(연한 표시) — 같은 크기임을 암시
    final t1b = ray(a1, 40);
    final t2b = ray(a2 + math.pi, 40);
    final t1bOpp = ray(a1 + math.pi, 40);
    final t2bOpp = ray(a2, 40);
    _drawAngleArcBetween(
      canvas,
      o,
      t1b,
      t2b,
      radius: 18,
      color: Colors.white38,
    );
    _drawAngleArcBetween(
      canvas,
      o,
      t1bOpp,
      t2bOpp,
      radius: 18,
      color: Colors.white38,
    );
  }

  double _parseMarkedDeg(List<String> sides, {double fallback = 50}) {
    for (final s in sides) {
      if (s.startsWith('deg=')) {
        return double.tryParse(s.substring(4)) ?? fallback;
      }
    }
    return fallback;
  }

  void _drawPointLinePlane(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'elements';
    final symbol = extras.labels.length > 1 ? extras.labels[1] : null;
    final stroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawPoint(Offset center, String label, {bool caption = false}) {
      canvas.drawCircle(center, 5.5, Paint()..color = Colors.amberAccent);
      _text(canvas, label, center + const Offset(9, -18), Colors.amberAccent);
      if (caption) {
        _text(
          canvas,
          '위치 · 크기 없음',
          center + const Offset(-42, 22),
          Colors.white70,
          fontSize: 11,
        );
      }
    }

    void drawLine(
      double leftX,
      double rightX,
      double y,
      String label, {
      bool caption = false,
    }) {
      final left = Offset(leftX, y);
      final right = Offset(rightX, y);
      canvas.drawLine(left, right, stroke);
      _drawArrowHead(
        canvas,
        Offset((leftX + rightX) / 2, y),
        left,
        Colors.white70,
      );
      _drawArrowHead(
        canvas,
        Offset((leftX + rightX) / 2, y),
        right,
        Colors.white70,
      );
      _text(
        canvas,
        label,
        right + const Offset(5, -19),
        Colors.lightGreenAccent,
      );
      if (caption) {
        _text(
          canvas,
          '길이 · 폭/두께 없음',
          Offset(leftX + 4, y + 18),
          Colors.white70,
          fontSize: 11,
        );
      }
    }

    void drawPlane(Rect rect, String label, {bool caption = false}) {
      final dx = rect.width * 0.20;
      final plane = Path()
        ..moveTo(rect.left, rect.bottom)
        ..lineTo(rect.left + dx, rect.top)
        ..lineTo(rect.right, rect.top)
        ..lineTo(rect.right - dx, rect.bottom)
        ..close();
      canvas.drawPath(
        plane,
        Paint()..color = Colors.lightBlueAccent.withValues(alpha: 0.16),
      );
      canvas.drawPath(plane, stroke);
      _text(
        canvas,
        label,
        Offset(rect.center.dx - 5, rect.center.dy - 17),
        Colors.lightBlueAccent,
      );
      if (caption) {
        _text(
          canvas,
          '가로·세로 · 두께 없음',
          Offset(rect.left + 2, rect.bottom + 14),
          Colors.white70,
          fontSize: 11,
        );
      }
    }

    switch (mode) {
      case 'point':
        drawPoint(
          Offset(size.width * 0.50, size.height * 0.48),
          symbol ?? 'A',
          caption: true,
        );
      case 'line':
        drawLine(
          size.width * 0.14,
          size.width * 0.86,
          size.height * 0.48,
          symbol ?? 'l',
          caption: true,
        );
      case 'plane':
        drawPlane(
          Rect.fromLTRB(
            size.width * 0.18,
            size.height * 0.28,
            size.width * 0.84,
            size.height * 0.66,
          ),
          symbol ?? 'P',
          caption: true,
        );
      default:
        drawPoint(
          Offset(size.width * 0.15, size.height * 0.25),
          'A',
          caption: true,
        );
        drawLine(
          size.width * 0.08,
          size.width * 0.42,
          size.height * 0.66,
          'l',
          caption: true,
        );
        drawPlane(
          Rect.fromLTRB(
            size.width * 0.54,
            size.height * 0.27,
            size.width * 0.93,
            size.height * 0.65,
          ),
          'P',
          caption: true,
        );
    }
  }

  void _drawLinePlaneIntersection(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'intersect';
    Offset pt(double x, double y) => Offset(size.width * x, size.height * y);
    final a = pt(0.36, 0.38);
    final b = pt(0.86, 0.38);
    final c = pt(0.66, 0.72);
    final d = pt(0.16, 0.72);
    final plane = Path()
      ..moveTo(d.dx, d.dy)
      ..lineTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();
    canvas.drawPath(
      plane,
      Paint()..color = Colors.lightBlueAccent.withValues(alpha: 0.14),
    );
    canvas.drawPath(plane, paint..color = Colors.white70);
    _text(
      canvas,
      'α',
      Offset(size.width * 0.78, size.height * 0.43),
      Colors.lightBlueAccent,
    );
    void planeCorners() {
      _labeledDot(
        canvas,
        a,
        'A',
        Colors.white70,
        offset: const Offset(-16, -14),
      );
      _labeledDot(canvas, b, 'B', Colors.white70, offset: const Offset(6, -14));
      _labeledDot(canvas, c, 'C', Colors.white70, offset: const Offset(6, 4));
      _labeledDot(canvas, d, 'D', Colors.white70, offset: const Offset(-16, 4));
    }

    switch (mode) {
      case 'included':
        final m = pt(0.32, 0.58);
        final n = pt(0.64, 0.50);
        canvas.drawLine(m, n, paint..color = Colors.amberAccent);
        _drawArrowHead(canvas, n, m, Colors.amberAccent);
        _drawArrowHead(canvas, m, n, Colors.amberAccent);
        planeCorners();
        _labeledDot(
          canvas,
          m,
          'M',
          Colors.amberAccent,
          offset: const Offset(-16, 6),
        );
        _labeledDot(
          canvas,
          n,
          'N',
          Colors.amberAccent,
          offset: const Offset(7, 4),
        );
        _text(canvas, 'l', n + const Offset(16, -14), Colors.amberAccent);
      case 'parallel':
        final q = pt(0.30, 0.20);
        final r = pt(0.70, 0.20);
        canvas.drawLine(q, r, paint..color = Colors.amberAccent);
        _drawArrowHead(canvas, r, q, Colors.amberAccent);
        _drawArrowHead(canvas, q, r, Colors.amberAccent);
        canvas.drawLine(
          pt(0.31, 0.54),
          pt(0.68, 0.54),
          Paint()
            ..color = Colors.white38
            ..strokeWidth = 1.4,
        );
        planeCorners();
        _labeledDot(
          canvas,
          q,
          'Q',
          Colors.amberAccent,
          offset: const Offset(-16, -12),
        );
        _labeledDot(
          canvas,
          r,
          'R',
          Colors.amberAccent,
          offset: const Offset(6, -12),
        );
        _text(canvas, 'l', r + const Offset(16, -12), Colors.amberAccent);
      case 'perpendicular':
        final h = pt(0.51, 0.54);
        final top = Offset(h.dx, size.height * 0.14);
        final bot = Offset(h.dx, size.height * 0.86);
        final q = Offset(h.dx, size.height * 0.24);
        final r = Offset(h.dx, size.height * 0.78);
        canvas.drawLine(top, bot, paint..color = Colors.amberAccent);
        final s = size.width * 0.035;
        canvas.drawPath(
          Path()
            ..moveTo(h.dx, h.dy)
            ..lineTo(h.dx + s, h.dy - s * 0.35)
            ..lineTo(h.dx + s, h.dy - s * 1.25),
          Paint()
            ..color = Colors.white
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke,
        );
        planeCorners();
        _labeledDot(
          canvas,
          q,
          'Q',
          Colors.amberAccent,
          offset: const Offset(8, -12),
        );
        _labeledDot(
          canvas,
          h,
          'H',
          Colors.lightGreenAccent,
          offset: const Offset(9, 4),
          radius: 5,
        );
        _labeledDot(
          canvas,
          r,
          'R',
          Colors.amberAccent,
          offset: const Offset(8, 4),
        );
        _text(canvas, 'l', top + const Offset(8, -2), Colors.amberAccent);
      default:
        final start = pt(0.34, 0.16);
        final p = pt(0.52, 0.54);
        final end = pt(0.72, 0.86);
        final q = Offset.lerp(start, p, 0.38)!;
        final r = Offset.lerp(p, end, 0.72)!;
        canvas.drawLine(start, end, paint..color = Colors.amberAccent);
        planeCorners();
        _labeledDot(
          canvas,
          q,
          'Q',
          Colors.amberAccent,
          offset: const Offset(-16, -12),
        );
        _labeledDot(
          canvas,
          p,
          'P',
          Colors.lightGreenAccent,
          offset: const Offset(8, -18),
          radius: 5.5,
        );
        _labeledDot(
          canvas,
          r,
          'R',
          Colors.amberAccent,
          offset: const Offset(8, 4),
        );
        _text(canvas, 'l', start + const Offset(-14, -6), Colors.amberAccent);
    }
  }

  void _labeledDot(
    Canvas canvas,
    Offset p,
    String name,
    Color color, {
    Offset offset = const Offset(7, -12),
    double radius = 3.6,
  }) {
    canvas.drawCircle(p, radius, Paint()..color = color);
    _text(canvas, name, p + offset, color);
  }

  void _drawBasicConstruction(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'tools';
    final stroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (mode == 'segmentCopy') {
      final a = Offset(size.width * 0.18, size.height * 0.28);
      final b = Offset(size.width * 0.58, size.height * 0.28);
      final p = Offset(size.width * 0.18, size.height * 0.72);
      final q = Offset(size.width * 0.58, size.height * 0.72);
      final rayEnd = Offset(size.width * 0.88, size.height * 0.72);
      canvas.drawLine(a, b, stroke);
      canvas.drawLine(p, rayEnd, stroke);
      _drawArrowHead(canvas, p, rayEnd, Colors.white70);
      for (final point in [a, b, p, q]) {
        canvas.drawCircle(point, 4, Paint()..color = Colors.amberAccent);
      }
      canvas.drawArc(
        Rect.fromCircle(center: p, radius: q.dx - p.dx),
        -0.35,
        0.7,
        false,
        Paint()
          ..color = Colors.lightGreenAccent
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
      final tick = Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = 2.4;
      canvas.drawLine(
        Offset((a.dx + b.dx) / 2, a.dy - 7),
        Offset((a.dx + b.dx) / 2, a.dy + 7),
        tick,
      );
      canvas.drawLine(
        Offset((p.dx + q.dx) / 2, p.dy - 7),
        Offset((p.dx + q.dx) / 2, p.dy + 7),
        tick,
      );
      _text(canvas, 'A', a + const Offset(-12, -18), Colors.white);
      _text(canvas, 'B', b + const Offset(7, -18), Colors.white);
      _text(canvas, 'P', p + const Offset(-12, 8), Colors.white);
      _text(canvas, 'Q', q + const Offset(7, 8), Colors.lightGreenAccent);
      return;
    }

    if (mode == 'angleCopy') {
      final o1 = Offset(size.width * 0.24, size.height * 0.72);
      final o2 = Offset(size.width * 0.63, size.height * 0.72);
      final r = size.width * 0.25;
      final a1 = Offset(o1.dx + r, o1.dy);
      final b1 = Offset(o1.dx + r * 0.62, o1.dy - r * 0.78);
      final a2 = Offset(o2.dx + r, o2.dy);
      final b2 = Offset(o2.dx + r * 0.62, o2.dy - r * 0.78);
      canvas.drawLine(o1, a1, stroke);
      canvas.drawLine(o1, b1, stroke);
      canvas.drawLine(o2, a2, stroke..color = Colors.lightGreenAccent);
      canvas.drawLine(o2, b2, stroke);
      _drawAngleArcBetween(
        canvas,
        o1,
        a1,
        b1,
        radius: 28,
        color: Colors.amberAccent,
      );
      _drawAngleArcBetween(
        canvas,
        o2,
        a2,
        b2,
        radius: 28,
        color: Colors.amberAccent,
      );
      canvas.drawLine(
        a1,
        b1,
        Paint()
          ..color = Colors.white38
          ..strokeWidth = 1.3,
      );
      canvas.drawLine(
        a2,
        b2,
        Paint()
          ..color = Colors.white38
          ..strokeWidth = 1.3,
      );
      _text(canvas, 'A', o1 + const Offset(-14, 7), Colors.amberAccent);
      _text(canvas, 'P', o2 + const Offset(-14, 7), Colors.lightGreenAccent);
      _text(
        canvas,
        '같은 원호·같은 현',
        Offset(size.width * 0.30, size.height * 0.90),
        Colors.white70,
        fontSize: 11,
      );
      return;
    }

    if (mode == 'parallelCopy') {
      final y1 = size.height * 0.70;
      final y2 = size.height * 0.32;
      final left = size.width * 0.10;
      final right = size.width * 0.90;
      final p = Offset(size.width * 0.58, y2);
      final q = Offset(size.width * 0.36, y1);
      canvas.drawLine(
        Offset(left, y1),
        Offset(right, y1),
        stroke..color = Colors.white,
      );
      canvas.drawLine(
        Offset(left, y2),
        Offset(right, y2),
        stroke..color = Colors.lightGreenAccent,
      );
      canvas.drawLine(
        Offset(size.width * 0.20, size.height * 0.90),
        Offset(size.width * 0.72, size.height * 0.10),
        stroke..color = Colors.amberAccent,
      );
      _drawAngleArcBetween(
        canvas,
        q,
        p,
        Offset(right, y1),
        radius: 22,
        color: Colors.amberAccent,
      );
      _drawAngleArcBetween(
        canvas,
        p,
        Offset(size.width * 0.72, size.height * 0.10),
        Offset(right, y2),
        radius: 22,
        color: Colors.amberAccent,
      );
      canvas.drawCircle(p, 4.5, Paint()..color = Colors.lightBlueAccent);
      _text(canvas, 'P', p + const Offset(8, -16), Colors.lightBlueAccent);
      _text(canvas, 'l', Offset(right + 4, y1 - 10), Colors.white);
      _text(canvas, 'm', Offset(right + 4, y2 - 10), Colors.lightGreenAccent);
      return;
    }

    final a = Offset(size.width * 0.16, size.height * 0.64);
    final b = Offset(size.width * 0.62, size.height * 0.64);
    canvas.drawLine(a, b, stroke);
    canvas.drawCircle(a, 4, Paint()..color = Colors.amberAccent);
    canvas.drawCircle(b, 4, Paint()..color = Colors.amberAccent);
    canvas.drawLine(
      Offset(size.width * 0.62, size.height * 0.22),
      Offset(size.width * 0.78, size.height * 0.70),
      Paint()
        ..color = Colors.lightGreenAccent
        ..strokeWidth = 2.4,
    );
    canvas.drawLine(
      Offset(size.width * 0.90, size.height * 0.22),
      Offset(size.width * 0.78, size.height * 0.70),
      Paint()
        ..color = Colors.lightGreenAccent
        ..strokeWidth = 2.4,
    );
    canvas.drawArc(
      Rect.fromCircle(center: a, radius: size.width * 0.26),
      -0.55,
      1.1,
      false,
      Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    _text(
      canvas,
      '눈금 없는 자',
      Offset(size.width * 0.18, size.height * 0.76),
      Colors.white70,
      fontSize: 11,
    );
    _text(
      canvas,
      '컴퍼스',
      Offset(size.width * 0.69, size.height * 0.78),
      Colors.lightGreenAccent,
      fontSize: 11,
    );
  }

  /// 삼각형 작도 도형 (opposite / sss / sas / asa). paint() switch에서 호출.
  void _drawTriangleConstruction(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'opposite';
    final w = size.width;
    final h = size.height;
    final a = Offset(w * 0.50, h * 0.18);
    final b = Offset(w * 0.20, h * 0.78);
    final c = Offset(w * 0.80, h * 0.78);
    final edge = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final guide = Paint()
      ..color = Colors.lightBlueAccent.withValues(alpha: 0.62)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    void drawVertices() {
      for (final point in [a, b, c]) {
        canvas.drawCircle(point, 4, Paint()..color = Colors.white);
      }
      _text(canvas, 'A', a + const Offset(-6, -22), Colors.amberAccent);
      _text(canvas, 'B', b + const Offset(-18, 8), Colors.lightBlueAccent);
      _text(canvas, 'C', c + const Offset(8, 8), Colors.lightGreenAccent);
    }

    if (mode == 'opposite') {
      canvas
        ..drawLine(a, b, edge)
        ..drawLine(a, c, edge)
        ..drawLine(
          b,
          c,
          Paint()
            ..color = Colors.amberAccent
            ..strokeWidth = 4,
        );
      drawVertices();
      _drawAngleArcBetween(
        canvas,
        a,
        b,
        c,
        radius: 24,
        color: Colors.amberAccent,
      );
      _text(
        canvas,
        '∠A의 대변 = BC',
        Offset(w * 0.34, h * 0.87),
        Colors.amberAccent,
        fontSize: 11,
      );
      return;
    }

    if (mode == 'sss' || mode == 'sssImpossible') {
      final raw = extras.markedSides;
      final ab = raw.isNotEmpty ? double.tryParse(raw[0]) ?? 5 : 5.0;
      final ac = raw.length > 1 ? double.tryParse(raw[1]) ?? 6 : 6.0;
      final bc = raw.length > 2 ? double.tryParse(raw[2]) ?? 8 : 8.0;
      final scale = (c.dx - b.dx) / bc;
      final radiusB = ab * scale;
      final radiusC = ac * scale;
      canvas
        ..drawLine(b, c, edge)
        ..drawCircle(b, radiusB, guide)
        ..drawCircle(
          c,
          radiusC,
          Paint()
            ..color = Colors.lightGreenAccent.withValues(alpha: 0.62)
            ..strokeWidth = 1.6
            ..style = PaintingStyle.stroke,
        );
      canvas.drawCircle(b, 4, Paint()..color = Colors.white);
      canvas.drawCircle(c, 4, Paint()..color = Colors.white);
      _text(canvas, 'B', b + const Offset(-18, 8), Colors.lightBlueAccent);
      _text(canvas, 'C', c + const Offset(8, 8), Colors.lightGreenAccent);
      _text(
        canvas,
        '${bc.toStringAsFixed(bc % 1 == 0 ? 0 : 1)} cm',
        Offset(w * 0.44, h * 0.81),
        Colors.white70,
        fontSize: 11,
      );

      final x = (ab * ab + bc * bc - ac * ac) / (2 * bc);
      final ySquared = ab * ab - x * x;
      if (mode == 'sss' && ySquared > 0) {
        final vertex = Offset(
          b.dx + x * scale,
          b.dy - math.sqrt(ySquared) * scale,
        );
        canvas
          ..drawLine(vertex, b, edge)
          ..drawLine(vertex, c, edge)
          ..drawCircle(vertex, 4, Paint()..color = Colors.amberAccent);
        _text(canvas, 'A', vertex + const Offset(-6, -22), Colors.amberAccent);
        _text(
          canvas,
          '${ab.toStringAsFixed(ab % 1 == 0 ? 0 : 1)} cm',
          Offset((vertex.dx + b.dx) / 2 - 34, (vertex.dy + b.dy) / 2 - 10),
          Colors.lightBlueAccent,
          fontSize: 11,
        );
        _text(
          canvas,
          '${ac.toStringAsFixed(ac % 1 == 0 ? 0 : 1)} cm',
          Offset((vertex.dx + c.dx) / 2 + 5, (vertex.dy + c.dy) / 2 - 10),
          Colors.lightGreenAccent,
          fontSize: 11,
        );
        _text(
          canvas,
          '두 원호의 교점 → A',
          Offset(w * 0.35, h * 0.05),
          Colors.amberAccent,
          fontSize: 11,
        );
      } else {
        _text(
          canvas,
          '두 원호가 만나지 않음',
          Offset(w * 0.32, h * 0.12),
          Colors.redAccent,
          fontSize: 11,
        );
        _text(
          canvas,
          '가장 긴 변 ≥ 나머지 두 변의 합',
          Offset(w * 0.23, h * 0.90),
          Colors.redAccent,
          fontSize: 11,
        );
      }
      return;
    }

    canvas
      ..drawLine(b, c, edge)
      ..drawLine(a, b, edge)
      ..drawLine(a, c, edge);
    drawVertices();
    if (mode == 'sas') {
      _drawAngleArcBetween(
        canvas,
        b,
        c,
        a,
        radius: 28,
        color: Colors.amberAccent,
      );
      _text(
        canvas,
        '60°',
        b + Offset(w * 0.08, -h * 0.10),
        Colors.amberAccent,
        fontSize: 11,
      );
      _text(
        canvas,
        '5 cm',
        Offset(w * 0.31, h * 0.47),
        Colors.lightBlueAccent,
        fontSize: 11,
      );
      _text(
        canvas,
        '7 cm',
        Offset(w * 0.46, h * 0.81),
        Colors.lightGreenAccent,
        fontSize: 11,
      );
      _text(
        canvas,
        '두 변 사이의 각',
        Offset(w * 0.36, h * 0.05),
        Colors.amberAccent,
        fontSize: 11,
      );
      return;
    }

    _drawAngleArcBetween(
      canvas,
      b,
      c,
      a,
      radius: 28,
      color: Colors.lightBlueAccent,
    );
    _drawAngleArcBetween(
      canvas,
      c,
      a,
      b,
      radius: 28,
      color: Colors.lightGreenAccent,
    );
    _text(
      canvas,
      '50°',
      b + Offset(w * 0.08, -h * 0.10),
      Colors.lightBlueAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '60°',
      c + Offset(-w * 0.14, -h * 0.10),
      Colors.lightGreenAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '7 cm',
      Offset(w * 0.46, h * 0.81),
      Colors.white70,
      fontSize: 11,
    );
    _text(
      canvas,
      '양 끝에서 그은 두 반직선의 교점 → A',
      Offset(w * 0.20, h * 0.05),
      Colors.amberAccent,
      fontSize: 11,
    );
  }

  void _drawBisectorConstruction(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty
        ? extras.labels.first
        : 'perpendicularBisector';
    final stroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (mode == 'angleBisector') {
      final o = Offset(size.width * 0.28, size.height * 0.72);
      final a = Offset(size.width * 0.62, size.height * 0.72);
      final b = Offset(size.width * 0.28, size.height * 0.38);
      final p = Offset(size.width * 0.47, size.height * 0.53);
      canvas.drawLine(o, a, stroke);
      canvas.drawLine(o, b, stroke);
      canvas.drawLine(
        o,
        p,
        Paint()
          ..color = Colors.amberAccent
          ..strokeWidth = 2.8,
      );
      final radius = (p - a).distance;
      canvas.drawCircle(
        a,
        radius,
        Paint()
          ..color = Colors.lightBlueAccent.withValues(alpha: 0.55)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(
        b,
        radius,
        Paint()
          ..color = Colors.lightGreenAccent.withValues(alpha: 0.55)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
      _drawAngleArcBetween(
        canvas,
        o,
        a,
        p,
        radius: 27,
        color: Colors.amberAccent,
      );
      _drawAngleArcBetween(
        canvas,
        o,
        p,
        b,
        radius: 35,
        color: Colors.amberAccent,
      );
      for (final point in [o, a, b, p]) {
        canvas.drawCircle(point, 4, Paint()..color = Colors.white);
      }
      _text(canvas, 'B', o + const Offset(-16, 8), Colors.white);
      _text(canvas, 'A', a + const Offset(7, 4), Colors.lightBlueAccent);
      _text(canvas, 'C', b + const Offset(-15, -10), Colors.lightGreenAccent);
      _text(canvas, 'P', p + const Offset(8, -12), Colors.amberAccent);
      return;
    }

    final a = Offset(size.width * 0.32, size.height * 0.52);
    final b = Offset(size.width * 0.68, size.height * 0.52);
    final p = Offset(size.width * 0.50, size.height * 0.18);
    final q = Offset(size.width * 0.50, size.height * 0.86);
    final m = Offset(size.width * 0.50, size.height * 0.52);
    final radius = (p - a).distance;
    canvas.drawLine(a, b, stroke);
    canvas.drawCircle(
      a,
      radius,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.50)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      b,
      radius,
      Paint()
        ..color = Colors.lightGreenAccent.withValues(alpha: 0.50)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      p,
      q,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.8,
    );
    const s = 9.0;
    canvas.drawPath(
      Path()
        ..moveTo(m.dx, m.dy)
        ..lineTo(m.dx + s, m.dy)
        ..lineTo(m.dx + s, m.dy - s)
        ..lineTo(m.dx, m.dy - s),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    for (final point in [a, b, p, q, m]) {
      canvas.drawCircle(point, 4, Paint()..color = Colors.white);
    }
    final tick = Paint()
      ..color = Colors.lightGreenAccent
      ..strokeWidth = 2.4;
    canvas.drawLine(
      Offset((a.dx + m.dx) / 2, a.dy - 7),
      Offset((a.dx + m.dx) / 2, a.dy + 7),
      tick,
    );
    canvas.drawLine(
      Offset((m.dx + b.dx) / 2, b.dy - 7),
      Offset((m.dx + b.dx) / 2, b.dy + 7),
      tick,
    );
    _text(canvas, 'A', a + const Offset(-14, 8), Colors.lightBlueAccent);
    _text(canvas, 'B', b + const Offset(7, 8), Colors.lightGreenAccent);
    _text(canvas, 'P', p + const Offset(7, -8), Colors.white);
    _text(canvas, 'Q', q + const Offset(7, -8), Colors.white);
    _text(canvas, 'M', m + const Offset(7, 6), Colors.amberAccent);
  }

  void _drawSpatialLineRelations(Canvas canvas, Size size, Paint paint) {
    final y = size.height * 0.34;
    final p1 = Offset(size.width * 0.16, y);
    final p2 = Offset(size.width * 0.48, y);
    final p3 = Offset(size.width * 0.84, y);
    canvas.drawLine(p1, p3, paint);
    _text(canvas, 'l', p3 + const Offset(4, -8), Colors.white);
    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.68),
      Offset(size.width * 0.82, size.height * 0.68),
      paint..color = Colors.lightGreenAccent,
    );
    _text(
      canvas,
      '평행',
      Offset(size.width * 0.42, size.height * 0.72),
      Colors.lightGreenAccent,
    );
    canvas.drawLine(
      Offset(size.width * 0.58, size.height * 0.12),
      Offset(size.width * 0.33, size.height * 0.84),
      paint..color = Colors.amberAccent,
    );
    canvas.drawCircle(p2, 4, Paint()..color = Colors.lightBlueAccent);
    _text(canvas, '한 점에서 만남', p2 + const Offset(8, 8), Colors.lightBlueAccent);
    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.18),
      Offset(size.width * 0.9, size.height * 0.78),
      paint..color = Colors.white70,
    );
    _text(
      canvas,
      '꼬인 위치',
      Offset(size.width * 0.68, size.height * 0.05),
      Colors.white70,
    );
  }

  /// 직육면체 ABCD-EFGH (아래 ABCD, 위 EFGH)
  void _drawRectangularPrism(Canvas canvas, Size size, Paint paint) {
    final w = size.width;
    final h = size.height;
    // 여백을 두고 그려 라벨이 잘리지 않게 함
    final a = Offset(w * 0.28, h * 0.78);
    final b = Offset(w * 0.62, h * 0.78);
    final d = Offset(w * 0.16, h * 0.56);
    final c = Offset(w * 0.50, h * 0.56);
    final e = Offset(w * 0.28, h * 0.42);
    final f = Offset(w * 0.62, h * 0.42);
    final hPt = Offset(w * 0.16, h * 0.20);
    final g = Offset(w * 0.50, h * 0.20);

    final facePaint = Paint()
      ..color = Colors.lightBlueAccent.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;
    canvas.drawPath(
      Path()
        ..moveTo(b.dx, b.dy)
        ..lineTo(f.dx, f.dy)
        ..lineTo(g.dx, g.dy)
        ..lineTo(c.dx, c.dy)
        ..close(),
      facePaint,
    );

    final edge = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final seg in [
      (a, b),
      (b, f),
      (f, e),
      (e, a),
      (e, hPt),
      (hPt, g),
      (g, f),
      (d, c),
      (c, g),
      (d, hPt),
      (d, a),
      (c, b),
    ]) {
      canvas.drawLine(seg.$1, seg.$2, edge);
    }

    final highlightEdge = extras.labels.contains('AE');
    final highlightRightFace =
        extras.labels.contains('BCGF') || extras.labels.contains('face:BCGF');
    final highlightTopFace =
        extras.labels.contains('EFGH') || extras.labels.contains('face:EFGH');
    final highlightBottomFace = extras.labels.contains('face:ABCD');
    final highlightFrontFace = extras.labels.contains('face:ABFE');
    if (highlightBottomFace) {
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(c.dx, c.dy)
          ..lineTo(d.dx, d.dy)
          ..close(),
        Paint()
          ..color = Colors.lightBlueAccent.withValues(alpha: 0.24)
          ..style = PaintingStyle.fill,
      );
    }
    if (highlightFrontFace) {
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(f.dx, f.dy)
          ..lineTo(e.dx, e.dy)
          ..close(),
        Paint()
          ..color = Colors.lightGreenAccent.withValues(alpha: 0.22)
          ..style = PaintingStyle.fill,
      );
    }
    final vertices = <String, Offset>{
      'A': a,
      'B': b,
      'C': c,
      'D': d,
      'E': e,
      'F': f,
      'G': g,
      'H': hPt,
    };
    final edgeNames = <String, (String, String)>{
      'AB': ('A', 'B'),
      'BC': ('B', 'C'),
      'CD': ('C', 'D'),
      'AD': ('A', 'D'),
      'EF': ('E', 'F'),
      'FG': ('F', 'G'),
      'GH': ('G', 'H'),
      'EH': ('E', 'H'),
      'AE': ('A', 'E'),
      'BF': ('B', 'F'),
      'CG': ('C', 'G'),
      'DH': ('D', 'H'),
    };
    final pairLabels = extras.labels
        .where((label) => label.startsWith('pair:'))
        .toList();
    final pairMode = pairLabels.isEmpty ? null : pairLabels.first;
    if (pairMode != null) {
      final names = pairMode.substring(5).split(',');
      for (var i = 0; i < names.length && i < 2; i++) {
        final endpoints = edgeNames[names[i]];
        if (endpoints == null) continue;
        canvas.drawLine(
          vertices[endpoints.$1]!,
          vertices[endpoints.$2]!,
          Paint()
            ..color = i == 0 ? Colors.amberAccent : Colors.lightGreenAccent
            ..strokeWidth = 3.8,
        );
      }
    }
    if (highlightEdge) {
      canvas.drawLine(
        a,
        e,
        Paint()
          ..color = Colors.amberAccent
          ..strokeWidth = 3,
      );
    }
    if (highlightRightFace) {
      canvas.drawPath(
        Path()
          ..moveTo(b.dx, b.dy)
          ..lineTo(c.dx, c.dy)
          ..lineTo(g.dx, g.dy)
          ..lineTo(f.dx, f.dy)
          ..close(),
        Paint()
          ..color = Colors.lightGreenAccent.withValues(alpha: 0.22)
          ..style = PaintingStyle.fill,
      );
    }
    if (highlightTopFace) {
      canvas.drawPath(
        Path()
          ..moveTo(e.dx, e.dy)
          ..lineTo(f.dx, f.dy)
          ..lineTo(g.dx, g.dy)
          ..lineTo(hPt.dx, hPt.dy)
          ..close(),
        Paint()
          ..color = Colors.lightGreenAccent.withValues(alpha: 0.22)
          ..style = PaintingStyle.fill,
      );
    }

    // 다항식 직육면체: 한 꼭짓점의 세 모서리. 숫자 길이는 적지 않는다.
    final markSpace = extras.labels.contains('spaceDiagonal');
    final markVolume = extras.labels.contains('boxVolume');
    if (markSpace || markVolume) {
      void edge(Offset p, Offset q, Color color) {
        canvas.drawLine(
          p,
          q,
          Paint()
            ..color = color
            ..strokeWidth = 3.4
            ..strokeCap = StrokeCap.round,
        );
      }

      edge(a, b, Colors.amberAccent);
      edge(a, d, Colors.lightGreenAccent);
      edge(a, e, Colors.lightBlueAccent);
      if (markSpace) {
        _drawDashedLine(canvas, a, g, Colors.orangeAccent, strokeWidth: 2.8);
        canvas.drawCircle(a, 3.2, Paint()..color = Colors.orangeAccent);
        canvas.drawCircle(g, 3.2, Paint()..color = Colors.orangeAccent);
        _labelAtMidpoint(
          canvas,
          a,
          g,
          'd',
          const Offset(12, 2),
          Colors.orangeAccent,
        );
      }
      _text(
        canvas,
        markSpace ? 'd = 반대쪽 꼭짓점' : '부피 = abc',
        Offset(w * 0.22, h * 0.045),
        Colors.white70,
        fontSize: 11,
      );
    }

    // 치수 라벨: markedSides = [가로, 세로, 높이]
    // (labels에 'dims'가 없어도 3개가 오면 치수로 표시 — 문제의 가로·세로·높이와 동기)
    final sides = extras.markedSides;
    final showDims = sides.length >= 3;
    if (showDims) {
      final len = sides[0]; // 가로
      final depth = sides[1]; // 세로(깊이)
      final height = sides[2]; // 높이
      // 가로 (앞 아래 변 AB)
      _labelAtMidpoint(
        canvas,
        a,
        b,
        len,
        const Offset(0, 12),
        Colors.amberAccent,
      );
      // 세로/깊이 (왼쪽 아래 AD)
      _labelAtMidpoint(
        canvas,
        a,
        d,
        depth,
        const Offset(-18, -4),
        Colors.lightGreenAccent,
      );
      // 높이 (앞 왼쪽 세로 AE)
      _labelAtMidpoint(
        canvas,
        a,
        e,
        height,
        const Offset(-20, 0),
        Colors.lightBlueAccent,
      );
      // 문자(a,b,c 등)이면 의미, 숫자면 방향 이름을 범례로 함께 표시
      final letterish = sides.every(
        (s) =>
            s.trim().isNotEmpty &&
            !RegExp(r'^\d').hasMatch(s.trim()) &&
            s.trim().length <= 3,
      );
      final legend = letterish
          ? '$len=가로  $depth=세로  $height=높이'
          : '가로 $len · 세로 $depth · 높이 $height';
      _text(
        canvas,
        legend,
        Offset(w * 0.14, h * 0.92),
        Colors.white70,
        fontSize: 10,
      );
    } else {
      _text(canvas, 'A', a + const Offset(-14, 8), Colors.amberAccent);
      _text(canvas, 'B', b + const Offset(8, 8), Colors.amberAccent);
      _text(canvas, 'C', c + const Offset(8, -14), Colors.white70);
      _text(canvas, 'D', d + const Offset(-16, -14), Colors.white70);
      _text(canvas, 'E', e + const Offset(-14, -6), Colors.lightGreenAccent);
      _text(canvas, 'F', f + const Offset(8, -6), Colors.lightGreenAccent);
      _text(canvas, 'G', g + const Offset(8, -18), Colors.white);
      _text(canvas, 'H', hPt + const Offset(-16, -18), Colors.white);
    }
  }

  void _drawTetrahedron(Canvas canvas, Size size, Paint paint) {
    final w = size.width;
    final h = size.height;
    final a = Offset(w * 0.22, h * 0.78);
    final b = Offset(w * 0.78, h * 0.78);
    final c = Offset(w * 0.50, h * 0.48);
    final d = Offset(w * 0.38, h * 0.18);
    final highlightAb = extras.labels.contains('AB');
    final highlightCd = extras.labels.contains('CD');
    for (final seg in [(a, b), (b, c), (c, a), (a, d), (b, d), (c, d)]) {
      final isAb = (seg.$1 == a && seg.$2 == b) || (seg.$1 == b && seg.$2 == a);
      final isCd = (seg.$1 == c && seg.$2 == d) || (seg.$1 == d && seg.$2 == c);
      final stroke = (highlightAb && isAb)
          ? (Paint()
              ..color = Colors.amberAccent
              ..strokeWidth = 3)
          : (highlightCd && isCd)
          ? (Paint()
              ..color = Colors.lightGreenAccent
              ..strokeWidth = 3)
          : paint;
      canvas.drawLine(seg.$1, seg.$2, stroke);
    }
    _text(canvas, 'A', a + const Offset(-14, 8), Colors.amberAccent);
    _text(canvas, 'B', b + const Offset(8, 8), Colors.amberAccent);
    _text(canvas, 'C', c + const Offset(0, 10), Colors.white70);
    _text(canvas, 'D', d + const Offset(-8, -16), Colors.lightGreenAccent);
  }

  void _drawTriangularPrism(Canvas canvas, Size size, Paint paint) {
    final w = size.width;
    final h = size.height;
    final a = Offset(w * 0.24, h * 0.78);
    final b = Offset(w * 0.72, h * 0.78);
    final c = Offset(w * 0.48, h * 0.52);
    final d = Offset(w * 0.18, h * 0.38);
    final e = Offset(w * 0.66, h * 0.38);
    final f = Offset(w * 0.42, h * 0.12);
    if (extras.labels.contains('ABC') || extras.markedSides.length >= 3) {
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(c.dx, c.dy)
          ..close(),
        Paint()
          ..color = Colors.lightBlueAccent.withValues(alpha: 0.18)
          ..style = PaintingStyle.fill,
      );
    }
    final edge = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final seg in [
      (a, b),
      (b, c),
      (c, a),
      (d, e),
      (e, f),
      (f, d),
      (a, d),
      (b, e),
      (c, f),
    ]) {
      final isDe =
          extras.labels.contains('DE') &&
          ((seg.$1 == d && seg.$2 == e) || (seg.$1 == e && seg.$2 == d));
      canvas.drawLine(
        seg.$1,
        seg.$2,
        isDe
            ? (Paint()
                ..color = Colors.amberAccent
                ..strokeWidth = 3)
            : edge,
      );
    }
    // markedSides: [밑변변1, 변2, 변3] 또는 + [높이]
    final sides = extras.markedSides;
    if (sides.length >= 3) {
      _labelAtMidpoint(
        canvas,
        a,
        b,
        sides[0],
        const Offset(0, 12),
        Colors.amberAccent,
      );
      _labelAtMidpoint(
        canvas,
        b,
        c,
        sides[1],
        const Offset(10, 0),
        Colors.lightGreenAccent,
      );
      _labelAtMidpoint(
        canvas,
        c,
        a,
        sides[2],
        const Offset(-14, 0),
        Colors.lightBlueAccent,
      );
      if (sides.length >= 4) {
        _labelAtMidpoint(
          canvas,
          a,
          d,
          sides[3],
          const Offset(-18, 0),
          Colors.orangeAccent,
        );
        _text(
          canvas,
          '밑면 변 ${sides[0]},${sides[1]},${sides[2]} · 높이 ${sides[3]}',
          Offset(w * 0.12, h * 0.92),
          Colors.white70,
          fontSize: 10,
        );
      } else {
        _text(
          canvas,
          '밑면 세 변 ${sides[0]}, ${sides[1]}, ${sides[2]}',
          Offset(w * 0.16, h * 0.92),
          Colors.white70,
          fontSize: 10,
        );
      }
    } else {
      _text(canvas, 'A', a + const Offset(-14, 8), Colors.amberAccent);
      _text(canvas, 'B', b + const Offset(8, 8), Colors.amberAccent);
      _text(canvas, 'C', c + const Offset(0, 10), Colors.white70);
      _text(canvas, 'D', d + const Offset(-14, -6), Colors.lightGreenAccent);
      _text(canvas, 'E', e + const Offset(8, -6), Colors.lightGreenAccent);
      _text(canvas, 'F', f + const Offset(0, -16), Colors.white);
    }
  }

  void _drawPlaneIntersection(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'intersect';
    final stroke = Paint()
      ..color = Colors.white70
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    Path horizontalPlane(double top, double bottom, double shift) => Path()
      ..moveTo(size.width * (0.13 + shift), size.height * bottom)
      ..lineTo(size.width * (0.32 + shift), size.height * top)
      ..lineTo(size.width * (0.82 + shift), size.height * top)
      ..lineTo(size.width * (0.63 + shift), size.height * bottom)
      ..close();

    if (mode == 'parallel' || mode == 'distance') {
      final alpha = horizontalPlane(0.18, 0.42, 0.0);
      final beta = horizontalPlane(0.57, 0.81, 0.0);
      canvas.drawPath(
        alpha,
        Paint()..color = Colors.lightBlueAccent.withValues(alpha: 0.14),
      );
      canvas.drawPath(
        beta,
        Paint()..color = Colors.lightGreenAccent.withValues(alpha: 0.12),
      );
      canvas.drawPath(alpha, stroke);
      canvas.drawPath(beta, stroke);
      _text(
        canvas,
        'α',
        Offset(size.width * 0.76, size.height * 0.22),
        Colors.lightBlueAccent,
      );
      _text(
        canvas,
        'β',
        Offset(size.width * 0.76, size.height * 0.61),
        Colors.lightGreenAccent,
      );
      if (mode == 'distance') {
        final p = Offset(size.width * 0.48, size.height * 0.34);
        final h = Offset(size.width * 0.48, size.height * 0.66);
        canvas.drawLine(
          p,
          h,
          Paint()
            ..color = Colors.amberAccent
            ..strokeWidth = 2.6,
        );
        _text(
          canvas,
          'd',
          Offset(p.dx + 8, (p.dy + h.dy) / 2 - 8),
          Colors.amberAccent,
        );
        const s = 8.0;
        canvas.drawPath(
          Path()
            ..moveTo(h.dx, h.dy)
            ..lineTo(h.dx + s, h.dy)
            ..lineTo(h.dx + s, h.dy - s),
          Paint()
            ..color = Colors.white
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke,
        );
      }
      return;
    }

    if (mode == 'coincident') {
      final alpha = horizontalPlane(0.34, 0.72, 0.0);
      canvas.drawPath(
        alpha,
        Paint()..color = Colors.lightBlueAccent.withValues(alpha: 0.18),
      );
      canvas.drawPath(alpha, stroke);
      _text(
        canvas,
        'α = β',
        Offset(size.width * 0.67, size.height * 0.43),
        Colors.amberAccent,
      );
      return;
    }

    if (mode == 'perpendicular') {
      final alpha = horizontalPlane(0.42, 0.72, 0.0);
      final beta = Path()
        ..moveTo(size.width * 0.43, size.height * 0.16)
        ..lineTo(size.width * 0.63, size.height * 0.16)
        ..lineTo(size.width * 0.63, size.height * 0.82)
        ..lineTo(size.width * 0.43, size.height * 0.82)
        ..close();
      canvas.drawPath(
        alpha,
        Paint()..color = Colors.lightBlueAccent.withValues(alpha: 0.13),
      );
      canvas.drawPath(
        beta,
        Paint()..color = Colors.lightGreenAccent.withValues(alpha: 0.14),
      );
      canvas.drawPath(alpha, stroke);
      canvas.drawPath(beta, stroke);
      final l1 = Offset(size.width * 0.43, size.height * 0.55);
      final l2 = Offset(size.width * 0.63, size.height * 0.55);
      canvas.drawLine(
        l1,
        l2,
        Paint()
          ..color = Colors.amberAccent
          ..strokeWidth = 2.8,
      );
      final mid = Offset((l1.dx + l2.dx) / 2, l1.dy);
      const s = 9.0;
      canvas.drawPath(
        Path()
          ..moveTo(mid.dx, mid.dy)
          ..lineTo(mid.dx, mid.dy - s)
          ..lineTo(mid.dx + s, mid.dy - s),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
      _text(
        canvas,
        'α',
        Offset(size.width * 0.75, size.height * 0.48),
        Colors.lightBlueAccent,
      );
      _text(
        canvas,
        'β',
        Offset(size.width * 0.48, size.height * 0.20),
        Colors.lightGreenAccent,
      );
      _text(canvas, 'l', l2 + const Offset(5, -10), Colors.amberAccent);
      return;
    }

    final alpha = horizontalPlane(0.42, 0.72, 0.0);
    final beta = Path()
      ..moveTo(size.width * 0.28, size.height * 0.16)
      ..lineTo(size.width * 0.55, size.height * 0.16)
      ..lineTo(size.width * 0.76, size.height * 0.82)
      ..lineTo(size.width * 0.49, size.height * 0.82)
      ..close();
    canvas.drawPath(
      alpha,
      Paint()..color = Colors.lightBlueAccent.withValues(alpha: 0.12),
    );
    canvas.drawPath(
      beta,
      Paint()..color = Colors.lightGreenAccent.withValues(alpha: 0.12),
    );
    canvas.drawPath(alpha, stroke);
    canvas.drawPath(beta, stroke);
    final l1 = Offset(size.width * 0.404, size.height * 0.55);
    final l2 = Offset(size.width * 0.674, size.height * 0.55);
    canvas.drawLine(
      l1,
      l2,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.8,
    );
    _text(
      canvas,
      'α',
      Offset(size.width * 0.76, size.height * 0.48),
      Colors.lightBlueAccent,
    );
    _text(
      canvas,
      'β',
      Offset(size.width * 0.34, size.height * 0.20),
      Colors.lightGreenAccent,
    );
    _text(canvas, 'l', l2 + const Offset(5, -10), Colors.amberAccent);
  }

  void _drawPlaneLinesIntersect(Canvas canvas, Size size, Paint paint) {
    final planeLabel = extras.labels.isNotEmpty ? extras.labels[0] : 'α';
    final line1 = extras.labels.length > 1 ? extras.labels[1] : 'l';
    final line2 = extras.labels.length > 2 ? extras.labels[2] : 'm';
    final pointLabel = extras.labels.length > 3 ? extras.labels[3] : 'P';
    final plane = Path()
      ..moveTo(size.width * 0.14, size.height * 0.72)
      ..lineTo(size.width * 0.32, size.height * 0.38)
      ..lineTo(size.width * 0.86, size.height * 0.38)
      ..lineTo(size.width * 0.68, size.height * 0.72)
      ..close();
    canvas.drawPath(
      plane,
      Paint()..color = Colors.lightBlueAccent.withValues(alpha: 0.12),
    );
    canvas.drawPath(plane, paint);
    final p = Offset(size.width * 0.50, size.height * 0.54);
    canvas.drawLine(
      Offset(size.width * 0.22, size.height * 0.54),
      Offset(size.width * 0.78, size.height * 0.54),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.50, size.height * 0.40),
      Offset(size.width * 0.50, size.height * 0.70),
      paint..color = Colors.lightGreenAccent,
    );
    canvas.drawCircle(p, 5, Paint()..color = Colors.amberAccent);
    _text(
      canvas,
      planeLabel,
      Offset(size.width * 0.78, size.height * 0.44),
      Colors.white70,
    );
    _text(
      canvas,
      line1,
      Offset(size.width * 0.80, size.height * 0.50),
      Colors.white,
    );
    _text(
      canvas,
      line2,
      Offset(size.width * 0.54, size.height * 0.72),
      Colors.lightGreenAccent,
    );
    _text(canvas, pointLabel, p + const Offset(8, -14), Colors.amberAccent);
  }

  void _drawPerpendicularFoot(Canvas canvas, Size size, Paint paint) {
    final parallelDistance = extras.labels.contains('parallelDistance');
    final showShortest = extras.labels.contains('shortest');
    final pointLabel = extras.labels.length > 1 ? extras.labels[1] : 'P';
    final footLabel = extras.labels.length > 2 ? extras.labels[2] : 'H';
    final lineLabel = extras.labels.length > 3 ? extras.labels[3] : 'l';
    final otherLineLabel = extras.labels.length > 4 ? extras.labels[4] : 'm';
    final y = size.height * 0.72;
    final l1 = Offset(size.width * 0.14, y);
    final l2 = Offset(size.width * 0.86, y);
    canvas.drawLine(l1, l2, paint..color = Colors.white);
    final p = Offset(
      size.width * 0.46,
      parallelDistance ? size.height * 0.28 : size.height * 0.22,
    );
    final foot = Offset(size.width * 0.46, y);
    if (parallelDistance) {
      canvas.drawLine(
        Offset(size.width * 0.14, p.dy),
        Offset(size.width * 0.86, p.dy),
        paint..color = Colors.lightBlueAccent,
      );
      _text(
        canvas,
        lineLabel,
        Offset(size.width * 0.88, p.dy - 8),
        Colors.lightBlueAccent,
      );
      _text(canvas, otherLineLabel, l2 + const Offset(6, -8), Colors.white);
    } else {
      _text(canvas, lineLabel, l2 + const Offset(6, -8), Colors.white);
    }
    canvas.drawLine(
      p,
      foot,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 1.8,
    );
    final lengths = extras.markedSides;
    if (showShortest || lengths.length >= 3) {
      final a = Offset(size.width * 0.26, y);
      final b = Offset(size.width * 0.76, y);
      final slant = Paint()
        ..color = Colors.white54
        ..strokeWidth = 1.4;
      canvas.drawLine(p, a, slant);
      canvas.drawLine(p, b, slant);
      canvas.drawCircle(a, 3.5, Paint()..color = Colors.white70);
      canvas.drawCircle(b, 3.5, Paint()..color = Colors.white70);
      _text(canvas, 'A', a + const Offset(-12, 4), Colors.white70);
      _text(canvas, 'B', b + const Offset(7, 4), Colors.white70);
      if (lengths.length >= 3) {
        _text(
          canvas,
          lengths[0],
          Offset(foot.dx - 36, (p.dy + foot.dy) / 2 - 8),
          Colors.amberAccent,
          fontSize: 11,
        );
        _text(
          canvas,
          lengths[1],
          Offset((p.dx + a.dx) / 2 - 28, (p.dy + a.dy) / 2 - 16),
          Colors.white70,
          fontSize: 11,
        );
        _text(
          canvas,
          lengths[2],
          Offset((p.dx + b.dx) / 2 + 4, (p.dy + b.dy) / 2 - 16),
          Colors.white70,
          fontSize: 11,
        );
      }
    }
    canvas.drawCircle(foot, 4.5, Paint()..color = Colors.lightGreenAccent);
    canvas.drawCircle(p, 4.5, Paint()..color = Colors.amberAccent);
    const sq = 8.0;
    canvas.drawPath(
      Path()
        ..moveTo(foot.dx, foot.dy)
        ..lineTo(foot.dx + sq, foot.dy)
        ..lineTo(foot.dx + sq, foot.dy - sq)
        ..lineTo(foot.dx, foot.dy - sq)
        ..close(),
      Paint()..color = Colors.white54,
    );
    _text(canvas, pointLabel, p + const Offset(-14, -6), Colors.amberAccent);
    _text(
      canvas,
      footLabel,
      foot + const Offset(8, 4),
      Colors.lightGreenAccent,
    );
  }

  void _drawLinearPairAngles(Canvas canvas, Size size, Paint paint) {
    // 직선 l 위 인접 두 각(평각) + 가로지르는 m
    final o = Offset(size.width * 0.50, size.height * 0.56);
    final deg1 = _parseMarkedDeg(extras.markedSides, fallback: 70);
    final half = size.width * 0.40;

    // l: 가로 직선
    canvas.drawLine(
      Offset(o.dx - half, o.dy),
      Offset(o.dx + half, o.dy),
      paint,
    );
    // m: 위쪽 반직선 방향 (deg1 각도)
    final ang = -deg1 * math.pi / 180.0; // 위쪽 부채
    final mEnd = Offset(
      o.dx + math.cos(ang) * half * 0.95,
      o.dy + math.sin(ang) * half * 0.95,
    );
    final mOpp = Offset(
      o.dx - math.cos(ang) * half * 0.75,
      o.dy - math.sin(ang) * half * 0.75,
    );
    canvas.drawLine(mOpp, mEnd, paint);

    canvas.drawCircle(o, 3.5, Paint()..color = Colors.lightBlueAccent);

    final labL = extras.labels.isNotEmpty ? extras.labels[0] : 'l';
    final labM = extras.labels.length > 1 ? extras.labels[1] : 'm';
    final labO = extras.labels.length > 2 ? extras.labels[2] : 'P';
    _text(canvas, labL, Offset(o.dx + half * 0.85, o.dy + 10), Colors.white70);
    _text(canvas, labM, mEnd + const Offset(2, -12), Colors.white70);
    _text(
      canvas,
      labO,
      o + const Offset(6, 12),
      Colors.lightBlueAccent,
      fontSize: 11,
    );

    final e1 = extras.markedAngles.isNotEmpty ? extras.markedAngles[0] : 'α';
    final e2 = extras.markedAngles.length > 1 ? extras.markedAngles[1] : 'β';

    final left = Offset(o.dx - 50, o.dy);
    final right = Offset(o.dx + 50, o.dy);
    // 인접 두 각: l 왼쪽—m, m—l 오른쪽 (같은 반평면)
    _drawAngleArcBetween(
      canvas,
      o,
      left,
      mEnd,
      radius: 28,
      color: Colors.amberAccent,
    );
    _drawAngleArcBetween(
      canvas,
      o,
      mEnd,
      right,
      radius: 28,
      color: Colors.lightGreenAccent,
    );
    final p1 = _angleLabelOffset(o, left, mEnd, 42);
    final p2 = _angleLabelOffset(o, mEnd, right, 42);
    _text(
      canvas,
      e1,
      p1 + const Offset(-16, -10),
      Colors.amberAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      e2,
      p2 + const Offset(-10, -10),
      Colors.lightGreenAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '합 180°',
      Offset(o.dx - 22, o.dy + 22),
      Colors.white54,
      fontSize: 11,
    );
  }

  void _drawLineThroughPoint(Canvas canvas, Size size, Paint paint) {
    if (extras.labels.contains('pointOnLine')) {
      final aLabel = extras.labels.length > 1 ? extras.labels[1] : 'A';
      final bLabel = extras.labels.length > 2 ? extras.labels[2] : 'B';
      final lineLabel = extras.labels.length > 3 ? extras.labels[3] : 'l';
      final y = size.height * 0.62;
      final left = Offset(size.width * 0.10, y);
      final right = Offset(size.width * 0.90, y);
      final a = Offset(size.width * 0.42, y);
      final b = Offset(size.width * 0.66, size.height * 0.28);
      canvas.drawLine(left, right, paint..color = Colors.white);
      _drawArrowHead(canvas, a, left, Colors.white70);
      _drawArrowHead(canvas, a, right, Colors.white70);
      canvas.drawCircle(a, 5, Paint()..color = Colors.amberAccent);
      canvas.drawCircle(b, 5, Paint()..color = Colors.lightBlueAccent);
      _text(canvas, aLabel, a + const Offset(-7, 8), Colors.amberAccent);
      _text(canvas, bLabel, b + const Offset(8, -10), Colors.lightBlueAccent);
      _text(canvas, lineLabel, right + const Offset(4, -12), Colors.white);
      return;
    }
    final y = size.height * 0.68;
    canvas.drawLine(
      Offset(size.width * 0.10, y),
      Offset(size.width * 0.90, y),
      paint,
    );
    final p = Offset(size.width * 0.38, size.height * 0.28);
    final meet = Offset(size.width * 0.62, y);
    canvas.drawLine(p, meet, paint..color = Colors.amberAccent);
    canvas.drawCircle(p, 5, Paint()..color = Colors.lightBlueAccent);
    canvas.drawCircle(meet, 4, Paint()..color = Colors.lightGreenAccent);
    _text(canvas, 'l', Offset(size.width * 0.92, y - 10), Colors.white);
    _text(canvas, 'm', p + const Offset(10, -8), Colors.amberAccent);
    _text(canvas, 'P', p + const Offset(-16, -10), Colors.lightBlueAccent);
  }

  /// 평행선 l, m과 가로선 t의 교점 P(위), Q(아래).
  ({Offset p, Offset q, double y1, double y2, Offset tTop, Offset tBottom})
  _parallelCut(Size size) {
    final y1 = size.height * 0.30;
    final y2 = size.height * 0.70;
    final tTop = Offset(size.width * 0.18, size.height * 0.08);
    final tBottom = Offset(size.width * 0.82, size.height * 0.92);
    final dx = tBottom.dx - tTop.dx;
    final dy = tBottom.dy - tTop.dy;
    final p = Offset(tTop.dx + dx * (y1 - tTop.dy) / dy, y1);
    final q = Offset(tTop.dx + dx * (y2 - tTop.dy) / dy, y2);
    return (p: p, q: q, y1: y1, y2: y2, tTop: tTop, tBottom: tBottom);
  }

  void _drawInfiniteParallelLine(
    Canvas canvas,
    double y,
    Size size,
    Paint paint, {
    Color? color,
  }) {
    final left = Offset(size.width * 0.08, y);
    final right = Offset(size.width * 0.92, y);
    canvas.drawLine(left, right, paint..color = color ?? Colors.white);
    _drawArrowHead(
      canvas,
      Offset((left.dx + right.dx) / 2, y),
      right,
      color ?? Colors.white70,
    );
    _drawArrowHead(
      canvas,
      Offset((left.dx + right.dx) / 2, y),
      left,
      color ?? Colors.white70,
    );
    final tickX = size.width * 0.56;
    canvas.drawLine(
      Offset(tickX, y - 7),
      Offset(tickX, y + 7),
      Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.85)
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(tickX + 18, y - 7),
      Offset(tickX + 18, y + 7),
      Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.85)
        ..strokeWidth = 2,
    );
  }

  void _drawAngleArcBetween(
    Canvas canvas,
    Offset vertex,
    Offset toward1,
    Offset toward2, {
    required double radius,
    required Color color,
  }) {
    final a1 = math.atan2(toward1.dy - vertex.dy, toward1.dx - vertex.dx);
    final a2 = math.atan2(toward2.dy - vertex.dy, toward2.dx - vertex.dx);
    var sweep = a2 - a1;
    while (sweep <= -math.pi) {
      sweep += 2 * math.pi;
    }
    while (sweep > math.pi) {
      sweep -= 2 * math.pi;
    }
    final rect = Rect.fromCircle(center: vertex, radius: radius);
    final arcPaint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;
    if (sweep >= 0) {
      canvas.drawArc(rect, a1, sweep, false, arcPaint);
    } else {
      canvas.drawArc(rect, a2, -sweep, false, arcPaint);
    }
  }

  Offset _angleLabelOffset(
    Offset vertex,
    Offset toward1,
    Offset toward2,
    double dist,
  ) {
    final a1 = math.atan2(toward1.dy - vertex.dy, toward1.dx - vertex.dx);
    final a2 = math.atan2(toward2.dy - vertex.dy, toward2.dx - vertex.dx);
    var mid = (a1 + a2) / 2;
    if ((a2 - a1).abs() > math.pi) {
      mid += math.pi;
    }
    return Offset(
      vertex.dx + math.cos(mid) * dist,
      vertex.dy + math.sin(mid) * dist,
    );
  }

  void _drawHighlightedParallelAngle(
    Canvas canvas,
    Offset vertex,
    Offset toward1,
    Offset toward2,
    String label,
  ) {
    const color = Colors.amberAccent;
    _drawAngleArcBetween(
      canvas,
      vertex,
      toward1,
      toward2,
      radius: 22,
      color: color,
    );
    final pos = _angleLabelOffset(vertex, toward1, toward2, 34);
    _text(canvas, label, pos + const Offset(-12, -8), color, fontSize: 11.5);
  }

  String _parallelAngleType() {
    if (extras.labels.contains('alternate')) return 'alternate';
    if (extras.labels.contains('consecutive')) return 'consecutive';
    return 'corresponding';
  }

  void _drawParallelAngles(Canvas canvas, Size size, Paint paint) {
    if (extras.labels.contains('threeParallel')) {
      _drawThreeParallels(canvas, size);
      return;
    }
    if (extras.labels.contains('coplanarParallel')) {
      final plane = Path()
        ..moveTo(size.width * 0.14, size.height * 0.74)
        ..lineTo(size.width * 0.30, size.height * 0.40)
        ..lineTo(size.width * 0.86, size.height * 0.40)
        ..lineTo(size.width * 0.70, size.height * 0.74)
        ..close();
      canvas.drawPath(
        plane,
        Paint()..color = Colors.lightBlueAccent.withValues(alpha: 0.10),
      );
      canvas.drawPath(plane, paint);
      final y1 = size.height * 0.50;
      final y2 = size.height * 0.62;
      _drawInfiniteParallelLine(canvas, y1, size, paint);
      _drawInfiniteParallelLine(
        canvas,
        y2,
        size,
        paint,
        color: Colors.lightGreenAccent,
      );
      _text(
        canvas,
        'α',
        Offset(size.width * 0.78, size.height * 0.44),
        Colors.white70,
      );
      _text(canvas, 'l', Offset(size.width * 0.82, y1 - 8), Colors.white);
      _text(
        canvas,
        'm',
        Offset(size.width * 0.82, y2 - 8),
        Colors.lightGreenAccent,
      );
      return;
    }

    final cut = _parallelCut(size);
    final p = cut.p;
    final q = cut.q;
    final lRightP = Offset(p.dx + 48, p.dy);
    final lLeftP = Offset(p.dx - 48, p.dy);
    final lRightQ = Offset(q.dx + 48, q.dy);
    final lLeftQ = Offset(q.dx - 48, q.dy);

    _drawInfiniteParallelLine(canvas, cut.y1, size, paint);
    _drawInfiniteParallelLine(
      canvas,
      cut.y2,
      size,
      paint,
      color: Colors.lightGreenAccent,
    );
    canvas.drawLine(cut.tTop, cut.tBottom, paint..color = Colors.white70);
    canvas.drawCircle(p, 3.5, Paint()..color = Colors.lightBlueAccent);
    canvas.drawCircle(q, 3.5, Paint()..color = Colors.lightGreenAccent);

    _text(canvas, 'l', Offset(size.width * 0.90, cut.y1 - 10), Colors.white);
    _text(
      canvas,
      'm',
      Offset(size.width * 0.90, cut.y2 - 10),
      Colors.lightGreenAccent,
    );
    _text(canvas, 't', cut.tTop + const Offset(-14, -6), Colors.white70);

    final type = _parallelAngleType();
    final a1 = extras.markedAngles.isNotEmpty ? extras.markedAngles[0] : '?°';
    final a2 = extras.markedAngles.length > 1 ? extras.markedAngles[1] : '?°';

    switch (type) {
      case 'alternate':
        _drawHighlightedParallelAngle(canvas, p, q, lLeftP, a1);
        _drawHighlightedParallelAngle(canvas, q, p, lRightQ, a2);
      case 'consecutive':
        _drawHighlightedParallelAngle(canvas, p, q, lLeftP, a1);
        _drawHighlightedParallelAngle(canvas, q, p, lLeftQ, a2);
      default: // corresponding
        _drawHighlightedParallelAngle(canvas, p, q, lRightP, a1);
        _drawHighlightedParallelAngle(canvas, q, p, lRightQ, a2);
    }

    // 참고용 나머지 각(옅게)
    const faint = Colors.white38;
    _drawAngleArcBetween(canvas, p, cut.tTop, lLeftP, radius: 14, color: faint);
    _drawAngleArcBetween(
      canvas,
      q,
      cut.tBottom,
      lLeftQ,
      radius: 14,
      color: faint,
    );
  }

  void _drawParallelTriangleAngles(Canvas canvas, Size size, Paint paint) {
    if (extras.labels.contains('ratio')) {
      _drawParallelTriangleRatio(canvas, size, paint);
      return;
    }
    final cut = _parallelCut(size);
    final c = cut.p;
    final a = Offset(size.width * 0.26, cut.y2);
    final b = Offset(size.width * 0.74, cut.y2);
    final lRightC = Offset(c.dx + 48, c.dy);
    final lLeftC = Offset(c.dx - 48, c.dy);
    final mRightA = Offset(a.dx + 48, a.dy);
    final mLeftA = Offset(a.dx - 48, a.dy);

    _drawInfiniteParallelLine(canvas, cut.y1, size, paint);
    _drawInfiniteParallelLine(
      canvas,
      cut.y2,
      size,
      paint,
      color: Colors.lightGreenAccent,
    );

    final triPaint = Paint()
      ..color = Colors.amberAccent.withValues(alpha: 0.9)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(a, c, triPaint);
    canvas.drawLine(c, b, triPaint);
    canvas.drawLine(a, b, paint..color = Colors.white54);

    _text(canvas, 'l', Offset(size.width * 0.90, cut.y1 - 10), Colors.white);
    _text(
      canvas,
      'm',
      Offset(size.width * 0.90, cut.y2 - 10),
      Colors.lightGreenAccent,
    );
    _text(canvas, 'A', a + const Offset(-14, 10), Colors.lightBlueAccent);
    _text(canvas, 'B', b + const Offset(4, 10), Colors.white70);
    _text(canvas, 'C', c + const Offset(-8, -18), Colors.amberAccent);

    final type = _parallelAngleType();
    final ang1 = extras.markedAngles.isNotEmpty ? extras.markedAngles[0] : '?°';
    final ang2 = extras.markedAngles.length > 1 ? extras.markedAngles[1] : '?°';

    switch (type) {
      case 'alternate':
        _drawHighlightedParallelAngle(canvas, c, a, lLeftC, ang1);
        _drawHighlightedParallelAngle(canvas, a, c, mRightA, ang2);
      case 'consecutive':
        _drawHighlightedParallelAngle(canvas, c, a, lLeftC, ang1);
        _drawHighlightedParallelAngle(canvas, a, c, mLeftA, ang2);
      default:
        _drawHighlightedParallelAngle(canvas, c, a, lRightC, ang1);
        _drawHighlightedParallelAngle(canvas, a, c, mRightA, ang2);
    }
  }

  /// 닮음·비례 문제용: 삼각형 안에 DE∥BC를 표시한다.
  void _drawParallelTriangleRatio(Canvas canvas, Size size, Paint paint) {
    final a = Offset(size.width * 0.50, size.height * 0.15);
    final b = Offset(size.width * 0.16, size.height * 0.84);
    final c = Offset(size.width * 0.84, size.height * 0.84);
    final y = size.height * 0.55;
    final fraction = (y - a.dy) / (b.dy - a.dy);
    final d = Offset(a.dx + (b.dx - a.dx) * fraction, y);
    final e = Offset(a.dx + (c.dx - a.dx) * fraction, y);
    final triangle = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();
    canvas.drawPath(
      triangle,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(triangle, paint..color = Colors.white70);
    canvas.drawLine(
      d,
      e,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(d, 4, Paint()..color = Colors.amberAccent);
    canvas.drawCircle(e, 4, Paint()..color = Colors.amberAccent);
    _text(canvas, 'A', a + const Offset(-8, -16), Colors.lightBlueAccent);
    _text(canvas, 'B', b + const Offset(-16, 8), Colors.white70);
    _text(canvas, 'C', c + const Offset(8, 8), Colors.white70);
    _text(canvas, 'D', d + const Offset(-18, -12), Colors.amberAccent);
    _text(canvas, 'E', e + const Offset(8, -12), Colors.amberAccent);
    _text(
      canvas,
      'DE ∥ BC',
      Offset(size.width * 0.04, size.height * 0.04),
      Colors.white70,
      fontSize: 11,
    );
  }

  ({Offset a, Offset b, Offset c}) _labeledTriangleVerts(
    Size size, {
    required double centerX,
    double scale = 1.0,

    /// 두 삼각형 나란히 배치 시 폭을 줄여 겹침 방지
    bool compact = false,
  }) {
    final w = size.width;
    final h = size.height;
    // compact: half≈0.17w → 중심 0.26/0.74 이면 사이 여백 확보
    final half = (compact ? 0.17 : 0.22) * scale * w;
    final topY = compact ? h * 0.22 : h * 0.24;
    final baseY = compact ? h * 0.80 : h * 0.78;
    final a = Offset(w * centerX - half, baseY);
    final b = Offset(w * centerX + half, baseY);
    final c = Offset(w * centerX, topY);
    return (a: a, b: b, c: c);
  }

  (int? ticks, String? length) _parseSideMark(String raw) {
    if (raw.isEmpty) return (null, null);
    if (raw.startsWith('·')) return (int.tryParse(raw.substring(1)), null);
    return (null, raw);
  }

  String _sideAt(List<String> sides, int i) => i < sides.length ? sides[i] : '';

  String _angleAt(List<String> angles, int i) =>
      i < angles.length ? angles[i] : '';

  void _drawSideMark(
    Canvas canvas,
    Offset p1,
    Offset p2,
    String mark, {
    Color color = Colors.amberAccent,
    Offset nudge = Offset.zero,

    /// 삼각형 내부 기준점 — 길이 라벨을 변 바깥으로 밀어 선분과 겹침 방지
    Offset? awayFromInterior,
  }) {
    final parsed = _parseSideMark(mark);
    if (parsed.$1 != null) {
      _drawCongruenceTicks(canvas, p1, p2, parsed.$1!, color);
    }
    if (parsed.$2 != null) {
      if (awayFromInterior != null) {
        _labelAlongSideOutward(
          canvas,
          p1,
          p2,
          parsed.$2!,
          color,
          interior: awayFromInterior,
          extraNudge: nudge,
        );
      } else {
        _labelAtMidpoint(canvas, p1, p2, parsed.$2!, nudge, color);
      }
    }
  }

  /// 변 중점에서 삼각형 바깥 방향으로 길이 숫자 배치 (선분과 겹치지 않게)
  void _labelAlongSideOutward(
    Canvas canvas,
    Offset p1,
    Offset p2,
    String text,
    Color color, {
    required Offset interior,
    Offset extraNudge = Offset.zero,
    double distance = 16,
  }) {
    final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
    final dir = p2 - p1;
    final len = dir.distance;
    if (len < 1e-6) {
      _text(canvas, text, mid + extraNudge, color, fontSize: 12);
      return;
    }
    var perp = Offset(-dir.dy / len, dir.dx / len);
    // interior → mid 와 같은 쪽이면 반대로 뒤집어 바깥으로
    final outwardHint = mid - interior;
    if (perp.dx * outwardHint.dx + perp.dy * outwardHint.dy < 0) {
      perp = Offset(-perp.dx, -perp.dy);
    }
    final pos = mid + perp * distance + extraNudge;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // 텍스트 중심이 목표점에 오도록
    tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
  }

  void _drawCongruenceTicks(
    Canvas canvas,
    Offset p1,
    Offset p2,
    int count,
    Color color,
  ) {
    if (count <= 0) return;
    final dir = p2 - p1;
    final len = dir.distance;
    if (len < 1) return;
    final u = dir / len;
    final perp = Offset(-u.dy, u.dx);
    final gap = 6.0;
    final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
    final start = mid - u * ((count - 1) * gap / 2);
    final tickPaint = Paint()
      ..color = color
      ..strokeWidth = 2.2;
    for (var i = 0; i < count; i++) {
      final c = Offset(start.dx + u.dx * i * gap, start.dy + u.dy * i * gap);
      canvas.drawLine(c - perp * 6, c + perp * 6, tickPaint);
    }
  }

  void _drawMarkedAngleAt(
    Canvas canvas,
    Offset vertex,
    Offset toward1,
    Offset toward2,
    String label,
  ) {
    if (label.isEmpty) return;
    _drawAngleArcBetween(
      canvas,
      vertex,
      toward1,
      toward2,
      radius: 20,
      color: Colors.lightGreenAccent,
    );
    final pos = _angleLabelOffset(vertex, toward1, toward2, 30);
    _text(
      canvas,
      label,
      pos + const Offset(-10, -8),
      Colors.lightGreenAccent,
      fontSize: 11,
    );
  }

  void _drawLabeledTriangle(
    Canvas canvas,
    Size size, {
    required double centerX,
    required List<String> vertexNames,
    required List<String> sides,
    required List<String> angles,
    int sideOffset = 0,
    int angleOffset = 0,
    Color strokeColor = Colors.amberAccent,
    double scale = 1.0,
    bool compact = false,
  }) {
    final v = _labeledTriangleVerts(
      size,
      centerX: centerX,
      scale: scale,
      compact: compact,
    );
    final centroid = Offset(
      (v.a.dx + v.b.dx + v.c.dx) / 3,
      (v.a.dy + v.b.dy + v.c.dy) / 3,
    );
    final path = Path()
      ..moveTo(v.a.dx, v.a.dy)
      ..lineTo(v.b.dx, v.b.dy)
      ..lineTo(v.c.dx, v.c.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final names = vertexNames.length >= 3 ? vertexNames : const ['A', 'B', 'C'];
    // 꼭짓점 라벨도 바깥쪽
    _text(
      canvas,
      names[0],
      v.a + const Offset(-18, 8),
      Colors.lightBlueAccent,
      fontSize: 12,
    );
    _text(
      canvas,
      names[1],
      v.b + const Offset(6, 8),
      Colors.white70,
      fontSize: 12,
    );
    _text(
      canvas,
      names[2],
      v.c + const Offset(-8, -20),
      Colors.amberAccent,
      fontSize: 12,
    );

    // 변 길이: 삼각형 바깥 (선분과 겹치지 않음)
    _drawSideMark(
      canvas,
      v.a,
      v.b,
      _sideAt(sides, sideOffset + 0),
      color: strokeColor,
      awayFromInterior: centroid,
    );
    _drawSideMark(
      canvas,
      v.b,
      v.c,
      _sideAt(sides, sideOffset + 1),
      color: strokeColor,
      awayFromInterior: centroid,
    );
    _drawSideMark(
      canvas,
      v.c,
      v.a,
      _sideAt(sides, sideOffset + 2),
      color: strokeColor,
      awayFromInterior: centroid,
    );

    _drawMarkedAngleAt(
      canvas,
      v.a,
      v.b,
      v.c,
      _angleAt(angles, angleOffset + 0),
    );
    _drawMarkedAngleAt(
      canvas,
      v.b,
      v.a,
      v.c,
      _angleAt(angles, angleOffset + 1),
    );
    _drawMarkedAngleAt(
      canvas,
      v.c,
      v.a,
      v.b,
      _angleAt(angles, angleOffset + 2),
    );
  }

  bool _congruenceShowsPair() {
    final sides = extras.markedSides;
    if (sides.length > 3 && sides.sublist(3).any((s) => s.isNotEmpty)) {
      return true;
    }
    final angles = extras.markedAngles;
    if (angles.length > 3 && angles.sublist(3).any((s) => s.isNotEmpty)) {
      return true;
    }
    return false;
  }

  void _drawCongruenceChoices(Canvas canvas, Size size, Paint paint) {
    final pattern = extras.labels.isNotEmpty ? extras.labels.first : '';
    final sides = extras.markedSides;
    final angles = extras.markedAngles;
    if (pattern == 'shadow') {
      _drawShadowPair(canvas, size);
      return;
    }
    if (pattern == 'similarPair') {
      _drawSimilarPair(canvas, size);
      return;
    }

    if (pattern.isNotEmpty || sides.isNotEmpty || angles.isNotEmpty) {
      if (_congruenceShowsPair()) {
        // 좌·우 분리 (겹침 방지): 중심 0.26 / 0.74 + compact 폭
        _drawLabeledTriangle(
          canvas,
          size,
          centerX: 0.26,
          vertexNames: const ['A', 'B', 'C'],
          sides: sides,
          angles: angles,
          sideOffset: 0,
          angleOffset: 0,
          strokeColor: Colors.amberAccent,
          compact: true,
        );
        _drawLabeledTriangle(
          canvas,
          size,
          centerX: 0.74,
          vertexNames: const ['D', 'E', 'F'],
          sides: sides,
          angles: angles,
          sideOffset: 3,
          angleOffset: 3,
          strokeColor: Colors.lightGreenAccent,
          compact: true,
        );
      } else {
        _drawLabeledTriangle(
          canvas,
          size,
          centerX: 0.50,
          vertexNames: const ['A', 'B', 'C'],
          sides: sides,
          angles: angles,
          strokeColor: Colors.amberAccent,
          scale: 1.08,
        );
      }
      return;
    }

    final w = size.width / 5;
    _drawTriangle(
      canvas,
      [
        Offset(w * 0.15, size.height * 0.78),
        Offset(w * 0.48, size.height * 0.2),
        Offset(w * 0.86, size.height * 0.78),
      ],
      paint,
      label: 'ABC',
      color: Colors.amberAccent,
    );
    for (var i = 1; i <= 4; i++) {
      final left = w * i;
      final selected = extras.highlightOption == i;
      _drawTriangle(
        canvas,
        [
          Offset(left + w * 0.14, size.height * 0.78),
          Offset(
            left + w * (selected ? 0.5 : 0.42),
            size.height * (selected ? 0.2 : 0.32),
          ),
          Offset(left + w * 0.86, size.height * 0.78),
        ],
        paint,
        label: '$i',
        color: selected ? Colors.lightGreenAccent : Colors.white,
      );
    }
  }

  double? _parseNumericSide(List<String> sides, int i) {
    if (i >= sides.length) return null;
    final raw = sides[i].trim();
    if (raw.isEmpty || raw.startsWith('·')) return null;
    return double.tryParse(raw);
  }

  double? _parseNumericAngle(List<String> angles, int i) {
    if (i >= angles.length) return null;
    final raw = angles[i].replaceAll('°', '').trim();
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  /// A=직각(좌하), B=상단, C=우하. AB=수직변, CA=수평변, BC=빗변.
  ({double vert, double horiz}) _resolveRightTriangleLegs({
    double? legVert,
    double? hyp,
    double? legHoriz,
    double? angB,
    double? angC,
  }) {
    if (hyp != null && hyp > 0) {
      if (legVert != null && legVert > 0) {
        legHoriz = math.sqrt(math.max(hyp * hyp - legVert * legVert, 1));
      } else if (legHoriz != null && legHoriz > 0) {
        legVert = math.sqrt(math.max(hyp * hyp - legHoriz * legHoriz, 1));
      } else if (angC != null && angC > 0 && angC < 90) {
        final rad = angC * math.pi / 180;
        legVert = hyp * math.sin(rad);
        legHoriz = hyp * math.cos(rad);
      } else if (angB != null && angB > 0 && angB < 90) {
        final rad = angB * math.pi / 180;
        legHoriz = hyp * math.sin(rad);
        legVert = hyp * math.cos(rad);
      }
    } else if (legVert != null &&
        legVert > 0 &&
        legHoriz != null &&
        legHoriz > 0) {
      // keep
    } else if (angC != null && angC > 0 && angC < 90) {
      final rad = angC * math.pi / 180;
      legVert = math.tan(rad);
      legHoriz = 1;
    } else if (angB != null && angB > 0 && angB < 90) {
      final rad = angB * math.pi / 180;
      legHoriz = math.tan(rad);
      legVert = 1;
    }

    legVert ??= 0.62;
    legHoriz ??= 0.82;
    final maxLeg = math.max(legVert, legHoriz);
    return (vert: legVert / maxLeg, horiz: legHoriz / maxLeg);
  }

  ({Offset a, Offset b, Offset c}) _rightTriangleVerts(
    Size size,
    double centerX, {
    required List<String> sides,
    required List<String> angles,
    int sideOffset = 0,
    int angleOffset = 0,
    double sizeScale = 1.0,
  }) {
    final legs = _resolveRightTriangleLegs(
      legVert: _parseNumericSide(sides, sideOffset + 0),
      hyp: _parseNumericSide(sides, sideOffset + 1),
      legHoriz: _parseNumericSide(sides, sideOffset + 2),
      angB: _parseNumericAngle(angles, angleOffset + 1),
      angC: _parseNumericAngle(angles, angleOffset + 2),
    );
    final w = size.width;
    final h = size.height;
    // 쌍 배치 시 겹침 방지: 최대 폭 약 0.22w
    final panelLeg = 0.22 * w * sizeScale.clamp(0.7, 1.15);
    final vertPx = panelLeg * legs.vert;
    final horizPx = panelLeg * legs.horiz;
    final a = Offset(w * centerX - horizPx * 0.5, h * 0.80);
    final b = Offset(a.dx, h * 0.80 - vertPx);
    final c = Offset(a.dx + horizPx, h * 0.80);
    return (a: a, b: b, c: c);
  }

  void _drawRightAngleMark(Canvas canvas, Offset corner) {
    final rPaint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawLine(corner, corner + const Offset(16, 0), rPaint);
    canvas.drawLine(corner, corner + const Offset(0, -16), rPaint);
    canvas.drawLine(
      corner + const Offset(16, 0),
      corner + const Offset(16, -16),
      rPaint,
    );
    canvas.drawLine(
      corner + const Offset(16, -16),
      corner + const Offset(0, -16),
      rPaint,
    );
  }

  void _drawRightTriangleLabeled(
    Canvas canvas,
    Size size, {
    required double centerX,
    required List<String> names,
    required List<String> sides,
    required List<String> angles,
    int sideOffset = 0,
    int angleOffset = 0,
    Color color = Colors.lightBlueAccent,
    String pattern = '',
    double sizeScale = 1.0,
  }) {
    final v = _rightTriangleVerts(
      size,
      centerX,
      sides: sides,
      angles: angles,
      sideOffset: sideOffset,
      angleOffset: angleOffset,
      sizeScale: sizeScale,
    );
    final path = Path()
      ..moveTo(v.a.dx, v.a.dy)
      ..lineTo(v.b.dx, v.b.dy)
      ..lineTo(v.c.dx, v.c.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill,
    );
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(v.a, v.b, stroke)
      ..drawLine(v.b, v.c, stroke)
      ..drawLine(v.c, v.a, stroke);

    final centroid = Offset(
      (v.a.dx + v.b.dx + v.c.dx) / 3,
      (v.a.dy + v.b.dy + v.c.dy) / 3,
    );

    _text(
      canvas,
      names[0],
      v.a + const Offset(-16, 10),
      Colors.lightBlueAccent,
    );
    _text(canvas, names[1], v.b + const Offset(-16, -12), Colors.white70);
    _text(canvas, names[2], v.c + const Offset(6, 10), Colors.amberAccent);

    _drawRightAngleMark(canvas, v.a);

    // AB=수직변, BC=빗변, CA=수평변 (A=직각 좌하) — 길이 라벨은 바깥쪽
    _drawSideMark(
      canvas,
      v.a,
      v.b,
      _sideAt(sides, sideOffset + 0),
      color: color,
      awayFromInterior: centroid,
    );
    _drawSideMark(
      canvas,
      v.b,
      v.c,
      _sideAt(sides, sideOffset + 1),
      color: Colors.amberAccent,
      awayFromInterior: centroid,
    );
    _drawSideMark(
      canvas,
      v.c,
      v.a,
      _sideAt(sides, sideOffset + 2),
      color: color,
      awayFromInterior: centroid,
    );

    final angA = _angleAt(angles, angleOffset + 0);
    final angB = _angleAt(angles, angleOffset + 1);
    final angC = _angleAt(angles, angleOffset + 2);
    _drawMarkedAngleAt(canvas, v.a, v.b, v.c, angA.isNotEmpty ? angA : '90°');
    _drawMarkedAngleAt(canvas, v.b, v.a, v.c, angB);
    _drawMarkedAngleAt(canvas, v.c, v.a, v.b, angC);

    if (pattern == 'RHS') {
      _maybeDrawEqualSideTicks(
        canvas,
        v.a,
        v.b,
        _sideAt(sides, sideOffset + 0),
        color,
      );
      _maybeDrawEqualSideTicks(
        canvas,
        v.b,
        v.c,
        _sideAt(sides, sideOffset + 1),
        Colors.amberAccent,
      );
    }
  }

  void _maybeDrawEqualSideTicks(
    Canvas canvas,
    Offset p1,
    Offset p2,
    String mark,
    Color color,
  ) {
    final parsed = _parseSideMark(mark);
    if (parsed.$2 != null) {
      _drawCongruenceTicks(canvas, p1, p2, 1, color);
    }
  }

  double _rightTriangleAaScale({
    required String pattern,
    required List<String> sides,
    required int sideOffset,
  }) {
    if (pattern != 'AA') return 1.0;
    final hasNumeric = [
      0,
      1,
      2,
    ].any((i) => _parseNumericSide(sides, sideOffset + i) != null);
    // AA(각만): 두 번째 삼각형을 조금 크게 (겹치지 않는 범위)
    if (!hasNumeric && sideOffset >= 3) return 1.12;
    return 1.0;
  }

  void _drawRightTriangle(Canvas canvas, Size size, Paint paint) {
    final pattern = extras.labels.isNotEmpty ? extras.labels.first : '';
    final sides = extras.markedSides;
    final angles = extras.markedAngles;

    if (pattern == 'partsB') {
      final a = Offset(size.width * 0.18, size.height * 0.80);
      final b = Offset(size.width * 0.80, size.height * 0.80);
      final c = Offset(size.width * 0.80, size.height * 0.18);
      final edge = Paint()
        ..color = Colors.white
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas
        ..drawLine(a, b, edge)
        ..drawLine(b, c, edge)
        ..drawLine(c, a, edge);
      const mark = 15.0;
      canvas.drawPath(
        Path()
          ..moveTo(b.dx - mark, b.dy)
          ..lineTo(b.dx - mark, b.dy - mark)
          ..lineTo(b.dx, b.dy - mark),
        Paint()
          ..color = Colors.white70
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
      _text(canvas, 'A', a + const Offset(-17, 8), Colors.lightBlueAccent);
      _text(canvas, 'B', b + const Offset(8, 8), Colors.white);
      _text(canvas, 'C', c + const Offset(8, -14), Colors.lightGreenAccent);
      _text(
        canvas,
        '밑변 AB',
        Offset(size.width * 0.42, size.height * 0.83),
        Colors.lightBlueAccent,
        fontSize: 11,
      );
      _text(
        canvas,
        '높이 BC',
        Offset(size.width * 0.82, size.height * 0.47),
        Colors.lightGreenAccent,
        fontSize: 11,
      );
      _text(
        canvas,
        '빗변 AC',
        Offset(size.width * 0.38, size.height * 0.43),
        Colors.amberAccent,
        fontSize: 11,
      );
      return;
    }

    if (pattern == 'RHS' ||
        pattern == 'RHA' ||
        pattern == 'AA' ||
        sides.isNotEmpty ||
        angles.isNotEmpty) {
      if (_congruenceShowsPair()) {
        _drawRightTriangleLabeled(
          canvas,
          size,
          centerX: 0.26,
          names: const ['A', 'B', 'C'],
          sides: sides,
          angles: angles,
          sideOffset: 0,
          angleOffset: 0,
          pattern: pattern,
          sizeScale: _rightTriangleAaScale(
            pattern: pattern,
            sides: sides,
            sideOffset: 0,
          ),
        );
        _drawRightTriangleLabeled(
          canvas,
          size,
          centerX: 0.74,
          names: const ['D', 'E', 'F'],
          sides: sides,
          angles: angles,
          sideOffset: 3,
          angleOffset: 3,
          color: Colors.lightGreenAccent,
          pattern: pattern,
          sizeScale: _rightTriangleAaScale(
            pattern: pattern,
            sides: sides,
            sideOffset: 3,
          ),
        );
      } else {
        _drawRightTriangleLabeled(
          canvas,
          size,
          centerX: 0.50,
          names: const ['A', 'B', 'C'],
          sides: sides,
          angles: angles,
          pattern: pattern,
        );
      }
      return;
    }

    final v = _rightTriangleVerts(
      size,
      0.50,
      sides: const [],
      angles: const [],
    );
    canvas.drawLine(v.a, v.b, paint);
    canvas.drawLine(v.b, v.c, paint);
    canvas.drawLine(v.c, v.a, paint);
    _drawRightAngleMark(canvas, v.a);
    _text(canvas, 'A', v.a + const Offset(-14, 10), Colors.lightBlueAccent);
    _text(canvas, 'B', v.b + const Offset(-14, -10), Colors.white70);
    _text(canvas, 'C', v.c + const Offset(6, 10), Colors.amberAccent);
  }

  void _drawIsosceles(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'AB_AC';
    final sides = extras.markedSides;
    final angles = extras.markedAngles;
    final w = size.width;
    final h = size.height;

    double numericAngle(int index, double fallback) {
      if (index >= angles.length) return fallback;
      return double.tryParse(angles[index].replaceAll('°', '')) ?? fallback;
    }

    late Offset a;
    late Offset b;
    late Offset c;
    if (mode == 'scalene' || mode == 'unknown') {
      final angleB =
          numericAngle(1, mode == 'unknown' ? 55 : 60) * math.pi / 180;
      final angleC =
          numericAngle(2, mode == 'unknown' ? 70 : 80) * math.pi / 180;
      final tanB = math.tan(angleB);
      final tanC = math.tan(angleC);
      final baseWidth = math.min(w * 0.58, h * 0.46);
      final fromB = baseWidth * tanC / (tanB + tanC);
      final height = fromB * tanB;
      b = Offset(w * 0.50 - baseWidth / 2, h * 0.82);
      c = Offset(w * 0.50 + baseWidth / 2, h * 0.82);
      a = Offset(b.dx + fromB, b.dy - height);
    } else {
      final commonAtC = mode == 'AC_BC';
      final equilateral = mode == 'equilateral';
      double? numericSide(int index) {
        if (index >= sides.length) return null;
        return double.tryParse(sides[index]);
      }

      final baseSide = commonAtC ? numericSide(0) : numericSide(1);
      final equalSide = commonAtC ? numericSide(2) : numericSide(0);
      final angleFromSides =
          baseSide != null && equalSide != null && baseSide < 2 * equalSide
          ? math.acos(baseSide / (2 * equalSide)) * 180 / math.pi
          : null;
      final baseAngle = equilateral
          ? 60.0
          : angleFromSides ??
                (commonAtC
                    ? numericAngle(0, numericAngle(1, 55))
                    : numericAngle(1, numericAngle(2, 55)));
      final tangent = math.tan(baseAngle * math.pi / 180).abs();
      var baseWidth = math.min(w * 0.58, h * 1.16 / math.max(tangent, 0.2));
      baseWidth = math.max(baseWidth, math.min(w, h) * 0.30);
      final height = baseWidth * tangent / 2;
      final left = Offset(w * 0.50 - baseWidth / 2, h * 0.82);
      final right = Offset(w * 0.50 + baseWidth / 2, h * 0.82);
      final apex = Offset(w * 0.50, h * 0.82 - height);
      if (commonAtC) {
        a = left;
        b = right;
        c = apex;
      } else {
        a = apex;
        b = left;
        c = right;
      }
    }

    final centroid = Offset((a.dx + b.dx + c.dx) / 3, (a.dy + b.dy + c.dy) / 3);
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    String sideAt(int index) => index < sides.length ? sides[index] : '';
    String angleAt(int index) => index < angles.length ? angles[index] : '';
    _drawSideMark(
      canvas,
      a,
      b,
      sideAt(0),
      color: Colors.lightBlueAccent,
      awayFromInterior: centroid,
    );
    _drawSideMark(
      canvas,
      b,
      c,
      sideAt(1),
      color: Colors.white70,
      awayFromInterior: centroid,
    );
    _drawSideMark(
      canvas,
      c,
      a,
      sideAt(2),
      color: Colors.lightGreenAccent,
      awayFromInterior: centroid,
    );

    void drawAngle(Offset vertex, Offset toward1, Offset toward2, String mark) {
      if (mark.isEmpty) return;
      if (mark.startsWith('·')) {
        _drawAngleArcBetween(
          canvas,
          vertex,
          toward1,
          toward2,
          radius: 21,
          color: Colors.lightGreenAccent,
        );
      } else {
        _drawMarkedAngleAt(canvas, vertex, toward1, toward2, mark);
      }
    }

    drawAngle(a, b, c, angleAt(0));
    drawAngle(b, a, c, angleAt(1));
    drawAngle(c, a, b, angleAt(2));

    void labelVertex(String name, Offset point) {
      final dx = point.dx < centroid.dx ? -18.0 : 7.0;
      final dy = point.dy < centroid.dy ? -20.0 : 8.0;
      _text(canvas, name, point + Offset(dx, dy), Colors.white);
    }

    labelVertex('A', a);
    labelVertex('B', b);
    labelVertex('C', c);

    if (mode == 'AB_AC_external') {
      final d = c + Offset(math.min(w * 0.18, 70), 0);
      canvas.drawLine(c, d, paint..color = Colors.white54);
      _drawArrowHead(canvas, c, d, Colors.white54);
      labelVertex('D', d);
      final exterior = extras.labels.length > 1 ? extras.labels[1] : '';
      _drawMarkedAngleAt(canvas, c, a, d, exterior);
    }

    if (mode == 'AB_AC_bisector') {
      final d = Offset((b.dx + c.dx) / 2, (b.dy + c.dy) / 2);
      canvas.drawLine(
        a,
        d,
        Paint()
          ..color = Colors.lightBlueAccent
          ..strokeWidth = 2.4,
      );
      canvas.drawCircle(d, 4, Paint()..color = Colors.white);
      _text(canvas, 'D', d + const Offset(7, 8), Colors.white);
      _drawRightAngleMark(canvas, d);
      _drawAngleArcBetween(
        canvas,
        a,
        b,
        d,
        radius: 23,
        color: Colors.lightBlueAccent,
      );
      _drawAngleArcBetween(
        canvas,
        a,
        d,
        c,
        radius: 29,
        color: Colors.lightBlueAccent,
      );
    }
  }

  /// 외심 O: 세 변의 수직이등분선 교점 (외접원)
  ///
  /// 외접원 전체가 디바이스 크기에 맞게 들어가도록 스케일·배치하고,
  /// 꼭짓점→중심 보조선에 반지름 r 이 같음을 표시한다.
  void _drawCircumcenter(Canvas canvas, Size size, Paint paint) {
    // 논리 좌표 (화면 y 아래 방향).
    // right: ∠C=90°, 빗변 AB의 중점이 외심. 그 외는 예각삼각형(외심이 내부).
    final right = extras.labels.any((l) => l.toLowerCase() == 'right');
    // 문제(highlightOption)에는 r·등식을 찍지 않는다. 이론 그림은 유지.
    final showRadiusText = extras.highlightOption == null;
    final Offset a0;
    final Offset b0;
    final Offset c0;
    if (right) {
      a0 = const Offset(0, 0);
      b0 = const Offset(3.2, 2.4);
      c0 = const Offset(0, 2.4);
    } else {
      a0 = const Offset(0.0, 1.45);
      b0 = const Offset(2.15, 1.45);
      c0 = const Offset(0.95, 0.08);
    }
    final o0 = _circumcenterOf(a0, b0, c0);
    if (o0 == null) return;
    final r0 = (o0 - a0).distance;

    // 원 전체 + 라벨 여백이 보이도록 바운딩 박스
    const labelPad = 0.28;
    final minX = o0.dx - r0 - labelPad;
    final maxX = o0.dx + r0 + labelPad;
    final minY = o0.dy - r0 - labelPad;
    final maxY = o0.dy + r0 + labelPad;
    final bw = maxX - minX;
    final bh = maxY - minY;
    if (bw < 1e-6 || bh < 1e-6) return;

    final margin = math.min(size.width, size.height) * 0.05;
    final availW = (size.width - 2 * margin).clamp(1.0, double.infinity);
    final availH = (size.height - 2 * margin).clamp(1.0, double.infinity);
    final scale = math.min(availW / bw, availH / bh);
    final origin = Offset(
      size.width / 2 - scale * (minX + maxX) / 2,
      size.height / 2 - scale * (minY + maxY) / 2,
    );
    Offset map(Offset p) => origin + Offset(p.dx * scale, p.dy * scale);

    final a = map(a0);
    final b = map(b0);
    final c = map(c0);
    final o = map(o0);
    final r = r0 * scale;

    // 외접원 (전체 원)
    canvas.drawCircle(
      o,
      r,
      Paint()
        ..color = Colors.lightGreenAccent.withValues(alpha: 0.10)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      o,
      r,
      Paint()
        ..color = Colors.lightGreenAccent.withValues(alpha: 0.85)
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke,
    );

    // 삼각형
    final tri = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(a, b, tri)
      ..drawLine(b, c, tri)
      ..drawLine(c, a, tri);

    // 수직이등분선 (점선) + 중점 수선 표시
    final midAb = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final midBc = Offset((b.dx + c.dx) / 2, (b.dy + c.dy) / 2);
    final midCa = Offset((c.dx + a.dx) / 2, (c.dy + a.dy) / 2);
    final dash = Colors.lightBlueAccent.withValues(alpha: 0.75);
    if (!right) {
      _drawDashedLine(canvas, midAb, o, dash);
      _drawPerpTick(canvas, midAb, b - a);
    }
    _drawDashedLine(canvas, midBc, o, dash);
    _drawDashedLine(canvas, midCa, o, dash);
    _drawPerpTick(canvas, midBc, c - b);

    if (right) {
      _drawRightAngleMarkSmall(canvas, c, a, b, size: 14);
    }

    // 반지름 OA, OB, OC. 글자 r과 등식은 이론 그림에만.
    final radiusPaint = Paint()
      ..color = Colors.cyanAccent.withValues(alpha: 0.9)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(o, a, radiusPaint)
      ..drawLine(o, b, radiusPaint)
      ..drawLine(o, c, radiusPaint);

    if (showRadiusText) {
      void labelR(Offset from, Offset to) {
        final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
        final dir = to - from;
        if (dir.distance < 1) return;
        final n = Offset(-dir.dy, dir.dx) / dir.distance;
        final pos = mid + n * 10;
        _text(canvas, 'r', pos + const Offset(-4, -6), Colors.cyanAccent);
      }

      labelR(o, a);
      labelR(o, b);
      labelR(o, c);
    }

    canvas.drawCircle(o, 4.5, Paint()..color = Colors.lightGreenAccent);
    for (final p in [a, b, c, midAb, midBc, midCa]) {
      canvas.drawCircle(p, 3.2, Paint()..color = Colors.white70);
    }
    if (right) {
      _text(canvas, 'A', a + const Offset(6, -18), Colors.amberAccent);
      _text(canvas, 'B', b + const Offset(6, 4), Colors.amberAccent);
      _text(canvas, 'C', c + const Offset(-18, 4), Colors.amberAccent);
      final away = o - c;
      final oLabel = away.distance < 1
          ? o + const Offset(8, -14)
          : o + away / away.distance * 16;
      _text(canvas, 'O', oLabel, Colors.lightGreenAccent);
    } else {
      _text(canvas, 'A', a + const Offset(-14, 8), Colors.amberAccent);
      _text(canvas, 'B', b + const Offset(6, 8), Colors.amberAccent);
      _text(canvas, 'C', c + const Offset(-6, -16), Colors.amberAccent);
      _text(canvas, 'O', o + const Offset(8, -10), Colors.lightGreenAccent);
    }

    if (showRadiusText) {
      _text(
        canvas,
        'OA = OB = OC = r',
        Offset(size.width * 0.5 - 52, size.height - 16),
        Colors.white70,
        fontSize: 10,
      );
    }
  }

  Offset? _circumcenterOf(Offset a, Offset b, Offset c) {
    final d =
        2 *
        (a.dx * (b.dy - c.dy) + b.dx * (c.dy - a.dy) + c.dx * (a.dy - b.dy));
    if (d.abs() < 1e-6) return null;
    final a2 = a.dx * a.dx + a.dy * a.dy;
    final b2 = b.dx * b.dx + b.dy * b.dy;
    final c2 = c.dx * c.dx + c.dy * c.dy;
    final ux =
        (a2 * (b.dy - c.dy) + b2 * (c.dy - a.dy) + c2 * (a.dy - b.dy)) / d;
    final uy =
        (a2 * (c.dx - b.dx) + b2 * (a.dx - c.dx) + c2 * (b.dx - a.dx)) / d;
    return Offset(ux, uy);
  }

  void _drawPerpTick(Canvas canvas, Offset mid, Offset edgeDir) {
    if (edgeDir.distance < 1) return;
    final u = edgeDir / edgeDir.distance;
    final n = Offset(-u.dy, u.dx);
    final p1 = mid + n * 7;
    final p2 = mid - n * 7;
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = Colors.white54
        ..strokeWidth = 1.6,
    );
  }

  /// 내심 I: 각의 이등분선 + 내접원
  ///
  /// labels[0] 모드: def | bisectors | incircle | distance | angle | tangents | parallel | bothCenters
  /// 정답 문구(항상 내부, 세 각의 이등분선, r 등식)는 그리지 않는다.
  void _drawIncenter(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.firstWhere(
      (l) => l != 'legend' && !RegExp(r'^t\d$').hasMatch(l),
      orElse: () => 'def',
    );
    final showLegend = extras.labels.contains('legend');
    if (mode == 'tangents' || mode == 'parallel' || mode == 'bothCenters') {
      _drawIncenterMarks(canvas, size, mode);
      return;
    }
    final a = Offset(size.width * 0.2, size.height * 0.8);
    final b = Offset(size.width * 0.8, size.height * 0.8);
    final c = Offset(size.width * 0.42, size.height * 0.18);
    final i = _incenterOf(a, b, c);
    final r = _distPointToSegment(i, a, b);

    final tri = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(a, b, tri)
      ..drawLine(b, c, tri)
      ..drawLine(c, a, tri);

    final showBisectors =
        mode == 'def' ||
        mode == 'bisectors' ||
        mode == 'angle' ||
        extras.labels.isEmpty;
    if (showBisectors) {
      final dash = Colors.lightBlueAccent.withValues(alpha: 0.9);
      _drawDashedLine(canvas, a, i, dash);
      _drawDashedLine(canvas, b, i, dash);
      _drawDashedLine(canvas, c, i, dash);
    }

    final showCircle =
        mode == 'def' ||
        mode == 'incircle' ||
        mode == 'distance' ||
        extras.labels.isEmpty;
    if (showCircle) {
      canvas.drawCircle(
        i,
        r,
        Paint()
          ..color = Colors.lightGreenAccent.withValues(alpha: 0.15)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        i,
        r,
        Paint()
          ..color = Colors.lightGreenAccent
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }

    final feet = <Offset>[
      _projectOnSegment(i, a, b),
      _projectOnSegment(i, b, c),
      _projectOnSegment(i, c, a),
    ];
    final showAllFeet = mode == 'distance';
    if (showAllFeet) {
      for (var idx = 0; idx < feet.length; idx++) {
        final foot = feet[idx];
        _drawDashedLine(canvas, i, foot, Colors.white54);
        final along = idx == 0 ? a : (idx == 1 ? b : c);
        _drawRightAngleMarkSmall(canvas, foot, along, i);
        canvas.drawCircle(foot, 3, Paint()..color = Colors.lightGreenAccent);
      }
    } else if (mode == 'def' || mode == 'incircle' || extras.labels.isEmpty) {
      final foot = feet.first;
      _drawDashedLine(canvas, i, foot, Colors.white54);
      _drawRightAngleMarkSmall(canvas, foot, a, i);
    }

    canvas.drawCircle(i, 4.5, Paint()..color = Colors.lightGreenAccent);
    for (final p in [a, b, c]) {
      canvas.drawCircle(p, 3.2, Paint()..color = Colors.white70);
    }
    _text(canvas, 'A', a + const Offset(-14, 8), Colors.amberAccent);
    _text(canvas, 'B', b + const Offset(6, 8), Colors.amberAccent);
    _text(canvas, 'C', c + const Offset(-6, -16), Colors.amberAccent);
    _text(canvas, 'I', i + const Offset(8, -12), Colors.lightGreenAccent);

    final angles = extras.markedAngles;
    if (angles.isNotEmpty && angles[0].isNotEmpty) {
      _drawMarkedAngleAt(canvas, a, b, c, angles[0]);
    }
    if (angles.length > 1 && angles[1].isNotEmpty) {
      _drawMarkedAngleAt(canvas, b, a, c, angles[1]);
    }
    if (angles.length > 2 && angles[2].isNotEmpty) {
      _drawMarkedAngleAt(canvas, c, a, b, angles[2]);
    }
    if (angles.length > 3 && angles[3].isNotEmpty) {
      _text(
        canvas,
        angles[3],
        i + const Offset(-28, 10),
        Colors.lightGreenAccent,
      );
    }

    // 이론 그림만. 문제의 반지름 숫자(markedSides)와 구하는 각은 찍지 않는다.
    // markedAngles[3]은 주어진 ∠AIB이며, 구하는 ∠C로 바꾸지 않는다.
    if (showLegend && extras.highlightOption == null) {
      _text(
        canvas,
        '변까지 거리 = r',
        Offset(size.width * 0.28, size.height * 0.92),
        Colors.white54,
        fontSize: 11,
      );
    }
  }

  /// 접점 D·E·F, BC에 평행한 DE, 이등변의 대칭축 위 O·I.
  void _drawIncenterMarks(Canvas canvas, Size size, String mode) {
    final a = Offset(size.width * 0.5, size.height * 0.16);
    final b = Offset(size.width * 0.18, size.height * 0.82);
    final c = Offset(size.width * 0.82, size.height * 0.82);
    final tri = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(a, b, tri)
      ..drawLine(b, c, tri)
      ..drawLine(c, a, tri);
    final i = _incenterOf(a, b, c);
    if (mode == 'tangents' || mode == 'parallel') {
      final radius = _distPointToSegment(i, b, c);
      canvas.drawCircle(
        i,
        radius,
        Paint()
          ..color = Colors.lightGreenAccent
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
    if (mode == 'tangents') {
      final d = _projectOnSegment(i, a, b);
      final e = _projectOnSegment(i, b, c);
      final f = _projectOnSegment(i, c, a);
      final dot = Paint()..color = Colors.lightGreenAccent;
      for (final point in [d, e, f]) {
        canvas.drawCircle(point, 3, dot);
      }
      _text(canvas, 'D', d + const Offset(-14, -2), Colors.white70);
      _text(canvas, 'E', e + const Offset(-4, 8), Colors.white70);
      _text(canvas, 'F', f + const Offset(6, -2), Colors.white70);
    }
    if (mode == 'parallel') {
      final left = _crossAtHeight(a, b, i.dy);
      final right = _crossAtHeight(a, c, i.dy);
      canvas.drawLine(
        left,
        right,
        Paint()
          ..color = Colors.lightBlueAccent
          ..strokeWidth = 2,
      );
      _text(canvas, 'D', left + const Offset(-14, -2), Colors.lightBlueAccent);
      _text(canvas, 'E', right + const Offset(6, -2), Colors.lightBlueAccent);
    }
    if (mode == 'bothCenters') {
      final o = _circumcenterOf(a, b, c);
      canvas.drawLine(
        a,
        Offset(a.dx, b.dy),
        Paint()
          ..color = Colors.white24
          ..strokeWidth = 1.2,
      );
      if (o != null) {
        canvas.drawCircle(o, 4.5, Paint()..color = Colors.orangeAccent);
        _text(canvas, 'O', o + const Offset(8, -14), Colors.orangeAccent);
      }
    }
    canvas.drawCircle(i, 4.5, Paint()..color = Colors.lightGreenAccent);
    _text(canvas, 'A', a + const Offset(-6, -16), Colors.amberAccent);
    _text(canvas, 'B', b + const Offset(-14, 6), Colors.amberAccent);
    _text(canvas, 'C', c + const Offset(6, 6), Colors.amberAccent);
    _text(canvas, 'I', i + const Offset(8, -12), Colors.lightGreenAccent);
  }

  Offset _crossAtHeight(Offset top, Offset bottom, double y) {
    final t = (y - top.dy) / (bottom.dy - top.dy);
    return Offset(top.dx + (bottom.dx - top.dx) * t, y);
  }

  Offset _incenterOf(Offset a, Offset b, Offset c) {
    final la = (b - c).distance;
    final lb = (a - c).distance;
    final lc = (a - b).distance;
    final p = la + lb + lc;
    if (p < 1e-6) return a;
    return Offset(
      (la * a.dx + lb * b.dx + lc * c.dx) / p,
      (la * a.dy + lb * b.dy + lc * c.dy) / p,
    );
  }

  double _distPointToSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final t =
        ((p - a).dx * ab.dx + (p - a).dy * ab.dy) /
        (ab.dx * ab.dx + ab.dy * ab.dy).clamp(1e-9, double.infinity);
    final proj = a + ab * t.clamp(0.0, 1.0);
    return (p - proj).distance;
  }

  Offset _projectOnSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final t =
        ((p - a).dx * ab.dx + (p - a).dy * ab.dy) /
        (ab.dx * ab.dx + ab.dy * ab.dy).clamp(1e-9, double.infinity);
    return a + ab * t.clamp(0.0, 1.0);
  }

  void _drawRightAngleMarkSmall(
    Canvas canvas,
    Offset corner,
    Offset alongEdge,
    Offset alongAlt, {
    double size = 8,
  }) {
    final e = alongEdge - corner;
    final n = alongAlt - corner;
    if (e.distance < 1 || n.distance < 1) return;
    final ue = e / e.distance;
    final un = n / n.distance;
    final s = size;
    final p1 = corner + ue * s;
    final p2 = p1 + un * s;
    final p3 = corner + un * s;
    final paint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(p1, p2, paint)
      ..drawLine(p2, p3, paint);
  }

  void _drawMiddleQuadrilateral(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty
        ? extras.labels.first
        : 'parallelogram';
    switch (mode) {
      case 'trapezoidEF':
        _drawTrapezoidEF(canvas, size);
      case 'polygon':
        _drawRegularPolygonSketch(canvas, size);
      case 'rectangle':
        _drawLabeledQuad(
          canvas,
          size,
          skew: 0,
          squareLike: false,
          color: Colors.lightBlueAccent,
          name: '직사각형',
          withRightAngles: true,
        );
      case 'rhombus':
        _drawRhombusSketch(canvas, size);
      case 'square':
        _drawLabeledQuad(
          canvas,
          size,
          skew: 0,
          squareLike: true,
          color: Colors.amberAccent,
          name: '정사각형',
          withRightAngles: true,
          equalSides: true,
        );
      case 'trapezoid':
        _drawTrapezoidLabeled(canvas, size);
      case 'diagonals':
        _drawParallelogramWithDiagonals(canvas, size);
      case 'diagonalComparison':
        _drawDiagonalComparison(canvas, size);
      case 'condition':
        _drawLabeledQuad(
          canvas,
          size,
          skew: 0.18,
          squareLike: false,
          color: Colors.lightGreenAccent,
          name: '평행사변형?',
        );
      default: // parallelogram
        _drawLabeledQuad(
          canvas,
          size,
          skew: 0.2,
          squareLike: false,
          color: Colors.lightGreenAccent,
          name: '평행사변형',
          oppositeEqual: true,
        );
    }
  }

  void _drawRegularPolygonSketch(Canvas canvas, Size size) {
    final n =
        int.tryParse(extras.labels.length > 1 ? extras.labels[1] : '') ?? 6;
    final sides = n.clamp(3, 12);
    final c = Offset(size.width * 0.5, size.height * 0.52);
    final r = math.min(size.width, size.height) * 0.34;
    final path = Path();
    for (var i = 0; i < sides; i++) {
      final ang = -math.pi / 2 + 2 * math.pi * i / sides;
      final p = Offset(c.dx + r * math.cos(ang), c.dy + r * math.sin(ang));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.1)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawLabeledQuad(
    Canvas canvas,
    Size size, {
    required double skew,
    required bool squareLike,
    required Color color,
    required String name,
    bool withRightAngles = false,
    bool equalSides = false,
    bool oppositeEqual = false,
  }) {
    final w = size.width * (squareLike ? 0.42 : 0.52);
    final h = squareLike ? w : size.height * 0.42;
    final left = (size.width - w) / 2 - skew * w * 0.15;
    final top = (size.height - h) / 2;
    final sk = w * skew;
    final a = Offset(
      left + sk,
      top,
    ); // D top-left in ABCD naming → A top-left-ish
    final b = Offset(left + w + sk, top);
    final c = Offset(left + w, top + h);
    final d = Offset(left, top + h);
    // 표준 ABCD: A 좌하, B 우하, C 우상, D 좌상
    final A = d;
    final B = c;
    final C = b;
    final D = a;
    _drawPolygon(canvas, [A, B, C, D], color);
    _text(canvas, 'A', A + const Offset(-14, 6), Colors.white70);
    _text(canvas, 'B', B + const Offset(6, 6), Colors.white70);
    _text(canvas, 'C', C + const Offset(6, -14), Colors.white70);
    _text(canvas, 'D', D + const Offset(-14, -14), Colors.white70);
    if (withRightAngles) {
      _drawRightAngleMarkSmall(canvas, A, B, D);
      _drawRightAngleMarkSmall(canvas, B, A, C);
    }
    if (equalSides || oppositeEqual) {
      _drawTick(canvas, A, B);
      _drawTick(canvas, C, D);
      if (equalSides) {
        _drawTick(canvas, B, C);
        _drawTick(canvas, D, A);
      } else if (oppositeEqual) {
        _drawDoubleTick(canvas, B, C);
        _drawDoubleTick(canvas, D, A);
      }
    }
    final sides = extras.markedSides;
    if (sides.isNotEmpty && sides[0].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        A,
        B,
        sides[0],
        const Offset(0, 14),
        Colors.amberAccent,
      );
    }
    if (sides.length > 1 && sides[1].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        B,
        C,
        sides[1],
        const Offset(16, 0),
        Colors.lightGreenAccent,
      );
    }
    if (extras.showHeightLine && sides.length > 2 && sides[2].isNotEmpty) {
      final foot = Offset(D.dx + (C.dx - D.dx) * 0.35, A.dy);
      final topPt = Offset(foot.dx, D.dy);
      _drawDashedLine(canvas, topPt, foot, Colors.white70);
      _text(
        canvas,
        sides[2],
        Offset(foot.dx + 6, (topPt.dy + foot.dy) / 2),
        Colors.white70,
      );
    }
    _text(
      canvas,
      name,
      Offset(size.width * 0.5 - 30, size.height * 0.9),
      Colors.white54,
      fontSize: 11,
    );
  }

  void _drawDoubleTick(Canvas canvas, Offset p, Offset q) {
    _drawTick(canvas, p, q);
    final mid = Offset((p.dx + q.dx) / 2, (p.dy + q.dy) / 2);
    final dir = q - p;
    if (dir.distance < 1) return;
    final u = dir / dir.distance;
    final n = Offset(-u.dy, u.dx);
    final m2 = mid + u * 5;
    canvas.drawLine(
      m2 + n * 5,
      m2 - n * 5,
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 1.6,
    );
  }

  void _drawRhombusSketch(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final A = Offset(c.dx - size.width * 0.28, c.dy);
    final B = Offset(c.dx, c.dy + size.height * 0.28);
    final C = Offset(c.dx + size.width * 0.28, c.dy);
    final D = Offset(c.dx, c.dy - size.height * 0.28);
    _drawPolygon(canvas, [A, B, C, D], Colors.lightGreenAccent);
    _drawTick(canvas, A, B);
    _drawTick(canvas, B, C);
    _drawTick(canvas, C, D);
    _drawTick(canvas, D, A);
    _text(canvas, 'A', A + const Offset(-16, -4), Colors.white70);
    _text(canvas, 'B', B + const Offset(-4, 8), Colors.white70);
    _text(canvas, 'C', C + const Offset(6, -4), Colors.white70);
    _text(canvas, 'D', D + const Offset(-4, -16), Colors.white70);
    _text(
      canvas,
      '마름모',
      Offset(size.width * 0.42, size.height * 0.9),
      Colors.white54,
      fontSize: 11,
    );
  }

  void _drawTrapezoidLabeled(Canvas canvas, Size size) {
    final bottomW = size.width * 0.62;
    final topW = bottomW * 0.5;
    final h = size.height * 0.42;
    final left = (size.width - bottomW) / 2;
    final top = (size.height - h) / 2;
    final topLeft = left + (bottomW - topW) / 2;
    final A = Offset(left, top + h);
    final B = Offset(left + bottomW, top + h);
    final C = Offset(topLeft + topW, top);
    final D = Offset(topLeft, top);
    _drawPolygon(canvas, [A, B, C, D], Colors.amberAccent);
    // 평행 표시 (윗변·아랫변)
    _drawParallelMarks(canvas, A, B, Colors.lightBlueAccent);
    _drawParallelMarks(canvas, D, C, Colors.lightBlueAccent);
    _text(canvas, 'A', A + const Offset(-12, 6), Colors.white70);
    _text(canvas, 'B', B + const Offset(4, 6), Colors.white70);
    _text(canvas, 'C', C + const Offset(4, -14), Colors.white70);
    _text(canvas, 'D', D + const Offset(-14, -14), Colors.white70);
    _text(
      canvas,
      '사다리꼴 (한 쌍 평행)',
      Offset(size.width * 0.28, size.height * 0.9),
      Colors.white54,
      fontSize: 11,
    );
  }

  void _drawParallelMarks(Canvas canvas, Offset p, Offset q, Color color) {
    final mid = Offset((p.dx + q.dx) / 2, (p.dy + q.dy) / 2);
    final dir = q - p;
    if (dir.distance < 1) return;
    final u = dir / dir.distance;
    final n = Offset(-u.dy, u.dx);
    final a = mid - u * 6 + n * 5;
    final b = mid + u * 6 + n * 5;
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = 1.8,
    );
  }

  void _drawDiagonalComparison(Canvas canvas, Size size) {
    final known = extras.markedSides;
    if (known.isEmpty) return;
    final h = double.tryParse(known[0]) ?? 1.0;
    final b = known.length > 1 ? double.tryParse(known[1]) ?? h : h;
    final d = known.length > 2 ? double.tryParse(known[2]) ?? h : h;
    final unit = math.min(size.width * .30 / h, size.height * .31 / math.max(b, d));
    final o = Offset(size.width * .50, size.height * .47 + (b - d) * unit / 2);
    final a = o - Offset(h * unit, 0);
    final c = o + Offset(h * unit, 0);
    final bPoint = o - Offset(0, b * unit);
    final dPoint = o + Offset(0, d * unit);
    _drawPolygon(canvas, [a, bPoint, c, dPoint], Colors.lightGreenAccent);
    final diag = Paint()..color = Colors.lightBlueAccent..strokeWidth = 2;
    canvas.drawLine(a, c, diag);
    canvas.drawLine(bPoint, dPoint, diag);
    canvas.drawPath(
      Path()..moveTo(o.dx - 8, o.dy)..lineTo(o.dx - 8, o.dy - 8)..lineTo(o.dx, o.dy - 8),
      diag..style = PaintingStyle.stroke,
    );
    _text(canvas, 'A', a + const Offset(-17, -8), Colors.white);
    _text(canvas, 'B', bPoint + const Offset(6, -12), Colors.white);
    _text(canvas, 'C', c + const Offset(6, -8), Colors.white);
    _text(canvas, 'D', dPoint + const Offset(6, 1), Colors.white);
    _text(canvas, 'O', o + const Offset(5, 3), Colors.amberAccent);
    _labelAtMidpoint(canvas, a, o, known[0], const Offset(-9, 5), Colors.amberAccent);
    _labelAtMidpoint(canvas, o, c, known[0], const Offset(-5, 5), Colors.amberAccent);
    if (known.length > 2) {
      _labelAtMidpoint(canvas, bPoint, o, known[1], const Offset(6, -9), Colors.amberAccent);
      _labelAtMidpoint(canvas, o, dPoint, known[2], const Offset(6, -3), Colors.amberAccent);
    }
    _text(canvas, '개략도 · 단위 cm', Offset(size.width * .30, size.height * .89), Colors.white70, fontSize: 11);
  }

  void _drawParallelogramWithDiagonals(Canvas canvas, Size size) {
    final w = size.width * 0.52;
    final h = size.height * 0.42;
    final left = size.width * 0.2;
    final top = size.height * 0.28;
    final sk = w * 0.2;
    final D = Offset(left + sk, top);
    final C = Offset(left + w + sk, top);
    final B = Offset(left + w, top + h);
    final A = Offset(left, top + h);
    _drawPolygon(canvas, [A, B, C, D], Colors.lightGreenAccent);
    final diag = Paint()
      ..color = Colors.lightBlueAccent
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(A, C, diag)
      ..drawLine(B, D, diag);
    final o = Offset((A.dx + C.dx) / 2, (A.dy + C.dy) / 2);
    canvas.drawCircle(o, 4, Paint()..color = Colors.amberAccent);
    _text(canvas, 'A', A + const Offset(-14, 6), Colors.white70);
    _text(canvas, 'B', B + const Offset(6, 6), Colors.white70);
    _text(canvas, 'C', C + const Offset(6, -14), Colors.white70);
    _text(canvas, 'D', D + const Offset(-14, -14), Colors.white70);
    _text(canvas, 'M', o + const Offset(6, -12), Colors.amberAccent);
    final half = extras.markedSides.isNotEmpty ? extras.markedSides[0] : '';
    if (half.isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        A,
        o,
        half,
        const Offset(-18, -4),
        Colors.amberAccent,
      );
    }
    _text(
      canvas,
      '대각선 이등분',
      Offset(size.width * 0.34, size.height * 0.9),
      Colors.white54,
      fontSize: 11,
    );
  }

  void _drawMiddleCircleProperty(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'inscribed';
    switch (mode) {
      case 'chord':
        _drawCircleChord(canvas, size);
      case 'tangent':
        _drawCircleTangentRadius(canvas, size);
      case 'cyclic':
        _drawCyclicQuad(canvas, size);
      case 'twoTangents':
        _drawTwoTangents(canvas, size);
      case 'partChord':
      case 'partArc':
      case 'partSecant':
      case 'partSegment':
      case 'partCircumference':
      case 'partInscribed':
        _drawCirclePart(canvas, size);
      default:
        _drawCircleAngles(canvas, size, paint);
    }
  }

  /// 화면 좌표: 0°는 오른쪽, 각이 늘면 시계 방향. 30°~150°는 아래쪽 짧은 호.
  /// 이름 글자는 이론 그림만. 문제(highlightOption)에는 찍지 않는다.
  void _drawCirclePart(Canvas canvas, Size size) {
    final mode = extras.labels.isNotEmpty ? extras.labels.first : '';
    final o = Offset(size.width * 0.5, size.height * 0.46);
    final r = math.min(size.width, size.height) * 0.32;
    final showName = extras.highlightOption == null;
    final ring = Paint()
      ..color = mode == 'partCircumference'
          ? Colors.amberAccent
          : Colors.lightBlueAccent
      ..strokeWidth = mode == 'partCircumference' ? 4.4 : 2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(o, r, ring);

    Offset onCircle(double deg) {
      final rad = deg * math.pi / 180;
      return Offset(o.dx + r * math.cos(rad), o.dy + r * math.sin(rad));
    }

    final a = onCircle(150);
    final b = onCircle(30);
    final c = onCircle(270);
    final arcRect = Rect.fromCircle(center: o, radius: r);
    const arcStart = 30 * math.pi / 180;
    const arcSweep = 120 * math.pi / 180;
    final amber = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke;

    void dot(Offset p) {
      canvas.drawCircle(p, 3.6, Paint()..color = Colors.amberAccent);
    }

    void caption(String text) {
      if (!showName) return;
      _text(
        canvas,
        text,
        Offset(size.width * 0.42, size.height * 0.9),
        Colors.white70,
        fontSize: 13,
      );
    }

    switch (mode) {
      case 'partChord':
        canvas.drawLine(a, b, amber);
        dot(a);
        dot(b);
        _text(canvas, 'A', a + const Offset(-16, 2), Colors.amberAccent);
        _text(canvas, 'B', b + const Offset(8, 2), Colors.amberAccent);
        caption('현');
      case 'partArc':
        canvas.drawArc(
          arcRect,
          arcStart,
          arcSweep,
          false,
          Paint()
            ..color = Colors.amberAccent
            ..strokeWidth = 4.6
            ..style = PaintingStyle.stroke,
        );
        dot(a);
        dot(b);
        _text(canvas, 'A', a + const Offset(-16, 2), Colors.amberAccent);
        _text(canvas, 'B', b + const Offset(8, 2), Colors.amberAccent);
        caption('호');
      case 'partSecant':
        final dir = b - a;
        final unit = dir / dir.distance;
        final extra = r * 0.95;
        canvas.drawLine(a - unit * extra, b + unit * extra, amber);
        dot(a);
        dot(b);
        _text(canvas, 'A', a + const Offset(-16, -16), Colors.amberAccent);
        _text(canvas, 'B', b + const Offset(8, -16), Colors.amberAccent);
        caption('할선');
      case 'partSegment':
        final bow = Path()
          ..moveTo(b.dx, b.dy)
          ..arcTo(arcRect, arcStart, arcSweep, false)
          ..close();
        canvas.drawPath(
          bow,
          Paint()
            ..color = Colors.amber.withValues(alpha: 0.38)
            ..style = PaintingStyle.fill,
        );
        canvas.drawLine(a, b, amber);
        canvas.drawArc(arcRect, arcStart, arcSweep, false, amber);
        dot(a);
        dot(b);
        _text(canvas, 'A', a + const Offset(-16, -16), Colors.amberAccent);
        _text(canvas, 'B', b + const Offset(8, -16), Colors.amberAccent);
        caption('활꼴');
      case 'partCircumference':
        caption('원주');
      case 'partInscribed':
        canvas
          ..drawLine(c, a, amber)
          ..drawLine(c, b, amber);
        _drawAngleArcBetween(
          canvas,
          c,
          a,
          b,
          radius: r * 0.28,
          color: Colors.amberAccent,
        );
        dot(a);
        dot(b);
        dot(c);
        _text(canvas, 'A', a + const Offset(-16, 2), Colors.amberAccent);
        _text(canvas, 'B', b + const Offset(8, 2), Colors.amberAccent);
        _text(canvas, 'C', c + const Offset(-6, -16), Colors.amberAccent);
        caption('원주각');
    }

    canvas.drawCircle(o, 3.2, Paint()..color = Colors.white);
    _text(canvas, 'O', o + const Offset(8, -4), Colors.white);
  }

  void _drawCircleChord(Canvas canvas, Size size) {
    final o = Offset(size.width * 0.5, size.height * 0.48);
    final r = math.min(size.width, size.height) * 0.34;
    canvas.drawCircle(
      o,
      r,
      Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    final a = Offset(o.dx - r * 0.72, o.dy + r * 0.35);
    final b = Offset(o.dx + r * 0.72, o.dy + r * 0.35);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.4,
    );
    final m = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    _drawDashedLine(canvas, o, m, Colors.lightGreenAccent);
    _drawRightAngleMarkSmall(canvas, m, b, o);
    canvas.drawCircle(o, 4, Paint()..color = Colors.white);
    canvas.drawCircle(m, 3.5, Paint()..color = Colors.lightGreenAccent);
    _text(canvas, 'O', o + const Offset(6, -12), Colors.white);
    _text(canvas, 'A', a + const Offset(-16, 6), Colors.amberAccent);
    _text(canvas, 'B', b + const Offset(6, 6), Colors.amberAccent);
    _text(canvas, 'M', m + const Offset(6, 8), Colors.lightGreenAccent);
    _text(
      canvas,
      'OM ⊥ AB, AM=MB',
      Offset(size.width * 0.28, size.height * 0.9),
      Colors.white54,
      fontSize: 11,
    );
  }

  void _drawCircleTangentRadius(Canvas canvas, Size size) {
    final o = Offset(size.width * 0.42, size.height * 0.52);
    final r = math.min(size.width, size.height) * 0.3;
    canvas.drawCircle(
      o,
      r,
      Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    // 접점 T (오른쪽)
    final t = Offset(o.dx + r, o.dy);
    final tangentLen = r * 1.15;
    final p1 = Offset(t.dx, t.dy - tangentLen);
    final p2 = Offset(t.dx, t.dy + tangentLen);
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.4,
    );
    canvas.drawLine(
      o,
      t,
      Paint()
        ..color = Colors.lightGreenAccent
        ..strokeWidth = 2.2,
    );
    _drawRightAngleMarkSmall(canvas, t, o, p1);
    canvas.drawCircle(o, 4, Paint()..color = Colors.white);
    canvas.drawCircle(t, 4, Paint()..color = Colors.amberAccent);
    _text(canvas, 'O', o + const Offset(-18, -8), Colors.white);
    _text(canvas, 'T', t + const Offset(8, -6), Colors.amberAccent);
    _text(
      canvas,
      '접선 ⊥ 반지름',
      Offset(size.width * 0.3, size.height * 0.9),
      Colors.white54,
      fontSize: 11,
    );
  }

  void _drawCyclicQuad(Canvas canvas, Size size) {
    final o = Offset(size.width * 0.5, size.height * 0.5);
    final r = math.min(size.width, size.height) * 0.34;
    canvas.drawCircle(
      o,
      r,
      Paint()
        ..color = Colors.white24
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    final angles = [-0.9, 0.5, 2.2, 3.6];
    final pts = [
      for (final ang in angles)
        Offset(o.dx + r * math.cos(ang), o.dy + r * math.sin(ang)),
    ];
    _drawPolygon(canvas, pts, Colors.amberAccent);
    _text(canvas, 'A', pts[0] + const Offset(-14, -4), Colors.white70);
    _text(canvas, 'B', pts[1] + const Offset(4, -8), Colors.white70);
    _text(canvas, 'C', pts[2] + const Offset(4, 4), Colors.white70);
    _text(canvas, 'D', pts[3] + const Offset(-14, 4), Colors.white70);
    final angA = extras.markedAngles.isNotEmpty ? extras.markedAngles[0] : '';
    if (angA.isNotEmpty) {
      _text(canvas, angA, pts[0] + const Offset(8, 8), Colors.lightGreenAccent);
    }
    _text(
      canvas,
      '내접사각형 ∠A+∠C=180°',
      Offset(size.width * 0.22, size.height * 0.9),
      Colors.white54,
      fontSize: 11,
    );
  }

  void _drawTwoTangents(Canvas canvas, Size size) {
    final o = Offset(size.width * 0.42, size.height * 0.55);
    final r = math.min(size.width, size.height) * 0.28;
    canvas.drawCircle(
      o,
      r,
      Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    final p = Offset(size.width * 0.82, size.height * 0.32);
    // 접점 근사 (시각용)
    final t1 = Offset(o.dx + r * 0.55, o.dy - r * 0.82);
    final t2 = Offset(o.dx + r * 0.85, o.dy + r * 0.45);
    final tanPaint = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2.2;
    canvas
      ..drawLine(p, t1, tanPaint)
      ..drawLine(p, t2, tanPaint)
      ..drawLine(
        o,
        t1,
        Paint()
          ..color = Colors.lightGreenAccent
          ..strokeWidth = 1.6,
      )
      ..drawLine(
        o,
        t2,
        Paint()
          ..color = Colors.lightGreenAccent
          ..strokeWidth = 1.6,
      );
    _drawRightAngleMarkSmall(canvas, t1, o, p);
    _drawRightAngleMarkSmall(canvas, t2, o, p);
    canvas.drawCircle(o, 3.5, Paint()..color = Colors.white);
    canvas.drawCircle(p, 4, Paint()..color = Colors.amberAccent);
    canvas.drawCircle(t1, 3.5, Paint()..color = Colors.lightGreenAccent);
    canvas.drawCircle(t2, 3.5, Paint()..color = Colors.lightGreenAccent);
    _text(canvas, 'O', o + const Offset(-16, -6), Colors.white);
    _text(canvas, 'P', p + const Offset(6, -8), Colors.amberAccent);
    _text(canvas, 'T₁', t1 + const Offset(-18, -12), Colors.lightGreenAccent);
    _text(canvas, 'T₂', t2 + const Offset(4, 4), Colors.lightGreenAccent);
    final len = extras.markedSides.isNotEmpty ? extras.markedSides[0] : '';
    if (len.isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        p,
        t1,
        len,
        const Offset(-10, -12),
        Colors.amberAccent,
      );
      _labelAtMidpoint(
        canvas,
        p,
        t2,
        len,
        const Offset(8, 4),
        Colors.amberAccent,
      );
    }
    _text(
      canvas,
      'PT₁ = PT₂',
      Offset(size.width * 0.36, size.height * 0.9),
      Colors.white54,
      fontSize: 11,
    );
  }

  void _drawMiddleSolid(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'prism';
    switch (mode) {
      case 'pyramid':
      case 'triPyramid':
      case 'sqPyramid':
        _drawPyramidSketch(canvas, size);
      case 'cylinder':
        _drawCylinderSketch(canvas, size);
      case 'hollowCylinder':
        _drawHollowCylinderSketch(canvas, size);
      case 'cylinderCone':
        _drawCylinderConeSketch(canvas, size);
      case 'waterTransfer':
        _drawWaterTransferSketch(canvas, size);
      case 'rectangleRotation':
        _drawRectangleRotationSketch(canvas, size);
      case 'cutSolid':
        _drawCutSolidSketch(canvas, size);
      case 'cone':
        _drawConeSketch(canvas, size);
      case 'coneRatio':
        _drawConeRatioPair(canvas, size);
      case 'sphere':
        _drawSphereSketch(canvas, size);
      case 'triPrism':
      case 'triangular':
        _drawTriangularPrism(canvas, size, paint);
      case 'triNet':
        _drawTriangularPrismNet(canvas, size);
      default:
        _drawRectangularPrism(canvas, size, paint);
    }
  }

  /// 삼각기둥 전개도. 직사각형 옆면 3장과 그 가운데에 붙은 삼각형 밑면 2장.
  void _drawTriangularPrismNet(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final left = w * 0.16;
    final right = w * 0.84;
    final top = h * 0.40;
    final bottom = h * 0.62;
    final span = right - left;
    final x1 = left + span / 3;
    final x2 = left + span * 2 / 3;
    final mid = (left + right) / 2;
    final triH = h * 0.16;
    final apexTop = Offset(mid, top - triH);
    final apexBot = Offset(mid, bottom + triH);
    final stroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final sideFill = Paint()
      ..color = Colors.amberAccent.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;
    final baseFill = Paint()
      ..color = Colors.lightBlueAccent.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), sideFill);
    canvas.drawPath(
      Path()
        ..moveTo(x1, top)
        ..lineTo(x2, top)
        ..lineTo(apexTop.dx, apexTop.dy)
        ..close(),
      baseFill,
    );
    canvas.drawPath(
      Path()
        ..moveTo(x1, bottom)
        ..lineTo(x2, bottom)
        ..lineTo(apexBot.dx, apexBot.dy)
        ..close(),
      baseFill,
    );
    canvas
      ..drawRect(Rect.fromLTRB(left, top, right, bottom), stroke)
      ..drawLine(Offset(x1, top), Offset(x1, bottom), stroke)
      ..drawLine(Offset(x2, top), Offset(x2, bottom), stroke)
      ..drawLine(Offset(x1, top), apexTop, stroke)
      ..drawLine(Offset(x2, top), apexTop, stroke)
      ..drawLine(Offset(x1, bottom), apexBot, stroke)
      ..drawLine(Offset(x2, bottom), apexBot, stroke);
    _text(
      canvas,
      '밑면',
      apexTop + const Offset(-12, -16),
      Colors.lightBlueAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '밑면',
      apexBot + const Offset(-12, 4),
      Colors.lightBlueAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '옆면',
      Offset(left + span / 6 - 12, (top + bottom) / 2 - 6),
      Colors.amberAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '삼각기둥 전개도',
      Offset(w * 0.28, h * 0.92),
      Colors.white70,
      fontSize: 11,
    );
  }

  void _drawPyramidSketch(Canvas canvas, Size size) {
    final a = Offset(size.width * 0.28, size.height * 0.78);
    final b = Offset(size.width * 0.72, size.height * 0.78);
    final c = Offset(size.width * 0.58, size.height * 0.58);
    final d = Offset(size.width * 0.22, size.height * 0.58);
    final apex = Offset(size.width * 0.48, size.height * 0.16);
    final edge = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final hidden = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(a, b, edge)
      ..drawLine(b, c, edge)
      ..drawLine(a, d, edge)
      ..drawLine(d, c, hidden)
      ..drawLine(apex, a, edge)
      ..drawLine(apex, b, edge)
      ..drawLine(apex, c, edge)
      ..drawLine(apex, d, hidden);
    _drawDashedLine(
      canvas,
      apex,
      Offset((a.dx + b.dx + c.dx + d.dx) / 4, (a.dy + b.dy) / 2),
      Colors.lightGreenAccent,
    );
    _text(canvas, 'V', apex + const Offset(-6, -14), Colors.amberAccent);
    final sides = extras.markedSides;
    final hLabel = sides.isNotEmpty ? sides[0] : 'h';
    _text(
      canvas,
      hLabel,
      Offset(size.width * 0.52, size.height * 0.4),
      Colors.lightGreenAccent,
    );
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'pyramid';
    final caption = switch (mode) {
      'triPyramid' => '삼각뿔 (V=⅓×밑넓이×높이)',
      'sqPyramid' => '사각뿔 (V=⅓×밑넓이×높이)',
      _ => '뿔 (V=⅓×밑넓이×높이)',
    };
    // markedSides: [높이] 또는 [높이, 밑면정보…]
    final legend = sides.length >= 2
        ? '높이 ${sides[0]} · ${sides.skip(1).join(' · ')}'
        : (sides.isNotEmpty ? '높이 $hLabel' : '');
    if (legend.isNotEmpty) {
      _text(
        canvas,
        legend,
        Offset(size.width * 0.18, size.height * 0.9),
        Colors.white70,
        fontSize: 10,
      );
    }
    _text(
      canvas,
      caption,
      Offset(size.width * 0.28, size.height * 0.96),
      Colors.white54,
      fontSize: 10,
    );
  }

  void _drawCylinderSketch(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final top = size.height * 0.22;
    final bot = size.height * 0.78;
    final rx = size.width * 0.22;
    final ry = size.height * 0.08;
    final stroke = Paint()
      ..color = Colors.lightBlueAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, top), width: rx * 2, height: ry * 2),
      stroke,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, bot), width: rx * 2, height: ry * 2),
      stroke,
    );
    canvas
      ..drawLine(Offset(cx - rx, top), Offset(cx - rx, bot), stroke)
      ..drawLine(Offset(cx + rx, top), Offset(cx + rx, bot), stroke);
    _drawDashedLine(
      canvas,
      Offset(cx - rx, bot),
      Offset(cx + rx, bot),
      Colors.white38,
    );
    _drawDashedLine(
      canvas,
      Offset(cx, top),
      Offset(cx, bot),
      Colors.lightGreenAccent,
    );
    final sides = extras.markedSides;
    final rLabel = sides.isNotEmpty ? sides[0] : 'r';
    final hLabel = sides.length >= 2 ? sides[1] : 'h';
    _text(
      canvas,
      hLabel,
      Offset(cx + 8, (top + bot) / 2),
      Colors.lightGreenAccent,
    );
    _labelAtMidpoint(
      canvas,
      Offset(cx, bot),
      Offset(cx + rx, bot),
      rLabel,
      const Offset(0, 12),
      Colors.amberAccent,
    );
    _text(
      canvas,
      sides.length >= 2 ? '원기둥 · r=$rLabel, h=$hLabel' : '원기둥 (r · h)',
      Offset(size.width * 0.28, size.height * 0.9),
      Colors.white70,
      fontSize: 10,
    );
  }

  void _drawHollowCylinderSketch(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final top = size.height * 0.23;
    final bot = size.height * 0.76;
    final outerRx = size.width * 0.25;
    final innerRx = size.width * 0.11;
    final outerRy = size.height * 0.085;
    final innerRy = outerRy * innerRx / outerRx;
    final outer = Paint()
      ..color = Colors.lightBlueAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    final inner = Paint()
      ..color = Colors.orangeAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(cx, top),
          width: outerRx * 2,
          height: outerRy * 2,
        ),
        outer,
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(cx, top),
          width: innerRx * 2,
          height: innerRy * 2,
        ),
        inner,
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(cx, bot),
          width: outerRx * 2,
          height: outerRy * 2,
        ),
        outer,
      )
      ..drawLine(Offset(cx - outerRx, top), Offset(cx - outerRx, bot), outer)
      ..drawLine(Offset(cx + outerRx, top), Offset(cx + outerRx, bot), outer);
    _drawDashedLine(
      canvas,
      Offset(cx - innerRx, top),
      Offset(cx - innerRx, bot),
      Colors.orangeAccent,
    );
    _drawDashedLine(
      canvas,
      Offset(cx + innerRx, top),
      Offset(cx + innerRx, bot),
      Colors.orangeAccent,
    );
    _drawDashedLine(
      canvas,
      Offset(cx - innerRx, bot),
      Offset(cx + innerRx, bot),
      Colors.orangeAccent.withValues(alpha: 0.65),
    );

    final sides = extras.markedSides;
    final outerLabel = sides.isNotEmpty ? sides[0] : 'R';
    final innerLabel = sides.length >= 2 ? sides[1] : 'r';
    final heightLabel = sides.length >= 3 ? sides[2] : 'h';
    _labelAtMidpoint(
      canvas,
      Offset(cx, bot),
      Offset(cx + outerRx, bot),
      'R=$outerLabel',
      const Offset(0, 13),
      Colors.lightBlueAccent,
    );
    _labelAtMidpoint(
      canvas,
      Offset(cx, top),
      Offset(cx + innerRx, top),
      'r=$innerLabel',
      const Offset(0, -15),
      Colors.orangeAccent,
    );
    _text(
      canvas,
      'h=$heightLabel',
      Offset(cx + outerRx + 10, (top + bot) / 2),
      Colors.lightGreenAccent,
    );
    _text(
      canvas,
      '구멍 뚫린 원기둥 · R=$outerLabel, r=$innerLabel, h=$heightLabel',
      Offset(size.width * 0.16, size.height * 0.91),
      Colors.white70,
      fontSize: 10,
    );
  }

  void _drawCylinderConeSketch(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final apex = Offset(cx, size.height * 0.08);
    final joinY = size.height * 0.45;
    final bot = size.height * 0.80;
    final rx = size.width * 0.22;
    final ry = size.height * 0.065;
    final cylinder = Paint()
      ..color = Colors.lightBlueAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    final cone = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(cx, joinY),
          width: rx * 2,
          height: ry * 2,
        ),
        cylinder,
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(cx, bot), width: rx * 2, height: ry * 2),
        cylinder,
      )
      ..drawLine(Offset(cx - rx, joinY), Offset(cx - rx, bot), cylinder)
      ..drawLine(Offset(cx + rx, joinY), Offset(cx + rx, bot), cylinder)
      ..drawLine(apex, Offset(cx - rx, joinY), cone)
      ..drawLine(apex, Offset(cx + rx, joinY), cone);
    _drawDashedLine(canvas, apex, Offset(cx, joinY), Colors.amberAccent);
    _drawDashedLine(
      canvas,
      Offset(cx, joinY),
      Offset(cx, bot),
      Colors.lightGreenAccent,
    );

    final sides = extras.markedSides;
    final radiusLabel = sides.isNotEmpty ? sides[0] : 'r';
    final cylinderHeight = sides.length >= 2 ? sides[1] : 'h₁';
    final coneHeight = sides.length >= 3 ? sides[2] : 'h₂';
    _labelAtMidpoint(
      canvas,
      Offset(cx, bot),
      Offset(cx + rx, bot),
      'r=$radiusLabel',
      const Offset(0, 12),
      Colors.lightBlueAccent,
    );
    _text(
      canvas,
      '원뿔 h=$coneHeight',
      Offset(cx + 9, (apex.dy + joinY) / 2),
      Colors.amberAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '원기둥 h=$cylinderHeight',
      Offset(cx + 9, (joinY + bot) / 2),
      Colors.lightGreenAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '원기둥 위 원뿔 · 공통 반지름 $radiusLabel',
      Offset(size.width * 0.24, size.height * 0.93),
      Colors.white70,
      fontSize: 10,
    );
  }

  void _drawWaterTransferSketch(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.lightBlueAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final coneStroke = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final top = size.height * 0.30;
    final bot = size.height * 0.74;
    final ry = size.height * 0.055;
    final rx = size.width * 0.13;
    final left = size.width * 0.27;
    final right = size.width * 0.73;

    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(left, top),
          width: rx * 2,
          height: ry * 2,
        ),
        stroke,
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(left, bot),
          width: rx * 2,
          height: ry * 2,
        ),
        stroke,
      )
      ..drawLine(Offset(left - rx, top), Offset(left - rx, bot), stroke)
      ..drawLine(Offset(left + rx, top), Offset(left + rx, bot), stroke)
      ..drawOval(
        Rect.fromCenter(
          center: Offset(right, bot),
          width: rx * 2,
          height: ry * 2,
        ),
        coneStroke,
      )
      ..drawLine(Offset(right, top), Offset(right - rx, bot), coneStroke)
      ..drawLine(Offset(right, top), Offset(right + rx, bot), coneStroke);
    _drawDashedLine(
      canvas,
      Offset(right, top),
      Offset(right, bot),
      Colors.lightGreenAccent,
    );
    _text(
      canvas,
      '원기둥 1개',
      Offset(left - 34, size.height * 0.86),
      Colors.lightBlueAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '=',
      Offset(size.width * 0.48, size.height * 0.50),
      Colors.white,
      fontSize: 20,
    );
    _text(
      canvas,
      '원뿔 3개',
      Offset(right - 30, size.height * 0.86),
      Colors.amberAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '같은 밑면 · 같은 높이',
      Offset(size.width * 0.33, size.height * 0.94),
      Colors.white70,
      fontSize: 10,
    );
  }

  void _drawRectangleRotationSketch(Canvas canvas, Size size) {
    final sides = extras.markedSides;
    final widthLabel = sides.isNotEmpty ? sides[0] : 'a';
    final heightLabel = sides.length >= 2 ? sides[1] : 'b';
    final rect = Rect.fromLTRB(
      size.width * 0.08,
      size.height * 0.25,
      size.width * 0.34,
      size.height * 0.72,
    );
    final rectStroke = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawRect(rect, rectStroke);
    _text(
      canvas,
      '가로 $widthLabel',
      Offset(rect.center.dx - 24, rect.bottom + 10),
      Colors.amberAccent,
      fontSize: 10,
    );
    _text(
      canvas,
      '세로 $heightLabel',
      Offset(rect.left - 2, rect.center.dy),
      Colors.lightGreenAccent,
      fontSize: 10,
    );
    _drawDashedLine(
      canvas,
      Offset(rect.left, rect.top - 12),
      Offset(rect.right, rect.top - 12),
      Colors.white70,
    );
    _text(
      canvas,
      '회전축',
      Offset(rect.center.dx - 20, rect.top - 26),
      Colors.white70,
      fontSize: 10,
    );
    _text(
      canvas,
      '→',
      Offset(size.width * 0.42, size.height * 0.47),
      Colors.white,
      fontSize: 24,
    );

    final cx = size.width * 0.70;
    final top = size.height * 0.27;
    final bot = size.height * 0.72;
    final rx = size.width * 0.15;
    final ry = size.height * 0.06;
    final cylinder = Paint()
      ..color = Colors.lightBlueAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas
      ..drawOval(
        Rect.fromCenter(center: Offset(cx, top), width: rx * 2, height: ry * 2),
        cylinder,
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(cx, bot), width: rx * 2, height: ry * 2),
        cylinder,
      )
      ..drawLine(Offset(cx - rx, top), Offset(cx - rx, bot), cylinder)
      ..drawLine(Offset(cx + rx, top), Offset(cx + rx, bot), cylinder);
    _labelAtMidpoint(
      canvas,
      Offset(cx, bot),
      Offset(cx + rx, bot),
      'r=$heightLabel',
      const Offset(0, 12),
      Colors.amberAccent,
    );
    _text(
      canvas,
      'h=$widthLabel',
      Offset(cx + rx + 4, (top + bot) / 2),
      Colors.lightGreenAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '생기는 원기둥',
      Offset(cx - 38, size.height * 0.88),
      Colors.white70,
      fontSize: 10,
    );
  }

  void _drawCutSolidSketch(Canvas canvas, Size size) {
    final sides = extras.markedSides;
    final widthLabel = sides.isNotEmpty ? sides[0] : 'a';
    final depthLabel = sides.length >= 2 ? sides[1] : 'b';
    final heightLabel = sides.length >= 3 ? sides[2] : 'c';
    final front = Path()
      ..moveTo(size.width * 0.20, size.height * 0.72)
      ..lineTo(size.width * 0.70, size.height * 0.72)
      ..lineTo(size.width * 0.70, size.height * 0.30)
      ..lineTo(size.width * 0.52, size.height * 0.30)
      ..lineTo(size.width * 0.52, size.height * 0.45)
      ..lineTo(size.width * 0.38, size.height * 0.45)
      ..lineTo(size.width * 0.38, size.height * 0.30)
      ..lineTo(size.width * 0.20, size.height * 0.30)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      front,
      Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
    _text(
      canvas,
      '가로 $widthLabel',
      Offset(size.width * 0.39, size.height * 0.79),
      Colors.amberAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '세로 $depthLabel',
      Offset(size.width * 0.70, size.height * 0.76),
      Colors.white70,
      fontSize: 11,
    );
    _text(
      canvas,
      '높이 $heightLabel',
      Offset(size.width * 0.72, size.height * 0.48),
      Colors.lightGreenAccent,
      fontSize: 11,
    );
    _text(
      canvas,
      '작은 직육면체를 잘라 낸 입체',
      Offset(size.width * 0.25, size.height * 0.91),
      Colors.white70,
      fontSize: 10,
    );
  }

  void _drawConeSketch(Canvas canvas, Size size) {
    final apex = Offset(size.width * 0.5, size.height * 0.16);
    final cx = size.width * 0.5;
    final bot = size.height * 0.78;
    final rx = size.width * 0.26;
    final ry = size.height * 0.08;
    final stroke = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, bot), width: rx * 2, height: ry * 2),
      stroke,
    );
    canvas
      ..drawLine(apex, Offset(cx - rx, bot), stroke)
      ..drawLine(apex, Offset(cx + rx, bot), stroke);
    _drawDashedLine(canvas, apex, Offset(cx, bot), Colors.lightGreenAccent);
    final sides = extras.markedSides;
    final rLabel = sides.isNotEmpty ? sides[0] : 'r';
    final hLabel = sides.length >= 2 ? sides[1] : 'h';
    final lLabel = sides.length >= 3 ? sides[2] : '';
    _text(
      canvas,
      hLabel,
      Offset(cx + 8, (apex.dy + bot) / 2),
      Colors.lightGreenAccent,
    );
    _labelAtMidpoint(
      canvas,
      Offset(cx, bot),
      Offset(cx + rx, bot),
      rLabel,
      const Offset(0, 12),
      Colors.amberAccent,
    );
    if (lLabel.isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        apex,
        Offset(cx + rx, bot),
        'ℓ=$lLabel',
        const Offset(8, -4),
        Colors.orangeAccent,
      );
    }
    _text(
      canvas,
      lLabel.isNotEmpty
          ? '원뿔 · r=$rLabel, h=$hLabel, ℓ=$lLabel'
          : '원뿔 · r=$rLabel, h=$hLabel',
      Offset(size.width * 0.22, size.height * 0.9),
      Colors.white70,
      fontSize: 10,
    );
  }

  void _drawSphereSketch(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.48);
    final r = math.min(size.width, size.height) * 0.32;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
    // 적도 타원
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r * 2, height: r * 0.55),
      Paint()
        ..color = Colors.white38
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      c,
      Offset(c.dx + r, c.dy),
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2,
    );
    canvas.drawCircle(c, 3.5, Paint()..color = Colors.white);
    final rLabel = extras.markedSides.isNotEmpty ? extras.markedSides[0] : 'r';
    _text(
      canvas,
      rLabel,
      Offset(c.dx + r * 0.35, c.dy - 14),
      Colors.amberAccent,
    );
    _text(canvas, 'O', c + const Offset(-14, -8), Colors.white70);
    _text(
      canvas,
      '구 (S=4πr², V=(4/3)πr³)',
      Offset(size.width * 0.26, size.height * 0.9),
      Colors.white54,
      fontSize: 11,
    );
  }

  /// 외심과 원주각. A, B, C를 모두 원 위에 두고 삼각형을 닫는다.
  ///
  /// 화면 각: 0°는 오른쪽, 늘어나면 시계 방향. 중심각은 아래쪽 호 AB,
  /// 원주각은 위쪽 점 C. 중심각 180°이면 AB가 지름이고 C의 각은 직각.
  /// 도수 글자와 직각 표시는 이론 그림만. 문제(highlightOption)에는 찍지 않는다.
  void _drawCircleAngles(Canvas canvas, Size size, Paint paint) {
    final center = Offset(size.width * 0.5, size.height * 0.48);
    final radius = math.min(size.width, size.height) * 0.30;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.10)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = paint.strokeWidth
        ..style = PaintingStyle.stroke,
    );

    Offset onCircle(double deg) {
      final rad = deg * math.pi / 180;
      return Offset(
        center.dx + radius * math.cos(rad),
        center.dy + radius * math.sin(rad),
      );
    }

    final thales = extras.centerAngle == 180;
    final showDegrees = extras.highlightOption == null;
    final Offset a;
    final Offset b;
    final Offset c;
    if (thales) {
      a = onCircle(180);
      b = onCircle(0);
      c = onCircle(270);
    } else {
      final theta = (extras.centerAngle ?? 80).clamp(40, 140).toDouble();
      a = onCircle(90 + theta / 2);
      b = onCircle(90 - theta / 2);
      c = onCircle(270);
    }

    final triangle = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();
    canvas.drawPath(
      triangle,
      Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      triangle,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );

    if (!thales) {
      final radiusPaint = Paint()
        ..color = Colors.lightGreenAccent.withValues(alpha: 0.9)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      canvas
        ..drawLine(center, a, radiusPaint)
        ..drawLine(center, b, radiusPaint);
      _drawAngleArcBetween(
        canvas,
        center,
        a,
        b,
        radius: math.max(14, radius * 0.28),
        color: Colors.lightGreenAccent,
      );
    }
    if (!(thales && showDegrees)) {
      _drawAngleArcBetween(
        canvas,
        c,
        a,
        b,
        radius: math.max(12, radius * 0.22),
        color: Colors.amberAccent,
      );
    }
    if (thales && showDegrees) {
      _drawRightAngleMarkSmall(canvas, c, a, b, size: 14);
    }

    for (final p in [a, b, c]) {
      canvas.drawCircle(p, 3.4, Paint()..color = Colors.amberAccent);
    }
    canvas.drawCircle(center, 3.6, Paint()..color = Colors.white);

    void labelOut(String text, Offset point) {
      final dir = point - center;
      final outward = dir.distance < 1
          ? const Offset(0, -1)
          : dir / dir.distance;
      _text(
        canvas,
        text,
        point + outward * 15 + const Offset(-5, -7),
        Colors.amberAccent,
      );
    }

    final names = _extraLabel('pts', 'A,B,C').split(',');
    String nameAt(int i, String f) =>
        i < names.length && names[i].trim().isNotEmpty ? names[i].trim() : f;
    labelOut(nameAt(0, 'A'), a);
    labelOut(nameAt(1, 'B'), b);
    labelOut(nameAt(2, 'C'), c);
    if (names.length >= 4 && !thales) {
      // 같은 호에 대한 두 번째 원주각
      final d = onCircle(222);
      final dPaint = Paint()
        ..color = Colors.orangeAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas
        ..drawLine(d, a, dPaint)
        ..drawLine(d, b, dPaint)
        ..drawCircle(d, 3.4, Paint()..color = Colors.orangeAccent);
      _drawAngleArcBetween(
        canvas,
        d,
        a,
        b,
        radius: math.max(12, radius * 0.22),
        color: Colors.orangeAccent,
      );
      labelOut(nameAt(3, 'D'), d);
    }
    _text(
      canvas,
      'O',
      thales ? center + const Offset(6, -16) : center + const Offset(-16, -6),
      Colors.white,
    );

    if (!showDegrees) return;
    if (extras.centerAngle != null) {
      final pos = thales
          ? center + const Offset(-18, 14)
          : _angleLabelOffset(center, a, b, radius * 0.48);
      _text(
        canvas,
        '${extras.centerAngle}°',
        pos + const Offset(-12, -8),
        Colors.lightGreenAccent,
        fontSize: 11,
      );
    }
    if (extras.inscribedAngle != null) {
      final pos = thales
          ? c + const Offset(16, 18)
          : _angleLabelOffset(c, a, b, radius * 0.42);
      _text(
        canvas,
        '${extras.inscribedAngle}°',
        pos + (thales ? Offset.zero : const Offset(-10, -8)),
        Colors.amberAccent,
        fontSize: 11,
      );
    }
  }

  void _drawTriangle(
    Canvas canvas,
    List<Offset> pts,
    Paint basePaint, {
    required String label,
    required Color color,
  }) {
    final path = Path()
      ..moveTo(pts[0].dx, pts[0].dy)
      ..lineTo(pts[1].dx, pts[1].dy)
      ..lineTo(pts[2].dx, pts[2].dy)
      ..close();
    final fill = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas
      ..drawPath(path, fill)
      ..drawPath(path, stroke);
    _text(
      canvas,
      label,
      Offset((pts[0].dx + pts[2].dx) / 2 - 12, pts[0].dy + 8),
      color,
    );
  }

  void _drawElementarySquare(Canvas canvas, Size size, Paint paint) {
    final side = math.min(size.width, size.height) * 0.48;
    final left = (size.width - side) / 2;
    final top = (size.height - side) / 2;
    final rect = Rect.fromLTWH(left, top, side, side);
    final fill = Paint()
      ..color = Colors.amberAccent.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas
      ..drawRect(rect, fill)
      ..drawRect(rect, paint..color = Colors.amberAccent);
    final sides = extras.markedSides;
    final bl = Offset(left, top + side);
    final br = Offset(left + side, top + side);
    if (sides.isNotEmpty && sides[0].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        bl,
        br,
        sides[0],
        const Offset(0, 14),
        Colors.amberAccent,
      );
    }
    if (sides.length > 1 && sides[1].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        Offset(left, top),
        bl,
        sides[1],
        const Offset(-32, 0),
        Colors.lightGreenAccent,
      );
    }
  }

  void _drawElementaryRectangle(Canvas canvas, Size size, Paint paint) {
    final w = size.width * 0.58;
    final h = size.height * 0.52;
    final left = (size.width - w) / 2;
    final top = (size.height - h) / 2;
    final rect = Rect.fromLTWH(left, top, w, h);
    final fill = Paint()
      ..color = Colors.lightBlueAccent.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas
      ..drawRect(rect, fill)
      ..drawRect(rect, paint..color = Colors.lightBlueAccent);
    final sides = extras.markedSides;
    final bl = Offset(left, top + h);
    final br = Offset(left + w, top + h);
    final tl = Offset(left, top);
    if (sides.isNotEmpty && sides[0].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        bl,
        br,
        sides[0],
        const Offset(0, 14),
        Colors.amberAccent,
      );
    }
    if (sides.length > 1 && sides[1].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        tl,
        bl,
        sides[1],
        const Offset(-32, 0),
        Colors.lightGreenAccent,
      );
    }
  }

  void _drawElementaryParallelogram(Canvas canvas, Size size, Paint paint) {
    final w = size.width * 0.5;
    final h = size.height * 0.45;
    final left = size.width * 0.22;
    final top = size.height * 0.28;
    final skew = w * 0.22;
    final pts = [
      Offset(left + skew, top),
      Offset(left + w + skew, top),
      Offset(left + w, top + h),
      Offset(left, top + h),
    ];
    _drawPolygon(canvas, pts, Colors.lightGreenAccent);
    final sides = extras.markedSides;
    if (sides.isNotEmpty && sides[0].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[2],
        pts[3],
        sides[0],
        const Offset(0, 14),
        Colors.amberAccent,
      );
    }
    if (sides.length > 1 && sides[1].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[0],
        pts[3],
        sides[1],
        const Offset(-28, 0),
        Colors.lightGreenAccent,
      );
    }
    if (extras.showHeightLine && sides.length > 2 && sides[2].isNotEmpty) {
      final baseMid = Offset((pts[2].dx + pts[3].dx) / 2, pts[2].dy);
      final heightTop = Offset(baseMid.dx, pts[0].dy);
      _drawDashedLine(canvas, heightTop, baseMid, Colors.white70);
      _text(
        canvas,
        sides[2],
        Offset(baseMid.dx + 8, (heightTop.dy + baseMid.dy) / 2 - 6),
        Colors.white70,
      );
    }
  }

  void _drawElementaryTrapezoid(Canvas canvas, Size size, Paint paint) {
    final bottomW = size.width * 0.62;
    final topW = bottomW * 0.58;
    final h = size.height * 0.48;
    final left = (size.width - bottomW) / 2;
    final top = (size.height - h) / 2;
    final topLeft = left + (bottomW - topW) / 2;
    final pts = [
      Offset(topLeft, top),
      Offset(topLeft + topW, top),
      Offset(left + bottomW, top + h),
      Offset(left, top + h),
    ];
    _drawPolygon(canvas, pts, Colors.amberAccent);
    final sides = extras.markedSides;
    if (sides.isNotEmpty && sides[0].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[0],
        pts[1],
        sides[0],
        const Offset(0, -16),
        Colors.amberAccent,
      );
    }
    if (sides.length > 1 && sides[1].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[2],
        pts[3],
        sides[1],
        const Offset(0, 14),
        Colors.lightGreenAccent,
      );
    }
    if (sides.length > 2 && sides[2].isNotEmpty) {
      final midTop = Offset((pts[0].dx + pts[1].dx) / 2, pts[0].dy);
      final midBottom = Offset((pts[2].dx + pts[3].dx) / 2, pts[2].dy);
      _drawDashedLine(canvas, midTop, midBottom, Colors.white70);
      _text(
        canvas,
        sides[2],
        Offset(midTop.dx + 8, (midTop.dy + midBottom.dy) / 2 - 6),
        Colors.white70,
      );
    }
  }

  void _drawElementaryTrianglePerimeter(Canvas canvas, Size size, Paint paint) {
    final pts = [
      Offset(size.width * 0.24, size.height * 0.78),
      Offset(size.width * 0.76, size.height * 0.78),
      Offset(size.width * 0.52, size.height * 0.2),
    ];
    _drawPolygon(canvas, pts, Colors.lightBlueAccent);
    final sides = extras.markedSides;
    if (sides.isNotEmpty && sides[0].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[0],
        pts[1],
        sides[0],
        const Offset(0, 14),
        Colors.amberAccent,
      );
    }
    if (sides.length > 1 && sides[1].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[1],
        pts[2],
        sides[1],
        const Offset(18, 0),
        Colors.lightGreenAccent,
      );
    }
    if (sides.length > 2 && sides[2].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[2],
        pts[0],
        sides[2],
        const Offset(-22, 0),
        Colors.white70,
      );
    }
  }

  void _drawElementaryEquilateralTriangle(
    Canvas canvas,
    Size size,
    Paint paint,
  ) {
    final pts = [
      Offset(size.width * 0.22, size.height * 0.78),
      Offset(size.width * 0.78, size.height * 0.78),
      Offset(size.width * 0.5, size.height * 0.18),
    ];
    _drawPolygon(canvas, pts, Colors.amberAccent);
    final label = extras.markedSides.isNotEmpty ? extras.markedSides[0] : '';
    if (label.isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[0],
        pts[1],
        label,
        const Offset(0, 14),
        Colors.amberAccent,
      );
      if (label != '?') {
        _labelAtMidpoint(
          canvas,
          pts[1],
          pts[2],
          label,
          const Offset(16, 0),
          Colors.amberAccent.withValues(alpha: 0.7),
        );
        _labelAtMidpoint(
          canvas,
          pts[2],
          pts[0],
          label,
          const Offset(-20, 0),
          Colors.amberAccent.withValues(alpha: 0.7),
        );
      }
    }
  }

  void _drawElementaryIsoscelesTriangle(Canvas canvas, Size size, Paint paint) {
    // pts[0]=좌하단, pts[1]=꼭짓점, pts[2]=우하단 → 밑변=0-2, 두 equal legs=0-1, 1-2
    final pts = [
      Offset(size.width * 0.24, size.height * 0.78),
      Offset(size.width * 0.5, size.height * 0.2),
      Offset(size.width * 0.76, size.height * 0.78),
    ];
    _drawPolygon(canvas, pts, Colors.lightGreenAccent);
    _drawTick(canvas, pts[0], pts[1]);
    _drawTick(canvas, pts[1], pts[2]);
    final sides = extras.markedSides;
    if (sides.isNotEmpty && sides[0].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[0],
        pts[1],
        sides[0],
        const Offset(-20, 0),
        Colors.amberAccent,
      );
    }
    if (sides.length > 1 && sides[1].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[1],
        pts[2],
        sides[1],
        const Offset(20, 0),
        Colors.amberAccent,
      );
    }
    if (sides.length > 2 && sides[2].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        pts[0],
        pts[2],
        sides[2],
        const Offset(0, 14),
        Colors.lightGreenAccent,
      );
    }
  }

  void _drawElementaryTriangleArea(Canvas canvas, Size size, Paint paint) {
    final pts = [
      Offset(size.width * 0.22, size.height * 0.78),
      Offset(size.width * 0.78, size.height * 0.78),
      Offset(size.width * 0.58, size.height * 0.22),
    ];
    _drawPolygon(canvas, pts, Colors.lightBlueAccent);
    _text(canvas, 'B', pts[0] + const Offset(-16, 8), Colors.white70);
    _text(canvas, 'C', pts[1] + const Offset(6, 8), Colors.white70);
    _text(canvas, 'A', pts[2] + const Offset(-6, -16), Colors.amberAccent);
    final sides = extras.markedSides;
    if (sides.isNotEmpty && sides[0].isNotEmpty && sides[0] != '?') {
      _labelAtMidpoint(
        canvas,
        pts[0],
        pts[1],
        sides[0],
        const Offset(0, 14),
        Colors.amberAccent,
      );
    }
    if (extras.showHeightLine) {
      final footX = pts[2].dx.clamp(pts[0].dx, pts[1].dx);
      final foot = Offset(footX, pts[0].dy);
      _drawDashedLine(canvas, pts[2], foot, Colors.white70);
      _drawRightAngleMarkSmall(canvas, foot, pts[1], pts[2]);
      if (sides.length > 1 && sides[1].isNotEmpty && sides[1] != '?') {
        _text(
          canvas,
          sides[1],
          Offset(foot.dx + 8, (pts[2].dy + foot.dy) / 2 - 6),
          Colors.lightGreenAccent,
        );
      }
    }
  }

  /// 초등 외각: △ABC, 변 AB를 B 너머로 연장, 외각은 B에서 연장선 쪽.
  /// markedAngles: [이웃 내각@B, 외각@B, 먼 내각@A, 먼 내각@C]
  void _drawElementaryTriangleExterior(Canvas canvas, Size size, Paint paint) {
    final a = Offset(size.width * 0.22, size.height * 0.72);
    final b = Offset(size.width * 0.58, size.height * 0.72);
    final c = Offset(size.width * 0.40, size.height * 0.22);
    // AB를 B 너머로 연장한 점 D
    final ab = b - a;
    final d = b + ab * 0.55;

    final triPaint = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(path, triPaint);
    // 연장선 BD
    canvas.drawLine(
      b,
      d,
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    _text(canvas, 'A', a + const Offset(-16, 10), Colors.lightBlueAccent);
    _text(canvas, 'B', b + const Offset(4, 12), Colors.white70);
    _text(canvas, 'C', c + const Offset(-6, -16), Colors.amberAccent);
    _text(canvas, 'D', d + const Offset(4, 10), Colors.white54);

    final angles = extras.markedAngles;
    String at(int i) =>
        i < angles.length && angles[i].isNotEmpty ? angles[i] : '';

    // 이웃 내각 ∠ABC (B에서 BA, BC 사이) — 삼각형 안쪽
    final adj = at(0);
    if (adj.isNotEmpty) {
      _drawMarkedAngleAt(canvas, b, a, c, adj);
    }
    // 외각 ∠CBD (B에서 BC, BD 사이) — 삼각형 바깥·연장선 쪽
    final ext = at(1);
    if (ext.isNotEmpty) {
      _drawAngleArcBetween(
        canvas,
        b,
        c,
        d,
        radius: 26,
        color: Colors.pinkAccent,
      );
      final pos = _angleLabelOffset(b, c, d, 36);
      _text(
        canvas,
        ext,
        pos + const Offset(-6, -10),
        Colors.pinkAccent,
        fontSize: 13,
      );
    }
    // 먼 내각 ∠A, ∠C
    final remA = at(2);
    if (remA.isNotEmpty) {
      _drawMarkedAngleAt(canvas, a, b, c, remA);
    }
    final remC = at(3);
    if (remC.isNotEmpty) {
      _drawMarkedAngleAt(canvas, c, a, b, remC);
    }
  }

  void _drawElementaryCircle(Canvas canvas, Size size, Paint paint) {
    final center = Offset(size.width * 0.5, size.height * 0.54);
    final r = math.min(size.width, size.height) * 0.3;
    final mode = extras.labels.isNotEmpty ? extras.labels.first : '';
    final isSector = mode == 'arc' || mode == 'sector';

    final fill = Paint()
      ..color = Colors.lightBlueAccent.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.lightBlueAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (isSector) {
      // 부채꼴: 두 반지름 + 호 + 중심각 (이론·호의 길이용)
      const start = -0.35; // rad
      const sweep = 1.15; // ~66° 느낌의 열린 부채
      final rect = Rect.fromCircle(center: center, radius: r);
      final sectorPath = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(rect, start, sweep, false)
        ..close();
      canvas.drawPath(
        sectorPath,
        Paint()
          ..color = Colors.orangeAccent.withValues(alpha: 0.18)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        sectorPath,
        Paint()
          ..color = Colors.lightBlueAccent.withValues(alpha: 0.35)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke,
      );
      // 전체 원 윤곽(얇게)
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = Colors.white24
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke,
      );
      // 호 강조
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = Colors.lightGreenAccent
          ..strokeWidth = 3.2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      final pA = Offset(
        center.dx + r * math.cos(start),
        center.dy + r * math.sin(start),
      );
      final pB = Offset(
        center.dx + r * math.cos(start + sweep),
        center.dy + r * math.sin(start + sweep),
      );
      final ray = Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke;
      canvas
        ..drawLine(center, pA, ray)
        ..drawLine(center, pB, ray);
      canvas.drawCircle(center, 4, Paint()..color = Colors.amberAccent);
      canvas.drawCircle(pA, 3.5, Paint()..color = Colors.lightGreenAccent);
      canvas.drawCircle(pB, 3.5, Paint()..color = Colors.lightGreenAccent);
      _text(canvas, 'O', center + const Offset(-14, 10), Colors.amberAccent);
      _text(canvas, 'A', pA + const Offset(6, -4), Colors.lightGreenAccent);
      _text(canvas, 'B', pB + const Offset(4, 4), Colors.lightGreenAccent);
      // 중심각 호 표시
      final mid = start + sweep / 2;
      final thR = r * 0.28;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: thR),
        start,
        sweep,
        false,
        Paint()
          ..color = Colors.orangeAccent
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke,
      );
      _text(
        canvas,
        'θ',
        Offset(
          center.dx + thR * 1.15 * math.cos(mid) - 4,
          center.dy + thR * 1.15 * math.sin(mid) - 6,
        ),
        Colors.orangeAccent,
      );
      final sides = extras.markedSides;
      if (sides.isNotEmpty && sides[0].isNotEmpty) {
        _text(
          canvas,
          sides[0],
          Offset(
            center.dx + r * 0.4 * math.cos(start) - 6,
            center.dy + r * 0.4 * math.sin(start) - 16,
          ),
          Colors.amberAccent,
        );
      }
      if (sides.length > 2 && sides[2].isNotEmpty) {
        _text(
          canvas,
          sides[2],
          Offset(
            center.dx + r * 1.08 * math.cos(mid) - 18,
            center.dy + r * 1.08 * math.sin(mid) - 8,
          ),
          Colors.lightGreenAccent,
        );
      }
      return;
    }

    canvas
      ..drawCircle(center, r, fill)
      ..drawCircle(center, r, stroke);
    canvas.drawCircle(center, 4, Paint()..color = Colors.amberAccent);

    final sides = extras.markedSides;
    final showDiameter = sides.length > 1 && sides[1].isNotEmpty;
    final measureLabel = sides.length > 2 ? sides[2] : '';
    if (showDiameter) {
      final left = Offset(center.dx - r, center.dy);
      final right = Offset(center.dx + r, center.dy);
      final dPaint = Paint()
        ..color = Colors.lightGreenAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas
        ..drawLine(left, right, dPaint)
        ..drawCircle(left, 3.5, Paint()..color = Colors.lightGreenAccent)
        ..drawCircle(right, 3.5, Paint()..color = Colors.lightGreenAccent);
      _text(
        canvas,
        sides[1],
        Offset(center.dx - 18, center.dy + 10),
        Colors.lightGreenAccent,
      );
    } else if (sides.isNotEmpty) {
      final edge = Offset(center.dx + r, center.dy);
      final rPaint = Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(center, edge, rPaint);
      _text(
        canvas,
        sides[0],
        Offset(center.dx + r * 0.35 - 16, center.dy - 20),
        Colors.amberAccent,
      );
    }
    if (measureLabel.isNotEmpty) {
      final isArea = measureLabel.startsWith('넓이');
      _text(
        canvas,
        measureLabel,
        isArea
            ? Offset(center.dx - 34, center.dy - 8)
            : Offset(center.dx - 34, center.dy - r - 22),
        isArea ? Colors.white70 : Colors.lightBlueAccent,
      );
    }
  }

  void _drawElementaryRightTriangle(Canvas canvas, Size size, Paint paint) {
    final c = Offset(size.width * 0.24, size.height * 0.78);
    final a = Offset(size.width * 0.24, size.height * 0.24);
    final b = Offset(size.width * 0.78, size.height * 0.78);
    _drawPolygon(canvas, [c, a, b], Colors.lightBlueAccent);
    final rPaint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawRect(Rect.fromLTWH(c.dx, c.dy - 16, 16, 16), rPaint);
    _text(canvas, 'C', c + const Offset(-16, 8), Colors.white70);
    _text(canvas, 'A', a + const Offset(-16, -14), Colors.amberAccent);
    _text(canvas, 'B', b + const Offset(6, 8), Colors.lightGreenAccent);
    final sides = extras.markedSides;
    if (sides.isNotEmpty && sides[0].isNotEmpty && sides[0] != '?') {
      _labelAtMidpoint(
        canvas,
        c,
        a,
        sides[0],
        const Offset(-30, 0),
        Colors.amberAccent,
      );
    }
    if (sides.length > 1 && sides[1].isNotEmpty && sides[1] != '?') {
      _labelAtMidpoint(
        canvas,
        c,
        b,
        sides[1],
        const Offset(0, 14),
        Colors.lightGreenAccent,
      );
    }
    if (sides.length > 2 && sides[2].isNotEmpty && sides[2] != '?') {
      _labelAtMidpoint(
        canvas,
        a,
        b,
        sides[2],
        const Offset(10, -12),
        Colors.white70,
      );
    }
    final angles = extras.markedAngles;
    if (angles.isNotEmpty && angles[0].isNotEmpty) {
      _drawMarkedAngleAt(canvas, a, c, b, angles[0]);
    }
    if (angles.length > 1 && angles[1].isNotEmpty) {
      _drawMarkedAngleAt(canvas, b, c, a, angles[1]);
    }
  }

  void _drawPolygon(Canvas canvas, List<Offset> pts, Color color) {
    final path = Path()
      ..moveTo(pts[0].dx, pts[0].dy)
      ..lineTo(pts[1].dx, pts[1].dy)
      ..lineTo(pts[2].dx, pts[2].dy);
    if (pts.length > 3) {
      path
        ..lineTo(pts[3].dx, pts[3].dy)
        ..close();
    } else {
      path.close();
    }
    final fill = Paint()
      ..color = color.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(path, fill)
      ..drawPath(path, stroke);
  }

  ({Offset a, Offset b, Offset c, Offset ma, Offset mb, Offset mc, Offset g})
  _centroidTriangleLayout(Size size) {
    final w = size.width;
    final h = size.height;
    final a = Offset(w * 0.50, h * 0.16);
    final b = Offset(w * 0.16, h * 0.82);
    final c = Offset(w * 0.84, h * 0.82);
    final ma = Offset((b.dx + c.dx) / 2, (b.dy + c.dy) / 2);
    final mb = Offset((a.dx + c.dx) / 2, (a.dy + c.dy) / 2);
    final mc = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final g = Offset((a.dx + b.dx + c.dx) / 3, (a.dy + b.dy + c.dy) / 3);
    return (a: a, b: b, c: c, ma: ma, mb: mb, mc: mc, g: g);
  }

  void _fillTriangleRegion(Canvas canvas, List<Offset> pts, Color color) {
    if (pts.length < 3) return;
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..style = PaintingStyle.fill,
    );
  }

  void _drawCentroidMedian(Canvas canvas, Size size, Paint paint) {
    if (extras.labels.contains('parallel')) {
      _drawCentroidParallel(canvas, size);
      return;
    }
    // 파푸스 중선정리 이론: 한 중선 + 중점 M (무게중심 G 숨김)
    if (extras.labels.any((e) => e.toLowerCase().contains('pappus'))) {
      _drawPappusMedianTheorem(canvas, size);
      return;
    }

    final t = _centroidTriangleLayout(size);
    final focus = extras.labels.isNotEmpty ? extras.labels.first : 'A';
    final nearLen = extras.markedSides.isNotEmpty ? extras.markedSides[0] : '';
    final farLen = extras.markedSides.length > 1 ? extras.markedSides[1] : '';

    final triPath = Path()
      ..moveTo(t.a.dx, t.a.dy)
      ..lineTo(t.b.dx, t.b.dy)
      ..lineTo(t.c.dx, t.c.dy)
      ..close();
    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.07)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );

    final medians = [('A', t.a, t.ma), ('B', t.b, t.mb), ('C', t.c, t.mc)];
    for (final m in medians) {
      final isFocus = m.$1 == focus;
      canvas.drawLine(
        m.$2,
        m.$3,
        Paint()
          ..color = isFocus ? Colors.amberAccent : Colors.white38
          ..strokeWidth = isFocus ? 2.8 : 1.6
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawCircle(t.g, 5, Paint()..color = Colors.lightGreenAccent);
    _text(canvas, 'G', t.g + const Offset(6, -12), Colors.lightGreenAccent);

    _text(canvas, 'A', t.a + const Offset(-8, -16), Colors.lightBlueAccent);
    _text(canvas, 'B', t.b + const Offset(-16, 8), Colors.white70);
    _text(canvas, 'C', t.c + const Offset(8, 8), Colors.amberAccent);

    final focusMedian = medians.firstWhere((m) => m.$1 == focus);
    final v = focusMedian.$2;
    final m = focusMedian.$3;
    if (nearLen.isNotEmpty && nearLen != '?') {
      _labelAtMidpoint(
        canvas,
        v,
        t.g,
        nearLen,
        const Offset(-18, -6),
        Colors.amberAccent,
      );
    }
    if (farLen.isNotEmpty && farLen != '?') {
      _labelAtMidpoint(
        canvas,
        t.g,
        m,
        farLen,
        const Offset(14, -6),
        Colors.lightGreenAccent,
      );
    }
    if (extras.labels.contains('legend') &&
        (nearLen.isNotEmpty || farLen.isNotEmpty)) {
      _text(
        canvas,
        '2:1',
        Offset(
          (v.dx + t.g.dx + m.dx) / 3 + 12,
          (v.dy + t.g.dy + m.dy) / 3 - 22,
        ),
        Colors.white54,
        fontSize: 11,
      );
    }
  }

  /// 무게중심을 지나 밑변과 평행한 선분을 그린다.
  /// G가 중선 이름으로 오인되지 않도록 일반 중선 렌더링과 분리한다.
  void _drawCentroidParallel(Canvas canvas, Size size) {
    final t = _centroidTriangleLayout(size);
    final y = t.g.dy;
    final fraction = (y - t.a.dy) / (t.b.dy - t.a.dy);
    final e = Offset(t.a.dx + (t.b.dx - t.a.dx) * fraction, y);
    final f = Offset(t.a.dx + (t.c.dx - t.a.dx) * fraction, y);
    final triangle = Path()
      ..moveTo(t.a.dx, t.a.dy)
      ..lineTo(t.b.dx, t.b.dy)
      ..lineTo(t.c.dx, t.c.dy)
      ..close();
    canvas.drawPath(
      triangle,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.07)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      triangle,
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
    final medianPaint = Paint()
      ..color = Colors.white30
      ..strokeWidth = 1.4;
    canvas
      ..drawLine(t.a, t.ma, medianPaint)
      ..drawLine(t.b, t.mb, medianPaint)
      ..drawLine(t.c, t.mc, medianPaint);
    canvas.drawLine(
      e,
      f,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(t.g, 5, Paint()..color = Colors.lightGreenAccent);
    canvas.drawCircle(e, 4, Paint()..color = Colors.amberAccent);
    canvas.drawCircle(f, 4, Paint()..color = Colors.amberAccent);
    _text(canvas, 'A', t.a + const Offset(-8, -16), Colors.lightBlueAccent);
    _text(canvas, 'B', t.b + const Offset(-16, 8), Colors.white70);
    _text(canvas, 'C', t.c + const Offset(8, 8), Colors.white70);
    _text(canvas, 'G', t.g + const Offset(6, -12), Colors.lightGreenAccent);
    _text(canvas, 'E', e + const Offset(-18, -12), Colors.amberAccent);
    _text(canvas, 'F', f + const Offset(8, -12), Colors.amberAccent);
    _text(
      canvas,
      'EF ∥ BC',
      Offset(size.width * 0.04, size.height * 0.04),
      Colors.white70,
      fontSize: 11,
    );

    final sides = extras.markedSides;
    if (sides.isNotEmpty && sides[0].isNotEmpty) {
      // 가운데에는 G가 있어 겹치므로 EF의 왼쪽 부분 위에 쓴다.
      final at = Offset.lerp(e, f, 0.27)!;
      _text(
        canvas,
        sides[0],
        at + Offset(-sides[0].length * 3.6, -20),
        Colors.amberAccent,
      );
    }
    if (sides.length > 1 && sides[1].isNotEmpty) {
      _labelAtMidpoint(
        canvas,
        t.b,
        t.c,
        sides[1],
        const Offset(0, 14),
        Colors.white70,
      );
    }
  }

  /// 파푸스(아폴로니오스) 중선정리 — 중선 한 개 + 중점 M
  ///
  /// 기본: M=BC 중점, 중선 AM
  /// [extras.labels] 에 `right` 가 있으면 ∠C=90°, M=AB(빗변) 중점, 중선 CM
  /// [extras.markedSides]: [변1, 변2, 반변, 중선]. 비어 있으면 기호만 쓰고
  /// 직각 중선에는 `m=c/2` 를 기본으로 찍지 않는다.
  void _drawPappusMedianTheorem(Canvas canvas, Size size) {
    if (extras.labels.any((e) => e.toLowerCase() == 'right')) {
      _drawPappusRightMedian(canvas, size);
      return;
    }
    final t = _centroidTriangleLayout(size);
    final sides = extras.markedSides;
    final v = t.a;
    final m = t.ma;
    final pL = t.b;
    final pR = t.c;
    final sideVL = sides.isNotEmpty && sides[0].isNotEmpty ? sides[0] : 'c=AB';
    final sideVR = sides.length > 1 && sides[1].isNotEmpty ? sides[1] : 'b=AC';
    final halfLabel = sides.length > 2 && sides[2].isNotEmpty ? sides[2] : 'BM';
    final medLabel = sides.length > 3 && sides[3].isNotEmpty
        ? sides[3]
        : 'm=AM';

    final triPath = Path()
      ..moveTo(t.a.dx, t.a.dy)
      ..lineTo(t.b.dx, t.b.dy)
      ..lineTo(t.c.dx, t.c.dy)
      ..close();
    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.1)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2.3
        ..style = PaintingStyle.stroke,
    );

    // 중선 (주황)
    canvas.drawLine(
      v,
      m,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
    // 대변 반쪽 (초록 / 하늘)
    canvas.drawLine(
      pL,
      m,
      Paint()
        ..color = Colors.lightGreenAccent.withValues(alpha: 0.85)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      m,
      pR,
      Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.7)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(m, 6, Paint()..color = Colors.amberAccent);
    canvas.drawCircle(
      m,
      6,
      Paint()
        ..color = Colors.white70
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    void ptLabel(String name, Offset p, Offset d, Color c) {
      _text(canvas, name, p + d, c);
    }

    ptLabel('A', t.a, const Offset(-8, -18), Colors.lightBlueAccent);
    ptLabel('B', t.b, const Offset(-18, 8), Colors.white70);
    ptLabel('C', t.c, const Offset(10, 8), Colors.white70);
    ptLabel('M', m, const Offset(8, -16), Colors.amberAccent);

    _labelAtMidpoint(
      canvas,
      v,
      pL,
      sideVL,
      const Offset(-16, -4),
      Colors.white70,
    );
    _labelAtMidpoint(
      canvas,
      v,
      pR,
      sideVR,
      const Offset(10, -4),
      Colors.white70,
    );
    _labelAtMidpoint(
      canvas,
      pL,
      m,
      halfLabel,
      const Offset(0, 12),
      Colors.lightGreenAccent,
    );
    _labelAtMidpoint(
      canvas,
      v,
      m,
      medLabel,
      const Offset(14, 0),
      Colors.amberAccent,
    );

    _drawPappusExtraCaption(canvas, size);
  }

  /// 직각삼각형의 빗변 중선. C가 직각, M은 빗변 AB의 중점.
  /// 넘어온 글자만 그린다. 빈 중선 칸에 `m=c/2` 를 넣지 않는다.
  void _drawPappusRightMedian(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.24, size.height * 0.76);
    final a = Offset(size.width * 0.24, size.height * 0.22);
    final b = Offset(size.width * 0.78, size.height * 0.76);
    final m = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final sides = extras.markedSides;
    String at(int i) => i < sides.length && sides[i].isNotEmpty ? sides[i] : '';

    final tri = Path()
      ..moveTo(c.dx, c.dy)
      ..lineTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..close();
    canvas.drawPath(
      tri,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.1)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      tri,
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2.3
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      c,
      m,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      a,
      m,
      Paint()
        ..color = Colors.lightGreenAccent.withValues(alpha: 0.85)
        ..strokeWidth = 2.4,
    );
    canvas.drawLine(
      m,
      b,
      Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.7)
        ..strokeWidth = 2,
    );
    _drawRightAngleMarkSmall(canvas, c, a, b, size: 14);
    canvas.drawCircle(m, 6, Paint()..color = Colors.amberAccent);
    _text(canvas, 'A', a + const Offset(-16, -16), Colors.lightBlueAccent);
    _text(canvas, 'B', b + const Offset(6, 4), Colors.white70);
    _text(canvas, 'C', c + const Offset(-18, 4), Colors.white70);
    _text(canvas, 'M', m + const Offset(8, -16), Colors.amberAccent);
    _labelAtMidpoint(canvas, c, a, at(0), const Offset(-22, 0), Colors.white70);
    _labelAtMidpoint(canvas, c, b, at(1), const Offset(0, 14), Colors.white70);
    _labelAtMidpoint(
      canvas,
      a,
      m,
      at(2),
      const Offset(-8, -12),
      Colors.lightGreenAccent,
    );
    _labelAtMidpoint(
      canvas,
      c,
      m,
      at(3),
      const Offset(12, 0),
      Colors.amberAccent,
    );
    _drawPappusExtraCaption(canvas, size);
  }

  void _drawPappusExtraCaption(Canvas canvas, Size size) {
    if (extras.labels.length <= 1) return;
    final extra = extras.labels
        .skip(1)
        .where((e) => e.toLowerCase() != 'right' && e.toLowerCase() != 'pappus')
        .join(' · ');
    if (extra.isEmpty) return;
    _text(
      canvas,
      extra,
      Offset(size.width * 0.04, size.height * 0.02),
      Colors.white60,
      fontSize: 11,
    );
  }

  List<List<Offset>> _centroidSixRegions(
    ({Offset a, Offset b, Offset c, Offset ma, Offset mb, Offset mc, Offset g})
    t,
  ) => [
    [t.a, t.mc, t.g],
    [t.a, t.g, t.mb],
    [t.b, t.mc, t.g],
    [t.b, t.g, t.ma],
    [t.c, t.mb, t.g],
    [t.c, t.g, t.ma],
  ];

  void _drawCentroidSixAreas(Canvas canvas, Size size, Paint paint) {
    final t = _centroidTriangleLayout(size);
    final regions = _centroidSixRegions(t);
    final highlight = extras.highlightOption ?? 1;
    final totalArea = extras.markedSides.isNotEmpty
        ? extras.markedSides[0]
        : '';

    final triPath = Path()
      ..moveTo(t.a.dx, t.a.dy)
      ..lineTo(t.b.dx, t.b.dy)
      ..lineTo(t.c.dx, t.c.dy)
      ..close();
    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.05)
        ..style = PaintingStyle.fill,
    );

    for (var i = 0; i < regions.length; i++) {
      final isHi = i + 1 == highlight;
      _fillTriangleRegion(
        canvas,
        regions[i],
        isHi ? Colors.amberAccent : Colors.white24,
      );
      final c = Offset(
        (regions[i][0].dx + regions[i][1].dx + regions[i][2].dx) / 3,
        (regions[i][0].dy + regions[i][1].dy + regions[i][2].dy) / 3,
      );
      _text(
        canvas,
        '${i + 1}',
        c + const Offset(-5, -6),
        isHi ? Colors.amberAccent : Colors.white38,
        fontSize: 11,
      );
    }

    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
    for (final seg in [(t.a, t.ma), (t.b, t.mb), (t.c, t.mc)]) {
      canvas.drawLine(
        seg.$1,
        seg.$2,
        Paint()
          ..color = Colors.white54
          ..strokeWidth = 1.8,
      );
    }
    canvas.drawCircle(t.g, 4, Paint()..color = Colors.lightGreenAccent);
    _text(canvas, 'G', t.g + const Offset(5, -10), Colors.lightGreenAccent);
    if (totalArea.isNotEmpty) {
      _text(
        canvas,
        '전체 $totalArea',
        Offset(size.width * 0.04, size.height * 0.04),
        Colors.white70,
        fontSize: 11,
      );
    }
  }

  List<List<Offset>> _midsegmentFourRegions(
    ({Offset a, Offset b, Offset c, Offset ma, Offset mb, Offset mc, Offset g})
    t,
  ) => [
    [t.a, t.mb, t.mc],
    [t.b, t.mc, t.ma],
    [t.c, t.ma, t.mb],
    [t.ma, t.mb, t.mc],
  ];

  /// 중점연결정리: △ABC, D=AB 중점, E=AC 중점, DE ∥ BC.
  /// markedSides: [DE, BC] — 주어진 길이만 표시, 정답 문구는 그리지 않음.
  void _drawMidsegmentTheorem(Canvas canvas, Size size) {
    final t = _centroidTriangleLayout(size);
    final d = t.mc; // AB 중점
    final e = t.mb; // AC 중점
    final triPath = Path()
      ..moveTo(t.a.dx, t.a.dy)
      ..lineTo(t.b.dx, t.b.dy)
      ..lineTo(t.c.dx, t.c.dy)
      ..close();
    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.07)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      d,
      e,
      Paint()
        ..color = Colors.lightGreenAccent
        ..strokeWidth = 2.6,
    );
    canvas.drawCircle(d, 4, Paint()..color = Colors.lightBlueAccent);
    canvas.drawCircle(e, 4, Paint()..color = Colors.lightBlueAccent);
    _text(canvas, 'A', t.a + const Offset(-8, -16), Colors.lightBlueAccent);
    _text(canvas, 'B', t.b + const Offset(-16, 8), Colors.white70);
    _text(canvas, 'C', t.c + const Offset(8, 8), Colors.amberAccent);
    final midNames = _extraLabel('pts', 'D,E').split(',');
    _text(
      canvas,
      midNames.isNotEmpty ? midNames[0] : 'D',
      d + const Offset(-18, 2),
      Colors.lightBlueAccent,
    );
    _text(
      canvas,
      midNames.length > 1 ? midNames[1] : 'E',
      e + const Offset(6, -10),
      Colors.lightBlueAccent,
    );
    final de = extras.markedSides.isNotEmpty ? extras.markedSides[0] : '';
    final bc = extras.markedSides.length > 1 ? extras.markedSides[1] : '';
    if (de.isNotEmpty && de != '?') {
      _labelAtMidpoint(
        canvas,
        d,
        e,
        de,
        const Offset(0, -12),
        Colors.lightGreenAccent,
      );
    }
    if (bc.isNotEmpty && bc != '?') {
      _labelAtMidpoint(
        canvas,
        t.b,
        t.c,
        bc,
        const Offset(0, 14),
        Colors.amberAccent,
      );
    }
  }

  void _drawCentroidMidsegmentAreas(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.firstWhere(
      (l) => l != 'legend' && !RegExp(r'^t\d$').hasMatch(l),
      orElse: () => '',
    );
    if (mode == 'midseg' || mode == 'theorem') {
      _drawMidsegmentTheorem(canvas, size);
      return;
    }
    final t = _centroidTriangleLayout(size);
    final regions = _midsegmentFourRegions(t);
    final highlight = extras.highlightOption ?? 1;
    final areaLabel = extras.markedSides.isNotEmpty
        ? extras.markedSides[0]
        : '';

    final triPath = Path()
      ..moveTo(t.a.dx, t.a.dy)
      ..lineTo(t.b.dx, t.b.dy)
      ..lineTo(t.c.dx, t.c.dy)
      ..close();
    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.05)
        ..style = PaintingStyle.fill,
    );

    for (var i = 0; i < regions.length; i++) {
      final isHi = i + 1 == highlight;
      _fillTriangleRegion(
        canvas,
        regions[i],
        isHi ? Colors.lightGreenAccent : Colors.white24,
      );
      final c = Offset(
        (regions[i][0].dx + regions[i][1].dx + regions[i][2].dx) / 3,
        (regions[i][0].dy + regions[i][1].dy + regions[i][2].dy) / 3,
      );
      _text(
        canvas,
        '${i + 1}',
        c + const Offset(-5, -6),
        isHi ? Colors.lightGreenAccent : Colors.white38,
        fontSize: 11,
      );
    }

    canvas.drawPath(
      triPath,
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
    final inner = Paint()
      ..color = Colors.amberAccent.withValues(alpha: 0.85)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(t.ma, t.mb, inner)
      ..drawLine(t.mb, t.mc, inner)
      ..drawLine(t.mc, t.ma, inner);

    if (areaLabel.isNotEmpty) {
      final prefix = extras.labels.isNotEmpty && extras.labels.first == 'part'
          ? '넓이 $areaLabel'
          : '전체 $areaLabel';
      _text(
        canvas,
        prefix,
        Offset(size.width * 0.04, size.height * 0.04),
        Colors.white70,
        fontSize: 11,
      );
    }
  }

  /// labels: [type, highlight, caption]
  /// type=midpoint|internal|external|centroid
  /// markedSides: 2점 — ax,ay,bx,by,m,n,px,py / 무게중심 — ax,ay,bx,by,cx,cy,gx,gy
  ///
  /// px/py 가 '?' 이면 내분·외분·중점 공식으로 위치만 추정해 직선 위에 그린다.
  /// m,n(비)은 좌표 범위에 넣지 않는다 (축 스케일 왜곡 방지).
  /// 집합 벤다이어그램.
  /// labels[0]: union | intersection | complement | difference | subset |
  ///            demorgan_union | demorgan_inter | only_a | disjoint | disk_a
  /// labels[2], labels[3]: 왼쪽·오른쪽 원 이름. 없으면 A, B.
  void _drawVennDiagram(Canvas canvas, Size size, Paint paint) {
    final mode = extras.labels.isNotEmpty ? extras.labels[0] : 'union';
    final caption = extras.labels.length > 1 ? extras.labels[1] : '';
    final circleNames = vennCircleNames(extras.labels);
    final leftName = circleNames.$1;
    final rightName = circleNames.$2;
    final cx = size.width * 0.5;
    final cy = size.height * 0.48;
    final r = math.min(size.width, size.height) * 0.28;
    final left = Offset(cx - r * 0.55, cy);
    final right = Offset(cx + r * 0.55, cy);

    // 전체집합 U 테두리
    final uRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: size.width * 0.88,
        height: size.height * 0.72,
      ),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      uRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    _text(
      canvas,
      'U',
      Offset(size.width * 0.08, size.height * 0.12),
      Colors.white70,
      fontSize: 13,
    );

    Path circleAt(Offset c) =>
        Path()..addOval(Rect.fromCircle(center: c, radius: r));

    final pathA = circleAt(left);
    final pathB = circleAt(right);
    final inter = Path.combine(PathOperation.intersect, pathA, pathB);
    final onlyA = Path.combine(PathOperation.difference, pathA, pathB);
    final onlyB = Path.combine(PathOperation.difference, pathB, pathA);
    final union = Path.combine(PathOperation.union, pathA, pathB);

    void fillPath(Path p, Color c) {
      canvas.drawPath(
        p,
        Paint()
          ..color = c
          ..style = PaintingStyle.fill,
      );
    }

    final fill = const Color(0xFF4FC3F7).withValues(alpha: 0.45);
    final fillAlt = const Color(0xFFFFB74D).withValues(alpha: 0.40);
    final fillBoth = const Color(0xFF81C784).withValues(alpha: 0.50);
    final uPath = Path()..addRRect(uRect);
    final shade = fill.withValues(alpha: 0.40);

    switch (mode) {
      case 'intersection':
        fillPath(inter, fillBoth);
      case 'difference':
      case 'only_a':
        fillPath(onlyA, fill);
      case 'complement':
        // 사각형 U, 원 A 하나. 칠한 곳 = U−A. 원 안은 비운다.
        final aCenter = Offset(cx, cy);
        final uBox = uRect.outerRect.deflate(10);
        final aRadius = math.min(uBox.width, uBox.height) * 0.34;
        final aPath = Path()
          ..addOval(Rect.fromCircle(center: aCenter, radius: aRadius));
        fillPath(Path.combine(PathOperation.difference, uPath, aPath), shade);
        canvas.drawCircle(
          aCenter,
          aRadius,
          Paint()
            ..color = Colors.lightBlueAccent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
        _text(
          canvas,
          leftName,
          aCenter + const Offset(-8, -8),
          Colors.white,
          fontSize: 14,
        );
        if (caption.isNotEmpty) {
          _text(
            canvas,
            caption,
            Offset(size.width * 0.12, size.height * 0.88),
            Colors.white60,
            fontSize: 11,
          );
        }
        return;
      case 'subset':
        // B big, A small inside
        final big = Offset(cx, cy);
        final small = Offset(cx - r * 0.15, cy);
        canvas.drawCircle(
          big,
          r * 1.15,
          Paint()
            ..color = fillAlt.withValues(alpha: 0.25)
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          big,
          r * 1.15,
          Paint()
            ..color = Colors.white70
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        canvas.drawCircle(
          small,
          r * 0.55,
          Paint()
            ..color = fill
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          small,
          r * 0.55,
          Paint()
            ..color = Colors.lightBlueAccent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        _text(
          canvas,
          leftName,
          small + const Offset(-6, -6),
          Colors.white,
          fontSize: 14,
        );
        _text(
          canvas,
          rightName,
          big + Offset(r * 0.7, -r * 0.7),
          Colors.white70,
          fontSize: 14,
        );
        if (caption.isNotEmpty) {
          _text(
            canvas,
            caption,
            Offset(cx - 40, size.height * 0.88),
            Colors.white60,
            fontSize: 11,
          );
        }
        return;
      case 'disjoint':
        final layout = vennDisjointCircles(
          universeWidth: size.width * 0.88,
          universeHeight: size.height * 0.72,
        );
        final l2 = Offset(cx - layout.halfSeparation, cy);
        final r2 = Offset(cx + layout.halfSeparation, cy);
        final rd = layout.radius;
        canvas.drawCircle(
          l2,
          rd,
          Paint()
            ..color = fill
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          r2,
          rd,
          Paint()
            ..color = fillAlt
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          l2,
          rd,
          Paint()
            ..color = Colors.lightBlueAccent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        canvas.drawCircle(
          r2,
          rd,
          Paint()
            ..color = Colors.orangeAccent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        _text(
          canvas,
          leftName,
          l2 + const Offset(-6, -6),
          Colors.white,
          fontSize: 14,
        );
        _text(
          canvas,
          rightName,
          r2 + const Offset(-6, -6),
          Colors.white,
          fontSize: 14,
        );
        if (caption.isNotEmpty) {
          _text(
            canvas,
            caption,
            Offset(cx - 50, size.height * 0.88),
            Colors.white60,
            fontSize: 11,
          );
        }
        return;
      case 'demorgan_union':
        // (A∪B)ᶜ : 합의 바깥만 칠하고 두 원 안은 비운다.
        fillPath(Path.combine(PathOperation.difference, uPath, union), shade);
      case 'demorgan_inter':
        // (A∩B)ᶜ : 겹친 가운데만 비우고 나머지를 칠한다.
        fillPath(Path.combine(PathOperation.difference, uPath, inter), shade);
      case 'disk_a':
        // A 원 전체(겹친 부분 포함). B에만은 비운다.
        fillPath(pathA, fill);
      case 'union':
      default:
        fillPath(onlyA, fill);
        fillPath(onlyB, fillAlt);
        fillPath(inter, fillBoth);
    }

    // circle outlines
    final strokeA = Paint()
      ..color = Colors.lightBlueAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final strokeB = Paint()
      ..color = Colors.orangeAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    if (mode != 'subset' && mode != 'disjoint') {
      canvas.drawCircle(left, r, strokeA);
      canvas.drawCircle(right, r, strokeB);
      _text(
        canvas,
        leftName,
        left + Offset(-r * 0.55, -r * 0.15),
        Colors.white,
        fontSize: 14,
      );
      _text(
        canvas,
        rightName,
        right + Offset(r * 0.25, -r * 0.15),
        Colors.white,
        fontSize: 14,
      );
    }
    if (caption.isNotEmpty) {
      _text(
        canvas,
        caption,
        Offset(size.width * 0.12, size.height * 0.88),
        Colors.white60,
        fontSize: 11,
      );
    }
  }

  void _drawCoordinateDivision(Canvas canvas, Size size, Paint paint) {
    final type = extras.labels.isNotEmpty ? extras.labels[0] : 'midpoint';
    final highlight = extras.labels.length > 1 ? extras.labels[1] : 'P';
    final caption = extras.labels.length > 2 ? extras.labels[2] : '';
    final s = extras.markedSides;

    String raw(int i) => (i < s.length && s[i].isNotEmpty) ? s[i] : '?';
    int? parseCoord(int i) {
      final t = raw(i).trim();
      if (t == '?' || t.isEmpty) return null;
      // k, a 등 문자는 null (표시 위치는 아래에서 공식으로 복원)
      return int.tryParse(t);
    }

    double? parseNum(int i) {
      final t = raw(i).trim();
      if (t == '?' || t.isEmpty) return null;
      final asInt = int.tryParse(t);
      if (asInt != null) return asInt.toDouble();
      final asD = double.tryParse(t);
      if (asD != null) return asD;
      final frac = RegExp(r'^(-?\d+)/(-?\d+)$').firstMatch(t);
      if (frac == null) return null;
      final den = int.parse(frac.group(2)!);
      if (den == 0) return null;
      return int.parse(frac.group(1)!) / den;
    }

    final m = parseCoord(4) ?? 1;
    final n = parseCoord(5) ?? 1;
    // A,B,P 각 성분 — 숫자만 확정, 문자/미지는 null
    double? axN = parseNum(0);
    double? ayN = parseNum(1);
    double? bxN = parseNum(2);
    double? byN = parseNum(3);
    double? pxN = parseNum(6);
    double? pyN = parseNum(7);
    final givenA = axN != null && ayN != null;
    final givenB = bxN != null && byN != null;
    final givenP = pxN != null && pyN != null;

    // 내분: P = (nA + mB)/(m+n)  →  A = ((m+n)P − mB)/n  등 역산
    // 외분: P = (−nA + mB)/(m−n)
    void resolveUnknowns() {
      if (type != 'internal' && type != 'external' && type != 'midpoint') {
        return;
      }
      final mm = m.toDouble();
      final nn = n.toDouble();
      if (type == 'midpoint') {
        if (pxN == null && axN != null && bxN != null) {
          pxN = (axN! + bxN!) / 2;
        }
        if (pyN == null && ayN != null && byN != null) {
          pyN = (ayN! + byN!) / 2;
        }
        if (axN == null && pxN != null && bxN != null) {
          axN = 2 * pxN! - bxN!;
        }
        if (ayN == null && pyN != null && byN != null) {
          ayN = 2 * pyN! - byN!;
        }
        if (bxN == null && pxN != null && axN != null) {
          bxN = 2 * pxN! - axN!;
        }
        if (byN == null && pyN != null && ayN != null) {
          byN = 2 * pyN! - ayN!;
        }
        return;
      }
      if (type == 'internal') {
        final den = mm + nn;
        if (den == 0) return;
        if (pxN == null && axN != null && bxN != null) {
          pxN = (nn * axN! + mm * bxN!) / den;
        }
        if (pyN == null && ayN != null && byN != null) {
          pyN = (nn * ayN! + mm * byN!) / den;
        }
        if (axN == null && pxN != null && bxN != null && nn != 0) {
          axN = (den * pxN! - mm * bxN!) / nn;
        }
        if (ayN == null && pyN != null && byN != null && nn != 0) {
          ayN = (den * pyN! - mm * byN!) / nn;
        }
        if (bxN == null && pxN != null && axN != null && mm != 0) {
          bxN = (den * pxN! - nn * axN!) / mm;
        }
        if (byN == null && pyN != null && ayN != null && mm != 0) {
          byN = (den * pyN! - nn * ayN!) / mm;
        }
        return;
      }
      // external
      final den = mm - nn;
      if (den == 0) return;
      if (pxN == null && axN != null && bxN != null) {
        pxN = (-nn * axN! + mm * bxN!) / den;
      }
      if (pyN == null && ayN != null && byN != null) {
        pyN = (-nn * ayN! + mm * byN!) / den;
      }
      if (axN == null && pxN != null && bxN != null && nn != 0) {
        axN = (mm * bxN! - den * pxN!) / nn;
      }
      if (ayN == null && pyN != null && byN != null && nn != 0) {
        ayN = (mm * byN! - den * pyN!) / nn;
      }
      if (bxN == null && pxN != null && axN != null && mm != 0) {
        bxN = (den * pxN! + nn * axN!) / mm;
      }
      if (byN == null && pyN != null && ayN != null && mm != 0) {
        byN = (den * pyN! + nn * ayN!) / mm;
      }
    }

    resolveUnknowns();

    final ax = axN ?? 0.0;
    final ay = ayN ?? 0.0;
    final bx = bxN ?? 6.0;
    final by = byN ?? 0.0;
    final pxD = pxN ?? ((ax + bx) / 2);
    final pyD = pyN ?? ((ay + by) / 2);

    // 무게중심
    final cx = parseCoord(4) ?? 0;
    final cy = parseCoord(5) ?? 0;
    var gx = parseCoord(6);
    var gy = parseCoord(7);
    double gxD = gx?.toDouble() ?? 0;
    double gyD = gy?.toDouble() ?? 0;
    if (type == 'centroid') {
      final sx = ax + bx + cx;
      final sy = ay + by + cy;
      gxD = gx?.toDouble() ?? (sx % 3 == 0 ? (sx ~/ 3).toDouble() : sx / 3);
      gyD = gy?.toDouble() ?? (sy % 3 == 0 ? (sy ~/ 3).toDouble() : sy / 3);
    }

    final mLabel = raw(4) == '?' ? 'm' : raw(4);
    final nLabel = raw(5) == '?' ? 'n' : raw(5);
    final pName = (highlight.isEmpty || highlight == 'P') ? 'P' : highlight;

    // 표시 문자열 (미지는 k,a,? 등 원본 유지)
    String fmtCoord(num v) {
      if (v is int || v == v.roundToDouble()) return '${v.round()}';
      return v.toStringAsFixed(1);
    }

    String labelXY(int iX, int iY, num fallbackX, num fallbackY) {
      final dx = (iX < s.length && s[iX].isNotEmpty)
          ? s[iX]
          : fmtCoord(fallbackX);
      final dy = (iY < s.length && s[iY].isNotEmpty)
          ? s[iY]
          : fmtCoord(fallbackY);
      return '($dx, $dy)';
    }

    // ── 정밀 직교좌표 격자 (단위 길이 동일, 정수 눈금) ──
    final points = <(double, double)>[];
    if (type == 'centroid') {
      points.addAll([
        (ax.toDouble(), ay.toDouble()),
        (bx.toDouble(), by.toDouble()),
        (cx.toDouble(), cy.toDouble()),
        (gxD, gyD),
      ]);
    } else if (type == 'area') {
      final areaCx = parseNum(4) ?? 0;
      final areaCy = parseNum(5) ?? 0;
      points.addAll([
        (ax.toDouble(), ay.toDouble()),
        (bx.toDouble(), by.toDouble()),
        (areaCx, areaCy),
      ]);
    } else if (type == 'reflect') {
      points.add((ax.toDouble(), ay.toDouble()));
      if (givenB) {
        points.add((bx.toDouble(), by.toDouble()));
        points.add((bx.toDouble(), -by.toDouble()));
      } else {
        points.add((ax.toDouble(), -ay.toDouble()));
      }
      if (givenP) points.add((pxD, pyD));
    } else if (type == 'distance' || type == 'perp_bisector') {
      if (givenA) points.add((ax.toDouble(), ay.toDouble()));
      if (givenB) points.add((bx.toDouble(), by.toDouble()));
      if (givenP) points.add((pxD, pyD));
      if (points.isEmpty) points.add((0, 0));
    } else if (type == 'locus_v' || type == 'locus_h') {
      final lineAt = parseNum(0) ?? 0;
      final p1x = parseNum(1) ?? lineAt;
      final p1y = parseNum(2) ?? 0;
      points.add((p1x, p1y));
      final p2x = parseNum(3);
      final p2y = parseNum(4);
      if (p2x != null && p2y != null) points.add((p2x, p2y));
      if (type == 'locus_v') {
        points.add((lineAt, p1y + 1));
        points.add((lineAt, p1y - 1));
      } else {
        points.add((p1x + 1, lineAt));
        points.add((p1x - 1, lineAt));
      }
    } else {
      points.addAll([
        (ax.toDouble(), ay.toDouble()),
        (bx.toDouble(), by.toDouble()),
        (pxD, pyD),
      ]);
    }

    // 데이터 범위 → 정수 경계로 확장 후 여유 1칸
    var dataMinX = points.map((e) => e.$1).reduce(math.min);
    var dataMaxX = points.map((e) => e.$1).reduce(math.max);
    var dataMinY = points.map((e) => e.$2).reduce(math.min);
    var dataMaxY = points.map((e) => e.$2).reduce(math.max);
    // 원점이 가까우면 축 포함
    if (dataMinX > -1 && dataMinX <= 2) dataMinX = math.min(dataMinX, 0);
    if (dataMaxX < 1 && dataMaxX >= -2) dataMaxX = math.max(dataMaxX, 0);
    if (dataMinY > -1 && dataMinY <= 2) dataMinY = math.min(dataMinY, 0);
    if (dataMaxY < 1 && dataMaxY >= -2) dataMaxY = math.max(dataMaxY, 0);

    var minX = dataMinX.floor() - 1;
    var maxX = dataMaxX.ceil() + 1;
    var minY = dataMinY.floor() - 1;
    var maxY = dataMaxY.ceil() + 1;
    if (maxX - minX < 4) {
      final mid = ((minX + maxX) / 2).round();
      minX = mid - 2;
      maxX = mid + 2;
    }
    if (maxY - minY < 4) {
      final mid = ((minY + maxY) / 2).round();
      minY = mid - 2;
      maxY = mid + 2;
    }
    // 등방: 가로·세로 칸 수 맞춤
    final cellsX = maxX - minX;
    final cellsY = maxY - minY;
    final cells = math.max(cellsX, cellsY);
    final midCX = (minX + maxX) / 2;
    final midCY = (minY + maxY) / 2;
    minX = (midCX - cells / 2).floor();
    maxX = minX + cells;
    minY = (midCY - cells / 2).floor();
    maxY = minY + cells;
    final span = cells.toDouble(); // 수학 단위 가로=세로

    // 내분·외분: 여백을 최소화해 좌표평면을 크게 채움
    final isDivision = type == 'internal' || type == 'external';
    final marginL = isDivision ? 14.0 : 32.0;
    final marginR = isDivision ? 10.0 : 20.0;
    final marginT = isDivision ? 10.0 : 22.0;
    final marginB = isDivision ? 28.0 : 28.0; // 하단 AP:PB 라벨
    final plotW = size.width - marginL - marginR;
    final plotH = size.height - marginT - marginB;
    // 가능하면 가용 영역을 꽉 채움 (정사각 유지)
    final side = math.min(plotW, plotH);
    final originX = marginL + (plotW - side) / 2;
    final originY = marginT + (plotH - side) / 2;
    final unit = side / span; // 1 수학단위 = unit px

    Offset toScreen(double x, double y) {
      final sx = originX + (x - minX) * unit;
      final sy = originY + side - (y - minY) * unit;
      return Offset(sx, sy);
    }

    // 배경
    canvas.drawRect(
      Rect.fromLTWH(originX, originY, side, side),
      Paint()..color = Colors.black.withValues(alpha: 0.15),
    );

    // 격자선 (정수 단위)
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    final majorGrid = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 1.1;
    for (var i = minX; i <= maxX; i++) {
      final p = toScreen(i.toDouble(), minY.toDouble());
      final q = toScreen(i.toDouble(), maxY.toDouble());
      canvas.drawLine(p, q, i == 0 ? majorGrid : gridPaint);
    }
    for (var j = minY; j <= maxY; j++) {
      final p = toScreen(minX.toDouble(), j.toDouble());
      final q = toScreen(maxX.toDouble(), j.toDouble());
      canvas.drawLine(p, q, j == 0 ? majorGrid : gridPaint);
    }

    // 축 (원점이 보이면 원점 통과, 아니면 테두리 쪽 기준축)
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    if (0 >= minX && 0 <= maxX) {
      canvas.drawLine(
        toScreen(0, minY.toDouble()),
        toScreen(0, maxY.toDouble()),
        axisPaint,
      );
    }
    if (0 >= minY && 0 <= maxY) {
      canvas.drawLine(
        toScreen(minX.toDouble(), 0),
        toScreen(maxX.toDouble(), 0),
        axisPaint,
      );
    }

    // 눈금 + 숫자 (격자 정밀도 = 좌표 라벨과 1:1)
    final tickPaint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.2;
    for (var i = minX; i <= maxX; i++) {
      if (i == 0) continue;
      final base = (0 >= minY && 0 <= maxY)
          ? toScreen(i.toDouble(), 0)
          : toScreen(i.toDouble(), minY.toDouble());
      canvas.drawLine(
        Offset(base.dx, base.dy - 4),
        Offset(base.dx, base.dy + 4),
        tickPaint,
      );
      _text(
        canvas,
        '$i',
        Offset(base.dx - 5, base.dy + 6),
        Colors.white60,
        fontSize: 9,
      );
    }
    for (var j = minY; j <= maxY; j++) {
      if (j == 0) continue;
      final base = (0 >= minX && 0 <= maxX)
          ? toScreen(0, j.toDouble())
          : toScreen(minX.toDouble(), j.toDouble());
      canvas.drawLine(
        Offset(base.dx - 4, base.dy),
        Offset(base.dx + 4, base.dy),
        tickPaint,
      );
      _text(
        canvas,
        '$j',
        Offset(base.dx - 16, base.dy - 6),
        Colors.white60,
        fontSize: 9,
      );
    }
    // 원점 O
    if (0 >= minX && 0 <= maxX && 0 >= minY && 0 <= maxY) {
      final o = toScreen(0, 0);
      _text(canvas, 'O', o + const Offset(4, 4), Colors.white54, fontSize: 10);
    }
    _text(
      canvas,
      'x',
      toScreen(
            maxX.toDouble(),
            (0 >= minY && 0 <= maxY) ? 0 : minY.toDouble(),
          ) +
          const Offset(-8, 10),
      Colors.white70,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(
            (0 >= minX && 0 <= maxX) ? 0 : minX.toDouble(),
            maxY.toDouble(),
          ) +
          const Offset(6, 0),
      Colors.white70,
      fontSize: 11,
    );
    // 테두리
    canvas.drawRect(
      Rect.fromLTWH(originX, originY, side, side),
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    void drawPoint(
      String name,
      double x,
      double y, {
      required String coordLabel,
      bool hi = false,
    }) {
      final p = toScreen(x, y);
      // 격자 교차점에 정확히 올려졌는지 확인용 십자 (작음)
      if (!hi) {
        canvas.drawLine(
          Offset(p.dx - 3, p.dy),
          Offset(p.dx + 3, p.dy),
          Paint()..color = Colors.white38,
        );
        canvas.drawLine(
          Offset(p.dx, p.dy - 3),
          Offset(p.dx, p.dy + 3),
          Paint()..color = Colors.white38,
        );
      }
      canvas.drawCircle(
        p,
        hi ? 7 : 5.5,
        Paint()..color = hi ? Colors.amberAccent : Colors.lightGreenAccent,
      );
      canvas.drawCircle(
        p,
        hi ? 7 : 5.5,
        Paint()
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      final label = coordLabel.isEmpty ? name : '$name $coordLabel';
      _text(
        canvas,
        label,
        p + Offset(-10, hi ? -28 : -22),
        hi ? Colors.amberAccent : Colors.white,
        fontSize: 11,
      );
    }

    if (type == 'locus_v' || type == 'locus_h') {
      final lineAt = parseNum(0) ?? 0;
      final dash = Colors.orangeAccent.withValues(alpha: 0.9);
      if (type == 'locus_v') {
        _drawDashedLine(
          canvas,
          toScreen(lineAt, minY.toDouble()),
          toScreen(lineAt, maxY.toDouble()),
          dash,
        );
        _text(
          canvas,
          'x=${lineAt == lineAt.roundToDouble() ? lineAt.round() : lineAt}',
          toScreen(lineAt, maxY.toDouble()) + const Offset(6, 4),
          Colors.orangeAccent,
          fontSize: 11,
        );
      } else {
        _drawDashedLine(
          canvas,
          toScreen(minX.toDouble(), lineAt),
          toScreen(maxX.toDouble(), lineAt),
          dash,
        );
        _text(
          canvas,
          'y=${lineAt == lineAt.roundToDouble() ? lineAt.round() : lineAt}',
          toScreen(maxX.toDouble(), lineAt) + const Offset(-28, -14),
          Colors.orangeAccent,
          fontSize: 11,
        );
      }
      final n1x = parseNum(1);
      final n1y = parseNum(2);
      if (n1x != null && n1y != null) {
        drawPoint(
          pName,
          n1x,
          n1y,
          coordLabel: '(${raw(1)}, ${raw(2)})',
          hi: true,
        );
      }
      final n2x = parseNum(3);
      final n2y = parseNum(4);
      if (n2x != null && n2y != null) {
        drawPoint('P′', n2x, n2y, coordLabel: '(${raw(3)}, ${raw(4)})');
      }
      if (caption.isNotEmpty) {
        _text(
          canvas,
          caption,
          Offset(originX + 4, math.max(2.0, originY - 14)),
          Colors.orangeAccent,
          fontSize: 11,
        );
      }
      return;
    }

    if (type == 'reflect') {
      _drawDashedLine(
        canvas,
        toScreen(minX.toDouble(), 0),
        toScreen(maxX.toDouble(), 0),
        Colors.cyanAccent.withValues(alpha: 0.85),
      );
      _text(
        canvas,
        '거울 (x축)',
        toScreen(maxX.toDouble() - 0.4, 0) + const Offset(-52, 8),
        Colors.cyanAccent,
        fontSize: 10,
      );
      if (!givenB) {
        drawPoint(
          'B',
          ax.toDouble(),
          ay.toDouble(),
          coordLabel: labelXY(0, 1, ax, ay),
        );
        if (caption.isNotEmpty) {
          _text(
            canvas,
            caption,
            Offset(originX + 4, math.max(2.0, originY - 14)),
            Colors.orangeAccent,
            fontSize: 11,
          );
        }
        return;
      }
      final bpx = bx.toDouble();
      final bpy = -by.toDouble();
      final aScrR = toScreen(ax.toDouble(), ay.toDouble());
      final bScrR = toScreen(bx.toDouble(), by.toDouble());
      final bpScr = toScreen(bpx, bpy);
      _drawDashedLine(canvas, aScrR, bpScr, Colors.orangeAccent);
      _drawDashedLine(canvas, bScrR, bpScr, Colors.white54);
      if (givenP) {
        final pScrR = toScreen(pxD, pyD);
        canvas.drawLine(
          aScrR,
          pScrR,
          Paint()
            ..color = Colors.amberAccent
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawLine(
          pScrR,
          bScrR,
          Paint()
            ..color = Colors.lightGreenAccent
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
        drawPoint(pName, pxD, pyD, coordLabel: '', hi: true);
      }
      drawPoint(
        'A',
        ax.toDouble(),
        ay.toDouble(),
        coordLabel: labelXY(0, 1, ax, ay),
      );
      drawPoint(
        'B',
        bx.toDouble(),
        by.toDouble(),
        coordLabel: labelXY(2, 3, bx, by),
      );
      drawPoint("B′", bpx, bpy, coordLabel: '');
      if (caption.isNotEmpty) {
        _text(
          canvas,
          caption,
          Offset(originX + 4, math.max(2.0, originY - 14)),
          Colors.orangeAccent,
          fontSize: 11,
        );
      }
      return;
    }

    if (type == 'perp_bisector') {
      final mx = (ax + bx) / 2;
      final my = (ay + by) / 2;
      final dx = bx - ax;
      final dy = by - ay;
      // 수직 방향 (-dy, dx)
      final aScrP = toScreen(ax.toDouble(), ay.toDouble());
      final bScrP = toScreen(bx.toDouble(), by.toDouble());
      canvas.drawLine(
        aScrP,
        bScrP,
        Paint()
          ..color = Colors.white54
          ..strokeWidth = 1.8,
      );
      final spanL = math.max(maxX - minX, maxY - minY).toDouble();
      final len = math.sqrt(dx * dx + dy * dy);
      if (len > 1e-6) {
        final ux = -dy / len;
        final uy = dx / len;
        _drawDashedLine(
          canvas,
          toScreen(mx - ux * spanL, my - uy * spanL),
          toScreen(mx + ux * spanL, my + uy * spanL),
          Colors.orangeAccent,
        );
      }
      drawPoint(
        'A',
        ax.toDouble(),
        ay.toDouble(),
        coordLabel: labelXY(0, 1, ax, ay),
      );
      drawPoint(
        'B',
        bx.toDouble(),
        by.toDouble(),
        coordLabel: labelXY(2, 3, bx, by),
      );
      drawPoint('M', mx, my, coordLabel: '');
      if (givenP) {
        drawPoint(pName, pxD, pyD, coordLabel: '', hi: true);
      }
      _text(
        canvas,
        caption.isNotEmpty ? caption : '자취: 수직이등분선',
        Offset(originX + 4, math.max(2.0, originY - 14)),
        Colors.orangeAccent,
        fontSize: 11,
      );
      return;
    }

    if (type == 'area') {
      final areaCx = parseNum(4) ?? 0;
      final areaCy = parseNum(5) ?? 0;
      final a = toScreen(ax.toDouble(), ay.toDouble());
      final b = toScreen(bx.toDouble(), by.toDouble());
      final c = toScreen(areaCx, areaCy);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(c.dx, c.dy)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.lightBlueAccent.withValues(alpha: 0.18)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white70
          ..strokeWidth = 2.2
          ..style = PaintingStyle.stroke,
      );
      drawPoint(
        'A',
        ax.toDouble(),
        ay.toDouble(),
        coordLabel: labelXY(0, 1, ax, ay),
      );
      drawPoint(
        'B',
        bx.toDouble(),
        by.toDouble(),
        coordLabel: labelXY(2, 3, bx, by),
      );
      drawPoint('C', areaCx, areaCy, coordLabel: labelXY(4, 5, areaCx, areaCy));
      if (caption.isNotEmpty) {
        _text(
          canvas,
          caption,
          Offset(originX + 4, math.max(2.0, originY - 14)),
          Colors.amberAccent,
          fontSize: 11,
        );
      }
      return;
    }

    if (type == 'centroid') {
      final a = toScreen(ax.toDouble(), ay.toDouble());
      final b = toScreen(bx.toDouble(), by.toDouble());
      final c = toScreen(cx.toDouble(), cy.toDouble());
      final g = toScreen(gxD, gyD);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(c.dx, c.dy)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.lightBlueAccent.withValues(alpha: 0.12)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white70
          ..strokeWidth = 2.2
          ..style = PaintingStyle.stroke,
      );
      // 중선: 꼭짓점 → 대변 중점 (G는 2:1)
      final ma = Offset((bx + cx) / 2, (by + cy) / 2);
      final mb = Offset((ax + cx) / 2, (ay + cy) / 2);
      final mc = Offset((ax + bx) / 2, (ay + by) / 2);
      final maS = toScreen(ma.dx, ma.dy);
      final mbS = toScreen(mb.dx, mb.dy);
      final mcS = toScreen(mc.dx, mc.dy);
      _drawDashedLine(
        canvas,
        a,
        maS,
        Colors.amberAccent.withValues(alpha: 0.85),
      );
      _drawDashedLine(canvas, b, mbS, Colors.white38);
      _drawDashedLine(canvas, c, mcS, Colors.white38);
      canvas.drawCircle(maS, 4, Paint()..color = Colors.orangeAccent);
      _text(
        canvas,
        'M',
        maS + const Offset(6, 4),
        Colors.orangeAccent,
        fontSize: 11,
      );
      if (caption.contains('2:1')) {
        _text(
          canvas,
          '2:1',
          Offset((a.dx + g.dx) / 2 - 12, (a.dy + g.dy) / 2 - 10),
          Colors.amberAccent,
          fontSize: 12,
        );
      }
      // A,B,C: 좌표 라벨 = 격자 눈금과 일치
      drawPoint('A', ax.toDouble(), ay.toDouble(), coordLabel: '($ax, $ay)');
      drawPoint('B', bx.toDouble(), by.toDouble(), coordLabel: '($bx, $by)');
      drawPoint('C', cx.toDouble(), cy.toDouble(), coordLabel: '($cx, $cy)');
      // G: 위치만 표시 (좌표 숫자는 객관식 정답 스포일러 방지)
      drawPoint('G', gxD, gyD, coordLabel: '', hi: true);
      _text(
        canvas,
        caption.isNotEmpty ? caption : '무게중심 G (좌표를 고르시오)',
        Offset(size.width * 0.03, size.height * 0.01),
        Colors.amberAccent,
        fontSize: 11,
      );
      return;
    }

    if (type == 'distance') {
      if (givenA && givenB) {
        final aScrD = toScreen(ax.toDouble(), ay.toDouble());
        final bScrD = toScreen(bx.toDouble(), by.toDouble());
        canvas.drawLine(
          aScrD,
          bScrD,
          Paint()
            ..color = Colors.lightGreenAccent
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
        if ((bx - ax).abs() > 1e-9 && (by - ay).abs() > 1e-9) {
          final corner = toScreen(bx.toDouble(), ay.toDouble());
          _drawDashedLine(canvas, aScrD, corner, Colors.white38);
          _drawDashedLine(canvas, corner, bScrD, Colors.white38);
        }
      }
      if (givenA) {
        drawPoint(
          'A',
          ax.toDouble(),
          ay.toDouble(),
          coordLabel: labelXY(0, 1, ax, ay),
        );
      }
      if (givenB) {
        drawPoint(
          'B',
          bx.toDouble(),
          by.toDouble(),
          coordLabel: labelXY(2, 3, bx, by),
        );
      }
      if (givenP) {
        drawPoint(pName, pxD, pyD, coordLabel: '', hi: true);
      }
      if (caption.isNotEmpty) {
        _text(
          canvas,
          caption,
          Offset(originX + 4, math.max(2.0, originY - 14)),
          Colors.white70,
          fontSize: 10,
        );
      }
      return;
    }

    final aScr = toScreen(ax.toDouble(), ay.toDouble());
    final bScr = toScreen(bx.toDouble(), by.toDouble());
    final pScr = toScreen(pxD, pyD);

    // AB 직선(외분이면 연장 포함 보이도록 살짝 확장)
    final abDx = bScr.dx - aScr.dx;
    final abDy = bScr.dy - aScr.dy;
    final extend = type == 'external' ? 0.25 : 0.08;
    final aExt = Offset(aScr.dx - abDx * extend, aScr.dy - abDy * extend);
    final bExt = Offset(bScr.dx + abDx * extend, bScr.dy + abDy * extend);
    canvas.drawLine(
      aExt,
      bExt,
      Paint()
        ..color = Colors.white38
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // 상단 캡션은 짧게 (공간은 그래프에)
    if (type == 'internal' || type == 'external') {
      _text(
        canvas,
        type == 'internal' ? '내분' : '외분',
        Offset(originX + 4, math.max(2.0, originY - 14)),
        Colors.white70,
        fontSize: 11,
      );
    } else if (caption.isNotEmpty) {
      _text(
        canvas,
        caption,
        Offset(originX + 4, math.max(2.0, originY - 14)),
        Colors.white70,
        fontSize: 10,
      );
    } else if (type == 'midpoint') {
      _text(
        canvas,
        '중점',
        Offset(originX + 4, math.max(2.0, originY - 14)),
        Colors.white70,
        fontSize: 11,
      );
    }

    // AP / PB 선분 (직선 위 거리)
    canvas.drawLine(
      aScr,
      pScr,
      Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.95)
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      pScr,
      bScr,
      Paint()
        ..color = Colors.lightGreenAccent.withValues(alpha: 0.9)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    /// 비율 직관: A–P / P–B 위를 곡선(호)으로 연결하고 m, n 표시
    void drawRatioArc(
      Offset from,
      Offset to,
      String ratioPart,
      Color color, {
      bool flip = false,
    }) {
      final dx = to.dx - from.dx;
      final dy = to.dy - from.dy;
      final len = math.sqrt(dx * dx + dy * dy);
      if (len < 8) return;
      final ux = dx / len;
      final uy = dy / len;
      // 선분 수직 방향 (화면 위쪽이 우선)
      var nx = -uy;
      var ny = ux;
      if (flip) {
        nx = -nx;
        ny = -ny;
      }
      // 위쪽(화면 y 감소)으로 휘도록 부호 선택
      if (ny > 0) {
        nx = -nx;
        ny = -ny;
      }
      final bulge = math.min(32.0, math.max(16.0, len * 0.32));
      final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
      final ctrl = mid + Offset(nx * bulge, ny * bulge);
      final path = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, to.dx, to.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      // 호의 끝쪽 짧은 틱 (비율 구간 강조)
      final tick = 5.0;
      canvas.drawLine(
        from,
        from + Offset(nx * tick, ny * tick),
        Paint()
          ..color = color
          ..strokeWidth = 1.6,
      );
      canvas.drawLine(
        to,
        to + Offset(nx * tick, ny * tick),
        Paint()
          ..color = color
          ..strokeWidth = 1.6,
      );
      _text(
        canvas,
        ratioPart,
        ctrl + const Offset(-6, -12),
        color,
        fontSize: 14,
      );
    }

    if (type == 'internal' || type == 'external') {
      drawRatioArc(aScr, pScr, mLabel, Colors.amberAccent);
      drawRatioArc(pScr, bScr, nLabel, Colors.lightGreenAccent);
      // 하단: AP:PB = m:n 만 깔끔히
      _drawSegmentPhrase(
        canvas,
        Offset(originX + 4, originY + side + 6),
        const Color(0xFF80DEEA),
        13,
        ['AP', ':', 'PB', '=', mLabel, ':', nLabel],
      );
    }

    // 점 라벨: A, B, P (좌표는 작게 / 미지는 ?)
    // A·B는 이름 위주, 좌표는 한 줄 아래
    void drawNamedPoint(
      String name,
      double x,
      double y, {
      required String coordLabel,
      bool hi = false,
      Color fill = Colors.lightGreenAccent,
    }) {
      final p = toScreen(x, y);
      canvas.drawCircle(p, hi ? 8 : 6.5, Paint()..color = fill);
      canvas.drawCircle(
        p,
        hi ? 8 : 6.5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      // 이름 A / B / P 크게
      _text(
        canvas,
        name,
        p + Offset(hi ? -6 : -5, hi ? -30 : -26),
        hi ? Colors.amberAccent : Colors.white,
        fontSize: hi ? 15 : 14,
      );
      // 좌표는 점 아래 작게
      if (coordLabel.isNotEmpty) {
        _text(
          canvas,
          coordLabel,
          p + const Offset(-14, 10),
          Colors.white60,
          fontSize: 10,
        );
      }
    }

    final aCoord = labelXY(0, 1, ax, ay);
    final bCoord = labelXY(2, 3, bx, by);
    // P 좌표: ? 가 있으면 스포일러 방지로 생략, 모두 알 때만 표시
    final pCoordRaw = labelXY(6, 7, pxD.round(), pyD.round());
    final pCoord = (pCoordRaw.contains('?')) ? '' : pCoordRaw;

    drawNamedPoint(
      'A',
      ax.toDouble(),
      ay.toDouble(),
      coordLabel: aCoord,
      fill: const Color(0xFF80D8FF),
    );
    drawNamedPoint(
      'B',
      bx.toDouble(),
      by.toDouble(),
      coordLabel: bCoord,
      fill: const Color(0xFFB9F6CA),
    );
    drawNamedPoint(
      pName,
      pxD,
      pyD,
      coordLabel: pCoord,
      hi: true,
      fill: Colors.amberAccent,
    );
  }

  /// labels: [type, caption]  type=slope|equation
  /// markedSides: [m₁, b₁, px, py, m₂, b₂Sample]
  /// m은 "2" 또는 "1/2". m₂·b₂Sample = 수직인 **예시** 직선 (정답 직선과 b가 다를 수 있음)
  void _drawPerpendicularLines(Canvas canvas, Size size, Paint paint) {
    final type = extras.labels.isNotEmpty ? extras.labels[0] : 'slope';
    final caption = extras.labels.length > 1 ? extras.labels[1] : '';
    final s = extras.markedSides;

    (int num, int den) parseM(String raw) {
      final t = raw.trim();
      if (t.isEmpty || t == '?') return (0, 1);
      final parts = t.split('/');
      if (parts.length == 2) {
        final n = int.tryParse(parts[0]) ?? 0;
        final d = int.tryParse(parts[1]) ?? 1;
        return (n, d == 0 ? 1 : d);
      }
      return (int.tryParse(t) ?? 0, 1);
    }

    final (m1n, m1d) = parseM(s.isNotEmpty ? s[0] : '0');
    final b1 = s.length > 1 ? (int.tryParse(s[1]) ?? 0) : 0;
    final hasP = s.length > 3 && s[2].isNotEmpty && s[3].isNotEmpty;
    final px = hasP ? (int.tryParse(s[2]) ?? 0) : 0;
    final py = hasP ? (int.tryParse(s[3]) ?? 0) : 0;
    final hasM2 = s.length > 4 && s[4].isNotEmpty;
    var (m2n, m2d) = hasM2 ? parseM(s[4]) : (0, 1);
    // m2 미지정 시 ℓ에 수직인 기울기를 직접 계산
    if (!hasM2 || (m2n == 0 && m2d == 1 && s[4] != '0')) {
      if (m1n == 0) {
        m2n = 1;
        m2d = 0; // 수직선 x=const 는 별도 처리 대신 큰 기울기 근사 피함
      } else {
        m2n = -m1d;
        m2d = m1n;
      }
    }
    final b2 = s.length > 5 && s[5].isNotEmpty ? (int.tryParse(s[5]) ?? 1) : 1;

    double yAt(int mNum, int mDen, int b, double x) {
      if (mDen == 0) return b.toDouble();
      return (mNum * x + b * mDen) / mDen;
    }

    // 범위: 두 직선·점 P가 잘 보이도록 샘플 점 수집
    final sampleXs = <double>[-4, -2, 0, 2, 4, 6];
    final pts = <(double, double)>[];
    for (final x in sampleXs) {
      pts.add((x, yAt(m1n, m1d, b1, x)));
      if (m2d != 0) pts.add((x, yAt(m2n, m2d, b2, x)));
    }
    if (hasP) pts.add((px.toDouble(), py.toDouble()));
    pts.add((0, 0));

    var minX = pts.map((e) => e.$1).reduce(math.min);
    var maxX = pts.map((e) => e.$1).reduce(math.max);
    var minY = pts.map((e) => e.$2).reduce(math.min);
    var maxY = pts.map((e) => e.$2).reduce(math.max);
    minX = minX.floor() - 1.0;
    maxX = maxX.ceil() + 1.0;
    minY = minY.floor() - 1.0;
    maxY = maxY.ceil() + 1.0;
    if (maxX - minX < 6) {
      final mid = (minX + maxX) / 2;
      minX = mid - 3;
      maxX = mid + 3;
    }
    if (maxY - minY < 6) {
      final mid = (minY + maxY) / 2;
      minY = mid - 3;
      maxY = mid + 3;
    }
    final span = math.max(maxX - minX, maxY - minY);
    final midX = (minX + maxX) / 2;
    final midY = (minY + maxY) / 2;
    minX = midX - span / 2;
    maxX = midX + span / 2;
    minY = midY - span / 2;
    maxY = midY + span / 2;

    final marginL = 30.0, marginR = 18.0, marginT = 20.0, marginB = 26.0;
    final plotW = size.width - marginL - marginR;
    final plotH = size.height - marginT - marginB;
    final side = math.min(plotW, plotH);
    final ox = marginL + (plotW - side) / 2;
    final oy = marginT + (plotH - side) / 2;
    final unit = side / span;

    Offset toScreen(double x, double y) {
      return Offset(ox + (x - minX) * unit, oy + side - (y - minY) * unit);
    }

    // 배경·격자
    canvas.drawRect(
      Rect.fromLTWH(ox, oy, side, side),
      Paint()..color = Colors.black.withValues(alpha: 0.15),
    );
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    final iMinX = minX.ceil();
    final iMaxX = maxX.floor();
    final iMinY = minY.ceil();
    final iMaxY = maxY.floor();
    for (var i = iMinX; i <= iMaxX; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
    }
    for (var j = iMinY; j <= iMaxY; j++) {
      canvas.drawLine(
        toScreen(minX, j.toDouble()),
        toScreen(maxX, j.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.6;
    if (0 >= minX && 0 <= maxX) {
      canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);
    }
    if (0 >= minY && 0 <= maxY) {
      canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    }
    canvas.drawRect(
      Rect.fromLTWH(ox, oy, side, side),
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 직선 클리핑: 플롯 경계와 교점 두 개로 그림
    void drawClippedLine(
      int mNum,
      int mDen,
      int b,
      Color color, {
      double width = 2.5,
      bool dashed = false,
    }) {
      // x = min/max 및 y = min/max 경계 교점 수집
      final hits = <Offset>[];
      void tryAdd(double x, double y) {
        const eps = 1e-6;
        if (x >= minX - eps &&
            x <= maxX + eps &&
            y >= minY - eps &&
            y <= maxY + eps) {
          hits.add(toScreen(x, y));
        }
      }

      if (mDen == 0) {
        // 수직선 x = b (여기선 b를 x 좌표로 쓰지 않음 — mDen=0 미사용)
        return;
      }
      // y = m x + b  →  좌·우 경계
      tryAdd(minX, yAt(mNum, mDen, b, minX));
      tryAdd(maxX, yAt(mNum, mDen, b, maxX));
      // 상·하 경계: x = (y - b) * den / num
      if (mNum != 0) {
        for (final y in [minY, maxY]) {
          final x = (y - b) * mDen / mNum;
          tryAdd(x, y);
        }
      }
      // 중복 제거 후 끝점 2개
      if (hits.length < 2) return;
      hits.sort(
        (a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy),
      );
      final p1 = hits.first;
      final p2 = hits.last;
      final stroke = Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      if (!dashed) {
        canvas.drawLine(p1, p2, stroke);
        return;
      }
      // 점선
      final dx = p2.dx - p1.dx;
      final dy = p2.dy - p1.dy;
      final len = math.sqrt(dx * dx + dy * dy);
      if (len < 1) return;
      const dash = 8.0;
      const gap = 5.0;
      var t = 0.0;
      while (t < len) {
        final t2 = math.min(t + dash, len);
        canvas.drawLine(
          Offset(p1.dx + dx * t / len, p1.dy + dy * t / len),
          Offset(p1.dx + dx * t2 / len, p1.dy + dy * t2 / len),
          stroke,
        );
        t += dash + gap;
      }
    }

    // ℓ (제시 직선) — 초록 실선
    drawClippedLine(m1n, m1d, b1, const Color(0xFF69F0AE), width: 2.8);
    final labelX = (minX + maxX) / 2;
    final labelY1 = yAt(m1n, m1d, b1, labelX);
    _text(
      canvas,
      'ℓ',
      toScreen(labelX, labelY1) + const Offset(8, -16),
      const Color(0xFF69F0AE),
      fontSize: 13,
    );

    // 수직 예시 직선 — 주황 점선 (m1·m2 = −1 보장)
    drawClippedLine(
      m2n,
      m2d,
      b2,
      const Color(0xFFFFB74D),
      width: 2.4,
      dashed: true,
    );
    final labelY2 = yAt(m2n, m2d, b2, labelX * 0.6 + minX * 0.4);
    _text(
      canvas,
      '⊥',
      toScreen(labelX * 0.6 + minX * 0.4, labelY2) + const Offset(6, 8),
      const Color(0xFFFFB74D),
      fontSize: 12,
    );

    // 방정식 유형: 점 P
    if (type == 'equation' && hasP) {
      final pt = toScreen(px.toDouble(), py.toDouble());
      canvas.drawCircle(pt, 6.5, Paint()..color = const Color(0xFFFFD54F));
      canvas.drawCircle(
        pt,
        6.5,
        Paint()
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      _text(
        canvas,
        'P($px, $py)',
        pt + const Offset(-12, -24),
        const Color(0xFFFFD54F),
        fontSize: 11,
      );
    }

    if (caption.isNotEmpty) {
      _text(
        canvas,
        caption,
        Offset(size.width * 0.03, size.height * 0.01),
        Colors.white70,
        fontSize: 10,
      );
    } else {
      _text(
        canvas,
        'ℓ ⊥ 점선 직선  (m₁·m₂ = −1)',
        Offset(size.width * 0.03, size.height * 0.01),
        Colors.white54,
        fontSize: 10,
      );
    }
  }

  /// labels: [type, caption]  type=general|slope|inverse
  /// markedSides: general [a,b,c,px,py] / slope [m,b,px,py]
  /// 고정 좌표평면 x∈[-6,6], y∈[-6,6] 위에 점 P·직선 ℓ·수선·거리 d 표시.
  void _drawPointLineDistance(Canvas canvas, Size size, Paint paint) {
    const minX = -6.0;
    const maxX = 6.0;
    const minY = -6.0;
    const maxY = 6.0;
    const range = 12.0; // max - min

    final type = extras.labels.isNotEmpty ? extras.labels[0] : 'general';
    final caption = extras.labels.length > 1 ? extras.labels[1] : '';
    final s = extras.markedSides;

    // 정사각 플롯 영역 (축척 왜곡 방지)
    final padL = 28.0;
    final padR = 18.0;
    final padT = caption.isNotEmpty ? 22.0 : 14.0;
    final padB = 22.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2; // 상단
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    late double px;
    late double py;
    if (type == 'slope' || type == 'inverse') {
      px = s.length > 2 ? (double.tryParse(s[2]) ?? 0) : 0;
      py = s.length > 3 ? (double.tryParse(s[3]) ?? 0) : 0;
    } else {
      px = s.length > 3 ? (double.tryParse(s[3]) ?? 0) : 0;
      py = s.length > 4 ? (double.tryParse(s[4]) ?? 0) : 0;
    }

    double a = 1, b = 1, c = 0;
    if (type == 'general') {
      a = double.tryParse(s.isNotEmpty ? s[0] : '1') ?? 1;
      b = double.tryParse(s.length > 1 ? s[1] : '1') ?? 1;
      c = double.tryParse(s.length > 2 ? s[2] : '0') ?? 0;
    } else {
      final m = double.tryParse(s.isNotEmpty ? s[0] : '1') ?? 1;
      final lineB = double.tryParse(s.length > 1 ? s[1] : '0') ?? 0;
      a = m;
      b = -1;
      c = lineB;
    }

    // 수선의 발 H
    final denom = a * a + b * b;
    final t = denom.abs() < 1e-12 ? 0.0 : (a * px + b * py + c) / denom;
    final hx = px - a * t;
    final hy = py - b * t;

    double yAt(double x) {
      if (b.abs() < 1e-12) return 0;
      return (-a * x - c) / b;
    }

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot; // y↑ 화면↑
      return Offset(sx, sy);
    }

    // 플롯 박스 클리핑
    canvas.save();
    canvas.clipRect(plotRect);

    // 배경
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    // 격자 (1 단위)
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        gridPaint,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        gridPaint,
      );
    }

    // 좌표축
    final axisPaint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.6;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axisPaint);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axisPaint);

    // 눈금 숫자 (2 간격, 0 제외)
    for (final i in [-6, -4, -2, 2, 4, 6]) {
      final onX = toScreen(i.toDouble(), 0);
      final onY = toScreen(0, i.toDouble());
      canvas.drawLine(
        onX + const Offset(0, -3),
        onX + const Offset(0, 3),
        axisPaint,
      );
      canvas.drawLine(
        onY + const Offset(-3, 0),
        onY + const Offset(3, 0),
        axisPaint,
      );
      _text(
        canvas,
        '$i',
        onX + const Offset(-5, 5),
        Colors.white38,
        fontSize: 9,
      );
      if (i != 0) {
        _text(
          canvas,
          '$i',
          onY + const Offset(5, -6),
          Colors.white38,
          fontSize: 9,
        );
      }
    }

    // 직선 ℓ — 사각형 [-6,6]² 과 교점으로 클리핑
    final linePaint = Paint()
      ..color = Colors.lightGreenAccent
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final clipped = _clipLineToSquare(a, b, c, minX, maxX, minY, maxY);
    Offset? lineLabelScreen;
    if (clipped != null) {
      canvas.drawLine(
        toScreen(clipped.$1, clipped.$2),
        toScreen(clipped.$3, clipped.$4),
        linePaint,
      );
      final mx = (clipped.$1 + clipped.$3) / 2;
      final my = (clipped.$2 + clipped.$4) / 2;
      lineLabelScreen = toScreen(mx, my);
    }

    final pScreen = toScreen(px, py);
    final hScreen = toScreen(hx, hy);
    final pIn = _inSquare(px, py, minX, maxX, minY, maxY);
    final hIn = _inSquare(hx, hy, minX, maxX, minY, maxY);

    // 수선 PH — 굵은 실선으로 d 구간을 분명히
    final phPaint = Paint()
      ..color = const Color(0xFFFF8A65)
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    if (pIn ||
        hIn ||
        _segmentHitsSquare(px, py, hx, hy, minX, maxX, minY, maxY)) {
      canvas.drawLine(pScreen, hScreen, phPaint);
    }

    if (hIn) {
      canvas.drawCircle(hScreen, 6.0, Paint()..color = Colors.cyanAccent);
      canvas.drawCircle(
        hScreen,
        6.0,
        Paint()
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }
    if (pIn) {
      canvas.drawCircle(pScreen, 7.5, Paint()..color = Colors.amberAccent);
      canvas.drawCircle(
        pScreen,
        7.5,
        Paint()
          ..color = Colors.amber.shade200
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // 직각 표시
    final dx = hScreen.dx - pScreen.dx;
    final dy = hScreen.dy - pScreen.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (hIn && pIn && len > 8) {
      const corner = 12.0;
      final fromHtoP = pScreen - hScreen;
      final uHP = fromHtoP / fromHtoP.distance;
      Offset lineDirScreen;
      if (b.abs() < 1e-12) {
        lineDirScreen = const Offset(0, 1);
      } else {
        final pA = toScreen(hx - 0.5, yAt(hx - 0.5));
        final pB = toScreen(hx + 0.5, yAt(hx + 0.5));
        final v = pB - pA;
        final L = v.distance;
        lineDirScreen = L < 1e-6 ? const Offset(1, 0) : v / L;
      }
      var uLine = lineDirScreen;
      if ((uLine.dx * uHP.dx + uLine.dy * uHP.dy).abs() > 0.85) {
        uLine = Offset(-uLine.dy, uLine.dx);
      }
      final r1 = hScreen + uHP * corner;
      final r2 = hScreen + uLine * corner;
      final r3 = hScreen + uHP * corner + uLine * corner;
      final rightPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke;
      canvas.drawLine(r1, r3, rightPaint);
      canvas.drawLine(r2, r3, rightPaint);
    }

    // PH 양끝 화살촉 (거리 구간 강조)
    void drawArrowHead(Offset from, Offset to) {
      final v = to - from;
      final L = v.distance;
      if (L < 1e-6) return;
      final u = v / L;
      final n = Offset(-u.dy, u.dx);
      const ah = 11.0;
      const aw = 5.5;
      final tip = to;
      final base = to - u * ah;
      final path = Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(base.dx + n.dx * aw, base.dy + n.dy * aw)
        ..lineTo(base.dx - n.dx * aw, base.dy - n.dy * aw)
        ..close();
      canvas.drawPath(path, Paint()..color = const Color(0xFFFFAB91));
    }

    if (pIn && hIn && len > 20) {
      drawArrowHead(pScreen, hScreen);
      drawArrowHead(hScreen, pScreen);
    }

    // 테두리
    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    canvas.restore();

    // 라벨 (클리핑 해제 후)
    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );
    if (lineLabelScreen != null) {
      _text(
        canvas,
        'ℓ',
        lineLabelScreen + const Offset(10, -16),
        Colors.lightGreenAccent,
        fontSize: 15,
      );
    }

    if (hIn) {
      _text(
        canvas,
        'H (수선의 발)',
        hScreen + const Offset(10, -6),
        Colors.cyanAccent,
        fontSize: 12,
      );
    }
    if (pIn) {
      final pLabel = (px == px.roundToDouble() && py == py.roundToDouble())
          ? 'P(${px.round()}, ${py.round()})'
          : 'P';
      _text(
        canvas,
        pLabel,
        pScreen + const Offset(-22, -24),
        Colors.amberAccent,
        fontSize: 14,
      );
    }

    // d 라벨 — 값까지 크게 표시
    if (pIn && hIn && len > 12) {
      final mid = Offset(
        (pScreen.dx + hScreen.dx) / 2,
        (pScreen.dy + hScreen.dy) / 2,
      );
      final nlen = len < 1e-6 ? 1.0 : len;
      final nx = -dy / nlen;
      final ny = dx / nlen;
      // 수선 옆쪽으로 띄워 선과 겹치지 않게
      final dPos = mid + Offset(nx * 18, ny * 18);

      // 수학적 거리 값 (정수·2√2 형태)
      final rawD = (a * px + b * py + c).abs() / math.sqrt(a * a + b * b);
      String dStr;
      if ((rawD - rawD.roundToDouble()).abs() < 1e-9) {
        dStr = '${rawD.round()}';
      } else {
        final nAbs = (a * px + b * py + c).abs().round();
        final denSq = (a * a + b * b).round().clamp(1, 1 << 30);
        final numSq = nAbs * nAbs;
        final g = numSq.gcd(denSq);
        final nn = numSq ~/ g;
        final dd = denSq ~/ g;
        if (dd == 1) {
          var c2 = 1;
          var r2 = nn;
          for (var i = 2; i * i <= r2; i++) {
            while (r2 % (i * i) == 0) {
              r2 ~/= i * i;
              c2 *= i;
            }
          }
          dStr = r2 == 1 ? '$c2' : (c2 == 1 ? '√$r2' : '$c2√$r2');
        } else {
          // √(nn/dd) ≈ 소수 한 자리
          dStr = rawD.toStringAsFixed(1);
        }
      }

      // 배경 칩으로 d 강조
      final label = 'd = $dStr';
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Color(0xFFFFAB91),
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final chip = Rect.fromLTWH(
        dPos.dx - 4,
        dPos.dy - tp.height / 2 - 3,
        tp.width + 10,
        tp.height + 6,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(chip, const Radius.circular(6)),
        Paint()..color = Colors.black.withValues(alpha: 0.55),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(chip, const Radius.circular(6)),
        Paint()
          ..color = const Color(0xFFFFAB91).withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      tp.paint(canvas, Offset(dPos.dx + 1, dPos.dy - tp.height / 2));

      // 수선 중간의 짧은 가로 턱 (치수선 느낌)
      final tickN = Offset(nx, ny);
      final tickHalf = 7.0;
      canvas.drawLine(
        mid - tickN * tickHalf,
        mid + tickN * tickHalf,
        Paint()
          ..color = const Color(0xFFFFAB91)
          ..strokeWidth = 2.0,
      );
    }

    if (caption.isNotEmpty) {
      _text(
        canvas,
        caption,
        Offset(ox, math.max(2.0, oy - 16)),
        Colors.white70,
        fontSize: 11,
      );
    }
  }

  bool _inSquare(
    double x,
    double y,
    double minX,
    double maxX,
    double minY,
    double maxY,
  ) =>
      x >= minX - 1e-9 &&
      x <= maxX + 1e-9 &&
      y >= minY - 1e-9 &&
      y <= maxY + 1e-9;

  bool _segmentHitsSquare(
    double x1,
    double y1,
    double x2,
    double y2,
    double minX,
    double maxX,
    double minY,
    double maxY,
  ) {
    // 간단: 양 끝 또는 중점이 안이면 true (충분)
    if (_inSquare(x1, y1, minX, maxX, minY, maxY)) return true;
    if (_inSquare(x2, y2, minX, maxX, minY, maxY)) return true;
    final mx = (x1 + x2) / 2;
    final my = (y1 + y2) / 2;
    return _inSquare(mx, my, minX, maxX, minY, maxY);
  }

  /// ax+by+c=0 과 사각형 [minX,maxX]×[minY,maxY] 의 교선분 (있으면)
  (double, double, double, double)? _clipLineToSquare(
    double a,
    double b,
    double c,
    double minX,
    double maxX,
    double minY,
    double maxY,
  ) {
    final pts = <Offset>[];

    void tryAdd(double x, double y) {
      if (x < minX - 1e-9 || x > maxX + 1e-9) return;
      if (y < minY - 1e-9 || y > maxY + 1e-9) return;
      for (final p in pts) {
        if ((p.dx - x).abs() < 1e-7 && (p.dy - y).abs() < 1e-7) return;
      }
      pts.add(Offset(x, y));
    }

    // 수직선 x = -c/a
    if (b.abs() < 1e-12) {
      if (a.abs() < 1e-12) return null;
      final vx = -c / a;
      if (vx < minX - 1e-9 || vx > maxX + 1e-9) return null;
      return (vx, minY, vx, maxY);
    }
    // 수평선 y = -c/b
    if (a.abs() < 1e-12) {
      final hy = -c / b;
      if (hy < minY - 1e-9 || hy > maxY + 1e-9) return null;
      return (minX, hy, maxX, hy);
    }

    // 네 변과의 교점
    for (final x in [minX, maxX]) {
      final y = (-a * x - c) / b;
      tryAdd(x, y);
    }
    for (final y in [minY, maxY]) {
      final x = (-b * y - c) / a;
      tryAdd(x, y);
    }

    if (pts.length < 2) return null;
    var bestI = 0;
    var bestJ = 1;
    var bestD = -1.0;
    for (var i = 0; i < pts.length; i++) {
      for (var j = i + 1; j < pts.length; j++) {
        final d = (pts[i] - pts[j]).distance;
        if (d > bestD) {
          bestD = d;
          bestI = i;
          bestJ = j;
        }
      }
    }
    return (pts[bestI].dx, pts[bestI].dy, pts[bestJ].dx, pts[bestJ].dy);
  }

  /// labels: [type, caption]
  /// markedSides: [cx, cy, r]  — 좌표·반지름과 화면 스케일 1:1 연동
  /// type 힌트: origin / axis_x / axis_y / through → 교점 강조
  void _drawCircleEquation(Canvas canvas, Size size, Paint paint) {
    final type = extras.labels.isNotEmpty ? extras.labels[0] : 'standard';
    final caption = extras.labels.length > 1 ? extras.labels[1] : '';
    final s = extras.markedSides;
    final cx = s.isNotEmpty ? (double.tryParse(s[0]) ?? 0) : 0.0;
    final cy = s.length > 1 ? (double.tryParse(s[1]) ?? 0) : 0.0;
    var r = s.length > 2 ? (double.tryParse(s[2]) ?? 3) : 3.0;
    if (r < 0.5) r = 0.5;

    // 원·중심·원점이 모두 보이도록 뷰 범위 (정사각 스케일)
    final extent = math.max(
      math.max(r + 1.2, math.max(cx.abs(), cy.abs()) + r + 1.0),
      3.0,
    );
    var minX = -extent;
    var maxX = extent;
    var minY = -extent;
    var maxY = extent;
    // 중심이 한쪽으로 치우치면 살짝 확장
    minX = math.min(minX, cx - r - 1.2);
    maxX = math.max(maxX, cx + r + 1.2);
    minY = math.min(minY, cy - r - 1.2);
    maxY = math.max(maxY, cy + r + 1.2);
    // 등방 스케일: 가로·세로 중 더 넓은 쪽에 맞춤
    final halfSpan = math.max(math.max(maxX - minX, maxY - minY), 4.0) / 2;
    final midX = (minX + maxX) / 2;
    final midY = (minY + maxY) / 2;
    minX = midX - halfSpan;
    maxX = midX + halfSpan;
    minY = midY - halfSpan;
    maxY = midY + halfSpan;
    final range = maxX - minX;

    final padL = 28.0;
    final padT = caption.isNotEmpty ? 28.0 : 18.0;
    final padR = 18.0;
    final padB = 18.0;
    final plotW = size.width - padL - padR;
    final plotH = size.height - padT - padB;
    final plot = math.min(plotW, plotH);
    final ox = padL + (plotW - plot) / 2;
    final oy = padT + (plotH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    // 정수 좌표 라벨용
    String fmtCoord(num v) {
      if (v == v.roundToDouble()) return '${v.round()}';
      return v.toStringAsFixed(1);
    }

    canvas.save();
    canvas.clipRect(plotRect);

    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );

    // 격자
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    final tickStart = minX.floor();
    final tickEnd = maxX.ceil();
    for (var i = tickStart; i <= tickEnd; i++) {
      final xd = i.toDouble();
      final yd = i.toDouble();
      if (xd >= minX && xd <= maxX) {
        canvas.drawLine(toScreen(xd, minY), toScreen(xd, maxY), gridPaint);
      }
      if (yd >= minY && yd <= maxY) {
        canvas.drawLine(toScreen(minX, yd), toScreen(maxX, yd), gridPaint);
      }
    }

    // 좌표축
    final axisPaint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.7;
    if (0 >= minY && 0 <= maxY) {
      canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axisPaint);
    }
    if (0 >= minX && 0 <= maxX) {
      canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axisPaint);
    }

    // 눈금 (2 간격, 범위에 맞게)
    final step = halfSpan > 10 ? 2 : 1;
    for (var i = tickStart; i <= tickEnd; i += step) {
      if (i == 0) continue;
      final xd = i.toDouble();
      if (xd >= minX && xd <= maxX && 0 >= minY && 0 <= maxY) {
        final p = toScreen(xd, 0);
        canvas.drawLine(
          p + const Offset(0, -3),
          p + const Offset(0, 3),
          axisPaint,
        );
        if (i % (step == 1 && halfSpan > 6 ? 2 : step) == 0 || halfSpan <= 6) {
          _text(
            canvas,
            '$i',
            p + const Offset(-4, 5),
            Colors.white38,
            fontSize: 9,
          );
        }
      }
      final yd = i.toDouble();
      if (yd >= minY && yd <= maxY && 0 >= minX && 0 <= maxX) {
        final p = toScreen(0, yd);
        canvas.drawLine(
          p + const Offset(-3, 0),
          p + const Offset(3, 0),
          axisPaint,
        );
        if (i % (step == 1 && halfSpan > 6 ? 2 : step) == 0 || halfSpan <= 6) {
          _text(
            canvas,
            '$i',
            p + const Offset(5, -6),
            Colors.white38,
            fontSize: 9,
          );
        }
      }
    }

    // 원
    final cScreen = toScreen(cx, cy);
    final radiusPx = r / range * plot;
    canvas.drawCircle(
      cScreen,
      radiusPx,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      cScreen,
      radiusPx,
      Paint()
        ..color = Colors.lightGreenAccent
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke,
    );

    // 반지름 선 (수평)
    final edge = Offset(cScreen.dx + radiusPx, cScreen.dy);
    canvas.drawLine(
      cScreen,
      edge,
      Paint()
        ..color = Colors.white54
        ..strokeWidth = 1.4,
    );
    final rLabel = r == r.roundToDouble()
        ? '${r.round()}'
        : r.toStringAsFixed(1);
    _text(
      canvas,
      'r=$rLabel',
      edge + const Offset(3, -12),
      Colors.white70,
      fontSize: 10,
    );

    // 축·원점 통과 강조 (type 힌트 또는 기하적으로 원점 통과 시)
    final highlightOrigin =
        type.contains('origin') || type.contains('through_o');
    final highlightX = type.contains('axis_x');
    final highlightY = type.contains('axis_y');
    final throughOriginGeom = (cx * cx + cy * cy - r * r).abs() < 0.2;

    void markPoint(double x, double y, String label, Color color) {
      final p = toScreen(x, y);
      canvas.drawCircle(p, 4.5, Paint()..color = color);
      _text(canvas, label, p + const Offset(6, -14), color, fontSize: 10);
    }

    // 원점 통과
    if (highlightOrigin || throughOriginGeom) {
      if (cx * cx + cy * cy > 0.01) {
        canvas.drawLine(
          toScreen(0, 0),
          cScreen,
          Paint()
            ..color = Colors.orangeAccent.withValues(alpha: 0.55)
            ..strokeWidth = 1.2,
        );
      }
      markPoint(0, 0, 'O', Colors.orangeAccent);
    } else if (0 >= minX && 0 <= maxX && 0 >= minY && 0 <= maxY) {
      final o = toScreen(0, 0);
      canvas.drawCircle(o, 2.5, Paint()..color = Colors.white38);
      _text(canvas, 'O', o + const Offset(4, 4), Colors.white38, fontSize: 9);
    }

    // x축 교점: (x−cx)² + cy² = r²
    if (highlightX) {
      final disc = r * r - cy * cy;
      if (disc >= -0.05) {
        final d = math.sqrt(math.max(0, disc));
        for (final x in {cx - d, cx + d}) {
          markPoint(x, 0, '(${fmtCoord(x)},0)', Colors.cyanAccent);
        }
      }
    }

    // y축 교점: cx² + (y−cy)² = r²
    if (highlightY) {
      final disc = r * r - cx * cx;
      if (disc >= -0.05) {
        final d = math.sqrt(math.max(0, disc));
        for (final y in {cy - d, cy + d}) {
          markPoint(0, y, '(0,${fmtCoord(y)})', Colors.pinkAccent);
        }
      }
    }

    // 중심 C — 좌표와 정확히 연동
    canvas.drawCircle(cScreen, 5, Paint()..color = Colors.amberAccent);
    final cLabel = 'C(${fmtCoord(cx)},${fmtCoord(cy)})';
    final labelOff = Offset(
      cScreen.dx + 8 > ox + plot - 70 ? -72.0 : 8.0,
      cScreen.dy - 18 < oy + 4 ? 10.0 : -18.0,
    );
    _text(canvas, cLabel, cScreen + labelOff, Colors.amberAccent, fontSize: 11);

    // 축 화살표 라벨
    if (0 >= minY && 0 <= maxY) {
      _text(
        canvas,
        'x',
        toScreen(maxX, 0) + const Offset(-12, 6),
        Colors.white54,
        fontSize: 11,
      );
    }
    if (0 >= minX && 0 <= maxX) {
      _text(
        canvas,
        'y',
        toScreen(0, maxY) + const Offset(6, 2),
        Colors.white54,
        fontSize: 11,
      );
    }

    canvas.restore();

    if (caption.isNotEmpty) {
      _text(
        canvas,
        caption,
        Offset(padL * 0.3, 6),
        Colors.white70,
        fontSize: 11,
      );
    }
  }

  /// labels: [relation, caption]
  /// markedSides: [cx, cy, r, la, lb, lc]  직선 la·x+lb·y+lc=0
  void _drawCircleLineRelation(Canvas canvas, Size size, Paint paint) {
    final relation = extras.labels.isNotEmpty ? extras.labels[0] : 'two';
    final caption = extras.labels.length > 1 ? extras.labels[1] : '';
    final s = extras.markedSides;
    final cx = s.isNotEmpty ? (double.tryParse(s[0]) ?? 0) : 0.0;
    final cy = s.length > 1 ? (double.tryParse(s[1]) ?? 0) : 0.0;
    var r = s.length > 2 ? (double.tryParse(s[2]) ?? 3) : 3.0;
    if (r < 0.5) r = 0.5;
    final la = s.length > 3 ? (int.tryParse(s[3]) ?? 1) : 1;
    final lb = s.length > 4 ? (int.tryParse(s[4]) ?? 0) : 0;
    final lc = s.length > 5 ? (int.tryParse(s[5]) ?? 0) : 0;

    final extent = math.max(
      math.max(r + 1.5, math.max(cx.abs(), cy.abs()) + r + 1.2),
      4.0,
    );
    var minX = -extent;
    var maxX = extent;
    var minY = -extent;
    var maxY = extent;
    minX = math.min(minX, cx - r - 1.5);
    maxX = math.max(maxX, cx + r + 1.5);
    minY = math.min(minY, cy - r - 1.5);
    maxY = math.max(maxY, cy + r + 1.5);
    final halfSpan = math.max(math.max(maxX - minX, maxY - minY), 5.0) / 2;
    final midX = (minX + maxX) / 2;
    final midY = (minY + maxY) / 2;
    minX = midX - halfSpan;
    maxX = midX + halfSpan;
    minY = midY - halfSpan;
    maxY = midY + halfSpan;
    final range = maxX - minX;

    final padL = 28.0;
    final padT = caption.isNotEmpty ? 28.0 : 18.0;
    final padR = 18.0;
    final padB = 18.0;
    final plotW = size.width - padL - padR;
    final plotH = size.height - padT - padB;
    final plot = math.min(plotW, plotH);
    final ox = padL + (plotW - plot) / 2;
    final oy = padT + (plotH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    String fmt(num v) {
      if (v == v.roundToDouble()) return '${v.round()}';
      return v.toStringAsFixed(1);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );

    // 격자
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var i = minX.floor(); i <= maxX.ceil(); i++) {
      final xd = i.toDouble();
      if (xd >= minX && xd <= maxX) {
        canvas.drawLine(toScreen(xd, minY), toScreen(xd, maxY), gridPaint);
      }
      final yd = i.toDouble();
      if (yd >= minY && yd <= maxY) {
        canvas.drawLine(toScreen(minX, yd), toScreen(maxX, yd), gridPaint);
      }
    }

    final axisPaint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.6;
    if (0 >= minY && 0 <= maxY) {
      canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axisPaint);
    }
    if (0 >= minX && 0 <= maxX) {
      canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axisPaint);
    }

    // 원 (자취이면 점선)
    final cScreen = toScreen(cx, cy);
    final radiusPx = r / range * plot;
    final asLocus =
        relation == 'locus' ||
        caption.contains('자취') ||
        caption.contains('원 ∩');
    canvas.drawCircle(
      cScreen,
      radiusPx,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(
          alpha: asLocus ? 0.08 : 0.12,
        )
        ..style = PaintingStyle.fill,
    );
    if (asLocus) {
      _drawDashedCircle(
        canvas,
        cScreen,
        radiusPx,
        Colors.lightGreenAccent,
        stroke: 2.3,
      );
    } else {
      canvas.drawCircle(
        cScreen,
        radiusPx,
        Paint()
          ..color = Colors.lightGreenAccent
          ..strokeWidth = 2.3
          ..style = PaintingStyle.stroke,
      );
    }

    // 직선
    final a = la.toDouble();
    final b = lb.toDouble();
    final c = lc.toDouble();
    final clipped = _clipLineToSquare(a, b, c, minX, maxX, minY, maxY);
    if (clipped != null) {
      canvas.drawLine(
        toScreen(clipped.$1, clipped.$2),
        toScreen(clipped.$3, clipped.$4),
        Paint()
          ..color = Colors.orangeAccent
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // 수선 발 H · 거리 d
    final denom = a * a + b * b;
    if (denom > 1e-12) {
      final t = (a * cx + b * cy + c) / denom;
      final hx = cx - a * t;
      final hy = cy - b * t;
      final hScreen = toScreen(hx, hy);
      final dVal = (a * cx + b * cy + c).abs() / math.sqrt(denom);

      canvas.drawLine(
        cScreen,
        hScreen,
        Paint()
          ..color = Colors.amberAccent
          ..strokeWidth = 2.0,
      );
      canvas.drawCircle(hScreen, 4, Paint()..color = Colors.cyanAccent);
      _text(
        canvas,
        'H',
        hScreen + const Offset(5, -12),
        Colors.cyanAccent,
        fontSize: 10,
      );

      final mid = Offset(
        (cScreen.dx + hScreen.dx) / 2,
        (cScreen.dy + hScreen.dy) / 2,
      );
      final dLabel = dVal == dVal.roundToDouble()
          ? 'd=${dVal.round()}'
          : 'd≈${dVal.toStringAsFixed(1)}';
      _text(
        canvas,
        dLabel,
        mid + const Offset(6, -10),
        Colors.amberAccent,
        fontSize: 11,
      );
    }

    // 반지름 표시
    final edge = Offset(
      cScreen.dx + radiusPx * 0.7,
      cScreen.dy - radiusPx * 0.7,
    );
    canvas.drawLine(
      cScreen,
      edge,
      Paint()
        ..color = Colors.white38
        ..strokeWidth = 1.2,
    );
    _text(
      canvas,
      'r=${fmt(r)}',
      edge + const Offset(2, -10),
      Colors.white70,
      fontSize: 10,
    );

    canvas.drawCircle(cScreen, 5, Paint()..color = Colors.amberAccent);
    _text(
      canvas,
      'C(${fmt(cx)},${fmt(cy)})',
      cScreen + const Offset(8, -16),
      Colors.amberAccent,
      fontSize: 11,
    );

    // 관계 배지
    final badge = switch (relation) {
      'one' => 'd = r (접함)',
      'none' => 'd > r (만나지 않음)',
      _ => 'd < r (두 점)',
    };
    _text(
      canvas,
      badge,
      Offset(ox + 6, oy + plot - 18),
      relation == 'none'
          ? Colors.redAccent.shade100
          : relation == 'one'
          ? Colors.orangeAccent
          : Colors.lightGreenAccent,
      fontSize: 10,
    );

    if (0 >= minY && 0 <= maxY) {
      _text(
        canvas,
        'x',
        toScreen(maxX, 0) + const Offset(-12, 6),
        Colors.white54,
        fontSize: 11,
      );
    }
    if (0 >= minX && 0 <= maxX) {
      _text(
        canvas,
        'y',
        toScreen(0, maxY) + const Offset(6, 2),
        Colors.white54,
        fontSize: 11,
      );
    }

    canvas.restore();

    if (caption.isNotEmpty) {
      _text(
        canvas,
        caption,
        Offset(padL * 0.3, 6),
        Colors.white70,
        fontSize: 11,
      );
    }
  }

  /// labels: [relation, caption]
  /// markedSides: [c1x, c1y, r1, c2x, c2y, r2]
  void _drawTwoCircles(Canvas canvas, Size size, Paint paint) {
    final relation = extras.labels.isNotEmpty ? extras.labels[0] : 'two';
    final caption = extras.labels.length > 1 ? extras.labels[1] : '';
    final s = extras.markedSides;
    final c1x = s.isNotEmpty ? (double.tryParse(s[0]) ?? 0) : 0.0;
    final c1y = s.length > 1 ? (double.tryParse(s[1]) ?? 0) : 0.0;
    var r1 = s.length > 2 ? (double.tryParse(s[2]) ?? 3) : 3.0;
    final c2x = s.length > 3 ? (double.tryParse(s[3]) ?? 4) : 4.0;
    final c2y = s.length > 4 ? (double.tryParse(s[4]) ?? 0) : 0.0;
    var r2 = s.length > 5 ? (double.tryParse(s[5]) ?? 2) : 2.0;
    if (r1 < 0.4) r1 = 0.4;
    if (r2 < 0.4) r2 = 0.4;

    final minCx = math.min(c1x - r1, c2x - r2);
    final maxCx = math.max(c1x + r1, c2x + r2);
    final minCy = math.min(c1y - r1, c2y - r2);
    final maxCy = math.max(c1y + r1, c2y + r2);
    final span = math.max(maxCx - minCx, maxCy - minCy) + 2.5;
    final half = math.max(span / 2, 4.0);
    final midx = (minCx + maxCx) / 2;
    final midy = (minCy + maxCy) / 2;
    final minX = midx - half;
    final maxX = midx + half;
    final minY = midy - half;
    final maxY = midy + half;
    final range = maxX - minX;

    final padL = 28.0;
    final padT = caption.isNotEmpty ? 28.0 : 18.0;
    final padR = 18.0;
    final padB = 18.0;
    final plotW = size.width - padL - padR;
    final plotH = size.height - padT - padB;
    final plot = math.min(plotW, plotH);
    final ox = padL + (plotW - plot) / 2;
    final oy = padT + (plotH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    String fmt(num v) {
      if (v == v.roundToDouble()) return '${v.round()}';
      return v.toStringAsFixed(1);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var i = minX.floor(); i <= maxX.ceil(); i++) {
      final xd = i.toDouble();
      if (xd >= minX && xd <= maxX) {
        canvas.drawLine(toScreen(xd, minY), toScreen(xd, maxY), gridPaint);
      }
      final yd = i.toDouble();
      if (yd >= minY && yd <= maxY) {
        canvas.drawLine(toScreen(minX, yd), toScreen(maxX, yd), gridPaint);
      }
    }
    final axisPaint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    if (0 >= minY && 0 <= maxY) {
      canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axisPaint);
    }
    if (0 >= minX && 0 <= maxX) {
      canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axisPaint);
    }

    final p1 = toScreen(c1x, c1y);
    final p2 = toScreen(c2x, c2y);
    final r1px = r1 / range * plot;
    final r2px = r2 / range * plot;

    void drawCirc(Offset c, double rp, Color stroke, Color fill) {
      canvas.drawCircle(
        c,
        rp,
        Paint()
          ..color = fill
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        c,
        rp,
        Paint()
          ..color = stroke
          ..strokeWidth = 2.3
          ..style = PaintingStyle.stroke,
      );
    }

    drawCirc(
      p1,
      r1px,
      Colors.lightGreenAccent,
      Colors.lightGreenAccent.withValues(alpha: 0.1),
    );
    drawCirc(
      p2,
      r2px,
      Colors.lightBlueAccent,
      Colors.lightBlueAccent.withValues(alpha: 0.1),
    );

    // 공통현 (선택: markedSides[6..8] = la,lb,lc)
    if (s.length >= 9) {
      final la = double.tryParse(s[6]) ?? 0;
      final lb = double.tryParse(s[7]) ?? 0;
      final lc = double.tryParse(s[8]) ?? 0;
      final clipped = _clipLineToSquare(la, lb, lc, minX, maxX, minY, maxY);
      if (clipped != null) {
        canvas.drawLine(
          toScreen(clipped.$1, clipped.$2),
          toScreen(clipped.$3, clipped.$4),
          Paint()
            ..color = Colors.orangeAccent
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
        _text(
          canvas,
          '공통현',
          toScreen(
                (clipped.$1 + clipped.$3) / 2,
                (clipped.$2 + clipped.$4) / 2,
              ) +
              const Offset(6, -10),
          Colors.orangeAccent,
          fontSize: 10,
        );
      }
    }

    // 중심 연결 (d)
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 1.8,
    );
    final dMid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
    final dVal = math.sqrt(
      (c1x - c2x) * (c1x - c2x) + (c1y - c2y) * (c1y - c2y),
    );
    final dLab = dVal == dVal.roundToDouble()
        ? 'd=${dVal.round()}'
        : 'd≈${dVal.toStringAsFixed(1)}';
    _text(
      canvas,
      dLab,
      dMid + const Offset(4, -12),
      Colors.amberAccent,
      fontSize: 11,
    );

    canvas.drawCircle(p1, 4.5, Paint()..color = Colors.lightGreenAccent);
    canvas.drawCircle(p2, 4.5, Paint()..color = Colors.lightBlueAccent);
    _text(
      canvas,
      'C₁(${fmt(c1x)},${fmt(c1y)})',
      p1 + const Offset(6, -16),
      Colors.lightGreenAccent,
      fontSize: 10,
    );
    _text(
      canvas,
      'C₂(${fmt(c2x)},${fmt(c2y)})',
      p2 + const Offset(6, 8),
      Colors.lightBlueAccent,
      fontSize: 10,
    );
    _text(
      canvas,
      'r₁=${fmt(r1)}',
      p1 + Offset(r1px * 0.4, -r1px * 0.5),
      Colors.white70,
      fontSize: 9,
    );
    _text(
      canvas,
      'r₂=${fmt(r2)}',
      p2 + Offset(r2px * 0.4, r2px * 0.35),
      Colors.white70,
      fontSize: 9,
    );

    final badge = switch (relation) {
      'ext' || 'outer_tangent' => 'd = r₁+r₂ (외접)',
      'int' || 'inner_tangent' => 'd = |r₁−r₂| (내접)',
      'sep' => 'd > r₁+r₂ (외부)',
      'nest' => 'd < |r₁−r₂| (내부)',
      'chord' => '공통현 (①−②)',
      _ => '|r₁−r₂| < d < r₁+r₂ (두 점)',
    };
    _text(
      canvas,
      badge,
      Offset(ox + 6, oy + plot - 18),
      Colors.orangeAccent,
      fontSize: 10,
    );

    if (0 >= minY && 0 <= maxY) {
      _text(
        canvas,
        'x',
        toScreen(maxX, 0) + const Offset(-12, 6),
        Colors.white54,
        fontSize: 11,
      );
    }
    if (0 >= minX && 0 <= maxX) {
      _text(
        canvas,
        'y',
        toScreen(0, maxY) + const Offset(6, 2),
        Colors.white54,
        fontSize: 11,
      );
    }
    canvas.restore();

    if (caption.isNotEmpty) {
      _text(
        canvas,
        caption,
        Offset(padL * 0.3, 6),
        Colors.white70,
        fontSize: 11,
      );
    }
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset c,
    double r,
    Color color, {
    double stroke = 2.0,
  }) {
    if (r < 2) return;
    const dash = 8.0;
    const gap = 5.0;
    final circ = 2 * math.pi * r;
    final paint = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    var dist = 0.0;
    while (dist < circ) {
      final a0 = dist / r;
      final a1 = math.min(dist + dash, circ) / r;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        a0,
        a1 - a0,
        false,
        paint,
      );
      dist += dash + gap;
    }
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset a,
    Offset b,
    Color color, {
    double strokeWidth = 1.5,
  }) {
    const dash = 6.0;
    const gap = 4.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) return;
    final ux = dx / len;
    final uy = dy / len;
    var dist = 0.0;
    while (dist < len) {
      final start = Offset(a.dx + ux * dist, a.dy + uy * dist);
      final endDist = math.min(dist + dash, len);
      final end = Offset(a.dx + ux * endDist, a.dy + uy * endDist);
      canvas.drawLine(start, end, paint);
      dist += dash + gap;
    }
  }

  void _labelAtMidpoint(
    Canvas canvas,
    Offset a,
    Offset b,
    String text,
    Offset nudge,
    Color color,
  ) {
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    _text(canvas, text, mid + nudge, color);
  }

  void _drawTick(Canvas canvas, Offset a, Offset b) {
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final paint = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2;
    canvas.drawLine(
      mid + const Offset(-5, -5),
      mid + const Offset(5, 5),
      paint,
    );
  }

  void _drawRateCompareGraph(Canvas canvas, Size size, Paint paint) {
    final data = extras.rateGraph;
    if (data == null || data.curve.length < 2) return;
    final derivativeMode =
        extras.markedSides.isNotEmpty &&
        extras.markedSides.first == 'derivativeRate';
    final mA = derivativeMode && extras.markedSides.length > 1
        ? double.tryParse(extras.markedSides[1]) ?? 0
        : 0.0;
    final mB = derivativeMode && extras.markedSides.length > 2
        ? double.tryParse(extras.markedSides[2]) ?? 0
        : 0.0;
    final mC = derivativeMode && extras.markedSides.length > 3
        ? double.tryParse(extras.markedSides[3]) ?? 0
        : 0.0;
    final flags = derivativeMode && extras.markedSides.length > 4
        ? extras.markedSides[4].split(',').toSet()
        : const <String>{};
    final shift = derivativeMode && extras.markedSides.length > 5
        ? double.tryParse(extras.markedSides[5]) ?? 0
        : 0.0;
    final all = <RateGraphPoint>[...data.curve, ...data.comparisonCurve];
    final ys = all.map((p) => p.y).toList();
    final minY = math.min(-2.0, ys.reduce(math.min) - 1.0);
    final maxY = math.max(3.0, ys.reduce(math.max) + 1.0);
    const minX = -3.2;
    const maxX = 3.2;
    final padL = size.width * 0.12;
    final padR = size.width * 0.07;
    final padT = size.height * 0.10;
    final padB = size.height * 0.18;
    final plotW = size.width - padL - padR;
    final plotH = size.height - padT - padB;
    Offset toPx(double x, double y) {
      final nx = (x - minX) / (maxX - minX);
      final ny = (y - minY) / (maxY - minY);
      return Offset(padL + nx * plotW, padT + (1 - ny) * plotH);
    }

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var x = -3; x <= 3; x++) {
      canvas.drawLine(toPx(x.toDouble(), minY), toPx(x.toDouble(), maxY), grid);
    }
    for (var y = minY.ceil(); y <= maxY.floor(); y++) {
      canvas.drawLine(toPx(minX, y.toDouble()), toPx(maxX, y.toDouble()), grid);
    }
    final axis = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.5;
    if (minY <= 0 && maxY >= 0) {
      canvas.drawLine(toPx(minX, 0), toPx(maxX, 0), axis);
    }
    canvas.drawLine(toPx(0, minY), toPx(0, maxY), axis);

    if (!derivativeMode) {
      final reference = Paint()
        ..color = Colors.white54
        ..strokeWidth = 1.2;
      for (var x = minX; x < maxX; x += 0.18) {
        final x2 = math.min(maxX, x + 0.09);
        canvas.drawLine(toPx(x, x), toPx(x2, x2), reference);
      }
    }
    _drawRatePath(canvas, data.curve, toPx, const Color(0xFF62E6C4));
    if (data.comparisonCurve.length > 1) {
      _drawRatePath(
        canvas,
        data.comparisonCurve,
        toPx,
        const Color(0xFFFFC857),
      );
    }

    final helper = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1;
    void mark(double x, double y, String label, Color color) {
      final p = toPx(x, y);
      canvas.drawLine(p, toPx(x, 0), helper);
      canvas.drawCircle(p, 4, Paint()..color = color);
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(color: Colors.white, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 110);
      tp.paint(canvas, p + const Offset(5, -15));
    }

    void slopeLine(double x, double y, double slope, Color color) {
      final linePaint = Paint()
        ..color = color.withValues(alpha: 0.88)
        ..strokeWidth = 1.8;
      canvas.drawLine(
        toPx(minX, y + slope * (minX - x)),
        toPx(maxX, y + slope * (maxX - x)),
        linePaint,
      );
    }

    if (derivativeMode) {
      final labelA = extras.labels.isNotEmpty ? extras.labels[0] : 'A';
      final labelB = extras.labels.length > 1 ? extras.labels[1] : 'B';
      final labelC = extras.labels.length > 2 ? extras.labels[2] : 'C';
      if (flags.contains('pointA') ||
          flags.contains('tangentA') ||
          flags.contains('originA')) {
        mark(data.a, data.fa, labelA, const Color(0xFF62E6C4));
      }
      if (flags.contains('pointB') ||
          flags.contains('tangentB') ||
          flags.contains('originB')) {
        mark(data.b, data.fb, labelB, const Color(0xFF62E6C4));
      }
      if (flags.contains('pointC') || flags.contains('tangentC')) {
        mark(data.c, data.fc, labelC, const Color(0xFF62E6C4));
      }
      if (flags.contains('shiftPoints')) {
        mark(data.a, data.fa + shift, '$labelA\u2032', const Color(0xFFFFC857));
        mark(data.b, data.fb + shift, '$labelB\u2032', const Color(0xFFFFC857));
      }
      if (flags.contains('secant')) {
        final slope = (data.fb - data.fa) / (data.b - data.a);
        slopeLine(data.a, data.fa, slope, const Color(0xFF81A8FF));
      }
      if (flags.contains('tangentA')) {
        slopeLine(data.a, data.fa, mA, const Color(0xFFFF7BA8));
      }
      if (flags.contains('tangentB')) {
        slopeLine(data.b, data.fb, mB, const Color(0xFFFFB45F));
      }
      if (flags.contains('tangentC')) {
        slopeLine(data.c, data.fc, mC, const Color(0xFFD49BFF));
      }
      if (flags.contains('originA')) {
        canvas.drawLine(
          toPx(0, 0),
          toPx(data.a, data.fa),
          Paint()
            ..color = const Color(0xFF9DE1FF)
            ..strokeWidth = 1.8,
        );
      }
      if (flags.contains('originB')) {
        canvas.drawLine(
          toPx(0, 0),
          toPx(data.b, data.fb),
          Paint()
            ..color = const Color(0xFF9DE1FF)
            ..strokeWidth = 1.8,
        );
      }
      if (flags.contains('originShiftA')) {
        canvas.drawLine(
          toPx(0, 0),
          toPx(data.a, data.fa + shift),
          Paint()
            ..color = const Color(0xFFFFE08A)
            ..strokeWidth = 1.8,
        );
      }
      if (flags.contains('originShiftB')) {
        canvas.drawLine(
          toPx(0, 0),
          toPx(data.b, data.fb + shift),
          Paint()
            ..color = const Color(0xFFFFE08A)
            ..strokeWidth = 1.8,
        );
      }
    } else {
      mark(data.a, data.fa, 'A', const Color(0xFF62E6C4));
      mark(data.b, data.fb, 'B', const Color(0xFF62E6C4));
    }
    final origin = toPx(0, 0);
    final ot = TextPainter(
      text: const TextSpan(
        text: 'O',
        style: TextStyle(color: Colors.white70, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    ot.paint(canvas, origin + const Offset(4, 3));
    if (!derivativeMode) {
      final yt = TextPainter(
        text: const TextSpan(
          text: 'y=x',
          style: TextStyle(color: Colors.white54, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      yt.paint(canvas, toPx(2.0, 2.0) + const Offset(3, -12));
    }
  }

  void _drawRatePath(
    Canvas canvas,
    List<RateGraphPoint> points,
    Offset Function(double, double) toPx,
    Color color,
  ) {
    final first = toPx(points.first.x, points.first.y);
    final path = Path()..moveTo(first.dx, first.dy);
    for (final point in points.skip(1)) {
      final p = toPx(point.x, point.y);
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  /// 삼각함수 y = a · f(b(x − p)) + q  (f = sin, cos 또는 tan)
  /// markedSides: [trigsin|trigcos|trigtan, a, b, pPi, q]
  ///   pPi = p/π (예: 0.5 → p=π/2)
  /// labels: [표시용 식, 캡션?]
  void _drawTrigSinGraph(Canvas canvas, Size size, Paint paint) {
    final s = extras.markedSides;
    final isCos = s.isNotEmpty && s[0] == 'trigcos';
    final isTan = s.isNotEmpty && s[0] == 'trigtan';
    final a = (s.length > 1 ? double.tryParse(s[1]) : null) ?? 1.0;
    final b = (s.length > 2 ? double.tryParse(s[2]) : null) ?? 1.0;
    final pPi = (s.length > 3 ? double.tryParse(s[3]) : null) ?? 0.0;
    final q = (s.length > 4 ? double.tryParse(s[4]) : null) ?? 0.0;
    final p = pPi * math.pi;
    final formula = extras.labels.isNotEmpty
        ? extras.labels[0]
        : (isTan
              ? 'y = a tan b(x−p)+q'
              : isCos
              ? 'y = a cos b(x−p)+q'
              : 'y = a sin b(x−p)+q');

    // x: −π ~ 3π  (한 주기 이상), y: 진폭 기준 여유
    final absA = a.abs() < 1e-9 ? 1.0 : a.abs();
    final minX = -math.pi;
    final maxX = 3 * math.pi;
    final minY = isTan
        ? (q - 4.0).clamp(-6.0, 6.0)
        : (q - absA - 0.8).clamp(-5.0, 5.0);
    final maxY = isTan
        ? (q + 4.0).clamp(-6.0, 6.0)
        : (q + absA + 0.8).clamp(-5.0, 5.0);
    final padL = size.width * 0.10;
    final padR = size.width * 0.06;
    final padT = size.height * 0.12;
    final padB = size.height * 0.14;
    final plotW = size.width - padL - padR;
    final plotH = size.height - padT - padB;

    Offset toPx(double x, double y) {
      final nx = (x - minX) / (maxX - minX);
      final ny = (y - minY) / (maxY - minY);
      return Offset(padL + nx * plotW, padT + (1 - ny) * plotH);
    }

    // 배경 격자
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -1; i <= 3; i++) {
      final x = i * math.pi;
      if (x < minX || x > maxX) continue;
      canvas.drawLine(toPx(x, minY), toPx(x, maxY), grid);
    }
    for (var y = minY.ceil(); y <= maxY.floor(); y++) {
      canvas.drawLine(toPx(minX, y.toDouble()), toPx(maxX, y.toDouble()), grid);
    }

    // 축
    final axis = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.6;
    if (minY <= 0 && maxY >= 0) {
      canvas.drawLine(toPx(minX, 0), toPx(maxX, 0), axis);
    }
    if (minX <= 0 && maxX >= 0) {
      canvas.drawLine(toPx(0, minY), toPx(0, maxY), axis);
    }
    // y = q 기준선 (수직 이동 강조)
    if (q.abs() > 1e-9) {
      final base = Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.45)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      // dashed-like
      var x = minX;
      while (x < maxX) {
        final x2 = (x + 0.25).clamp(minX, maxX);
        canvas.drawLine(toPx(x, q), toPx(x2, q), base);
        x += 0.45;
      }
    }

    // tan 그래프의 수직점근선. 점근선은 그래프와 혼동되지 않도록 점선으로 표시한다.
    if (isTan && b.abs() > 1e-9) {
      final asymptote = Paint()
        ..color = Colors.redAccent.withValues(alpha: 0.55)
        ..strokeWidth = 1.2;
      final step = math.pi / b.abs();
      final first = p + math.pi / (2 * b.abs());
      for (var k = -8; k <= 8; k++) {
        final x0 = first + k * step;
        if (x0 < minX || x0 > maxX) continue;
        var y = minY;
        while (y < maxY) {
          final y2 = (y + 0.35).clamp(minY, maxY);
          canvas.drawLine(toPx(x0, y), toPx(x0, y2), asymptote);
          y += 0.62;
        }
      }
    }

    // 곡선 (sin / cos)
    final curve = Paint()
      ..color = isTan
          ? const Color(0xFFB9F6CA)
          : isCos
          ? const Color(0xFFFFAB91)
          : const Color(0xFF80D8FF)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    const steps = 220;
    var started = false;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = minX + t * (maxX - minX);
      final ang = b * (x - p);
      final y =
          a *
              (isTan
                  ? math.tan(ang)
                  : isCos
                  ? math.cos(ang)
                  : math.sin(ang)) +
          q;
      if (!y.isFinite || y < minY - 0.5 || y > maxY + 0.5) {
        started = false;
        continue;
      }
      final pt = toPx(x, y.clamp(minY, maxY));
      if (!started) {
        path.moveTo(pt.dx, pt.dy);
        started = true;
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(path, curve);

    // 축 라벨
    _text(canvas, 'O', toPx(0, 0) + const Offset(4, 4), Colors.white54);
    _text(canvas, 'π', toPx(math.pi, 0) + const Offset(-4, 10), Colors.white54);
    _text(
      canvas,
      '2π',
      toPx(2 * math.pi, 0) + const Offset(-6, 10),
      Colors.white54,
    );
    if (maxY >= 1) {
      _text(canvas, '1', toPx(0, 1) + const Offset(6, -6), Colors.white38);
    }
    if (minY <= -1) {
      _text(canvas, '−1', toPx(0, -1) + const Offset(6, -6), Colors.white38);
    }

    // 식 라벨 — 분수 a/b 는 세로 분수로 (빗금 표기 금지)
    final formulaH = _textWithFractions(
      canvas,
      formula,
      Offset(padL, size.height * 0.02),
      const Color(0xFFFFE082),
    );
    if (extras.labels.length > 1) {
      _textWithFractions(
        canvas,
        extras.labels[1],
        Offset(padL, size.height * 0.02 + formulaH + 2),
        Colors.white60,
      );
    }
  }

  /// 캔버스 라벨용: `1/2`, `π/3`, `2π/3`, `x/2`, `3x/2` 를 세로 분수로 그린다.
  /// 반환값: 그린 줄 높이.
  double _textWithFractions(
    Canvas canvas,
    String text,
    Offset offset,
    Color color, {
    double fontSize = 13,
  }) {
    final frac = _canvasFraction;
    if (!frac.hasMatch(text)) {
      _text(canvas, text, offset, color, fontSize: fontSize);
      return fontSize + 3;
    }
    TextPainter tp(String t, double fs) => TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          color: color,
          fontSize: fs,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final small = fontSize * 0.78;
    final lineH = small * 2 + 6;
    final mid = offset.dy + lineH / 2;
    var x = offset.dx;
    var cursor = 0;
    void plain(String t) {
      if (t.isEmpty) return;
      final p = tp(t, fontSize);
      p.paint(canvas, Offset(x, mid - p.height / 2));
      x += p.width;
    }

    for (final m in frac.allMatches(text)) {
      plain(text.substring(cursor, m.start));
      final n = tp(m.group(1)!, small);
      final d = tp(m.group(2)!, small);
      final w = (n.width > d.width ? n.width : d.width) + 4;
      n.paint(canvas, Offset(x + (w - n.width) / 2, mid - 1.5 - n.height));
      canvas.drawLine(
        Offset(x + 1, mid),
        Offset(x + w - 1, mid),
        Paint()
          ..color = color
          ..strokeWidth = 1.2,
      );
      d.paint(canvas, Offset(x + (w - d.width) / 2, mid + 1.5));
      x += w + 1;
      cursor = m.end;
    }
    plain(text.substring(cursor));
    return lineH;
  }

  /// labels: [formula, mode, side|x0?]
  /// markedSides:
  ///   aqp: [aqp, a, p, q]  → f = a/(x−p)+q , VA x=p, HA y=q
  ///   lin: [lin, a, b, c, d] → f = (ax+b)/(cx+d)
  ///   sqrt: [sqrt, a, p, q] → f = a√(x−p)+q , 시작점 x=p
  ///   quad: [quad, A, h, k] → g = A(x−h)²+k , 꼭짓점 (h,k)
  ///   exp: [exp, base, p, q] → y = base^(x−p)+q , 수평점근 y=q, 점 (p,1+q)
  ///   log: [log, base, p, q] → y = log_base(x−p)+q , 수직점근 x=p, 점 (p+1,q)
  ///   absv: [absv, c] → y=|x−c|
  ///   absratio: [absratio, c] → y=|x−c|/(x−c)  (x≠c)
  ///   absfold: [absfold, m, b] → y=|mx+b|
  ///   piece2: [piece2, m1, b1, m2, b2, c, fc|none]
  ///          f = m1x+b1 (`x<c`) / fc (`x=c`) / m2x+b2 (`x>c`)
  ///   comp2: [comp2, mf1,bf1,mf2,bf2,cf,fcf, mg1,bg1,mg2,bg2,cg,gcg]
  ///          이중 그래프 y=f / y=g (합성 극한)
  ///   legacy: [p, q, h] → (px+q)/(x−h)
  /// 좌표창 x,y ∈ [−6,6]
  void _drawRationalLimitGraph(Canvas canvas, Size size, Paint paint) {
    final s = extras.markedSides;
    if (s.isNotEmpty && s[0] == 'derivativeShape' && s.length >= 3) {
      _drawDerivativeLocalShape(canvas, size);
      return;
    }
    if (s.isNotEmpty && s[0] == 'piece6' && s.length >= 20) {
      _drawPiece6LimitGraph(canvas, size);
      return;
    }
    if (s.isNotEmpty && s[0] == 'piece5' && s.length >= 17) {
      _drawPiece5LimitGraph(canvas, size);
      return;
    }
    if (s.isNotEmpty && s[0] == 'piece2' && s.length >= 7) {
      _drawPiecewiseLimitGraph(canvas, size);
      return;
    }
    if (s.isNotEmpty && s[0] == 'comp2' && s.length >= 13) {
      _drawCompositeLimitGraph(canvas, size);
      return;
    }
    if (s.isNotEmpty &&
        (s[0] == 'absv' || s[0] == 'absratio' || s[0] == 'absfold')) {
      _drawAbsLimitGraph(canvas, size);
      return;
    }
    if (s.isNotEmpty && s[0] == 'polyratio' && s.length >= 7) {
      _drawPolyRatioLimitGraph(canvas, size);
      return;
    }
    if (s.isNotEmpty && s[0] == 'infinf' && s.length >= 4) {
      _drawInfInfLimitGraph(canvas, size);
      return;
    }
    if (s.isNotEmpty && s[0] == 'removable' && s.length >= 3) {
      _drawRemovableHoleGraph(canvas, size);
      return;
    }
    if (s.isNotEmpty && s[0] == 'aqpcompare' && s.length >= 2) {
      _drawRationalCompareGraph(canvas, size);
      return;
    }
    if (s.isNotEmpty && s[0] == 'zeroinf' && s.length >= 4) {
      _drawZeroInfLimitGraph(canvas, size);
      return;
    }
    // 극대·극소 참고 그래프 (H-DER-10 등)
    // markedSides:
    //   [extrema, poly3, a, b, c, d]  → y=ax³+bx²+cx+d
    //   [extrema, quad, A, h, k]      → y=A(x−h)²+k
    //   [extrema, sign, max|min, cx]  → 부호 변화 스케치 (x=cx 근처)
    if (s.isNotEmpty && s[0] == 'extrema') {
      _drawExtremaReferenceGraph(canvas, size);
      return;
    }

    const minX = -6.0, maxX = 6.0, minY = -6.0, maxY = 6.0, range = 12.0;
    final formula = extras.labels.isNotEmpty ? extras.labels[0] : '';
    final mode = extras.labels.length > 1 ? extras.labels[1] : 'infinity';
    final sideOrX = extras.labels.length > 2 ? extras.labels[2] : '';
    // labels may include f(t)=… for LIM-07 합성
    String? fOuterLabel;
    for (final e in extras.labels) {
      if (e.startsWith('f(t)=')) fOuterLabel = e;
    }

    late double Function(double) f;
    late double va; // vertical asymptote x (or domain start / vertex x)
    late double ha; // horizontal asymptote y (or start height / vertex y)
    var isSqrt = false;
    var isQuad = false;
    var isExp = false;
    var isLog = false;
    var domainMin = minX; // for sqrt: only x ≥ p. for log: x > p
    var sqrtLeft = false; // √(−(x−p)): x ≤ p 쪽으로 뻗음
    double? markX, markY; // 추가 표시 점 (무리 그래프 읽기)

    if (s.isNotEmpty && s[0] == 'aqp' && s.length >= 4) {
      final a = double.tryParse(s[1]) ?? 1;
      final p = double.tryParse(s[2]) ?? 0;
      final q = double.tryParse(s[3]) ?? 0;
      // s[4..5]: 표시 점 (그래프 읽기)
      if (s.length > 5) {
        markX = double.tryParse(s[4]);
        markY = double.tryParse(s[5]);
      }
      va = p;
      ha = q;
      f = (x) => a / (x - p) + q;
    } else if (s.isNotEmpty && s[0] == 'lin' && s.length >= 5) {
      final a = double.tryParse(s[1]) ?? 1;
      final b = double.tryParse(s[2]) ?? 0;
      final c = double.tryParse(s[3]) ?? 1;
      final d = double.tryParse(s[4]) ?? 0;
      // f = (ax+b)/(cx+d) , VA x=−d/c , HA y=a/c
      va = c.abs() < 1e-12 ? 0 : -d / c;
      ha = c.abs() < 1e-12 ? 0 : a / c;
      f = (x) => (a * x + b) / (c * x + d);
    } else if (s.isNotEmpty && s[0] == 'sqrt' && s.length >= 4) {
      final a = double.tryParse(s[1]) ?? 1;
      final p = double.tryParse(s[2]) ?? 0;
      final q = double.tryParse(s[3]) ?? 0;
      // s[4]: 근호 안 x 계수 부호(±1, 기본 1), s[5..6]: 표시 점
      final inner = s.length > 4 ? (double.tryParse(s[4]) ?? 1) : 1.0;
      if (s.length > 6) {
        markX = double.tryParse(s[5]);
        markY = double.tryParse(s[6]);
      }
      isSqrt = true;
      sqrtLeft = inner < 0;
      va = p; // 시작점
      ha = q; // 시작 y
      domainMin = sqrtLeft ? minX : p;
      f = (x) {
        if (sqrtLeft) {
          if (x > p + 1e-12) return double.nan;
          return a * math.sqrt(p - x) + q;
        }
        if (x < p - 1e-12) return double.nan;
        return a * math.sqrt(x - p) + q;
      };
    } else if (s.isNotEmpty && s[0] == 'quad' && s.length >= 4) {
      final A = double.tryParse(s[1]) ?? 1;
      final h = double.tryParse(s[2]) ?? 0;
      final k = double.tryParse(s[3]) ?? 0;
      isQuad = true;
      va = h; // 꼭짓점 x
      ha = k; // 꼭짓점 y
      f = (x) => A * (x - h) * (x - h) + k;
    } else if (s.isNotEmpty && s[0] == 'exp' && s.length >= 4) {
      final base = double.tryParse(s[1]) ?? 2;
      final p = double.tryParse(s[2]) ?? 0;
      final q = double.tryParse(s[3]) ?? 0;
      final safe = (base > 0 && (base - 1).abs() > 1e-9) ? base : 2.0;
      isExp = true;
      va = p;
      ha = q;
      f = (x) => math.pow(safe, x - p).toDouble() + q;
    } else if (s.isNotEmpty && s[0] == 'log' && s.length >= 4) {
      final base = double.tryParse(s[1]) ?? 2;
      final p = double.tryParse(s[2]) ?? 0;
      final q = double.tryParse(s[3]) ?? 0;
      final safe = (base > 0 && (base - 1).abs() > 1e-9) ? base : 2.0;
      isLog = true;
      va = p;
      ha = q;
      domainMin = p;
      f = (x) {
        final arg = x - p;
        if (arg <= 1e-6) return double.nan;
        return math.log(arg) / math.log(safe) + q;
      };
    } else {
      final p = s.isNotEmpty ? (double.tryParse(s[0]) ?? 1.0) : 1.0;
      final q = s.length > 1 ? (double.tryParse(s[1]) ?? 0.0) : 0.0;
      final h = s.length > 2 ? (double.tryParse(s[2]) ?? 1.0) : 1.0;
      va = h;
      ha = p;
      f = (x) => (p * x + q) / (x - h);
    }

    final padL = 28.0, padR = 16.0, padT = 20.0, padB = 20.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    if (!isSqrt && !isQuad && !isExp && va >= minX && va <= maxX) {
      _drawDashedLine(
        canvas,
        toScreen(va, minY),
        toScreen(va, maxY),
        Colors.pinkAccent,
      );
    }
    if (!isSqrt && !isQuad && !isLog && ha >= minY && ha <= maxY) {
      _drawDashedLine(
        canvas,
        toScreen(minX, ha),
        toScreen(maxX, ha),
        Colors.lightBlueAccent,
      );
    }
    // 무리함수: 시작점 세로 점선(정의역 경계)
    if (isSqrt && va >= minX && va <= maxX) {
      _drawDashedLine(
        canvas,
        toScreen(va, minY),
        toScreen(va, maxY),
        Colors.pinkAccent.withValues(alpha: 0.7),
      );
    }
    // 이차: 꼭짓점 축 x=h 점선
    if (isQuad && va >= minX && va <= maxX) {
      _drawDashedLine(
        canvas,
        toScreen(va, minY),
        toScreen(va, maxY),
        Colors.pinkAccent.withValues(alpha: 0.65),
      );
    }

    final curvePaint = Paint()
      ..color = Colors.lightGreenAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawBranch(double xStart, double xEnd) {
      final pts = <Offset>[];
      const steps = 80;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = xStart + (xEnd - xStart) * t;
        if (!isSqrt && !isQuad && !isExp && (x - va).abs() < 0.08) continue;
        if ((isSqrt || isLog) && x < domainMin - 1e-9) continue;
        final y = f(x);
        if (y.isNaN || y.isInfinite) continue;
        if (y < minY - 1 || y > maxY + 1) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], curvePaint);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], curvePaint);
      }
    }

    if (isSqrt || isLog) {
      final start = isLog
          ? math.max(domainMin + 0.12, minX)
          : math.max(domainMin, minX);
      if (sqrtLeft) {
        drawBranch(minX, math.min(va, maxX));
      } else {
        drawBranch(start, maxX);
      }
      final mX = markX, mY = markY;
      if (isSqrt &&
          mX != null &&
          mY != null &&
          mX >= minX &&
          mX <= maxX &&
          mY >= minY &&
          mY <= maxY) {
        canvas.drawCircle(
          toScreen(mX, mY),
          5,
          Paint()..color = Colors.amberAccent,
        );
        String lbl(double v) =>
            v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
        _text(
          canvas,
          '(${lbl(mX)},${lbl(mY)})',
          toScreen(mX, mY) + const Offset(8, -16),
          Colors.amberAccent,
          fontSize: 10,
        );
      }
      final kx = isLog ? va + 1 : va;
      final ky = ha;
      if (kx >= minX && kx <= maxX && ky >= minY && ky <= maxY) {
        canvas.drawCircle(
          toScreen(kx, ky),
          6,
          Paint()..color = Colors.amberAccent,
        );
      }
    } else if (isQuad || isExp) {
      drawBranch(minX, maxX);
      final kx = va;
      final ky = isExp ? ha + 1 : ha;
      if (kx >= minX && kx <= maxX && ky >= minY && ky <= maxY) {
        canvas.drawCircle(
          toScreen(kx, ky),
          6,
          Paint()..color = Colors.amberAccent,
        );
      }
    } else {
      drawBranch(minX, va - 0.12);
      drawBranch(va + 0.12, maxX);
      final mX = markX, mY = markY;
      if (mX != null &&
          mY != null &&
          mX >= minX &&
          mX <= maxX &&
          mY >= minY &&
          mY <= maxY) {
        canvas.drawCircle(
          toScreen(mX, mY),
          5,
          Paint()..color = Colors.amberAccent,
        );
        String lbl(double v) =>
            v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
        _text(
          canvas,
          '(${lbl(mX)},${lbl(mY)})',
          toScreen(mX, mY) + const Offset(8, -16),
          Colors.amberAccent,
          fontSize: 10,
        );
      }
    }

    // continuous / asymptote / infinity: 주황 보조선·접근 화살 없음
    // (곡선·점근선·시작점/꼭짓점 표시만 유지)
    if (mode == 'asymptote' && isSqrt && sideOrX != '+') {
      // 좌극한: 정의역 밖 표시
      final mid = toScreen(va - 1.2, ha);
      _text(
        canvas,
        '×',
        mid + const Offset(-6, -8),
        Colors.redAccent,
        fontSize: 18,
      );
    }

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );
    final vaLabel = va == va.roundToDouble()
        ? '${va.round()}'
        : va.toStringAsFixed(1);
    final haLabel = ha == ha.roundToDouble()
        ? '${ha.round()}'
        : ha.toStringAsFixed(1);
    if (!isExp && va >= minX && va <= maxX) {
      _text(
        canvas,
        isSqrt
            ? '시작 x=$vaLabel'
            : isQuad
            ? '꼭짓점 x=$vaLabel'
            : isLog
            ? '점근 x=$vaLabel'
            : 'x=$vaLabel',
        toScreen(va, maxY) + const Offset(4, 2),
        Colors.pinkAccent,
        fontSize: 10,
      );
    }
    if (isExp && ha >= minY && ha <= maxY) {
      _text(
        canvas,
        '점근 y=$haLabel',
        toScreen(maxX, ha) + const Offset(-36, -12),
        Colors.lightBlueAccent,
        fontSize: 10,
      );
    }
    if (!isSqrt && !isQuad && !isExp && !isLog && ha >= minY && ha <= maxY) {
      _text(
        canvas,
        'y=$haLabel',
        toScreen(maxX, ha) + const Offset(-28, -12),
        Colors.lightBlueAccent,
        fontSize: 10,
      );
    }
    if (isExp || isLog) {
      final kx = isLog ? va + 1 : va;
      final ky = isExp ? ha + 1 : ha;
      if (kx >= minX && kx <= maxX && ky >= minY && ky <= maxY) {
        final kxLabel = kx == kx.roundToDouble()
            ? '${kx.round()}'
            : kx.toStringAsFixed(1);
        final kyLabel = ky == ky.roundToDouble()
            ? '${ky.round()}'
            : ky.toStringAsFixed(1);
        _text(
          canvas,
          '($kxLabel,$kyLabel)',
          toScreen(kx, ky) + const Offset(8, -16),
          Colors.amberAccent,
          fontSize: 10,
        );
      }
    }
    if ((isSqrt || isQuad) &&
        va >= minX &&
        va <= maxX &&
        ha >= minY &&
        ha <= maxY) {
      _text(
        canvas,
        '($vaLabel,$haLabel)',
        toScreen(va, ha) + const Offset(8, -16),
        Colors.amberAccent,
        fontSize: 10,
      );
    }
    if (formula.isNotEmpty) {
      _text(
        canvas,
        formula.startsWith('g=') || formula.startsWith('y=')
            ? formula
            : 'y=$formula',
        Offset(ox, math.max(2.0, oy - 14)),
        Colors.white70,
        fontSize: 10,
      );
    }
    if (fOuterLabel != null) {
      _text(
        canvas,
        fOuterLabel,
        Offset(ox, math.max(2.0, oy - 26)),
        const Color(0xFFFFE082),
        fontSize: 10,
      );
    }
  }

  /// 극대·극소 참고 그래프 (미분 증감)
  /// markedSides: [extrema, poly3|quad|sign, …]
  void _drawExtremaReferenceGraph(Canvas canvas, Size size) {
    const minX = -4.0, maxX = 4.0, minY = -4.0, maxY = 4.0, range = 8.0;
    final s = extras.markedSides;
    final formula = extras.labels.isNotEmpty ? extras.labels[0] : '';
    final kind = s.length > 1 ? s[1] : 'poly3';

    late double Function(double) f;
    final crit = <Offset>[]; // math coords of critical / highlight points
    final critTags = <String>[];

    if (kind == 'quad' && s.length >= 5) {
      final A = double.tryParse(s[2]) ?? 1;
      final h = double.tryParse(s[3]) ?? 0;
      final k = double.tryParse(s[4]) ?? 0;
      f = (x) => A * (x - h) * (x - h) + k;
      crit.add(Offset(h, k));
      critTags.add(A > 0 ? '극소' : '극대');
    } else if (kind == 'sign' && s.length >= 4) {
      // 국소 극대/극소 스케치: ±(x−c)² 형태를 뒤집거나
      final isMax = s[2] == 'max';
      final cx = double.tryParse(s[3]) ?? 0;
      final cy = s.length > 4
          ? (double.tryParse(s[4]) ?? (isMax ? 1.5 : -1.5))
          : (isMax ? 1.5 : -1.5);
      final A = isMax ? -0.6 : 0.6;
      f = (x) => A * (x - cx) * (x - cx) + cy;
      crit.add(Offset(cx, cy));
      critTags.add(isMax ? '극대' : '극소');
    } else {
      // poly3: ax³+bx²+cx+d
      final a = s.length > 2 ? (double.tryParse(s[2]) ?? 1) : 1;
      final b = s.length > 3 ? (double.tryParse(s[3]) ?? 0) : 0;
      final c = s.length > 4 ? (double.tryParse(s[4]) ?? 0) : 0;
      final d = s.length > 5 ? (double.tryParse(s[5]) ?? 0) : 0;
      f = (x) => a * x * x * x + b * x * x + c * x + d;
      // f' = 3ax²+2bx+c → 이차 판별
      final A = 3 * a;
      final B = 2 * b;
      final C = c;
      final disc = B * B - 4 * A * C;
      if (A.abs() > 1e-12 && disc >= 0) {
        final sqrtD = math.sqrt(disc);
        for (final x in [(-B - sqrtD) / (2 * A), (-B + sqrtD) / (2 * A)]) {
          if (x < minX - 0.2 || x > maxX + 0.2) continue;
          final y = f(x);
          if (y < minY - 1 || y > maxY + 1) continue;
          // 이계: f''=6ax+2b
          final f2 = 6 * a * x + 2 * b;
          crit.add(Offset(x, y));
          if (f2.abs() < 1e-9) {
            critTags.add('임계');
          } else {
            critTags.add(f2 < 0 ? '극대' : '극소');
          }
        }
      } else if (A.abs() <= 1e-12 && B.abs() > 1e-12) {
        final x = -C / B;
        if (x >= minX && x <= maxX) {
          crit.add(Offset(x, f(x)));
          critTags.add('임계');
        }
      }
    }

    final padL = 28.0, padR = 16.0, padT = 22.0, padB = 20.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -4; i <= 4; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    final curvePaint = Paint()
      ..color = Colors.lightGreenAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final pts = <Offset>[];
    const steps = 100;
    for (var i = 0; i <= steps; i++) {
      final x = minX + (maxX - minX) * (i / steps);
      final y = f(x);
      if (y.isNaN || y.isInfinite) {
        pts.clear();
        continue;
      }
      if (y < minY - 0.5 || y > maxY + 0.5) {
        if (pts.length >= 2) {
          for (var j = 0; j < pts.length - 1; j++) {
            canvas.drawLine(pts[j], pts[j + 1], curvePaint);
          }
        }
        pts.clear();
        continue;
      }
      pts.add(toScreen(x, y.clamp(minY, maxY)));
    }
    for (var j = 0; j < pts.length - 1; j++) {
      canvas.drawLine(pts[j], pts[j + 1], curvePaint);
    }

    for (var i = 0; i < crit.length; i++) {
      final p = crit[i];
      final scr = toScreen(p.dx, p.dy.clamp(minY, maxY));
      canvas.drawCircle(scr, 5.5, Paint()..color = Colors.amberAccent);
      canvas.drawCircle(
        scr,
        5.5,
        Paint()
          ..color = Colors.black54
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      final tag = i < critTags.length ? critTags[i] : '';
      if (tag.isNotEmpty) {
        _text(
          canvas,
          tag,
          scr + Offset(8, tag == '극대' ? -18 : 6),
          Colors.amberAccent,
          fontSize: 11,
        );
      }
      // 임계점 세로 점선
      if (p.dx >= minX && p.dx <= maxX) {
        _drawDashedLine(
          canvas,
          toScreen(p.dx, minY),
          toScreen(p.dx, maxY),
          Colors.pinkAccent.withValues(alpha: 0.55),
        );
      }
    }

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );
    if (formula.isNotEmpty) {
      _text(
        canvas,
        formula.startsWith('y=') || formula.startsWith('f')
            ? formula
            : 'y=$formula',
        Offset(ox, math.max(2.0, oy - 14)),
        Colors.white70,
        fontSize: 10,
      );
    }
    _text(
      canvas,
      '참고 그래프',
      Offset(ox + plot - 58, oy + plot - 16),
      Colors.white38,
      fontSize: 9,
    );
  }

  /// 0·∞ 곱 극한 스케치 (극한12)
  /// markedSides: [zeroinf, mode, plus|minus, limLabel]
  void _drawZeroInfLimitGraph(Canvas canvas, Size size) {
    const minX = -6.0, maxX = 6.0, minY = -6.0, maxY = 6.0, range = 12.0;
    final s = extras.markedSides;
    final mode = s[1]; // finite | zero | inf
    final toPlus = s[2] != 'minus';
    final limLabel = s[3];
    final limY =
        double.tryParse(limLabel.replaceAll('−', '-')) ??
        (mode == 'zero'
            ? 0.0
            : mode == 'inf'
            ? 4.0
            : 1.0);
    final formula = extras.labels.isNotEmpty ? extras.labels[0] : '';

    double f(double x) {
      if (toPlus && x < 0.5) return double.nan;
      if (!toPlus && x > -0.5) return double.nan;
      if (mode == 'inf') {
        return (toPlus ? 1 : -1) * (0.4 * x.abs() + 0.5);
      }
      final c = mode == 'zero' ? 1.5 : 1.2;
      return limY + c / x;
    }

    final padL = 28.0, padR = 16.0, padT = 22.0, padB = 20.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    if (mode != 'inf' && limY >= minY && limY <= maxY) {
      _drawDashedLine(
        canvas,
        toScreen(minX, limY),
        toScreen(maxX, limY),
        Colors.lightBlueAccent,
      );
    }

    final curvePaint = Paint()
      ..color = Colors.lightGreenAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawBranch(double x0, double x1) {
      final pts = <Offset>[];
      const steps = 60;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = x0 + (x1 - x0) * t;
        final y = f(x);
        if (y.isNaN || !y.isFinite) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], curvePaint);
            }
          }
          pts.clear();
          continue;
        }
        if (y < minY - 1 || y > maxY + 1) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], curvePaint);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], curvePaint);
      }
    }

    if (toPlus) {
      drawBranch(0.6, maxX);
    } else {
      drawBranch(minX, -0.6);
    }

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      formula.isEmpty ? 'f·g (0·∞)' : formula,
      Offset(ox, math.max(2.0, oy - 14)),
      Colors.white70,
      fontSize: 10,
    );
    _text(
      canvas,
      '0·∞ → 구조 정리 후 lim=$limLabel',
      Offset(ox, oy + plot - 14),
      Colors.amberAccent,
      fontSize: 10,
    );
  }

  /// 0/0 약분 후 구멍(가제거 불연속) 그래프 (극한10)
  /// markedSides: [removable, a, limLabel]
  /// 기본형 비교: [aqpcompare, a1, a2, ..., (guide=x0)]
  /// y=a/x 여러 개를 겹쳐 그리고, x=x0 세로 보조선 위에 (x0, a/x0) 점을 찍는다.
  void _drawRationalCompareGraph(Canvas canvas, Size size) {
    const minX = -6.0, maxX = 6.0, minY = -6.0, maxY = 6.0, range = 12.0;
    final s = extras.markedSides;
    final values = <double>[];
    double? guide;
    for (final raw in s.skip(1)) {
      final t = raw.replaceAll('−', '-');
      if (t.startsWith('guide=')) {
        guide = double.tryParse(t.substring(6));
      } else {
        final v = double.tryParse(t);
        if (v != null && v != 0) values.add(v);
      }
    }
    const colors = <Color>[
      Colors.lightGreenAccent,
      Colors.amberAccent,
      Colors.orangeAccent,
      Colors.cyanAccent,
    ];

    final padL = 28.0, padR = 16.0, padT = 20.0, padB = 20.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    final g = guide;
    if (g != null && g >= minX && g <= maxX) {
      _drawDashedLine(
        canvas,
        toScreen(g, minY),
        toScreen(g, maxY),
        Colors.pinkAccent.withValues(alpha: 0.75),
      );
    }

    for (var c = 0; c < values.length; c++) {
      final a = values[c];
      final paint = Paint()
        ..color = colors[c % colors.length]
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      void branch(double x0, double x1) {
        final pts = <Offset>[];
        const steps = 120;
        for (var i = 0; i <= steps; i++) {
          final x = x0 + (x1 - x0) * i / steps;
          final y = a / x;
          if (y < minY - 1 || y > maxY + 1) continue;
          pts.add(toScreen(x, y));
        }
        for (var j = 0; j < pts.length - 1; j++) {
          canvas.drawLine(pts[j], pts[j + 1], paint);
        }
      }

      branch(minX, -0.05);
      branch(0.05, maxX);
      if (g != null && g != 0) {
        final y = a / g;
        if (y >= minY && y <= maxY) {
          canvas.drawCircle(
            toScreen(g, y),
            4.5,
            Paint()..color = colors[c % colors.length],
          );
        }
      }
    }

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );
    String fmt(double v) =>
        v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
    if (g != null) {
      _text(
        canvas,
        'x=${fmt(g)}',
        toScreen(g, minY) + const Offset(4, -16),
        Colors.pinkAccent,
        fontSize: 10,
      );
      for (var c = 0; c < values.length; c++) {
        final y = values[c] / g;
        if (y < minY || y > maxY) continue;
        _text(
          canvas,
          '(${fmt(g)}, ${fmt(y)})',
          toScreen(g, y) + const Offset(7, -7),
          colors[c % colors.length],
          fontSize: 10,
        );
      }
    }
    // 범례: 왼쪽 위(제2사분면)는 a>0 곡선이 지나지 않아 비어 있다.
    for (var c = 0; c < values.length; c++) {
      final a = values[c];
      final label = a < 0 ? 'y=−${fmt(-a)}/x' : 'y=${fmt(a)}/x';
      _text(
        canvas,
        label,
        toScreen(minX, maxY) + Offset(6, 4 + 14.0 * c),
        colors[c % colors.length],
        fontSize: 11,
      );
    }
  }

  void _drawRemovableHoleGraph(Canvas canvas, Size size) {
    const minX = -6.0, maxX = 6.0, minY = -6.0, maxY = 6.0, range = 12.0;
    final s = extras.markedSides;
    final a = double.tryParse(s[1]) ?? 0;
    final limRaw = s[2].replaceAll('−', '-');
    double limY;
    if (limRaw.contains('/')) {
      final parts = limRaw.split('/');
      final n = double.tryParse(parts[0]) ?? 0;
      final d = double.tryParse(parts[1]) ?? 1;
      limY = d == 0 ? 0 : n / d;
    } else {
      limY = double.tryParse(limRaw) ?? 0;
    }
    final fracLabel = extras.labels.isNotEmpty ? extras.labels[0] : '';
    final after = extras.labels.length > 3 ? extras.labels[3] : '';
    // continuous 는 유리식 구멍 수업이다. 세로 점선과 lim 문구는 극한 수업용이다.
    final teachHole =
        extras.labels.length > 1 && extras.labels[1] == 'continuous';

    // 약분 후 직선. 호출부는 y=x+c (기울기 1)이다. 네 번째 값이 있으면 그 기울기를 쓴다.
    final slope = s.length >= 4 ? (double.tryParse(s[3]) ?? 1) : 1.0;
    double f(double x) => limY + slope * (x - a);

    final padL = 28.0, padR = 16.0, padT = 22.0, padB = 20.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    if (!teachHole && a >= minX && a <= maxX) {
      _drawDashedLine(
        canvas,
        toScreen(a, minY),
        toScreen(a, maxY),
        Colors.pinkAccent.withValues(alpha: 0.6),
      );
    }

    final curvePaint = Paint()
      ..color = Colors.lightGreenAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawBranch(double x0, double x1) {
      final pts = <Offset>[];
      const steps = 50;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = x0 + (x1 - x0) * t;
        if ((x - a).abs() < 0.12) continue;
        final y = f(x);
        if (y < minY - 1 || y > maxY + 1) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], curvePaint);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], curvePaint);
      }
    }

    drawBranch(minX, a - 0.15);
    drawBranch(a + 0.15, maxX);

    // 구멍 (열린 원)
    if (limY >= minY && limY <= maxY && a >= minX && a <= maxX) {
      final pt = toScreen(a, limY);
      canvas.drawCircle(pt, 6, Paint()..color = Colors.black87);
      canvas.drawCircle(
        pt,
        6,
        Paint()
          ..color = Colors.amberAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }

    // 주황 보조선(구멍으로 모이는 화살) 없음

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );

    final aLab = a == a.roundToDouble() ? '${a.round()}' : a.toStringAsFixed(1);
    _text(
      canvas,
      fracLabel.length > 26 ? '${fracLabel.substring(0, 24)}…' : fracLabel,
      Offset(ox, math.max(2.0, oy - 14)),
      Colors.white70,
      fontSize: 9,
    );
    final yLab = limY == limY.roundToDouble()
        ? '${limY.round()}'
        : limY.toStringAsFixed(1);
    if (teachHole) {
      final reduced = after.isEmpty ? '직선' : after;
      _text(
        canvas,
        '구멍 ($aLab, $yLab) · 약분 후 $reduced',
        Offset(ox, oy + plot - 14),
        const Color(0xFFFFE082),
        fontSize: 10,
      );
    } else {
      if (after.isNotEmpty) {
        _text(
          canvas,
          '약분 후 ≈ $after (구멍 x=$aLab)',
          Offset(ox, oy + plot - 28),
          const Color(0xFFFFE082),
          fontSize: 10,
        );
      }
      _text(
        canvas,
        'lim = $limRaw  (0/0 → 약분)',
        Offset(ox, oy + plot - 14),
        Colors.amberAccent,
        fontSize: 11,
      );
    }
  }

  /// ∞−∞ 무리 유리화 스케치 (극한11)
  /// markedSides: [infinf, mode, plus|minus, limLabel]
  void _drawInfInfLimitGraph(Canvas canvas, Size size) {
    const minX = -6.0, maxX = 6.0, minY = -6.0, maxY = 6.0, range = 12.0;
    final s = extras.markedSides;
    final mode = s[1]; // zero | half | mhalf
    final toPlus = s[2] != 'minus';
    final limLabel = s[3];
    final formula = extras.labels.isNotEmpty ? extras.labels[0] : '';
    final limY =
        double.tryParse(limLabel.replaceAll('−', '-')) ??
        (mode == 'zero' ? 0.0 : 1.0);

    // 큰 |x| 에서 수평 점근으로 다가가는 스케치 곡선
    double f(double x) {
      if (toPlus && x < 0.5) return double.nan;
      if (!toPlus && x > -0.5) return double.nan;
      // 접근: L + c/x 형태
      final c = mode == 'zero' ? 1.2 : 1.5;
      if (toPlus) {
        return limY + c / x;
      }
      return limY + c / x; // x negative → approaches from other side
    }

    final padL = 28.0, padR = 16.0, padT = 22.0, padB = 20.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    // 수평 점근 (극한값)
    if (limY >= minY && limY <= maxY) {
      _drawDashedLine(
        canvas,
        toScreen(minX, limY),
        toScreen(maxX, limY),
        Colors.lightBlueAccent,
      );
    }

    final curvePaint = Paint()
      ..color = Colors.lightGreenAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawBranch(double x0, double x1) {
      final pts = <Offset>[];
      const steps = 60;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = x0 + (x1 - x0) * t;
        final y = f(x);
        if (y.isNaN || !y.isFinite) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], curvePaint);
            }
          }
          pts.clear();
          continue;
        }
        if (y < minY - 1 || y > maxY + 1) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], curvePaint);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], curvePaint);
      }
    }

    if (toPlus) {
      drawBranch(0.6, maxX);
    } else {
      drawBranch(minX, -0.6);
    }

    // 주황 보조선(∞ 방향 화살) 없음

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );

    if (formula.isNotEmpty) {
      _text(
        canvas,
        formula.length > 28 ? '${formula.substring(0, 26)}…' : formula,
        Offset(ox, math.max(2.0, oy - 14)),
        Colors.white70,
        fontSize: 9,
      );
    }
    _text(
      canvas,
      toPlus ? 'x→∞  (∞−∞ → 유리화)' : 'x→−∞  (∞−∞ → 유리화)',
      Offset(ox, oy + plot - 28),
      Colors.white70,
      fontSize: 10,
    );
    _text(
      canvas,
      'lim = $limLabel',
      Offset(ox, oy + plot - 14),
      Colors.amberAccent,
      fontSize: 11,
    );
    if (limY >= minY && limY <= maxY) {
      _text(
        canvas,
        'y=$limLabel',
        toScreen(maxX, limY) + const Offset(-36, -12),
        Colors.lightBlueAccent,
        fontSize: 10,
      );
    }
  }

  /// 다항 f/g 의 x→±∞ 극한 스케치 (극한9)
  /// markedSides: [polyratio, degF, degG, a, b, plus|minus, limLabel]
  void _drawPolyRatioLimitGraph(Canvas canvas, Size size) {
    const minX = -6.0, maxX = 6.0, minY = -6.0, maxY = 6.0, range = 12.0;
    final s = extras.markedSides;
    final degF = int.tryParse(s[1]) ?? 1;
    final degG = int.tryParse(s[2]) ?? 1;
    final a = double.tryParse(s[3]) ?? 1;
    final b = double.tryParse(s[4]) ?? 1;
    final toPlus = s[5] != 'minus';
    final limLabel = s.length > 6 ? s[6] : '?';
    final mode = extras.labels.length > 1 ? extras.labels[1] : 'same';

    // 큰 |x| 에서 f/g ≈ (a/b) x^{degF-degG}
    double ratioApprox(double x) {
      if (x.abs() < 0.4) return double.nan;
      final power = degF - degG;
      final base = a / b;
      if (power == 0) {
        // 같은 차수: 수평 점근 + 작은 1/x 흔들림
        return base + 0.8 / x;
      }
      if (power < 0) {
        return base / math.pow(x.abs(), -power) * x.sign;
      }
      return base * math.pow(x, power);
    }

    final padL = 28.0, padR = 16.0, padT = 22.0, padB = 20.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    // 같은 차수: 수평점근선
    if (mode == 'same' && b.abs() > 1e-12) {
      final ha = a / b;
      if (ha >= minY && ha <= maxY) {
        _drawDashedLine(
          canvas,
          toScreen(minX, ha),
          toScreen(maxX, ha),
          Colors.lightBlueAccent,
        );
      }
    }
    if (mode == 'zero') {
      _drawDashedLine(
        canvas,
        toScreen(minX, 0),
        toScreen(maxX, 0),
        Colors.lightBlueAccent.withValues(alpha: 0.7),
      );
    }

    final curvePaint = Paint()
      ..color = Colors.lightGreenAccent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawBranch(double x0, double x1) {
      final pts = <Offset>[];
      const steps = 70;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = x0 + (x1 - x0) * t;
        final y = ratioApprox(x);
        if (y.isNaN || y.isInfinite) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], curvePaint);
            }
          }
          pts.clear();
          continue;
        }
        if (y < minY - 1 || y > maxY + 1) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], curvePaint);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], curvePaint);
      }
    }

    drawBranch(minX, -0.5);
    drawBranch(0.5, maxX);

    // 주황 보조선(x→±∞ 화살) 없음

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );

    final tip = mode == 'same'
        ? '같은 차수 → 수평 y≈$limLabel'
        : mode == 'zero'
        ? 'f의 차수 < g의 차수 → 0'
        : 'f의 차수 > g의 차수 → $limLabel';
    _text(
      canvas,
      tip,
      Offset(ox, math.max(2.0, oy - 14)),
      Colors.white70,
      fontSize: 10,
    );
    _text(
      canvas,
      toPlus ? 'x→∞' : 'x→−∞',
      Offset(ox + plot - 40, oy + 4),
      Colors.white70,
      fontSize: 11,
    );
    _text(
      canvas,
      'lim = $limLabel',
      Offset(ox, oy + plot - 16),
      Colors.amberAccent,
      fontSize: 11,
    );
  }

  /// 절댓값 극한 그래프 (극한8)
  /// absv / absratio / absfold
  void _drawAbsLimitGraph(Canvas canvas, Size size) {
    const minX = -6.0, maxX = 6.0, minY = -6.0, maxY = 6.0, range = 12.0;
    final s = extras.markedSides;
    final kind = s[0];
    final formula = extras.labels.isNotEmpty ? extras.labels[0] : '';
    String? note;
    for (final e in extras.labels) {
      if (e.startsWith('f(t)=') ||
          e.startsWith('g(t)=') ||
          e.startsWith('안쪽') ||
          e.startsWith('at ')) {
        note = e;
      }
    }

    late double Function(double) f;
    late double kink; // fold / vertex x
    var isRatio = false;

    if (kind == 'absv' && s.length >= 2) {
      final c = double.tryParse(s[1]) ?? 0;
      kink = c;
      f = (x) => (x - c).abs();
    } else if (kind == 'absratio' && s.length >= 2) {
      final c = double.tryParse(s[1]) ?? 0;
      kink = c;
      isRatio = true;
      f = (x) {
        final d = x - c;
        if (d.abs() < 1e-12) return double.nan;
        return d.abs() / d; // ±1
      };
    } else if (kind == 'absfold' && s.length >= 3) {
      final m = double.tryParse(s[1]) ?? 1;
      final b = double.tryParse(s[2]) ?? 0;
      kink = m.abs() < 1e-12 ? 0 : -b / m;
      f = (x) => (m * x + b).abs();
    } else {
      kink = 0;
      f = (x) => x.abs();
    }

    final padL = 28.0, padR = 16.0, padT = 22.0, padB = 20.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    // 꺾인 점 x=kink 점선
    if (kink >= minX && kink <= maxX) {
      _drawDashedLine(
        canvas,
        toScreen(kink, minY),
        toScreen(kink, maxY),
        Colors.pinkAccent.withValues(alpha: 0.75),
      );
    }

    final leftPaint = Paint()
      ..color = const Color(0xFF80D8FF)
      ..strokeWidth = 2.3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final rightPaint = Paint()
      ..color = const Color(0xFFB9F6CA)
      ..strokeWidth = 2.3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawSeg(double x0, double x1, Paint p, {bool skipNearKink = false}) {
      final pts = <Offset>[];
      const steps = 70;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = x0 + (x1 - x0) * t;
        if (skipNearKink && (x - kink).abs() < 0.06) continue;
        final y = f(x);
        if (y.isNaN || y.isInfinite) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], p);
            }
          }
          pts.clear();
          continue;
        }
        if (y < minY - 1 || y > maxY + 1) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], p);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], p);
      }
    }

    if (isRatio) {
      drawSeg(minX, kink - 0.08, leftPaint, skipNearKink: true);
      drawSeg(kink + 0.08, maxX, rightPaint, skipNearKink: true);
      // 열린 원 at (kink, ±1) 양쪽
      void openAt(double y, Color col) {
        if (y < minY || y > maxY) return;
        final pt = toScreen(kink, y);
        canvas.drawCircle(pt, 5, Paint()..color = Colors.black87);
        canvas.drawCircle(
          pt,
          5,
          Paint()
            ..color = col
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
      }

      openAt(-1, const Color(0xFF80D8FF));
      openAt(1, const Color(0xFFB9F6CA));
    } else {
      drawSeg(minX, kink, leftPaint);
      drawSeg(kink, maxX, rightPaint);
      // 꼭짓점
      final yk = f(kink);
      if (yk.isFinite && yk >= minY && yk <= maxY) {
        canvas.drawCircle(
          toScreen(kink, yk),
          6,
          Paint()..color = Colors.amberAccent,
        );
      }
    }

    // 주황 보조선·접근 하이라이트 없음

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );

    final kLab = kink == kink.roundToDouble()
        ? '${kink.round()}'
        : kink.toStringAsFixed(1);
    if (kink >= minX && kink <= maxX) {
      _text(
        canvas,
        isRatio ? 'x=$kLab (구멍)' : '꺾임 x=$kLab',
        toScreen(kink, maxY) + const Offset(4, 2),
        Colors.pinkAccent,
        fontSize: 10,
      );
    }
    if (isRatio) {
      _text(
        canvas,
        '우=1',
        toScreen(kink + 1.2, 1) + const Offset(0, -12),
        const Color(0xFFB9F6CA),
        fontSize: 10,
      );
      _text(
        canvas,
        '좌=-1',
        toScreen(kink - 1.8, -1) + const Offset(0, 4),
        const Color(0xFF80D8FF),
        fontSize: 10,
      );
    }

    if (formula.isNotEmpty) {
      _text(
        canvas,
        formula,
        Offset(ox, math.max(2.0, oy - 14)),
        Colors.white70,
        fontSize: 10,
      );
    }
    if (note != null) {
      _text(
        canvas,
        note,
        Offset(ox, math.max(2.0, oy - 26)),
        const Color(0xFFFFE082),
        fontSize: 10,
      );
    }
  }

  /// 미분가능성 판정용 국소 그래프.
  /// markedSides: [derivativeShape, shape, centerX]
  /// shape: hole_point | jump | abs_corner | quadratic_smooth |
  ///        linear_corner | isolated | touch | flat_inflection
  void _drawDerivativeLocalShape(Canvas canvas, Size size) {
    final s = extras.markedSides;
    final shape = s[1];
    final center = double.tryParse(s[2]) ?? 0;
    const minX = -3.5, maxX = 3.5, minY = -3.0, maxY = 3.0;
    final padL = 30.0, padR = 18.0, padT = 28.0, padB = 24.0;
    final plot = math.min(size.width - padL - padR, size.height - padT - padB);
    final ox = padL + (size.width - padL - padR - plot) / 2;
    final oy = padT + (size.height - padT - padB - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) => Offset(
      ox + (x - minX) / (maxX - minX) * plot,
      oy + plot - (y - minY) / (maxY - minY) * plot,
    );

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -3; i <= 3; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    const curveColor = Color(0xFFB3E5FC);
    final curve = Paint()
      ..color = curveColor
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final guide = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.7)
      ..strokeWidth = 1.2;
    canvas.drawLine(toScreen(center, minY), toScreen(center, maxY), guide);

    void openPoint(double x, double y) {
      final p = toScreen(x, y);
      canvas.drawCircle(p, 5.2, Paint()..color = Colors.black87);
      canvas.drawCircle(
        p,
        5.2,
        Paint()
          ..color = curveColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1,
      );
    }

    void filledPoint(double x, double y) {
      canvas.drawCircle(toScreen(x, y), 5.2, Paint()..color = curveColor);
    }

    void drawSampled(double Function(double) fn, {double? gapCenter}) {
      Path? path;
      for (var i = 0; i <= 240; i++) {
        final x = minX + (maxX - minX) * i / 240;
        if (gapCenter != null && (x - gapCenter).abs() < 0.07) {
          if (path != null) canvas.drawPath(path, curve);
          path = null;
          continue;
        }
        final y = fn(x);
        if (y < minY - 0.5 || y > maxY + 0.5) {
          if (path != null) canvas.drawPath(path, curve);
          path = null;
          continue;
        }
        final point = toScreen(x, y);
        if (path == null) {
          path = Path()..moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      if (path != null) canvas.drawPath(path, curve);
    }

    double u(double x) => x - center;
    switch (shape) {
      case 'hole_point':
        drawSampled((x) => 0.45 * u(x) * u(x), gapCenter: center);
        openPoint(center, 0);
        filledPoint(center, 2);
      case 'jump':
        canvas.drawLine(toScreen(minX, -1), toScreen(center - 0.08, -1), curve);
        canvas.drawLine(toScreen(center + 0.08, 1), toScreen(maxX, 1), curve);
        openPoint(center, -1);
        filledPoint(center, 1);
      case 'abs_corner':
        drawSampled((x) => u(x).abs());
        filledPoint(center, 0);
      case 'quadratic_smooth':
        drawSampled((x) => 0.45 * u(x) * u(x));
        filledPoint(center, 0);
      case 'linear_corner':
        drawSampled((x) => u(x) < 0 ? u(x) : 0.45 * u(x));
        filledPoint(center, 0);
      case 'isolated':
        drawSampled((x) => 0, gapCenter: center);
        openPoint(center, 0);
        filledPoint(center, 2);
      case 'touch':
        drawSampled((x) => 0.35 * u(x) * u(x));
        filledPoint(center, 0);
      case 'flat_inflection':
        drawSampled((x) => 0.22 * u(x) * u(x) * u(x));
        filledPoint(center, 0);
      default:
        drawSampled((x) => u(x));
        filledPoint(center, 0);
    }

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();
    _text(
      canvas,
      'x=${center == center.roundToDouble() ? center.round() : center}',
      toScreen(center, minY) + const Offset(5, -14),
      const Color(0xFFFFE082),
      fontSize: 10,
    );
    if (extras.labels.length > 1) {
      _text(
        canvas,
        extras.labels[1],
        Offset(ox, math.max(2, oy - 18)),
        Colors.white70,
        fontSize: 10,
      );
    }
  }

  /// 구간함수 6파편 — 정의역 (-3,3) 근사, x∈{-3..3} 경계
  /// markedSides: [piece6, 6×(yL,yR), fc at x=-3..3]  (총 1+12+7=20)
  /// 정수 분석점: x=−2,−1,0,1,2 (열린 구간 (−3,3) 내부)
  void _drawPiece6LimitGraph(Canvas canvas, Size size) {
    const xs = [-3.0, -2.0, -1.0, 0.0, 1.0, 2.0, 3.0];
    const minX = -3.5, maxX = 3.5, minY = -4.0, maxY = 4.0;
    final rangeX = maxX - minX;
    final rangeY = maxY - minY;
    final s = extras.markedSides;
    final yL = <double>[];
    final yR = <double>[];
    for (var i = 0; i < 6; i++) {
      yL.add(double.tryParse(s[1 + 2 * i]) ?? 0);
      yR.add(double.tryParse(s[2 + 2 * i]) ?? 0);
    }
    final fc = <double?>[];
    for (var i = 0; i < 7; i++) {
      final raw = s[13 + i];
      fc.add(raw == 'none' ? null : double.tryParse(raw));
    }

    final padL = 28.0, padR = 16.0, padT = 22.0, padB = 22.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / rangeX * plot;
      final sy = oy + plot - (y - minY) / rangeY * plot;
      return Offset(sx, sy);
    }

    const curveColor = Color(0xFFB3E5FC);

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -3; i <= 3; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
    }
    for (var j = -4; j <= 4; j++) {
      canvas.drawLine(
        toScreen(minX, j.toDouble()),
        toScreen(maxX, j.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    void openCircle(double x, double y) {
      if (y < minY - 0.1 || y > maxY + 0.1) return;
      final pt = toScreen(x, y.clamp(minY, maxY));
      canvas.drawCircle(pt, 5.0, Paint()..color = Colors.black87);
      canvas.drawCircle(
        pt,
        5.0,
        Paint()
          ..color = curveColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    void filledCircle(double x, double y) {
      if (y < minY - 0.1 || y > maxY + 0.1) return;
      final pt = toScreen(x, y.clamp(minY, maxY));
      canvas.drawCircle(pt, 5.0, Paint()..color = curveColor);
      canvas.drawCircle(
        pt,
        5.0,
        Paint()
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    const gap = 0.10;
    final curvePaint = Paint()
      ..color = curveColor
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 6; i++) {
      canvas.drawLine(
        toScreen(xs[i] + gap, yL[i]),
        toScreen(xs[i + 1] - gap, yR[i]),
        curvePaint,
      );
    }

    for (var i = 0; i < 6; i++) {
      openCircle(xs[i], yL[i]);
      openCircle(xs[i + 1], yR[i]);
    }

    for (var i = 0; i < 7; i++) {
      final v = fc[i];
      if (v == null) continue;
      filledCircle(xs[i], v);
    }

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    for (var i = -3; i <= 3; i++) {
      if (i == 0) continue;
      _text(
        canvas,
        '$i',
        toScreen(i.toDouble(), 0) + const Offset(-4, 6),
        Colors.white54,
        fontSize: 10,
      );
    }
    for (var j = -3; j <= 3; j++) {
      if (j == 0) continue;
      _text(
        canvas,
        '$j',
        toScreen(0, j.toDouble()) + const Offset(6, -6),
        Colors.white54,
        fontSize: 10,
      );
    }
    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(2, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      '(-3,3)  ·  ○ 끝점  ·  ● f',
      Offset(ox, math.max(2.0, oy - 16)),
      Colors.white70,
      fontSize: 10,
    );
  }

  /// 구간함수 5파편 (극한5) — 식 없이 그래프만
  /// markedSides: [piece5, yL0,yR0, yL1,yR1, yL2,yR2, yL3,yR3, yL4,yR4,
  ///               fc_-2, fc_-1, fc_0, fc_1, fc_2, fc_3]  (none 가능)
  /// 색: 곡선·끝점 단일 색 (구간별 알록달록·분홍 보조선 없음)
  void _drawPiece5LimitGraph(Canvas canvas, Size size) {
    const xs = [-2.0, -1.0, 0.0, 1.0, 2.0, 3.0];
    const minX = -2.6, maxX = 3.6, minY = -4.0, maxY = 4.0;
    final rangeX = maxX - minX;
    final rangeY = maxY - minY;
    final s = extras.markedSides;
    final yL = <double>[];
    final yR = <double>[];
    for (var i = 0; i < 5; i++) {
      yL.add(double.tryParse(s[1 + 2 * i]) ?? 0);
      yR.add(double.tryParse(s[2 + 2 * i]) ?? 0);
    }
    final fc = <double?>[];
    for (var i = 0; i < 6; i++) {
      final raw = s[11 + i];
      fc.add(raw == 'none' ? null : double.tryParse(raw));
    }

    final padL = 28.0, padR = 16.0, padT = 22.0, padB = 22.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / rangeX * plot;
      final sy = oy + plot - (y - minY) / rangeY * plot;
      return Offset(sx, sy);
    }

    // 단일 곡선색 (칠판 대비 밝은 하늘색)
    const curveColor = Color(0xFFB3E5FC);

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -2; i <= 3; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
    }
    for (var j = -4; j <= 4; j++) {
      canvas.drawLine(
        toScreen(minX, j.toDouble()),
        toScreen(maxX, j.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    void openCircle(double x, double y) {
      if (y < minY - 0.1 || y > maxY + 0.1) return;
      final pt = toScreen(x, y.clamp(minY, maxY));
      canvas.drawCircle(pt, 5.0, Paint()..color = Colors.black87);
      canvas.drawCircle(
        pt,
        5.0,
        Paint()
          ..color = curveColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    void filledCircle(double x, double y) {
      if (y < minY - 0.1 || y > maxY + 0.1) return;
      final pt = toScreen(x, y.clamp(minY, maxY));
      canvas.drawCircle(pt, 5.0, Paint()..color = curveColor);
      canvas.drawCircle(
        pt,
        5.0,
        Paint()
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    const gap = 0.10;
    final curvePaint = Paint()
      ..color = curveColor
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 5; i++) {
      // 직선 파편 (경계는 살짝 띄워 연결 오해 방지)
      canvas.drawLine(
        toScreen(xs[i] + gap, yL[i]),
        toScreen(xs[i + 1] - gap, yR[i]),
        curvePaint,
      );
    }

    // 경계 ○ (좌·우극한 높이)
    for (var i = 0; i < 5; i++) {
      openCircle(xs[i], yL[i]);
      openCircle(xs[i + 1], yR[i]);
    }

    // 함숫값 ● (같은 색 채움)
    for (var i = 0; i < 6; i++) {
      final v = fc[i];
      if (v == null) continue;
      filledCircle(xs[i], v);
    }

    // 분홍 보조선·구간 하이라이트 없음

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    // 축 눈금 숫자
    for (var i = -2; i <= 3; i++) {
      if (i == 0) continue;
      _text(
        canvas,
        '$i',
        toScreen(i.toDouble(), 0) + const Offset(-4, 6),
        Colors.white54,
        fontSize: 10,
      );
    }
    for (var j = -3; j <= 3; j++) {
      if (j == 0) continue;
      _text(
        canvas,
        '$j',
        toScreen(0, j.toDouble()) + const Offset(6, -6),
        Colors.white54,
        fontSize: 10,
      );
    }
    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(2, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      '○ 끝점(극한)  ·  ● f(값)',
      Offset(ox, math.max(2.0, oy - 16)),
      Colors.white70,
      fontSize: 10,
    );
  }

  /// 구간함수 그래프 (이론/2조각) — piece2
  /// markedSides: [piece2, m1, b1, m2, b2, c, fc|none]
  /// labels: [desc, mode, side|x0?]
  void _drawPiecewiseLimitGraph(Canvas canvas, Size size) {
    const minX = -6.0, maxX = 6.0, minY = -6.0, maxY = 6.0, range = 12.0;
    final s = extras.markedSides;
    final m1 = double.tryParse(s[1]) ?? 1;
    final b1 = double.tryParse(s[2]) ?? 0;
    final m2 = double.tryParse(s[3]) ?? 1;
    final b2 = double.tryParse(s[4]) ?? 0;
    final c = double.tryParse(s[5]) ?? 0;
    final fcRaw = s[6];
    final hasFc = fcRaw != 'none';
    final fc = hasFc ? (double.tryParse(fcRaw) ?? 0) : null;

    double leftF(double x) => m1 * x + b1;
    double rightF(double x) => m2 * x + b2;
    final leftLim = leftF(c);
    final rightLim = rightF(c);

    final padL = 28.0, padR = 16.0, padT = 20.0, padB = 20.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    // 경계 x=c 점선
    if (c >= minX && c <= maxX) {
      _drawDashedLine(
        canvas,
        toScreen(c, minY),
        toScreen(c, maxY),
        Colors.pinkAccent.withValues(alpha: 0.75),
      );
    }

    final leftPaint = Paint()
      ..color = const Color(0xFF80D8FF)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final rightPaint = Paint()
      ..color = const Color(0xFFB9F6CA)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawSegment(
      double xStart,
      double xEnd,
      double Function(double) f,
      Paint p,
    ) {
      final pts = <Offset>[];
      const steps = 60;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = xStart + (xEnd - xStart) * t;
        final y = f(x);
        if (y < minY - 1 || y > maxY + 1) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], p);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], p);
      }
    }

    // 왼쪽 조각 (x < c), 오른쪽 조각 (x > c) — 경계는 열린 끝
    final gap = 0.12;
    drawSegment(minX, c - gap, leftF, leftPaint);
    drawSegment(c + gap, maxX, rightF, rightPaint);

    void openCircle(double x, double y, Color color) {
      if (y < minY || y > maxY || x < minX || x > maxX) return;
      final pt = toScreen(x, y);
      canvas.drawCircle(pt, 5.5, Paint()..color = Colors.black87);
      canvas.drawCircle(
        pt,
        5.5,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    void filledCircle(double x, double y, Color color) {
      if (y < minY || y > maxY || x < minX || x > maxX) return;
      canvas.drawCircle(toScreen(x, y), 5.5, Paint()..color = color);
    }

    // 경계 끝점: 열린 원(조각 끝) + 채운 원(함숫값)
    openCircle(c, leftLim, const Color(0xFF80D8FF));
    openCircle(c, rightLim, const Color(0xFFB9F6CA));
    if (hasFc && fc != null) {
      // 함숫값이 좌/우 극한과 같으면 그 쪽을 채움으로 덮음
      filledCircle(c, fc, Colors.amberAccent);
    }

    // 주황 보조선(좌·우 접근 하이라이트) 없음

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    _text(
      canvas,
      'x',
      toScreen(maxX, 0) + const Offset(4, 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      toScreen(0, maxY) + const Offset(4, -2),
      Colors.white54,
      fontSize: 11,
    );

    final cLabel = c == c.roundToDouble()
        ? '${c.round()}'
        : c.toStringAsFixed(1);
    if (c >= minX && c <= maxX) {
      _text(
        canvas,
        'x=$cLabel',
        toScreen(c, maxY) + const Offset(4, 2),
        Colors.pinkAccent,
        fontSize: 10,
      );
    }

    // 좌·우 극한 높이 라벨
    final ll = leftLim == leftLim.roundToDouble()
        ? '${leftLim.round()}'
        : leftLim.toStringAsFixed(1);
    final rl = rightLim == rightLim.roundToDouble()
        ? '${rightLim.round()}'
        : rightLim.toStringAsFixed(1);
    if (leftLim >= minY && leftLim <= maxY) {
      _text(
        canvas,
        'L=$ll',
        toScreen(c, leftLim) + const Offset(-34, -14),
        const Color(0xFF80D8FF),
        fontSize: 10,
      );
    }
    if (rightLim >= minY &&
        rightLim <= maxY &&
        (rightLim - leftLim).abs() > 0.4) {
      _text(
        canvas,
        'R=$rl',
        toScreen(c, rightLim) + const Offset(8, -14),
        const Color(0xFFB9F6CA),
        fontSize: 10,
      );
    }
    if (hasFc && fc != null && fc >= minY && fc <= maxY) {
      final fl = fc == fc.roundToDouble()
          ? '${fc.round()}'
          : fc.toStringAsFixed(1);
      _text(
        canvas,
        'f($cLabel)=$fl',
        toScreen(c, fc) + const Offset(8, 6),
        Colors.amberAccent,
        fontSize: 10,
      );
    }

    _text(
      canvas,
      '구간함수 (파랑:x<$cLabel / 초록:x>$cLabel)',
      Offset(ox, math.max(2.0, oy - 14)),
      Colors.white70,
      fontSize: 10,
    );
  }

  /// 합성함수 극한 — y=f(x) | y=g(x) 이중 그래프
  /// markedSides: [comp2, mf1,bf1,mf2,bf2,cf,fcf, mg1,bg1,mg2,bg2,cg,gcg]
  /// labels: [order f(g)|g(f), approach a, highlight comp|inner|outer]
  void _drawCompositeLimitGraph(Canvas canvas, Size size) {
    final s = extras.markedSides;
    final mf1 = double.tryParse(s[1]) ?? 1;
    final bf1 = double.tryParse(s[2]) ?? 0;
    final mf2 = double.tryParse(s[3]) ?? 1;
    final bf2 = double.tryParse(s[4]) ?? 0;
    final cf = double.tryParse(s[5]) ?? 0;
    final fcfRaw = s[6];
    final hasFf = fcfRaw != 'none';
    final fcf = hasFf ? (double.tryParse(fcfRaw) ?? 0) : null;

    final mg1 = double.tryParse(s[7]) ?? 1;
    final bg1 = double.tryParse(s[8]) ?? 0;
    final mg2 = double.tryParse(s[9]) ?? 1;
    final bg2 = double.tryParse(s[10]) ?? 0;
    final cg = double.tryParse(s[11]) ?? 0;
    final gcgRaw = s[12];
    final hasGg = gcgRaw != 'none';
    final gcg = hasGg ? (double.tryParse(gcgRaw) ?? 0) : null;

    final order = extras.labels.isNotEmpty ? extras.labels[0] : 'f(g)';
    final approach = extras.labels.length > 1 ? extras.labels[1] : '0';
    final highlight = extras.labels.length > 2 ? extras.labels[2] : 'comp';

    // 좌: f , 우: g
    final gap = 8.0;
    final halfW = (size.width - gap) / 2;
    final leftRect = Rect.fromLTWH(0, 0, halfW, size.height);
    final rightRect = Rect.fromLTWH(halfW + gap, 0, halfW, size.height);

    final hiF = highlight == 'outer' || highlight == 'comp';
    final hiG = highlight == 'inner' || highlight == 'comp';

    _drawMiniPieceGraph(
      canvas,
      leftRect,
      m1: mf1,
      b1: bf1,
      m2: mf2,
      b2: bf2,
      c: cf,
      fc: fcf,
      title: 'y = f(x)',
      accent: const Color(0xFF80D8FF),
      accentR: const Color(0xFF40C4FF),
      highlightBoundary: hiF,
      approachLabel: order == 'g(f)' ? approach : null,
    );
    _drawMiniPieceGraph(
      canvas,
      rightRect,
      m1: mg1,
      b1: bg1,
      m2: mg2,
      b2: bg2,
      c: cg,
      fc: gcg,
      title: 'y = g(x)',
      accent: const Color(0xFFB9F6CA),
      accentR: const Color(0xFF69F0AE),
      highlightBoundary: hiG,
      approachLabel: order == 'f(g)' || highlight == 'inner' ? approach : null,
    );

    // 하단 안내
    final tip = order == 'g(f)'
        ? '합성: lim g(f(x))  →  f 먼저, 그다음 g'
        : highlight == 'inner'
        ? '안쪽: lim g(x) 를 g 그래프에서 읽기'
        : highlight == 'outer'
        ? '바깥: lim f 를 f 그래프에서 읽기'
        : '합성: lim f(g(x))  →  g 먼저, 그다음 f';
    _text(
      canvas,
      tip,
      Offset(8, size.height - 16),
      Colors.white70,
      fontSize: 10,
    );
  }

  /// 작은 좌표창에 구간 일차식 그래프 1개
  void _drawMiniPieceGraph(
    Canvas canvas,
    Rect area, {
    required double m1,
    required double b1,
    required double m2,
    required double b2,
    required double c,
    required double? fc,
    required String title,
    required Color accent,
    required Color accentR,
    bool highlightBoundary = false,
    String? approachLabel,
  }) {
    const minX = -6.0, maxX = 6.0, minY = -6.0, maxY = 6.0, range = 12.0;
    final padL = 18.0, padR = 8.0, padT = 18.0, padB = 14.0;
    final availW = area.width - padL - padR;
    final availH = area.height - padT - padB;
    if (availW < 20 || availH < 20) return;
    final plot = math.min(availW, availH);
    final ox = area.left + padL + (availW - plot) / 2;
    final oy = area.top + padT + (availH - plot) / 2;
    final plotRect = Rect.fromLTWH(ox, oy, plot, plot);

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / range * plot;
      final sy = oy + plot - (y - minY) / range * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(plotRect);
    canvas.drawRect(
      plotRect,
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 0.8;
    for (var i = -6; i <= 6; i += 2) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.2;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    if (c >= minX && c <= maxX) {
      _drawDashedLine(
        canvas,
        toScreen(c, minY),
        toScreen(c, maxY),
        Colors.pinkAccent.withValues(alpha: highlightBoundary ? 0.9 : 0.55),
      );
    }

    double leftF(double x) => m1 * x + b1;
    double rightF(double x) => m2 * x + b2;
    final leftLim = leftF(c);
    final rightLim = rightF(c);

    final leftPaint = Paint()
      ..color = accent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final rightPaint = Paint()
      ..color = accentR
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawSeg(double x0, double x1, double Function(double) f, Paint p) {
      final pts = <Offset>[];
      const steps = 40;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = x0 + (x1 - x0) * t;
        final y = f(x);
        if (y < minY - 1 || y > maxY + 1) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], p);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], p);
      }
    }

    const gapX = 0.12;
    drawSeg(minX, c - gapX, leftF, leftPaint);
    drawSeg(c + gapX, maxX, rightF, rightPaint);

    void openC(double x, double y, Color col) {
      if (y < minY || y > maxY) return;
      final pt = toScreen(x, y);
      canvas.drawCircle(pt, 4.5, Paint()..color = Colors.black87);
      canvas.drawCircle(
        pt,
        4.5,
        Paint()
          ..color = col
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }

    void fillC(double x, double y, Color col) {
      if (y < minY || y > maxY) return;
      canvas.drawCircle(toScreen(x, y), 4.5, Paint()..color = col);
    }

    openC(c, leftLim, accent);
    openC(c, rightLim, accentR);
    if (fc != null) {
      fillC(c, fc, Colors.amberAccent);
    }

    // 주황 보조선(경계 접근 화살) 없음

    canvas.drawRect(
      plotRect,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.restore();

    _text(
      canvas,
      title,
      Offset(ox, math.max(area.top + 2, oy - 14)),
      Colors.white,
      fontSize: 11,
    );

    final cLab = c == c.roundToDouble() ? '${c.round()}' : c.toStringAsFixed(1);
    if (c >= minX && c <= maxX) {
      _text(
        canvas,
        'x=$cLab',
        toScreen(c, maxY) + const Offset(2, 1),
        Colors.pinkAccent,
        fontSize: 9,
      );
    }

    // 극한 높이
    final ll = leftLim.roundToDouble() == leftLim
        ? '${leftLim.round()}'
        : leftLim.toStringAsFixed(1);
    if (leftLim >= minY && leftLim <= maxY) {
      _text(
        canvas,
        ll,
        toScreen(c, leftLim) + const Offset(-16, -12),
        accent,
        fontSize: 9,
      );
    }
    if ((rightLim - leftLim).abs() > 0.35 &&
        rightLim >= minY &&
        rightLim <= maxY) {
      final rl = rightLim.roundToDouble() == rightLim
          ? '${rightLim.round()}'
          : rightLim.toStringAsFixed(1);
      _text(
        canvas,
        rl,
        toScreen(c, rightLim) + const Offset(6, -12),
        accentR,
        fontSize: 9,
      );
    }

    if (approachLabel != null && approachLabel.isNotEmpty) {
      _text(
        canvas,
        '→$approachLabel',
        Offset(ox + plot - 28, oy + 4),
        Colors.white70,
        fontSize: 10,
      );
    }
  }

  // ── 닮음 단원 전용 그림 (2026-10-27) ──

  String _extraLabel(String key, String fallback) {
    for (final l in extras.labels) {
      if (l.startsWith('$key=')) return l.substring(key.length + 1);
    }
    return fallback;
  }

  String _simSide(int i, [String fallback = '']) {
    final s = extras.markedSides;
    return i < s.length && s[i].isNotEmpty ? s[i] : fallback;
  }

  void _strokeSimTriangle(
    Canvas canvas,
    Offset a,
    Offset b,
    Offset c,
    Color color,
  ) {
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.10)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _labelOutward(
    Canvas canvas,
    String text,
    Offset point,
    Offset from,
    Color color, {
    double dist = 14,
    double fontSize = 13,
  }) {
    final dir = point - from;
    final u = dir.distance < 1 ? const Offset(0, -1) : dir / dir.distance;
    final w = text.length * fontSize * 0.33;
    _text(
      canvas,
      text,
      point + u * dist + Offset(-w, -fontSize * 0.6),
      color,
      fontSize: fontSize,
    );
  }

  void _drawCaption(Canvas canvas, Size size, String caption) {
    if (caption.isEmpty) return;
    _text(
      canvas,
      caption,
      Offset(size.width * 0.5 - caption.length * 3.6, size.height * 0.04),
      Colors.lightGreenAccent,
      fontSize: 12,
    );
  }

  /// 그림자와 닮음: 막대와 나무, 각각의 그림자가 만드는 두 직각삼각형.
  /// markedSides = [막대 높이, 막대 그림자, 나무 높이, 나무 그림자]
  void _drawShadowPair(Canvas canvas, Size size) {
    final groundY = size.height * 0.84;
    final ground = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1.4;
    canvas.drawLine(
      Offset(size.width * 0.04, groundY),
      Offset(size.width * 0.96, groundY),
      ground,
    );

    void one({
      required double footX,
      required double shadow,
      required String hLabel,
      required String sLabel,
      required Color color,
      required bool tree,
    }) {
      final height = shadow * 0.75;
      final foot = Offset(footX, groundY);
      final top = Offset(footX, groundY - height);
      final tip = Offset(footX + shadow, groundY);
      _strokeSimTriangle(canvas, top, foot, tip, color);
      canvas.drawLine(
        foot,
        top,
        Paint()
          ..color = tree ? Colors.lightGreenAccent : Colors.white
          ..strokeWidth = tree ? 5 : 4
          ..strokeCap = StrokeCap.round,
      );
      if (tree) {
        canvas.drawCircle(
          top + const Offset(0, 6),
          math.max(10, height * 0.12),
          Paint()..color = Colors.lightGreenAccent.withValues(alpha: 0.35),
        );
      }
      _drawRightAngleMarkSmall(canvas, foot, tip, top, size: 10);
      _text(
        canvas,
        hLabel,
        Offset(footX - 12 - hLabel.length * 7.0, groundY - height / 2 - 8),
        Colors.white,
      );
      _text(
        canvas,
        sLabel,
        Offset(footX + shadow / 2 - sLabel.length * 3.6, groundY + 6),
        Colors.amberAccent,
      );
    }

    final w = size.width;
    one(
      footX: w * 0.12,
      shadow: w * 0.18,
      hLabel: _simSide(0, '1.5m'),
      sLabel: _simSide(1, '2m'),
      color: Colors.amberAccent,
      tree: false,
    );
    one(
      footX: w * 0.48,
      shadow: math.min(w * 0.46, size.height * 0.92),
      hLabel: _simSide(2, '?'),
      sLabel: _simSide(3, '12m'),
      color: Colors.amberAccent,
      tree: true,
    );
    _drawCaption(canvas, size, _extraLabel('caption', '햇빛 각도가 같아 → AA 닮음'));
  }

  /// 크기가 다른 두 닮은 삼각형 ABC, DEF.
  /// markedSides = [AB, BC, CA, DE, EF, FD], markedAngles = [A, B, C, D, E, F]
  /// labels: 'ratio=m:n' (ABC : DEF), 'caption=…'
  void _drawSimilarPair(Canvas canvas, Size size) {
    final sides = extras.markedSides;
    final angles = extras.markedAngles;
    double? numAt(List<String> l, int i) => i < l.length
        ? double.tryParse(l[i].replaceAll('°', '').replaceAll('cm', '').trim())
        : null;
    final shape = _extraLabel(
      'shape',
      '',
    ).split(',').map((v) => double.tryParse(v.trim())).toList();
    double? shapeAt(int i) => i < shape.length ? shape[i] : null;
    final ab = shapeAt(0) ?? numAt(sides, 0) ?? 5;
    final bc = shapeAt(1) ?? numAt(sides, 1) ?? 6;
    final angB = (shapeAt(2) ?? numAt(angles, 1) ?? 62) * math.pi / 180;
    var k = 1.5;
    final ratio = _extraLabel('ratio', '');
    if (ratio.contains(':')) {
      final p = ratio.split(':');
      final m = double.tryParse(p[0].trim());
      final n = double.tryParse(p[1].trim());
      if (m != null && n != null && m > 0 && n > 0) k = n / m;
    }
    final ax = ab * math.cos(angB);
    final ay = ab * math.sin(angB);
    final minX = math.min(0.0, ax);
    final maxX = math.max(bc, ax);
    final w1 = maxX - minX;
    final h1 = ay;
    final left = size.width * 0.07;
    final gap = size.width * 0.13;
    final s = math.min(
      (size.width * 0.86 - gap) / (w1 * (1 + k)),
      size.height * 0.62 / (h1 * k),
    );
    final baseY = size.height * 0.84;

    List<Offset> tri(double originX, double scale) {
      final bx = originX - minX * scale;
      return [
        Offset(bx + ax * scale, baseY - ay * scale),
        Offset(bx, baseY),
        Offset(bx + bc * scale, baseY),
      ];
    }

    final t1 = tri(left, s);
    final t2 = tri(left + w1 * s + gap, s * k);
    const names = ['A', 'B', 'C', 'D', 'E', 'F'];
    final colors = [Colors.lightBlueAccent, Colors.amberAccent];
    for (var t = 0; t < 2; t++) {
      final p = t == 0 ? t1 : t2;
      final color = colors[t];
      _strokeSimTriangle(canvas, p[0], p[1], p[2], color);
      final g = Offset(
        (p[0].dx + p[1].dx + p[2].dx) / 3,
        (p[0].dy + p[1].dy + p[2].dy) / 3,
      );
      for (var i = 0; i < 3; i++) {
        _labelOutward(canvas, names[t * 3 + i], p[i], g, color, dist: 13);
        // 변 i: (i, i+1)  → AB, BC, CA
        final label = t * 3 + i < sides.length ? sides[t * 3 + i] : '';
        if (label.isNotEmpty) {
          final q1 = p[i];
          final q2 = p[(i + 1) % 3];
          final mid = Offset((q1.dx + q2.dx) / 2, (q1.dy + q2.dy) / 2);
          _labelOutward(canvas, label, mid, g, Colors.white, dist: 13);
        }
        final ang = t * 3 + i < angles.length ? angles[t * 3 + i] : '';
        if (ang.isNotEmpty) {
          final v = p[i];
          final r = math.max(12.0, 15.0 * (t == 0 ? 1 : 1.1));
          _drawAngleArcBetween(
            canvas,
            v,
            p[(i + 1) % 3],
            p[(i + 2) % 3],
            radius: r,
            color: Colors.lightGreenAccent,
          );
          if (ang != '•') {
            final pos = _angleLabelOffset(
              v,
              p[(i + 1) % 3],
              p[(i + 2) % 3],
              r + 15,
            );
            _text(
              canvas,
              ang,
              pos + Offset(-ang.length * 3.4, -7),
              Colors.lightGreenAccent,
              fontSize: 11,
            );
          }
        }
      }
    }
    _drawCaption(canvas, size, _extraLabel('caption', ''));
  }

  /// 세 평행선 l, m, n과 두 직선: 평행선 사이 선분의 비.
  /// markedSides = [왼쪽 위, 왼쪽 아래, 오른쪽 위, 오른쪽 아래]
  void _drawThreeParallels(Canvas canvas, Size size) {
    double? n(int i) => double.tryParse(_simSide(i));
    final up = n(0) ?? 4;
    final down = n(1) ?? 6;
    final top = size.height * 0.16;
    final total = size.height * 0.66;
    final y1 = top;
    final y2 = top + total * up / (up + down);
    final y3 = top + total;
    final linePaint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.8;
    final ys = [y1, y2, y3];
    const names = ['l', 'm', 'n'];
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(size.width * 0.10, ys[i]),
        Offset(size.width * 0.94, ys[i]),
        linePaint,
      );
      _text(
        canvas,
        names[i],
        Offset(size.width * 0.04, ys[i] - 9),
        Colors.white70,
      );
    }
    Offset onT(double x1, double x3, double y) =>
        Offset(x1 + (x3 - x1) * (y - y1) / (y3 - y1), y);
    final tA1 = size.width * 0.24;
    final tA3 = size.width * 0.40;
    final tB1 = size.width * 0.60;
    final tB3 = size.width * 0.88;
    final tp = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2.2;
    canvas
      ..drawLine(onT(tA1, tA3, y1 - 14), onT(tA1, tA3, y3 + 14), tp)
      ..drawLine(onT(tB1, tB3, y1 - 14), onT(tB1, tB3, y3 + 14), tp);
    for (final y in ys) {
      canvas
        ..drawCircle(onT(tA1, tA3, y), 3.2, Paint()..color = Colors.amberAccent)
        ..drawCircle(
          onT(tB1, tB3, y),
          3.2,
          Paint()..color = Colors.amberAccent,
        );
    }
    void segLabel(
      double x1,
      double x3,
      double ya,
      double yb,
      String t,
      double dx,
    ) {
      final mid = onT(x1, x3, (ya + yb) / 2);
      _text(canvas, t, mid + Offset(dx, -8), Colors.lightGreenAccent);
    }

    segLabel(tA1, tA3, y1, y2, _simSide(0, '4'), -22);
    segLabel(tA1, tA3, y2, y3, _simSide(1, '6'), -22);
    segLabel(tB1, tB3, y1, y2, _simSide(2, 'x'), 10);
    segLabel(tB1, tB3, y2, y3, _simSide(3, '9'), 10);
    _drawCaption(canvas, size, _extraLabel('caption', 'l ∥ m ∥ n'));
  }

  /// 사다리꼴 ABCD (AD ∥ BC)와 두 다리 위의 점 E, F를 이은 EF.
  /// markedSides = [AD, EF, BC], labels: 'ratio=AE:EB'
  void _drawTrapezoidEF(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    double? n(int i) =>
        double.tryParse(_simSide(i).replaceAll(RegExp(r'[^0-9.]'), ''));
    final ad = n(0) ?? 6;
    final bc = n(2) ?? 12;
    final bottomW = w * 0.70;
    final topW = bottomW * (ad / bc).clamp(0.25, 0.9);
    final cx = w * 0.5;
    final a = Offset(cx - topW / 2 - w * 0.04, h * 0.20);
    final d = Offset(cx + topW / 2 - w * 0.04, h * 0.20);
    final b = Offset(cx - bottomW / 2, h * 0.80);
    final c = Offset(cx + bottomW / 2, h * 0.80);
    var t = 1 / 3;
    final ratio = _extraLabel('ratio', '1:2');
    final parts = ratio.split(':');
    if (parts.length == 2) {
      final p = double.tryParse(parts[0].trim());
      final q = double.tryParse(parts[1].trim());
      if (p != null && q != null && p + q > 0) t = p / (p + q);
    }
    final e = Offset.lerp(a, b, t)!;
    final f = Offset.lerp(d, c, t)!;
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(d.dx, d.dy)
      ..lineTo(c.dx, c.dy)
      ..lineTo(b.dx, b.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.10)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      e,
      f,
      Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 2.4,
    );
    // AD ∥ BC 화살표 표시
    void arrowMark(Offset p, Offset q) {
      final m = Offset((p.dx + q.dx) / 2, (p.dy + q.dy) / 2);
      final ap = Paint()
        ..color = Colors.white70
        ..strokeWidth = 1.6;
      canvas
        ..drawLine(m + const Offset(-5, -5), m, ap)
        ..drawLine(m + const Offset(-5, 5), m, ap);
    }

    arrowMark(a, d);
    arrowMark(b, c);
    arrowMark(e, f);
    for (final p in [a, b, c, d, e, f]) {
      canvas.drawCircle(p, 3, Paint()..color = Colors.white);
    }
    _text(canvas, 'A', a + const Offset(-14, -16), Colors.lightBlueAccent);
    _text(canvas, 'D', d + const Offset(4, -16), Colors.lightBlueAccent);
    _text(canvas, 'B', b + const Offset(-14, 2), Colors.lightBlueAccent);
    _text(canvas, 'C', c + const Offset(4, 2), Colors.lightBlueAccent);
    _text(canvas, 'E', e + const Offset(-16, -8), Colors.amberAccent);
    _text(canvas, 'F', f + const Offset(6, -8), Colors.amberAccent);
    final adL = _simSide(0, '6');
    final efL = _simSide(1, '?');
    final bcL = _simSide(2, '12');
    _text(
      canvas,
      adL,
      Offset((a.dx + d.dx) / 2 - adL.length * 3.6, a.dy - 24),
      Colors.white,
    );
    _text(
      canvas,
      efL,
      Offset((e.dx + f.dx) / 2 - efL.length * 3.6 + 14, e.dy - 22),
      Colors.amberAccent,
    );
    _text(
      canvas,
      bcL,
      Offset((b.dx + c.dx) / 2 - bcL.length * 3.6, b.dy + 6),
      Colors.white,
    );
    _drawCaption(
      canvas,
      size,
      _extraLabel('caption', 'AD ∥ EF ∥ BC,  AE : EB = $ratio'),
    );
  }

  /// 닮은 두 원뿔: 닮음비와 부피비.
  /// markedSides = [작은 높이, 큰 높이], labels: 'caption=…'
  void _drawConeRatioPair(Canvas canvas, Size size) {
    final baseY = size.height * 0.80;
    void cone(double cx, double r, double hgt, String hLabel, Color color) {
      final apex = Offset(cx, baseY - hgt);
      final rect = Rect.fromCenter(
        center: Offset(cx, baseY),
        width: r * 2,
        height: r * 0.5,
      );
      final body = Path()
        ..moveTo(cx - r, baseY)
        ..lineTo(apex.dx, apex.dy)
        ..lineTo(cx + r, baseY)
        ..arcTo(rect, 0, math.pi, false)
        ..close();
      canvas.drawPath(
        body,
        Paint()
          ..color = color.withValues(alpha: 0.12)
          ..style = PaintingStyle.fill,
      );
      final stroke = Paint()
        ..color = color
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke;
      canvas
        ..drawLine(Offset(cx - r, baseY), apex, stroke)
        ..drawLine(Offset(cx + r, baseY), apex, stroke)
        ..drawArc(rect, 0, math.pi, false, stroke);
      _drawDashedArc(canvas, rect, color);
      _drawDashedLine(
        canvas,
        apex,
        Offset(cx, baseY),
        Colors.white70,
        strokeWidth: 1.2,
      );
      _drawRightAngleMarkSmall(
        canvas,
        Offset(cx, baseY),
        Offset(cx + r, baseY),
        apex,
        size: 7,
      );
      _text(canvas, hLabel, Offset(cx + 5, baseY - hgt / 2 - 8), Colors.white);
    }

    final h = size.height;
    final w = size.width;
    final bigH = h * 0.60;
    cone(
      w * 0.24,
      w * 0.08,
      bigH / 2,
      _simSide(0, 'h'),
      Colors.lightBlueAccent,
    );
    cone(w * 0.64, w * 0.16, bigH, _simSide(1, '2h'), Colors.amberAccent);
    _drawCaption(
      canvas,
      size,
      _extraLabel('caption', '닮음비 1 : 2  →  부피비 1 : 8'),
    );
  }

  void _drawDashedArc(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    const steps = 12;
    for (var i = 0; i < steps; i += 2) {
      canvas.drawArc(
        rect,
        math.pi + math.pi * i / steps,
        math.pi / steps,
        false,
        paint,
      );
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset offset,
    Color color, {
    double fontSize = 13,
  }) {
    // 캔버스 라벨의 분수(1/2, π/3, 2π/3, x/2)는 빗금 없이 세로 분수로 그린다.
    if (_canvasFraction.hasMatch(text)) {
      final small = fontSize * 0.78;
      final lineH = small * 2 + 6;
      _textWithFractions(
        canvas,
        text,
        Offset(offset.dx, offset.dy + (fontSize * 1.2 - lineH) / 2),
        color,
        fontSize: fontSize,
      );
      return;
    }
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  static final RegExp _canvasFraction = RegExp(r'(\d*[xπ]|\d*√\d+|\d+)/(\d+)');

  /// 선분 이름 위에 바(교과서 기호).
  double _drawOverlineName(
    Canvas canvas,
    String name,
    Offset offset,
    Color color, {
    double fontSize = 13,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: name,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
    canvas.drawLine(
      Offset(offset.dx + 0.6, offset.dy + fontSize * 0.08),
      Offset(offset.dx + tp.width - 0.6, offset.dy + fontSize * 0.08),
      Paint()
        ..color = color
        ..strokeWidth = (fontSize * 0.09).clamp(1.1, 1.8)
        ..strokeCap = StrokeCap.round,
    );
    return tp.width;
  }

  void _drawSegmentPhrase(
    Canvas canvas,
    Offset origin,
    Color color,
    double fontSize,
    List<String> parts,
  ) {
    var x = origin.dx;
    for (final part in parts) {
      if (RegExp(r"^[A-Z](?:′|')?[A-Z](?:′|')?$").hasMatch(part)) {
        x +=
            _drawOverlineName(
              canvas,
              part,
              Offset(x, origin.dy),
              color,
              fontSize: fontSize,
            ) +
            3;
      } else {
        final tp = TextPainter(
          text: TextSpan(
            text: part,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x, origin.dy));
        x += tp.width + 3;
      }
    }
  }

  /// 일반각 단위원: 시초선(양의 x축) · 동경 · 사분면 번호
  /// Flutter 각: 0=오른쪽, 반시계+. 수학 표준도 동일(화면 y는 아래로 증가 → sin 부호 반전).
  void _drawGeneralAngle(Canvas canvas, Size size, Paint paint) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final r = math.min(size.width, size.height) * 0.34;
    final c = Offset(cx, cy);
    final mode = extras.labels.isNotEmpty ? extras.labels.first : 'quadrant';
    final caption = extras.labels.length > 1 ? extras.labels[1] : '';
    final angStr = extras.labels.length > 2 ? extras.labels[2] : '60';
    final angDeg = double.tryParse(angStr.replaceAll('°', '').trim()) ?? 60;
    final side0 = extras.markedSides.isNotEmpty ? extras.markedSides[0] : '';
    final highlightQ = extras.markedSides.length > 1
        ? int.tryParse(extras.markedSides[1])
        : null;

    // 사분면 배경 살짝 강조
    // 수학 Q1~Q4 → 화면 각( y↓ ): 0~-π/2, -π/2~-π, -π~-3π/2, -3π/2~-2π
    if (highlightQ != null && highlightQ >= 1 && highlightQ <= 4) {
      final qStarts = [0.0, -math.pi / 2, -math.pi, -3 * math.pi / 2];
      final start = qStarts[highlightQ - 1];
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..arcTo(
          Rect.fromCircle(center: c, radius: r),
          start,
          -math.pi / 2,
          false,
        )
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.orangeAccent.withValues(alpha: 0.14)
          ..style = PaintingStyle.fill,
      );
    }

    // 축
    final axis = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(Offset(cx - r * 1.2, cy), Offset(cx + r * 1.25, cy), axis)
      ..drawLine(Offset(cx, cy + r * 1.15), Offset(cx, cy - r * 1.2), axis);
    // 원
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = Colors.lightBlueAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    // 사분면 번호
    final qPos = [
      Offset(cx + r * 0.42, cy - r * 0.42), // 1
      Offset(cx - r * 0.55, cy - r * 0.42), // 2
      Offset(cx - r * 0.55, cy + r * 0.38), // 3
      Offset(cx + r * 0.42, cy + r * 0.38), // 4
    ];
    for (var i = 0; i < 4; i++) {
      final hi = highlightQ == i + 1;
      _text(
        canvas,
        '${i + 1}',
        qPos[i],
        hi ? Colors.orangeAccent : Colors.white54,
        fontSize: hi ? 15 : 12,
      );
    }
    _text(
      canvas,
      'x',
      Offset(cx + r * 1.12, cy + 4),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'y',
      Offset(cx + 6, cy - r * 1.18),
      Colors.white54,
      fontSize: 11,
    );
    _text(
      canvas,
      'O',
      Offset(cx - 14, cy + 6),
      Colors.amberAccent,
      fontSize: 11,
    );

    // 시초선 (양의 x축, 화살)
    final initPaint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    final initEnd = Offset(cx + r, cy);
    canvas.drawLine(c, initEnd, initPaint);
    _drawArrowHead(canvas, c, initEnd, Colors.white70);
    _text(
      canvas,
      '시초선',
      Offset(cx + r * 0.55, cy + 10),
      Colors.white60,
      fontSize: 10,
    );

    Offset rayEnd(double deg) {
      final rad = deg * math.pi / 180;
      // 화면: x = cos, y = -sin
      return Offset(cx + r * math.cos(rad), cy - r * math.sin(rad));
    }

    void drawRay(double deg, Color color, String label, {double width = 2.6}) {
      final end = rayEnd(deg);
      final p = Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      // 원 밖으로 조금 더
      final rad = deg * math.pi / 180;
      final far = Offset(
        cx + r * 1.12 * math.cos(rad),
        cy - r * 1.12 * math.sin(rad),
      );
      canvas.drawLine(c, far, p);
      canvas.drawCircle(end, 3.5, Paint()..color = color);
      _drawArrowHead(canvas, c, far, color);
      final lx = far.dx + (far.dx > cx ? 4 : -28);
      final ly = far.dy + (far.dy < cy ? -14 : 4);
      _text(canvas, label, Offset(lx, ly), color, fontSize: 11);
    }

    // 주 동경
    final mainColor = Colors.amberAccent;
    // 정답인 각은 숫자 없이 동경만 그린다(생성기가 'hideAngle'을 붙임).
    final hideAngle =
        extras.labels.length > 3 && extras.labels[3] == 'hideAngle';
    drawRay(angDeg, mainColor, hideAngle ? '' : '${angDeg.round()}°');

    // 중심각 호 (0 → angDeg, 부호 반영)
    final sweep = angDeg * math.pi / 180;
    if (sweep.abs() > 0.05) {
      final arcR = r * 0.28;
      // 화면 각: 0에서 시작해 -sweep (y 반전)
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: arcR),
        0,
        -sweep,
        false,
        Paint()
          ..color = Colors.orangeAccent
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      final mid = -sweep / 2;
      _text(
        canvas,
        'θ',
        Offset(
          cx + arcR * 1.35 * math.cos(mid) - 4,
          cy + arcR * 1.35 * math.sin(mid) - 6,
        ),
        Colors.orangeAccent,
        fontSize: 12,
      );
    }

    // 보조 동경 (동격·다른 각)
    if (side0.isNotEmpty &&
        (mode == 'coterminal' || mode == 'dual' || mode == 'find')) {
      final ang2 = double.tryParse(side0.replaceAll('°', '').trim());
      if (ang2 != null) {
        drawRay(ang2, Colors.lightGreenAccent, '${ang2.round()}°', width: 2.0);
      }
    }

    if (caption.isNotEmpty) {
      _text(
        canvas,
        caption,
        Offset(cx - r * 0.9, cy + r * 1.22),
        Colors.white70,
        fontSize: 11,
      );
    }
  }

  /// 미적분 기본서 곡선.
  /// labels[0]: tangent | antiderivative | secant | area | below | even | odd | ivt | rolle | squeeze | sinc | twocurves | motion | powerArea | productArea | chainFlow | tangentConditions | tangentCrossing | rolleHypothesis | mvtSecant | d11DerivativeSign | d11SingleSlope | d11LocalExtrema | d11FlatPoint | d11EvenRoot | d11SeparatedExtrema | int13Family | int15aAbsK | int17FxMin
  void _drawCalcCurve(Canvas canvas, Size size, Paint paint) {
    const minX = -3.2, maxX = 3.2, minY = -2.4, maxY = 3.6;
    final rangeX = maxX - minX;
    final rangeY = maxY - minY;
    final mode = extras.labels.isNotEmpty ? extras.labels[0] : 'tangent';
    final caption = extras.labels.length > 1 ? extras.labels[1] : '';
    if (mode == 'powerArea') {
      _drawPowerAreaDiagram(canvas, size);
      return;
    }
    if (mode == 'productArea') {
      _drawProductAreaDiagram(canvas, size);
      return;
    }
    if (mode == 'chainFlow') {
      _drawChainFlowDiagram(canvas, size);
      return;
    }
    if (mode == 'signedLine') {
      _drawSignedLineArea(canvas, size, extras);
      return;
    }
    if (mode == 's1s2') {
      _drawS1S2Area(canvas, size);
      return;
    }
    if (mode == 'polyArea') {
      _drawPolyArea(canvas, size, extras);
      return;
    }
    if (mode == 'twoPolyArea') {
      _drawTwoPolyArea(canvas, size, extras);
      return;
    }
    if (mode == 'twoPolyN') {
      _drawTwoPolyN(canvas, size, extras);
      return;
    }
    if (mode == 'int13Family') {
      _drawInt13Family(canvas, size);
      return;
    }
    if (mode == 'int15aAbsK') {
      _drawInt15aAbsK(canvas, size);
      return;
    }
    if (mode == 'int17FxMin') {
      _drawInt17FxMin(canvas, size);
      return;
    }

    final padL = 28.0, padR = 14.0, padT = 16.0, padB = 22.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / rangeX * plot;
      final sy = oy + plot - (y - minY) / rangeY * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(ox, oy, plot, plot));
    canvas.drawRect(
      Rect.fromLTWH(ox, oy, plot, plot),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -3; i <= 3; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    void drawFn(
      double Function(double) f,
      Color color, {
      double x0 = minX,
      double x1 = maxX,
      double width = 2.2,
    }) {
      final p = Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final pts = <Offset>[];
      const steps = 120;
      for (var i = 0; i <= steps; i++) {
        final x = x0 + (x1 - x0) * (i / steps);
        final y = f(x);
        if (y < minY - 0.4 || y > maxY + 0.4) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], p);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], p);
      }
    }

    void shade(
      double Function(double) f, {
      required double a,
      required double b,
      required Color color,
      bool absBelow = false,
    }) {
      final path = Path();
      var started = false;
      const steps = 50;
      for (var i = 0; i <= steps; i++) {
        final x = a + (b - a) * (i / steps);
        var y = f(x);
        if (absBelow && y < 0) y = 0;
        final s = toScreen(x, y.clamp(minY, maxY));
        if (!started) {
          path.moveTo(s.dx, toScreen(x, 0).dy);
          path.lineTo(s.dx, s.dy);
          started = true;
        } else {
          path.lineTo(s.dx, s.dy);
        }
      }
      path.lineTo(toScreen(b, 0).dx, toScreen(b, 0).dy);
      path.close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.28));
    }

    void dot(double x, double y, Color color, {bool open = false}) {
      final c = toScreen(x, y);
      canvas.drawCircle(
        c,
        5,
        Paint()
          ..color = color
          ..style = open ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = 2,
      );
    }

    void label(String t, Offset p, Color color) {
      _text(canvas, t, p, color, fontSize: 11);
    }

    switch (mode) {
      case 'F_graph_value':
        // F(x)=x²/2. x=0, 2에서 F(2)−F(0)=2가 되도록
        // 그래프와 표시점을 같은 식으로 그린다.
        drawFn((x) => 0.5 * x * x, const Color(0xFF80D8FF));
        canvas.drawLine(
          toScreen(0, 0),
          toScreen(0, 0.12),
          Paint()
            ..color = const Color(0xFFFFF59D)
            ..strokeWidth = 2,
        );
        canvas.drawLine(
          toScreen(2, 0),
          toScreen(2, 2),
          Paint()
            ..color = const Color(0xFFFFF59D)
            ..strokeWidth = 1.4,
        );
        dot(0, 0, const Color(0xFFFFF59D));
        dot(2, 2, const Color(0xFFFFF59D));
        label('F(x)=x²/2', toScreen(-2.9, 2.8), const Color(0xFF80D8FF));
        label('F(0)=0', toScreen(-0.2, -0.45), const Color(0xFFFFF59D));
        label('F(2)=2', toScreen(1.55, 2.35), const Color(0xFFFFF59D));
        break;
      case 'F_graph_monotonic':
        // 같은 F 그래프에서 왼쪽은 감소, 오른쪽은 증가한다.
        drawFn((x) => 0.5 * x * x, const Color(0xFFFF8A80), x0: minX, x1: 0);
        drawFn((x) => 0.5 * x * x, const Color(0xFFB9F6CA), x0: 0, x1: maxX);
        dot(0, 0, const Color(0xFFFFF59D));
        label('F(x)=x²/2', toScreen(-2.9, 2.8), const Color(0xFF80D8FF));
        label('감소', toScreen(-2.45, 1.9), const Color(0xFFFF8A80));
        label('증가', toScreen(1.65, 1.9), const Color(0xFFB9F6CA));
        label('F′(x)=x', toScreen(1.75, 2.9), const Color(0xFFFFF59D));
        break;
      case 'fprime_graph_sign':
        // f′(x)=x−1. x=1에서 부호가 바뀌므로 f는 감소 후 증가한다.
        drawFn((x) => x - 1, const Color(0xFFFFAB40));
        canvas.drawLine(
          toScreen(1, 0),
          toScreen(1, 0.12),
          Paint()
            ..color = const Color(0xFFFFF59D)
            ..strokeWidth = 2,
        );
        dot(1, 0, const Color(0xFFFFF59D));
        label('f′(x)=x−1', toScreen(-2.9, 2.8), const Color(0xFFFFAB40));
        label('f′<0', toScreen(-2.5, -1.45), const Color(0xFFFF8A80));
        label('f′>0', toScreen(1.55, 1.25), const Color(0xFFB9F6CA));
        label('x=1', toScreen(1.05, -0.35), const Color(0xFFFFF59D));
        break;
      case 'fprime_graph_area':
        // f′(x)=x, 0≤x≤2. 삼각형 넓이 ∫₀²x dx=2.
        shade((x) => x, a: 0, b: 2, color: const Color(0xFF80D8FF));
        drawFn((x) => x, const Color(0xFF80D8FF), x0: 0, x1: 2);
        dot(0, 0, const Color(0xFFFFF59D));
        dot(2, 2, const Color(0xFFFFF59D));
        label('f′(x)=x', toScreen(0.35, 2.8), const Color(0xFF80D8FF));
        label('∫₀² f′(x)dx=2', toScreen(0.35, 1.25), const Color(0xFFFFF59D));
        break;
      case 'antiderivative':
        // F(x)=x², F(x)+1, F(x)−1은 서로 상수만큼 이동한 원시함수이고
        // 모두 같은 도함수 F′(x)=2x를 가진다.
        drawFn((x) => x * x, const Color(0xFF80D8FF));
        drawFn((x) => x * x + 1, const Color(0xFFFFF59D));
        drawFn((x) => x * x - 1, const Color(0xFFB9F6CA));
        canvas.drawLine(
          toScreen(1, 0),
          toScreen(1, 2),
          Paint()
            ..color = Colors.white54
            ..strokeWidth = 1.2,
        );
        dot(1, 0, const Color(0xFFB9F6CA));
        dot(1, 1, const Color(0xFF80D8FF));
        dot(1, 2, const Color(0xFFFFF59D));
        label('F(x)=x²', toScreen(-2.9, 2.6), const Color(0xFF80D8FF));
        label('F(x)+1', toScreen(-2.9, 1.9), const Color(0xFFFFF59D));
        label('F(x)−1', toScreen(-2.9, 0.45), const Color(0xFFB9F6CA));
        label('C', toScreen(1.08, 1.45), Colors.white70);
        label('F′(x)=2x', toScreen(1.3, 3.0), const Color(0xFFFFAB40));
      case 'motion':
        // s(t)=t³−3t의 속도 v(t)=3t²−3. t=−1, 1에서 멈추고,
        // 가운데 구간에서는 음의 방향, 바깥 구간에서는 양의 방향으로 움직인다.
        const velocityScale = 0.22;
        drawFn(
          (t) => velocityScale * (3 * t * t - 3),
          const Color(0xFF80D8FF),
          x0: -2.6,
          x1: 2.6,
        );
        dot(-1, 0, const Color(0xFFFFF59D));
        dot(1, 0, const Color(0xFFFFF59D));
        label('v(t)=3t²−3', toScreen(-2.9, 2.9), const Color(0xFF80D8FF));
        label('v=0', toScreen(-1.32, 0.38), const Color(0xFFFFF59D));
        label('v<0', toScreen(-0.55, -0.72), const Color(0xFFFF8A80));
        label('v>0', toScreen(-2.8, 1.1), const Color(0xFFB9F6CA));
        label('v>0', toScreen(1.55, 1.1), const Color(0xFFB9F6CA));
      case 'secant':
        drawFn((x) => x * x, const Color(0xFF80D8FF));
        // 할선 (1,1) — (2,4)
        canvas.drawLine(
          toScreen(0.2, -0.6),
          toScreen(2.4, 6.2),
          Paint()
            ..color = const Color(0xFFFFAB40)
            ..strokeWidth = 1.8,
        );
        // 접선 y=2x-1
        canvas.drawLine(
          toScreen(-0.2, -1.4),
          toScreen(2.2, 3.4),
          Paint()
            ..color = const Color(0xFFFFF59D)
            ..strokeWidth = 2.0,
        );
        dot(1, 1, const Color(0xFFFFF59D));
        dot(2, 4, const Color(0xFFFFAB40));
        label('접선 m=2', toScreen(1.5, 2.6), const Color(0xFFFFF59D));
        label('할선', toScreen(2.1, 3.4), const Color(0xFFFFAB40));
      case 'area':
        shade((x) => x * x, a: 0, b: 2, color: const Color(0xFF80D8FF));
        drawFn((x) => x * x, const Color(0xFF80D8FF));
        canvas.drawLine(
          toScreen(2, 0),
          toScreen(2, 4),
          Paint()
            ..color = Colors.pinkAccent.withValues(alpha: 0.7)
            ..strokeWidth = 1.2,
        );
        dot(2, 4, const Color(0xFFFFF59D));
        label('S=8/3', toScreen(0.7, 1.4), const Color(0xFFFFF59D));
        label('(2,4)', toScreen(2.05, 3.4), const Color(0xFFFFF59D));
      case 'below':
        shade((x) => x - 1, a: 0, b: 1, color: const Color(0xFFFF8A80));
        shade((x) => x - 1, a: 1, b: 2, color: const Color(0xFF80D8FF));
        drawFn((x) => x - 1, const Color(0xFFB9F6CA));
        dot(0, -1, const Color(0xFFFF8A80));
        dot(1, 0, const Color(0xFFFFF59D));
        dot(2, 1, const Color(0xFF80D8FF));
        label('아래 1/2', toScreen(-0.1, -1.6), const Color(0xFFFF8A80));
        label('위 1/2', toScreen(1.4, 1.3), const Color(0xFF80D8FF));
        label('∫=0, S=1', toScreen(-2.9, 2.8), const Color(0xFFFFF59D));
      case 'even':
        drawFn((x) => 0.45 * x * x, const Color(0xFF80D8FF));
        canvas.drawLine(
          toScreen(-1.6, 0),
          toScreen(-1.6, 0.45 * 1.6 * 1.6),
          Paint()
            ..color = const Color(0xFFFFF59D)
            ..strokeWidth = 1.3,
        );
        canvas.drawLine(
          toScreen(1.6, 0),
          toScreen(1.6, 0.45 * 1.6 * 1.6),
          Paint()
            ..color = const Color(0xFFFFF59D)
            ..strokeWidth = 1.3,
        );
        dot(-1.6, 0.45 * 1.6 * 1.6, const Color(0xFFFFF59D));
        dot(1.6, 0.45 * 1.6 * 1.6, const Color(0xFFFFF59D));
        label('f(−a)=f(a)', toScreen(-2.9, 2.9), const Color(0xFFFFF59D));
        label('y축 대칭', toScreen(1.1, 2.2), const Color(0xFF80D8FF));
      case 'odd':
        drawFn((x) => 0.22 * x * x * x, const Color(0xFFB9F6CA));
        dot(-1.8, 0.22 * -1.8 * 1.8 * 1.8, const Color(0xFFFF8A80));
        dot(1.8, 0.22 * 1.8 * 1.8 * 1.8, const Color(0xFF80D8FF));
        label('f(−a)=−f(a)', toScreen(-2.9, 2.9), const Color(0xFFFFF59D));
        label('원점 대칭', toScreen(1.0, 2.4), const Color(0xFFB9F6CA));
      case 'ivt':
        drawFn(
          (x) => 0.55 * (x - 1) * (x - 1) - 1.1,
          const Color(0xFF80D8FF),
          x0: 0.2,
          x1: 3.1,
        );
        dot(1, -1.1, const Color(0xFFFF8A80));
        dot(3, 0.55 * 4 - 1.1, const Color(0xFF80D8FF));
        dot(1 + math.sqrt(1.1 / 0.55), 0, const Color(0xFFFFF59D));
        canvas.drawLine(
          toScreen(0.2, 0),
          toScreen(3.1, 0),
          Paint()
            ..color = Colors.pinkAccent.withValues(alpha: 0.45)
            ..strokeWidth = 1.2,
        );
        label('f(1)=−1', toScreen(0.15, -1.7), const Color(0xFFFF8A80));
        label('f(3)=3', toScreen(2.15, 1.8), const Color(0xFF80D8FF));
        label('c : f(c)=0', toScreen(1.5, 0.45), const Color(0xFFFFF59D));
      case 'rolle':
        drawFn(
          (x) => -0.7 * x * (x - 2),
          const Color(0xFF80D8FF),
          x0: -0.3,
          x1: 2.4,
        );
        canvas.drawLine(
          toScreen(0, 0.7),
          toScreen(2, 0.7),
          Paint()
            ..color = const Color(0xFFFFF59D)
            ..strokeWidth = 1.8,
        );
        dot(0, 0, const Color(0xFFFFAB40));
        dot(2, 0, const Color(0xFFFFAB40));
        dot(1, 0.7, const Color(0xFFFFF59D));
        label('f(0)=f(2)', toScreen(-0.2, -0.7), const Color(0xFFFFAB40));
        label("f'(c)=0", toScreen(1.15, 1.15), const Color(0xFFFFF59D));
      case 'squeeze':
        drawFn((x) => x.abs() * 0.85, const Color(0xFFFFAB40));
        drawFn((x) => -x.abs() * 0.85, const Color(0xFFFFAB40));
        drawFn(
          (x) {
            if (x.abs() < 0.08) return 0;
            return 0.85 * x.abs() * math.sin(8 / x);
          },
          const Color(0xFF80D8FF),
          width: 1.6,
        );
        label('±|x|', toScreen(1.7, 1.7), const Color(0xFFFFAB40));
        label('가운데 → 0', toScreen(-2.9, 2.8), const Color(0xFF80D8FF));
      case 'sinc':
        drawFn((x) {
          if (x.abs() < 0.08) return 1;
          return math.sin(x * 1.4) / (x * 1.4);
        }, const Color(0xFF80D8FF));
        canvas.drawLine(
          toScreen(minX, 1),
          toScreen(maxX, 1),
          Paint()
            ..color = const Color(0xFFFFF59D).withValues(alpha: 0.7)
            ..strokeWidth = 1.2,
        );
        dot(0, 1, const Color(0xFFFFF59D));
        label('lim=1', toScreen(0.2, 1.45), const Color(0xFFFFF59D));
      case 'twocurves':
        shade((x) => x, a: 0, b: 1, color: const Color(0xFFFFF59D));
        // subtract lower? just shade between: draw lower shade of x² is harder;
        // over-shade then redraw x²
        drawFn((x) => x, const Color(0xFFB9F6CA), x0: -0.4, x1: 2.4);
        drawFn((x) => x * x, const Color(0xFF80D8FF), x0: -1.6, x1: 1.8);
        dot(0, 0, const Color(0xFFFFF59D));
        dot(1, 1, const Color(0xFFFFF59D));
        label('S=1/6', toScreen(0.15, 0.55), const Color(0xFFFFF59D));
        label('y=x', toScreen(2.0, 1.7), const Color(0xFFB9F6CA));
        label('y=x²', toScreen(1.4, 2.6), const Color(0xFF80D8FF));
      case 'tangentConditions':
        drawFn((x) => x * x + 2, const Color(0xFF80D8FF), x0: -1.4, x1: 1.8);
        drawFn((x) => 2 * x + 1, const Color(0xFFFFF59D), x0: -0.5, x1: 1.5);
        drawFn(
          (x) => 2 * x + 2,
          const Color(0xFFFF8A80),
          x0: -0.5,
          x1: 1.2,
          width: 1.4,
        );
        drawFn(
          (x) => x + 2,
          const Color(0xFFB9F6CA),
          x0: -0.5,
          x1: 1.6,
          width: 1.4,
        );
        dot(1, 3, const Color(0xFFFFF59D));
        label('y=x²+2', toScreen(-1.35, 3.0), const Color(0xFF80D8FF));
        label('접선 y=2x+1', toScreen(-0.35, 0.65), const Color(0xFFFFF59D));
        label('기울기만 같음', toScreen(-0.35, 1.7), const Color(0xFFFF8A80));
        label('접점만 지남', toScreen(0.95, 2.0), const Color(0xFFB9F6CA));
      case 'tangentCrossing':
        drawFn(
          (x) => 0.32 * x * x * x,
          const Color(0xFF80D8FF),
          x0: -2.2,
          x1: 2.2,
        );
        drawFn((x) => 0, const Color(0xFFFFF59D), x0: -2.4, x1: 2.4);
        dot(0, 0, const Color(0xFFFFF59D));
        drawFn(
          (x) => 0.14 * x * x * x - 0.15,
          const Color(0xFFB9F6CA),
          x0: -2.8,
          x1: 2.8,
          width: 1.6,
        );
        drawFn(
          (x) => 0.42 * x - 0.29,
          const Color(0xFFFFAB40),
          x0: -2.8,
          x1: 2.8,
          width: 1.6,
        );
        dot(1, -0.01, const Color(0xFFFFAB40));
        dot(-2, -1.27, const Color(0xFFFFAB40));
        label('접점에서 가로지름', toScreen(-2.9, 2.8), const Color(0xFFFFF59D));
        label('다른 점에서 다시 만남', toScreen(-2.9, 2.3), const Color(0xFFFFAB40));
      case 'rolleHypothesis':
        drawFn(
          (x) => 0.45 * x * x - 1.0,
          const Color(0xFF80D8FF),
          x0: -2.0,
          x1: 2.0,
        );
        drawFn((x) => -1.0, const Color(0xFFFFF59D), x0: -0.9, x1: 0.9);
        dot(-2, 0.8, const Color(0xFFB9F6CA));
        dot(2, 0.8, const Color(0xFFB9F6CA));
        dot(0, -1.0, const Color(0xFFFFF59D));
        label('f(a)=f(b)', toScreen(-2.9, 2.9), const Color(0xFFB9F6CA));
        label("f'(c)=0", toScreen(0.25, -1.55), const Color(0xFFFFF59D));
      case 'mvtSecant':
        drawFn(
          (x) => 0.22 * x * x + 0.35 * x - 0.7,
          const Color(0xFF80D8FF),
          x0: -2.2,
          x1: 2.2,
        );
        drawFn(
          (x) => 0.35 * x + 0.18,
          const Color(0xFFB9F6CA),
          x0: -2.0,
          x1: 2.0,
          width: 1.5,
        );
        drawFn(
          (x) => 0.35 * x - 0.7,
          const Color(0xFFFFF59D),
          x0: -1.2,
          x1: 1.4,
          width: 1.8,
        );
        dot(-2, -0.52, const Color(0xFFB9F6CA));
        dot(2, 0.88, const Color(0xFFB9F6CA));
        dot(0, -0.7, const Color(0xFFFFF59D));
        label('끝점 할선', toScreen(-2.9, 2.9), const Color(0xFFB9F6CA));
        label('평행한 접선', toScreen(-2.9, 2.4), const Color(0xFFFFF59D));
      case 'd11DerivativeSign':
        drawFn((x) => x * x - 1, const Color(0xFF80D8FF), x0: -2.2, x1: 2.2);
        dot(-1, 0, const Color(0xFFFFF59D));
        dot(1, 0, const Color(0xFFFFF59D));
        label('f′<0', toScreen(-0.45, -1.45), const Color(0xFFFF8A80));
        label('f′>0', toScreen(1.35, 0.8), const Color(0xFFB9F6CA));
      case 'd11SingleSlope':
        drawFn((x) => x * x - 0.7, const Color(0xFF80D8FF), x0: -2.0, x1: 2.0);
        drawFn((x) => 2 * x - 1.7, const Color(0xFFFFF59D), x0: 0.1, x1: 1.7);
        dot(1, 0.3, const Color(0xFFFFF59D));
        label('한 점의 양수 기울기', toScreen(-2.8, 2.8), const Color(0xFFFFF59D));
      case 'd11LocalExtrema':
        drawFn(
          (x) => 0.35 * x * x * x - 1.05 * x,
          const Color(0xFF80D8FF),
          x0: -2.2,
          x1: 2.2,
        );
        dot(-1, 0.7, const Color(0xFFFFF59D));
        dot(1, -0.7, const Color(0xFFB9F6CA));
        label('극대점', toScreen(-1.8, 1.2), const Color(0xFFFFF59D));
        label('극소점', toScreen(1.1, -1.2), const Color(0xFFB9F6CA));
      case 'd11FlatPoint':
        drawFn(
          (x) => 0.3 * x * x * x,
          const Color(0xFF80D8FF),
          x0: -2.2,
          x1: 2.2,
        );
        drawFn((x) => 0, const Color(0xFFFFF59D), x0: -1.0, x1: 1.0);
        dot(0, 0, const Color(0xFFFFF59D));
        label('수평 접선 · 극값 아님', toScreen(-2.8, 2.8), const Color(0xFFFFF59D));
      case 'd11EvenRoot':
        drawFn((x) => x * x, const Color(0xFF80D8FF), x0: -2.0, x1: 2.0);
        dot(0, 0, const Color(0xFFFFF59D));
        label('f′(x)=(x−a)²', toScreen(-2.8, 2.8), const Color(0xFF80D8FF));
        label('양옆에서 같은 부호', toScreen(-2.8, 2.3), const Color(0xFFFFF59D));
      case 'd11SeparatedExtrema':
        drawFn(
          (x) => 0.08 * x * x * x * x - 0.55 * x * x + 0.25 * x,
          const Color(0xFF80D8FF),
          x0: -2.6,
          x1: 2.6,
        );
        dot(-1.7, -0.95, const Color(0xFFB9F6CA));
        dot(1.55, -0.5, const Color(0xFFFFF59D));
        label('국소 비교', toScreen(-2.8, 2.8), const Color(0xFFFFF59D));
      case 'd12QuadraticCoeff':
        drawFn((x) => 0.42 * x * x, const Color(0xFF80D8FF), x0: -2.4, x1: 2.4);
        drawFn(
          (x) => 0.42 * (x + 1.2) * (x + 1.2) - 1.0,
          const Color(0xFFFFAB40),
          x0: -3.0,
          x1: 1.2,
        );
        drawFn(
          (x) => 0.42 * (x + 1.2) * (x + 1.2) + 0.2,
          const Color(0xFFB9F6CA),
          x0: -3.0,
          x1: 1.2,
        );
        label('y=x²', toScreen(1.4, 1.4), const Color(0xFF80D8FF));
        label('+bx: 좌우', toScreen(-2.9, 2.8), const Color(0xFFFFAB40));
        label('+c: 위아래', toScreen(-2.9, 2.3), const Color(0xFFB9F6CA));
      case 'd12LeadingCoeff':
        drawFn(
          (x) => 0.22 * x * x * x,
          const Color(0xFF80D8FF),
          x0: -2.4,
          x1: 2.4,
        );
        drawFn(
          (x) => -0.22 * x * x * x,
          const Color(0xFFFF8A80),
          x0: -2.4,
          x1: 2.4,
        );
        dot(0, 0, const Color(0xFFFFF59D));
        label('a>0', toScreen(1.5, 2.2), const Color(0xFF80D8FF));
        label('a<0', toScreen(-2.7, 2.2), const Color(0xFFFF8A80));
      case 'd12VerticalShift':
        drawFn(
          (x) => 0.22 * x * x * x - 0.75 * x,
          const Color(0xFF80D8FF),
          x0: -2.5,
          x1: 2.5,
        );
        drawFn(
          (x) => 0.22 * x * x * x - 0.75 * x + 1.1,
          const Color(0xFFFFAB40),
          x0: -2.5,
          x1: 2.5,
        );
        label('f(x)', toScreen(1.65, 0.2), const Color(0xFF80D8FF));
        label('f(x)+d', toScreen(1.3, 1.7), const Color(0xFFFFAB40));
      case 'd12LinearCoeff':
        drawFn(
          (x) => 0.18 * x * x * x - 0.72 * x,
          const Color(0xFF80D8FF),
          x0: -2.6,
          x1: 2.6,
        );
        drawFn(
          (x) => 0.18 * x * x * x,
          const Color(0xFFFFF59D),
          x0: -2.6,
          x1: 2.6,
        );
        drawFn(
          (x) => 0.18 * x * x * x + 0.55 * x,
          const Color(0xFFB9F6CA),
          x0: -2.6,
          x1: 2.6,
        );
        label('c<0: 극값 2개', toScreen(-2.9, 2.9), const Color(0xFF80D8FF));
        label('c=0: 수평 통과', toScreen(-2.9, 2.4), const Color(0xFFFFF59D));
        label('c>0: 단조', toScreen(-2.9, 1.9), const Color(0xFFB9F6CA));
      case 'd12QuadraticTerm':
        drawFn(
          (x) => 0.16 * x * x * x,
          const Color(0xFF80D8FF),
          x0: -2.6,
          x1: 2.6,
        );
        drawFn(
          (x) => 0.16 * (x * x * x - 3 * x * x),
          const Color(0xFFFFAB40),
          x0: -1.6,
          x1: 3.1,
        );
        dot(0, 0, const Color(0xFF80D8FF));
        dot(1, -0.32, const Color(0xFFFFAB40));
        label('b=0: x=0', toScreen(-2.9, 2.8), const Color(0xFF80D8FF));
        label('b≠0: 변곡점 이동', toScreen(-2.9, 2.3), const Color(0xFFFFAB40));
      case 'd12DiscriminantShapes':
        drawFn(
          (x) => 0.16 * x * x * x - 0.7 * x,
          const Color(0xFF80D8FF),
          x0: -2.6,
          x1: 2.6,
        );
        drawFn(
          (x) => 0.16 * x * x * x + 0.65,
          const Color(0xFFFFF59D),
          x0: -2.6,
          x1: 2.6,
        );
        drawFn(
          (x) => 0.16 * x * x * x + 0.55 * x - 0.65,
          const Color(0xFFB9F6CA),
          x0: -2.6,
          x1: 2.6,
        );
        label('D>0', toScreen(-2.9, 2.9), const Color(0xFF80D8FF));
        label('D=0', toScreen(-2.9, 2.4), const Color(0xFFFFF59D));
        label('D<0', toScreen(-2.9, 1.9), const Color(0xFFB9F6CA));
      case 'd12ExtremaSymmetry':
        drawFn(
          (x) => 0.22 * (x - 2) * (x - 2) * (x - 2) - 0.66 * (x - 2) + 0.8,
          const Color(0xFF80D8FF),
          x0: -0.2,
          x1: 4.2,
        );
        dot(1, 1.24, const Color(0xFFFFF59D));
        dot(2, 0.8, const Color(0xFFFFAB40));
        dot(3, 0.36, const Color(0xFFB9F6CA));
        label('극대', toScreen(0.45, 1.65), const Color(0xFFFFF59D));
        label('변곡점', toScreen(1.55, 1.25), const Color(0xFFFFAB40));
        label('극소', toScreen(3.05, 0.0), const Color(0xFFB9F6CA));
      case 'd12DerivativeGraph':
        drawFn(
          (x) => 0.5 * (x + 1) * (x - 1),
          const Color(0xFF80D8FF),
          x0: -2.5,
          x1: 2.5,
        );
        dot(-1, 0, const Color(0xFFFFF59D));
        dot(1, 0, const Color(0xFFFFF59D));
        label('f′>0', toScreen(-2.5, 1.3), const Color(0xFFB9F6CA));
        label('f′<0', toScreen(-0.5, -0.9), const Color(0xFFFF8A80));
        label('f′>0', toScreen(1.35, 1.3), const Color(0xFFB9F6CA));
      case 'd12CoeffSignsPositive':
        drawFn(
          (x) => 0.18 * x * x * x - 0.35 * x * x - 0.45 * x + 0.75,
          const Color(0xFF80D8FF),
          x0: -2.5,
          x1: 2.8,
        );
        dot(0, 0.75, const Color(0xFFFFF59D));
        label('a>0', toScreen(1.8, 2.8), const Color(0xFF80D8FF));
        label('d>0', toScreen(0.15, 1.1), const Color(0xFFFFF59D));
        label('c<0', toScreen(-0.85, 1.25), const Color(0xFFFF8A80));
      case 'd12CoeffSignsNegative':
        drawFn(
          (x) => -0.18 * x * x * x + 0.35 * x * x + 0.45 * x - 0.75,
          const Color(0xFFFF8A80),
          x0: -2.5,
          x1: 2.8,
        );
        dot(0, -0.75, const Color(0xFFFFF59D));
        label('a<0', toScreen(-2.7, 2.8), const Color(0xFFFF8A80));
        label('d<0', toScreen(0.15, -1.2), const Color(0xFFFFF59D));
        label('c>0', toScreen(-1.0, -1.4), const Color(0xFFB9F6CA));
      case 'd13LeadingCoeff':
        drawFn(
          (x) => 0.08 * x * x * x * x,
          const Color(0xFF80D8FF),
          x0: -2.5,
          x1: 2.5,
        );
        drawFn(
          (x) => -0.08 * x * x * x * x,
          const Color(0xFFFF8A80),
          x0: -2.5,
          x1: 2.5,
        );
        dot(0, 0, const Color(0xFFFFF59D));
        label('a>0: 양 끝 위', toScreen(-2.9, 2.9), const Color(0xFF80D8FF));
        label('a<0: 양 끝 아래', toScreen(-2.9, 2.4), const Color(0xFFFF8A80));
      case 'd13VerticalShift':
        drawFn(
          (x) => 0.09 * x * x * x * x - 0.72 * x * x,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn(
          (x) => 0.09 * x * x * x * x - 0.72 * x * x + 1.2,
          const Color(0xFFFFAB40),
          x0: -2.8,
          x1: 2.8,
        );
        label('f(x)', toScreen(2.15, -0.9), const Color(0xFF80D8FF));
        label('f(x)+e', toScreen(2.05, 0.55), const Color(0xFFFFAB40));
      case 'd13QuadraticTerm':
        drawFn(
          (x) => 0.08 * x * x * x * x - 0.68 * x * x,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn(
          (x) => 0.08 * x * x * x * x + 0.5 * x * x,
          const Color(0xFFB9F6CA),
          x0: -2.35,
          x1: 2.35,
        );
        label('c<0: W', toScreen(-2.9, 2.9), const Color(0xFF80D8FF));
        label('c>0: 극소 1개', toScreen(-2.9, 2.4), const Color(0xFFB9F6CA));
      case 'd13EvenSymmetry':
        drawFn(
          (x) => 0.08 * x * x * x * x - 0.68 * x * x + 0.7,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        dot(-2.06, -2.18, const Color(0xFFFFF59D));
        dot(0, 0.7, const Color(0xFFFFAB40));
        dot(2.06, -2.18, const Color(0xFFFFF59D));
        label('같은 극솟값', toScreen(-2.9, -2.5), const Color(0xFFFFF59D));
        label('y축 대칭', toScreen(0.2, 2.7), const Color(0xFFFFAB40));
      case 'd13LinearTilt':
        drawFn(
          (x) => 0.08 * x * x * x * x - 0.68 * x * x,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn(
          (x) => 0.08 * x * x * x * x - 0.68 * x * x + 0.32 * x,
          const Color(0xFFFFAB40),
          x0: -2.8,
          x1: 2.8,
        );
        label('d=0: 대칭', toScreen(-2.9, 2.9), const Color(0xFF80D8FF));
        label('d≠0: 기울어짐', toScreen(-2.9, 2.4), const Color(0xFFFFAB40));
      case 'd13CubicTerm':
        drawFn(
          (x) => 0.025 * x * x * x * x - 0.13 * x * x * x,
          const Color(0xFF80D8FF),
          x0: -2.0,
          x1: 4.0,
        );
        dot(0, 0, const Color(0xFFFFF59D));
        dot(3.9, -2.9, const Color(0xFFB9F6CA));
        label('x=0: 평평한 통과', toScreen(-2.9, 1.4), const Color(0xFFFFF59D));
        label('중근: 극값 아님', toScreen(-2.9, 0.9), const Color(0xFFFF8A80));
      case 'd13ExtremaCases':
        drawFn(
          (x) => 0.08 * x * x * x * x - 0.68 * x * x,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn(
          (x) => 0.08 * x * x * x * x + 0.45 * x * x + 0.8,
          const Color(0xFFB9F6CA),
          x0: -2.4,
          x1: 2.4,
        );
        label('극값 3개', toScreen(-2.9, 2.9), const Color(0xFF80D8FF));
        label('극값 1개', toScreen(-2.9, 2.4), const Color(0xFFB9F6CA));
      case 'd13DerivativeW':
        drawFn(
          (x) => 0.16 * x * (x - 2) * (x + 2),
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        dot(-2, 0, const Color(0xFFFFF59D));
        dot(0, 0, const Color(0xFFFFF59D));
        dot(2, 0, const Color(0xFFFFF59D));
        label('− + − +', toScreen(-2.8, 2.8), const Color(0xFFB9F6CA));
      case 'd13DerivativeM':
        drawFn(
          (x) => -0.16 * x * (x - 2) * (x + 2),
          const Color(0xFFFF8A80),
          x0: -2.8,
          x1: 2.8,
        );
        dot(-2, 0, const Color(0xFFFFF59D));
        dot(0, 0, const Color(0xFFFFF59D));
        dot(2, 0, const Color(0xFFFFF59D));
        label('+ − + −', toScreen(-2.8, 2.8), const Color(0xFFFFF59D));
      case 'd13DerivativeTouch':
        drawFn(
          (x) => 0.08 * x * x * (x - 3),
          const Color(0xFF80D8FF),
          x0: -2.2,
          x1: 3.8,
        );
        dot(0, 0, const Color(0xFFFFF59D));
        dot(3, 0, const Color(0xFFB9F6CA));
        label('중근: 닿음', toScreen(-1.4, 0.8), const Color(0xFFFFF59D));
        label('단순근: 가로지름', toScreen(1.0, -1.0), const Color(0xFFB9F6CA));
      case 'd13CoeffSignsSymmetric':
        drawFn(
          (x) => 0.08 * x * x * x * x - 0.68 * x * x + 0.8,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        dot(0, 0.8, const Color(0xFFFFF59D));
        label('a>0, c<0', toScreen(-2.9, 2.9), const Color(0xFF80D8FF));
        label('b=d=0', toScreen(-2.9, 2.4), const Color(0xFFFFF59D));
        label('e>0', toScreen(0.2, 1.15), const Color(0xFFFFAB40));
      case 'd13CoeffSignsTilted':
        drawFn(
          (x) => 0.08 * x * x * x * x - 0.58 * x * x - 0.35 * x + 0.8,
          const Color(0xFFFFAB40),
          x0: -2.8,
          x1: 2.8,
        );
        dot(0, 0.8, const Color(0xFFFFF59D));
        label('a>0', toScreen(-2.9, 2.9), const Color(0xFF80D8FF));
        label('d<0', toScreen(-1.1, 1.45), const Color(0xFFFF8A80));
        label('e>0', toScreen(0.2, 1.15), const Color(0xFFFFF59D));
      case 'd14IntersectionMeaning':
        drawFn(
          (x) => 0.16 * x * x * x - 0.64 * x,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn((x) => 0, const Color(0xFFFFF59D), x0: -2.8, x1: 2.8);
        dot(-2, 0, const Color(0xFFB9F6CA));
        dot(0, 0, const Color(0xFFFFF59D));
        dot(2, 0, const Color(0xFFB9F6CA));
        label('교점의 x값 = 실근', toScreen(-2.9, 2.8), const Color(0xFFFFF59D));
      case 'd14CubicLevels':
        drawFn(
          (x) => -0.18 * x * x * x + 0.54 * x,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn((x) => 0.12, const Color(0xFFFFF59D), x0: -2.8, x1: 2.8);
        label('m < k < M', toScreen(-2.9, 2.8), const Color(0xFFFFF59D));
        label('교점 3개', toScreen(1.35, 0.55), const Color(0xFFB9F6CA));
      case 'd14RestrictedRoots':
        drawFn(
          (x) => 0.09 * (x + 1) * (x - 2) * (x - 2),
          const Color(0xFF80D8FF),
          x0: -1,
          x1: 3,
        );
        dot(-1, 0, const Color(0xFFFF8A80), open: true);
        dot(2, 0, const Color(0xFFFFF59D));
        label('−1은 열린 끝점', toScreen(-2.9, 2.8), const Color(0xFFFF8A80));
        label('2는 포함된 접점', toScreen(0.5, 0.65), const Color(0xFFFFF59D));
      case 'd14DerivativeOnly':
        drawFn(
          (x) => 0.28 * (x - 2) * (x + 2),
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        dot(-2, 0, const Color(0xFFFFF59D));
        dot(2, 0, const Color(0xFFFFF59D));
        label('f′의 그래프', toScreen(-2.9, 2.8), const Color(0xFF80D8FF));
        label('f(0)이 더 필요', toScreen(0.25, 2.25), const Color(0xFFFFAB40));
      case 'd14MonotoneCubic':
        drawFn(
          (x) => -0.13 * (x + 0.5) * (x + 0.5) * (x + 0.5) + 0.35,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        dot(-0.5, 0.35, const Color(0xFFFFF59D));
        label('수평 통과', toScreen(-1.8, 0.85), const Color(0xFFFFF59D));
        label('전체에서 감소', toScreen(-2.9, 2.8), const Color(0xFFB9F6CA));
      case 'd14LineIntersections':
        drawFn(
          (x) => 0.12 * x * x * x - 0.24 * x + 0.4,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn(
          (x) => 0.24 * x + 0.4,
          const Color(0xFFFFF59D),
          x0: -2.8,
          x1: 2.8,
        );
        dot(-2, -0.08, const Color(0xFFB9F6CA));
        dot(0, 0.4, const Color(0xFFB9F6CA));
      case 'd15ClosedCandidates':
        drawFn(
          (x) => 0.18 * x * x * x - 0.72 * x + 0.3,
          const Color(0xFF80D8FF),
          x0: -2.7,
          x1: 2.7,
        );
        dot(-2.7, -0.85, const Color(0xFFFFAB40));
        dot(-1.15, 0.85, const Color(0xFFFFF59D));
        dot(1.15, -0.25, const Color(0xFFFFF59D));
        dot(2.7, 1.9, const Color(0xFFFFAB40));
        label('끝점 + 내부 후보', toScreen(-2.9, 2.8), const Color(0xFFFFF59D));
      case 'd15OpenInterval':
        drawFn(
          (x) => 0.36 * x * x + 0.2,
          const Color(0xFF80D8FF),
          x0: -2.3,
          x1: 2.3,
        );
        dot(-2.3, 2.1, const Color(0xFFFF8A80), open: true);
        dot(0, 0.2, const Color(0xFFFFF59D));
        dot(2.3, 2.1, const Color(0xFFFF8A80), open: true);
        label('최솟값은 달성', toScreen(-1.0, 0.75), const Color(0xFFFFF59D));
        label('끝점은 제외', toScreen(-2.9, 2.8), const Color(0xFFFF8A80));
      case 'd15RangeExistence':
        drawFn(
          (x) => -0.3 * x * x + 1.7,
          const Color(0xFF80D8FF),
          x0: -2.4,
          x1: 2.4,
        );
        drawFn((x) => 0.8, const Color(0xFFFFF59D), x0: -2.8, x1: 2.8);
        label('m ≤ k ≤ M', toScreen(-2.9, 2.8), const Color(0xFFFFF59D));
        label('f(x)=k의 해 존재', toScreen(0.55, 1.15), const Color(0xFFB9F6CA));
      case 'd15BoxOptimization':
        drawFn(
          (x) => 0.18 * (x + 2.4) * (2.4 - x) * (x + 1.2),
          const Color(0xFF80D8FF),
          x0: -1.2,
          x1: 2.4,
        );
        dot(0.8, 2.05, const Color(0xFFFFF59D));
        dot(-1.2, 0, const Color(0xFFFF8A80), open: true);
        dot(2.4, 0, const Color(0xFFFF8A80), open: true);
        label('허용 범위', toScreen(-2.9, 2.8), const Color(0xFF80D8FF));
        label('최대 부피', toScreen(0.9, 2.35), const Color(0xFFFFF59D));
      case 'd16MotionQuantities':
        drawFn(
          (x) => 0.35 * x * x - 0.8 * x - 0.2,
          const Color(0xFF80D8FF),
          x0: -2.6,
          x1: 2.6,
        );
        drawFn(
          (x) => 0.7 * x - 0.8,
          const Color(0xFFFFF59D),
          x0: -2.6,
          x1: 2.6,
        );
        label('s(t)', toScreen(1.8, 1.65), const Color(0xFF80D8FF));
        label('v(t)=s′(t)', toScreen(-2.8, 2.7), const Color(0xFFFFF59D));
      case 'd16DirectionChange':
        drawFn(
          (x) => 0.28 * (x + 1) * (x + 1) * (x - 1.5),
          const Color(0xFF80D8FF),
          x0: -2.5,
          x1: 2.5,
        );
        dot(-1, 0, const Color(0xFFFFF59D));
        dot(1.5, 0, const Color(0xFFFF8A80));
        label('정지·같은 방향', toScreen(-2.5, 1.3), const Color(0xFFFFF59D));
        label('방향 전환', toScreen(1.0, 0.65), const Color(0xFFFF8A80));
      case 'd16SpeedAcceleration':
        drawFn(
          (x) => 0.55 * x - 0.4,
          const Color(0xFF80D8FF),
          x0: -2.5,
          x1: 2.5,
        );
        label('v<0, a>0', toScreen(-2.8, 2.7), const Color(0xFFFFF59D));
        label('음의 방향·속력 감소', toScreen(-2.0, 1.25), const Color(0xFFB9F6CA));
      case 'd16DisplacementDistance':
        drawFn(
          (x) => -0.45 * x * x + 1.8,
          const Color(0xFF80D8FF),
          x0: -2,
          x1: 2,
        );
        dot(-2, 0, const Color(0xFFFFF59D));
        dot(0, 1.8, const Color(0xFFFFAB40));
        dot(2, 0, const Color(0xFFFFF59D));
        label('변위 0', toScreen(-2.8, 2.7), const Color(0xFFFFF59D));
        label('이동거리는 남아', toScreen(0.2, 2.1), const Color(0xFFB9F6CA));
      case 'd17ExternalPoint':
        drawFn(
          (x) => 0.35 * x * x - 0.4,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn(
          (x) => -0.98 * x - 1.086,
          const Color(0xFFFFF59D),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn(
          (x) => 0.98 * x - 1.086,
          const Color(0xFFFFAB40),
          x0: -2.8,
          x1: 2.8,
        );
        dot(0, -1.086, const Color(0xFFFF8A80));
        dot(-1.4, 0.286, const Color(0xFFFFF59D));
        dot(1.4, 0.286, const Color(0xFFFFAB40));
        label('통과점 P', toScreen(0.15, -1.45), const Color(0xFFFF8A80));
        label('접점은 곡선 위', toScreen(-2.8, 2.7), const Color(0xFFB9F6CA));
      case 'd17RootCheck':
        drawFn(
          (x) => 0.18 * x * x * x - 0.45 * x * x + 0.55 * x + 0.3,
          const Color(0xFF80D8FF),
          x0: -2.5,
          x1: 2.5,
        );
        drawFn(
          (x) => 0.55 * x + 0.3,
          const Color(0xFFFFF59D),
          x0: -2.5,
          x1: 2.5,
        );
        dot(0, 0.3, const Color(0xFFFF8A80));
        label('t=0 후보', toScreen(0.15, 0.05), const Color(0xFFFF8A80));
        label('나누기 전에 확인', toScreen(-2.8, 2.7), const Color(0xFFFFF59D));
      case 'd17CandidateVerify':
        drawFn(
          (x) => 0.15 * (x * x * x + x * x - x) + 0.2,
          const Color(0xFF80D8FF),
          x0: -3,
          x1: 2.4,
        );
        drawFn((x) => 0.6 * x - 0.1, const Color(0xFFFFF59D), x0: -3, x1: 2.4);
        dot(1, 0.5, const Color(0xFFFF8A80));
        dot(-3, -1.9, const Color(0xFFB9F6CA));
        label('접점', toScreen(1.1, 0.2), const Color(0xFFFF8A80));
        label('다른 교점', toScreen(-2.8, -2.15), const Color(0xFFB9F6CA));
        label('기울기도 비교', toScreen(-2.8, 2.7), const Color(0xFFFFF59D));
        dot(2, 0.88, const Color(0xFFB9F6CA));
        label('차이함수의 영점 3개', toScreen(-2.9, 2.8), const Color(0xFFFFF59D));
      case 'd18LineDedup':
        drawFn(
          (x) => 0.22 * (x * x - 1) * (x * x - 1) - 0.8,
          const Color(0xFF80D8FF),
          x0: -2.1,
          x1: 2.1,
        );
        drawFn((x) => -0.58, const Color(0xFFFFF59D), x0: -2.3, x1: 2.3);
        drawFn((x) => -0.8, const Color(0xFFFFAB40), x0: -2.3, x1: 2.3);
        dot(-1, -0.8, const Color(0xFFFFAB40));
        dot(0, -0.58, const Color(0xFFFFF59D));
        dot(1, -0.8, const Color(0xFFFFAB40));
        label('접점 3개', toScreen(-2.8, 2.7), const Color(0xFFB9F6CA));
        label('서로 다른 접선 2개', toScreen(0.35, -1.2), const Color(0xFFFFF59D));
      case 'd18SlopeRange':
        drawFn(
          (x) => -0.42 * x * x + 1.35,
          const Color(0xFF80D8FF),
          x0: -2.5,
          x1: 2.5,
        );
        drawFn((x) => 0.55, const Color(0xFFFFF59D), x0: -2.8, x1: 2.8);
        dot(-1.38, 0.55, const Color(0xFFFFAB40));
        dot(1.38, 0.55, const Color(0xFFFFAB40));
        label('y=f′(t)', toScreen(-2.8, 2.7), const Color(0xFF80D8FF));
        label('y=m', toScreen(1.8, 0.85), const Color(0xFFFFF59D));
        label('교점 2개', toScreen(-0.65, -0.05), const Color(0xFFB9F6CA));
      case 'd18PointCondition':
        drawFn(
          (x) => -0.24 * x * x * x + 0.72 * x * x - 0.45,
          const Color(0xFF80D8FF),
          x0: -1.8,
          x1: 3.2,
        );
        drawFn((x) => 0.25, const Color(0xFFFFF59D), x0: -2.0, x1: 3.2);
        dot(-0.62, 0.25, const Color(0xFFFFAB40));
        dot(1.2, 0.25, const Color(0xFFFFAB40));
        dot(2.42, 0.25, const Color(0xFFFFAB40));
        label('y=H(t)', toScreen(-2.8, 2.7), const Color(0xFF80D8FF));
        label('y=k', toScreen(2.1, 0.55), const Color(0xFFFFF59D));
        label('교점 3개', toScreen(-0.25, -0.15), const Color(0xFFB9F6CA));
      case 'd19ConditionFamily':
        drawFn(
          (x) => 0.16 * x * x * x - 0.48 * x * x + 0.7,
          const Color(0xFF80D8FF),
          x0: -2.1,
          x1: 3.0,
        );
        drawFn(
          (x) => 0.28 * x * x * x - 0.84 * x * x + 0.7,
          const Color(0xFFFFAB40),
          x0: -2.1,
          x1: 3.0,
        );
        dot(0, 0.7, const Color(0xFFFFF59D));
        dot(2, 0.06, const Color(0xFF80D8FF));
        dot(2, -0.42, const Color(0xFFFFAB40));
        label('정지 위치는 같아', toScreen(-2.8, 2.7), const Color(0xFFFFF59D));
        label('y값 차로 a를 정해', toScreen(0.45, -1.25), const Color(0xFFB9F6CA));
      case 'd19ExtremaVerify':
        drawFn(
          (x) => 0.52 * (x + 1.2) * (x - 1.4),
          const Color(0xFF80D8FF),
          x0: -2.7,
          x1: 2.7,
        );
        dot(-1.2, 0, const Color(0xFFFFAB40));
        dot(1.4, 0, const Color(0xFFFFAB40));
        label('f′>0', toScreen(-2.45, 1.6), const Color(0xFFB9F6CA));
        label('f′<0', toScreen(-0.4, -0.65), const Color(0xFFFF8A80));
        label('f′>0', toScreen(1.65, 1.25), const Color(0xFFB9F6CA));
        label('영점 양쪽 부호 확인', toScreen(-2.8, 2.7), const Color(0xFFFFF59D));
      case 'd19AbsoluteLevels':
        drawFn(
          (x) => 0.18 * x * x * x - 0.72 * x,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn((x) => 0.58, const Color(0xFFFFF59D), x0: -2.9, x1: 2.9);
        drawFn((x) => -0.58, const Color(0xFFFFAB40), x0: -2.9, x1: 2.9);
        label('y=A', toScreen(2.05, 0.9), const Color(0xFFFFF59D));
        label('y=−A', toScreen(1.95, -0.25), const Color(0xFFFFAB40));
        label('두 수준을 따로 세기', toScreen(-2.8, 2.7), const Color(0xFFB9F6CA));
      case 'd19MinimumSlope':
        drawFn(
          (x) => 0.14 * x * x * x - 0.42 * x * x + 0.7 * x + 0.45,
          const Color(0xFF80D8FF),
          x0: -2.5,
          x1: 2.5,
        );
        drawFn(
          (x) => 0.42 * x + 0.73,
          const Color(0xFFFFF59D),
          x0: -2.5,
          x1: 2.5,
        );
        dot(1, 1.15, const Color(0xFFFFAB40));
        label('최소 기울기 접점', toScreen(0.85, 0.65), const Color(0xFFFFAB40));
        label('f′의 꼭짓값부터', toScreen(-2.8, 2.7), const Color(0xFFFFF59D));
      case 'd20ComparisonLines':
        drawFn(
          (x) => 0.2 * x * x + 0.55,
          const Color(0xFF80D8FF),
          x0: -2.6,
          x1: 2.6,
        );
        drawFn((x) => 0.75 * x, const Color(0xFFFFAB40), x0: -2.4, x1: 2.4);
        drawFn(
          (x) => 0.95 * x - 0.2,
          const Color(0xFFFFF59D),
          x0: -2.4,
          x1: 2.4,
        );
        drawFn(
          (x) => 0.6 * x + 0.25,
          const Color(0xFFB9F6CA),
          x0: -1.8,
          x1: 2.5,
        );
        dot(1, 0.75, const Color(0xFFFFAB40));
        dot(2, 1.35, const Color(0xFFFFF59D));
        label('원점 연결선', toScreen(-2.8, 2.7), const Color(0xFFFFAB40));
        label('접선', toScreen(-2.8, 2.25), const Color(0xFFFFF59D));
        label('할선', toScreen(-2.8, 1.8), const Color(0xFFB9F6CA));
      case 'd20CounterexamplePair':
        drawFn((x) => 0.7 * x * x, const Color(0xFF80D8FF), x0: -1.2, x1: 1.8);
        drawFn(
          (x) => 0.7 * (x * x + 2 * x * (x - 1) * (x - 1)),
          const Color(0xFFFFAB40),
          x0: -0.8,
          x1: 1.5,
        );
        dot(0, 0, const Color(0xFFFFF59D));
        dot(1, 0.7, const Color(0xFFFFF59D));
        label('끝점 값은 같아', toScreen(-2.8, 2.7), const Color(0xFFFFF59D));
        label('왼쪽 접선은 달라', toScreen(-2.8, 2.2), const Color(0xFFB9F6CA));
      case 'd20TangentIntercept':
        drawFn(
          (x) => 0.55 * x + 0.75,
          const Color(0xFF80D8FF),
          x0: -2.8,
          x1: 2.8,
        );
        drawFn((x) => -0.2 * x, const Color(0xFFFFAB40), x0: -2.6, x1: 0);
        drawFn((x) => 0.92 * x, const Color(0xFFFFF59D), x0: 0, x1: 2.4);
        dot(-1.5, -0.075, const Color(0xFFFFAB40));
        dot(1.5, 1.575, const Color(0xFFFFF59D));
        label(
          't<0: 원점 연결선이 더 작아',
          toScreen(-2.8, 2.7),
          const Color(0xFFFFAB40),
        );
        label('t>0: 원점 연결선이 더 커', toScreen(-2.8, 2.2), const Color(0xFFFFF59D));
      default: // tangent
        drawFn((x) => x * x, const Color(0xFF80D8FF));
        canvas.drawLine(
          toScreen(-0.3, -1.6),
          toScreen(2.3, 3.6),
          Paint()
            ..color = const Color(0xFFFFF59D)
            ..strokeWidth = 2.0,
        );
        dot(1, 1, const Color(0xFFFFF59D));
        label('(1,1)', toScreen(1.15, 0.55), const Color(0xFFFFF59D));
        label("접선 y=2x−1", toScreen(-2.9, 2.9), const Color(0xFFFFF59D));
        label("기울기 2 = f'(1)", toScreen(-2.9, 2.4), const Color(0xFFFFAB40));
    }

    canvas.restore();

    if (caption.isNotEmpty) {
      _text(
        canvas,
        caption,
        Offset(ox + 4, oy + plot + 4),
        Colors.white70,
        fontSize: 11,
      );
    }
  }

  void _drawInt13Family(Canvas canvas, Size size) {
    const minX = -2.4, maxX = 2.4, minY = -2.4, maxY = 8.4;
    final rangeX = maxX - minX;
    final rangeY = maxY - minY;
    final padL = 28.0, padR = 14.0, padT = 16.0, padB = 22.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / rangeX * plot;
      final sy = oy + plot - (y - minY) / rangeY * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(ox, oy, plot, plot));
    canvas.drawRect(
      Rect.fromLTWH(ox, oy, plot, plot),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = -2; i <= 8; i++) {
      if (i >= minY && i <= maxY) {
        canvas.drawLine(
          toScreen(minX, i.toDouble()),
          toScreen(maxX, i.toDouble()),
          grid,
        );
      }
    }
    for (var i = -2; i <= 2; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    void drawFn(double Function(double) f, Color color, {double width = 2.0}) {
      final p = Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final pts = <Offset>[];
      const steps = 120;
      for (var i = 0; i <= steps; i++) {
        final x = minX + rangeX * (i / steps);
        final y = f(x);
        if (y < minY - 0.4 || y > maxY + 0.4) {
          if (pts.length >= 2) {
            for (var j = 0; j < pts.length - 1; j++) {
              canvas.drawLine(pts[j], pts[j + 1], p);
            }
          }
          pts.clear();
          continue;
        }
        pts.add(toScreen(x, y.clamp(minY, maxY)));
      }
      for (var j = 0; j < pts.length - 1; j++) {
        canvas.drawLine(pts[j], pts[j + 1], p);
      }
    }

    // 가족 y=x²+C (연한 곡선들)와 점 (1,4)를 지나는 빨간 y=x²+3.
    drawFn((x) => x * x - 1, const Color(0xFFB9F6CA), width: 1.6);
    drawFn((x) => x * x, const Color(0xFF80D8FF), width: 1.6);
    drawFn((x) => x * x + 2, const Color(0xFFFFF59D), width: 1.6);
    drawFn((x) => x * x + 3, const Color(0xFFE53935), width: 2.6);
    final point = toScreen(1, 4);
    canvas.drawCircle(point, 5.5, Paint()..color = const Color(0xFFE53935));
    canvas.drawCircle(
      point,
      5.5,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    _text(
      canvas,
      'y=x²+3',
      toScreen(-2.25, 7.4),
      const Color(0xFFE53935),
      fontSize: 11,
    );
    _text(
      canvas,
      'y=x²+C',
      toScreen(-2.25, 6.5),
      const Color(0xFF80D8FF),
      fontSize: 11,
    );
    _text(
      canvas,
      '(1,4)',
      toScreen(1.12, 4.55),
      const Color(0xFFFFF59D),
      fontSize: 11,
    );
    canvas.restore();
  }

  void _drawInt15aAbsK(Canvas canvas, Size size) {
    const minX = -0.6, maxX = 5.4, minY = -0.8, maxY = 3.8;
    const k = 1.6, L = 4.8;
    final rangeX = maxX - minX;
    final rangeY = maxY - minY;
    final padL = 28.0, padR = 14.0, padT = 16.0, padB = 22.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / rangeX * plot;
      final sy = oy + plot - (y - minY) / rangeY * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(ox, oy, plot, plot));
    canvas.drawRect(
      Rect.fromLTWH(ox, oy, plot, plot),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);

    final fill = Paint()
      ..color = const Color(0xFFFF8A80).withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    final left = Path()
      ..moveTo(toScreen(0, 0).dx, toScreen(0, 0).dy)
      ..lineTo(toScreen(0, k).dx, toScreen(0, k).dy)
      ..lineTo(toScreen(k, 0).dx, toScreen(k, 0).dy)
      ..close();
    final right = Path()
      ..moveTo(toScreen(k, 0).dx, toScreen(k, 0).dy)
      ..lineTo(toScreen(L, L - k).dx, toScreen(L, L - k).dy)
      ..lineTo(toScreen(L, 0).dx, toScreen(L, 0).dy)
      ..close();
    canvas.drawPath(left, fill);
    canvas.drawPath(right, fill);

    final dash = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.1;
    canvas.drawLine(toScreen(0, 0), toScreen(0, k), dash);
    canvas.drawLine(toScreen(L, 0), toScreen(L, L - k), dash);

    final line = Paint()
      ..color = const Color(0xFFE53935)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(toScreen(0, k), toScreen(k, 0), line);
    canvas.drawLine(toScreen(k, 0), toScreen(L, L - k), line);
    canvas.drawCircle(
      toScreen(k, 0),
      5,
      Paint()..color = const Color(0xFFE53935),
    );

    _text(canvas, '0', toScreen(0, -0.45), Colors.white70, fontSize: 11);
    _text(canvas, 'k', toScreen(k - 0.12, -0.45), Colors.white70, fontSize: 11);
    _text(canvas, 'L', toScreen(L - 0.15, -0.45), Colors.white70, fontSize: 11);
    _text(
      canvas,
      'k',
      toScreen(0.45, 0.55),
      const Color(0xFFFFF59D),
      fontSize: 11,
    );
    _text(
      canvas,
      'L−k',
      toScreen(2.7, 1.15),
      const Color(0xFFFFF59D),
      fontSize: 11,
    );
    _text(
      canvas,
      'x=k',
      toScreen(k + 0.25, 0.85),
      const Color(0xFFE53935),
      fontSize: 11,
    );
    canvas.restore();
  }

  void _drawInt17FxMin(Canvas canvas, Size size) {
    const minX = -0.5, maxX = 4.8, minY = -2.2, maxY = 2.6;
    final rangeX = maxX - minX;
    final rangeY = maxY - minY;
    final padL = 36.0, padR = 14.0, padT = 16.0, padB = 28.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;

    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / rangeX * plot;
      final sy = oy + plot - (y - minY) / rangeY * plot;
      return Offset(sx, sy);
    }

    double f(double x) => x * x * x / 3 - 2 * x * x + 3 * x - 4 / 3;

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(ox, oy, plot, plot));
    canvas.drawRect(
      Rect.fromLTWH(ox, oy, plot, plot),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);

    final curve = Paint()
      ..color = const Color(0xFFE53935)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const steps = 160;
    final pts = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final x = 0.0 + (4.55 - 0.0) * (i / steps);
      final y = f(x);
      pts.add(toScreen(x, y.clamp(minY, maxY)));
    }
    for (var j = 0; j < pts.length - 1; j++) {
      canvas.drawLine(pts[j], pts[j + 1], curve);
    }

    const minPt = Offset(3, -4 / 3);
    final p = toScreen(minPt.dx, minPt.dy);
    canvas.drawCircle(p, 5, Paint()..color = const Color(0xFFE53935));
    canvas.drawCircle(
      p,
      5,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final callout = toScreen(3.55, -0.15);
    canvas.drawLine(
      p,
      callout,
      Paint()
        ..color = const Color(0xFFE53935)
        ..strokeWidth = 1.2,
    );
    _text(
      canvas,
      'x=3',
      callout + const Offset(4, -8),
      const Color(0xFFE53935),
      fontSize: 11,
    );
    _text(canvas, '0', toScreen(-0.35, 0.28), Colors.white70, fontSize: 11);
    _text(
      canvas,
      '−4/3',
      toScreen(-0.48, -4 / 3),
      Colors.white70,
      fontSize: 11,
    );
    _text(canvas, '0', toScreen(0, -1.95), Colors.white70, fontSize: 11);
    _text(canvas, '1', toScreen(1, -1.95), Colors.white70, fontSize: 11);
    _text(canvas, '3', toScreen(3, -1.95), Colors.white70, fontSize: 11);
    canvas.restore();
  }

  void _drawChainFlowDiagram(Canvas canvas, Size size) {
    final wide = size.width >= size.height * 1.15;
    final marginX = size.width * 0.05;
    final top = size.height * 0.1;
    final availableWidth = size.width - marginX * 2;
    final gap = availableWidth * 0.055;
    final boxWidth = (availableWidth - gap * 2) / 3;
    final boxHeight = size.height * (wide ? 0.23 : 0.2);
    final boxes = <Rect>[
      Rect.fromLTWH(marginX, top, boxWidth, boxHeight),
      Rect.fromLTWH(marginX + boxWidth + gap, top, boxWidth, boxHeight),
      Rect.fromLTWH(marginX + (boxWidth + gap) * 2, top, boxWidth, boxHeight),
    ];
    final fills = [
      const Color(0xFFB3D8F4),
      const Color(0xFFC7E8CB),
      const Color(0xFFF5D29A),
    ];
    final border = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (var i = 0; i < boxes.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(boxes[i], const Radius.circular(8)),
        Paint()..color = fills[i].withValues(alpha: 0.82),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(boxes[i], const Radius.circular(8)),
        border,
      );
    }

    void arrow(Offset from, Offset to) {
      final line = Paint()
        ..color = Colors.white70
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(from, to, line);
      final direction = (from - to).direction;
      const head = 7.0;
      canvas.drawLine(
        to,
        to + Offset.fromDirection(direction + 0.55, head),
        line,
      );
      canvas.drawLine(
        to,
        to + Offset.fromDirection(direction - 0.55, head),
        line,
      );
    }

    arrow(
      Offset(boxes[0].right + 3, boxes[0].center.dy),
      Offset(boxes[1].left - 3, boxes[1].center.dy),
    );
    arrow(
      Offset(boxes[1].right + 3, boxes[1].center.dy),
      Offset(boxes[2].left - 3, boxes[2].center.dy),
    );

    final titleSize = math.max(9.0, math.min(12.0, size.shortestSide * 0.048));
    final valueSize = math.max(11.0, math.min(16.0, size.shortestSide * 0.06));
    _text(
      canvas,
      '처음 입력 x',
      boxes[0].topLeft + const Offset(9, 8),
      Colors.black87,
      fontSize: titleSize,
    );
    _text(
      canvas,
      '중간 입력 u=g(x)',
      boxes[1].topLeft + const Offset(8, 8),
      Colors.black87,
      fontSize: titleSize,
    );
    _text(
      canvas,
      '최종 값 F(x)=f(u)',
      boxes[2].topLeft + const Offset(7, 8),
      Colors.black87,
      fontSize: titleSize,
    );
    _text(
      canvas,
      'g(x)=3x+1',
      Offset(boxes[0].right + gap * 0.12, boxes[0].bottom + 5),
      Colors.lightGreenAccent,
      fontSize: titleSize,
    );
    _text(
      canvas,
      'f(u)=u²',
      Offset(boxes[1].right + gap * 0.3, boxes[1].bottom + 5),
      Colors.amberAccent,
      fontSize: titleSize,
    );

    final row1 = top + boxHeight + size.height * 0.2;
    final row2 = row1 + size.height * 0.16;
    final centers = boxes.map((box) => box.center.dx).toList();
    for (final y in [row1, row2]) {
      canvas.drawLine(
        Offset(marginX, y + valueSize * 1.35),
        Offset(size.width - marginX, y + valueSize * 1.35),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.12)
          ..strokeWidth = 1,
      );
    }
    for (var i = 0; i < 3; i++) {
      _text(
        canvas,
        const ['1', '4', '16'][i],
        Offset(centers[i] - 8, row1),
        Colors.white,
        fontSize: valueSize,
      );
      _text(
        canvas,
        const ['1.1', '4.3', '18.49'][i],
        Offset(centers[i] - 15, row2),
        Colors.white,
        fontSize: valueSize,
      );
    }
    final summaryY = math.min(size.height - 24, row2 + size.height * 0.17);
    _text(
      canvas,
      'Δu/Δx=3   ·   ΔF/Δu=8.3   ·   ΔF/Δx=24.9',
      Offset(marginX, summaryY),
      Colors.amberAccent,
      fontSize: math.max(9.0, titleSize - 1),
    );
  }

  void _drawPowerAreaDiagram(Canvas canvas, Size size) {
    final wide = size.width >= size.height * 1.25;
    final availableWidth = size.width * (wide ? 0.52 : 0.66);
    final availableHeight = size.height * (wide ? 0.72 : 0.52);
    final side = math.min(availableWidth, availableHeight);
    final h = side * 0.28;
    final x = side - h;
    final left = wide ? size.width * 0.06 : (size.width - side) / 2;
    final top = wide ? (size.height - side) / 2 : size.height * 0.04;

    final original = Rect.fromLTWH(left, top + h, x, x);
    final topStrip = Rect.fromLTWH(left, top, x, h);
    final rightStrip = Rect.fromLTWH(left + x, top + h, h, x);
    final corner = Rect.fromLTWH(left + x, top, h, h);
    final border = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    void block(Rect rect, Color color) {
      canvas.drawRect(rect, Paint()..color = color.withValues(alpha: 0.72));
      canvas.drawRect(rect, border);
    }

    block(original, const Color(0xFFB3D8F4));
    block(topStrip, const Color(0xFFC7E8CB));
    block(rightStrip, const Color(0xFFC7E8CB));
    block(corner, const Color(0xFFF5D29A));

    _text(
      canvas,
      'x²',
      original.center - const Offset(15, 12),
      Colors.black87,
      fontSize: 22,
    );
    _text(
      canvas,
      'xh',
      topStrip.center - const Offset(14, 10),
      Colors.black87,
      fontSize: 18,
    );
    _text(
      canvas,
      'xh',
      rightStrip.center - const Offset(14, 10),
      Colors.black87,
      fontSize: 18,
    );
    _text(
      canvas,
      'h²',
      corner.center - const Offset(13, 10),
      Colors.black87,
      fontSize: 17,
    );

    final legendX = wide ? left + side + size.width * 0.045 : size.width * 0.08;
    final legendTop = wide
        ? top + side * 0.12
        : top + side + size.height * 0.035;
    final swatch = math.max(
      12.0,
      math.min(wide ? 20.0 : 16.0, size.shortestSide * 0.05),
    );
    void legend(double y, Color color, String text) {
      final rect = Rect.fromLTWH(legendX, y, swatch, swatch);
      block(rect, color);
      _text(
        canvas,
        text,
        Offset(legendX + swatch + 10, y - 1),
        Colors.white,
        fontSize: wide ? 12 : 10,
      );
    }

    legend(legendTop, const Color(0xFFB3D8F4), '원래 부분 x²');
    legend(legendTop + swatch * 1.7, const Color(0xFFC7E8CB), '늘어난 띠 xh 두 개');
    legend(legendTop + swatch * 3.4, const Color(0xFFF5D29A), '작은 모서리 h²');
    _text(
      canvas,
      '(x+h)²−x²=2xh+h²',
      Offset(legendX, legendTop + swatch * 5.3),
      Colors.amberAccent,
      fontSize: wide ? 12 : 10,
    );
  }

  void _drawProductAreaDiagram(Canvas canvas, Size size) {
    final wide = size.width >= size.height * 1.25;
    final availableWidth = size.width * (wide ? 0.54 : 0.72);
    final availableHeight = size.height * (wide ? 0.7 : 0.5);
    final totalWidth = math.min(availableWidth, availableHeight * 1.35);
    final totalHeight = totalWidth / 1.35;
    final deltaF = totalWidth * 0.25;
    final deltaG = totalHeight * 0.25;
    final f = totalWidth - deltaF;
    final g = totalHeight - deltaG;
    final left = wide ? size.width * 0.05 : (size.width - totalWidth) / 2;
    final top = wide ? (size.height - totalHeight) / 2 : size.height * 0.04;

    final original = Rect.fromLTWH(left, top + deltaG, f, g);
    final topStrip = Rect.fromLTWH(left, top, f, deltaG);
    final rightStrip = Rect.fromLTWH(left + f, top + deltaG, deltaF, g);
    final corner = Rect.fromLTWH(left + f, top, deltaF, deltaG);
    final border = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    void block(Rect rect, Color color) {
      canvas.drawRect(rect, Paint()..color = color.withValues(alpha: 0.74));
      canvas.drawRect(rect, border);
    }

    block(original, const Color(0xFFB3D8F4));
    block(topStrip, const Color(0xFFF5D29A));
    block(rightStrip, const Color(0xFFC7E8CB));
    block(corner, const Color(0xFFF3B9C0));

    final labelSize = math.max(11.0, math.min(18.0, size.shortestSide * 0.055));
    _text(
      canvas,
      'fg',
      original.center - Offset(labelSize, labelSize * 0.55),
      Colors.black87,
      fontSize: labelSize,
    );
    _text(
      canvas,
      'fΔg',
      topStrip.center - Offset(labelSize * 1.35, labelSize * 0.55),
      Colors.black87,
      fontSize: labelSize * 0.9,
    );
    _text(
      canvas,
      'gΔf',
      rightStrip.center - Offset(labelSize * 1.35, labelSize * 0.55),
      Colors.black87,
      fontSize: labelSize * 0.9,
    );
    _text(
      canvas,
      'ΔfΔg',
      corner.center - Offset(labelSize * 1.55, labelSize * 0.5),
      Colors.black87,
      fontSize: labelSize * 0.72,
    );
    _text(
      canvas,
      'f',
      Offset(left + f / 2 - labelSize * 0.25, top + totalHeight + 4),
      Colors.white70,
      fontSize: labelSize * 0.85,
    );
    _text(
      canvas,
      'Δf',
      Offset(left + f + deltaF / 2 - labelSize * 0.55, top + totalHeight + 4),
      Colors.white70,
      fontSize: labelSize * 0.85,
    );
    _text(
      canvas,
      'g',
      Offset(left - labelSize * 1.25, top + deltaG + g / 2 - labelSize * 0.5),
      Colors.white70,
      fontSize: labelSize * 0.85,
    );
    _text(
      canvas,
      'Δg',
      Offset(left - labelSize * 1.75, top + deltaG / 2 - labelSize * 0.5),
      Colors.white70,
      fontSize: labelSize * 0.85,
    );

    final legendX = wide
        ? left + totalWidth + size.width * 0.04
        : size.width * 0.07;
    final legendTop = wide
        ? top + totalHeight * 0.1
        : top + totalHeight + size.height * 0.035;
    final fontSize = wide ? 12.0 : 10.0;
    _text(
      canvas,
      '원래 넓이: fg',
      Offset(legendX, legendTop),
      Colors.white,
      fontSize: fontSize,
    );
    _text(
      canvas,
      '늘어난 띠: gΔf, fΔg',
      Offset(legendX, legendTop + 24),
      Colors.white,
      fontSize: fontSize,
    );
    _text(
      canvas,
      '작은 모서리: ΔfΔg',
      Offset(legendX, legendTop + 48),
      Colors.white,
      fontSize: fontSize,
    );
    _text(
      canvas,
      '(f+Δf)(g+Δg)−fg',
      Offset(legendX, legendTop + 78),
      Colors.amberAccent,
      fontSize: fontSize,
    );
    _text(
      canvas,
      '=gΔf+fΔg+ΔfΔg',
      Offset(legendX, legendTop + 98),
      Colors.amberAccent,
      fontSize: fontSize,
    );
  }

  void _drawSignedLineArea(
    Canvas canvas,
    Size size,
    GeometryDiagramExtras extras,
  ) {
    int parseI(String raw) =>
        int.parse(raw.replaceAll('−', '-').replaceAll('+', '').trim());
    final sides = extras.markedSides;
    if (sides.length < 4) return;
    final m = parseI(sides[0]);
    final c = parseI(sides[1]);
    final a = parseI(sides[2]);
    final b = parseI(sides[3]);
    if (a == b) return;
    final lo = math.min(a, b);
    final hi = math.max(a, b);
    double f(double x) => m * x + c;
    final ys = <double>[0, f(lo.toDouble()), f(hi.toDouble())];
    final xs = <double>[0, lo.toDouble(), hi.toDouble()];
    var minX = xs.reduce(math.min) - 0.9;
    var maxX = xs.reduce(math.max) + 1.4;
    var minY = ys.reduce(math.min) - 1.2;
    var maxY = ys.reduce(math.max) + 1.4;
    if (maxX - minX < 5) {
      final mid = (minX + maxX) / 2;
      minX = mid - 2.5;
      maxX = mid + 2.5;
    }
    if (maxY - minY < 4.2) {
      final mid = (minY + maxY) / 2;
      minY = mid - 2.1;
      maxY = mid + 2.1;
    }

    const padL = 30.0, padR = 18.0, padT = 16.0, padB = 24.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / (maxX - minX) * plot;
      final sy = oy + plot - (y - minY) / (maxY - minY) * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(ox, oy, plot, plot));
    canvas.drawRect(
      Rect.fromLTWH(ox, oy, plot, plot),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    final x0 = minX.floor() - 1;
    final x1 = maxX.ceil() + 1;
    final y0 = minY.floor() - 1;
    final y1 = maxY.ceil() + 1;
    for (var i = x0; i <= x1; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
    }
    for (var i = y0; i <= y1; i++) {
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    const above = Color(0xFF80D8FF);
    const below = Color(0xFFFF8A80);
    void shade(double left, double right, Color color) {
      if (right - left < 1e-9) return;
      final path = Path();
      const steps = 48;
      for (var i = 0; i <= steps; i++) {
        final x = left + (right - left) * (i / steps);
        final s = toScreen(x, f(x));
        if (i == 0) {
          path.moveTo(toScreen(x, 0).dx, toScreen(x, 0).dy);
          path.lineTo(s.dx, s.dy);
        } else {
          path.lineTo(s.dx, s.dy);
        }
      }
      path.lineTo(toScreen(right, 0).dx, toScreen(right, 0).dy);
      path.close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.32));
    }

    final root = m == 0 ? null : -c / m;
    final cuts = <double>[lo.toDouble()];
    if (root != null && root > lo + 1e-9 && root < hi - 1e-9) {
      cuts.add(root);
    }
    cuts.add(hi.toDouble());
    for (var i = 0; i < cuts.length - 1; i++) {
      final mid = (cuts[i] + cuts[i + 1]) / 2;
      shade(cuts[i], cuts[i + 1], f(mid) >= 0 ? above : below);
    }

    void dashV(double x) {
      final p0 = toScreen(x, 0);
      final p1 = toScreen(x, f(x));
      final paint = Paint()
        ..color = Colors.white54
        ..strokeWidth = 1.2;
      final span = p1 - p0;
      final len = span.distance;
      if (len < 1) return;
      const dash = 5.0;
      const gap = 4.0;
      var d = 0.0;
      final dir = span / len;
      while (d < len) {
        final start = p0 + dir * d;
        final end = p0 + dir * math.min(d + dash, len);
        canvas.drawLine(start, end, paint);
        d += dash + gap;
      }
    }

    dashV(lo.toDouble());
    dashV(hi.toDouble());

    final line = Paint()
      ..color = above
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final xStart = minX + 0.2;
    final xEnd = maxX - 0.2;
    canvas.drawLine(toScreen(xStart, f(xStart)), toScreen(xEnd, f(xEnd)), line);

    void tick(double x, String label) {
      canvas.drawLine(
        toScreen(x, -0.12),
        toScreen(x, 0.12),
        Paint()
          ..color = const Color(0xFFFFF59D)
          ..strokeWidth = 1.6,
      );
      final pos = toScreen(x, 0);
      _text(
        canvas,
        label,
        Offset(pos.dx - 5, pos.dy + 6),
        const Color(0xFFFFF59D),
        fontSize: 11,
      );
    }

    final labeled = <double>{};
    void maybeTick(double x, String label) {
      for (final used in labeled) {
        if ((used - x).abs() < 0.35) return;
      }
      labeled.add(x);
      tick(x, label);
    }

    maybeTick(0, '0');
    maybeTick(lo.toDouble(), _signedIntLabel(lo));
    maybeTick(hi.toDouble(), _signedIntLabel(hi));
    if (root != null && (root - root.round()).abs() < 1e-9) {
      maybeTick(root, _signedIntLabel(root.round()));
    }

    final xLabel = toScreen(maxX - 0.35, 0);
    final yLabel = toScreen(0, maxY - 0.25);
    _text(
      canvas,
      'x',
      Offset(xLabel.dx - 4, xLabel.dy + 6),
      Colors.white70,
      fontSize: 12,
    );
    _text(
      canvas,
      'y',
      Offset(yLabel.dx + 6, yLabel.dy - 4),
      Colors.white70,
      fontSize: 12,
    );
    canvas.restore();
  }

  void _drawS1S2Area(Canvas canvas, Size size) {
    const minX = -0.8, maxX = 6.6, minY = -2.7, maxY = 2.8;
    const padL = 30.0, padR = 18.0, padT = 16.0, padB = 24.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / (maxX - minX) * plot;
      final sy = oy + plot - (y - minY) / (maxY - minY) * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(ox, oy, plot, plot));
    canvas.drawRect(
      Rect.fromLTWH(ox, oy, plot, plot),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);

    const a = 0.7, b = 3.15, c = 5.6;
    double f(double x) {
      if (x <= b) {
        return 1.7 * math.sin(math.pi * (x - a) / (b - a));
      }
      return -1.45 * math.sin(math.pi * (x - b) / (c - b));
    }

    void shade(double left, double right, Color color) {
      final path = Path();
      const steps = 60;
      for (var i = 0; i <= steps; i++) {
        final x = left + (right - left) * (i / steps);
        final s = toScreen(x, f(x));
        if (i == 0) {
          path.moveTo(toScreen(x, 0).dx, toScreen(x, 0).dy);
          path.lineTo(s.dx, s.dy);
        } else {
          path.lineTo(s.dx, s.dy);
        }
      }
      path.lineTo(toScreen(right, 0).dx, toScreen(right, 0).dy);
      path.close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.32));
    }

    shade(a, b, const Color(0xFF80D8FF));
    shade(b, c, const Color(0xFFFF8A80));

    final curve = Paint()
      ..color = const Color(0xFF80D8FF)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final pts = <Offset>[];
    const steps = 140;
    for (var i = 0; i <= steps; i++) {
      final x = a + (c - a) * (i / steps);
      pts.add(toScreen(x, f(x)));
    }
    for (var i = 0; i < pts.length - 1; i++) {
      canvas.drawLine(pts[i], pts[i + 1], curve);
    }

    void axisLabel(double x, String t) {
      final p = toScreen(x, 0);
      _text(
        canvas,
        t,
        Offset(p.dx - 5, p.dy + 6),
        const Color(0xFFFFF59D),
        fontSize: 11,
      );
    }

    axisLabel(a, 'a');
    axisLabel(b, 'b');
    axisLabel(c, 'c');
    final s1 = toScreen((a + b) / 2, 0.7);
    final s2 = toScreen((b + c) / 2, -0.85);
    _text(
      canvas,
      'S₁',
      Offset(s1.dx - 10, s1.dy - 6),
      Colors.white,
      fontSize: 13,
    );
    _text(
      canvas,
      'S₂',
      Offset(s2.dx - 10, s2.dy - 6),
      Colors.white,
      fontSize: 13,
    );
    final name = toScreen(5.2, 2.35);
    _text(
      canvas,
      'y=f(x)',
      Offset(name.dx - 10, name.dy),
      const Color(0xFF80D8FF),
      fontSize: 12,
    );
    final xLabel = toScreen(maxX - 0.3, 0);
    final yLabel = toScreen(0, maxY - 0.2);
    _text(
      canvas,
      'x',
      Offset(xLabel.dx - 4, xLabel.dy + 6),
      Colors.white70,
      fontSize: 12,
    );
    _text(
      canvas,
      'y',
      Offset(yLabel.dx + 6, yLabel.dy - 4),
      Colors.white70,
      fontSize: 12,
    );
    canvas.restore();
  }

  double _polyAt(List<double> coeffs, double x) {
    var y = 0.0;
    var p = 1.0;
    for (final c in coeffs) {
      y += c * p;
      p *= x;
    }
    return y;
  }

  List<double> _parseSides(List<String> sides) => [
    for (final raw in sides)
      double.parse(raw.replaceAll('−', '-').replaceAll('+', '').trim()),
  ];

  void _drawPolyPlotFrame(
    Canvas canvas,
    Size size, {
    required double minX,
    required double maxX,
    required double minY,
    required double maxY,
    required void Function(
      Offset Function(double, double) toScreen,
      double ox,
      double oy,
      double plot,
    )
    body,
  }) {
    const padL = 30.0, padR = 18.0, padT = 16.0, padB = 28.0;
    final availW = size.width - padL - padR;
    final availH = size.height - padT - padB;
    final plot = math.min(availW, availH);
    final ox = padL + (availW - plot) / 2;
    final oy = padT + (availH - plot) / 2;
    Offset toScreen(double x, double y) {
      final sx = ox + (x - minX) / (maxX - minX) * plot;
      final sy = oy + plot - (y - minY) / (maxY - minY) * plot;
      return Offset(sx, sy);
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(ox, oy, plot, plot));
    canvas.drawRect(
      Rect.fromLTWH(ox, oy, plot, plot),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    final x0 = minX.floor() - 1;
    final x1 = maxX.ceil() + 1;
    final y0 = minY.floor() - 1;
    final y1 = maxY.ceil() + 1;
    for (var i = x0; i <= x1; i++) {
      canvas.drawLine(
        toScreen(i.toDouble(), minY),
        toScreen(i.toDouble(), maxY),
        grid,
      );
    }
    for (var i = y0; i <= y1; i++) {
      canvas.drawLine(
        toScreen(minX, i.toDouble()),
        toScreen(maxX, i.toDouble()),
        grid,
      );
    }
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(toScreen(minX, 0), toScreen(maxX, 0), axis);
    canvas.drawLine(toScreen(0, minY), toScreen(0, maxY), axis);
    body(toScreen, ox, oy, plot);
    canvas.restore();
  }

  void _drawPolyArea(Canvas canvas, Size size, GeometryDiagramExtras extras) {
    final sides = _parseSides(extras.markedSides);
    if (sides.length < 3) return;
    final a = sides[0];
    final b = sides[1];
    if (a == b) return;
    final coeffs = sides.sublist(2);
    double f(double x) => _polyAt(coeffs, x);
    final lo = math.min(a, b);
    final hi = math.max(a, b);
    final samples = <double>[0, lo, hi, (lo + hi) / 2];
    for (var i = 0; i <= 8; i++) {
      samples.add(lo + (hi - lo) * (i / 8));
    }
    final ys = [for (final x in samples) f(x)];
    var minX = lo - 0.8;
    var maxX = hi + 1.1;
    var minY = ([0.0, ...ys].reduce(math.min) - 1.2);
    var maxY = ([0.0, ...ys].reduce(math.max) + 1.4);
    if (maxX - minX < 5) {
      final mid = (minX + maxX) / 2;
      minX = mid - 2.5;
      maxX = mid + 2.5;
    }
    if (maxY - minY < 4.2) {
      final mid = (minY + maxY) / 2;
      minY = mid - 2.1;
      maxY = mid + 2.1;
    }
    const above = Color(0xFF80D8FF);
    const below = Color(0xFFFF8A80);
    _drawPolyPlotFrame(
      canvas,
      size,
      minX: minX,
      maxX: maxX,
      minY: minY,
      maxY: maxY,
      body: (toScreen, ox, oy, plot) {
        void shade(double left, double right, Color color) {
          if (right - left < 1e-9) return;
          final path = Path();
          const steps = 48;
          for (var i = 0; i <= steps; i++) {
            final x = left + (right - left) * (i / steps);
            final s = toScreen(x, f(x));
            if (i == 0) {
              path.moveTo(toScreen(x, 0).dx, toScreen(x, 0).dy);
              path.lineTo(s.dx, s.dy);
            } else {
              path.lineTo(s.dx, s.dy);
            }
          }
          path.lineTo(toScreen(right, 0).dx, toScreen(right, 0).dy);
          path.close();
          canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.32));
        }

        // 부호가 바뀌는 정수 근처에서 구간을 나눈다.
        final cuts = <double>[lo];
        for (var x = lo.ceil(); x < hi; x++) {
          if (x <= lo) continue;
          if (f(x.toDouble()).abs() < 1e-9) cuts.add(x.toDouble());
        }
        cuts.add(hi);
        for (var i = 0; i < cuts.length - 1; i++) {
          final midX = (cuts[i] + cuts[i + 1]) / 2;
          shade(cuts[i], cuts[i + 1], f(midX) >= 0 ? above : below);
        }
        final curve = Paint()
          ..color = const Color(0xFF80D8FF)
          ..strokeWidth = 2.2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        const steps = 80;
        final pts = <Offset>[
          for (var i = 0; i <= steps; i++)
            toScreen(
              lo + (hi - lo) * (i / steps),
              f(lo + (hi - lo) * (i / steps)),
            ),
        ];
        for (var i = 0; i < pts.length - 1; i++) {
          canvas.drawLine(pts[i], pts[i + 1], curve);
        }
        final caption = extras.labels.length > 1 ? extras.labels[1] : '';
        if (caption.isNotEmpty) {
          _text(
            canvas,
            caption,
            Offset(ox + 4, oy + plot - 16),
            Colors.white70,
            fontSize: 11,
          );
        }
      },
    );
  }

  void _drawTwoPolyArea(
    Canvas canvas,
    Size size,
    GeometryDiagramExtras extras,
  ) {
    final sides = extras.markedSides;
    if (sides.length < 9) return;
    final a = double.parse(sides[0].replaceAll('−', '-'));
    final b = double.parse(sides[1].replaceAll('−', '-'));
    final midRaw = sides[2];
    final mid = midRaw == 'none' || midRaw.isEmpty
        ? null
        : double.parse(midRaw.replaceAll('−', '-'));
    // f0,f1,f2, g0,g1,g2
    final fc = [
      for (final raw in sides.sublist(3, 6))
        double.parse(raw.replaceAll('−', '-')),
    ];
    final gc = [
      for (final raw in sides.sublist(6, 9))
        double.parse(raw.replaceAll('−', '-')),
    ];
    _drawTwoPolyCore(canvas, size, extras, a, b, mid, fc, gc);
  }

  /// markedSides: [a, b, mid|none, f의 차수 n, f0..fn, g0..gm] (계수는 낮은 차수부터).
  void _drawTwoPolyN(Canvas canvas, Size size, GeometryDiagramExtras extras) {
    final sides = extras.markedSides;
    if (sides.length < 6) return;
    double p(String raw) => double.parse(raw.replaceAll('−', '-'));
    final a = p(sides[0]);
    final b = p(sides[1]);
    final mid = sides[2] == 'none' || sides[2].isEmpty ? null : p(sides[2]);
    final n = int.tryParse(sides[3]) ?? 0;
    if (sides.length < 4 + n + 2) return;
    final fc = [for (final raw in sides.sublist(4, 5 + n)) p(raw)];
    final gc = [for (final raw in sides.sublist(5 + n)) p(raw)];
    _drawTwoPolyCore(canvas, size, extras, a, b, mid, fc, gc);
  }

  void _drawTwoPolyCore(
    Canvas canvas,
    Size size,
    GeometryDiagramExtras extras,
    double a,
    double b,
    double? mid,
    List<double> fc,
    List<double> gc,
  ) {
    if (a == b) return;
    double f(double x) => _polyAt(fc, x);
    double g(double x) => _polyAt(gc, x);
    final lo = math.min(a, b);
    final hi = math.max(a, b);
    final xs = <double>[lo, hi, ?mid, 0, (lo + hi) / 2];
    for (var i = 0; i <= 8; i++) {
      xs.add(lo + (hi - lo) * (i / 8));
    }
    final ys = <double>[0, for (final x in xs) f(x), for (final x in xs) g(x)];
    var minX = lo - 0.8;
    var maxX = hi + 1.1;
    var minY = ys.reduce(math.min) - 1.2;
    var maxY = ys.reduce(math.max) + 1.4;
    if (maxX - minX < 5) {
      final midx = (minX + maxX) / 2;
      minX = midx - 2.5;
      maxX = midx + 2.5;
    }
    if (maxY - minY < 4.2) {
      final midy = (minY + maxY) / 2;
      minY = midy - 2.1;
      maxY = midy + 2.1;
    }
    const fill = Color(0xFF80D8FF);
    const fill2 = Color(0xFFFFF59D);
    const fColor = Color(0xFF80D8FF);
    const gColor = Color(0xFFB9F6CA);
    _drawPolyPlotFrame(
      canvas,
      size,
      minX: minX,
      maxX: maxX,
      minY: minY,
      maxY: maxY,
      body: (toScreen, ox, oy, plot) {
        void shadeBetween(double left, double right, Color color) {
          if (right - left < 1e-9) return;
          final path = Path();
          const steps = 48;
          for (var i = 0; i <= steps; i++) {
            final x = left + (right - left) * (i / steps);
            final s = toScreen(x, f(x));
            if (i == 0) {
              path.moveTo(s.dx, s.dy);
            } else {
              path.lineTo(s.dx, s.dy);
            }
          }
          for (var i = steps; i >= 0; i--) {
            final x = left + (right - left) * (i / steps);
            final s = toScreen(x, g(x));
            path.lineTo(s.dx, s.dy);
          }
          path.close();
          canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.34));
        }

        if (mid != null && mid > lo && mid < hi) {
          shadeBetween(lo, mid, fill);
          shadeBetween(mid, hi, fill2);
        } else {
          shadeBetween(lo, hi, fill);
        }
        void drawFn(double Function(double) h, Color color) {
          final paint = Paint()
            ..color = color
            ..strokeWidth = 2.2
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round;
          const steps = 80;
          final pts = <Offset>[
            for (var i = 0; i <= steps; i++)
              toScreen(
                lo + (hi - lo) * (i / steps),
                h(lo + (hi - lo) * (i / steps)),
              ),
          ];
          for (var i = 0; i < pts.length - 1; i++) {
            canvas.drawLine(pts[i], pts[i + 1], paint);
          }
        }

        drawFn(f, fColor);
        drawFn(g, gColor);
        final caption = extras.labels.length > 1 ? extras.labels[1] : '';
        if (caption.isNotEmpty) {
          _text(
            canvas,
            caption,
            Offset(ox + 4, oy + plot - 16),
            Colors.white70,
            fontSize: 11,
          );
        }
      },
    );
  }

  String _signedIntLabel(int v) => v < 0 ? '−${-v}' : '$v';

  @override
  bool shouldRepaint(covariant _GeometryDiagramPainter oldDelegate) =>
      oldDelegate.extras != extras;
}
