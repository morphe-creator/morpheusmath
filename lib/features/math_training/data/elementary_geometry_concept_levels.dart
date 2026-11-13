import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _conceptLevel(
  String id,
  int number,
  String titleKo,
  String titleEn,
  double seconds,
) => SkillLevelDefinition(
  id: id,
  tab: MathSkillTab.geometry,
  category: OperationCategory.measurement,
  levelNumber: number,
  titleKo: titleKo,
  titleEn: titleEn,
  gradeBand: GradeBand.elementary,
  sGradeSeconds: seconds,
  implemented: true,
);

/// 초등 도형·측정 보수 지침으로 추가한 개념·분류 레벨.
final elementaryGeometryConceptLevels = <SkillLevelDefinition>[
  _conceptLevel('E-SHP-01', 1, '1~2학년 모양 찾기', 'Shapes around us', 5.0),
  _conceptLevel('E-CMP-01', 2, '1~2학년 양의 비교', 'Compare quantities', 5.0),
  _conceptLevel('E-SYM-01', 1, '합동', 'Congruence', 6.0),
  _conceptLevel('E-SYM-02', 2, '선대칭도형', 'Line symmetry', 6.0),
  _conceptLevel('E-SYM-03', 3, '점대칭도형', 'Point symmetry', 6.0),
];
