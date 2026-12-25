/// 중1 「소인수분해」(대단원 `m1-prime`, 저장 기준 `중1-소인-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 약수의 개수(짝수 · 배수인 약수 포함), 제곱수 만들기, 소인수분해 꼴의 최대공약수 · 최소공배수, 〈보기〉, 풀이 비교.
/// - Lv 3 심화: 약수의 개수로 지수 거꾸로 찾기, 최대공약수 × 최소공배수 = 두 수의 곱, 나머지 조건(최대공약수 · 최소공배수 활용), 〈보기〉, 풀이 비교.
/// - Lv 4 최상위: 약수가 3개 · 홀수 개인 수 세기, 1 × 2 × … × n의 소인수 지수, 분수를 자연수로 만드는 수 · 톱니바퀴, 〈보기〉, 풀이 비교.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_prime_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 2ᵃ × 3ᵇ × 5ᶜ (× 7ᵈ) 꼴의 수(너무 크지 않게).
int _smooth(Random r, {int max = 2000, bool needOdd = false}) => retry(() {
      final a = rnd(r, 0, 4), b = rnd(r, 0, 3), c = rnd(r, 0, 2), d = rnd(r, 0, 1);
      return ipow(2, a) * ipow(3, b) * ipow(5, c) * ipow(7, d);
    }, (int n) => n >= 12 && n <= max && factorMap(n).length >= 2 && (!needOdd || factorMap(n).values.any((e) => e.isOdd)));

String _expList(int n) => [for (final e in factorMap(n).values) '($e + 1)'].join(' × ');

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Count(Random r) {
  switch (rnd(r, 0, 2)) {
    case 0:
      final n = _smooth(r);
      final asFac = r.nextBool();
      final shown = asFac ? facText(n) : '$n';
      return m1Num('$shown의 약수의 개수는?', ndiv(n),
          trig('$n = ${facText(n)}이니 약수의 개수는 ${_expList(n)} = ${yo(ndiv(n))}.', '약수의 개수는 소인수분해한 뒤 「지수 + 1」을 모두 곱해요.', '약수는 각 소인수를 몇 개씩 고를지 정하면 하나씩 만들어지고, 0개도 고를 수 있어서 「지수 + 1」가지씩 곱해요.'));
    case 1:
      final a = rnd(r, 1, 5), b = rnd(r, 1, 3), c = rnd(r, 0, 2);
      final n = ipow(2, a) * ipow(3, b) * ipow(5, c);
      final ans = a * (b + 1) * (c + 1);
      return m1Num('${facText(n)}의 약수 중 짝수의 개수는?', ans,
          trig('짝수인 약수는 2를 적어도 하나 가져야 하니 2의 지수는 1부터 $a까지 $a가지예요. 나머지는 그대로 곱해서 $a × ${(b + 1) * (c + 1)} = ${yo(ans)}.',
              '「짝수인 약수」는 2의 지수를 0이 아닌 것만 골라 세요.', '짝수는 2를 적어도 하나 가져야 해서 2의 지수는 0을 빼고 고르고, 다른 소인수는 그대로 골라요.'));
    default:
      final a = rnd(r, 1, 4), b = rnd(r, 1, 3), c = rnd(r, 1, 2);
      final n = ipow(2, a) * ipow(3, b) * ipow(5, c);
      final k = pick(r, const [6, 10, 15]);
      final need = factorMap(k);
      var ans = 1;
      final parts = <String>[];
      for (final (p, e) in [(2, a), (3, b), (5, c)]) {
        final lo = need[p] ?? 0;
        ans *= e - lo + 1;
        parts.add('$p의 지수 $lo~$e: ${e - lo + 1}가지');
      }
      return m1Num('${facText(n)}의 약수 중 $k의 배수의 개수는?', ans,
          trig('$k = ${facText(k)}이니 약수가 $k의 배수이려면 ${parts.join(', ')}. 곱하면 ${yo(ans)}.', '「k의 배수인 약수」는 k의 소인수 지수를 최소한으로 깔고 남은 지수만 골라요.', 'k의 배수인 약수는 k를 반드시 품어야 하니, k의 소인수만큼은 꼭 넣고 남은 지수에서만 골라요.'));
  }
}

ElemAdvancedItem _lv2Square(Random r) {
  final n = _smooth(r, max: 1500, needOdd: true);
  final f = factorMap(n);
  final odd = [for (final e in f.entries) if (e.value.isOdd) e.key];
  final k = odd.fold(1, (a, b) => a * b);
  if (k == n) return _lv2Square(r);
  final odds = odd.join(', ');
  switch (rnd(r, 0, 2)) {
    case 0:
      return m1Num('$n에 자연수 x를 곱하여 어떤 자연수의 제곱이 되게 하려고 한다. 가장 작은 x의 값은?', k,
          trig('$n = ${facText(n)}에서 지수가 홀수인 소인수는 ${yo(odds)}. 이것을 하나씩 더 곱하면 모든 지수가 짝수가 되니 x = ${yo(k)}.',
              '제곱수는 소인수분해했을 때 모든 지수가 짝수예요.', '어떤 수를 제곱하면 소인수의 지수가 모두 2배가 되니, 제곱수는 모든 지수가 짝수예요.'));
    case 1:
      return m1Num('${m1Eul(n)} 자연수 x로 나누어 어떤 자연수의 제곱이 되게 하려고 한다. 가장 작은 x의 값은?', k,
          trig('$n = ${facText(n)}에서 지수가 홀수인 소인수 ${m1Eul(odds)} 하나씩 덜어 내면 돼요. 그래서 x = ${yo(k)}.', '나누어 제곱수를 만들 때도 「지수가 홀수인 소인수」만 보면 돼요.', '나누어도 지수가 홀수인 소인수만 하나씩 줄이면 모든 지수가 짝수가 되어 제곱수가 돼요.'));
    default:
      return m1Num('$n에 자연수 x를 곱하여 어떤 자연수의 제곱이 되게 하려고 한다. x의 값 중 두 번째로 작은 값은?', k * 4,
          trig('가장 작은 x는 ${m1Eul(odds)} 곱한 ${yo(k)}. 그다음은 여기에 제곱수 4를 더 곱한 $k × 4 = ${yo(k * 4)}.', 'x = (가장 작은 값) × (제곱수) 꼴로 커져요. 두 번째는 × 2² = × 4예요.', '이미 제곱수가 된 수에 제곱수를 더 곱해도 지수가 모두 짝수로 남아서 여전히 제곱수예요.'));
  }
}

String _facOf(Map<int, int> m) => [for (final p in (m.keys.toList()..sort())) if (m[p]! > 0) pw(p, m[p]!)].join(' × ');

ElemAdvancedItem _lv2GcdLcm(Random r) {
  final ps = [2, 3, pick(r, const [5, 7])];
  final a = {for (final p in ps) p: rnd(r, 0, 3)};
  final b = {for (final p in ps) p: rnd(r, 0, 3)};
  if (ps.where((p) => a[p] != b[p]).length < 2 || ps.where((p) => a[p]! > 0 && b[p]! > 0).isEmpty) return _lv2GcdLcm(r);
  final g = {for (final p in ps) p: min(a[p]!, b[p]!)};
  final l = {for (final p in ps) p: max(a[p]!, b[p]!)};
  final mixed1 = {for (final p in ps) p: p == ps[0] ? max(a[p]!, b[p]!) : min(a[p]!, b[p]!)};
  final mixed2 = {for (final p in ps) p: p == ps[1] ? max(a[p]!, b[p]!) : min(a[p]!, b[p]!)};
  final mixed3 = {for (final p in ps) p: p == ps[2] ? max(a[p]!, b[p]!) : min(a[p]!, b[p]!)};
  final sum = {for (final p in ps) p: a[p]! + b[p]!};
  final askG = r.nextBool();
  final ans = _facOf(askG ? g : l);
  final wrong = [_facOf(askG ? l : g), _facOf(mixed1), _facOf(mixed2), _facOf(mixed3), _facOf(sum)];
  if (ans.isEmpty || wrong.where((w) => w != ans && w.isNotEmpty).toSet().length < 4) return _lv2GcdLcm(r);
  return m1Choice(r, '두 수 ${_facOf(a)}, ${_facOf(b)}의 ${askG ? '최대공약수' : '최소공배수'}는?', ans, wrong.where((w) => w.isNotEmpty),
      trig(askG ? '최대공약수는 공통인 소인수를 지수가 작은 쪽으로 곱하니 ${yo(ans)}.' : '최소공배수는 모든 소인수를 지수가 큰 쪽으로 곱하니 ${yo(ans)}.',
          '최대공약수는 「공통 · 작은 지수」, 최소공배수는 「모두 · 큰 지수」예요.', '공약수는 두 수 모두를 나누어야 해서 공통인 소인수를 작은 지수로, 공배수는 두 수를 모두 품어야 해서 모든 소인수를 큰 지수로 곱해요.'));
}

HapStmt _stCount(Random r, bool truth) {
  final n = _smooth(r, max: 1000);
  final shown = truth ? ndiv(n) : ndiv(n) + pick(r, const [-2, -1, 1, 2]);
  return (text: '$n의 약수는 $shown개이다.', truth: shown == ndiv(n), why: '$n = ${facText(n)}이니 약수는 ${_expList(n)} = ${ndiv(n)}개예요.');
}

HapStmt _stPrime(Random r, bool truth) {
  if (!truth && r.nextInt(4) == 0) return (text: '1은 소수이다.', truth: false, why: '1은 약수가 1개뿐이라 소수도 합성수도 아니에요.');
  final pool = truth ? [for (var k = 11; k < 100; k++) if (isPrime(k)) k] : const [51, 57, 87, 91, 39, 69, 93, 77, 63, 81];
  final p = pick(r, pool);
  return (
    text: '${m1Eun(p)} 소수이다.',
    truth: isPrime(p),
    why: isPrime(p) ? '$p의 약수는 1과 $p뿐이에요.' : '$p = ${facText(p)}라서 합성수예요.',
  );
}

HapStmt _stCoprime(Random r, bool truth) {
  final pair = retry(() => (rnd(r, 8, 60), rnd(r, 8, 60)), ((int, int) q) => q.$1 < q.$2 && (gcd(q.$1, q.$2) == 1) == truth);
  final g = gcd(pair.$1, pair.$2);
  return (
    text: '${m1Wa(pair.$1)} ${m1Eun(pair.$2)} 서로소이다.',
    truth: g == 1,
    why: g == 1 ? '최대공약수가 1이라 서로소예요.' : '최대공약수가 ${yo(g)}. 서로소가 아니에요.',
  );
}

HapStmt _stLcm(Random r, bool truth) {
  final a = rnd(r, 4, 30), b = rnd(r, 4, 30);
  if (a == b || gcd(a, b) == 1) return _stLcm(r, truth);
  final l = lcm(a, b);
  final shown = truth ? l : a * b;
  return (text: '${m1Wa(a)} $b의 최소공배수는 $shown이다.', truth: shown == l, why: '${facText(a)}, ${facText(b)}에서 큰 지수로 곱하면 최소공배수는 ${yo(l)}.');
}

ElemAdvancedItem _lv2Hap(Random r) => m1Hap(
      '자연수의 소인수분해에 대하여',
      m1HapStmts(r, [(t) => _stCount(r, t), (t) => _stPrime(r, t), (t) => _stCoprime(r, t), (t) => _stLcm(r, t)]),
      '〈보기〉는 한 줄씩 소인수분해해서 확인하고, 마지막에 조합을 골라요.',
    );

ElemAdvancedItem _lv2Compare(Random r) {
  final n = _smooth(r, max: 1000);
  final f = factorMap(n);
  if (f.values.every((e) => e == 1)) return _lv2Compare(r);
  final right = ndiv(n);
  final exps = f.values.toList();
  final kind = rnd(r, 0, 2);
  final wrongVal = kind == 0 ? exps.fold(1, (a, e) => a * e) : exps.fold(0, (a, e) => a + e) + 1;
  if (wrongVal == right) return _lv2Compare(r);
  final good = '$n = ${facText(n)}이므로 약수의 개수는 ${_expList(n)} = $right이다. 따라서 답은 $right이다.';
  final bad = kind == 0
      ? '$n = ${facText(n)}이므로 지수끼리 곱하여 ${exps.join(' × ')} = $wrongVal이다. 따라서 답은 $wrongVal이다.'
      : '$n = ${facText(n)}이므로 지수를 모두 더하고 1을 더하여 ${exps.join(' + ')} + 1 = $wrongVal이다. 따라서 답은 $wrongVal이다.';
  final sound = rnd(r, 0, 2);
  final s1 = sound == 1 ? bad : good;
  final s2 = sound == 2 ? bad : good;
  final alt = '$n = ${facText(n)}에서 소인수마다 고를 수 있는 지수의 가짓수를 곱하면 ${_expList(n)} = $right이다. 따라서 답은 $right이다.';
  return m1Compare('$n의 약수의 개수는?', s1, sound != 1, sound == 0 ? alt : s2, sound != 2, '$right',
      trig(sound == 0 ? '두 풀이 모두 「지수 + 1」을 곱해 ${yo(right)}.' : '「지수 + 1」을 곱해야 해요. 지수끼리 곱하거나 더하면 0승(소인수를 안 고르는 경우)을 빼먹어요. 바른 답은 ${yo(right)}.',
          '각 소인수마다 지수를 0부터 고를 수 있으니 「지수 + 1」가지씩이에요.', '각 소인수의 지수를 고르는 방법이 서로 독립이라 곱의 법칙으로 「지수 + 1」을 곱해요.'));
}

ElemAdvancedItem m1PrimeLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Count(r),
      1 => _lv2Square(r),
      2 => _lv2GcdLcm(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Inverse(Random r) {
  final (p0, p1, p2) = pick(r, const [(2, 3, 5), (2, 5, 3), (3, 5, 2), (2, 7, 3), (3, 2, 7), (5, 2, 3)]);
  final known = rnd(r, 1, 3), a = rnd(r, 1, 6);
  final third = r.nextBool();
  final k = (a + 1) * (known + 1) * (third ? 2 : 1);
  final expr = third ? '$p0ᵃ × ${pw(p1, known)} × $p2' : '$p0ᵃ × ${pw(p1, known)}';
  return m1Num('자연수 $expr의 약수의 개수가 $k일 때, 자연수 a의 값은?', a,
      trig('약수의 개수는 (a + 1) × ${known + 1}${third ? ' × 2' : ''} = $k이니 a + 1 = ${a + 1}, a = ${yo(a)}.', '약수의 개수 식을 세운 뒤 「지수 + 1」을 거꾸로 풀어요.', '약수의 개수 공식이 곱셈 식이라서 아는 부분으로 나누면 모르는 지수를 구하는 방정식이 돼요.'));
}

ElemAdvancedItem _lv3GcdLcm(Random r) {
  final g = rnd(r, 2, 12);
  // M1-PRIME-L3-GCD-INTERVAL-01: original variant after local workbook gap review.
  if (r.nextInt(3) == 0) {
    final p = pick(r, const [2, 3, 5, 7]);
    final lowK = rnd(r, 2, 8);
    final highK = lowK + rnd(r, 5, 12);
    final lo = g * lowK, hi = g * highK, known = g * p;
    final total = highK - lowK + 1;
    final excluded = highK ~/ p - (lowK - 1) ~/ p;
    final count = total - excluded;
    return m1Num(
        '$lo 이상 $hi 이하의 자연수 x 중 두 수 $known, x의 최대공약수가 $g인 경우는 몇 개인가?',
        count,
        trig(
            'x는 $g의 배수이므로 x = $g × k로 놓으면 k는 $lowK 이상 $highK 이하예요. $known = $g × $p이므로 k와 $p의 공약수가 1뿐이어야 해요. k 후보 $total개 중 $p의 배수 $excluded개를 빼면 $count개예요.',
            '최대공약수가 주어졌지만 최소공배수는 없어요. 두 수를 최대공약수로 나눈 뒤 서로소인지 보세요.',
            'k가 소수 $p의 배수이면 두 수에는 $g뿐 아니라 $g × $p도 공약수예요. 그래서 그런 k는 빼야 해요.',
            '개수가 헷갈리면 k를 작은 값부터 적고 $p의 배수에 줄을 그어 보세요. 범위 양끝을 모두 포함해요.'));
  }
  final (p, q) = retry(() => (rnd(r, 1, 9), rnd(r, 2, 11)), ((int, int) t) => t.$1 != t.$2 && gcd(t.$1, t.$2) == 1);
  final a = g * p, b = g * q, l = g * p * q;
  if (r.nextBool()) {
    return m1Num('두 자연수 A, B의 최대공약수가 $g, 최소공배수가 $l이다. A = $a일 때, B의 값은?', b,
        trig('A × B = (최대공약수) × (최소공배수)이니 $a × B = $g × $l, B = ${g * l} ÷ $a = ${yo(b)}.', '두 수의 곱 = 최대공약수 × 최소공배수를 먼저 떠올려요.', 'A = Ga, B = Gb(a, b 서로소)이면 A × B = G × Gab = G × L이라서 두 수의 곱은 최대공약수와 최소공배수의 곱이에요.', '구한 수가 주어진 최대공약수와 최소공배수를 실제로 갖는지 확인해요.'));
  }
  return m1Num('두 자연수의 곱이 ${a * b}이고 최대공약수가 $g일 때, 두 수의 최소공배수는?', l,
      trig('(두 수의 곱) = (최대공약수) × (최소공배수)이니 최소공배수는 ${a * b} ÷ $g = ${yo(l)}.', '곱 · 최대공약수 · 최소공배수 중 둘을 알면 나머지 하나가 나와요.', '(두 수의 곱) = (최대공약수) × (최소공배수)는 세 양 사이의 등식이라 둘을 알면 나머지 하나를 구할 수 있어요.', '구한 수가 주어진 최대공약수와 최소공배수를 실제로 갖는지 확인해요.'));
}

ElemAdvancedItem _lv3Remainder(Random r) {
  if (r.nextBool()) {
    final g = rnd(r, 6, 24);
    final r1 = rnd(r, 1, g - 1), r2 = rnd(r, 1, g - 1);
    final (m1, m2) = retry(() => (rnd(r, 3, 12), rnd(r, 3, 12)), ((int, int) t) => t.$1 < t.$2 && gcd(t.$1, t.$2) == 1);
    final a = g * m1 + r1, b = g * m2 + r2;
    return m1Num('어떤 자연수로 ${m1Eul(a)} 나누면 나머지가 $r1이고, ${m1Eul(b)} 나누면 나머지가 $r2이다. 이러한 자연수 중 가장 큰 수는?', g,
        trig('${m1Wa(a - r1)} ${m1Eun(b - r2)} 모두 그 수로 나누어떨어져요. 두 수의 최대공약수는 ${yo(g)}. 나머지 $r1, $r2보다 커야 하는데 ${m1Eun(g)} 조건을 만족해요.',
            '「나누면 나머지가 r」은 (수 − r)이 나누어떨어진다는 뜻이에요. 공통으로 나누는 가장 큰 수는 최대공약수예요.', '나머지를 빼면 그 수로 나누어떨어지니, 여러 수를 모두 나누어떨어지게 하는 가장 큰 수는 최대공약수예요.'));
  }
  final ds = retry(() => pickDistinct(r, 3, 2, 12), (List<int> d) => lcm(lcm(d[0], d[1]), d[2]) <= 200 && lcm(lcm(d[0], d[1]), d[2]) > d[2]);
  final l = lcm(lcm(ds[0], ds[1]), ds[2]);
  final rem = rnd(r, 1, ds[0] - 1);
  return m1Num('${ds.join(', ')} 중 어느 수로 나누어도 나머지가 $rem인 자연수 중 $rem보다 큰 가장 작은 수는?', l + rem,
      trig('그 수에서 ${m1Eul(rem)} 뺀 수는 ${ds.join(', ')}의 공배수예요. 가장 작은 공배수는 최소공배수 $l이니 답은 $l + $rem = ${yo(l + rem)}.', '「나머지가 모두 같다」면 그 나머지를 빼고 최소공배수를 생각해요.', '나머지가 모두 같으면 그 나머지를 뺀 수가 여러 수로 모두 나누어떨어져서 공배수가 돼요.'));
}

HapStmt _stEven(Random r, bool truth) {
  final a = rnd(r, 1, 4), b = rnd(r, 1, 3);
  final n = ipow(2, a) * ipow(3, b);
  final right = a * (b + 1);
  final shown = truth ? right : (a + 1) * (b + 1);
  return (text: '$n의 약수 중 짝수는 $shown개이다.', truth: shown == right, why: '$n = ${facText(n)}에서 2의 지수를 ${a == 1 ? '1 한 가지로' : '1~$a의 $a가지로'} 골라 $a × ${b + 1} = $right개예요.');
}

HapStmt _stSquare(Random r, bool truth) {
  final n = truth ? pick(r, const [36, 100, 144, 196, 225, 324, 400, 441, 576, 900]) : pick(r, const [48, 72, 108, 200, 288, 392, 500, 54, 90, 162]);
  final sq = sqrt(n).round();
  final isSq = sq * sq == n;
  return (
    text: '$n의 약수의 개수는 홀수이다.',
    truth: ndiv(n).isOdd,
    why: '$n = ${facText(n)}이니 약수는 ${ndiv(n)}개예요. ${isSq ? '제곱수라서 홀수 개예요.' : '제곱수가 아니라서 짝수 개예요.'}',
  );
}

HapStmt _stProduct(Random r, bool truth) {
  final a = rnd(r, 6, 30), b = rnd(r, 6, 30);
  if (a == b) return _stProduct(r, truth);
  final g = gcd(a, b), l = lcm(a, b);
  final shown = truth ? a * b : a * b + g;
  return (text: '${m1Wa(a)} $b의 최대공약수와 최소공배수의 곱은 $shown이다.', truth: shown == g * l, why: '최대공약수 $g, 최소공배수 $l이고 곱은 두 수의 곱 $a × $b = ${yo(a * b)}.');
}

ElemAdvancedItem _lv3Hap(Random r) => m1Hap(
      '약수와 배수에 대하여',
      m1HapStmts(r, [(t) => _stEven(r, t), (t) => _stSquare(r, t), (t) => _stProduct(r, t), (t) => _stCount(r, t)]),
      '「약수의 개수가 홀수 ⇔ 제곱수」, 「두 수의 곱 = 최대공약수 × 최소공배수」는 〈보기〉 단골이에요.',
    );

ElemAdvancedItem _lv3Compare(Random r) {
  final g = rnd(r, 2, 9);
  final (p, q) = retry(() => (rnd(r, 2, 7), rnd(r, 2, 9)), ((int, int) t) => t.$1 != t.$2 && gcd(t.$1, t.$2) == 1);
  final a = g * p, b = g * q, l = g * p * q;
  final bad = l ~/ a;
  final good1 = 'A × B = (최대공약수) × (최소공배수)이므로 B = $g × $l ÷ $a = $b이다. 따라서 답은 $b이다.';
  final good2 = 'A = $g × $p이고 B = $g × k (k는 ${m1Wa(p)} 서로소)로 놓으면 최소공배수는 $g × $p × k = $l이므로 k = $q, B = $b이다. 따라서 답은 $b이다.';
  final badS = '최소공배수를 A로 나누면 B이므로 B = $l ÷ $a = $bad이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('두 자연수 A, B의 최대공약수가 $g, 최소공배수가 $l이다. A = $a일 때, B의 값은?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2,
      sound != 2, '$b',
      trig(sound == 0 ? '두 풀이 모두 옳아요. B = ${yo(b)}.' : '최소공배수 ÷ A는 B가 아니라 B ÷ (최대공약수)예요. 바른 답은 B = ${yo(b)}.',
          'A = G × a, B = G × b(a, b 서로소)로 놓으면 최소공배수는 G × a × b예요.', 'a와 b가 서로소라서 공통인 G를 한 번만 쓰고 남은 a, b를 모두 곱해야 두 수를 모두 품는 가장 작은 수가 돼요.'));
}

ElemAdvancedItem m1PrimeLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Inverse(r),
      1 => _lv3GcdLcm(r),
      2 => _lv3Remainder(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

int _legendre(int n, int p) {
  var e = 0, q = p;
  while (q <= n) {
    e += n ~/ q;
    q *= p;
  }
  return e;
}

ElemAdvancedItem _lv4Few(Random r) {
  final n = rnd(r, 30, 400);
  if (r.nextBool()) {
    final ps = [for (final p in primesUpTo(25)) if (p * p <= n) p];
    return m1Num('1부터 $n까지의 자연수 중 약수가 3개인 수의 개수는?', ps.length,
        trig('약수가 3개인 수는 (소수)² 꼴이에요. p² ≤ $n인 소수 p는 ${m1Ro(ps.join(', '))} ${ps.length}개예요.', '약수의 개수 3 = 2 + 1이니 소인수 하나, 지수 2인 수만 돼요.', '약수의 개수가 3이면 (지수 + 1)의 곱이 3인데 3은 소수라서 소인수가 하나, 지수가 2뿐이에요.'));
  }
  final s = sqrt(n).floor();
  return m1Num('1부터 $n까지의 자연수 중 약수의 개수가 홀수인 수의 개수는?', s,
      trig('약수의 개수가 홀수인 수는 제곱수예요. $s² = ${s * s} ≤ $n < ${(s + 1) * (s + 1)}이니 1², 2², …, $s²의 $s개예요.', '약수는 짝을 지어 나오는데, 짝이 자기 자신인 제곱수만 홀수 개예요.', '약수 d마다 짝 {N/d}가 있어서 보통 짝수 개인데, 짝이 자기 자신인 경우는 제곱수일 때뿐이에요.'));
}

ElemAdvancedItem _lv4Factorial(Random r) {
  final n = rnd(r, 10, 60);
  if (r.nextInt(3) == 0) {
    final z = _legendre(n, 5);
    return m1Num('1 × 2 × 3 × … × ${m1Eul(n)} 계산하였을 때, 끝자리부터 연속하여 나오는 0의 개수는?', z,
        trig('10 = 2 × 5이고 2는 충분히 많으니 5의 지수만 세요. ${n ~/ 5}${n >= 25 ? ' + ${n ~/ 25}' : ''} = ${yo(z)}.', '끝자리 0의 개수 = 소인수 5의 개수(25의 배수는 5를 두 번 가져요).', '끝자리 0은 10 = 2 × 5에서 생기고, 곱 안에 2는 5보다 훨씬 많아서 5의 개수만큼 0이 생겨요.'));
  }
  final p = pick(r, const [2, 3, 5]);
  final e = _legendre(n, p);
  final parts = <String>[];
  for (var q = p; q <= n; q *= p) {
    parts.add('${n ~/ q}');
  }
  return m1Num('1 × 2 × 3 × … × ${m1Eul(n)} 소인수분해하였을 때, 소인수 $p의 지수는?', e,
      trig('$p의 배수, $p²의 배수, …가 소인수 ${m1Eul(p)} 하나씩 더 줘요. ${parts.join(' + ')} = ${yo(e)}.', '「p의 배수 개수 + p²의 배수 개수 + …」로 한 번에 세요.', 'p의 배수에서 p를 하나씩, p²의 배수에서 두 번째 p를, p³의 배수에서 세 번째 p를 세면 겹치지 않고 모두 세어져요.'));
}

ElemAdvancedItem _lv4Frac(Random r) {
  if (r.nextBool()) {
    final (n1, d1, n2, d2) = retry(() {
      final g = rnd(r, 2, 6);
      final a = g * rnd(r, 1, 5), b = g * rnd(r, 1, 5);
      return (a, rnd(r, 2, 15), b, rnd(r, 2, 15));
    }, ((int, int, int, int) t) => gcd(t.$1, t.$2) == 1 && gcd(t.$3, t.$4) == 1 && t.$1 != t.$3 && t.$2 != t.$4 && lcm(t.$2, t.$4) <= 120);
    final p = lcm(d1, d2), q = gcd(n1, n2);
    return m1FrChoice(r, '두 분수 ${fr(n1, d1)}, ${fr(n2, d2)}의 어느 것에 곱해도 그 결과가 자연수가 되는 가장 작은 분수는?', p, q,
        [(q, p), (p, 1), (lcm(n1, n2), gcd(d1, d2)), (p, n1 * n2), (d1 * d2, q)],
        trig('곱하는 분수를 {P/Q}라 하면 P는 두 분모 ${m1Wa(d1)} $d2의 공배수, Q는 두 분자 ${m1Wa(n1)} $n2의 공약수여야 해요. 가장 작게 하려면 P = (최소공배수) $p, Q = (최대공약수) $q이니 답은 ${yo(fr(p, q))}.',
            '분수 × {P/Q}가 자연수가 되려면 P는 모든 분모의 공배수, Q는 모든 분자의 공약수예요. 가장 작은 값은 {(분모의 최소공배수)/(분자의 최대공약수)}예요.', '분모를 지우려면 곱하는 분수의 분자가 모든 분모의 배수여야 하고, 분자를 나누어떨어지게 하려면 분모가 모든 분자의 약수여야 해요.'));
  }
  final (a, b) = retry(() => (rnd(r, 12, 60), rnd(r, 12, 60)), ((int, int) t) => t.$1 > t.$2 && gcd(t.$1, t.$2) > 1 && gcd(t.$1, t.$2) < t.$2);
  final l = lcm(a, b);
  final askA = r.nextBool();
  return m1Num('톱니의 수가 각각 $a, $b인 두 톱니바퀴 A, B가 서로 맞물려 돌고 있다. 처음 맞물렸던 두 톱니가 다시 처음으로 맞물리는 것은 ${askA ? 'A' : 'B'}가 몇 바퀴 회전한 후인가?',
      askA ? l ~/ a : l ~/ b,
      trig('맞물린 톱니 수가 ${m1Wa(a)} $b의 공배수일 때 다시 만나요. 처음은 최소공배수 $l개이니 ${askA ? 'A는 $l ÷ $a = ${l ~/ a}' : 'B는 $l ÷ $b = ${l ~/ b}'}바퀴예요.',
          '두 톱니바퀴가 처음 다시 만날 때까지 지나간 톱니 수는 두 톱니 수의 최소공배수예요.', '두 톱니바퀴가 처음 위치로 함께 돌아오려면 지나간 톱니 수가 두 톱니 수의 공배수여야 하고, 처음은 최소공배수일 때예요.'));
}

HapStmt _stFew(Random r, bool truth) {
  final n = rnd(r, 30, 300);
  final c = [for (final p in primesUpTo(20)) if (p * p <= n) p].length;
  final shown = truth ? c : c + pick(r, const [-1, 1]);
  return (text: '1부터 $n까지의 자연수 중 약수가 3개인 수는 $shown개이다.', truth: shown == c, why: '(소수)² ≤ $n인 수를 세면 $c개예요.');
}

HapStmt _stLeg(Random r, bool truth) {
  final n = rnd(r, 10, 40);
  final e = _legendre(n, 2);
  final shown = truth ? e : n ~/ 2;
  if (!truth && shown == e) return _stLeg(r, truth);
  return (text: '1 × 2 × … × ${m1Eul(n)} 소인수분해하면 소인수 2의 지수는 $shown이다.', truth: shown == e, why: '2의 배수 · 4의 배수 · 8의 배수 …의 개수를 더하면 ${yo(e)}.');
}

HapStmt _stCommon(Random r, bool truth) {
  final a = rnd(r, 12, 90), b = rnd(r, 12, 90);
  if (a == b || gcd(a, b) < 4) return _stCommon(r, truth);
  final g = gcd(a, b), c = ndiv(g);
  final shown = truth ? c : c + pick(r, const [-1, 1, 2]);
  return (text: '${m1Wa(a)} $b의 공약수는 $shown개이다.', truth: shown == c, why: '공약수는 최대공약수 $g의 약수이니 $c개예요.');
}

ElemAdvancedItem _lv4Hap(Random r) => m1Hap(
      '자연수의 성질에 대하여',
      m1HapStmts(r, [(t) => _stFew(r, t), (t) => _stLeg(r, t), (t) => _stCommon(r, t), (t) => _stSquare(r, t)]),
      '「공약수 = 최대공약수의 약수」, 「약수 3개 = 소수의 제곱」처럼 세는 대상을 다른 말로 바꿔요.',
    );

ElemAdvancedItem _lv4Compare(Random r) {
  final n = rnd(r, 25, 60);
  final p = pick(r, const [2, 3]);
  final e = _legendre(n, p);
  final bad = n ~/ p;
  if (bad == e) return _lv4Compare(r);
  final parts = <String>[];
  for (var q = p; q <= n; q *= p) {
    parts.add('${n ~/ q}');
  }
  final good1 = '$p의 배수 ${n ~/ p}개, $p²의 배수 ${n ~/ (p * p)}개, …를 모두 더하면 ${parts.join(' + ')} = $e이다. 따라서 답은 $e이다.';
  final good2 = '$n ÷ $p의 몫을 다시 $p로 나누는 일을 몫이 0이 될 때까지 하며 몫을 더하면 ${parts.join(' + ')} = $e이다. 따라서 답은 $e이다.';
  final badS = '1부터 $n까지 $p의 배수는 $bad개이므로 지수는 $bad이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('1 × 2 × 3 × … × ${m1Eul(n)} 소인수분해하였을 때, 소인수 $p의 지수는?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$e',
      trig(sound == 0 ? '두 풀이는 같은 계산을 다르게 설명했을 뿐이고 답은 ${yo(e)}.' : '$p²의 배수는 소인수 ${m1Eul(p)} 두 번 가지고 있어요. $p의 배수만 세면 모자라요. 바른 답은 ${yo(e)}.',
          'p²의 배수, p³의 배수는 p를 한 번씩 더 줘요.', 'p²의 배수는 p를 두 개 이상 가져서 p의 배수로 셀 때 하나, p²의 배수로 셀 때 또 하나를 세는 거예요.'));
}

ElemAdvancedItem m1PrimeLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Few(r),
      1 => _lv4Factorial(r),
      2 => _lv4Frac(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m1PrimeLadder = ElemAdvancedLadder(
  unitId: 'm1-prime',
  treeId: '중1-소인-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '약수의 개수 · 제곱수 만들기 · 최대공약수와 최소공배수',
      summary: '소인수분해로 약수의 개수를 세고, 제곱수를 만드는 가장 작은 수를 찾고, 소인수분해 꼴의 최대공약수 · 최소공배수를 구해요.',
      typeTitles: const ['약수의 개수(짝수 · 배수인 약수)', '제곱수 만들기', '최대공약수 · 최소공배수', '〈보기〉 판단', '풀이 1 vs 풀이 2'],
      seconds: 70,
      gen: m1PrimeLv2,
      guideSource: m1PrimeGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '지수 거꾸로 찾기 · 곱 = 최대공약수 × 최소공배수 · 나머지 조건',
      summary: '약수의 개수로 지수를 거꾸로 구하고, 두 수의 곱과 최대공약수 · 최소공배수의 관계를 쓰고, 나머지 조건을 최대공약수 · 최소공배수로 바꿔요.',
      typeTitles: const ['약수의 개수로 지수 찾기', '최대공약수 × 최소공배수', '나머지 조건', '〈보기〉 판단', '풀이 1 vs 풀이 2'],
      seconds: 90,
      gen: m1PrimeLv3,
      guideSource: m1PrimeGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '약수의 개수로 세기 · 연속한 곱의 소인수 · 분수와 톱니바퀴',
      summary: '약수가 3개 · 홀수 개인 수를 세고, 1부터 n까지의 곱에서 소인수의 지수를 구하고, 분수 · 톱니바퀴 문제를 최소공배수로 풀어요.',
      typeTitles: const ['약수가 3개 · 홀수 개인 수', '1 × 2 × … × n의 소인수', '분수 · 톱니바퀴', '〈보기〉 판단', '풀이 1 vs 풀이 2'],
      seconds: 110,
      gen: m1PrimeLv4,
      guideSource: m1PrimeGuideLv4,
    ),
  ],
);
