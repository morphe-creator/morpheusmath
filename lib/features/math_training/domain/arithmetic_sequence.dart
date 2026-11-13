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

/// 부분합 Sₙ = n{2a₁+(n−1)d}/2  (정수 등차수열에서 항상 정수)
int arithmeticPartialSum({
  required int a1,
  required int n,
  required int d,
}) {
  if (n < 1) {
    throw ArgumentError('n must be >= 1');
  }
  // 2a₁ 이 짝수이므로 n·{2a₁+(n−1)d} 는 항상 짝수
  return n * (2 * a1 + (n - 1) * d) ~/ 2;
}

/// 부분합 Sₙ 의 최대·최소 (유한 극값이 있는 경우만)
///
/// - a₁>0, d<0 → 최대 (양수에서 감소)
/// - a₁<0, d>0 → 최소 (음수에서 증가)
/// - 그 외(부호가 바뀌지 않음) → null
class ArithmeticPartialSumExtrema {
  const ArithmeticPartialSumExtrema({
    required this.ns,
    required this.value,
    required this.isMaximum,
    required this.hasZeroTerm,
    this.zeroIndex,
  });

  /// 극값이 되는 n (오름차순, 0항이 있으면 2개)
  final List<int> ns;

  /// 극댓값 또는 극솟값
  final int value;

  final bool isMaximum;
  final bool hasZeroTerm;

  /// aₖ=0 인 k (없으면 null)
  final int? zeroIndex;

  int get primaryN => ns.first;
}

/// 닫힌 식으로 부분합 극값 계산 (생성·검증 공용)
ArithmeticPartialSumExtrema? arithmeticPartialSumExtrema({
  required int a1,
  required int d,
}) {
  if (d == 0) return null;

  if (a1 > 0 && d < 0) {
    final dAbs = -d;
    final hasZero = a1 % dAbs == 0;
    // aₙ>0 인 마지막 n
    // hasZero: a₁=q·|d| → 마지막 양수 n=q, 0은 n=q+1
    // 그 외: n = ⌊a₁/|d|⌋+1
    final lastPos = hasZero ? a1 ~/ dAbs : a1 ~/ dAbs + 1;
    if (lastPos < 1) return null;
    final zeroN = hasZero ? lastPos + 1 : null;
    // 검산: 마지막 양수 항 > 0, 다음 항 ≤ 0
    final aLast = a1 + (lastPos - 1) * d;
    final aNext = a1 + lastPos * d;
    if (aLast <= 0 || aNext > 0) {
      // 공식 불일치 시 안전한 스캔으로 보정
      return _scanPartialSumExtrema(a1: a1, d: d, wantMax: true);
    }
    final value = arithmeticPartialSum(a1: a1, n: lastPos, d: d);
    final ns = hasZero ? <int>[lastPos, zeroN!] : <int>[lastPos];
    if (hasZero) {
      final z = zeroN!;
      final v0 = arithmeticPartialSum(a1: a1, n: z, d: d);
      if (v0 != value) {
        return _scanPartialSumExtrema(a1: a1, d: d, wantMax: true);
      }
    }
    return ArithmeticPartialSumExtrema(
      ns: ns,
      value: value,
      isMaximum: true,
      hasZeroTerm: hasZero,
      zeroIndex: zeroN,
    );
  }

  if (a1 < 0 && d > 0) {
    final aAbs = -a1;
    final hasZero = aAbs % d == 0;
    final lastNeg = hasZero ? aAbs ~/ d : aAbs ~/ d + 1;
    if (lastNeg < 1) return null;
    final zeroN = hasZero ? lastNeg + 1 : null;
    final aLast = a1 + (lastNeg - 1) * d;
    final aNext = a1 + lastNeg * d;
    if (aLast >= 0 || aNext < 0) {
      return _scanPartialSumExtrema(a1: a1, d: d, wantMax: false);
    }
    final value = arithmeticPartialSum(a1: a1, n: lastNeg, d: d);
    final ns = hasZero ? <int>[lastNeg, zeroN!] : <int>[lastNeg];
    if (hasZero) {
      final z = zeroN!;
      final v0 = arithmeticPartialSum(a1: a1, n: z, d: d);
      if (v0 != value) {
        return _scanPartialSumExtrema(a1: a1, d: d, wantMax: false);
      }
    }
    return ArithmeticPartialSumExtrema(
      ns: ns,
      value: value,
      isMaximum: false,
      hasZeroTerm: hasZero,
      zeroIndex: zeroN,
    );
  }

  return null;
}

ArithmeticPartialSumExtrema? _scanPartialSumExtrema({
  required int a1,
  required int d,
  required bool wantMax,
  int limit = 60,
}) {
  var sum = 0;
  var best = wantMax ? -0x3fffffff : 0x3fffffff;
  final ns = <int>[];
  for (var n = 1; n <= limit; n++) {
    sum += a1 + (n - 1) * d;
    if (wantMax) {
      if (sum > best) {
        best = sum;
        ns
          ..clear()
          ..add(n);
      } else if (sum == best) {
        ns.add(n);
      }
    } else {
      if (sum < best) {
        best = sum;
        ns
          ..clear()
          ..add(n);
      } else if (sum == best) {
        ns.add(n);
      }
    }
  }
  // 끝에서 극값이면 범위 밖으로 발산하는 경우 → 유한 극값 없음
  if (ns.isEmpty || ns.last >= limit) return null;
  int? zeroN;
  for (var n = 1; n <= limit; n++) {
    if (a1 + (n - 1) * d == 0) {
      zeroN = n;
      break;
    }
  }
  return ArithmeticPartialSumExtrema(
    ns: List<int>.from(ns),
    value: best,
    isMaximum: wantMax,
    hasZeroTerm: zeroN != null && ns.contains(zeroN),
    zeroIndex: zeroN,
  );
}

String formatTermList(Iterable<int> terms) => terms.join(', ');

String formatA1dPair(int a1, int dNum, {int dDen = 1}) {
  final d = dDen == 1 ? '$dNum' : reducedFraction(dNum, dDen);
  return 'a1:$a1,d:$d';
}

/// 등비: a₁ 과 공비 r
String formatA1rPair(int a1, int r) => 'a1:$a1,r:$r';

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

bool parseA1rPair(String raw, ({int a1, int r}) expected) {
  final a1Match = RegExp(r'a1:\s*(-?\d+)').firstMatch(raw);
  final rMatch = RegExp(r'r:\s*(-?\d+)').firstMatch(raw);
  if (a1Match != null && rMatch != null) {
    return int.parse(a1Match.group(1)!) == expected.a1 &&
        int.parse(rMatch.group(1)!) == expected.r;
  }
  final parts = raw.split(',').map((s) => s.trim()).toList();
  if (parts.length == 2) {
    final a1 = int.tryParse(parts[0]);
    final r = int.tryParse(parts[1]);
    if (a1 != null && r != null) {
      return a1 == expected.a1 && r == expected.r;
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
    final rm = RegExp(r'r:\s*(-?\d+)').firstMatch(e);
    if (a1m != null && rm != null) {
      return parseA1rPair(
        u,
        (a1: int.parse(a1m.group(1)!), r: int.parse(rm.group(1)!)),
      );
    }
    if (a1m != null && dm != null) {
      final a1 = int.parse(a1m.group(1)!);
      final dNum = int.parse(dm.group(1)!);
      final dDen = dm.group(2) != null ? int.parse(dm.group(2)!) : 1;
      return parseA1dPair(u, (a1: a1, dNum: dNum, dDen: dDen));
    }
  }
  // 순서 있는 쌍: "pair:5,4" (0의 번호, 작은 n 등)
  if (e.startsWith('pair:')) {
    final eList = _parseIntTokenList(e.substring(5));
    final uList = _parseIntTokenList(u.startsWith('pair:') ? u.substring(5) : u);
    if (eList != null &&
        uList != null &&
        eList.length == uList.length &&
        eList.length >= 2) {
      for (var i = 0; i < eList.length; i++) {
        if (eList[i] != uList[i]) return false;
      }
      return true;
    }
    return false;
  }
  // 복수 n: "3,4" / "3 또는 4" (순서 무관, 집합 비교)
  final eMulti = _parseIntTokenSet(e);
  final uMulti = _parseIntTokenSet(u);
  if (eMulti != null &&
      uMulti != null &&
      eMulti.length >= 2 &&
      eMulti.length == uMulti.length &&
      eMulti.containsAll(uMulti)) {
    return true;
  }
  if (fractionsEqual(e, u)) return true;
  return numericAnswersEqual(e, u);
}

/// 쉼표·또는·공백으로 나뉜 정수 목록 (순서 유지)
List<int>? _parseIntTokenList(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;
  if (RegExp(r'^-?\d+$').hasMatch(s)) return null;
  final hasDelimiter = s.contains(',') ||
      s.contains('，') ||
      s.contains('、') ||
      s.contains('또는') ||
      s.toLowerCase().contains('or') ||
      RegExp(r'-?\d+\s+-?\d+').hasMatch(s);
  if (!hasDelimiter) return null;
  final normalized = s
      .replaceAll(RegExp(r'또는', caseSensitive: false), ',')
      .replaceAll(RegExp(r'\bor\b', caseSensitive: false), ',')
      .replaceAll(RegExp(r'[，、/\s]+'), ',');
  final parts = normalized
      .split(RegExp(r',+'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.length < 2) return null;
  final out = <int>[];
  for (final p in parts) {
    final n = int.tryParse(p);
    if (n == null) return null;
    out.add(n);
  }
  return out.length >= 2 ? out : null;
}

/// 쉼표·또는·공백으로 나뉜 정수 집합 (단일 숫자는 null → 일반 채점)
Set<int>? _parseIntTokenSet(String raw) {
  final list = _parseIntTokenList(raw);
  if (list == null) return null;
  return list.toSet();
}

String? sequenceFormulaHintForLevel(String levelId) => switch (levelId) {
  'SEQ-01' =>
      '등차수열: 공차 d가 일정한 수열\n'
      'a = 첫째항, d = 공차\n'
      'd = (다음 항) − (앞 항)\n'
      'aₙ = a + (n−1)d',
  'SEQ-02' =>
      '나열에서 a(첫째항)·d(공차)\n'
      'a = 맨 앞, d = 다음−앞',
  'SEQ-03' => 'an = a + (n−1)d',
  'SEQ-04' =>
      '일반항 an = a+(n−1)d\n'
      '또는 an = dn + (a−d)\n'
      '팁: dn+□, n=1일 때 a',
  'SEQ-05' =>
      '등차중앙 m = (앞항 + 뒤항) ÷ 2\n'
      'a, a+d, a+2d → 중앙 = a+d\n'
      '간격 k여도 aₙ, aₙ₊ₖ, aₙ₊₂ₖ 성립',
  'SEQ-06' =>
      '모든 항 aₙ = a+(n−1)d\n'
      '조건을 a, d 식으로 쓰고 연립',
  'SEQ-07' =>
      '짝수 개 항: 앞·뒤를 짝 지음\n'
      '합 = (처음+마지막)×(개수÷2)\n'
      '①처음+마지막 ②같은 합 개수 ③곱',
  'SEQ-08' =>
      '부호 바뀌는 직전 항까지 합이 최대\n'
      'aₙ=a+(n−1)d 로 첫 양/음 찾기\n'
      'aₖ=0 이면 최대 n이 2개 가능',
  'SEQ-09' =>
      'Sₙ = n(a₁+aₙ)/2\n'
      '또는 n{2a₁+(n−1)d}/2\n'
      '합1의 일반화 (짝·홀 n 모두)',
  'SEQ-10' =>
      'aₙ>0 → 합↑ / aₙ<0 → 합↓\n'
      '최대: 마지막 양수 항까지\n'
      '최소: 마지막 음수 항까지\n'
      'aₖ=0이면 극값 n 2개 가능',
  'SEQ-11' =>
      'aₙ = Sₙ − Sₙ₋₁\n'
      'n²의 계수·n의 계수로 aₙ 식\n'
      'a₁=S₁',
  'SEQ-12' =>
      'd = 2 × (n²의 계수)\n'
      'a₁ = S₁\n'
      '(또는 aₙ=Sₙ−Sₙ₋₁)',
  'SEQ-13' =>
      '상수항 있음: 순수 등차 합과 다름\n'
      'a₁=S₁−상수항(독립 보정)\n'
      '이후 항 등차 d=2×(n²계수)',
  'SEQ-14' =>
      '등비: 공비 r이 일정\n'
      'aₙ = a₁·rⁿ⁻¹\n'
      'a = 첫째항, r = 다음÷앞',
  'SEQ-15' =>
      '세 항: a, ar, ar²\n'
      '가운데 = ar (등비중항)\n'
      '(ar)² = a·ar²',
  'SEQ-16' =>
      'Sₙ = a₁(rⁿ−1)/(r−1)  (r≠1)\n'
      'r=1이면 Sₙ=n·a₁',
  'SEQ-17' =>
      'k = a₁/(r−1)\n'
      'Sₙ = k(rⁿ−1) = krⁿ−k\n'
      'a₁=k(r−1), aₙ=a₁rⁿ⁻¹',
  'SEQ-24' =>
      'Sₙ=a rⁿ−b (a≠b)\n'
      'C=a−b, a₁=a(r−1)\n'
      'aₙ=a₁ rⁿ⁻¹',
  'SEQ-18' =>
      '공비 r = aₙ₊₁ / aₙ\n'
      '이웃 항의 비(일정)',
  'SEQ-19' =>
      'a₁ = 맨 앞 항\n'
      'r = (다음)÷(앞)\n'
      '보기에서 a₁·r 짝 고르기',
  'SEQ-20' =>
      'Sₙ=a₁(rⁿ−1)/(r−1)\n'
      'r>1 작은 자연수부터 대입',
  'SEQ-21' =>
      '무한등비 |r|<1\n'
      'S = a₁/(1−r)',
  'SEQ-22' =>
      '같은 배수 반복 → 등비\n'
      '처음 × r의 횟수제곱',
  'SEQ-23' =>
      '원리합계 = 원금×(1+이율)ⁿ\n'
      '등비 a₁=원금, r=1+이율\n'
      'rⁿ 근사값 활용',
  'SEQ-25' =>
      '물가: 가격×(1+물가)ⁿ\n'
      '저축: 원금×(1+이율)ⁿ\n'
      '저축≥가격 최소 n',
  'SIG-01' => 'Σ는 정해진 범위의 항을 모두 더한다는 뜻',
  'SIG-02' => 'k에 시작값부터 끝값까지 차례로 대입',
  'SIG-03' => 'Σ c = c × 항의 개수',
  'SIG-19' => '항의 개수 = 끝 − 시작 + 1',
  'SIG-04' => 'Σk = n(n+1)/2',
  'SIG-20' => '∑_{1}^{n} = ∑_{1}^{m} + ∑_{m+1}^{n}',
  'SIG-18' => 'Σ(k=m~n)k = n(n+1)/2 − (m-1)m/2',
  'SIG-07' => 'Σ(k=m~n)k = Σ(k=1~n)k − Σ(k=1~m-1)k',
  'SIG-15' => 'Σ(ck) = c × Σk',
  'SIG-09' => 'Σ(A+B)=ΣA+ΣB\nΣ(cA)=cΣA',
  'SIG-06' => 'Σ(ak+b)=aΣk+bΣ1',
  'SIG-12' => '처음 m개 홀수 합 = m²',
  'SIG-21' => '처음 m개 짝수 합 = m(m+1)',
  'SIG-05' => 'Σk² = n(n+1)(2n+1)/6',
  'SIG-22' => 'Σ(ck²) = c × Σk²',
  'SIG-23' => 'Σ(k=m~n)k² = Σk²(n) − Σk²(m−1)',
  'SIG-11' => 'Σk³ = [n(n+1)/2]²',
  'SIG-16' => 'Σ(다항식) = 항별 Σk³,Σk²,Σk,Σ1',
  'SIG-24' => 'ΣA ± ΣB = Σ(A ± B) (같은 범위)',
  'SIG-08' => '등차수열 합: n(a₁+aₙ)/2',
  'SIG-13' => '첨자 치환: 범위와 식을 함께 조정',
  'SIG-17' => '범위·식을 함께 바꿔 같은 합 유지',
  'SIG-10' => '시작값, 끝값, 대입식을 각각 확인',
  'SIG-14' => 'm(m+1)/2 = 합 → m 구하기',
  _ => null,
};

bool isSequenceLevel(String levelId) =>
    levelId.startsWith('SEQ-') || levelId.startsWith('SIG-');
