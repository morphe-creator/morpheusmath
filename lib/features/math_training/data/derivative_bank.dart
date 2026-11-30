import 'dart:math';

import 'package:morpheusmath/features/math_training/data/derivative_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_text_tidy.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 신판 미분 문제 조립기. 전체 모드는 유형을 고르게 섞고 선택 모드는
/// 선택한 유형 안에서 묻는 방식을 분산한다.
abstract final class DerivativeBank {
  static List<MathProblem> round({
    required String levelId,
    required int count,
    required String? typeId,
    required Random random,
  }) {
    if (!DerivativePractice.handlesLevel(levelId)) {
      throw StateError('신판 미분 은행에 등록되지 않은 레벨입니다: $levelId');
    }
    if (count <= 0) return const <MathProblem>[];
    final requested = DerivativePractice.parseTypeIds(typeId);
    final allTypes = DerivativePractice.typesFor(
      levelId,
    ).map((type) => type.id).toList(growable: false);
    final defaultTypes = DerivativePractice.defaultTypeIdsFor(levelId);
    final full = DerivativePractice.isFullSelection(levelId, requested);
    final selected = full
        ? defaultTypes
        : requested.where(allTypes.contains).toList();
    if (selected.isEmpty) return const <MathProblem>[];

    final queue = _typeQueue(
      ids: selected,
      count: count,
      random: random,
      full: full,
    );
    final usedStems = <String>{};
    final usedModes = <String, Set<String>>{};
    final out = <MathProblem>[];

    for (final id in queue) {
      final modes = usedModes.putIfAbsent(id, () => <String>{});
      final fixed = [
        for (final problem in DerivativeFixedP1.forLevel(levelId))
          if (problem.practiceTypeId == id)
            DerivativeTextTidy.problem(problem) ?? problem,
      ]..shuffle(random);
      final generated = DerivativeGeneratorsP1.generate(
        typeId: id,
        count: 24,
        random: random,
      );
      final pool = <MathProblem>[...fixed, ...generated];
      MathProblem? fallback;
      for (final problem in pool) {
        final stem = DerivativeGeneratorsP1.stemKey(problem.question);
        if (usedStems.contains(stem)) continue;
        final mode = DerivativeGeneratorsP1.askModeOf(problem.question);
        if (modes.contains(mode)) {
          fallback ??= problem;
          continue;
        }
        usedStems.add(stem);
        modes.add(mode);
        out.add(problem);
        fallback = null;
        break;
      }
      if (fallback != null) {
        usedStems.add(DerivativeGeneratorsP1.stemKey(fallback.question));
        out.add(fallback);
      }
    }
    return FunctionDefinitionBank.arrange(out, random);
  }

  static List<String> _typeQueue({
    required List<String> ids,
    required int count,
    required Random random,
    required bool full,
  }) {
    final shuffled = [...ids]..shuffle(random);
    if (full && count <= shuffled.length) return shuffled.take(count).toList();
    final base = count ~/ shuffled.length;
    final extra = count % shuffled.length;
    final remain = <String, int>{
      for (var i = 0; i < shuffled.length; i++)
        shuffled[i]: base + (i < extra ? 1 : 0),
    };
    final out = <String>[];
    var last = '';
    while (out.length < count) {
      var choices = [
        for (final entry in remain.entries)
          if (entry.value > 0 && entry.key != last) entry.key,
      ];
      if (choices.isEmpty) {
        choices = [
          for (final entry in remain.entries)
            if (entry.value > 0) entry.key,
        ];
      }
      if (choices.isEmpty) break;
      final picked = choices[random.nextInt(choices.length)];
      out.add(picked);
      remain[picked] = remain[picked]! - 1;
      last = picked;
    }
    return out;
  }
}
