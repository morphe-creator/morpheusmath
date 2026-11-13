import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 수학고등학습소. 고난도 대단원 단위.
/// 연산학습소 트리에는 넣지 않는다. 한 노드가 단원 전체를 넓게 다룬다.
SkillLevelDefinition _adv(
  String id,
  MathSkillTab tab,
  OperationCategory category,
  int levelNumber,
  String ko,
  String en,
) {
  return SkillLevelDefinition(
    tab: tab,
    id: id,
    category: category,
    levelNumber: levelNumber,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.high,
    sGradeSeconds: 18,
    gradeStepSeconds: 4,
    lockGradeStepSeconds: true,
    implemented: true,
  );
}

final advancedAcademySkillLevels = <SkillLevelDefinition>[
  // 수와 식
  _adv('ADV-NUM-01', MathSkillTab.numbersAndExpressions,
      OperationCategory.divisorMultiple, 1, '중1 · 소인수분해 고난도', 'G7 primes & GCD/LCM'),
  _adv('ADV-NUM-02', MathSkillTab.numbersAndExpressions,
      OperationCategory.divisorMultiple, 2, '중1 · 정수와 유리수 고난도', 'G7 integers & rationals'),
  _adv('ADV-NUM-03', MathSkillTab.numbersAndExpressions,
      OperationCategory.divisorMultiple, 3, '중2 · 수와 식 고난도', 'G8 number & expressions'),
  _adv('ADV-NUM-04', MathSkillTab.numbersAndExpressions,
      OperationCategory.divisorMultiple, 4, '중3 · 실수와 그 연산 고난도', 'G9 real numbers'),
  // 방정식
  _adv('ADV-EQ-01', MathSkillTab.equations, OperationCategory.systemEquation, 1,
      '중2 · 부등식과 연립방정식 고난도', 'G8 ineq & systems'),
  _adv('ADV-EQ-02', MathSkillTab.equations, OperationCategory.systemEquation, 2,
      '중3 · 이차방정식 고난도', 'G9 quadratic equations'),
  // 함수
  _adv('ADV-FN-01', MathSkillTab.functions, OperationCategory.linearFunction, 1,
      '중1 · 좌표평면과 그래프 고난도', 'G7 coordinates & graphs'),
  _adv('ADV-FN-02', MathSkillTab.functions, OperationCategory.linearFunction, 2,
      '중2 · 함수 고난도', 'G8 functions'),
  _adv('ADV-FN-03', MathSkillTab.functions, OperationCategory.linearFunction, 3,
      '중3 · 이차함수 고난도', 'G9 quadratic functions'),
  // 도형
  _adv('ADV-GEO-01', MathSkillTab.geometry, OperationCategory.solidGeometry, 1,
      '중1 · 기본 도형 고난도', 'G7 basic figures'),
  _adv('ADV-GEO-02', MathSkillTab.geometry, OperationCategory.solidGeometry, 2,
      '중1 · 평면도형과 입체도형 고난도', 'G7 plane & solid'),
  _adv('ADV-GEO-03', MathSkillTab.geometry, OperationCategory.solidGeometry, 3,
      '중2 · 삼각형의 성질 고난도', 'G8 triangle properties'),
  _adv('ADV-GEO-04', MathSkillTab.geometry, OperationCategory.solidGeometry, 4,
      '중2 · 사각형의 성질 고난도', 'G8 quadrilaterals'),
  _adv('ADV-GEO-05', MathSkillTab.geometry, OperationCategory.solidGeometry, 5,
      '중2 · 닮음과 피타고라스 정리 고난도', 'G8 similarity & Pythagoras'),
  _adv('ADV-GEO-06', MathSkillTab.geometry, OperationCategory.solidGeometry, 6,
      '중3 · 삼각비 고난도', 'G9 trigonometry ratios'),
  _adv('ADV-GEO-07', MathSkillTab.geometry, OperationCategory.solidGeometry, 7,
      '중3 · 원의 성질 고난도', 'G9 circle properties'),
  // 확률·통계
  _adv('ADV-ST-01', MathSkillTab.probability, OperationCategory.statistics, 1,
      '중1 · 통계 고난도', 'G7 statistics'),
  _adv('ADV-ST-02', MathSkillTab.probability, OperationCategory.statistics, 2,
      '중2 · 확률 고난도', 'G8 probability'),
  _adv('ADV-ST-03', MathSkillTab.probability, OperationCategory.statistics, 3,
      '중3 · 통계 고난도', 'G9 statistics'),
];
