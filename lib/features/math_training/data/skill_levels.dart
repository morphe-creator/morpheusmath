import 'package:morpheusmath/features/math_training/data/addition_levels.dart';
import 'package:morpheusmath/features/math_training/data/division_levels.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_probability_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/data/multiplication_levels.dart';
import 'package:morpheusmath/features/math_training/data/subtraction_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 초등 수와식: 덧셈 → 뺄셈 → 곱셈 → 나눗셈
final elementaryNumbersSkillLevels = [
  ...additionSkillLevels,
  ...subtractionSkillLevels,
  ...multiplicationSkillLevels,
  ...divisionSkillLevels,
];

/// 전체 스킬트리 레벨
final allSkillLevels = [
  ...elementaryNumbersSkillLevels,
  ...middleNumberSkillLevels,
  ...middleEquationSkillLevels,
  ...middleGeometrySkillLevels,
  ...highProbabilitySkillLevels,
  ...highPermutationSkillLevels,
  ...highFunctionSkillLevels,
  ...arithmeticSequenceSkillLevels,
];

@Deprecated('Use elementaryNumbersSkillLevels or levelsForTab instead')
final numbersSkillTreeLevels = elementaryNumbersSkillLevels;

List<SkillLevelDefinition> levelsForTab(MathSkillTab tab) =>
    allSkillLevels.where((l) => l.tab == tab).toList();

List<SkillLevelDefinition> elementaryLevelsForTab(MathSkillTab tab) =>
    levelsForTab(tab).where((l) => l.gradeBand == GradeBand.elementary).toList();

List<SkillLevelDefinition> middleLevelsForTab(MathSkillTab tab) =>
    levelsForTab(tab).where((l) => l.gradeBand == GradeBand.middle).toList();

SkillLevelDefinition? findSkillLevel(String id) {
  for (final level in allSkillLevels) {
    if (level.id == id) return level;
  }
  return null;
}

int indexOfGradeBandStart(GradeBand band) {
  return allSkillLevels.indexWhere((l) => l.gradeBand == band);
}

int indexOfCategoryStart(OperationCategory category) {
  return allSkillLevels.indexWhere((l) => l.category == category);
}

String categoryLabelKo(OperationCategory category) => switch (category) {
  OperationCategory.addition => '덧셈',
  OperationCategory.subtraction => '뺄셈',
  OperationCategory.multiplication => '곱셈',
  OperationCategory.division => '나눗셈',
  OperationCategory.exponents => '지수법칙',
  OperationCategory.basicEquation => '기초 방정식',
  OperationCategory.distributiveEquation => '분배·분수',
  OperationCategory.fractionEquation => '분수식',
  OperationCategory.systemEquation => '연립방정식',
  OperationCategory.countingPrinciple => '합·곱의 법칙',
  OperationCategory.permutation => '순열',
  OperationCategory.coordinatePlane => '좌표평면',
  OperationCategory.linearFunction => '일차함수',
  OperationCategory.arithmeticSequence => '등차수열',
  OperationCategory.lineSegmentRay => '선분·반직선·직선',
  OperationCategory.segmentDistance => '두 점 거리',
  OperationCategory.verticalAngles => '맞꼭지각',
  OperationCategory.pointLinePlane => '점·직선·평면',
  OperationCategory.parallelAngles => '평행과 각',
  OperationCategory.triangleCongruence => '합동조건',
};

String categoryLabelEn(OperationCategory category) => switch (category) {
  OperationCategory.addition => 'Addition',
  OperationCategory.subtraction => 'Subtraction',
  OperationCategory.multiplication => 'Multiplication',
  OperationCategory.division => 'Division',
  OperationCategory.exponents => 'Exponents',
  OperationCategory.basicEquation => 'Basic equations',
  OperationCategory.distributiveEquation => 'Distributive',
  OperationCategory.fractionEquation => 'Fraction equations',
  OperationCategory.systemEquation => 'Systems',
  OperationCategory.countingPrinciple => 'Counting rules',
  OperationCategory.permutation => 'Permutation',
  OperationCategory.coordinatePlane => 'Coordinate plane',
  OperationCategory.linearFunction => 'Linear functions',
  OperationCategory.arithmeticSequence => 'Arithmetic sequences',
  OperationCategory.lineSegmentRay => 'Segment, ray, line',
  OperationCategory.segmentDistance => 'Distance',
  OperationCategory.verticalAngles => 'Vertical angles',
  OperationCategory.pointLinePlane => 'Points & planes',
  OperationCategory.parallelAngles => 'Parallel angles',
  OperationCategory.triangleCongruence => 'Congruence',
};

List<SkillLevelDefinition> levelsForTabAndBand(
  MathSkillTab tab,
  GradeBand band,
) =>
    levelsForTab(tab).where((l) => l.gradeBand == band).toList();

List<SkillLevelDefinition> highLevelsForTab(MathSkillTab tab) =>
    levelsForTab(tab).where((l) => l.gradeBand == GradeBand.high).toList();

/// 수와식 탭 연산 선택 (덧셈·뺄셈·곱셈·나눗셈)
const numbersOperationCategories = [
  OperationCategory.addition,
  OperationCategory.subtraction,
  OperationCategory.multiplication,
  OperationCategory.division,
];

/// 확률 탭: 합·곱의 법칙 → 순열
const probabilityOperationCategories = [
  OperationCategory.countingPrinciple,
  OperationCategory.permutation,
];

const functionOperationCategories = [
  OperationCategory.coordinatePlane,
  OperationCategory.linearFunction,
];

const sequenceOperationCategories = [
  OperationCategory.arithmeticSequence,
];

List<OperationCategory> categoriesInLevels(List<SkillLevelDefinition> levels) {
  final seen = <OperationCategory>{};
  final result = <OperationCategory>[];
  for (final level in levels) {
    if (seen.add(level.category)) {
      result.add(level.category);
    }
  }
  return result;
}
