import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

/// 도형 그래프를 문제 영역(왼쪽) 아래에 둘지, 오른쪽 그래프 탭에 둘지.
///
/// - **객관식·OX**: 항상 오른쪽 탭. 왼쪽은 문제+보기만.
/// - **주관식**: 문제 아래(왼쪽). 그래프 탭에 중복하지 않음.
/// - **수직선 내분 터치**(H-GEO-66): 정적 패널 숨김. 터치 UI가 본문.
/// - **중등 주관식**: 복잡 도형·긴 문항은 오른쪽 탭.
bool geometryDiagramPrefersLeft(
  MathProblem problem, {
  required String levelId,
  bool elementaryGeometry = false,
}) {
  final extras = problem.geometryExtras;
  if (extras == null) return false;

  final isMc = multipleChoiceOptionCount(problem) != null;
  if (isMc || problem.isOxQuiz) return false;

  final kind = extras.kind;

  // 터치 패널이 본문 — 정적 도형 중복 금지
  if (kind == GeometryDiagramKind.numberLineInternalDivision) {
    return false;
  }

  if (kind == GeometryDiagramKind.rationalLimitGraph) {
    return true;
  }

  if (kind == GeometryDiagramKind.coordinateDivision) {
    return true;
  }

  if (levelId.startsWith('M-GEO-')) {
    return _middleGeoFillPrefersLeft(problem);
  }

  if (kind == GeometryDiagramKind.lineSegment) return true;
  if (elementaryGeometry) return true;
  return true;
}

/// 오른쪽 그래프 탭에 도형을 둘지 (왼쪽에 이미 있으면 중복 금지).
bool geometryDiagramShowsOnRightTab(
  MathProblem problem, {
  required String levelId,
  bool elementaryGeometry = false,
}) {
  if (problem.geometryExtras == null) return false;
  if (levelId == 'M-GEO-15') return false;
  if (problem.geometryExtras!.kind ==
      GeometryDiagramKind.numberLineInternalDivision) {
    return false;
  }
  return !geometryDiagramPrefersLeft(
    problem,
    levelId: levelId,
    elementaryGeometry: elementaryGeometry,
  );
}

bool _middleGeoFillPrefersLeft(MathProblem problem) {
  final extras = problem.geometryExtras;
  if (extras == null) return false;
  final kind = extras.kind;
  final stemLen = problem.question.replaceAll(RegExp(r'\s+'), '').length;

  const complexKinds = {
    GeometryDiagramKind.triangleCongruence,
    GeometryDiagramKind.rightTriangleCongruence,
    GeometryDiagramKind.circumcenterProof,
    GeometryDiagramKind.circumcenterAngle,
    GeometryDiagramKind.incenter,
    GeometryDiagramKind.middleQuadrilateral,
    GeometryDiagramKind.middleCircleProperty,
    GeometryDiagramKind.middleSolid,
    GeometryDiagramKind.rectangularPrism,
    GeometryDiagramKind.tetrahedron,
    GeometryDiagramKind.triangularPrism,
    GeometryDiagramKind.pointLinePlane,
    GeometryDiagramKind.spatialLineRelations,
    GeometryDiagramKind.planeIntersection,
    GeometryDiagramKind.planeLinesIntersect,
    GeometryDiagramKind.linePlaneIntersection,
  };
  if (complexKinds.contains(kind)) {
    return stemLen <= 24;
  }
  if (stemLen >= 72) return false;
  return true;
}
