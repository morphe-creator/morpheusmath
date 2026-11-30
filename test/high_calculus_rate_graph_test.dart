import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

void main() {
  List<String> options(String question) => RegExp(r'^\d+\.\s+(.+)$', multiLine: true)
      .allMatches(question)
      .map((m) => m.group(1)!.trim())
      .toList();

  test('H-DER-18/19 are placed and theory pages are available', () {
    final levels = levelsForTabAndBand(MathSkillTab.calculus, GradeBand.high);
    final ids = levels.map((level) => level.id).toList();
    expect(ids.indexOf('H-DER-17'), lessThan(ids.indexOf('H-DER-18')));
    expect(ids.indexOf('H-DER-18'), lessThan(ids.indexOf('H-DER-04')));
    expect(ids.indexOf('H-DER-15'), lessThan(ids.indexOf('H-DER-19')));
    expect(ids.indexOf('H-DER-19'), lessThan(ids.indexOf('H-DER-06')));
    expect(
      HighCalculusDerivativeTheoryPages.pagesFor('H-DER-18').length,
      greaterThanOrEqualTo(6),
    );
    expect(
      HighCalculusDerivativeTheoryPages.pagesFor('H-DER-19').length,
      greaterThanOrEqualTo(6),
    );
  });

  test('H-DER-18 graph problems are formula-hidden and varied', () {
    final generator = HighCalculusProblemGenerator();
    final problems = generator.generate('H-DER-18', 60);
    expect(problems.length, 60);
    final kinds = <String>{};
    final answerPositions = <int>{};
    for (final problem in problems) {
      final extras = problem.geometryExtras;
      expect(extras?.kind, GeometryDiagramKind.rateCompareGraph);
      expect(extras?.rateGraph, isNotNull);
      final opts = options(problem.question);
      expect(opts.length, 5, reason: problem.question);
      expect(opts.toSet().length, 5, reason: problem.question);
      final answerIndex = int.parse(problem.answer);
      expect(answerIndex, inInclusiveRange(1, 5));
      expect(opts[answerIndex - 1], isNotEmpty);
      answerPositions.add(answerIndex);
      expect(problem.question.contains('x²'), isFalse);
      expect(problem.question.contains('x³'), isFalse);
      expect(problem.question.contains('3.14'), isFalse);
      final q = problem.question;
      if (q.contains('원점 기준')) kinds.add('A');
      if (q.contains('평균변화율과')) kinds.add('B');
      if (q.contains('기준선 y=x')) kinds.add('C');
      if (q.contains('순간변화율')) kinds.add('D');
      if (q.contains('접선 기울기와')) kinds.add('E');
      if (q.contains('순간변화율을 나타내는')) kinds.add('F');
      if (q.contains('두 곡선')) kinds.add('G');
      if (q.contains('a·f(a)')) kinds.add('H');
      if (problem.question.contains('/')) {
        expect(problem.question.contains(')/('), isTrue, reason: problem.question);
      }
    }
    expect(kinds, containsAll(<String>['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']));
    expect(answerPositions.length, greaterThanOrEqualTo(4));
  });

  test('H-DER-19는 신판 네 변화율 비교 유형을 고르게 사용한다', () {
    final generator = MathProblemGenerator();
    final problems = generator.generate('H-DER-19', 40);
    final types = <String>{};
    for (final problem in problems) {
      final opts = options(problem.question);
      expect(opts.length, 5, reason: problem.question);
      expect(opts.toSet().length, 5, reason: problem.question);
      final answerIndex = int.parse(problem.answer);
      expect(answerIndex, inInclusiveRange(1, 5));
      types.add(problem.practiceTypeId!);
      expect(problem.explanation, isNotEmpty);
    }
    expect(types, {
      'd18_claim_range',
      'd18_guarantee',
      'd18_sign_combo',
      'd18_tangent_intercept',
    });
  });

  test('MathProblemGenerator routes H-DER-18/19', () {
    final generator = MathProblemGenerator();
    expect(generator.generate('H-DER-18', 3).length, 3);
    expect(generator.generate('H-DER-19', 3).length, 3);
  });
}
