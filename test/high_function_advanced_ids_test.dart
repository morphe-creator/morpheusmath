import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';

void main() {
  const advancedIds = <String>{
    'H-FN-23-1',
    'H-FN-24-1',
    'H-FN-24-2',
    'H-FN-25-1',
    'H-FN-25-2',
    'H-FN-27-1',
    'H-FN-28-1',
    'H-FN-29-1',
    'H-FN-53',
  };

  test('advanced IDs are additive and parents are explicit basic levels', () {
    final ids = highFunctionSkillLevels.map((level) => level.id).toList();
    expect(ids.toSet().length, ids.length, reason: '레벨 ID가 중복되면 안 된다.');
    expect(
      ids.every((id) => RegExp(r'^H-FN-\d{2}(?:-\d+)?$').hasMatch(id)),
      isTrue,
    );

    final basic = highFunctionSkillLevels
        .where((level) => !level.isAdvanced)
        .toList();
    expect(basic.length, 51, reason: '기존 기본 51칸은 그대로 유지해야 한다.');

    final advanced = highFunctionSkillLevels
        .where((level) => level.isAdvanced)
        .toList();
    expect(advanced.map((level) => level.id).toSet(), advancedIds);
    for (final level in highFunctionSkillLevels) {
      expect(level.isAdvanced, level.advancedOf != null, reason: level.id);
      if (!level.isAdvanced) continue;
      final parent = highFunctionSkillLevels.singleWhere(
        (candidate) => candidate.id == level.advancedOf,
      );
      expect(parent.isAdvanced, isFalse, reason: level.id);
      expect(
        level.id.split('-').take(2).join('-'),
        parent.id.split('-').take(2).join('-'),
        reason: level.id,
      );
      expect(
        curriculumPlacementFor(level.id)?.badgeLabel,
        curriculumPlacementFor(parent.id)?.badgeLabel,
        reason: level.id,
      );
    }
  });

  test('implemented advanced levels have complete theory and problems', () {
    final generator = MathProblemGenerator();
    for (final level in highFunctionSkillLevels.where(
      (level) => level.isAdvanced && level.implemented,
    )) {
      expect(HighFunctionTheoryPages.hasTheory(level.id), isTrue);
      expect(HighFunctionTheoryPages.titleFor(level.id), isNotEmpty);
      expect(HighFunctionTheoryPages.pagesFor(level.id), isNotEmpty);
      expect(
        HighFunctionTheoryPages.exampleTypes[level.id],
        isNotEmpty,
        reason: level.id,
      );

      final problems = generator.generate(level.id, 6);
      expect(problems.length, greaterThanOrEqualTo(4), reason: level.id);
      for (final problem in problems) {
        expect(problem.answer.trim(), isNotEmpty, reason: level.id);
        expect(problem.explanation.trim(), isNotEmpty, reason: level.id);
        expect(problem.explanation, isNot(contains('H-FN-')));
      }
      for (final page in HighFunctionTheoryPages.pagesFor(level.id)) {
        expect(page, isNot(contains('H-FN-')), reason: level.id);
      }
    }
  });

  test('unknown advanced ID never falls back to middle problems', () {
    final direct = HighFunctionProblemGenerator().generate('H-FN-99-1', 6);
    final routed = MathProblemGenerator().generate('H-FN-99-1', 6);
    expect(direct, isEmpty);
    expect(routed, isEmpty);
  });
}
