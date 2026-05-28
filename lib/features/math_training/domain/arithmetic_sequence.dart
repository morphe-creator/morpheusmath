import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';

/// n번째 항 (1-indexed), 공차 d = dNum/dDen
int arithmeticTerm({
  required int a1,
  required int n,
  required int dNumerator,
  int dDenominator = 1,
}) {
  final t = a1 * dDenominator + (n - 1) * dNumerator;
  if (t % dDenominator != 0) {
    throw ArgumentError('non-integer term');
  }
  return t ~/ dDenominator;
}

String formatTermList(Iterable<int> terms) => terms.join(', ');

String formatA1dPair(int a1, int dNum, {int dDen = 1}) {
  final d = dDen == 1 ? '$dNum' : reducedFraction(dNum, dDen);
  return 'a1:$a1,d:$d';
}

bool parseA1dPair(String raw, ({int a1, int dNum, int dDen}) expected) {
  final a1Match = RegExp(r'a1:\s*(-?\d+)').firstMatch(raw);
  final dMatch = RegExp(r'd:\s*(-?\d+)(?:\/(\d+))?').firstMatch(raw);
  if (a1Match != null && dMatch != null) {
    final a1 = int.parse(a1Match.group(1)!);
    final dNum = int.parse(dMatch.group(1)!);
    final dDen = dMatch.group(2) != null ? int.parse(dMatch.group(2)!) : 1;
    return a1 == expected.a1 &&
        dNum == expected.dNum &&
        dDen == expected.dDen;
  }
  final parts = raw.split(',').map((s) => s.trim()).toList();
  if (parts.length == 2) {
    final a1 = int.tryParse(parts[0]);
    final d = _parseFraction(parts[1]);
    if (a1 != null && d != null) {
      return a1 == expected.a1 &&
          d.$1 == expected.dNum &&
          d.$2 == expected.dDen;
    }
  }
  return false;
}

(int, int)? _parseFraction(String value) {
  final trimmed = value.trim();
  if (RegExp(r'^-?\d+$').hasMatch(trimmed)) {
    return (int.parse(trimmed), 1);
  }
  final match = RegExp(r'^(-?\d+)\/(-?\d+)$').firstMatch(trimmed);
  if (match == null) return null;
  return (int.parse(match.group(1)!), int.parse(match.group(2)!));
}

bool sequenceAnswersEqual(String expected, String user) {
  final e = expected.trim();
  final u = user.trim();
  if (e == u) return true;
  if (e.startsWith('ends:')) {
    return sumEvenAnswersEqual(e, u);
  }
  if (e.startsWith('a1:')) {
    final a1m = RegExp(r'a1:\s*(-?\d+)').firstMatch(e);
    final dm = RegExp(r'd:\s*(-?\d+)(?:\/(\d+))?').firstMatch(e);
    if (a1m != null && dm != null) {
      final a1 = int.parse(a1m.group(1)!);
      final dNum = int.parse(dm.group(1)!);
      final dDen = dm.group(2) != null ? int.parse(dm.group(2)!) : 1;
      return parseA1dPair(u, (a1: a1, dNum: dNum, dDen: dDen));
    }
  }
  if (fractionsEqual(e, u)) return true;
  return numericAnswersEqual(e, u);
}

String? sequenceFormulaHintForLevel(String levelId) => switch (levelId) {
  'SEQ-01' => '공차 d = a₂ − a₁\n(연속한 두 항의 차)',
  'SEQ-02' => 'aₙ = a₁ + (n−1)d',
  'SEQ-03' => 'aₙ = a₁ + (n−1)d\na₁, d는 정수',
  'SEQ-04' => 'aₙ = a₁ + (n−1)d\n공차 d가 분수일 수 있음',
  'SEQ-05' => '등차중항 = (앞항 + 뒤항) ÷ 2',
  'SEQ-06' =>
      'aₙ = a₁ + (n−1)d\n두 조건을 연립하여 a₁, d 구하기\n(답: a1:값,d:값)',
  'SEQ-07' =>
      '짝수 항의 합\n'
      '(a₁+aₙ) × (같은 합의 개수)\n'
      '① 처음+마지막 ② 개수 ③ 곱=합',
  _ => null,
};

bool isSequenceLevel(String levelId) => levelId.startsWith('SEQ-');
