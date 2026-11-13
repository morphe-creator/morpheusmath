import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

const _sampleCount = 10;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('초등 문제 생성 품질 요약', () {
    final generator = MathProblemGenerator();
    final levels = allSkillLevels
        .where((level) => level.gradeBand == GradeBand.elementary)
        .toList();
    var empty = 0;
    var blankLineProblems = 0;
    for (final level in levels) {
      final problems = generator.generate(level.id, _sampleCount);
      if (problems.isEmpty) empty++;
      var blankLines = 0;
      for (final problem in problems) {
        if (problem.question.contains('\n\n')) blankLines++;
      }
      blankLineProblems += blankLines;
    }

    expect(levels, isNotEmpty);
    expect(empty, 0);
    expect(blankLineProblems, 0);
  });
}
