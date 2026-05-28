import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

class MultiplicationProblemGenerator {
  MultiplicationProblemGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    final table = int.tryParse(levelId.replaceFirst('mul_', ''));
    if (table == null || table < 2 || table > 20) return [];

    final problems = <MathProblem>[];
    String? lastQuestion;
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final b = _random.nextInt(9) + 1;
      final question = '$table × $b = ';
      if (question == lastQuestion) continue;
      final product = table * b;
      final repeated = List.filled(b, table).join('+');
      problems.add(
        MathProblem(
          question: question,
          answer: '$product',
          explanation: '$table×$b = $repeated = $product',
        ),
      );
      lastQuestion = question;
    }
    return problems;
  }
}

class MultiplicationExplanationBuilder {
  static String repeatedAddition(int a, int b) {
    return List.filled(b, a).join('+');
  }
}
