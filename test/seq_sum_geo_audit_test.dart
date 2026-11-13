import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart";

void main() {
  final g = ArithmeticSequenceProblemGenerator();

  test("SEQ-16 geometric sum", () {
    for (final p in g.generate("SEQ-16", 30)) {
      final sum = int.parse(p.answer);
      // looser parse
      final m2 = RegExp(r"첫째항이 (\d+), 공비가 (\d+).*첫 (\d+)개|a₁=(\d+), r=(\d+).*S(\d+)").firstMatch(p.question);
      int? a1, r, n;
      if (m2 != null) {
        if (m2.group(1) != null) {
          a1 = int.parse(m2.group(1)!);
          r = int.parse(m2.group(2)!);
          n = int.parse(m2.group(3)!);
        } else {
          a1 = int.parse(m2.group(4)!);
          r = int.parse(m2.group(5)!);
          n = int.parse(m2.group(6)!);
        }
      }
      final m3 = RegExp(r"\(a₁=(\d+), r=(\d+)\) 에서 S(\d+)").firstMatch(p.question);
      if (m3 != null) {
        a1 = int.parse(m3.group(1)!);
        r = int.parse(m3.group(2)!);
        n = int.parse(m3.group(3)!);
      }
      final m4 = RegExp(r"첫째항이 (\d+), 공비가 (\d+)인 등비수열의 첫 (\d+)개").firstMatch(p.question);
      if (m4 != null) {
        a1 = int.parse(m4.group(1)!);
        r = int.parse(m4.group(2)!);
        n = int.parse(m4.group(3)!);
      }
      expect(a1 != null && r != null && n != null, isTrue, reason: p.question);
      var s = 0;
      var term = a1!;
      for (var i = 0; i < n!; i++) {
        s += term;
        term *= r!;
      }
      expect(s, sum, reason: p.question);
    }
  });

  test("SEQ-17 term from geometric Sn", () {
    for (final p in g.generate("SEQ-17", 25)) {
      final ans = int.parse(p.answer);
      final m = RegExp(r"Sₙ=(\d+)\((\d+)ⁿ").firstMatch(p.question)!;
      final coef = int.parse(m.group(1)!);
      final r = int.parse(m.group(2)!);
      final nm = RegExp(r"a(\d+)의 값").firstMatch(p.question)!;
      final n = int.parse(nm.group(1)!);
      final a1 = coef * (r - 1);
      var expectAn = a1;
      for (var i = 1; i < n; i++) expectAn *= r;
      expect(expectAn, ans, reason: p.question);
    }
  });

  test("SEQ-20 r from sum", () {
    for (final p in g.generate("SEQ-20", 25)) {
      final rAns = int.parse(p.answer);
      final m = RegExp(r"첫째항이 (\d+)인 등비수열의 첫 (\d+)개 항의 합이 (\d+)").firstMatch(p.question)!;
      final a1 = int.parse(m.group(1)!);
      final n = int.parse(m.group(2)!);
      final sum = int.parse(m.group(3)!);
      var s = 0, t = a1;
      for (var i = 0; i < n; i++) {
        s += t;
        t *= rAns;
      }
      expect(s, sum, reason: p.question);
    }
  });

  test("SEQ-21 infinite geo", () {
    for (final p in g.generate("SEQ-21", 25)) {
      final sum = int.parse(p.answer);
      final m = RegExp(r"첫째항이 (\d+), 공비가 1/(\d+)").firstMatch(p.question)!;
      final a1 = int.parse(m.group(1)!);
      final den = int.parse(m.group(2)!);
      // S = a1 / (1 - 1/den) = a1 * den / (den-1)
      expect(a1 * den ~/ (den - 1), sum, reason: p.question);
    }
  });

  test("SEQ-11 tip formula single term only", () {
    for (final p in g.generate("SEQ-11", 40)) {
      if (p.question.contains('+')) continue; // a_p+a_q 제외
      final ans = int.parse(p.answer);
      final tip = RegExp(r"n²의 계수=(\d+), n의 계수=(-?\d+)").firstMatch(p.explanation);
      final single = RegExp(r"a(\d+)의 값").firstMatch(p.question);
      if (tip == null || single == null) continue;
      final A = int.parse(tip.group(1)!);
      final B = int.parse(tip.group(2)!);
      final n = int.parse(single.group(1)!);
      expect(2 * A * n + (B - A), ans, reason: p.question);
    }
  });
}
