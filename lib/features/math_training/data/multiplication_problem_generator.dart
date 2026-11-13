import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/times_table_config.dart';

class MultiplicationProblemGenerator {
  MultiplicationProblemGenerator({Random? random})
    : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    final table = int.tryParse(levelId.replaceFirst('mul_', ''));
    if (table == null ||
        table < TimesTableConfig.minTable ||
        table > TimesTableConfig.maxTable) {
      return [];
    }

    final problems = <MathProblem>[];
    final maxMultiplier = TimesTableConfig.multiplierCount(table);
    var pending = <int>[];
    var lastMultiplier = 0;
    while (problems.length < count) {
      if (pending.isEmpty) {
        pending = List.generate(maxMultiplier, (index) => index + 1)
          ..shuffle(_random);
        // 바퀴가 바뀌는 순간에도 같은 배수가 이어지지 않게 합니다.
        if (pending.length > 1 && pending.first == lastMultiplier) {
          final swap = pending[0];
          pending[0] = pending[1];
          pending[1] = swap;
        }
      }
      final b = pending.removeAt(0);
      final product = table * b;
      final repeated = List.filled(b, table).join(' + ');
      problems.add(
        MathProblem(
          question: '$table × $b = ',
          answer: '$product',
          explanation: '$table × $b = $repeated = $product',
        ),
      );
      lastMultiplier = b;
    }
    return problems;
  }
}

class MultiplicationExplanationBuilder {
  static String repeatedAddition(int a, int b) {
    return List.filled(b, a).join(' + ');
  }
}
