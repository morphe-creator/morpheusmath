import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('초등 30문항 중복 후보를 분류한다', () {
    final generator = MathProblemGenerator();
    final candidates = <String>[];
    for (final level in allSkillLevels.where(
      (level) => level.gradeBand == GradeBand.elementary,
    )) {
      final problems = generator.generate(level.id, 30);
      final unique = problems
          .map((p) => '${p.question}\u241E${p.answer}\u241E${p.explanation}')
          .toSet()
          .length;
      if (unique < 15 && !_isFinitePractice(level.id)) {
        candidates.add('${level.id}: $unique/30');
      }
    }
    expect(candidates, isEmpty);
  });
}

bool _isFinitePractice(String id) {
  if (id == 'add_01' ||
      id == 'add_02' ||
      id == 'sub_01' ||
      id == 'E-EQ-05' ||
      id == 'E-EQ-06' ||
      id == 'E-EQ-07' ||
      id == 'E-EQ-08' ||
      id == 'E-EQ-09' ||
      id == 'E-GEO-02' ||
      id == 'E-NUM-04' ||
      id == 'E-NUM-05') {
    return true;
  }
  if (id.startsWith('mul_') || id.startsWith('div_')) {
    if (id.startsWith('div_adv_')) return false;
    final table = int.tryParse(id.replaceFirst(RegExp(r'^(?:mul|div)_'), ''));
    return table != null && table >= 2 && table <= 20;
  }
  return false;
}
