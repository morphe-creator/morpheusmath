import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_find_bank.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';

void main() {
  test('다항식 미분 표기 샘플', () {
    expect(formatPolyTerms(const [(2, 3), (-4, 1)]), '2x³−4x');
    expect(formatPolyTerms(derivTerms(const [(2, 3), (-4, 1)])), '6x²−4');
    expect(formatPolyTerms(const [(5, 0)]), '5');
    expect(formatPolyTerms(derivTerms(const [(5, 0)])), '0');
    expect(evalPoly(derivTerms(const [(1, 3)]), 2), 12);
  });

  test('도함수 은행 크기가 세션(20)보다 충분히 크다', () {
    expect(HighCalculusDerivativeFindBank.der02.length, greaterThanOrEqualTo(80));
    expect(HighCalculusDerivativeFindBank.der04.length, greaterThanOrEqualTo(80));
    expect(HighCalculusDerivativeFindBank.der05.length, greaterThanOrEqualTo(60));
    expect(HighCalculusDerivativeFindBank.der06.length, greaterThanOrEqualTo(40));
    expect(HighCalculusDerivativeFindBank.der07.length, greaterThanOrEqualTo(40));
  });

  test('은행 문항 질문이 모두 고유하다', () {
    for (final id in ['H-DER-02', 'H-DER-04', 'H-DER-05', 'H-DER-06', 'H-DER-07']) {
      final bank = HighCalculusDerivativeFindBank.forLevel(id);
      final qs = bank.map((e) => e.question).toSet();
      expect(qs.length, bank.length, reason: id);
    }
  });

  for (final id in ['H-DER-02', 'H-DER-04', 'H-DER-05', 'H-DER-06', 'H-DER-07']) {
    test('$id 한 세션에서 같은 문제가 반복되지 않는다', () {
      final gen = HighCalculusProblemGenerator(random: Random(2026));
      final ps = gen.generate(id, 20);
      expect(ps.length, 20, reason: id);
      expect(ps.map((p) => p.question).toSet().length, 20, reason: id);
      for (final p in ps) {
        expect(p.explanation.length, greaterThan(12), reason: p.question);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 5));
      }
    });

    test('$id 40문항도 중복 없이 채운다', () {
      final gen = HighCalculusProblemGenerator(random: Random(7));
      final ps = gen.generate(id, 40);
      expect(ps.length, 40, reason: id);
      expect(ps.map((p) => p.question).toSet().length, 40, reason: id);
    });
  }

  test('H-DER-02 시드를 바꾸면 다른 문항 묶음이 나온다', () {
    final a = HighCalculusProblemGenerator(random: Random(1)).generate('H-DER-02', 20);
    final b = HighCalculusProblemGenerator(random: Random(2)).generate('H-DER-02', 20);
    expect(a.map((p) => p.question).toSet(), isNot(b.map((p) => p.question).toSet()));
  });
}
