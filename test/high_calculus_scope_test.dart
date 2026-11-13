import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_find_bank.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

void main() {
  test('몫·합성 미분의 고2·고3 범위를 분리한다', () {
    final h2Quotient = highCalculusSkillLevels.firstWhere(
      (level) => level.id == 'H-DER-06',
    );
    final h3Quotient = highCalculusSkillLevels.firstWhere(
      (level) => level.id == 'H-DER-06-H3',
    );
    final h2Chain = highCalculusSkillLevels.firstWhere(
      (level) => level.id == 'H-DER-07',
    );
    final h3Chain = highCalculusSkillLevels.firstWhere(
      (level) => level.id == 'H-DER-07-H3',
    );

    expect(h2Quotient.highCourseScope, HighCourseScope.high2);
    expect(h3Quotient.highCourseScope, HighCourseScope.high3);
    expect(h2Chain.highCourseScope, HighCourseScope.high2);
    expect(h3Chain.highCourseScope, HighCourseScope.high3);
  });

  test('고2 몫의 미분 문제에는 유리식 계산이 없다', () {
    final generator = HighCalculusProblemGenerator();
    final h2 = generator.generate('H-DER-06', 20);
    final h3 = generator.generate('H-DER-06-H3', 20);

    expect(h2.length, 20);
    expect(h2.every((problem) => !problem.question.contains('f(x)=')), isTrue);
    expect(h3.any((problem) => problem.question.contains('f(x)=')), isTrue);
    expect(
      HighCalculusDerivativeFindBank.der06High3.length,
      greaterThanOrEqualTo(40),
    );
  });

  test('고3 합성함수 확장은 유리·무리 합성 예를 포함한다', () {
    final pages = HighCalculusDerivativeTheoryPages.pagesFor('H-DER-07-H3').join();
    final problems = HighCalculusProblemGenerator().generate('H-DER-07-H3', 20);

    expect(HighCalculusDerivativeTheoryPages.hasTheory('H-DER-07-H3'), isTrue);
    expect(pages.contains('유리식'), isTrue);
    expect(pages.contains('무리식'), isTrue);
    expect(problems.any((problem) => problem.question.contains('√')), isTrue);
  });

  test('미적분 진도 트리에서 고2·고3 미분 행이 나뉜다', () {
    final lanes = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.calculus,
    );
    final h2Lane = lanes.firstWhere((lane) => lane.title == '미분 · 고2 기본');
    final h3Lane = lanes.firstWhere((lane) => lane.title == '미분 · 고3 확장');

    expect(h2Lane.levelIds, contains('H-DER-06'));
    expect(h2Lane.levelIds, contains('H-DER-07'));
    expect(h2Lane.levelIds, isNot(contains('H-DER-06-H3')));
    expect(h3Lane.levelIds, containsAll(['H-DER-06-H3', 'H-DER-07-H3']));
    expect(h3Lane.levels.every((level) => level.tab == MathSkillTab.calculus), isTrue);
  });
}
