import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

double completionAll(
  Iterable<SkillLevelDefinition> levels,
  Set<String> cleared,
) => _completionRate(levels.where((level) => level.implemented), cleared);

double completionBasic(
  Iterable<SkillLevelDefinition> levels,
  Set<String> cleared,
) => _completionRate(
  levels.where((level) => level.implemented && !level.isAdvanced),
  cleared,
);

double _completionRate(
  Iterable<SkillLevelDefinition> levels,
  Set<String> cleared,
) {
  final eligible = levels.toList(growable: false);
  if (eligible.isEmpty) return 0;
  final completed = eligible
      .where((level) => cleared.contains(level.id))
      .length;
  return completed / eligible.length;
}
