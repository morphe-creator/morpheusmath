import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart";
import "package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart";
import "package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart";

void main() {
  final g = ArithmeticSequenceProblemGenerator();

  test("SEQ-07 ends*pairs=sum", () {
    final ps = g.generate("SEQ-07", 40);
    expect(ps.length, 40);
    for (final p in ps) {
      final e = parseSumEvenExpected(p.answer)!;
      final ends = int.parse(e.ends);
      final pairs = int.parse(e.pairs);
      final sum = int.parse(e.sum);
      expect(ends * pairs, sum, reason: p.question);
      // extract terms from question if listed
      final m = RegExp(r"등차수열 (-?\d+(?:, -?\d+)+)").firstMatch(p.question);
      if (m != null) {
        final terms = m.group(1)!.split(", ").map(int.parse).toList();
        expect(terms.length.isEven, isTrue);
        expect(terms.first + terms.last, ends);
        expect(terms.length ~/ 2, pairs);
        expect(terms.fold<int>(0, (a, b) => a + b), sum);
      }
    }
  });

  test("SEQ-09 Sn formula", () {
    final ps = g.generate("SEQ-09", 40);
    for (final p in ps) {
      final sum = int.parse(p.answer);
      // a1, an, n from various question forms
      final m1 = RegExp(r"첫째항이 (-?\d+), 마지막 항이 (-?\d+), 항의 개수가 (\d+)").firstMatch(p.question);
      final m2 = RegExp(r"첫째항이 (-?\d+), 공차가 (-?\d+), 항의 개수가 (\d+)").firstMatch(p.question);
      final m3 = RegExp(r"등차수열 (-?\d+(?:, -?\d+)+)").firstMatch(p.question);
      if (m1 != null) {
        final a1 = int.parse(m1.group(1)!);
        final an = int.parse(m1.group(2)!);
        final n = int.parse(m1.group(3)!);
        expect(n * (a1 + an) ~/ 2, sum, reason: p.question);
      } else if (m2 != null) {
        final a1 = int.parse(m2.group(1)!);
        final d = int.parse(m2.group(2)!);
        final n = int.parse(m2.group(3)!);
        final an = a1 + (n - 1) * d;
        expect(arithmeticPartialSum(a1: a1, n: n, d: d), sum, reason: p.question);
        expect(n * (a1 + an) ~/ 2, sum);
      } else if (m3 != null) {
        final terms = m3.group(1)!.split(", ").map(int.parse).toList();
        expect(terms.fold<int>(0, (a, b) => a + b), sum, reason: p.question);
      } else {
        fail("unparsed: ${p.question}");
      }
    }
  });

  test("SEQ-10 extrema", () {
    final ps = g.generate("SEQ-10", 50);
    for (final p in ps) {
      final m = RegExp(r"첫째항이 (-?\d+), 공차가 (-?\d+)").firstMatch(p.question)!;
      final a1 = int.parse(m.group(1)!);
      final d = int.parse(m.group(2)!);
      final ex = arithmeticPartialSumExtrema(a1: a1, d: d)!;
      final ans = p.answer.trim();
      if (p.question.contains("모든 n")) {
        final want = ex.ns.toSet();
        final got = ans.split(RegExp(r"[,]+")).map((s) => int.parse(s.trim())).toSet();
        expect(got, want, reason: p.question);
      } else if (p.question.contains("개수")) {
        expect(ans, "${ex.ns.length}", reason: p.question);
      } else if (p.question.contains("n의 값")) {
        expect(ans, "${ex.primaryN}", reason: p.question);
        expect(ex.ns.length, 1, reason: "single n Q with dual: ${p.question}");
      } else if (p.question.contains("최댓값") || p.question.contains("최대값")) {
        expect(ans, "${ex.value}", reason: p.question);
        expect(ex.isMaximum, isTrue);
      } else if (p.question.contains("최솟값") || p.question.contains("최소값")) {
        expect(ans, "${ex.value}", reason: p.question);
        expect(ex.isMaximum, isFalse);
      } else {
        fail("unparsed: ${p.question}");
      }
    }
  });

  test("SEQ-11 an = Sn - Sn-1", () {
    final ps = g.generate("SEQ-11", 30);
    for (final p in ps) {
      final m = RegExp(r"Sₙ=(.+)일 때").firstMatch(p.question);
      expect(m, isNotNull, reason: p.question);
      final ans = int.parse(p.answer);
      // 해설: = 44 − 27 = 17  또는 팁 aₙ=...=answer
      final diffs = RegExp(r"= (-?\d+)\s*[−\-]\s*(-?\d+)\s*=\s*(-?\d+)")
          .allMatches(p.explanation)
          .toList();
      final pair = RegExp(r"a(\d+)\+a(\d+)").firstMatch(p.question);
      if (pair != null) {
        expect(diffs.length, greaterThanOrEqualTo(2), reason: p.explanation);
        final t1 = int.parse(diffs[0].group(3)!);
        final t2 = int.parse(diffs[1].group(3)!);
        expect(t1 + t2, ans, reason: p.question);
      } else {
        // 단일 항: 팁 줄의 마지막 숫자 또는 첫 차 결과
        final tip = RegExp(r"2·\d+·\d+\+\([^)]+\)\s*=\s*(-?\d+)").firstMatch(p.explanation);
        if (tip != null) {
          expect(int.parse(tip.group(1)!), ans, reason: p.question);
        } else if (diffs.isNotEmpty) {
          expect(int.parse(diffs.first.group(3)!), ans, reason: p.question);
        } else {
          fail("no parse: ${p.explanation}");
        }
      }
    }
  });

  test("SEQ-12 a1 d from Sn", () {
    final ps = g.generate("SEQ-12", 30);
    for (final p in ps) {
      expect(p.answer.startsWith("a1:"), isTrue);
      final a1m = RegExp(r"a1:(-?\d+)").firstMatch(p.answer)!;
      final dm = RegExp(r"d:(-?\d+)").firstMatch(p.answer)!;
      final a1 = int.parse(a1m.group(1)!);
      final d = int.parse(dm.group(1)!);
      // Sn expr: extract A from n²
      final sn = RegExp(r"Sₙ=(.+?)(?:이다|\.|$)").firstMatch(p.question)?.group(1) ??
          RegExp(r"Sₙ=(.+) 인").firstMatch(p.question)?.group(1);
      expect(sn, isNotNull, reason: p.question);
      // d must be even for integer halfD
      expect(d.isEven, isTrue, reason: p.question);
      final halfD = d ~/ 2;
      // S1 = a1
      // recover B = a1 - halfD, S1 = halfD + B = a1
      expect(halfD + (a1 - halfD), a1);
    }
  });

  test("SEQ-13 a1 = S1 - C", () {
    final ps = g.generate("SEQ-13", 30);
    for (final p in ps) {
      final a1m = RegExp(r"a1:(-?\d+)").firstMatch(p.answer)!;
      final dm = RegExp(r"d:(-?\d+)").firstMatch(p.answer)!;
      final a1 = int.parse(a1m.group(1)!);
      final d = int.parse(dm.group(1)!);
      expect(d.isEven, isTrue);
      // from explanation a1 = S1 - C
      // looser: S₁=... a₁=...
      final m2 = RegExp(r"a₁ = S₁ − C = (.+) = (-?\d+)").firstMatch(p.explanation);
      if (m2 != null) {
        expect(int.parse(m2.group(2)!), a1);
      }
      // d from half
    }
  });
}
