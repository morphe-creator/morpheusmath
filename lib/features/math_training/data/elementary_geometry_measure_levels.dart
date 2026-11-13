import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _quadMeasure(
  int n,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.geometry,
    id: 'E-QUAD-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.measurement,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.elementary,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

SkillLevelDefinition _triMeasure(
  int n,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.geometry,
    id: 'E-TRM-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.measurement,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.elementary,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

/// 초등 도형 — 사각형 둘레·넓이 세분화 (문장제: 길이↔둘레·넓이)
final elementaryQuadrilateralMeasureLevels = <SkillLevelDefinition>[
  _quadMeasure(1, '정사각형 둘레', 'Square perimeter', 5.0),
  _quadMeasure(2, '직사각형 둘레', 'Rectangle perimeter', 5.0),
  _quadMeasure(3, '둘레→정사각형 한 변', 'Side from square perimeter', 5.5),
  _quadMeasure(4, '둘레→직사각형 빠진 변', 'Missing side from perimeter', 5.5),
  _quadMeasure(5, '정사각형 넓이', 'Square area', 5.5),
  _quadMeasure(6, '직사각형 넓이', 'Rectangle area', 5.5),
  _quadMeasure(7, '넓이→직사각형 한 변', 'Side from rectangle area', 6.0),
  _quadMeasure(8, '평행사변형 둘레', 'Parallelogram perimeter', 5.5),
  _quadMeasure(9, '평행사변형 넓이', 'Parallelogram area', 6.0),
  _quadMeasure(10, '사다리꼴 넓이', 'Trapezoid area', 6.5),
  _quadMeasure(11, '문장제: 길이→둘레·넓이', 'Word: lengths to measure', 7.0),
  _quadMeasure(12, '문장제: 둘레·넓이→길이', 'Word: measure to length', 7.5),
  _quadMeasure(13, '마름모 넓이', 'Rhombus area', 6.0),
  _quadMeasure(14, '넓이 단위', 'Area units', 6.0),
  _quadMeasure(15, '복합도형 넓이·둘레', 'Composite area and perimeter', 6.5),
];

SkillLevelDefinition _circleMeasure(
  int n,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.geometry,
    id: 'E-CIR-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.measurement,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.elementary,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

/// 초등 도형 — 삼각형 둘레·넓이 세분화 (문장제: 길이↔둘레·넓이)
final elementaryTriangleMeasureLevels = <SkillLevelDefinition>[
  _triMeasure(1, '삼각형 둘레 (세 변)', 'Triangle perimeter', 5.0),
  _triMeasure(2, '정삼각형 둘레', 'Equilateral perimeter', 5.0),
  _triMeasure(3, '둘레→빠진 변', 'Missing side from perimeter', 5.5),
  _triMeasure(4, '이등변삼각형 둘레', 'Isosceles perimeter', 5.5),
  _triMeasure(5, '삼각형 넓이', 'Triangle area', 5.5),
  _triMeasure(6, '넓이→밑변', 'Base from area', 6.0),
  _triMeasure(7, '넓이→높이', 'Height from area', 6.0),
  _triMeasure(8, '직각삼각형 넓이', 'Right triangle area', 6.0),
  _triMeasure(9, '문장제: 길이→둘레·넓이', 'Word: lengths to measure', 7.0),
  _triMeasure(10, '문장제: 둘레·넓이→길이', 'Word: measure to length', 7.5),
];

/// 초등 도형 — 원 둘레·넓이 세분화 (원주율 3 또는 3.14 제시, 문장제 포함)
final elementaryCircleMeasureLevels = <SkillLevelDefinition>[
  _circleMeasure(1, '반지름→둘레', 'Circumference from radius', 3.0),
  _circleMeasure(2, '지름→둘레', 'Circumference from diameter', 3.0),
  _circleMeasure(3, '둘레→반지름', 'Radius from circumference', 3.0),
  _circleMeasure(4, '둘레→지름', 'Diameter from circumference', 3.0),
  _circleMeasure(5, '반지름→넓이', 'Area from radius', 3.0),
  _circleMeasure(6, '지름→넓이', 'Area from diameter', 3.0),
  _circleMeasure(7, '넓이→반지름', 'Radius from area', 3.0),
  _circleMeasure(8, '넓이→지름', 'Diameter from area', 3.0),
  _circleMeasure(9, '문장제: 길이→둘레·넓이', 'Word: lengths to measure', 3.0),
  _circleMeasure(10, '문장제: 둘레·넓이→길이', 'Word: measure to length', 3.0),
  _circleMeasure(11, '원주율의 뜻', 'Meaning of pi', 6.0),
];

SkillLevelDefinition _solidMeasure(
  int n,
  String ko,
  String en,
  double sTime,
) {
  return SkillLevelDefinition(
    tab: MathSkillTab.geometry,
    id: 'E-SOL-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.measurement,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.elementary,
    sGradeSeconds: sTime,
    implemented: true,
  );
}

/// 초등 도형 — 겉넓이·입체 세분화 (부피 → 겉넓이 → 역산·문장제)
final elementarySolidMeasureLevels = <SkillLevelDefinition>[
  _solidMeasure(1, '직육면체 부피', 'Rectangular prism volume', 6.5),
  _solidMeasure(2, '정육면체 부피', 'Cube volume', 5.5),
  _solidMeasure(3, '부피·겉넓이 개념', 'Volume and surface area concepts', 7.0),
  _solidMeasure(4, '원기둥 부피', 'Cylinder volume', 7.0),
  _solidMeasure(5, '부피→빠진 한 변', 'Missing dimension from volume', 7.0),
  _solidMeasure(6, '정육면체 겉넓이', 'Cube surface area', 6.5),
  _solidMeasure(7, '직육면체 겉넓이', 'Rectangular prism surface area', 7.0),
  _solidMeasure(8, '원기둥 겉넓이', 'Cylinder surface area', 7.5),
  _solidMeasure(9, '겉넓이→한 변', 'Side from surface area', 7.5),
  _solidMeasure(10, '문장제: 부피', 'Word: volume', 7.5),
  _solidMeasure(11, '문장제: 겉넓이', 'Word: surface area', 8.0),
  _solidMeasure(12, '문장제: 부피·겉넓이 혼합', 'Word: volume and surface area', 8.0),
  _solidMeasure(13, '직육면체 구성요소·겨냥도', 'Cuboid parts', 6.5),
  _solidMeasure(14, '직육면체 전개도', 'Cuboid nets', 6.5),
  _solidMeasure(15, '각기둥·각뿔', 'Prisms and pyramids', 6.5),
  _solidMeasure(16, '원기둥·원뿔·구', 'Cylinder, cone and sphere', 6.5),
  _solidMeasure(17, '쌓기나무', 'Stacked cubes', 6.5),
  _solidMeasure(18, '부피 단위', 'Volume units', 6.5),
];

final elementaryGeometryMeasureLevels = <SkillLevelDefinition>[
  ...elementaryQuadrilateralMeasureLevels,
  ...elementaryTriangleMeasureLevels,
  ...elementaryCircleMeasureLevels,
  ...elementarySolidMeasureLevels,
];
