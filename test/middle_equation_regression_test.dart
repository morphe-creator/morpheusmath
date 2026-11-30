import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';

List<String> _options(String question) => question
    .split('\n')
    .skip(1)
    .map((line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), ''))
    .toList();

String _correctOption(String question, String answer) {
  final options = _options(question);
  return options[int.parse(answer) - 1];
}

void main() {
  test('M-INEQ-11 fraction inequality answer is mathematically correct', () {
    final problems = MiddleEquationGenerator().generate('M-INEQ-11', 50);

    for (final problem in problems) {
      final correct = _correctOption(problem.question, problem.answer);
      expect(correct, contains('x ≥'), reason: problem.question);
    }
  });

  test('M-QUAD-12 parameter questions have four distinct choices', () {
    final problems = MiddleEquationGenerator().generate('M-QUAD-12', 80);

    for (final problem in problems) {
      final options = _options(problem.question);
      expect(options.length, 4, reason: problem.question);
      expect(options.toSet().length, 4, reason: problem.question);
    }
  });

  test('M-QUAD-14 area answer is a valid side length', () {
    final problems = MiddleEquationGenerator().generate('M-QUAD-14', 40);

    for (final problem in problems) {
      final match = RegExp(r'세로보다 (\d+)cm 긴.*넓이가 (\d+)cm²').firstMatch(
        problem.question,
      );
      expect(match, isNotNull, reason: problem.question);
      final diff = int.parse(match!.group(1)!);
      final area = int.parse(match.group(2)!);
      final correct = _correctOption(problem.question, problem.answer);
      final side = int.parse(correct.replaceAll('cm', ''));
      expect(side * (side + diff), area, reason: problem.question);
    }
  });

  test('M-QUAD-17 consecutive-number answer matches the product', () {
    final problems = MiddleEquationGenerator().generate('M-QUAD-17', 40);

    for (final problem in problems) {
      final product = int.parse(
        RegExp(r'곱이 (\d+)(?:입니다|이야|야)').firstMatch(problem.question)!.group(1)!,
      );
      final correct = _correctOption(problem.question, problem.answer);
      final pair = RegExp(r'(-?\d+),\s*(-?\d+)').firstMatch(correct.replaceAll('−', '-'))!;
      final a = int.parse(pair.group(1)!);
      final b = int.parse(pair.group(2)!);
      expect(a * b, product, reason: problem.question);
      expect((a - b).abs(), 1, reason: problem.question);
    }
  });

  test('middle equation placement is separated by grade and unit', () {
    expect(curriculumPlacementFor('M-EQ-01')!.course, '중1 수학');
    expect(curriculumPlacementFor('M-EQ-08')!.unit, '연립일차방정식');
    expect(curriculumPlacementFor('M-INEQ-01')!.course, '중2 수학');
    expect(curriculumPlacementFor('M-QUAD-01')!.course, '중3 수학');
    expect(curriculumPlacementFor('M-EQ-07')!.note, contains('분모'));
    for (final id in ['M-EQ-07', 'M-EQ-18', 'M-INEQ-18', 'M-INEQ-19']) {
      final placement = curriculumPlacementFor(id)!;
      expect(placement.unit, isNot(contains('심화')), reason: id);
      expect(placement.note ?? '', isNot(contains('심화')), reason: id);
    }
    for (final id in ['M-EQ-12', 'M-EQ-13', 'M-EQ-14', 'M-EQ-15']) {
      expect(curriculumPlacementFor(id)!.course, '중1 수학', reason: id);
    }
    expect(curriculumPlacementFor('M-EQ-13')!.unit, '일차방정식의 활용');
    expect(curriculumPlacementFor('M-EQ-15')!.unit, '일차방정식의 활용');

    final m1Lanes = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term1,
    );
    final linear = m1Lanes.firstWhere((lane) => lane.title == '일차방정식');
    expect(linear.levelIds, containsAll(['M-EQ-12', 'M-EQ-14']));
    // 2026-11-13: 「일차방정식의 활용」 줄은 일차방정식 줄 끝에 이어 붙였다(5줄 제한).
    expect(linear.levelIds.sublist(linear.levelIds.length - 2), [
      'M-EQ-13',
      'M-EQ-15',
    ]);
    expect(m1Lanes.where((lane) => lane.title == '일차방정식의 활용'), isEmpty);

    final lanes = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle2Term1,
    );
    final system = lanes.firstWhere((lane) => lane.title == '연립일차방정식');
    expect(system.levelIds, containsAll(['M-EQ-08', 'M-EQ-16', 'M-EQ-17']));
    expect(system.levelIds, isNot(contains('M-EQ-15')));
    for (final lane in lanes) {
      expect(lane.title, isNot(contains('심화')));
      for (final id in ['M-EQ-12', 'M-EQ-13', 'M-EQ-14', 'M-EQ-15']) {
        expect(lane.levelIds, isNot(contains(id)), reason: lane.title);
      }
    }
  });
}
