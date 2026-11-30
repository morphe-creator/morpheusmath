import 'package:flutter/material.dart';

enum GeometryDiagramKind {
  triangleCongruence,
  lineSegment,
  segmentDistance,

  /// 수직선 위 두 점 사이의 거리 (labels: [coordA, coordB])
  numberLineDistance,

  /// 수직선 위 내분점 — 터치로 P 선택
  /// markedSides: [a, b, m, n, p, lineMin, lineMax]
  /// labels: [internal, highlight, caption]
  numberLineInternalDivision,
  verticalAngles,

  /// 각의 기본 요소와 종류 (labels: [acute|right|obtuse|straight, degree, A, B, C])
  basicAngle,
  pointLinePlane,
  linePlaneIntersection,
  spatialLineRelations,

  /// 직육면체. markedSides 3개는 가로·세로·높이.
  /// labels의 spaceDiagonal 는 한 꼭짓점에서 반대쪽 꼭짓점(d).
  /// labels의 boxVolume 은 그 세 모서리로 읽는 부피.
  rectangularPrism,
  tetrahedron,
  triangularPrism,
  planeIntersection,
  planeLinesIntersect,
  perpendicularFoot,
  linearPairAngles,

  /// 평행을 가정하지 않은 두 직선과 횡단선의 동위각·엇각 위치
  /// labels[0]: corresponding | alternate
  anglePositions,

  /// 기본 작도: tools | segmentCopy | angleCopy | parallelCopy
  basicConstruction,

  /// 이등분 작도: perpendicularBisector | angleBisector
  bisectorConstruction,

  /// 삼각형 명칭·작도: opposite | sss | sas | asa
  triangleConstruction,
  lineThroughPoint,
  parallelAngles,
  parallelTriangleAngles,
  rightTriangleCongruence,
  isoscelesTriangle,
  circumcenterProof,
  circumcenterAngle,

  /// 중등 내심 — 각의 이등분선 + 내접원
  incenter,

  /// 중등 사각형
  /// labels[0]: polygon | parallelogram | rectangle | rhombus | square |
  ///            trapezoid | diagonals | condition
  middleQuadrilateral,

  /// 중등 원 성질
  /// labels[0]: chord | tangent | inscribed | cyclic | twoTangents
  middleCircleProperty,

  /// 중등 입체
  /// labels[0]: prism | pyramid | cylinder | hollowCylinder | cylinderCone |
  /// waterTransfer | rectangleRotation | cutSolid | cone | sphere
  middleSolid,

  /// 무게중심·중선(2:1)
  centroidMedian,

  /// 중선으로 6등분된 6개 작은 삼각형 넓이
  centroidSixAreas,

  /// 중점 연결(닮음)으로 4등분된 삼각형 넓이
  centroidMidsegmentAreas,

  /// 좌표평면 내분·외분·중점·무게중심
  coordinateDivision,

  /// 집합 벤다이어그램
  /// labels[0]: union | intersection | complement | difference | subset |
  ///            demorgan_union | demorgan_inter | only_a | disjoint | disk_a
  /// labels[1]: 캡션. labels[2], labels[3]: 왼쪽·오른쪽 원 이름. 없으면 A, B.
  /// 여·드모르간은 칠할 영역만 채우고, 비울 곳은 색을 덮지 않는다.
  vennDiagram,

  /// 직선의 방정식 — 수직인 두 직선 (기울기·방정식)
  perpendicularLines,

  /// 점과 직선 사이의 거리
  pointLineDistance,

  /// 원의 방정식 (좌표평면)
  circleEquation,

  /// 원과 직선의 위치 관계 (중심–직선 거리 d vs r)
  circleLineRelation,

  /// 두 원의 위치 관계 / 교점
  twoCircles,

  /// 유리함수 극한 — 점근선·연속점 그래프
  rationalLimitGraph,

  /// 변화율 비교 그래프. 실제 식은 숨기고 곡선과 기준선 y=x만 표시한다.
  rateCompareGraph,

  /// 삼각함수 y=a sin(b(x−p))+q 그래프 (그래프→식 문항)
  trigSinGraph,

  /// 미적분 기본서 곡선 — 접선·넓이·우/기·사이값·롤
  /// labels[0]: tangent | secant | area | below | even | odd |
  ///            ivt | rolle | squeeze | sinc | twocurves
  calcCurve,

  /// 일반각 · 단위원 동경 (시초선·동경·사분면)
  /// labels[0]: coterminal | quadrant | dual | find
  /// labels[1]: 캡션, labels[2]: 주 각(도 문자열, 예: "300" / "-150")
  /// markedSides[0]: 보조 각(도) 또는 빈 문자열, markedSides[1]: 강조 사분면 "1"~"4"
  generalAngle,
  // 초등 도형 측정 (둘레·넓이)
  elementarySquare,
  elementaryRectangle,
  elementaryParallelogram,
  elementaryTrapezoid,
  elementaryTrianglePerimeter,
  elementaryEquilateralTriangle,
  elementaryIsoscelesTriangle,
  elementaryTriangleArea,
  elementaryRightTriangle,
  elementaryCircle,

  /// 초등 삼각형 외각 (한 변 연장 + 외각 호)
  elementaryTriangleExterior,

  /// 함수1 그래프 판정.
  /// labels[0]: circle | vline | sideParabola | ellipse | absY |
  /// crossLines | vsegment | twoPoints | sideS | twoParabolas |
  /// line | upParabola | absX | hline | pointsOk |
  /// sqrtRay | cubic | step | onePoint | rayLine
  /// labels[1]: 그림 이름
  relationSketch,
}

/// 문제 화면 도형의 역할
///
/// - [scaffold]: 이해 보조. 세션 **초반 N문항만** 표시 (예: 내분점 좌표 그림).
/// - [essential]: 문항 해결에 필수. **전 문항** 유지 (예: 원·직선 위치, 합동 표시).
enum GeometryDiagramRole { scaffold, essential }

class GeometryDiagramExtras {
  const GeometryDiagramExtras({
    required this.kind,
    this.labels = const [],
    this.markedSides = const [],
    this.markedAngles = const [],
    this.centerAngle,
    this.inscribedAngle,
    this.highlightOption,
    this.showHeightLine = false,
    this.rateGraph,
    this.role = GeometryDiagramRole.essential,
  });

  final GeometryDiagramKind kind;
  final List<String> labels;

  /// 변·밑변·높이 등 치수 라벨 (예: ['6cm', '8cm', '?'])
  /// 합동 도형: [AB, BC, CA, DE, EF, FD] 길이 또는 틱(·1, ·2, ·3)
  final List<String> markedSides;

  /// 합동 도형: [∠A, ∠B, ∠C, ∠D, ∠E, ∠F] 각도 표기
  final List<String> markedAngles;
  final int? centerAngle;
  final int? inscribedAngle;
  final int? highlightOption;

  /// 넓이 문제에서 밑변에 수직인 높이 점선 표시
  final bool showHeightLine;

  /// 변화율 비교용 숨은 수치 데이터. 화면에는 식을 표시하지 않는다.
  final RateCompareGraphData? rateGraph;

  /// scaffold: 초반 이해용 / essential: 전 문항 유지
  final GeometryDiagramRole role;

  bool get isScaffold => role == GeometryDiagramRole.scaffold;
}

class RateGraphPoint {
  const RateGraphPoint(this.x, this.y);

  final double x;
  final double y;
}

class RateCompareGraphData {
  const RateCompareGraphData({
    required this.curve,
    this.comparisonCurve = const [],
    required this.a,
    required this.b,
    required this.c,
    required this.fa,
    required this.fb,
    required this.fc,
  });

  final List<RateGraphPoint> curve;
  final List<RateGraphPoint> comparisonCurve;
  final double a;
  final double b;
  final double c;
  final double fa;
  final double fb;
  final double fc;
}

class TriangleSketch {
  const TriangleSketch({
    required this.points,
    required this.labels,
    this.fill,
    this.stroke = Colors.white,
  });

  final List<Offset> points;
  final List<String> labels;
  final Color? fill;
  final Color stroke;
}
