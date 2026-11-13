import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_levels.dart';
import 'package:morpheusmath/features/math_training/domain/equation_skill_tree.dart';

void main() {
  test('linear equation tree shows sequential Lv1..18', () {
    final byId = {
      for (final l in middleEquationSkillLevels)
        if (l.id.startsWith('M-EQ-')) l.id: l,
    };
    final section = equationSkillTreeSections.firstWhere(
      (s) => s.branch == EquationSkillBranch.linearEquation,
    );

    expect(section.levelIds.length, 18);
    for (var i = 0; i < section.levelIds.length; i++) {
      final id = section.levelIds[i];
      final level = byId[id];
      expect(level, isNotNull, reason: id);
      expect(level!.levelNumber, i + 1,
          reason: 'position $i id=$id title=${level.titleKo}');
    }
  });

  test('linear equation display numbers are unique 1..18', () {
    final nums = middleEquationSkillLevels
        .where((l) => l.id.startsWith('M-EQ-'))
        .map((l) => l.levelNumber)
        .toList()
      ..sort();
    expect(nums, List.generate(18, (i) => i + 1));
  });
}
