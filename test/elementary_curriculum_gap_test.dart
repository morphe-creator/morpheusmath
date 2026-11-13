import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/elementary_curriculum_gap_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_curriculum_gap_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';

void main() {
  test('curriculum gap levels are registered in allSkillLevels', () {
    final ids = elementaryCurriculumGapLevels.map((l) => l.id).toSet();
    expect(ids.length, elementaryCurriculumGapLevels.length);
    for (final id in ids) {
      expect(findSkillLevel(id), isNotNull, reason: 'missing $id');
    }
  });

  test('curriculum gap generator produces non-empty problems for all levels', () {
    final gen = ElementaryCurriculumGapGenerator();
    for (final level in elementaryCurriculumGapLevels) {
      final problems = gen.generate(level.id, 8);
      expect(problems.length, 8, reason: level.id);
      for (final p in problems) {
        expect(p.question.trim(), isNotEmpty, reason: level.id);
        expect(p.answer.trim(), isNotEmpty, reason: level.id);
        expect(p.explanation.trim(), isNotEmpty, reason: level.id);
      }
    }
  });

  test('round / mix sample sanity', () {
    final gen = ElementaryCurriculumGapGenerator();
    final rnd = gen.generate('E-RND-04', 20);
    expect(rnd.every((p) => int.tryParse(p.answer) != null), isTrue);

    final mix = gen.generate('E-MIX-01', 20);
    expect(mix.every((p) => int.tryParse(p.answer) != null), isTrue);
  });
}
