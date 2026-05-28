import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _middleGeo(
  int n,
  OperationCategory category,
  String ko,
  String en,
  double sTime, {
  String? answerPrefix,
  List<String> answerSymbols = const [],
}) {
  return SkillLevelDefinition(
    tab: MathSkillTab.geometry,
    id: 'M-GEO-${n.toString().padLeft(2, '0')}',
    category: category,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    answerPrefix: answerPrefix,
    answerSymbols: answerSymbols,
    implemented: true,
  );
}

/// 중등 도형: 점 · 선 · 면 (가로 트리 — [geometry_skill_tree.dart])
final middleGeometrySkillLevels = [
  _middleGeo(
    1,
    OperationCategory.lineSegmentRay,
    '선분·반직선·직선',
    'Segment, ray, line',
    6.0,
  ),
  _middleGeo(
    2,
    OperationCategory.segmentDistance,
    '두 점 사이 거리',
    'Distance between points',
    8.0,
    answerPrefix: 'x=',
    answerSymbols: ['x'],
  ),
  _middleGeo(
    3,
    OperationCategory.verticalAngles,
    '맞꼭지각',
    'Vertical angles',
    8.0,
    answerPrefix: 'x=',
    answerSymbols: ['x'],
  ),
  _middleGeo(
    4,
    OperationCategory.pointLinePlane,
    '점·직선·평면',
    'Points, lines, planes',
    7.0,
  ),
  _middleGeo(
    5,
    OperationCategory.parallelAngles,
    '평행과 각',
    'Parallel lines & angles',
    9.0,
    answerPrefix: 'x=',
    answerSymbols: ['x'],
  ),
  _middleGeo(
    6,
    OperationCategory.triangleCongruence,
    '합동조건',
    'Congruence conditions',
    8.0,
  ),
];

/// @deprecated 도형 탭은 [geometrySkillTreeSections] 가로 트리 사용
const geometryOperationCategories = [
  OperationCategory.lineSegmentRay,
  OperationCategory.segmentDistance,
  OperationCategory.verticalAngles,
  OperationCategory.pointLinePlane,
  OperationCategory.parallelAngles,
  OperationCategory.triangleCongruence,
];
