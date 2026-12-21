/// 고3 「확률과 통계」 3단원 「통계」 (고3 과정 grade 12, 2022 개정 확률과 통계 셋째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h3-stat.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h3_stat_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2 → 최상위) → 대단원 평가.
///
/// 소단원
/// - 고3-통계-01 이산확률변수와 기댓값 · 분산 (확률질량함수, E(X), V(X) = E(X²) − {E(X)}², σ(X), E(aX + b) · V(aX + b) · σ(aX + b))
/// - 고3-통계-02 이항분포 (B(n, p), P(X = r) = ₙCᵣpʳqⁿ⁻ʳ, E(X) = np, V(X) = npq, σ(X) = √{npq}, 큰 수의 법칙)
/// - 고3-통계-03 연속확률변수와 정규분포 (확률밀도함수의 넓이 1, N(m, σ²)의 대칭성 · 종 모양, 표준화 Z = {(X − m)/σ}, 표준정규분포표)
/// - 고3-통계-04 이항분포와 정규분포의 관계 (np ≥ 5 · nq ≥ 5이면 B(n, p)를 N(np, npq)로 근사, 표준화 확률)
/// - 고3-통계-05 통계적 추정 (모집단 · 표본, 표본평균 X̄의 분포 N(m, {σ²/n}), 모평균의 신뢰구간, 신뢰구간의 길이와 표본의 크기 · 신뢰도)
///
/// 단계 key 규칙은 고2 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_stat_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 확률과 통계 「통계」 성취기준: [12확통03-01] 확률변수와 확률분포, [12확통03-02] 이산확률변수의 기댓값 · 표준편차,
/// [12확통03-03] 이항분포, [12확통03-04] 정규분포, [12확통03-05] 표본평균의 분포, [12확통03-06] 모평균의 추정.
const List<String> _codesDisc = ['12확통03-01', '12확통03-02'];
const List<String> _codesBin = ['12확통03-03'];
const List<String> _codesNorm = ['12확통03-01', '12확통03-04'];
const List<String> _codesApprox = ['12확통03-03', '12확통03-04'];
const List<String> _codesEst = ['12확통03-05', '12확통03-06'];
const List<String> _codesAll = ['12확통03-01', '12확통03-02', '12확통03-03', '12확통03-04', '12확통03-05', '12확통03-06'];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

bool _coin(Random r) => r.nextBool();

/// 확률분포 하나: 값 목록과 분모를 골라 양의 분자로 나눈다.
Dist _randDist(Random r) {
  final xs = pick(r, const [
    [0, 1, 2],
    [0, 1, 2, 3],
    [1, 2, 3],
    [1, 2, 3, 4],
    [-1, 0, 1],
    [-1, 0, 1, 2],
    [0, 2, 4],
    [1, 3, 5],
    [2, 4, 6, 8],
  ]);
  final den = pick(r, [for (final d in const [4, 5, 6, 8, 10, 12]) if (d >= xs.length + 1) d]);
  final nums = splitInto(r, den, xs.length);
  return (xs, [for (final k in nums) Fr(k, den)]);
}

ElemTableFigure _distFig(Dist d) => distTable([for (final x in d.$1) numText(x)], [for (final p in d.$2) p.text]);

const String _distLead = '확률변수 X의 확률분포를 표로 나타내면 다음과 같다.';
const String _ab = '(단, a, b는 상수이다.)';

// ───────────────────────── 1. 이산확률변수와 기댓값 · 분산 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('이산확률변수 X의 확률질량함수 P(X = x)의 값은 모두 0 이상 1 이하이다.', true, '확률이라서 0 ≤ P(X = x) ≤ 1이에요'),
  ('이산확률변수 X가 가질 수 있는 모든 값에 대한 확률을 더하면 0이다.', false, '모든 경우의 확률을 더하면 1이에요. 확률분포 표의 합계 칸이 1인 까닭이에요'),
  ('이산확률변수 X가 가질 수 있는 모든 값에 대한 확률을 더하면 1이다.', true, '일어날 수 있는 모든 경우를 모은 것이라 합이 1이에요'),
  ('이산확률변수 X의 기댓값 E(X)는 X가 가질 수 있는 각 값과 그 확률의 곱을 모두 더한 것이다.', true, 'E(X) = x₁p₁ + x₂p₂ + … + xₙpₙ이에요'),
  ('V(X) = E(X²) − {E(X)}²이다.', true, '분산은 「제곱의 평균 빼기 평균의 제곱」이에요'),
  ('V(X) = E(X²) − E(X)이다.', false, 'E(X)를 제곱해서 빼야 해요. V(X) = E(X²) − {E(X)}²이에요'),
  ('V(X) = {E(X)}² − E(X²)이다.', false, '빼는 순서가 거꾸로예요. V(X) = E(X²) − {E(X)}²이고, 이 값은 0 이상이에요'),
  ('σ(X) = √{V(X)}이다.', true, '표준편차는 분산의 양의 제곱근이에요'),
  ('σ(X) = {V(X)}²이다.', false, '표준편차는 분산을 제곱한 것이 아니라 분산의 양의 제곱근 √{V(X)}예요'),
  ('E(aX + b) = aE(X) + b이다. $_ab', true, '모든 값에 a를 곱하고 b를 더하면 평균도 똑같이 a배 하고 b만큼 옮겨져요'),
  ('E(aX + b) = aE(X)이다. $_ab', false, '모든 값이 b만큼 옮겨지니 평균도 b만큼 옮겨져요. E(aX + b) = aE(X) + b예요'),
  ('V(aX + b) = a²V(X)이다. $_ab', true, '흩어진 정도는 a배로 늘어나니 분산은 a²배가 되고, b만큼 옮겨도 흩어진 정도는 그대로예요'),
  ('V(aX + b) = aV(X) + b이다. $_ab', false, '분산은 a²배가 되고 b는 영향을 주지 않아요. V(aX + b) = a²V(X)예요'),
  ('V(aX + b) = a²V(X) + b이다. $_ab', false, '모든 값을 b만큼 옮겨도 평균과의 차는 그대로라서 분산은 변하지 않아요. V(aX + b) = a²V(X)예요'),
  ('σ(aX + b) = |a|σ(X)이다. $_ab', true, '분산이 a²배라서 표준편차는 √{a²} = |a|배예요'),
  ('σ(−2X + 1) = −2σ(X)이다.', false, '표준편차는 음수가 될 수 없어요. σ(−2X + 1) = |−2|σ(X) = 2σ(X)예요'),
  ('확률변수 X의 분산은 음수일 수도 있다.', false, '분산은 (편차)²의 평균이라 언제나 0 이상이에요'),
  ('V(X + 3) = V(X)이다.', true, '모든 값을 3만큼 옮겨도 평균도 3만큼 옮겨져서 편차는 그대로예요'),
  ('V(X + 3) = V(X) + 3이다.', false, '모든 값을 3만큼 옮겨도 흩어진 정도는 그대로라서 V(X + 3) = V(X)예요'),
  ('E(X + 3) = E(X) + 3이다.', true, '모든 값이 3씩 커지면 평균도 3만큼 커져요'),
];

/// (a, b) 일차변환 계수(a ≠ 0, ±1 아님이 많게).
(int, int) _ab2(Random r) {
  final a = pick(r, const [2, 3, 4, 5, -2, -3, -1, 2, 3]);
  final b = pick(r, const [1, 2, 3, 5, -1, -2, -4, 0]);
  return (a, b);
}

/// E(aX + b) · V(aX + b) · σ(aX + b) O/X.
ElemProblem _linOx(Random r, int kind) {
  final (a, b) = _ab2(r);
  final m = rnd(r, -3, 8);
  final t = _coin(r);
  switch (kind) {
    case 0:
      final v = rnd(r, 1, 9);
      final ans = a * m + b;
      final wrongs = [a * m, m + b, a * (m + b)].where((w) => w != ans).toList();
      final shown = t ? ans : pick(r, wrongs);
      return h1Ox('확률변수 X에 대하여 E(X) = ${numText(m)}, V(X) = $v일 때, E(${linT(a, b)}) = ${numText(shown)}이다.', t,
          'E(${linT(a, b)}) = ${numText(a)}E(X)${b == 0 ? '' : (b > 0 ? ' + $b' : ' − ${-b}')} = ${numText(a)} × ${m < 0 ? '(${numText(m)})' : '$m'}${b == 0 ? '' : (b > 0 ? ' + $b' : ' − ${-b}')} = ${syo(numText(ans))}');
    case 1:
      final v = rnd(r, 1, 9);
      final ans = a * a * v;
      final wrongs = [a * v, a * a * v + b, a * v + b].where((w) => w != ans).toList();
      final shown = t ? ans : pick(r, wrongs);
      return h1Ox('확률변수 X에 대하여 E(X) = ${numText(m)}, V(X) = $v일 때, V(${linT(a, b)}) = ${numText(shown)}이다.', t,
          'V(${linT(a, b)}) = (${numText(a)})²V(X) = ${a * a} × $v = ${syo('$ans')}. 더하는 수는 분산에 영향을 주지 않아요');
    default:
      final s = rnd(r, 1, 6);
      final ans = a.abs() * s;
      final wrongs = [a * s, a * a * s, ans + b].where((w) => w != ans && w != 0).toList();
      final shown = t ? ans : pick(r, wrongs);
      return h1Ox('확률변수 X에 대하여 V(X) = ${s * s}일 때, σ(${linT(a, b)}) = ${numText(shown)}이다.', t,
          'σ(X) = √{${s * s}} = ${sira('$s')} σ(${linT(a, b)}) = |${numText(a)}|σ(X) = ${a.abs()} × $s = ${syo('$ans')}');
  }
}

/// 확률분포 표에서 상수 a 구하기: 한두 칸이 a · 2a.
(Dist, List<String>, Fr, int) _unknownDist(Random r) {
  while (true) {
    final d = _randDist(r);
    final k = d.$1.length;
    final i = r.nextInt(k);
    var j = r.nextInt(k);
    final two = r.nextBool() && k >= 3;
    if (!two) j = -1;
    if (j == i) continue;
    final coef = two ? 3 : 1;
    // a의 값: 표에 남은 확률로 맞춘다(i 칸 a, j 칸 2a).
    var known = fi(0);
    for (var q = 0; q < k; q++) {
      if (q != i && q != j) known = known + d.$2[q];
    }
    final a = (fi(1) - known) / fi(coef);
    if (a.n <= 0) continue;
    final probs = [for (final p in d.$2) p];
    probs[i] = a;
    if (j >= 0) probs[j] = a * fi(2);
    final cells = [for (var q = 0; q < k; q++) q == i ? 'a' : (q == j ? '2a' : probs[q].text)];
    return ((d.$1, probs), cells, a, coef);
  }
}

ElemProblem _t1Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 2:
      return _fact(r, _t1Facts);
    case 1:
      return _linOx(r, r.nextInt(3));
    case 3:
      final d = _randDist(r);
      final e = distE(d);
      if (r.nextBool()) {
        return frChoice(r, '$_distLead E(X)의 값은?', e, [distE2(d), e + fi(1), e * fi(2), fi(d.$1.last) * Fr(1, 2)],
            'E(X) = ${[for (var q = 0; q < d.$1.length; q++) '${d.$1[q] < 0 ? '(${numText(d.$1[q])})' : d.$1[q]} × ${d.$2[q].text}'].join(' + ')} = ${syo(e.text)}',
            figure: _distFig(d));
      }
      final (dd, cells, a, coef) = _unknownDist(r);
      return frChoice(r, '$_distLead 상수 a의 값은?', a, [a * fi(2), a * fi(coef + 1), fi(1) - a, a / fi(2)],
          '확률의 합이 1이라 ${coef == 1 ? 'a' : 'a + 2a = 3a'} = 1 − (나머지 확률의 합)이에요. a = ${syo(a.text)}',
          figure: distTable([for (final x in dd.$1) numText(x)], cells));
    default:
      return _linOx(r, r.nextBool() ? 2 : 1);
  }
}

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (dd, cells, a, coef) = _unknownDist(r);
      return frChoice(r, '$_distLead 상수 a의 값은?', a, [a * fi(2), a * fi(coef + 1), fi(1) - a, a / fi(2)],
          '확률의 합은 1이에요. ${coef == 1 ? 'a' : 'a + 2a = 3a'} = 1 − (나머지 확률의 합)이라 a = ${syo(a.text)}',
          figure: distTable([for (final x in dd.$1) numText(x)], cells));
    case 1:
      final d = _randDist(r);
      final e = distE(d);
      return frAns(r, '$_distLead E(X)의 값은?', e, [distE2(d), e + fi(1), e - fi(1), e * fi(2)],
          'E(X) = ${_sumT(d, false)} = ${syo(e.text)}', figure: _distFig(d));
    case 2:
      final d = _randDist(r);
      final e2 = distE2(d);
      return frAns(r, '$_distLead E(X²)의 값은?', e2, [distE(d), e2 - fi(1), e2 + fi(1), distV(d)],
          'E(X²) = ${_sumT(d, true)} = ${syo(e2.text)}', figure: _distFig(d));
    case 3:
      final d = _randDist(r);
      final e = distE(d), e2 = distE2(d), v = distV(d);
      return frAns(r, '$_distLead V(X)의 값은?', v, [e2, e2 - e, e * e, v + fi(1)],
          'E(X) = ${e.text}, E(X²) = ${sira(e2.text)} V(X) = E(X²) − {E(X)}² = ${e2.text} − (${e.text})² = ${syo(v.text)}', figure: _distFig(d));
    case 4:
      final (a, b) = _ab2(r);
      final m = rnd(r, -3, 9), v = rnd(r, 1, 9);
      final ans = a * m + b;
      return frAns(r, '확률변수 X에 대하여 E(X) = ${numText(m)}, V(X) = $v일 때, E(${linT(a, b)})의 값은?', fi(ans), [fi(a * m), fi(m + b), fi(a * a * v)],
          'E(${linT(a, b)}) = ${numText(a)}E(X)${b == 0 ? '' : (b > 0 ? ' + $b' : ' − ${-b}')} = ${syo(numText(ans))}');
    default:
      final (a, b) = _ab2(r);
      if (r.nextBool()) {
        final v = rnd(r, 1, 9);
        return numQ('확률변수 X에 대하여 V(X) = $v일 때, V(${linT(a, b)})의 값은?', a * a * v,
            'V(${linT(a, b)}) = (${numText(a)})²V(X) = ${a * a} × $v = ${syo('${a * a * v}')}. 더하는 수 ${sen(numText(b))} 분산을 바꾸지 않아요');
      }
      final s = rnd(r, 1, 6);
      return numQ('확률변수 X에 대하여 V(X) = ${s * s}일 때, σ(${linT(a, b)})의 값은?', a.abs() * s,
          'σ(X) = √{${s * s}} = ${sira('$s')} σ(${linT(a, b)}) = |${numText(a)}|σ(X) = ${syo('${a.abs() * s}')}');
  }
}

/// Σxp 글(제곱이면 x²p).
String _sumT(Dist d, bool sq) => [
      for (var q = 0; q < d.$1.length; q++)
        '${d.$1[q] < 0 ? '(${numText(d.$1[q])})' : '${d.$1[q]}'}${sq ? '²' : ''} × ${d.$2[q].text}'
    ].join(' + ');

/// 1 + 2 + … + n 글(n ≤ 4이면 모두 적는다). [sq]이면 제곱의 합.
String _natSum(int n, bool sq) {
  String t(int k) => sq ? '$k²' : '$k';
  if (n <= 4) return [for (var k = 1; k <= n; k++) t(k)].join(' + ');
  return '${t(1)} + ${t(2)} + … + ${t(n)}';
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final m = rnd(r, -4, 9), v = rnd(r, 1, 12);
      return numQ('확률변수 X에 대하여 E(X) = ${numText(m)}, V(X) = $v일 때, E(X²)의 값은?', v + m * m,
          m == 0 ? 'V(X) = E(X²) − {E(X)}²에서 E(X) = 0이라 E(X²) = V(X) = ${syo('$v')}' : 'V(X) = E(X²) − {E(X)}²에서 E(X²) = V(X) + {E(X)}² = $v + ${m < 0 ? '(${numText(m)})' : '$m'}² = ${syo('${v + m * m}')}');
    case 1:
      final m = rnd(r, -4, 9), s = rnd(r, 1, 6);
      final e2 = s * s + m * m;
      return numQ('확률변수 X에 대하여 E(X) = ${numText(m)}, E(X²) = $e2일 때, σ(X)의 값은?', s,
          'V(X) = E(X²) − {E(X)}² = $e2 − ${m * m} = ${sira('${s * s}')} σ(X) = √{${s * s}} = ${syo('$s')}');
    case 2:
      final a = pick(r, const [2, 3, 4, -2, -3]), b = pick(r, const [1, 3, 5, -1, -3]);
      final m = rnd(r, 1, 7), v = rnd(r, 1, 6);
      final ey = a * m + b, vy = a * a * v;
      return numQ('확률변수 X에 대하여 Y = ${sira(linT(a, b))} 하자. E(Y) = ${numText(ey)}, V(Y) = $vy일 때, E(X) + V(X)의 값은?', m + v,
          'E(Y) = ${numText(a)}E(X)${b > 0 ? ' + $b' : ' − ${-b}'} = ${sira(numText(ey))} E(X) = ${sgo('$m')}, V(Y) = (${numText(a)})²V(X) = ${sira('$vy')} V(X) = ${syo('$v')}. 합은 ${syo('${m + v}')}');
    case 3:
      final red = rnd(r, 2, 5), white = rnd(r, 2, 5);
      final nAll = red + white;
      final e = Fr(2 * red, nAll);
      final pairs = binom(nAll, 2);
      final p0 = Fr(binom(white, 2), pairs), p1 = Fr(red * white, pairs), p2 = Fr(binom(red, 2), pairs);
      final d = ([0, 1, 2], [p0, p1, p2]);
      if (r.nextBool()) {
        return frAns(r, '주머니에 빨간 공 $red개, 흰 공 $white개가 들어 있다. 이 주머니에서 임의로 2개의 공을 동시에 꺼낼 때, 나오는 빨간 공의 개수를 확률변수 X라 하자. E(X)의 값은?', e,
            [Fr(red, nAll), Fr(2 * white, nAll), e + fi(1), distE2(d)],
            'P(X = 0) = ${p0.text}, P(X = 1) = ${p1.text}, P(X = 2) = ${sira(p2.text)} E(X) = 0 × ${p0.text} + 1 × ${p1.text} + 2 × ${p2.text} = ${syo(e.text)}');
      }
      final v = distV(d);
      return frAns(r, '주머니에 빨간 공 $red개, 흰 공 $white개가 들어 있다. 이 주머니에서 임의로 2개의 공을 동시에 꺼낼 때, 나오는 빨간 공의 개수를 확률변수 X라 하자. V(X)의 값은?', v,
          [distE2(d), e, e * e, v + fi(1)],
          'E(X) = ${e.text}, E(X²) = 1² × ${p1.text} + 2² × ${p2.text} = ${sira(distE2(d).text)} V(X) = ${distE2(d).text} − (${e.text})² = ${syo(v.text)}');
    case 4:
      final n = rnd(r, 3, 12);
      final e = Fr(n + 1, 2), v = Fr(n * n - 1, 12);
      if (r.nextBool()) {
        return frAns(r, '1부터 $n까지의 자연수가 하나씩 적힌 카드 $n장 중에서 임의로 한 장을 뽑을 때, 카드에 적힌 수를 확률변수 X라 하자. E(X)의 값은?', e, [fi(n), Fr(n, 2), e + fi(1)],
            '각 수가 나올 확률이 {1/$n}로 같아서 E(X) = {(${_natSum(n, false)})/$n} = {${n + 1}/2} = ${syo(e.text)}');
      }
      return frAns(r, '1부터 $n까지의 자연수가 하나씩 적힌 카드 $n장 중에서 임의로 한 장을 뽑을 때, 카드에 적힌 수를 확률변수 X라 하자. V(X)의 값은?', v,
          [Fr(n * n, 12), Fr((n + 1) * (2 * n + 1), 6), e, v + fi(1)],
          'E(X) = ${e.text}, E(X²) = {(${_natSum(n, true)})/$n} = ${sira(Fr((n + 1) * (2 * n + 1), 6).text)} V(X) = ${Fr((n + 1) * (2 * n + 1), 6).text} − (${e.text})² = ${syo(v.text)}');
    default:
      final n = rnd(r, 3, 8);
      final e = Fr(2 * n + 1, 3);
      final xs = [for (var x = 1; x <= n; x++) x].join(', ');
      final k = Fr(2, n * (n + 1));
      return frAns(r, '확률변수 X가 가질 수 있는 값이 $xs이고, X의 확률질량함수가 P(X = x) = kx (k는 상수)일 때, E(X)의 값은?', e,
          [Fr(n + 1, 2), k, e + fi(1), fi(n)],
          '확률의 합이 1이라 k(${_natSum(n, false)}) = 1, k = ${sira(k.text)} E(X) = k(${_natSum(n, true)}) = ${k.text} × ${n * (n + 1) * (2 * n + 1) ~/ 6} = ${syo(e.text)}');
  }
}

final ElemTree _h3Stat1 = manuscriptTree(
  id: '고3-통계-01',
  title: '이산확률변수와 기댓값 · 분산',
  codes: _codesDisc,
  summary: '확률변수 X가 가질 수 있는 값마다 확률을 짝지은 것이 확률분포예요. 가질 수 있는 값이 유한한 이산확률변수의 기댓값 E(X)는 「값 × 확률」의 합, 분산은 V(X) = E(X²) − {E(X)}², '
      '표준편차는 σ(X) = √{V(X)}예요. Y = aX + b이면 E(Y) = aE(X) + b, V(Y) = a²V(X), σ(Y) = |a|σ(X)예요.',
  stages: [
    stage('고3-통계-01', 'check', _check, '개념 이해', 25, 'H3-ST-01-K', _t1Check),
    stage('고3-통계-01', 'compute', _c, '확률분포 표 · E(X) · V(X) · aX + b', 45, 'H3-ST-01-C', _t1Calc),
    stage('고3-통계-01', 'compute2', _c, 'E(X²) · 공 꺼내기 · 카드 · P(X = x) = kx', 60, 'H3-ST-01-D', _t1Deep),
  ],
);

// ───────────────────────── 2. 이항분포 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('한 번의 시행에서 사건 A가 일어날 확률이 p일 때, n번의 독립시행에서 사건 A가 일어나는 횟수 X는 이항분포 B(n, p)를 따른다.', true,
      '같은 시행을 서로 영향 없이 n번 되풀이하고 A가 일어난 횟수를 세면 B(n, p)예요'),
  ('확률변수 X가 이항분포 B(n, p)를 따를 때, P(X = r) = ₙCᵣpʳqⁿ⁻ʳ이다. (단, q = 1 − p, r = 0, 1, 2, …, n)', true,
      'n번 중 A가 일어날 r번을 고르는 ₙCᵣ가지마다 확률이 pʳqⁿ⁻ʳ이에요'),
  ('확률변수 X가 이항분포 B(n, p)를 따를 때, P(X = r) = ₙCᵣpⁿ⁻ʳqʳ이다. (단, q = 1 − p, r = 0, 1, 2, …, n)', false,
      'A가 r번 일어나니 p의 지수가 r이에요. P(X = r) = ₙCᵣpʳqⁿ⁻ʳ이에요'),
  ('확률변수 X가 이항분포 B(n, p)를 따를 때, E(X) = np이다.', true, '한 번에 평균 p번씩, n번이면 np번이에요'),
  ('확률변수 X가 이항분포 B(n, p)를 따를 때, V(X) = np이다.', false, 'V(X) = npq예요(q = 1 − p). np는 기댓값이에요'),
  ('확률변수 X가 이항분포 B(n, p)를 따를 때, V(X) = npq이다. (단, q = 1 − p)', true, '한 번의 시행의 분산 pq가 n번 쌓여 npq예요'),
  ('확률변수 X가 이항분포 B(n, p)를 따를 때, σ(X) = √{npq}이다. (단, q = 1 − p)', true, '표준편차는 분산 npq의 양의 제곱근이에요'),
  ('확률변수 X가 이항분포 B(n, p)를 따를 때, σ(X) = npq이다. (단, q = 1 − p)', false, 'npq는 분산이에요. 표준편차는 √{npq}예요'),
  ('이항분포 B(n, p)를 따르는 확률변수 X가 가질 수 있는 값은 0, 1, 2, …, n이다.', true, 'n번 중 A가 일어난 횟수라 0번부터 n번까지예요'),
  ('이항분포를 따르는 확률변수는 연속확률변수이다.', false, '횟수 0, 1, 2, …, n처럼 셀 수 있는 값만 가지니 이산확률변수예요'),
  ('큰 수의 법칙에 따르면 시행 횟수 n이 충분히 클 때, 사건 A가 일어난 상대도수 {X/n}는 수학적 확률 p에 가까워진다.', true,
      '횟수를 늘릴수록 상대도수가 p 근처에 모일 확률이 1에 가까워져요'),
  ('큰 수의 법칙에 따르면 동전 한 개를 10번 던지면 앞면이 반드시 5번 나온다.', false, '큰 수의 법칙은 시행을 아주 많이 할 때 상대도수가 {1/2}에 가까워진다는 뜻이에요. 10번에서 꼭 5번이라는 뜻이 아니에요'),
  ('확률변수 X가 이항분포 B(n, p)를 따를 때, p가 일정하면 n이 커질수록 V(X)는 작아진다.', false, 'V(X) = npq라서 n이 커지면 분산도 커져요. 작아지는 것은 상대도수 {X/n}의 분산 {pq/n}예요'),
  ('한 개의 주사위를 10번 던질 때 1의 눈이 나오는 횟수 X는 이항분포 B(10, {1/2})을 따른다.', false, '1의 눈이 나올 확률은 {1/6}이라 B(10, {1/6})이에요'),
  ('한 개의 주사위를 10번 던질 때 1의 눈이 나오는 횟수 X는 이항분포 B(10, {1/6})을 따른다.', true, '한 번 던질 때 1의 눈이 나올 확률이 {1/6}이고 10번 독립시행이에요'),
  ('확률변수 X가 이항분포 B(n, {1/2})을 따르면 P(X = r) = P(X = n − r)이다.', true, 'p = q = {1/2}이면 ₙCᵣ = ₙCₙ₋ᵣ이라 확률분포가 좌우 대칭이에요'),
];

/// 이항분포 p 후보.
const List<Fr> _ps = [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(1, 4), Fr.c(3, 4), Fr.c(1, 5), Fr.c(2, 5), Fr.c(1, 6)];

/// np가 정수가 되는 (n, p).
(int, Fr) _np(Random r, {int lo = 2, int hi = 12}) {
  final p = pick(r, _ps);
  final n = p.d * rnd(r, lo, hi);
  return (n, p);
}

/// σ(X)가 정수인 (n, p, σ).
const List<(int, Fr, int)> _sigPool = [
  (16, Fr.c(1, 2), 2), (36, Fr.c(1, 2), 3), (64, Fr.c(1, 2), 4), (100, Fr.c(1, 2), 5), (144, Fr.c(1, 2), 6), (196, Fr.c(1, 2), 7),
  (25, Fr.c(1, 5), 2), (100, Fr.c(1, 5), 4), (225, Fr.c(1, 5), 6), (400, Fr.c(1, 5), 8), (25, Fr.c(4, 5), 2), (100, Fr.c(4, 5), 4),
  (18, Fr.c(1, 3), 2), (72, Fr.c(1, 3), 4), (162, Fr.c(1, 3), 6), (18, Fr.c(2, 3), 2), (72, Fr.c(2, 3), 4),
  (48, Fr.c(1, 4), 3), (192, Fr.c(1, 4), 6), (48, Fr.c(3, 4), 3), (100, Fr.c(1, 10), 3), (400, Fr.c(1, 10), 6), (180, Fr.c(1, 6), 5),
];

/// 주사위 · 동전 시행과 그 확률.
const List<(String, String, Fr)> _events = [
  ('한 개의 주사위를', '3의 배수의 눈이 나오는', Fr.c(1, 3)),
  ('한 개의 주사위를', '6의 약수의 눈이 나오는', Fr.c(2, 3)),
  ('한 개의 주사위를', '짝수의 눈이 나오는', Fr.c(1, 2)),
  ('한 개의 주사위를', '1의 눈이 나오는', Fr.c(1, 6)),
  ('한 개의 주사위를', '5 이상의 눈이 나오는', Fr.c(1, 3)),
  ('한 개의 동전을', '앞면이 나오는', Fr.c(1, 2)),
  ('두 개의 동전을 동시에', '두 개 모두 앞면이 나오는', Fr.c(1, 4)),
];

Fr _pow(Fr b, int e) {
  var v = fi(1);
  for (var i = 0; i < e; i++) {
    v = v * b;
  }
  return v;
}

/// P(X = k) for B(n, p).
/// (p)ᵉ 글: 지수 0이면 생략, 1이면 지수 없이.
String _pf(Fr p, int e) => e == 0 ? '' : '(${p.text})${e == 1 ? '' : sup(e)}';

Fr _bp(int n, Fr p, int k) => fi(binom(n, k)) * _pow(p, k) * _pow(fi(1) - p, n - k);

ElemProblem _t2Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 2:
      return _fact(r, _t2Facts);
    case 1:
      final (n, p) = _np(r);
      final e = fi(n) * p, v = e * (fi(1) - p);
      final t = _coin(r);
      final shown = t ? e : pick(r, [v, fi(n) * (fi(1) - p)].where((w) => w != e).toList());
      return h1Ox('확률변수 X가 이항분포 ${bT(n, p)}${sb(bT(n, p)) ? '을' : '를'} 따를 때, E(X) = ${shown.text}이다.', t,
          'E(X) = np = $n × ${p.text} = ${syo(e.text)}');
    case 3:
      final (n, p, s) = pick(r, _sigPool);
      final v = fi(n) * p * (fi(1) - p);
      if (r.nextBool()) {
        return intPick(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, σ(X)의 값은?', s, [s * s, (fi(n) * p).n, s + 1, s * 2],
            'V(X) = npq = $n × ${p.text} × ${(fi(1) - p).text} = ${sira(v.text)} σ(X) = √{${v.text}} = ${syo('$s')}');
      }
      return intPick(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, V(X)의 값은?', v.n, [(fi(n) * p).n, s, v.n * 2, (fi(n) * (fi(1) - p)).n],
          'V(X) = npq = $n × ${p.text} × ${(fi(1) - p).text} = ${syo(v.text)}');
    default:
      final (n, p) = _np(r);
      final q = fi(1) - p;
      final v = fi(n) * p * q;
      final t = _coin(r);
      final shown = t ? v : pick(r, [fi(n) * p, fi(n) * p * p, v * fi(2)].where((w) => w != v).toList());
      return h1Ox('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, V(X) = ${shown.text}이다.', t,
          'V(X) = npq = $n × ${p.text} × ${q.text} = ${syo(v.text)}');
  }
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (n, p) = _np(r);
      final e = fi(n) * p;
      return numQ('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, E(X)의 값은?', e.n, 'E(X) = np = $n × ${p.text} = ${syo(e.text)}');
    case 1:
      final p = pick(r, _ps);
      final n = rnd(r, 2, 30);
      final v = fi(n) * p * (fi(1) - p);
      return frAns(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, V(X)의 값은?', v, [fi(n) * p, v * fi(2), fi(n) * p * p],
          'q = 1 − ${p.text} = ${sira((fi(1) - p).text)} V(X) = npq = $n × ${p.text} × ${(fi(1) - p).text} = ${syo(v.text)}');
    case 2:
      final (n, p, s) = pick(r, _sigPool);
      return numQ('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, σ(X)의 값은?', s,
          'V(X) = npq = $n × ${p.text} × ${(fi(1) - p).text} = ${sira('${s * s}')} σ(X) = √{${s * s}} = ${syo('$s')}');
    case 3:
      final p = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(1, 4), Fr.c(3, 4)]);
      final n = rnd(r, 2, 5), k = rnd(r, 0, n);
      final v = _bp(n, p, k);
      return frChoice(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, P(X = $k)의 값은?', v,
          [_pow(p, k), _bp(n, p, n - k == k ? (k + 1) % (n + 1) : n - k), v * fi(2), fi(binom(n, k)) * _pow(p, k)],
          'P(X = $k) = ${cTx(n, k)}${_pf(p, k)}${_pf(fi(1) - p, n - k)} = ${syo(v.text)}');
    case 4:
      final (who, what, p) = pick(r, _events);
      final n = p.d * rnd(r, 2, 10);
      final e = fi(n) * p, v = e * (fi(1) - p);
      if (r.nextBool()) {
        return numQ('$who $n번 던질 때, $what 횟수를 확률변수 X라 하자. E(X)의 값은?', e.n,
            '한 번 던질 때 확률이 ${sira(p.text)} X는 ${seul(bT(n, p))} 따라요. E(X) = $n × ${p.text} = ${syo(e.text)}');
      }
      return frAns(r, '$who $n번 던질 때, $what 횟수를 확률변수 X라 하자. V(X)의 값은?', v, [e, v * fi(2), e * p],
          '한 번 던질 때 확률이 ${sira(p.text)} X는 ${seul(bT(n, p))} 따라요. V(X) = $n × ${p.text} × ${(fi(1) - p).text} = ${syo(v.text)}');
    default:
      final (n, p) = _np(r, lo: 2, hi: 10);
      final e = fi(n) * p, v = e * (fi(1) - p);
      return numQ('확률변수 X가 이항분포 B(n, p)를 따르고 E(X) = ${e.text}, V(X) = ${v.text}일 때, n의 값은?', n,
          '{V(X)/E(X)} = q = ${v.text.contains('/') || e.text.contains('/') ? '${v.text} ÷ ${e.text}' : '{${v.text}/${e.text}}'} = ${sira((fi(1) - p).text)} p = ${sira(p.text)} n = {E(X)/p} = ${syo('$n')}');
  }
}

/// ₙCₖ 글(아래 첨자).
String cTx(int n, int k) => '${sbs(n)}C${sbs(k)}';

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (n, p) = _np(r, lo: 2, hi: 8);
      final e = fi(n) * p, v = e * (fi(1) - p);
      final ans = v + e * e;
      return frAns(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, E(X²)의 값은?', ans, [e * e, v, ans + fi(1), e],
          'E(X) = ${e.text}, V(X) = ${sira(v.text)} E(X²) = V(X) + {E(X)}² = ${v.text} + ${e.n < 0 ? '(${e.text})' : e.text}² = ${syo(ans.text)}');
    case 1:
      final (n, p) = _np(r, lo: 2, hi: 8);
      final (a, b) = _ab2(r);
      final v = fi(n) * p * (fi(1) - p);
      final ans = fi(a * a) * v;
      return frAns(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, V(${linT(a, b)})의 값은?', ans, [fi(a) * v, ans + fi(b), v],
          'V(X) = npq = ${sira(v.text)} V(${linT(a, b)}) = (${numText(a)})² × ${v.text} = ${syo(ans.text)}');
    case 2:
      final p = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(1, 4), Fr.c(1, 5)]);
      final n = rnd(r, 2, 5);
      final q = fi(1) - p;
      final ans = fi(1) - _pow(q, n);
      return frChoice(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, P(X ≥ 1)의 값은?', ans, [_pow(q, n), fi(1) - _pow(p, n), _bp(n, p, 1)],
          'X ≥ 1의 여사건은 X = 0이에요. P(X ≥ 1) = 1 − P(X = 0) = 1 − (${q.text})${sup(n)} = ${syo(ans.text)}');
    case 3:
      final p = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(1, 4)]);
      final n = rnd(r, 2, 6);
      final e = fi(n) * p, v = e * (fi(1) - p);
      final ans = _bp(n, p, 1);
      return frChoice(r, '이항분포 B(n, p)를 따르는 확률변수 X에 대하여 E(X) = ${e.text}, V(X) = ${v.text}일 때, P(X = 1)의 값은?', ans,
          [_pow(p, 1), fi(n) * p * p, _bp(n, p, 0), ans * fi(2)],
          'q = {V(X)/E(X)} = ${sira((fi(1) - p).text)} p = ${p.text}, n = ${syo('$n')}. P(X = 1) = ${cTx(n, 1)} × ${p.text} × (${(fi(1) - p).text})${n - 1 == 1 ? '' : sup(n - 1)} = ${syo(ans.text)}');
    case 4:
      final (n, p, s) = pick(r, _sigPool);
      final (a, b) = _ab2(r);
      return numQ('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, σ(${linT(a, b)})의 값은?', a.abs() * s,
          'σ(X) = √{npq} = √{${s * s}} = ${sira('$s')} σ(${linT(a, b)}) = |${numText(a)}| × $s = ${syo('${a.abs() * s}')}');
    default:
      final (n, p) = _np(r, lo: 2, hi: 9);
      final (a, b) = _ab2(r);
      final e = fi(n) * p;
      final ans = fi(a) * e + fi(b);
      return frAns(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, E(${linT(a, b)})의 값은?', ans, [fi(a) * e, e + fi(b), fi(a * a) * e],
          'E(X) = np = ${sira(e.text)} E(${linT(a, b)}) = ${numText(a)} × ${e.text}${b == 0 ? '' : (b > 0 ? ' + $b' : ' − ${-b}')} = ${syo(ans.text)}');
  }
}

final ElemTree _h3Stat2 = manuscriptTree(
  id: '고3-통계-02',
  title: '이항분포',
  codes: _codesBin,
  summary: '확률이 p인 사건이 n번의 독립시행에서 일어나는 횟수 X는 이항분포 B(n, p)를 따라요. P(X = r) = ₙCᵣpʳqⁿ⁻ʳ (q = 1 − p)이고, '
      'E(X) = np, V(X) = npq, σ(X) = √{npq}예요. 시행 횟수가 커지면 상대도수는 수학적 확률에 가까워져요(큰 수의 법칙).',
  stages: [
    stage('고3-통계-02', 'check', _check, '개념 이해', 25, 'H3-ST-02-K', _t2Check),
    stage('고3-통계-02', 'compute', _c, 'E(X) · V(X) · σ(X) · P(X = r)', 45, 'H3-ST-02-C', _t2Calc),
    stage('고3-통계-02', 'compute2', _c, 'E(X²) · aX + b · P(X ≥ 1) · 거꾸로 구하기', 60, 'H3-ST-02-D', _t2Deep),
  ],
);

// ───────────────────────── 3. 연속확률변수와 정규분포 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('연속확률변수 X의 확률밀도함수 f(x) (a ≤ x ≤ b)에 대하여 y = f(x)의 그래프와 x축 및 두 직선 x = a, x = b로 둘러싸인 부분의 넓이는 1이다.', true,
      '모든 경우의 확률을 더한 것과 같아서 넓이 전체가 1이에요'),
  ('연속확률변수 X의 확률밀도함수 f(x)는 음수의 값을 가질 수 있다.', false, '넓이가 확률이라서 f(x) ≥ 0이어야 해요'),
  ('연속확률변수 X에 대하여 P(X = c) = 0이다. (단, c는 상수이다.)', true, '한 점 위의 넓이는 0이에요. 그래서 P(a ≤ X ≤ b) = P(a < X < b)예요'),
  ('연속확률변수 X에 대하여 P(a ≤ X ≤ b)와 P(a < X < b)는 다를 수 있다.', false, '연속확률변수는 한 점의 확률이 0이라 끝점을 넣든 빼든 확률이 같아요'),
  ('정규분포 N(m, σ²)의 정규분포곡선은 직선 x = m에 대하여 대칭이다.', true, '평균 m을 가운데 두고 좌우가 똑같은 종 모양이에요'),
  ('정규분포 N(m, σ²)의 정규분포곡선은 직선 x = σ에 대하여 대칭이다.', false, '대칭축은 평균 m이에요. σ는 퍼진 정도를 나타내요'),
  ('정규분포를 따르는 확률변수 X의 확률밀도함수는 x = m에서 최댓값을 갖는다. (단, m은 X의 평균이다.)', true, '종 모양의 꼭대기가 평균 m에 있어요'),
  ('정규분포를 따르는 확률변수 X의 확률밀도함수는 x = m에서 최솟값을 갖는다. (단, m은 X의 평균이다.)', false, '평균에서 가장 높고 멀어질수록 낮아져요. 최댓값이에요'),
  ('σ의 값이 일정할 때 m의 값이 달라지면 정규분포곡선은 대칭축의 위치만 바뀌고 모양은 같다.', true, 'm은 곡선을 좌우로 옮기기만 해요'),
  ('m의 값이 일정할 때 σ의 값이 커지면 정규분포곡선의 가운데 부분은 낮아지고 양쪽으로 넓게 퍼진다.', true, '넓이는 1로 그대로이니 넓게 퍼지면 높이는 낮아져요'),
  ('m의 값이 일정할 때 σ의 값이 커지면 정규분포곡선의 가운데 부분은 높아지고 뾰족해진다.', false, 'σ가 크면 넓게 퍼지면서 낮아져요. 뾰족해지는 것은 σ가 작아질 때예요'),
  ('확률변수 X가 정규분포 N(m, σ²)을 따를 때, Z = {(X − m)/σ}은 표준정규분포 N(0, 1)을 따른다.', true, '평균을 빼서 가운데를 0으로, σ로 나눠 퍼진 정도를 1로 맞추는 표준화예요'),
  ('확률변수 X가 정규분포 N(m, σ²)을 따를 때, Z = {(X − m)/σ²}은 표준정규분포 N(0, 1)을 따른다.', false, '표준화할 때는 분산 σ²이 아니라 표준편차 σ로 나눠요'),
  ('확률변수 Z가 표준정규분포를 따를 때, P(Z ≥ 0) = 0.5이다.', true, 'N(0, 1)의 곡선은 z = 0에 대하여 대칭이라 오른쪽 절반의 넓이가 0.5예요'),
  ('확률변수 Z가 표준정규분포를 따를 때, P(Z ≤ −1) = P(Z ≥ 1)이다.', true, 'z = 0에 대하여 대칭이라 왼쪽 꼬리와 오른쪽 꼬리의 넓이가 같아요'),
  ('확률변수 Z가 표준정규분포를 따를 때, P(Z ≤ −1) = P(Z ≤ 1)이다.', false, 'P(Z ≤ −1)은 왼쪽 꼬리만, P(Z ≤ 1)은 왼쪽 대부분이라 달라요. P(Z ≤ −1) = P(Z ≥ 1)이에요'),
  ('정규분포 N(m, σ²)에서 σ²은 평균을 나타낸다.', false, 'm이 평균, σ²이 분산이에요'),
];

/// 정규분포 모수 (m, σ): [half]가 참이면 σ는 짝수(0.5 단위 z도 정수 x). 2.5σ를 빼도 양수가 되게 고른다.
(int, int) _ms(Random r, {bool half = true}) {
  while (true) {
    final m = pick(r, const [20, 30, 40, 50, 60, 70, 80, 100, 120, 150]);
    final s = half ? pick(r, const [2, 4, 6, 8, 10]) : pick(r, const [2, 3, 4, 5, 6, 8, 10]);
    if (m - 3 * s > 0) return (m, s);
  }
}

/// x = m + tσ/10.
int _xOf(int m, int s, int t) => m + t * s ~/ 10;

/// 확률 사건: 0 이하 · 이상 · 사이. (꼴, z 목록(십분의 값))
(int, List<int>) _eventKind(Random r) {
  const zs = [-20, -15, -10, -5, 5, 10, 15, 20, 25];
  switch (r.nextInt(3)) {
    case 0:
      return (0, [pick(r, zs)]);
    case 1:
      return (1, [pick(r, zs)]);
    default:
      final a = pick(r, const [-20, -15, -10, -5, 0, 5, 10]);
      final b = pick(r, [for (final z in const [-10, -5, 5, 10, 15, 20, 25]) if (z > a) z]);
      return (2, [a, b]);
  }
}

/// 사건 글: [v]는 X · Z, [fmt]는 z(십분의 값)를 적을 글로.
String _eventText(int kind, List<int> ts, String v, String Function(int) fmt) => switch (kind) {
      0 => 'P($v ≤ ${fmt(ts[0])})',
      1 => 'P($v ≥ ${fmt(ts[0])})',
      _ => 'P(${fmt(ts[0])} ≤ $v ≤ ${fmt(ts[1])})',
    };

int _eventP(int kind, List<int> ts) => switch (kind) { 0 => cdf(ts[0]), 1 => pGe(ts[0]), _ => pBetween(ts[0], ts[1]) };

/// 흔한 실수 값: 꼬리를 반대로, 0.5를 빼먹기, 대칭을 잘못 쓰기.
List<int> _eventWrong(int kind, List<int> ts) => switch (kind) {
      0 => [pGe(ts[0]), phi(ts[0]), cdf(-ts[0])],
      1 => [cdf(ts[0]), phi(ts[0]), pGe(-ts[0])],
      _ => [(phi(ts[1]) - phi(ts[0])).abs(), phi(ts[1]) + phi(ts[0]), cdf(ts[1]), 5000 - pBetween(ts[0], ts[1]).abs()],
    };

/// 표준화 설명: {(58 − 50)/4} = 2.
String _stdT(int m, int s, int x) => '{(${numText(x)} − $m)/$s} = ${zT((x - m) * 10 ~/ s)}';

/// 표준정규분포 확률 설명 한 줄.
String _probWhy(String zev, int ans) => '$zev = ${syo(d4(ans))}. (z = 0에 대하여 대칭인 것과 표의 P(0 ≤ Z ≤ z)를 써요)';

const List<(String, String, String)> _ctx = [
  ('키가', 'cm', '키'),
  ('수학 점수가', '점', '수학 점수'),
  ('몸무게가', 'kg', '몸무게'),
  ('통학 시간이', '분', '통학 시간'),
  ('하루 운동 시간이', '분', '하루 운동 시간'),
];

/// 상황에 어울리는 평균 · 표준편차(키 160 cm 안팎, 점수 100점 이하 등). x = m + tσ/10이 늘 자연수가 되게 σ는 짝수.
(int, int) _ctxMs(Random r, String what) {
  while (true) {
    final (ms, ss) = switch (what) {
      '키' => (const [160, 164, 168, 170, 172], const [4, 6, 8]),
      '수학 점수' => (const [50, 60, 64, 70], const [4, 6, 8, 10]),
      '몸무게' => (const [50, 54, 58, 60, 64], const [2, 4, 6, 8]),
      _ => (const [30, 40, 50, 60, 70], const [4, 6, 8, 10]),
    };
    final m = pick(r, ms), s = pick(r, ss);
    if (m - 3 * s > 0 && (what != '수학 점수' || m + 3 * s <= 100)) return (m, s);
  }
}

ElemProblem _normProb(Random r) {
  final (m, s) = _ms(r);
  final (kind, ts) = _eventKind(r);
  final ev = _eventText(kind, ts, 'X', (t) => numText(_xOf(m, s, t)));
  final zev = _eventText(kind, ts, 'Z', zT);
  final ans = _eventP(kind, ts);
  return probPick(r, '확률변수 X가 정규분포 ${seul(nT(m, s))} 따를 때, $ev의 값을 주어진 표준정규분포표를 이용하여 구한 것은?', ans, _eventWrong(kind, ts),
      'Z = ${sro('{(X − $m)/$s}')} 표준화하면 ${sira([for (final t in ts) _stdT(m, s, _xOf(m, s, t))].join(', '))} $ev = ${_probWhy(zev, ans)}',
      figure: normTable(ts));
}

ElemProblem _zProb(Random r) {
  final (kind, ts) = _eventKind(r);
  final zev = _eventText(kind, ts, 'Z', zT);
  final ans = _eventP(kind, ts);
  return probPick(r, '확률변수 Z가 표준정규분포를 따를 때, $zev의 값을 주어진 표준정규분포표를 이용하여 구한 것은?', ans, _eventWrong(kind, ts),
      _probWhy(zev, ans), figure: normTable(ts));
}

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 2:
      return _fact(r, _t3Facts);
    case 1:
      final (m, s) = _ms(r);
      final t = pick(r, const [-20, -15, -10, -5, 5, 10, 15, 20]);
      final x = _xOf(m, s, t);
      final ge = r.nextBool();
      final truth = _coin(r);
      final shown = truth ? t : pick(r, [-t, t * 2, t + 5]..remove(0));
      final op = ge ? '≥' : '≤';
      return h1Ox('확률변수 X가 정규분포 ${seul(nT(m, s))} 따를 때, P(X $op $x) = P(Z $op ${zT(shown)})이다. (단, Z는 표준정규분포를 따르는 확률변수이다.)', truth,
          'Z = ${sro('{(X − $m)/$s}')} 표준화하면 ${sira(_stdT(m, s, x))}서 P(X $op $x) = ${syo('P(Z $op ${zT(t)})')}');
    case 3:
      if (r.nextBool()) return _zProb(r);
      final (m, s) = _ms(r);
      final d = pick(r, const [1, 2, 3, 4, 5, 6, 8, 10]);
      return intPick(r, '확률변수 X가 정규분포 N(m, $s²)을 따르고 P(X ≤ ${m - d}) = P(X ≥ ${m + d})일 때, 상수 m의 값은?', m, [m - d, m + d, 2 * m, m + s],
          '정규분포곡선은 직선 x = m에 대하여 대칭이라 m은 ${swa('${m - d}')} ${m + d}의 한가운데예요. m = {(${m - d} + ${m + d})/2} = ${syo('$m')}');
    default:
      final (kind, ts) = _eventKind(r);
      final txt = _eventText(kind, ts, 'Z', zT);
      final ans = _eventP(kind, ts);
      final truth = _coin(r);
      final shownV = truth ? ans : pick(r, [for (final w in _eventWrong(kind, ts)) if (w > 0 && w < 10000 && w != ans) w]);
      return h1Ox('확률변수 Z가 표준정규분포를 따를 때, $txt = ${d4(shownV)}이다.', truth, _probWhy(txt, ans), figure: normTable(ts));
  }
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final a = pick(r, const [2, 4, 5, 6, 8, 10, 12]);
      final lo = rnd(r, 0, a - 1), hi0 = rnd(r, lo + 1, a);
      final hi = lo == 0 && hi0 == a ? a - 1 : hi0;
      final ans = Fr(hi - lo, a);
      return frChoice(r, '연속확률변수 X의 확률밀도함수가 f(x) = k (0 ≤ x ≤ $a)일 때, P($lo ≤ X ≤ $hi)의 값은? (단, k는 상수이다.)', ans, [Fr(hi - lo, a + 1), Fr(hi, a), fi(1) - ans],
          '넓이가 1이라 $a × k = 1, k = ${syo('{1/$a}')}. P($lo ≤ X ≤ $hi)의 값은 가로 ${hi - lo}, 세로 {1/$a}인 직사각형의 넓이 ${syo(ans.text)}');
    case 1:
      final a = pick(r, const [2, 3, 4, 5, 6]);
      if (r.nextBool()) {
        final k = Fr(2, a * a);
        return frChoice(r, '연속확률변수 X의 확률밀도함수가 f(x) = kx (0 ≤ x ≤ $a)일 때, 상수 k의 값은?', k, [Fr(1, a * a), Fr(1, a), Fr(2, a)],
            'y = kx의 그래프와 x축, ${sro('직선 x = $a')} 둘러싸인 삼각형의 넓이가 1이라 {1/2} × $a × ${a}k = 1, k = ${syo(k.text)}');
      }
      final b = rnd(r, 1, a - 1);
      final ans = Fr(b * b, a * a);
      return frChoice(r, '연속확률변수 X의 확률밀도함수가 f(x) = kx (0 ≤ x ≤ $a)일 때, P(0 ≤ X ≤ $b)의 값은? (단, k는 상수이다.)', ans, [Fr(b, a), fi(1) - ans, Fr(b * b, a)],
          'k = ${sgo(Fr(2, a * a).text)} P(0 ≤ X ≤ $b)의 값은 밑변 $b, 높이 f($b) = ${Fr(2 * b, a * a).text}인 삼각형의 넓이 {1/2} × $b × ${Fr(2 * b, a * a).text} = ${syo(ans.text)}');
    case 2:
      final (m, s) = _ms(r);
      final t = pick(r, const [-25, -20, -15, -10, -5, 5, 10, 15, 20, 25]);
      final x = _xOf(m, s, t);
      final pad = [for (final z in const [-25, -20, -15, -10, -5, 5, 10, 15, 20, 25, 30]) if (z != t) zT(z)];
      return strPick(r, '확률변수 X가 정규분포 ${seul(nT(m, s))} 따를 때, P(X ≤ $x) = P(Z ≤ k)를 만족시키는 상수 k의 값은? (단, Z는 표준정규분포를 따르는 확률변수이다.)', zT(t),
          [zT(-t), numText(x - m)], 'Z = {(X − $m)/$s}이라 k = ${syo(_stdT(m, s, x))}', pad: pad);
    case 3:
      return _zProb(r);
    case 4:
      return _normProb(r);
    default:
      final m = rnd(r, 3, 40) * 5;
      final d = rnd(r, 1, 12);
      final s = pick(r, const [2, 3, 4, 5]);
      return numQ('확률변수 X가 정규분포 N(m, $s²)을 따르고 P(X ≤ ${m - d}) = P(X ≥ ${m + d})일 때, 상수 m의 값은?', m,
          '정규분포곡선은 직선 x = m에 대하여 대칭이라 m = {(${m - d} + ${m + d})/2} = ${syo('$m')}');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (pre, unit, what) = pick(r, _ctx);
      final (m, s) = _ctxMs(r, what);
      final t = pick(r, const [-20, -15, -10, -5, 5, 10, 15, 20, 25]);
      final x = _xOf(m, s, t);
      final ge = r.nextBool();
      final ans = ge ? pGe(t) : cdf(t);
      return probPick(r, '어느 고등학교 학생들의 $what${sb(what) ? '은' : '는'} 평균이 ${unitT(m, unit)}, 표준편차가 ${unitT(s, unit)}인 정규분포를 따른다고 한다. 이 학교 학생 중에서 임의로 선택한 한 명의 $pre ${unitT(x, unit)} ${ge ? '이상' : '이하'}일 확률을 주어진 표준정규분포표를 이용하여 구한 것은?',
          ans, [ge ? cdf(t) : pGe(t), phi(t), ge ? pGe(-t) : cdf(-t)],
          '$what${sb(what) ? '을' : '를'} X라 하면 X는 ${seul(nT(m, s))} 따라요. ${sira(_stdT(m, s, x))} P(X ${ge ? '≥' : '≤'} $x) = P(Z ${ge ? '≥' : '≤'} ${zT(t)}) = ${syo(d4(ans))}',
          figure: normTable([t]));
    case 1:
      final (m, s) = _ms(r);
      final d = pick(r, const [2, 4, 6, 8, 10]);
      final t = pick(r, const [-15, -10, -5, 5, 10, 15, 20]);
      final x = _xOf(m, s, t);
      final ans = pGe(t);
      return probPick(r, '확률변수 X가 정규분포 N(m, $s²)을 따르고 P(X ≤ ${m - d}) = P(X ≥ ${m + d})일 때, P(X ≥ $x)의 값을 주어진 표준정규분포표를 이용하여 구한 것은?',
          ans, [cdf(t), phi(t), pGe(-t)],
          '대칭축이 x = {(${m - d} + ${m + d})/2} = ${sira('$m')} ${syo(_stdT(m, s, x))}. P(X ≥ $x) = P(Z ≥ ${zT(t)}) = ${syo(d4(ans))}',
          figure: normTable([t]));
    case 2:
      final (m, s) = _ms(r);
      final t = pick(r, const [5, 10, 15, 20, 25]);
      final x = _xOf(m, s, t);
      return numQ('확률변수 X가 정규분포 N($m, σ²)을 따르고 P(X ≤ $x) = ${d4(cdf(t))}일 때, σ의 값은? (단, σ > 0이고, 주어진 표준정규분포표를 이용한다.)', s,
          'P(X ≤ $x) = 0.5 + P(0 ≤ Z ≤ {${x - m}/σ}) = ${sira(d4(cdf(t)))} P(0 ≤ Z ≤ {${x - m}/σ}) = ${d4(phi(t))}, 표에서 {${x - m}/σ} = ${zT(t)}, σ = ${syo('$s')}',
          figure: normTable([t]));
    case 3:
      final (pre, unit, what) = pick(r, _ctx);
      final (m, s) = _ctxMs(r, what);
      final t = pick(r, const [5, 10, 15, 20, 25]);
      final x = _xOf(m, s, t);
      final ans = pGe(t);
      return numQ('어느 지역 고등학생 10000명의 $what${sb(what) ? '은' : '는'} 평균이 ${unitT(m, unit)}, 표준편차가 ${unitT(s, unit)}인 정규분포를 따른다고 한다. 이 학생들 중 $pre ${unitT(x, unit)} 이상인 학생은 약 몇 명인가? (단, 주어진 표준정규분포표를 이용한다.)',
          ans, '${sira(_stdT(m, s, x))} P(X ≥ $x) = P(Z ≥ ${zT(t)}) = 0.5 − ${d4(phi(t))} = ${sira(d4(ans))} 10000 × ${d4(ans)} = ${syo('$ans')}',
          figure: normTable([t]));
    case 4:
      final a = pick(r, const [2, 3, 4, 5, 6]);
      final b = rnd(r, 1, a - 1);
      final ans = Fr(a * a - b * b, a * a);
      return frChoice(r, '연속확률변수 X의 확률밀도함수가 f(x) = kx (0 ≤ x ≤ $a)일 때, P($b ≤ X ≤ $a)의 값은? (단, k는 상수이다.)', ans, [Fr(b * b, a * a), Fr(a - b, a), Fr(a * a - b * b, 2 * a * a)],
          'k = ${syo(Fr(2, a * a).text)}. P($b ≤ X ≤ $a) = 1 − P(0 ≤ X ≤ $b) = 1 − ${Fr(b * b, a * a).text} = ${syo(ans.text)}');
    default:
      while (true) {
        final (m1, s1) = _ms(r, half: false);
        final m2 = pick(r, const [20, 40, 60, 80, 100]);
        final s2 = pick(r, const [2, 3, 4, 5, 6, 8, 10]);
        final k = rnd(r, 1, 2);
        final a = m1 + k * s1;
        final b = m2 - k * s2;
        if (b <= 0 || s1 == s2) continue;
        return numQ('두 확률변수 X, Y가 각각 정규분포 ${nT(m1, s1)}, ${seul(nT(m2, s2))} 따르고 P(X ≥ $a) = P(Y ≤ b)일 때, 상수 b의 값은?', b,
            '표준화하면 P(X ≥ $a) = P(Z ≥ {($a − $m1)/$s1}) = P(Z ≥ $k)이고 P(Y ≤ b) = ${syo('P(Z ≤ {(b − $m2)/$s2})')}. 대칭이라 {(b − $m2)/$s2} = −$k, b = $m2 − ${k * s2} = ${syo('$b')}');
      }
  }
}

final ElemTree _h3Stat3 = manuscriptTree(
  id: '고3-통계-03',
  title: '연속확률변수와 정규분포',
  codes: _codesNorm,
  summary: '연속확률변수의 확률은 확률밀도함수의 그래프 아래 넓이이고 전체 넓이는 1이에요. 정규분포 N(m, σ²)의 곡선은 x = m에 대하여 대칭인 종 모양이고, '
      'σ가 클수록 낮고 넓게 퍼져요. Z = {(X − m)/σ}으로 표준화하면 N(0, 1)이 되어 표준정규분포표로 확률을 구해요.',
  stages: [
    stage('고3-통계-03', 'check', _check, '개념 이해', 25, 'H3-ST-03-K', _t3Check),
    stage('고3-통계-03', 'compute', _c, '확률밀도함수 · 표준화 · 표준정규분포표', 45, 'H3-ST-03-C', _t3Calc),
    stage('고3-통계-03', 'compute2', _c, '실생활 정규분포 · 대칭 · σ 구하기 · 두 정규분포', 60, 'H3-ST-03-D', _t3Deep),
  ],
);

// ───────────────────────── 4. 이항분포와 정규분포의 관계 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('확률변수 X가 이항분포 B(n, p)를 따르고 n이 충분히 크면 X는 근사적으로 정규분포 N(np, npq)를 따른다. (단, q = 1 − p)', true,
      '평균 np, 분산 npq를 그대로 가져가 정규분포로 바꿔 생각해요'),
  ('확률변수 X가 이항분포 B(n, p)를 따르고 n이 충분히 크면 X는 근사적으로 정규분포 N(np, (npq)²)을 따른다. (단, q = 1 − p)', false,
      '정규분포 N(m, σ²)의 둘째 자리는 분산이에요. 분산이 npq라서 N(np, npq)예요'),
  ('보통 np ≥ 5, nq ≥ 5이면 n이 충분히 크다고 보고 이항분포를 정규분포로 근사한다. (단, q = 1 − p)', true, '교과서는 np와 nq가 모두 5 이상일 때를 기준으로 삼아요'),
  ('확률변수 X가 이항분포 B(20, {1/10})을 따르면 np ≥ 5이므로 정규분포로 근사할 수 있다.', false, 'np = 20 × {1/10} = 2라서 5보다 작아요. 근사하기에는 n이 충분히 크지 않아요'),
  ('확률변수 X가 이항분포 B(100, {1/2})을 따르면 X는 근사적으로 정규분포 N(50, 5²)을 따른다.', true, 'np = 50, npq = 25 = 5²이에요'),
  ('확률변수 X가 이항분포 B(100, {1/2})을 따르면 X는 근사적으로 정규분포 N(50, 25²)을 따른다.', false, '분산이 npq = 25라서 표준편차는 5예요. N(50, 5²)이에요'),
  ('이항분포 B(n, p)를 정규분포로 근사하여 확률을 구할 때 Z = {(X − np)/√{npq}}로 표준화한다. (단, q = 1 − p)', true, '평균 np를 빼고 표준편차 √{npq}로 나눠요'),
  ('이항분포 B(n, p)를 정규분포로 근사하여 확률을 구할 때 Z = {(X − np)/npq}로 표준화한다. (단, q = 1 − p)', false, '분산 npq가 아니라 표준편차 √{npq}로 나눠요'),
  ('이항분포 B(n, p)를 따르는 확률변수 X의 평균과 이를 근사한 정규분포의 평균은 np로 같다.', true, '근사는 평균과 분산을 그대로 두고 분포의 모양만 정규분포로 봐요'),
  ('이항분포 B(n, p)에서 n이 커질수록 확률분포를 나타낸 그래프는 종 모양에 가까워진다.', true, 'n이 크면 막대그래프의 윤곽이 정규분포곡선에 가까워져요'),
  ('이항분포 B(n, p)에서 n이 커질수록 확률분포를 나타낸 그래프는 한쪽으로 치우친 모양이 된다.', false, 'n이 커질수록 평균 np를 중심으로 좌우 대칭인 종 모양에 가까워져요'),
];

/// 정규분포로 근사할 (n, p, σ) (n ≥ 36).
List<(int, Fr, int)> get _apPool => [for (final e in _sigPool) if (e.$1 >= 36) e];

/// k = np + tσ/10 (정수).
int _kOf(int n, Fr p, int s, int t) => (fi(n) * p).n + t * s ~/ 10;

/// z(십분의 값) 후보: σ가 홀수면 정수 z만.
List<int> _tsFor(int s, List<int> all) => [for (final t in all) if (s.isEven || t % 10 == 0) t];

String _pctT(Fr p) => '${(p * fi(100)).n}%';

ElemProblem _apProb(Random r, {bool word = false}) {
  final pool = word ? [for (final e in _apPool) if ((e.$2 * fi(100)).isInt) e] : _apPool;
  final (n, p, s) = pick(r, pool);
  final m = (fi(n) * p).n;
  var (kind, ts) = _eventKind(r);
  ts = [for (final t in ts) s.isEven || t % 10 == 0 ? t : t + 5];
  if (kind == 2 && ts[0] >= ts[1]) ts = [ts[0], ts[0] + 10];
  if (ts.any((t) => t.abs() > 30 || t == 0 && kind != 2)) return _apProb(r, word: word);
  final ev = _eventText(kind, ts, 'X', (t) => '${_kOf(n, p, s, t)}');
  final zev = _eventText(kind, ts, 'Z', zT);
  final ans = _eventP(kind, ts);
  final why = 'np = $m, npq = ${s * s} ≥ 5인 크기라 X는 근사적으로 ${seul(nT(m, s))} 따라요. '
      'Z = ${sro('{(X − $m)/$s}')} 표준화하면 $ev = ${_probWhy(zev, ans)}';
  if (!word) {
    return probPick(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, $ev의 값을 주어진 표준정규분포표를 이용하여 구한 것은?', ans, _eventWrong(kind, ts), why,
        figure: normTable(ts));
  }
  final c = pick(r, const [
    ('어느 공장에서 생산하는 제품의 불량률은', '이 공장에서 생산한 제품 중에서 임의로', '개를 택할 때, 불량품의 개수를 확률변수 X라 하자.'),
    ('어느 지역 유권자 중 정책 A를 지지하는 사람의 비율은', '이 지역 유권자 중에서 임의로', '명을 뽑을 때, 정책 A를 지지하는 사람의 수를 확률변수 X라 하자.'),
    ('어느 과수원에서 수확한 사과 중 특상품의 비율은', '이 과수원에서 수확한 사과 중에서 임의로', '개를 택할 때, 특상품의 개수를 확률변수 X라 하자.'),
  ]);
  return probPick(r, '${c.$1} ${_pctT(p)}이다. ${c.$2} $n${c.$3} $ev의 값을 주어진 표준정규분포표를 이용하여 구한 것은?', ans, _eventWrong(kind, ts),
      'X는 이항분포 ${seul(bT(n, p))} 따르고 $why', figure: normTable(ts));
}

ElemProblem _t4Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 2:
      return _fact(r, _t4Facts);
    case 1:
      final (n, p, s) = pick(r, _apPool);
      final m = (fi(n) * p).n;
      final truth = _coin(r);
      final shown = truth ? nT(m, s) : pick(r, ['N($m, ${s * s}²)', nT((fi(n) * (fi(1) - p)).n, s), nT(m, s * s == m ? s + 1 : m)].where((w) => w != nT(m, s)).toList());
      return h1Ox('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, X는 근사적으로 정규분포 ${seul(shown)} 따른다.', truth,
          'np = $n × ${p.text} = $m, npq = ${sira('${s * s}')} 근사하는 정규분포는 N($m, ${s * s}) = ${syo(nT(m, s))}');
    case 3:
      final (n, p, s) = pick(r, _apPool);
      final m = (fi(n) * p).n;
      return intPick(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, X가 근사적으로 따르는 정규분포의 표준편차는?', s, [s * s, m, s + 1, (fi(n) * (fi(1) - p)).n],
          'npq = $n × ${p.text} × ${(fi(1) - p).text} = ${sira('${s * s}')} 표준편차는 √{${s * s}} = ${syo('$s')}');
    default:
      final (n, p, s) = pick(r, _apPool);
      final m = (fi(n) * p).n;
      final t = pick(r, _tsFor(s, const [-20, -15, -10, -5, 5, 10, 15, 20]));
      final k = _kOf(n, p, s, t);
      final truth = _coin(r);
      final shown = truth ? t : pick(r, [-t, t * 2]);
      return h1Ox('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, P(X ≥ $k)의 값은 표준정규분포를 따르는 확률변수 Z에 대하여 P(Z ≥ ${zT(shown)})의 값으로 근사할 수 있다.', truth,
          'X는 근사적으로 ${seul(nT(m, s))} 따르니 {($k − $m)/$s} = ${syo(zT(t))}. P(X ≥ $k) ≈ ${syo('P(Z ≥ ${zT(t)})')}');
  }
}

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (n, p, s) = pick(r, _apPool);
      final m = (fi(n) * p).n;
      return numQ('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, X가 근사적으로 따르는 정규분포를 N(m, σ²)이라 하자. m + σ의 값은? (단, σ > 0)', m + s,
          'm = np = $m, σ² = npq = ${sira('${s * s}')} σ = $s, m + σ = ${syo('${m + s}')}');
    case 1:
      final (n, p, s) = pick(r, _apPool);
      return numQ('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, X가 근사적으로 따르는 정규분포의 표준편차는?', s,
          'npq = $n × ${p.text} × ${(fi(1) - p).text} = ${sira('${s * s}')} 표준편차는 ${syo('$s')}');
    case 2:
    case 3:
      return _apProb(r);
    case 4:
      return _apProb(r, word: true);
    default:
      final (who, what, p) = pick(r, const [
        ('한 개의 동전을', '앞면이 나오는', Fr.c(1, 2)),
        ('한 개의 주사위를', '1의 눈이 나오는', Fr.c(1, 6)),
        ('한 개의 주사위를', '3의 배수의 눈이 나오는', Fr.c(1, 3)),
      ]);
      final (n, _, s) = pick(r, [for (final e in _apPool) if (e.$2 == p) e]);
      final m = (fi(n) * p).n;
      final t = pick(r, _tsFor(s, const [-20, -15, -10, 10, 15, 20]));
      final k = _kOf(n, p, s, t);
      final ge = t > 0;
      final ans = ge ? pGe(t) : cdf(t);
      return probPick(r, '$who $n번 던질 때, $what 횟수가 $k ${ge ? '이상' : '이하'}일 확률을 주어진 표준정규분포표를 이용하여 구한 것은?', ans,
          [ge ? cdf(t) : pGe(t), phi(t), 5000 + phi(t)],
          '$what 횟수 X는 ${seul(bT(n, p))} 따르고 np = $m, npq = ${s * s}라 근사적으로 ${seul(nT(m, s))} 따라요. ${sira(_stdT(m, s, k))} 확률은 ${syo(d4(ans))}',
          figure: normTable([t]));
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (n, p, s) = pick(r, _apPool);
      final m = (fi(n) * p).n;
      final t = pick(r, _tsFor(s, const [5, 10, 15, 20, 25]));
      final k = _kOf(n, p, s, t);
      return numQ('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, P(X ≥ k) = ${seul(d4(pGe(t)))} 만족시키는 상수 k의 값을 주어진 표준정규분포표를 이용하여 구하시오.', k,
          'X는 근사적으로 ${seul(nT(m, s))} 따라요. P(X ≥ k) = 0.5 − P(0 ≤ Z ≤ {(k − $m)/$s}) = ${sira(d4(pGe(t)))} {(k − $m)/$s} = ${zT(t)}, k = ${syo('$k')}',
          figure: normTable([t]));
    case 1:
      final (n, p, s) = pick(r, _apPool);
      final m = (fi(n) * p).n;
      final t = pick(r, _tsFor(s, const [5, 10, 15, 20]));
      final k = _kOf(n, p, s, t);
      return numQ('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, P(X ≤ k) = ${seul(d4(cdf(t)))} 만족시키는 상수 k의 값을 주어진 표준정규분포표를 이용하여 구하시오.', k,
          'X는 근사적으로 ${seul(nT(m, s))} 따라요. P(X ≤ k) = 0.5 + P(0 ≤ Z ≤ {(k − $m)/$s}) = ${sira(d4(cdf(t)))} {(k − $m)/$s} = ${zT(t)}, k = ${syo('$k')}',
          figure: normTable([t]));
    case 2:
      final (n, p, s) = pick(r, _apPool);
      final m = (fi(n) * p).n;
      final t = pick(r, _tsFor(s, const [5, 10, 15, 20, 25]));
      final c = t * s ~/ 10;
      final ans = 2 * phi(t);
      return probPick(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, P(${m - c} ≤ X ≤ ${m + c})의 값을 주어진 표준정규분포표를 이용하여 구한 것은?', ans,
          [phi(t), 5000 + phi(t), 10000 - ans],
          'X는 근사적으로 ${seul(nT(m, s))} 따라요. 평균 ${seul('$m')} 가운데 두고 양쪽으로 $c씩이라 P(−${zT(t)} ≤ Z ≤ ${zT(t)}) = 2 × ${d4(phi(t))} = ${syo(d4(ans))}',
          figure: normTable([t]));
    case 3:
      final (n, p, s) = pick(r, _apPool);
      final m = (fi(n) * p).n;
      final t = pick(r, _tsFor(s, const [5, 10, 15, 20]));
      final k = _kOf(n, p, s, t);
      final ans = pGe(t);
      return probPick(r, '이항분포 B(n, p)를 따르는 확률변수 X에 대하여 E(X) = $m, V(X) = ${s * s}일 때, P(X ≥ $k)의 값을 주어진 표준정규분포표를 이용하여 구한 것은? (단, n은 충분히 크다.)', ans,
          [cdf(t), phi(t), pGe(t * 2 > 30 ? t : t * 2)],
          'n이 충분히 크니 X는 근사적으로 N(E(X), V(X)) = ${seul(nT(m, s))} 따라요. ${_stdT(m, s, k)}라 P(X ≥ $k) = P(Z ≥ ${zT(t)}) = ${syo(d4(ans))}',
          figure: normTable([t]));
    case 4:
      return _apProb(r, word: true);
    default:
      final (n, p, s) = pick(r, _apPool);
      final m = (fi(n) * p).n;
      final a = pick(r, _tsFor(s, const [-20, -15, -10, -5]));
      final b = pick(r, _tsFor(s, const [5, 10, 15, 20]));
      final ans = cdf(a) + pGe(b);
      return probPick(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, P(X ≤ ${_kOf(n, p, s, a)}) + P(X ≥ ${_kOf(n, p, s, b)})의 값을 주어진 표준정규분포표를 이용하여 구한 것은?', ans,
          [10000 - ans, phi(-a) + phi(b), cdf(a) + cdf(b) - 10000 > 0 ? cdf(a) + cdf(b) - 10000 : 5000 - ans.abs() ~/ 2],
          'X는 근사적으로 ${seul(nT(m, s))} 따라요. 두 꼬리 P(Z ≤ ${zT(a)}) = ${d4(cdf(a))}, P(Z ≥ ${zT(b)}) = ${sen(d4(pGe(b)))} 더하면 ${syo(d4(ans))}',
          figure: normTable([a, b]));
  }
}

final ElemTree _h3Stat4 = manuscriptTree(
  id: '고3-통계-04',
  title: '이항분포와 정규분포의 관계',
  codes: _codesApprox,
  summary: '이항분포 B(n, p)에서 n이 충분히 크면(보통 np ≥ 5, nq ≥ 5) X는 근사적으로 정규분포 N(np, npq)를 따라요. '
      'Z = {(X − np)/√{npq}}로 표준화해 표준정규분포표로 확률을 구해요.',
  stages: [
    stage('고3-통계-04', 'check', _check, '개념 이해', 25, 'H3-ST-04-K', _t4Check),
    stage('고3-통계-04', 'compute', _c, '근사 정규분포 · 표준화 확률', 45, 'H3-ST-04-C', _t4Calc),
    stage('고3-통계-04', 'compute2', _c, '거꾸로 구하기 · 양쪽 꼬리 · 실생활 근사', 60, 'H3-ST-04-D', _t4Deep),
  ],
);

// ───────────────────────── 5. 통계적 추정 ─────────────────────────

const List<_Fact> _t5Facts = [
  ('조사 대상 전체를 모집단, 모집단에서 뽑은 일부를 표본이라 한다.', true, '전체가 모집단, 그중 실제로 조사하는 일부가 표본이에요'),
  ('표본은 조사하기 편한 대상만 골라 뽑는 것이 좋다.', false, '모집단의 각 대상이 뽑힐 확률이 같도록 임의추출해야 표본이 모집단을 잘 대표해요'),
  ('모평균이 m인 모집단에서 크기가 n인 표본을 임의추출할 때, 표본평균 X̄에 대하여 E(X̄) = m이다.', true, '표본평균의 평균은 모평균과 같아요'),
  ('모분산이 σ²인 모집단에서 크기가 n인 표본을 임의추출할 때, 표본평균 X̄에 대하여 V(X̄) = {σ²/n}이다.', true, 'n개를 평균하면 흩어진 정도가 줄어 분산이 {1/n}배가 돼요'),
  ('모분산이 σ²인 모집단에서 크기가 n인 표본을 임의추출할 때, 표본평균 X̄에 대하여 V(X̄) = σ²이다.', false, 'V(X̄) = {σ²/n}이에요. 표본평균은 낱낱의 값보다 덜 흩어져요'),
  ('모표준편차가 σ인 모집단에서 크기가 n인 표본을 임의추출할 때, 표본평균 X̄에 대하여 σ(X̄) = {σ/n}이다.', false, '분산이 {σ²/n}이라 표준편차는 {σ/√{n}}예요'),
  ('모표준편차가 σ인 모집단에서 크기가 n인 표본을 임의추출할 때, 표본평균 X̄에 대하여 σ(X̄) = {σ/√{n}}이다.', true, '분산 {σ²/n}의 양의 제곱근이에요'),
  ('모집단이 정규분포 N(m, σ²)을 따르면 크기가 n인 표본의 표본평균 X̄는 정규분포 N(m, {σ²/n})을 따른다.', true, '평균은 그대로 m, 분산은 {σ²/n}이에요'),
  ('모집단이 정규분포 N(m, σ²)을 따르면 크기가 n인 표본의 표본평균 X̄도 정규분포 N(m, σ²)을 따른다.', false, '분산이 {σ²/n}으로 작아져요. N(m, {σ²/n})이에요'),
  ('모집단의 분포가 정규분포가 아니어도 표본의 크기 n이 충분히 크면 표본평균 X̄는 근사적으로 정규분포를 따른다.', true, 'n이 충분히 크면 X̄의 분포는 N(m, {σ²/n})에 가까워져요'),
  ('신뢰도와 모표준편차가 같을 때, 표본의 크기 n이 커지면 모평균의 신뢰구간의 길이는 짧아진다.', true, '길이 2k{σ/√{n}}에서 √{n}이 분모에 있어요'),
  ('신뢰도와 모표준편차가 같을 때, 표본의 크기 n이 커지면 모평균의 신뢰구간의 길이는 길어진다.', false, '길이 2k{σ/√{n}}는 n이 커지면 짧아져요'),
  ('표본의 크기와 모표준편차가 같을 때, 신뢰도를 95%에서 99%로 높이면 신뢰구간의 길이는 길어진다.', true, 'k가 1.96에서 2.58로 커져서 길이 2k{σ/√{n}}가 길어져요'),
  ('표본의 크기와 모표준편차가 같을 때, 신뢰도를 95%에서 99%로 높이면 신뢰구간의 길이는 짧아진다.', false, '더 확실하게 포함하려면 구간을 넓혀야 해요. k가 1.96에서 2.58로 커져 길어져요'),
  ('신뢰도와 모표준편차가 같을 때, 신뢰구간의 길이를 {1/2}로 줄이려면 표본의 크기를 4배로 해야 한다.', true, '길이는 {1/√{n}}에 비례하니 √{n}을 2배, 곧 n을 4배로 해요'),
  ('신뢰도와 모표준편차가 같을 때, 신뢰구간의 길이를 {1/2}로 줄이려면 표본의 크기를 2배로 해야 한다.', false, 'n을 2배로 하면 길이는 {1/√{2}}배예요. {1/2}배가 되려면 4배로 해야 해요'),
  ('모평균 m에 대한 신뢰도 95%의 신뢰구간은 언제나 m을 포함한다.', false, '표본마다 구간이 달라져서, 그렇게 만든 구간 중 약 95%가 m을 포함한다는 뜻이에요'),
  ('크기가 n인 표본을 여러 번 임의추출하여 신뢰도 95%의 신뢰구간을 각각 만들면, 그중 약 95%는 모평균을 포함할 것으로 기대할 수 있다.', true, '신뢰도 95%의 뜻이 바로 이것이에요'),
];

/// σ(X̄) = {σ/√{n}}가 정수인 (σ, n, σ(X̄)).
const List<(int, int, int)> _sePool = [
  (4, 4, 2), (6, 9, 2), (8, 16, 2), (10, 25, 2), (12, 36, 2), (14, 49, 2), (12, 9, 4), (16, 16, 4), (20, 25, 4), (24, 36, 4),
  (10, 4, 5), (15, 9, 5), (20, 16, 5), (30, 36, 5), (9, 9, 3), (12, 16, 3), (15, 25, 3), (18, 9, 6), (24, 16, 6), (40, 100, 4), (20, 100, 2),
];

/// 단위 붙인 값: cm · kg · g은 띄어 쓴다.
String unitT(Object v, String unit) => const ['cm', 'kg', 'g'].contains(unit) ? '$v $unit' : '$v$unit';

const List<(String, String, String, String)> _estCtx = [
  ('어느 고등학교 학생들의 하루 수면 시간은', '분', '이 학교 학생 중에서 임의추출한', '명의 하루 수면 시간의 표본평균이'),
  ('어느 공장에서 생산하는 과자 한 봉지의 무게는', 'g', '이 공장에서 생산한 과자 중에서 임의추출한', '봉지의 무게의 표본평균이'),
  ('어느 지역 고등학생의 하루 스마트폰 사용 시간은', '분', '이 지역 고등학생 중에서 임의추출한', '명의 하루 스마트폰 사용 시간의 표본평균이'),
  ('어느 농장에서 수확한 귤 한 개의 무게는', 'g', '이 농장에서 수확한 귤 중에서 임의추출한', '개의 무게의 표본평균이'),
];

/// 신뢰도: (퍼센트, k × 100, P(|Z| ≤ k) 글).
const List<(int, int, String)> _levels = [(95, 196, 'P(|Z| ≤ 1.96) = 0.95'), (99, 258, 'P(|Z| ≤ 2.58) = 0.99')];

String _levelNote(int pct) => pct == 95
    ? '(단, Z가 표준정규분포를 따르는 확률변수일 때, P(|Z| ≤ 1.96) = 0.95로 계산한다.)'
    : '(단, Z가 표준정규분포를 따르는 확률변수일 때, P(|Z| ≤ 2.58) = 0.99로 계산한다.)';

/// 신뢰구간 문항 앞부분과 (σ, n, x̄, 신뢰도).
(String, int, int, int, int, int, int) _ciSetup(Random r) {
  final (sig, n, se) = pick(r, _sePool);
  final (pct, k, _) = pick(r, _levels);
  final ctx = pick(r, _estCtx);
  final xbar = rnd(r, 3 * sig, 3 * sig + 200);
  final lead = '${ctx.$1} 표준편차가 ${unitT(sig, ctx.$2)}인 정규분포를 따른다고 한다. ${ctx.$3} $n${ctx.$4} ${unitT(xbar, ctx.$2)}일 때, '
      '이 결과를 이용하여 구한 모평균 m에 대한 신뢰도 $pct%의 신뢰구간이 a ≤ m ≤ b';
  return (lead, sig, n, se, xbar, pct, k);
}

ElemProblem _t5Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 2:
      return _fact(r, _t5Facts);
    case 1:
      final sig = rnd(r, 2, 12), n = pick(r, const [2, 3, 4, 5, 8, 9, 10, 16, 25]);
      final v = Fr(sig * sig, n);
      final truth = _coin(r);
      final shown = truth ? v : pick(r, [fi(sig * sig), Fr(sig, n), Fr(sig * sig, n * n)].where((w) => w != v).toList());
      return h1Ox('정규분포 N(${rnd(r, 2, 9) * 10}, $sig²)을 따르는 모집단에서 크기가 $n인 표본을 임의추출할 때, 표본평균 X̄에 대하여 V(X̄) = ${shown.text}이다.', truth,
          'V(X̄) = {σ²/n} = {${sig * sig}/$n} = ${syo(v.text)}');
    case 3:
      final (sig, n, se) = pick(r, _sePool);
      final m = rnd(r, 5, 30) * 10;
      return intPick(r, '정규분포 ${seul(nT(m, sig))} 따르는 모집단에서 크기가 $n인 표본을 임의추출할 때, 표본평균 X̄의 표준편차는?', se, [sig, se * se, n, se + 1],
          'σ(X̄) = {σ/√{n}} = {$sig/√{$n}} = {$sig/${isqrt(n)}} = ${syo('$se')}');
    default:
      final (lead, sig, n, se, xbar, pct, k) = _ciSetup(r);
      final half = k * se;
      final lo = xbar * 100 - half, hi = xbar * 100 + half;
      final truth = _coin(r);
      final other = pct == 95 ? 258 : 196;
      final sh = truth ? half : pick(r, [other * se, k * se * 2, k * sig].where((h) => h != half).toList());
      return h1Ox('$lead일 때, a = ${d2(xbar * 100 - sh)}, b = ${d2(xbar * 100 + sh)}이다. ${_levelNote(pct)}', truth,
          '{σ/√{n}} = {$sig/√{$n}} = ${sira('$se')} 신뢰구간은 $xbar − ${d2(k)} × $se ≤ m ≤ $xbar + ${d2(k)} × $se, 곧 ${d2(lo)} ≤ m ≤ ${syo(d2(hi))}');
  }
}

ElemProblem _ciBound(Random r) {
  final (lead, sig, n, se, xbar, pct, k) = _ciSetup(r);
  final half = k * se;
  final upper = r.nextBool();
  final ans = upper ? xbar * 100 + half : xbar * 100 - half;
  final other = pct == 95 ? 258 : 196;
  final wrong = [
    for (final h in [other * se, k * se * 2, k * se ~/ 2, k * sig, half]) ...[d2(xbar * 100 + h), d2(xbar * 100 - h)]
  ];
  return strPick(r, '$lead이다. ${upper ? 'b' : 'a'}의 값은? ${_levelNote(pct)}', d2(ans), wrong,
      '{σ/√{n}} = {$sig/√{$n}} = ${sira('$se')} ${upper ? 'b' : 'a'} = $xbar ${upper ? '+' : '−'} ${d2(k)} × $se = ${syo(d2(ans))}');
}

ElemProblem _ciLength(Random r) {
  final (lead, sig, n, se, xbar, pct, k) = _ciSetup(r);
  final len = 2 * k * se;
  final other = pct == 95 ? 258 : 196;
  return strPick(r, '$lead이다. b − a의 값은? ${_levelNote(pct)}', d2(len), [d2(k * se), d2(2 * other * se), d2(2 * k * sig), d2(4 * k * se), d2(other * se)],
      '신뢰구간의 길이는 2 × ${d2(k)} × {σ/√{n}} = 2 × ${d2(k)} × {$sig/√{$n}} = ${syo(d2(len))}. 표본평균 ${sen('$xbar')} 길이에 영향을 주지 않아요');
}

/// 표본평균 확률: 모집단 N(m, σ²), 크기 n.
ElemProblem _xbarProb(Random r, {int? forceKind}) {
  final (sig, n, se) = pick(r, [for (final e in _sePool) if (e.$3.isEven) e]);
  final m = rnd(r, 5, 30) * 10;
  var (kind, ts) = _eventKind(r);
  if (forceKind != null) kind = forceKind;
  if (kind == 2 && ts.length < 2) ts = [ts[0] < 0 ? ts[0] : -ts[0], ts[0].abs()];
  if (kind != 2 && ts.length > 1) ts = [ts[1]];
  final ev = _eventText(kind, ts, 'X̄', (t) => numText(_xOf(m, se, t)));
  final zev = _eventText(kind, ts, 'Z', zT);
  final ans = _eventP(kind, ts);
  return probPick(r, '정규분포 ${seul(nT(m, sig))} 따르는 모집단에서 크기가 $n인 표본을 임의추출하여 구한 표본평균을 X̄라 할 때, $ev의 값을 주어진 표준정규분포표를 이용하여 구한 것은?', ans,
      [..._eventWrong(kind, ts), _eventP(kind, [for (final t in ts) (t * se ~/ sig).clamp(-30, 30) ~/ 5 * 5])],
      'X̄는 N($m, {${sig * sig}/$n}) = ${seul(nT(m, se))} 따라요. Z = ${sro('{(X̄ − $m)/$se}')} 표준화하면 $ev = ${_probWhy(zev, ans)}',
      figure: normTable(ts));
}

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (sig, n, se) = pick(r, _sePool);
      final m = rnd(r, 5, 30) * 10;
      return numQ('모평균이 $m, 모표준편차가 $sig인 모집단에서 크기가 $n인 표본을 임의추출할 때, 표본평균 X̄의 표준편차는?', se,
          'σ(X̄) = {σ/√{n}} = {$sig/√{$n}} = {$sig/${isqrt(n)}} = ${syo('$se')}. 모평균은 표준편차와 관계없어요');
    case 1:
      final sig = rnd(r, 2, 15), n = rnd(r, 2, 40);
      final v = Fr(sig * sig, n);
      return frAns(r, '모표준편차가 $sig인 모집단에서 크기가 $n인 표본을 임의추출할 때, 표본평균 X̄의 분산은?', v, [Fr(sig, n), fi(sig * sig), Fr(sig * sig, n * n)],
          'V(X̄) = {σ²/n} = {${sig * sig}/$n} = ${syo(v.text)}');
    case 2:
      final d = _randDist(r);
      final n = pick(r, const [2, 3, 4, 5, 6, 8, 10]);
      if (r.nextBool()) {
        final e = distE(d);
        return frAns(r, '모집단의 확률변수 X의 확률분포를 표로 나타내면 다음과 같다. 이 모집단에서 크기가 $n인 표본을 임의추출하여 구한 표본평균 X̄에 대하여 E(X̄)의 값은?', e,
            [e / fi(n), e * fi(n), distE2(d)], 'E(X̄) = E(X) = ${_sumT(d, false)} = ${syo(e.text)}', figure: _distFig(d));
      }
      final v = distV(d) / fi(n);
      return frAns(r, '모집단의 확률변수 X의 확률분포를 표로 나타내면 다음과 같다. 이 모집단에서 크기가 $n인 표본을 임의추출하여 구한 표본평균 X̄에 대하여 V(X̄)의 값은?', v,
          [distV(d), distV(d) / fi(n * n), distE2(d) / fi(n)],
          'V(X) = E(X²) − {E(X)}² = ${distE2(d).text} − (${distE(d).text})² = ${sira(distV(d).text)} V(X̄) = {V(X)/$n} = ${syo(v.text)}',
          figure: _distFig(d));
    case 3:
      return _xbarProb(r);
    case 4:
      return _ciBound(r);
    default:
      return _ciLength(r);
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final s = rnd(r, 2, 10), u = rnd(r, 1, 6);
      final n = s * s, sig = s * u;
      final (pct, k, _) = pick(r, _levels);
      final len = 2 * k * u;
      return numQ('모표준편차가 $sig인 정규분포를 따르는 모집단에서 크기가 n인 표본을 임의추출하여 모평균 m을 신뢰도 $pct%로 추정한 신뢰구간의 길이가 ${d2(len)}일 때, n의 값은? ${_levelNote(pct)}', n,
          '신뢰구간의 길이는 2 × ${d2(k)} × {$sig/√{n}} = ${sira(d2(len))} √{n} = {(2 × ${d2(k)} × $sig)/${d2(len)}} = ${isqrt(n)}, n = ${syo('$n')}');
    case 1:
      final k = rnd(r, 2, 5);
      if (r.nextBool()) {
        return numQ('신뢰도와 모표준편차가 같을 때, 모평균의 신뢰구간의 길이를 처음의 {1/$k}로 줄이려면 표본의 크기를 처음의 몇 배로 해야 하는가?', k * k,
            '길이는 {1/√{n}}에 비례해요. 길이가 {1/$k}배가 되려면 √{n}이 $k배, n은 $k² = ${syo('${k * k}')}. 배로 해요');
      }
      return frChoice(r, '신뢰도와 모표준편차가 같을 때, 표본의 크기를 처음의 ${k * k}배로 하면 모평균의 신뢰구간의 길이는 처음의 몇 배가 되는가?', Fr(1, k), [Fr(1, k * k), fi(k), fi(k * k)],
          '길이 2k{σ/√{n}}에서 n이 ${k * k}배면 √{n}은 $k배라 길이는 ${syo('{1/$k}')}. 배');
    case 2:
      final (_, sig, n, se, xbar, pct, k) = _ciSetup(r);
      final half = k * se;
      return numQ('정규분포 N(m, $sig²)을 따르는 모집단에서 크기가 n인 표본을 임의추출하여 구한 표본평균이 $xbar일 때, 모평균 m에 대한 신뢰도 $pct%의 신뢰구간이 ${d2(xbar * 100 - half)} ≤ m ≤ ${d2(xbar * 100 + half)}이다. n의 값은? ${_levelNote(pct)}', n,
          '구간의 반 길이는 ${d2(half)} = ${d2(k)} × {$sig/√{n}}이라 √{n} = {(${d2(k)} × $sig)/${d2(half)}} = ${isqrt(n)}, n = ${syo('$n')}');
    case 3:
      final (_, sig, n, se, xbar, pct, k) = _ciSetup(r);
      final half = k * se;
      return numQ('정규분포 N(m, σ²)을 따르는 모집단에서 크기가 $n인 표본을 임의추출하여 구한 표본평균이 $xbar일 때, 모평균 m에 대한 신뢰도 $pct%의 신뢰구간이 ${d2(xbar * 100 - half)} ≤ m ≤ ${d2(xbar * 100 + half)}이다. σ의 값은? (단, σ > 0이고, Z가 표준정규분포를 따르는 확률변수일 때, ${_levels.firstWhere((e) => e.$1 == pct).$3}로 계산한다.)', sig,
          '반 길이 ${d2(half)} = ${d2(k)} × {σ/√{$n}}에서 {σ/${isqrt(n)}} = ${sira('$se')} σ = ${syo('$sig')}');
    case 4:
      return _xbarProb(r, forceKind: r.nextBool() ? 0 : 1);
    default:
      final (sig, n, se) = pick(r, [for (final e in _sePool) if (e.$3.isEven) e]);
      final m = rnd(r, 5, 30) * 10;
      final t = pick(r, const [5, 10, 15, 20, 25]);
      final c = t * se ~/ 10;
      final ans = 2 * phi(t);
      return probPick(r, '정규분포 ${seul(nT(m, sig))} 따르는 모집단에서 크기가 $n인 표본을 임의추출하여 구한 표본평균을 X̄라 할 때, P(|X̄ − $m| ≤ $c)의 값을 주어진 표준정규분포표를 이용하여 구한 것은?', ans,
          [phi(t), 5000 + phi(t), 2 * phi((t * se ~/ sig) ~/ 5 * 5 == 0 ? 5 : (t * se ~/ sig) ~/ 5 * 5)],
          'X̄는 ${seul(nT(m, se))} 따라요. P(|X̄ − $m| ≤ $c) = P(|Z| ≤ {$c/$se}) = P(|Z| ≤ ${zT(t)}) = 2 × ${d4(phi(t))} = ${syo(d4(ans))}',
          figure: normTable([t]));
  }
}

final ElemTree _h3Stat5 = manuscriptTree(
  id: '고3-통계-05',
  title: '통계적 추정',
  codes: _codesEst,
  summary: '모집단에서 크기가 n인 표본을 임의추출하면 표본평균 X̄는 E(X̄) = m, V(X̄) = {σ²/n}, σ(X̄) = {σ/√{n}}이고, 모집단이 정규분포이면 X̄는 N(m, {σ²/n})을 따라요. '
      '모평균의 신뢰구간은 x̄ − k{σ/√{n}} ≤ m ≤ x̄ + k{σ/√{n}} (95%는 k = 1.96, 99%는 k = 2.58), 길이는 2k{σ/√{n}}예요.',
  stages: [
    stage('고3-통계-05', 'check', _check, '개념 이해', 25, 'H3-ST-05-K', _t5Check),
    stage('고3-통계-05', 'compute', _c, '표본평균의 분포 · 신뢰구간', 45, 'H3-ST-05-C', _t5Calc),
    stage('고3-통계-05', 'compute2', _c, '표본의 크기 · 신뢰구간의 길이 · σ 구하기', 60, 'H3-ST-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h3StatApplied = appliedTree(
  id: '고3-통계-응용',
  title: '통계 응용',
  codes: _codesAll,
  summary: '기댓값 · 분산의 성질, 이항분포의 평균 · 분산, 정규분포의 대칭과 표준화, 표본평균의 분포와 신뢰구간을 거꾸로 쓰거나 두 단계로 이어 써요. '
      '먼저 「어떤 분포를 따르는가」를 정하고, 그 분포의 평균과 표준편차를 구한 다음 표준화하면 대부분 풀려요.',
  remember: 'V(X) = E(X²) − {E(X)}² · E(aX + b) = aE(X) + b · V(aX + b) = a²V(X) · B(n, p): E(X) = np, V(X) = npq · Z = {(X − m)/σ} · '
      'X̄: N(m, {σ²/n}) · 신뢰구간 x̄ ± k{σ/√{n}}',
  core: '이산확률변수는 표로 E(X)와 V(X)를 구하고, 이항분포는 np와 npq로 바로 구해요. 정규분포는 평균을 대칭축으로 두고 표준화해 표를 읽어요. '
      '표본평균은 분산이 {1/n}배인 정규분포를 따르고, 신뢰구간의 길이는 2k{σ/√{n}}예요',
  typePrefix: 'H3-STX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b) = _ab2(r);
        return numQ('확률변수 X에 대하여 V(${linT(a, b)}) = □V(X)일 때, □ 안에 알맞은 수는?', a * a,
            'V(aX + b) = a²V(X)라서 □ = (${numText(a)})² = ${syo('${a * a}')}. b = ${sen(numText(b))} 분산에 영향을 주지 않아요');
      case 1:
        final (_, n, _) = pick(r, _sePool);
        return numQ('모표준편차가 σ인 모집단에서 크기가 $n인 표본을 임의추출할 때, 표본평균 X̄의 표준편차는 {σ/□}이다. □ 안에 알맞은 자연수는?', isqrt(n),
            'σ(X̄) = {σ/√{n}} = {σ/√{$n}}이라 □ = ${syo('${isqrt(n)}')}');
      default:
        final (m, s) = _ms(r);
        final d = rnd(r, 1, 3 * s);
        return numQ('확률변수 X가 정규분포 ${seul(nT(m, s))} 따를 때, P(X ≤ ${m - d}) = P(X ≥ □)이다. □ 안에 알맞은 수는?', m + d,
            '정규분포곡선은 직선 x = $m에 대하여 대칭이에요. ${m - d}보다 $d만큼 작은 쪽 꼬리와 같은 넓이는 $m + $d = ${syo('${m + d}')}. 이상인 쪽이에요');
    }
  },
  reverse: (r, i) {
    switch (i % 4) {
      case 0:
        final (n, p, s) = pick(r, _sigPool);
        final e = (fi(n) * p).n;
        return numQ('확률변수 X가 이항분포 B(n, p)를 따르고 E(X) = $e, σ(X) = $s일 때, n의 값은?', n,
            'V(X) = npq = ${s * s}이고 np = ${sira('$e')} q = {${s * s}/$e} = ${sira((fi(1) - p).text)} p = ${p.text}, n = {$e/p} = ${syo('$n')}');
      case 1:
        final (m, s) = _ms(r);
        final t = pick(r, const [5, 10, 15, 20]);
        final x = _xOf(m, s, t);
        return numQ('확률변수 X가 정규분포 N($m, σ²)을 따르고 P(X ≥ $x) = ${d4(pGe(t))}일 때, σ의 값은? (단, σ > 0이고, 주어진 표준정규분포표를 이용한다.)', s,
            'P(X ≥ $x) = 0.5 − P(0 ≤ Z ≤ {${x - m}/σ}) = ${sira(d4(pGe(t)))} P(0 ≤ Z ≤ {${x - m}/σ}) = ${d4(phi(t))}, {${x - m}/σ} = ${zT(t)}, σ = ${syo('$s')}',
            figure: normTable([t]));
      case 2:
        final a = pick(r, const [2, 3, 4, 5, -2, -3]);
        final m = rnd(r, 1, 9), b = rnd(r, 1, 9);
        return intPick(r, '확률변수 X에 대하여 E(X) = $m, E(aX + $b) = ${numText(a * m + b)}일 때, 상수 a의 값은?', a, [-a, a * m, a + b], 'aE(X) + $b = ${numText(a * m + b)}에서 ${m == 1 ? '' : m == -1 ? '−' : numText(m)}a = ${numText(a * m)}, a = ${syo(numText(a))}', positive: false);
      default:
        final s = rnd(r, 2, 10), u = rnd(r, 1, 5);
        final n = s * s;
        final (pct, k, _) = pick(r, _levels);
        final len = 2 * k * u;
        return numQ('정규분포 N(m, σ²)을 따르는 모집단에서 크기가 $n인 표본을 임의추출하여 모평균 m을 신뢰도 $pct%로 추정한 신뢰구간의 길이가 ${d2(len)}일 때, σ의 값은? (단, σ > 0이고, Z가 표준정규분포를 따르는 확률변수일 때, ${_levels.firstWhere((e) => e.$1 == pct).$3}로 계산한다.)', s * u,
            '2 × ${d2(k)} × {σ/√{$n}} = ${sira(d2(len))} {σ/$s} = $u, σ = ${syo('${s * u}')}');
    }
  },
  mix: (r, i) {
    if (i % 2 == 1) return _xbarProb(r);
    final (n, p, s) = pick(r, _sigPool);
    final (a, b) = _ab2(r);
    return numQ('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, V(${linT(a, b)})의 값은?', a * a * s * s,
        'V(X) = npq = $n × ${p.text} × ${(fi(1) - p).text} = ${sira('${s * s}')} V(${linT(a, b)}) = ${a * a} × ${s * s} = ${syo('${a * a * s * s}')}');
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final (dd, cells, a, _) = _unknownDist(r);
        final e = distE(dd);
        return frAns(r, '$_distLead E(X)의 값은? (단, a는 상수이다.)', e, [a, e + fi(1), distE2(dd), e * fi(2)],
            '먼저 확률의 합이 1이라 a = ${sira(a.text)} E(X) = ${_sumT(dd, false)} = ${syo(e.text)}',
            figure: distTable([for (final x in dd.$1) numText(x)], cells));
      case 1:
        final p = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(1, 4)]);
        final n = rnd(r, 2, 6);
        final e = fi(n) * p, v = e * (fi(1) - p);
        final ans = _bp(n, p, 0);
        return frChoice(r, '이항분포 B(n, p)를 따르는 확률변수 X에 대하여 E(X) = ${e.text}, V(X) = ${v.text}일 때, P(X = 0)의 값은?', ans, [_pow(p, n), fi(1) - ans, _bp(n, p, 1)],
            'q = {V(X)/E(X)} = ${sira((fi(1) - p).text)} p = ${p.text}, n = ${syo('$n')}. P(X = 0) = q${sup(n)} = ${syo(ans.text)}');
      default:
        final (m, s) = _ms(r);
        final d = pick(r, const [2, 4, 6, 8]);
        final t = pick(r, const [-15, -10, -5, 5, 10, 15, 20]);
        final x = _xOf(m, s, t);
        final ans = cdf(t);
        return probPick(r, '확률변수 X가 정규분포 N(m, $s²)을 따르고 P(X ≥ ${m + d}) = P(X ≤ ${m - d})일 때, P(X ≤ $x)의 값을 주어진 표준정규분포표를 이용하여 구한 것은?', ans,
            [pGe(t), phi(t), cdf(-t)],
            '대칭이라 m = {(${m + d} + ${m - d})/2} = ${syo('$m')}. ${sira(_stdT(m, s, x))} P(X ≤ $x) = P(Z ≤ ${zT(t)}) = ${syo(d4(ans))}',
            figure: normTable([t]));
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final (n, p) = _np(r);
        final e = (fi(n) * p).n;
        return intPick(r, '확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때, E(X)의 값은?', e, [n, (fi(n) * (fi(1) - p)).n, e + 1], 'E(X) = np = ${syo('$e')}');
      case 1:
        final a = pick(r, const [2, 3, 4, 5]), v = rnd(r, 2, 9);
        return intPick(r, '확률변수 X에 대하여 V(X) = $v일 때, V(${a}X + ${rnd(r, 1, 9)})의 값은?', a * a * v, [a * v, a * v + 1, a * a * v + a], 'V(aX + b) = a²V(X) = ${a * a} × $v = ${syo('${a * a * v}')}');
      default:
        final (sig, n, se) = pick(r, _sePool);
        return intPick(r, '모표준편차가 $sig인 모집단에서 크기가 $n인 표본을 임의추출할 때, 표본평균 X̄의 표준편차는?', se, [sig, se * se, n, se + 1], 'σ(X̄) = {$sig/√{$n}} = ${syo('$se')}');
    }
  },
);

/// 고3 「확률과 통계」 3단원 「통계」.
final ElemUnit unitH3Stat = ElemUnit(
  id: 'h3-stat',
  grade: 12,
  term: 2,
  title: '통계',
  achievementCodes: _codesAll,
  trees: [_h3Stat1, _h3Stat2, _h3Stat3, _h3Stat4, _h3Stat5],
  applied: _h3StatApplied,
);
