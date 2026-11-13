import 'dart:math';

import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_blueprint.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

typedef DiagnosticProblemFactory = Future<List<MathProblem>> Function(
  String levelId,
  int count,
);

class MathDiagnosticPreparedItem {
  const MathDiagnosticPreparedItem({
    required this.assignment,
    required this.problem,
  });

  final MathDiagnosticAssignment assignment;
  final MathProblem problem;

  String get levelId => assignment.levelId;
  bool get speedBlock => assignment.speedBlock;
}

String diagnosticItemKey(MathProblem problem) {
  final q = problem.question.replaceAll(RegExp(r'\s+'), '');
  final a = problem.answer.replaceAll(RegExp(r'\s+'), '');
  return '$q|$a';
}

/// 단원마다 4문항을 만든 뒤, 아직 안 나온 유형·지문을 우선해 1개를 고른다.
Future<List<MathDiagnosticPreparedItem>> buildDiagnosticItems({
  required List<MathDiagnosticAssignment> assignments,
  required DiagnosticProblemFactory generate,
  Random? random,
}) async {
  final rng = random ?? Random();
  final usedKeys = <String>{};
  final usedTypes = <String>{};
  final out = <MathDiagnosticPreparedItem>[];

  for (final assignment in assignments) {
    List<MathProblem> generated = const [];
    try {
      generated = await generate(assignment.levelId, 4);
    } catch (_) {
      generated = const [];
    }
    if (generated.isEmpty) continue;
    final unusedType = [
      for (final p in generated)
        if (p.practiceTypeId != null &&
            p.practiceTypeId!.isNotEmpty &&
            !usedTypes.contains(p.practiceTypeId))
          p,
    ];
    final unusedKey = [
      for (final p in generated)
        if (!usedKeys.contains(diagnosticItemKey(p))) p,
    ];
    final pool = unusedType.isNotEmpty
        ? unusedType
        : (unusedKey.isNotEmpty ? unusedKey : generated);
    final chosen = pool[rng.nextInt(pool.length)];
    usedKeys.add(diagnosticItemKey(chosen));
    if (chosen.practiceTypeId != null && chosen.practiceTypeId!.isNotEmpty) {
      usedTypes.add(chosen.practiceTypeId!);
    }
    out.add(MathDiagnosticPreparedItem(assignment: assignment, problem: chosen));
  }
  return out;
}
