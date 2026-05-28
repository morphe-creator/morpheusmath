import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';

class ArithmeticSequenceProblemGenerator {
  List<MathProblem> generate(String levelId, int count) {
    return switch (levelId) {
      'SEQ-01' => _generateCommonDifference(count),
      'SEQ-02' => _generateNthTerm(count),
      'SEQ-03' => _generateGeneralInteger(count),
      'SEQ-04' => _generateGeneralRational(count),
      'SEQ-05' => _generateMiddleTerm(count),
      'SEQ-06' => _generateSystem(count),
      'SEQ-07' => _generateEvenTermSum(count),
      _ => const [],
    };
  }

  List<MathProblem> _generateCommonDifference(int count) {
    final rng = Random(_seed('SEQ-01'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final d = (rng.nextInt(7) + 1) * (rng.nextBool() ? 1 : -1);
      if (d == 0) continue;
      final a1 = rng.nextInt(15) + 1;
      final len = rng.nextInt(2) + 4;
      final terms = [
        for (var i = 0; i < len; i++) a1 + i * d,
      ];
      out.add(
        MathProblem(
          question: '수열 ${formatTermList(terms)} 의 공차를 구하세요.',
          answer: '$d',
          explanation: 'd = ${terms[1]} − ${terms[0]} = $d',
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateNthTerm(int count) {
    final rng = Random(_seed('SEQ-02'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final d = (rng.nextInt(6) + 1) * (rng.nextBool() ? 1 : -1);
      if (d == 0) continue;
      final a1 = rng.nextInt(12) + 1;
      final n = rng.nextInt(9) + 2;
      if (n > 10) continue;
      final an = a1 + (n - 1) * d;
      out.add(
        MathProblem(
          question: '첫째항이 $a1이고 공차가 $d인 등차수열의 ${n}번째 항을 구하세요.',
          answer: '$an',
          explanation: 'aₙ = a₁+(n−1)d = $a1+${n - 1}×$d = $an',
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateGeneralInteger(int count) {
    final rng = Random(_seed('SEQ-03'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final d = (rng.nextInt(6) + 1) * (rng.nextBool() ? 1 : -1);
      if (d == 0) continue;
      final a1 = rng.nextInt(10) + 2;
      final len = 4;
      final terms = [for (var i = 0; i < len; i++) a1 + i * d];
      final answer = formatA1dPair(a1, d);
      out.add(
        MathProblem(
          question: '수열 ${formatTermList(terms)} 의 첫째항 a₁과 공차 d를 구하세요.\n(답: a₁ 입력 → Enter → d 입력)',
          answer: answer,
          explanation: 'a₁=$a1, d=$d → aₙ=$a1+${d < 0 ? '' : '+'}$d(n−1)',
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateGeneralRational(int count) {
    final rng = Random(_seed('SEQ-04'));
    const dPairs = [(1, 2), (1, 3), (2, 3), (3, 2), (3, 4), (-1, 2)];
    final out = <MathProblem>[];
    while (out.length < count) {
      final (dNum, dDen) = dPairs[rng.nextInt(dPairs.length)];
      final a1 = rng.nextInt(4) + 1;
      final n = rng.nextInt(3) + 4;
      int anNum;
      try {
        anNum = arithmeticTerm(
          a1: a1,
          n: n,
          dNumerator: dNum,
          dDenominator: dDen,
        );
      } catch (_) {
        continue;
      }
      if (anNum.abs() > 20) continue;
      final dStr = reducedFraction(dNum, dDen);
      out.add(
        MathProblem(
          question: '첫째항 $a1, 공차 $dStr 인 등차수열의 ${n}번째 항을 구하세요.',
          answer: reducedFraction(anNum, 1),
          explanation: 'aₙ = $a1 + (n−1)·$dStr, n=$n → ${reducedFraction(anNum, 1)}',
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateMiddleTerm(int count) {
    final rng = Random(_seed('SEQ-05'));
    final out = <MathProblem>[];
    while (out.length < count) {
      if (rng.nextBool()) {
        final d = rng.nextInt(5) + 1;
        final a1 = rng.nextInt(8) + 2;
        final gap = rng.nextInt(2) + 1;
        final left = a1;
        final right = a1 + (gap + 1) * d;
        final middle = a1 + gap * d;
        out.add(
          MathProblem(
            question: '등차수열 $left, □, $right 에서 □에 들어갈 등차중항을 구하세요.',
            answer: '$middle',
            explanation: '중항 = ($left+$right)÷2 = $middle',
          ),
        );
      } else {
        final left = rng.nextInt(8) + 2;
        final right = left + (rng.nextInt(4) + 2) * 2;
        if ((left + right).isOdd) continue;
        final middle = (left + right) ~/ 2;
        out.add(
          MathProblem(
            question: '$left 와 $right 사이의 등차중항을 구하세요.',
            answer: '$middle',
            explanation: '($left+$right)÷2 = $middle',
          ),
        );
      }
    }
    return out;
  }

  List<MathProblem> _generateSystem(int count) {
    final rng = Random(_seed('SEQ-06'));
    final out = <MathProblem>[];
    final candidates = <({int a1, int d, String q1, int v1, String q2})>[];

    for (var a1 = -8; a1 <= 8; a1++) {
      for (var d = -6; d <= 6; d++) {
        if (d == 0) continue;
        _tryAddSystemCandidate(
          candidates,
          a1: a1,
          d: d,
          q1: 'a₃+a₆',
          n1: 3,
          n2: 6,
          q2: 'a₅+a₉=a₁₀',
          lhsN: [5, 9],
          rhsN: 10,
        );
        _tryAddSystemCandidate(
          candidates,
          a1: a1,
          d: d,
          q1: 'a₂+a₅',
          n1: 2,
          n2: 5,
          q2: 'a₄+a₇=a₈',
          lhsN: [4, 7],
          rhsN: 8,
        );
      }
    }

    if (candidates.isEmpty) return out;

    while (out.length < count) {
      final c = candidates[rng.nextInt(candidates.length)];
      final answer = formatA1dPair(c.a1, c.d);
      out.add(
        MathProblem(
          question: '등차수열에서 ${c.q1}=${c.v1}, ${c.q2}일 때 a₁과 d를 구하세요.\n(답: a₁ 입력 → Enter → d 입력)',
          answer: answer,
          explanation: 'aₙ=a₁+(n−1)d 연립 → a₁=${c.a1}, d=${c.d}',
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateEvenTermSum(int count) {
    final rng = Random(_seed('SEQ-07'));
    const evenCounts = [2, 4, 6, 8];
    final out = <MathProblem>[];
    while (out.length < count) {
      final n = evenCounts[rng.nextInt(evenCounts.length)];
      final d = rng.nextInt(5) + 1;
      final a1 = rng.nextInt(8) + 1;
      final an = a1 + (n - 1) * d;
      final terms = [for (var i = 0; i < n; i++) a1 + i * d];
      final ends = a1 + an;
      final pairs = n ~/ 2;
      final total = ends * pairs;
      final pairsText = [
        for (var i = 0; i < pairs; i++)
          '(${terms[i]}+${terms[n - 1 - i]})',
      ].join('+');

      out.add(
        MathProblem(
          question:
              '등차수열 ${formatTermList(terms)} 의 합을 구하세요.\n'
              '(① 처음+마지막 ② 같은 합의 개수 ③ 곱→합 순서 입력)',
          answer: formatSumEvenAnswer(ends: ends, pairs: pairs, sum: total),
          explanation:
              '【간격 풀이】\n'
              '① 처음+마지막 = $a1+$an = $ends\n'
              '② 같은 합 $pairs개: $pairsText\n'
              '③ $ends × $pairs = $total',
        ),
      );
    }
    return out;
  }

  void _tryAddSystemCandidate(
    List<({int a1, int d, String q1, int v1, String q2})> out, {
    required int a1,
    required int d,
    required String q1,
    required int n1,
    required int n2,
    required String q2,
    required List<int> lhsN,
    required int rhsN,
  }) {
    final v1 = arithmeticTerm(a1: a1, n: n1, dNumerator: d) +
        arithmeticTerm(a1: a1, n: n2, dNumerator: d);
    final lhs = lhsN
        .map((n) => arithmeticTerm(a1: a1, n: n, dNumerator: d))
        .reduce((a, b) => a + b);
    final rhs = arithmeticTerm(a1: a1, n: rhsN, dNumerator: d);
    if (lhs != rhs) return;
    if (v1.abs() > 35) return;
    if (a1.abs() > 8 || d.abs() > 6) return;
    out.add((a1: a1, d: d, q1: q1, v1: v1, q2: q2));
  }

  int _seed(String id) => id.codeUnits.fold(0, (a, b) => a + b);
}
