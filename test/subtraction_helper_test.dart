import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/subtraction_problem_generator.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/intermediate_helper_inputs.dart';

void main() {
  test('연속 뺄셈 도우미의 중간값과 최종값이 모두 같은 계산을 가리킨다', () {
    final generator = SubtractionProblemGenerator(random: Random(21));
    final problems = generator.generate('sub_03', 40);

    expect(problems, hasLength(40));
    for (final problem in problems) {
      final expression = RegExp(r'^(\d+) − (.+) = ').firstMatch(problem.question);
      expect(expression, isNotNull, reason: problem.question);
      final minuend = int.parse(expression!.group(1)!);
      final subtrahends = expression
          .group(2)!
          .split(' − ')
          .map(int.parse)
          .toList();
      var running = minuend;
      final expected = <String>[];
      for (final subtrahend in subtrahends) {
        running -= subtrahend;
        expected.add('$running');
      }

      expect(problem.answer, '$running');
      expect(
        problem.intermediateSteps.map((step) => step.expectedAnswer),
        expected,
      );

      final controllers = [
        for (final value in expected) TextEditingController(text: value),
      ];
      addTearDown(() {
        for (final controller in controllers) controller.dispose();
      });
      expect(
        validateIntermediateAnswers(
          steps: problem.intermediateSteps,
          controllers: controllers,
        ),
        isTrue,
      );
      controllers.first.text = '${int.parse(expected.first) + 1}';
      expect(
        validateIntermediateAnswers(
          steps: problem.intermediateSteps,
          controllers: controllers,
        ),
        isFalse,
      );
    }
  });
}
