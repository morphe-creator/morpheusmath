import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

void main() {
  test('중등 확률 19개 레벨은 한 세트에 20개 이상 서로 다른 문항을 만든다', () {
    for (var i = 1; i <= 19; i++) {
      final id = 'M-PR-${i.toString().padLeft(2, '0')}';
      final problems = MiddleProbabilityProblemGenerator(random: Random(20261027 + i))
          .generate(id, 20);
      expect(problems.length, 20, reason: id);
      expect(problems.map((p) => p.question).toSet().length, 20, reason: id);
      for (final problem in problems) {
        expect(problem.answer.trim(), isNotEmpty, reason: '$id: ${problem.question}');
        expect(problem.explanation.trim(), isNotEmpty, reason: '$id: ${problem.question}');
      }
    }
  });

  test('확률 응용 레벨은 서로 다른 상황 유형을 섞어 낸다', () {
    final all = <String>[];
    for (var seed = 1; seed <= 12; seed++) {
      final generator = MiddleProbabilityProblemGenerator(random: Random(seed));
      all.addAll(generator.generate('M-PR-08', 20).map((p) => p.question));
      all.addAll(generator.generate('M-PR-12', 20).map((p) => p.question));
      all.addAll(generator.generate('M-PR-14', 20).map((p) => p.question));
    }
    expect(all.any((q) => q.contains('동전을 세 번')), isTrue);
    expect(all.any((q) => q.contains('일기예보')), isTrue);
    // M-PR-14는 「동시에」 단원: 곱·차 문구 대신 동시 시행 상황을 확인한다.
    expect(
      all.any((q) => q.contains('동시에') || q.contains('두 눈의 곱') || q.contains('두 개')),
      isTrue,
    );
    expect(all.any((q) => q.contains('합이') || q.contains('주사위')), isTrue);
    expect(all.toSet().length, greaterThanOrEqualTo(45));
  });

  test('중등 경우의 수에 대표 조건 유형이 모두 포함된다', () {
    final ordered = <String>[];
    final mixed = <String>[];
    final mixedProblems = <MathProblem>[];
    for (var seed = 1; seed <= 12; seed++) {
      ordered.addAll(
        MiddleProbabilityProblemGenerator(random: Random(seed))
            .generate('M-PR-05', 30)
            .map((p) => p.question),
      );
      final generatedMixed = MiddleProbabilityProblemGenerator(
        random: Random(100 + seed),
      ).generate('M-PR-13', 30);
      mixedProblems.addAll(generatedMixed);
      mixed.addAll(generatedMixed.map((p) => p.question));
    }

    expect(ordered.any((q) => q.contains('양 끝') || q.contains('양끝')), isTrue);
    expect(ordered.any((q) => q.contains('이웃')), isTrue);
    expect(ordered.any((q) => q.contains('한 줄로')), isTrue);

    expect(mixed.any((q) => q.contains('영역') && q.contains('색')), isTrue);
    expect(mixed.any((q) => q.contains('지불하는 방법')), isTrue);
    expect(mixed.any((q) => q.contains('서로 다른 금액')), isTrue);

    for (final problem in mixedProblems.where(
      (p) => p.question.contains('정확히'),
    )) {
      final target = int.parse(
        RegExp(r'정확히 (\d+)원').firstMatch(problem.question)!.group(1)!,
      );
      // 100원·500원·1000원 동전의 순서를 세지 않는 독립적인 검산식.
      var expected = 0;
      for (var thousand = 0; thousand * 1000 <= target; thousand++) {
        for (var fiveHundred = 0;
            thousand * 1000 + fiveHundred * 500 <= target;
            fiveHundred++) {
          final rest = target - thousand * 1000 - fiveHundred * 500;
          if (rest % 100 == 0) expected++;
        }
      }
      expect(problem.answer, '$expected');
    }

    for (final problem in mixedProblems.where(
      (p) => p.question.contains('서로 다른 금액'),
    )) {
      final match = RegExp(
        r'동전 (\d+)개와 500원짜리 동전 (\d+)개',
      ).firstMatch(problem.question)!;
      final hundreds = int.parse(match.group(1)!);
      final fiveHundreds = int.parse(match.group(2)!);
      expect(problem.answer, '${(hundreds + 1) * (fiveHundreds + 1) - 1}');
    }
  });
}
