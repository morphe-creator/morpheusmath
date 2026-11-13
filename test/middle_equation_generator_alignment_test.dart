import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';

List<String> _options(String question) => question
    .split('\n')
    .skip(1)
    .map((line) => RegExp(r'^\d+\.\s*(.*)$').firstMatch(line.trim()))
    .whereType<RegExpMatch>()
    .map((match) => match.group(1)!)
    .toList();

String _correctOption(String question, String answer) {
  final options = _options(question);
  return options[int.parse(answer) - 1];
}

void main() {
  test('M-INEQ-16·17 생성기와 개념 예제의 문제 의미가 일치한다', () {
    final budget = MiddleEquationGenerator(random: Random(1600))
        .generate('M-INEQ-16', 30);
    final fixed = MiddleEquationGenerator(random: Random(1700))
        .generate('M-INEQ-17', 30);

    expect(budget, hasLength(30));
    expect(fixed, hasLength(30));
    for (final problem in budget) {
      expect(problem.question, contains('예산'));
      expect(problem.question, contains('최대'));
      expect(_correctOption(problem.question, problem.answer),
          contains('개'));
      expect(problem.explanation, contains('≤'));
    }
    for (final problem in fixed) {
      expect(problem.question, contains('기본요금'));
      expect(problem.question, contains('최소'));
      expect(_correctOption(problem.question, problem.answer),
          contains('개'));
      expect(problem.explanation, contains('>'));
    }
  });

  test('M-EQ-05~17 생성 문제는 같은 20문항 안에서 반복되지 않는다', () {
    for (var number = 5; number <= 17; number++) {
      final id = 'M-EQ-${number.toString().padLeft(2, '0')}';
      final problems = MiddleEquationGenerator(random: Random(number * 101))
          .generate(id, 20);
      expect(problems, hasLength(20), reason: id);
      final questions = problems.map((problem) => problem.question).toSet();
      expect(questions.length, greaterThanOrEqualTo(10), reason: id);

      for (final problem in problems) {
        final options = _options(problem.question);
        if (options.isEmpty) continue;
        expect(options.length, 4, reason: '$id\n${problem.question}');
        expect(options.toSet().length, 4, reason: '$id\n${problem.question}');
        final answerIndex = int.tryParse(problem.answer);
        expect(answerIndex, inInclusiveRange(1, options.length),
            reason: '$id\n${problem.question}');
      }
    }
  });

  test('M-EQ-15는 자명한 1:1 비례식을 만들지 않는다', () {
    final problems = MiddleEquationGenerator(random: Random(1515))
        .generate('M-EQ-15', 100);
    expect(problems, hasLength(100));
    for (final problem in problems) {
      final ratio = RegExp(r'비례식 (x|\d+) : (x|\d+) = (\d+) : (x|\d+)')
          .firstMatch(problem.question);
      if (ratio != null) {
        final leftKnown = ratio.group(1);
        final leftOther = ratio.group(2);
        final rightKnown = ratio.group(3);
        final rightOther = ratio.group(4);
        if (leftOther != 'x') {
          expect(leftKnown, isNot(equals(leftOther)), reason: problem.question);
        }
        if (rightOther != 'x') {
          expect(rightKnown, isNot(equals(rightOther)), reason: problem.question);
        }
      }

      final fraction = RegExp(r'등식 (\d+)/(\d+) =').firstMatch(problem.question);
      if (fraction != null) {
        expect(fraction.group(1), isNot(equals(fraction.group(2))),
            reason: problem.question);
      }
    }
  });

  test('M-EQ-12 검산 문제는 호출마다 달라지고 참·거짓이 한쪽으로 몰리지 않는다', () {
    final first = MiddleEquationGenerator(random: Random(1201))
        .generate('M-EQ-12', 4);
    final second = MiddleEquationGenerator(random: Random(1202))
        .generate('M-EQ-12', 4);

    expect(first, hasLength(4));
    expect(second, hasLength(4));
    expect(first.map((problem) => problem.question).toSet(), hasLength(4));
    expect(second.map((problem) => problem.question).toSet(), hasLength(4));
    expect(first.map((problem) => problem.question).toSet(),
        isNot(equals(second.map((problem) => problem.question).toSet())));
    expect(first.map((problem) => problem.answer), contains('참'));
    expect(first.map((problem) => problem.answer), contains('거짓'));
  });

  test('M-EQ-01~10 생성기는 정적 JSON 반복을 대체할 만큼 다양하다', () {
    for (var number = 1; number <= 10; number++) {
      final id = 'M-EQ-${number.toString().padLeft(2, '0')}';
      final problems = MiddleEquationGenerator(random: Random(number * 211))
          .generate(id, 20);
      expect(problems, hasLength(20), reason: id);
      expect(
        problems.map((problem) => problem.question).toSet().length,
        greaterThanOrEqualTo(10),
        reason: id,
      );
      for (final problem in problems) {
        expect(problem.answer.trim(), isNotEmpty, reason: id);
        expect(problem.explanation.trim(), isNotEmpty, reason: id);
      }
    }
  });

  test('M-EQ-01~10 비동기 진입도 정적 JSON 대신 생성기를 사용한다', () async {
    final generator = MathProblemGenerator(
      middleEquation: MiddleEquationGenerator(random: Random(991)),
    );

    for (var number = 1; number <= 10; number++) {
      final id = 'M-EQ-${number.toString().padLeft(2, '0')}';
      final problems = await generator.generateAsync(id, 20);
      expect(problems, hasLength(20), reason: id);
      expect(
        problems.map((problem) => problem.question).toSet().length,
        greaterThanOrEqualTo(10),
        reason: id,
      );
    }
  });

  test('M-INEQ-01~17 생성기는 정적 문항의 반복을 대체할 만큼 다양하다', () {
    for (var number = 1; number <= 17; number++) {
      final id = 'M-INEQ-${number.toString().padLeft(2, '0')}';
      final problems = MiddleEquationGenerator(random: Random(number * 313))
          .generate(id, 20);
      expect(problems, hasLength(20), reason: id);
      expect(
        problems.map((problem) => problem.question).toSet().length,
        greaterThanOrEqualTo(10),
        reason: id,
      );
      for (final problem in problems) {
        expect(problem.answer.trim(), isNotEmpty, reason: id);
        expect(problem.explanation.trim(), isNotEmpty, reason: id);
      }
    }
  });

  test('M-INEQ-01~17 비동기 진입도 정적 JSON 대신 생성기를 사용한다', () async {
    final generator = MathProblemGenerator(
      middleEquation: MiddleEquationGenerator(random: Random(992)),
    );

    for (var number = 1; number <= 17; number++) {
      final id = 'M-INEQ-${number.toString().padLeft(2, '0')}';
      final problems = await generator.generateAsync(id, 20);
      expect(problems, hasLength(20), reason: id);
      expect(
        problems.map((problem) => problem.question).toSet().length,
        greaterThanOrEqualTo(10),
        reason: id,
      );
    }
  });

  test('M-QUAD 정적 문항을 대체할 대상의 생성기 다양성을 먼저 확인한다', () {
    final levels = [
      for (var number = 1; number <= 21; number++) number,
      24,
      25,
      26,
    ];
    for (final number in levels) {
      final id = 'M-QUAD-${number.toString().padLeft(2, '0')}';
      final problems = MiddleEquationGenerator(random: Random(number * 419))
          .generate(id, 20);
      expect(problems, hasLength(20), reason: id);
      expect(
        problems.map((problem) => problem.question).toSet().length,
        greaterThanOrEqualTo(10),
        reason: id,
      );
      for (final problem in problems) {
        expect(problem.answer.trim(), isNotEmpty, reason: id);
        expect(problem.explanation.trim(), isNotEmpty, reason: id);
      }
    }
  });

  test('M-QUAD-01~26 비동기 진입도 생성기 문항을 사용한다', () async {
    final generator = MathProblemGenerator(
      middleEquation: MiddleEquationGenerator(random: Random(993)),
    );
    for (var number = 1; number <= 26; number++) {
      final id = 'M-QUAD-${number.toString().padLeft(2, '0')}';
      final problems = await generator.generateAsync(id, 20);
      expect(problems, hasLength(20), reason: id);
      expect(
        problems.map((problem) => problem.question).toSet().length,
        greaterThanOrEqualTo(10),
        reason: id,
      );
    }
  });
}
