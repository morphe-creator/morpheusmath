/// 고3 「미적분Ⅱ」 1단원 「수열의 극한」 (고3 과정 grade 12, 2022 개정 미적분Ⅱ 첫째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h3-seqlim.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h3_seqlim_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2, 최상위 Lv 5는 뒤에 이어 붙임) → 대단원 평가.
///
/// 소단원
/// - 고3-수열극한-01 수열의 수렴과 발산 (수렴 · 발산 · 진동, 극한의 성질, {∞/∞} 꼴, 근호 차의 유리화, 대소 관계)
/// - 고3-수열극한-02 등비수열의 극한 (rⁿ의 수렴 조건 −1 < r ≤ 1, 밑이 가장 큰 항으로 나누기, 극한으로 정의된 함수)
/// - 고3-수열극한-03 급수 (부분합 Sₙ, 급수의 합, 부분분수로 지우기, 수렴하면 aₙ → 0)
/// - 고3-수열극한-04 등비급수 (합 {a/1 − r}, 수렴 조건 −1 < r < 1, 순환소수, 도형 · 공 튀기기 활용)
///
/// 고2 「수열」(h2-seq: 등차 · 등비수열, ∑) · 「함수의 극한과 연속」(h2-limit)에서 이어진다.
/// 단계 key 규칙은 고2 · 고3 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
/// 소단원을 늘릴 때는 트리를 [unitH3SeqLim.trees] 끝에 붙이기만 한다(기존 단계 id · 진도 키는 그대로).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_calc_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 미적분Ⅱ 「수열의 극한」 성취기준(기존 미적분Ⅰ 코드 표기와 같은 꼴).
const List<String> _codes1 = ['12미적Ⅱ-01-01', '12미적Ⅱ-01-02'];
const List<String> _codes2 = ['12미적Ⅱ-01-03'];
const List<String> _codes3 = ['12미적Ⅱ-01-04'];
const List<String> _codes4 = ['12미적Ⅱ-01-05', '12미적Ⅱ-01-06'];
const List<String> _codesAll = ['12미적Ⅱ-01-01', '12미적Ⅱ-01-02', '12미적Ⅱ-01-03', '12미적Ⅱ-01-04', '12미적Ⅱ-01-05', '12미적Ⅱ-01-06'];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 분수식 수열 글: {분자/분모}(변수 n).
String ratSeqT(List<int> num, List<int> den) => '{${poly(num, 'n')}/${poly(den, 'n')}}';

/// 차수가 같은 분수식 수열의 극한값(최고차항 계수의 비).
Fr ratSeqLim(List<int> num, List<int> den) => num.length == den.length ? Fr(num.first, den.first) : (num.length < den.length ? fi(0) : throw StateError('발산'));

/// 등비 밑 글: ({2/3}) · (−{1/2}) · 3 · (−2).
String baseT(Fr r) => r.isInt ? (r.n < 0 ? '(${numText(r.n)})' : '${r.n}') : (r.sign < 0 ? '(−${(-r).text})' : '(${r.text})');

/// 거듭제곱 글 rⁿ, rⁿ⁻¹ 등.
String powT(Fr r, String ex) => '${baseT(r)}$ex';

// ───────────────────────── 01 수열의 수렴과 발산 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('수열 {aₙ}에서 n이 한없이 커질 때 aₙ이 일정한 값 α에 한없이 가까워지면 수열 {aₙ}은 α에 수렴한다고 한다.', true,
      'α를 수열의 극한값이라 하고 lim_{n→∞} aₙ = α로 써요.'),
  ('수열 {(−1)ⁿ}은 수렴한다.', false, '항이 −1, 1, −1, 1, …로 번갈아 나와 한 값에 가까워지지 않아요. 수렴하지도 양 · 음의 무한대로 발산하지도 않으니 진동해요.'),
  ('lim_{n→∞} aₙ = α, lim_{n→∞} bₙ = β이면 lim_{n→∞} aₙbₙ = αβ이다.', true, '두 수열이 모두 수렴하면 곱의 극한은 극한의 곱이에요.'),
  ('lim_{n→∞} aₙ = ∞, lim_{n→∞} bₙ = ∞이면 lim_{n→∞} (aₙ − bₙ) = 0이다.', false,
      'aₙ = 2n, bₙ = n이면 aₙ − bₙ = n이라 양의 무한대로 발산해요. ∞ − ∞는 값이 정해진 꼴이 아니라서 식을 정리해 봐야 해요.'),
  ('lim_{n→∞} {1/n} = 0이다.', true, 'n이 커질수록 {1/n}은 0에 한없이 가까워져요.'),
  ('분자와 분모의 차수가 같은 분수식 수열의 극한값은 분자와 분모의 최고차항의 계수의 비이다.', true, '분모의 최고차항으로 분자와 분모를 나누면 나머지 항은 모두 0으로 가요.'),
  ('분모의 차수가 분자의 차수보다 높은 분수식 수열은 발산한다.', false, '분모가 더 빨리 커지니 0에 수렴해요. 예를 들어 {n/n² + 1}은 0에 수렴해요.'),
  ('모든 자연수 n에 대하여 aₙ < bₙ이고 lim_{n→∞} aₙ = α, lim_{n→∞} bₙ = β이면 α < β이다.', false,
      'aₙ = 0, bₙ = {1/n}이면 aₙ < bₙ이지만 두 극한값은 모두 0이에요. 극한으로 가면 등호가 생길 수 있어 α ≤ β까지만 말할 수 있어요.'),
  ('모든 자연수 n에 대하여 aₙ ≤ cₙ ≤ bₙ이고 lim_{n→∞} aₙ = lim_{n→∞} bₙ = α이면 lim_{n→∞} cₙ = α이다.', true,
      '양쪽에서 같은 값으로 조여 오니 가운데 수열도 그 값에 수렴해요.'),
  ('lim_{n→∞} (√{n² + n} − n)은 ∞ − ∞ 꼴이므로 그 값은 0이다.', false, '유리화하면 {n/√{n² + n} + n}이고, n으로 나누면 {1/2}에 수렴해요.'),
  ('수열 {n²}은 양의 무한대로 발산한다.', true, 'n²은 한없이 커지니 lim_{n→∞} n² = ∞예요.'),
  ('수열 {aₙ}이 α에 수렴하면 수열 {aₙ₊₁}도 α에 수렴한다.', true, 'aₙ₊₁은 같은 수열을 한 칸 밀어 본 것이라 극한값이 같아요.'),
  ('lim_{n→∞} aₙ = 2이면 lim_{n→∞} {aₙ + 1/aₙ − 1} = 3이다.', true, '분모의 극한 2 − 1 = 1이 0이 아니라 {2 + 1/2 − 1} = 3이에요.'),
  ('두 수열 {aₙ}, {bₙ}이 모두 발산하면 수열 {aₙ + bₙ}도 반드시 발산한다.', false, 'aₙ = n, bₙ = −n이면 둘 다 발산하지만 합은 0이라 수렴해요.'),
];

/// 차수가 같은 분수식(분모의 최고차항 계수는 양수).
(List<int>, List<int>) _ratSame(Random r) {
  final deg = rnd(r, 1, 2);
  final num = [nz(r, -6, 6), for (var i = 0; i < deg; i++) rnd(r, -5, 5)];
  final den = [rnd(r, 1, 5), for (var i = 0; i < deg; i++) rnd(r, -5, 5)];
  return (num, den);
}

ElemProblem _ratOx(Random r) {
  final (num, den) = _ratSame(r);
  final v = ratSeqLim(num, den);
  final t = r.nextBool();
  final wrongs = [Fr(num.last == 0 ? 1 : num.last, den.last == 0 ? 1 : den.last), fi(num.first), Fr(den.first, num.first), -v, v + fi(1)].where((w) => w != v).toList();
  final shown = t ? v : pick(r, wrongs);
  return h1Ox('$kLimN ${ratSeqT(num, den)} = ${shown.text}이다.', t,
      '분모의 최고차항 ${fro(poly([den.first, ...List.filled(den.length - 1, 0)], 'n'))} 분자와 분모를 나누면 나머지 항은 0으로 가요. 극한값은 {${numText(num.first)}/${den.first}} = ${fyo(v.text)}');
}

ElemProblem _ratPick(Random r) {
  final (num, den) = _ratSame(r);
  final v = ratSeqLim(num, den);
  return frPick(r, '${limN(ratSeqT(num, den))}의 값은?', v, [Fr(num.last == 0 ? 2 : num.last, den.last == 0 ? 3 : den.last), fi(num.first), ...frNear(v)],
      '분자와 분모를 분모의 최고차항으로 나누면 ${fen(limN(ratSeqT(num, den)))} 최고차항 계수의 비 {${numText(num.first)}/${den.first}} = ${fyo(v.text)}');
}

/// 수열 하나가 수렴하는지 O/X(수렴 · 발산 반반).
ElemProblem _convOx(Random r) {
  final a = rnd(r, 2, 5), b = rnd(r, 1, 6);
  final items = <(String, bool, String)>[
    ('{${poly([a, b], 'n')}/n + 1}', true, '분자 · 분모의 차수가 같아서 최고차항 계수의 비 ${fro(a)} 수렴해요'),
    ('{n/n² + $b}', true, '분모의 차수가 더 높아서 0으로 수렴해요'),
    ('√{n² + ${a}n} − n', true, '유리화하면 {${a}n/√{n² + ${a}n} + n} → {$a/2}로 수렴해요'),
    ('({1/$a})ⁿ', true, '공비가 −1 < r < 1인 등비수열이라 0으로 수렴해요'),
    ('{n² + $b/${poly([a, 1], 'n')}}', false, '분자의 차수가 더 높아서 양의 무한대로 발산해요'),
    ('(−1)ⁿ', false, '−1과 1이 번갈아 나와 진동하므로 발산해요'),
    ('√{n + $a}', false, '한없이 커지므로 양의 무한대로 발산해요'),
    ('$aⁿ', false, '공비가 1보다 큰 등비수열이라 양의 무한대로 발산해요'),
  ];
  final want = r.nextBool();
  final (e, t, why) = pick(r, items.where((x) => x.$2 == want).toList());
  return h1Ox('일반항이 aₙ = $e인 수열 {aₙ}은 수렴한다.', t, '$why.');
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _ratOx(r),
      2 => _ratPick(r),
      3 => _convOx(r),
      _ => _fact(r, _t1Facts),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final num = [nz(r, -8, 8), rnd(r, -6, 6), rnd(r, -6, 6)], den = [rnd(r, 1, 6), rnd(r, -6, 6), rnd(r, 1, 6)];
      final v = ratSeqLim(num, den);
      return frQ(r, '${limN(ratSeqT(num, den))}의 값은?', v, frNear(v),
          '분자와 분모를 n²으로 나누면 {${numText(num.first)} + …/${den.first} + …}이고, n이 커지면 나머지 항은 0으로 가요. 그래서 {${numText(num.first)}/${den.first}} = ${fyo(v.text)}');
    case 1:
      final a = nz(r, -4, 4), b = rnd(r, -5, 5), c = rnd(r, 1, 6), d = rnd(r, 1, 6);
      final v = Fr(a * a, c);
      return frQ(r, '$kLimN {(${poly([a, b], 'n')})²/${poly([c, 0, d], 'n')}}의 값은?', v, [Fr(a, c), Fr(2 * a, c), ...frNear(v)],
          '분자를 펼치면 ${fira(poly([a * a, 2 * a * b, b * b], 'n'))} 분자 · 분모 모두 이차식이에요. 최고차항 계수의 비 {${a * a}/$c} = ${fyo(v.text)}');
    case 2:
      final a = pick(r, const [-8, -7, -6, -5, -4, -3, -2, 2, 3, 4, 5, 6, 7, 8]);
      final v = Fr(a, 2);
      return frQ(r, '$kLimN (√{n² ${a > 0 ? '+' : '−'} ${a.abs() == 1 ? '' : a.abs()}n} − n)의 값은?', v, [fi(a), fi(0), -v, Fr(a, 4)],
          '∞ − ∞ 꼴이라 유리화해요. {(n² ${a > 0 ? '+' : '−'} ${a.abs() == 1 ? '' : a.abs()}n) − n²/√{n² ${a > 0 ? '+' : '−'} ${a.abs() == 1 ? '' : a.abs()}n} + n} = {${coefOf(a, 'n')}/√{n² ${a > 0 ? '+' : '−'} ${a.abs() == 1 ? '' : a.abs()}n} + n}이고, n으로 나누면 {${numText(a)}/1 + 1} = ${fyo(v.text)}');
    case 3:
      final al = rnd(r, -5, 5), be = nz(r, -5, 5), p = nz(r, -4, 4), q = nz(r, -4, 4);
      if (r.nextBool()) {
        final v = p * al - q * be;
        return frQ(r, '두 수열 {aₙ}, {bₙ}에 대하여 $kLimN aₙ = ${numText(al)}, $kLimN bₙ = ${numText(be)}일 때, $kLimN (${coefOf(p, 'aₙ')}${termS(-q, 'bₙ')})의 값은?', fi(v), frNear(fi(v)),
            '두 수열이 모두 수렴하니 실수배와 합 · 차의 극한으로 나눠요. ${numText(p)} × ${par(al)} − ${par(q)} × ${par(be)} = ${fyo(numText(v))}');
      }
      final v = Fr(al * be + p, be);
      return frQ(r, '두 수열 {aₙ}, {bₙ}에 대하여 $kLimN aₙ = ${numText(al)}, $kLimN bₙ = ${numText(be)}일 때, $kLimN {aₙbₙ${tail(p)}/bₙ}의 값은?', v, [fi(al), Fr(al * be, be + p == 0 ? 1 : be + p), ...frNear(v)],
          '분모의 극한 ${fga(numText(be))} 0이 아니라 극한을 그대로 넣어요. {${par(al)} × ${par(be)}${tail(p)}/${numText(be)}} = ${fyo(v.text)}');
    default:
      final s = rnd(r, 1, 4), b = rnd(r, 1, 9), c = rnd(r, 1, 5), d = rnd(r, -5, 5);
      final v = Fr(s, c);
      return frQ(r, '$kLimN {√{${s * s}n² + $b}/${poly([c, d], 'n')}}의 값은?', v, [Fr(s * s, c), fi(s), ...frNear(v)],
          '분자 · 분모를 n으로 나누면 √{${s * s}n² + $b} ÷ n = √{${s * s} + {$b/n²}} → ${fyo(s)}. 그래서 {$s/$c} = ${fyo(v.text)}');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, -6, 6), c = rnd(r, -6, 6), b = rnd(r, 1, 9), d = rnd(r, 1, 9);
      if (a == c) return _t1Deep(r, i);
      final v = Fr(a - c, 2);
      return frQ(r, '$kLimN (√{${poly([1, a, b], 'n')}} − √{${poly([1, c, d], 'n')}})의 값은?', v, [fi(a - c), Fr(b - d, 2), -v, Fr(a + c, 2)],
          '유리화하면 {(${poly([1, a, b], 'n')}) − (${poly([1, c, d], 'n')})/√{${poly([1, a, b], 'n')}} + √{${poly([1, c, d], 'n')}}} = {${poly([a - c, b - d], 'n')}/…}예요. 분모는 n의 약 2배라 n으로 나누면 {${numText(a - c)}/2} = ${fyo(v.text)}');
    case 1:
      final a = nz(r, -9, 9);
      final v = Fr(a, 2);
      return frQ(r, '$kLimN n(√{n² ${a > 0 ? '+' : '−'} ${a.abs()}} − n)의 값은?', v, [fi(a), fi(0), -v, Fr(a, 4)],
          '유리화하면 n × {${numText(a)}/√{n² ${a > 0 ? '+' : '−'} ${a.abs()}} + n}이에요. 분자 · 분모를 n으로 나누면 {${numText(a)}/√{1 ${a > 0 ? '+' : '−'} {${a.abs()}/n²}} + 1} → ${fyo(v.text)}');
    case 2:
      final al = nz(r, -6, 6), p = nz(r, -4, 4), q = rnd(r, -5, 5);
      final v = fi(p * al);
      return frQ(r, '수열 {aₙ}이 $kLimN naₙ = ${feul(numText(al))} 만족시킬 때, $kLimN (${poly([p, q], 'n')})aₙ의 값은?', v, [fi(al), fi(p * al + q), ...frNear(v)],
          '(${poly([p, q], 'n')})aₙ = naₙ × {${poly([p, q], 'n')}/n}으로 나눠 보면 극한을 아는 꼴이 돼요. {${poly([p, q], 'n')}/n} → ${fira(numText(p))} ${numText(al)} × ${par(p)} = ${fyo(numText(p * al))}');
    case 3:
      final a = nz(r, -5, 5), k = rnd(r, 1, 4), w = rnd(r, 1, 6);
      final v = Fr(a, k);
      return frQ(r, '수열 {cₙ}이 모든 자연수 n에 대하여 ${poly([a, 0, -w], 'n')} < cₙ < ${feul(poly([a, 0, w], 'n'))} 만족시킬 때, $kLimN {cₙ/${poly([k, 0, 1], 'n')}}의 값은?', v,
          [fi(a), Fr(a, k + 1), ...frNear(v)],
          '각 변을 ${poly([k, 0, 1], 'n')}(양수)로 나누면 {${poly([a, 0, -w], 'n')}/${poly([k, 0, 1], 'n')}} < {cₙ/${poly([k, 0, 1], 'n')}} < {${poly([a, 0, w], 'n')}/${poly([k, 0, 1], 'n')}}예요. 양쪽 극한이 모두 {${numText(a)}/$k}이라 가운데도 ${fyo(v.text)}');
    default:
      final a = rnd(r, 1, 6), b = rnd(r, -4, 4);
      final v = Fr(a, 2);
      return frQ(r, '$kLimN {1/n²}∑_{k=1}{n}(${poly([a, b], 'k')})의 값은?', v, [fi(a), Fr(a + b, 2), ...frNear(v)],
          '∑_{k=1}{n}(${poly([a, b], 'k')}) = ${a == 1 ? '' : a}{n(n + 1)/2}${fyo(termS(b, 'n'))}. 이 식은 n의 이차식이고 n²의 계수는 {$a/2}라서 극한값은 ${fyo(v.text)}');
  }
}

final ElemTree _h3SeqLim1 = manuscriptTree(
  id: '고3-수열극한-01',
  title: '수열의 수렴과 발산',
  codes: _codes1,
  summary: 'n이 한없이 커질 때 aₙ이 한 값 α에 가까워지면 수렴(lim_{n→∞} aₙ = α), 그렇지 않으면 발산(양 · 음의 무한대 또는 진동)이에요. '
      '분수식은 분모의 최고차항으로 나누고, 근호 차의 ∞ − ∞ 꼴은 유리화해요. 수렴하는 수열끼리는 합 · 차 · 곱 · 몫(분모 극한 ≠ 0)의 극한을 나눠 구해요.',
  stages: [
    stage('고3-수열극한-01', 'check', _check, '개념 이해', 25, 'H3-SL-01-K', tidyGen(_t1Check)),
    stage('고3-수열극한-01', 'compute', _c, '분수식 · 근호 차 · 극한의 성질', 45, 'H3-SL-01-C', tidyGen(_t1Calc)),
    stage('고3-수열극한-01', 'compute2', _c, '두 근호의 차 · naₙ 꼴 · 대소 관계 · ∑와 극한', 60, 'H3-SL-01-D', tidyGen(_t1Deep)),
  ],
);

// ───────────────────────── 02 등비수열의 극한 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('−1 < r < 1이면 lim_{n→∞} rⁿ = 0이다.', true, '|r| < 1이면 거듭 곱할수록 절댓값이 줄어 0에 가까워져요.'),
  ('r = 1이면 수열 {rⁿ}은 1에 수렴한다.', true, '1ⁿ = 1이라 모든 항이 1이에요.'),
  ('r = −1이면 수열 {rⁿ}은 −1에 수렴한다.', false, '−1, 1, −1, 1, …로 번갈아 나와 진동해요.'),
  ('수열 {rⁿ}이 수렴하기 위한 필요충분조건은 −1 < r ≤ 1이다.', true, '−1 < r < 1이면 0, r = 1이면 1에 수렴하고, 나머지는 발산해요.'),
  ('수열 {rⁿ}이 수렴하기 위한 필요충분조건은 −1 ≤ r ≤ 1이다.', false, 'r = −1이면 진동해서 수렴하지 않아요. 왼쪽 끝 −1은 빠져요.'),
  ('r > 1이면 lim_{n→∞} rⁿ = ∞이다.', true, '1보다 큰 수를 거듭 곱하면 한없이 커져요.'),
  ('r < −1이면 수열 {rⁿ}은 음의 무한대로 발산한다.', false, '부호가 번갈아 바뀌면서 절댓값이 커지니 진동해요.'),
  ('lim_{n→∞} {3ⁿ + 2ⁿ/3ⁿ} = 1이다.', true, '분자 · 분모를 3ⁿ으로 나누면 {1 + ({2/3})ⁿ/1} → 1이에요.'),
  ('lim_{n→∞} {2ⁿ⁺¹/2ⁿ + 1} = 1이다.', false, '분자 · 분모를 2ⁿ으로 나누면 {2/1 + ({1/2})ⁿ} → 2예요.'),
  ('수열 {({1/2})ⁿ}은 0에 수렴한다.', true, '공비 {1/2}의 절댓값이 1보다 작아요.'),
  ('등비수열 {arⁿ⁻¹}이 수렴하면 반드시 −1 < r < 1이다.', false, 'r = 1이면 모든 항이 a라서 a에 수렴해요. 또 a = 0이면 r에 상관없이 0에 수렴해요.'),
  ('수열 {rⁿ}이 수렴하면 lim_{n→∞} rⁿ⁺¹ = lim_{n→∞} rⁿ이다.', true, 'rⁿ⁺¹은 같은 수열을 한 칸 민 것이라 극한값이 같아요.'),
];

const List<Fr> _ratios = [
  Fr.c(1, 2), Fr.c(-1, 2), Fr.c(2, 3), Fr.c(-2, 3), Fr.c(3, 2), Fr.c(-3, 2), Fr.c(1, 1), Fr.c(-1, 1), Fr.c(5, 4), Fr.c(-4, 5), Fr.c(1, 3), Fr.c(-3, 4),
];

ElemProblem _geoOx(Random r) {
  final q = pick(r, _ratios);
  final conv = q.n > -q.d && q.n <= q.d;
  final t = r.nextBool();
  final say = t == conv ? '수렴한다' : '발산한다';
  final truth = t;
  return h1Ox('수열 {${powT(q, 'ⁿ')}}은 $say.', truth,
      '공비가 ${fyo(q.text)}. ${conv ? '−1 < r ≤ 1을 만족시켜 수렴해요' : (q == fi(-1) ? 'r = −1이면 진동해서 발산해요' : '|r| > 1이라 발산해요')}.');
}

/// 밑이 다른 거듭제곱의 분수식: 가장 큰 밑으로 나눈다.
(String, Fr, String) _geoRat(Random r) {
  while (true) {
    final p = rnd(r, 3, 6), q = rnd(r, 2, p - 1);
    final c1 = nz(r, -3, 3), c2 = nz(r, -3, 3), c3 = rnd(r, 1, 3), c4 = nz(r, -3, 3);
    final s1 = rnd(r, 0, 1), s2 = rnd(r, 0, 1);
    String pw(int b, int s) => s == 0 ? '$bⁿ' : '$bⁿ⁺¹';
    String tm(int c, String w) => c == 1 ? w : (c == -1 ? '−$w' : '${numText(c)} × $w');
    final num = '${tm(c1, pw(p, s1))}${c2 > 0 ? ' + ' : ' − '}${tm(c2.abs(), pw(q, 0))}';
    final den = '${tm(c3, pw(p, s2))}${c4 > 0 ? ' + ' : ' − '}${tm(c4.abs(), pw(q, 0))}';
    final v = Fr(c1 * powInt(p, s1), c3 * powInt(p, s2));
    return ('{$num/$den}', v, '분자 · 분모를 가장 빨리 커지는 $pⁿ으로 나누면 ({$q/$p})ⁿ 꼴은 0으로 가요. 남는 것은 {${numText(c1 * powInt(p, s1))}/${c3 * powInt(p, s2)}} = ${fyo(v.text)}');
  }
}

ElemProblem _t2Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 4:
      return _fact(r, _t2Facts);
    case 1:
      return _geoOx(r);
    case 2:
      final (t, v, why) = _geoRat(r);
      return frPick(r, '${limN(t)}의 값은?', v, frNear(v), why);
    default:
      final a = rnd(r, -3, 3), b = rnd(r, 2, 5);
      final n = 2 * b;
      return frPick(r, '수열 {({${xm(a)}/$b})ⁿ}이 수렴하도록 하는 정수 x의 개수는?', fi(n), [fi(n - 1), fi(n + 1), fi(b), fi(n + 2)],
          '−1 < {${xm(a)}/$b} ≤ 1이어야 해요. ${numText(a - b)} < x ≤ ${numText(a + b)}라서 정수 x는 $n개예요.');
  }
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
    case 1:
      final (t, v, why) = _geoRat(r);
      return frQ(r, '${limN(t)}의 값은?', v, frNear(v), why);
    case 2:
      final a = rnd(r, -3, 3), b = rnd(r, 2, 6);
      final n = 2 * b;
      return numQ('수열 {({${xm(a)}/$b})ⁿ}이 수렴하도록 하는 정수 x의 개수는?', n,
          '−1 < {${xm(a)}/$b} ≤ 1이어야 해요. 각 변에 ${feul(b)} 곱하고 ${feul(numText(a))} 옮기면 ${numText(a - b)} < x ≤ ${fira(numText(a + b))} 정수 x는 $n개예요. 오른쪽 끝(값 1)은 들어가고 왼쪽 끝(값 −1)은 빠져요.');
    default:
      final q = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(3, 2), Fr.c(2, 1), Fr.c(3, 1), Fr.c(1, 1)]);
      final k = rnd(r, 1, 5);
      final big = q.n > q.d, one = q.n == q.d;
      final v = one ? Fr(1 + k, 2) : (big ? q : Fr(k, 1));
      return frQ(r, '$kLimN {${powT(q, 'ⁿ⁺¹')} + $k/${powT(q, 'ⁿ')} + 1}의 값은?', v, [q, fi(k), Fr(1 + k, 2), fi(1)].where((w) => w != v).toList(),
          one
              ? '밑이 1이라 모든 항이 {1 + $k/1 + 1} = ${fyo(v.text)}'
              : (big
                  ? '밑 ${fen(q.text)} 1보다 커서 분자 · 분모를 ${fro(powT(q, 'ⁿ'))} 나눠요. {${q.text} + $k × (${Fr(q.d, q.n).text})ⁿ/1 + (${Fr(q.d, q.n).text})ⁿ} → ${fyo(v.text)}'
                  : '밑 ${fen(q.text)} 1보다 작아 ${powT(q, 'ⁿ')} → 0이에요. {0 + $k/0 + 1} = ${fyo(v.text)}'));
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = nz(r, -4, 4), b = nz(r, 2, 3) * (r.nextBool() ? 1 : -1), c = pick(r, const [Fr.c(1, 2), Fr.c(-1, 2), Fr.c(1, 3), Fr.c(-1, 3)]);
      final v = fi(b) + Fr(1 + a, 2) + fi(a) * c;
      return frQ(r, '함수 f(x) = $kLimN {x^{2n+1}${termS(a, 'x')}/x^{2n} + 1}에 대하여 f(${numText(b)}) + f(1) + f(${c.text})의 값은?', v,
          [fi(b) + fi(1) + fi(a) * c, fi(a * b) + Fr(1 + a, 2) + c, ...frNear(v)],
          '|x| > 1이면 x^{2n}으로 나눠 f(x) = x, |x| < 1이면 x^{2n} → 0이라 f(x) = ${coefOf(a, 'x')}, x = 1이면 f(1) = {1 + ${par(a)}/2}예요. '
          'f(${numText(b)}) = ${numText(b)}, f(1) = ${Fr(1 + a, 2).text}, f(${c.text}) = ${(fi(a) * c).text}라서 합은 ${fyo(v.text)}');
    case 1:
      final s = rnd(r, 2, 3), q = pick(r, [for (var t = 2; t < s * s; t++) if (t != s) t]);
      final c1 = nz(r, -3, 3), c2 = nz(r, -4, 4), c3 = rnd(r, 1, 3), c4 = nz(r, -4, 4);
      final v = Fr(c1, c3 * s * s);
      // 계수와 거듭제곱 밑이 붙어 39ⁿ처럼 읽히지 않게 「3 × 9ⁿ」으로 쓴다.
      String cx(int c, String w) => c == 1 ? w : (c == -1 ? '−$w' : '${numText(c)} × $w');
      String tx(int c, String w) => c > 0 ? ' + ${cx(c, w)}' : ' − ${cx(-c, w)}';
      return frQ(r, '$kLimN {${cx(c1, '${s * s}ⁿ')}${tx(c2, '$qⁿ')}/${cx(c3, '$s^{2n+2}')}${tx(c4, '$qⁿ')}}의 값은?', v, [Fr(c1, c3), Fr(c1, c3 * s), ...frNear(v)],
          '$s^{2n+2} = ${s * s} × ${s * s}ⁿ이에요. 분자 · 분모를 ${s * s}ⁿ으로 나누면 (${Fr(q, s * s).text})ⁿ → 0이라 분자는 ${numText(c1)}, 분모는 ${c3 * s * s}에 가까워져요. 값은 ${fyo(v.text)}');
    case 2:
      final a = rnd(r, 1, 4), b = rnd(r, -2, 3), c = rnd(r, 2, 4);
      var cnt = 0;
      for (var x = -30; x <= 30; x++) {
        final ok1 = x > -a && x <= a;
        final ok2 = x - b > -c && x - b <= c;
        if (ok1 && ok2) cnt++;
      }
      if (cnt == 0) return _t2Deep(r, i);
      return numQ('두 수열 {({x/$a})ⁿ}, {({${xm(b)}/$c})ⁿ}이 모두 수렴하도록 하는 정수 x의 개수는?', cnt,
          '첫째는 −1 < {x/$a} ≤ 1에서 ${numText(-a)} < x ≤ $a, 둘째는 ${numText(b - c)} < x ≤ ${fyo(numText(b + c))}. 두 범위를 동시에 만족시키는 정수는 $cnt개예요.');
    default:
      final k = rnd(r, 1, 6);
      final v = Fr(k, 1) + Fr(1 + k, 2) + fi(2);
      return frQ(r, '함수 f(r) = $kLimN {r^{n+1} + $k/rⁿ + 1}에 대하여 f({1/2}) + f(1) + f(2)의 값은? (단, r > 0이다.)', v, [fi(k) + fi(2), Fr(1 + k, 2) * fi(3), ...frNear(v)],
          '0 < r < 1이면 rⁿ → 0이라 f(r) = $k, r = 1이면 f(1) = {1 + $k/2}, r > 1이면 rⁿ으로 나눠 f(r) = r예요. $k + ${Fr(1 + k, 2).text} + 2 = ${fyo(v.text)}');
  }
}

final ElemTree _h3SeqLim2 = manuscriptTree(
  id: '고3-수열극한-02',
  title: '등비수열의 극한',
  codes: _codes2,
  summary: '수열 {rⁿ}은 r > 1이면 양의 무한대로 발산, r = 1이면 1, −1 < r < 1이면 0에 수렴, r ≤ −1이면 진동해요. 수렴 조건은 −1 < r ≤ 1이에요. '
      '밑이 여러 개면 가장 큰 밑의 거듭제곱으로 분자 · 분모를 나누고, x^{2n}이 든 함수는 |x| > 1 · |x| < 1 · x = ±1로 나눠요.',
  stages: [
    stage('고3-수열극한-02', 'check', _check, '개념 이해', 25, 'H3-SL-02-K', tidyGen(_t2Check)),
    stage('고3-수열극한-02', 'compute', _c, '가장 큰 밑으로 나누기 · 수렴 조건', 45, 'H3-SL-02-C', tidyGen(_t2Calc)),
    stage('고3-수열극한-02', 'compute2', _c, '극한으로 정의된 함수 · 두 수렴 조건', 60, 'H3-SL-02-D', tidyGen(_t2Deep)),
  ],
);

// ───────────────────────── 03 급수 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('급수 ∑_{n=1}{∞} aₙ의 부분합 Sₙ이 S에 수렴하면 급수의 합은 S이다.', true, '급수의 합은 부분합 Sₙ = a₁ + a₂ + … + aₙ의 극한으로 정해요.'),
  ('급수 ∑_{n=1}{∞} aₙ이 수렴하면 lim_{n→∞} aₙ = 0이다.', true, 'aₙ = Sₙ − Sₙ₋₁이고 두 부분합이 같은 값으로 가니 차는 0으로 가요.'),
  ('lim_{n→∞} aₙ = 0이면 급수 ∑_{n=1}{∞} aₙ은 수렴한다.', false, 'aₙ = √{n + 1} − √{n}은 0으로 가지만 Sₙ = √{n + 1} − 1은 한없이 커져요. 거꾸로는 성립하지 않아요.'),
  ('lim_{n→∞} aₙ ≠ 0이면 급수 ∑_{n=1}{∞} aₙ은 발산한다.', true, '「수렴하면 aₙ → 0」의 대우예요. 발산 판정에 바로 써요.'),
  ('급수 ∑_{n=1}{∞} {1/n(n + 1)}의 합은 1이다.', true, '{1/n} − {1/n + 1}로 쪼개면 Sₙ = 1 − {1/n + 1} → 1이에요.'),
  ('두 급수 ∑_{n=1}{∞} aₙ, ∑_{n=1}{∞} bₙ이 수렴하면 급수 ∑_{n=1}{∞} (aₙ + bₙ)도 수렴한다.', true, '부분합끼리 더한 것의 극한이라 두 합을 더한 값에 수렴해요.'),
  ('두 급수가 수렴하면 ∑_{n=1}{∞} aₙbₙ의 값은 두 급수의 합의 곱이다.', false, 'a₁b₁ + a₂b₂ + …는 (a₁ + a₂ + …)(b₁ + b₂ + …)와 달라요. 곱에는 이런 성질이 없어요.'),
  ('급수 ∑_{n=1}{∞} (−1)ⁿ은 0에 수렴한다.', false, '부분합이 −1, 0, −1, 0, …으로 진동해서 발산해요.'),
  ('수열 {aₙ}이 수렴하면 급수 ∑_{n=1}{∞} aₙ도 수렴한다.', false, 'aₙ = 1이면 수열은 1에 수렴하지만 Sₙ = n이라 급수는 발산해요.'),
  ('급수 ∑_{n=1}{∞} (aₙ − 2)가 수렴하면 lim_{n→∞} aₙ = 2이다.', true, '수렴하는 급수의 일반항 aₙ − 2는 0으로 가니 aₙ → 2예요.'),
  ('부분합이 Sₙ = {n/n + 1}인 급수의 합은 1이다.', true, '급수의 합은 lim_{n→∞} Sₙ = 1이에요.'),
  ('급수 ∑_{n=1}{∞} (√{n + 1} − √{n})은 수렴한다.', false, '부분합은 √{n + 1} − 1이라 양의 무한대로 발산해요.'),
];

Fr _harm(int k) {
  var s = fi(0);
  for (var j = 1; j <= k; j++) {
    s = s + Fr(1, j);
  }
  return s;
}

ElemProblem _teleOx(Random r) {
  final k = rnd(r, 1, 3), c = pick(r, [k, 2 * k, 6]);
  final v = Fr(c, k) * _harm(k);
  final t = r.nextBool();
  final shown = t ? v : pick(r, [Fr(c, k), fi(c), v * fi(2), Fr(c, k) * _harm(k + 1)].where((w) => w != v).toList());
  return h1Ox('∑_{n=1}{∞} {$c/n(n + $k)} = ${shown.text}이다.', t,
      '{$c/n(n + $k)} = {$c/$k}({1/n} − {1/n + $k})로 쪼개면 앞쪽 $k개 항 ${[for (var j = 1; j <= k; j++) '{1/$j}'].join(' + ')}만 남아요. 합은 ${fyo(v.text)}');
}

ElemProblem _seriesPick(Random r) {
  final m = rnd(r, 2, 4);
  final items = <(String, bool, String)>[
    ('{1/n(n + 1)}', true, '{1/n} − {1/n + 1}로 쪼개면 부분합이 1 − {1/n + 1} → 1이라 수렴해요'),
    ('({1/$m})ⁿ', true, '공비 {1/$m}의 등비급수라 −1 < r < 1이어서 수렴해요'),
    ('({2/3})ⁿ', true, '공비 {2/3}의 등비급수라 수렴해요'),
    ('{1/n(n + 2)}', true, '{1/2}({1/n} − {1/n + 2})로 쪼개면 부분합이 수렴해요'),
    ('{n/n + 1}', false, '일반항이 1로 가서 0이 아니므로 발산해요'),
    ('(√{n + 1} − √{n})', false, '일반항은 0으로 가지만 부분합이 √{n + 1} − 1이라 한없이 커져 발산해요'),
    ('(−1)ⁿ', false, '일반항이 0으로 가지 않으므로 발산해요'),
    ('({3/2})ⁿ', false, '공비가 1보다 커서 발산해요'),
  ];
  final want = r.nextBool();
  final (e, t, why) = pick(r, items.where((x) => x.$2 == want).toList());
  return h1Ox('급수 ${ser(e)}는 수렴한다.', t, '$why.');
}

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 4:
      return _fact(r, _t3Facts);
    case 1:
      return _teleOx(r);
    case 2:
      final p = rnd(r, 0, 4), c = rnd(r, 1, 3);
      final v = Fr(c, p + 1);
      final np = p == 0 ? 'n' : '(n + $p)';
      final c0 = c == 1 ? '' : '$c';
      return frPick(r, '${ser('{$c/$np(n + ${p + 1})}')}의 값은?', v, [fi(c), Fr(c, p + 2), if (p > 0) Fr(c, p), ...frNear(v)],
          '{$c/$np(n + ${p + 1})} = $c0({1/${p == 0 ? 'n' : 'n + $p'}} − {1/n + ${p + 1}})로 쪼개면 Sₙ = $c0({1/${p + 1}} − {1/n + ${p + 1}})이에요. 극한은 ${fyo(v.text)}');
    default:
      return _seriesPick(r);
  }
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final k = rnd(r, 1, 3), c = pick(r, [k, 2 * k, 3 * k, 6]);
      final v = Fr(c, k) * _harm(k);
      return frQ(r, '${ser('{$c/n(n + $k)}')}의 값은?', v, [Fr(c, k), fi(c), Fr(c, k) * _harm(k + 1), ...frNear(v)],
          '{$c/n(n + $k)} = {$c/$k}({1/n} − {1/n + $k})예요. 차례로 지우면 ${[for (var j = 1; j <= k; j++) '{1/$j}'].join(' + ')}만 남고, {$c/$k} × ${_harm(k).text} = ${fyo(v.text)}');
    case 1:
      final c = rnd(r, 1, 8);
      final v = Fr(c, 2);
      return frQ(r, '${ser('{$c/(2n − 1)(2n + 1)}')}의 값은?', v, [fi(c), Fr(c, 4), ...frNear(v)],
          '{$c/(2n − 1)(2n + 1)} = {$c/2}({1/2n − 1} − {1/2n + 1})예요. 지우고 남는 것은 첫 항 1이라 {$c/2} × 1 = ${fyo(v.text)}');
    case 2:
      final p = nz(r, -6, 6), q = rnd(r, -5, 5), s = rnd(r, 1, 4);
      final v = Fr(p, s);
      return frQ(r, '수열 {aₙ}에 대하여 급수 ${fga(ser('(aₙ − {${poly([p, q], 'n')}/${poly([s, 1], 'n')}})'))} 수렴할 때, $kLimN aₙ의 값은?', v, [fi(p), fi(q), ...frNear(v)],
          '급수가 수렴하면 일반항은 0으로 가요. aₙ − {${poly([p, q], 'n')}/${poly([s, 1], 'n')}} → 0이고 {${poly([p, q], 'n')}/${poly([s, 1], 'n')}} → {${numText(p)}/$s}라서 lim_{n→∞} aₙ = ${fyo(v.text)}');
    default:
      final a = nz(r, -6, 6), b = rnd(r, -5, 5), c = rnd(r, 1, 4), d = rnd(r, 1, 5);
      final v = Fr(a, c);
      return frQ(r, '수열 {aₙ}의 첫째항부터 제n항까지의 합 Sₙ이 Sₙ = {${poly([a, b], 'n')}/${poly([c, d], 'n')}}일 때, ${ser('aₙ')}의 값은?', v, [Fr(b, d), fi(a), fi(0), ...frNear(v)],
          '급수의 합은 부분합의 극한이에요. lim_{n→∞} Sₙ = {${numText(a)}/$c} = ${fyo(v.text)}');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final p = rnd(r, 0, 3), q = rnd(r, 1, 3);
      var v = fi(0);
      for (var j = 1; j <= q; j++) {
        v = v + Fr(1, p + j);
      }
      final a = p == 0 ? '{1/n}' : '{1/n + $p}';
      return frQ(r, '${ser('($a − {1/n + ${p + q}})')}의 값은?', v, [Fr(1, p + 1), Fr(q, p + 1), v + Fr(1, p + q + 1), ...frNear(v)],
          '부분합을 펼치면 $q칸씩 떨어진 항끼리 지워져요. 앞쪽 ${[for (var j = 1; j <= q; j++) '{1/${p + j}}'].join(' + ')}만 남고 뒤쪽 항은 0으로 가니 합은 ${fyo(v.text)}');
    case 1:
      final p = nz(r, -4, 4), qq = nz(r, -3, 3), s = rnd(r, -5, 5), t = rnd(r, -4, 4);
      if (p + t == 0) return _t3Deep(r, i);
      final v = Fr(qq * p + s, p + t);
      return frQ(r, '수열 {aₙ}에 대하여 급수 ${fga(ser('(aₙ${tail(-p)})'))} 수렴할 때, $kLimN {${coefOf(qq, 'aₙ')}${tail(s)}/aₙ${tail(t)}}의 값은?', v, [Fr(qq, 1), Fr(s, t == 0 ? 1 : t), ...frNear(v)],
          '급수가 수렴하니 aₙ${tail(-p)} → 0, 곧 lim_{n→∞} aₙ = ${fyo(numText(p))}. 분모의 극한 ${fga(numText(p + t))} 0이 아니라 그대로 넣으면 ${fyo(v.text)}');
    case 2:
      final a = rnd(r, -9, 9), b = rnd(r, -9, 9);
      if ((a + b).isOdd) return _t3Deep(r, i);
      final v = Fr(a + b, 2);
      return frQ(r, '두 수열 {aₙ}, {bₙ}에 대하여 ${ser('(aₙ + bₙ)')} = ${numText(a)}, ${ser('(aₙ − bₙ)')} = ${numText(b)}일 때, ${ser('aₙ')}의 값은? (단, 두 급수 ${ser('aₙ')}, ${fen(ser('bₙ'))} 수렴한다.)', v,
          [Fr(a - b, 2), fi(a), fi(a + b), ...frNear(v)],
          '두 급수가 수렴하니 합 · 차로 나눌 수 있어요. 두 식을 더하면 2${ser('aₙ')} = ${numText(a + b)}라서 ${ser('aₙ')} = ${fyo(v.text)}');
    default:
      final p = nz(r, -5, 5), m = rnd(r, 1, 4), k = rnd(r, -4, 4);
      final v = fi(m * p);
      return frQ(r, '수열 {aₙ}에 대하여 급수 ${fga(ser('(naₙ${tail(-p)})'))} 수렴할 때, $kLimN (${poly([m, k], 'n')})aₙ의 값은?', v, [fi(p), fi(m * p + k), ...frNear(v)],
          '급수가 수렴하니 naₙ → ${fyo(numText(p))}. (${poly([m, k], 'n')})aₙ = naₙ × {${poly([m, k], 'n')}/n}이고 {${poly([m, k], 'n')}/n} → ${fira(m)} ${fyo(numText(m * p))}');
  }
}

final ElemTree _h3SeqLim3 = manuscriptTree(
  id: '고3-수열극한-03',
  title: '급수',
  codes: _codes3,
  summary: '급수 ∑_{n=1}{∞} aₙ의 합은 부분합 Sₙ의 극한이에요. 분수꼴 일반항은 부분분수로 쪼개 앞뒤를 지우고, 남는 항을 세요. '
      '급수가 수렴하면 lim_{n→∞} aₙ = 0이지만 거꾸로는 성립하지 않아요. 그래서 aₙ → 0이 아니면 바로 발산이에요.',
  stages: [
    stage('고3-수열극한-03', 'check', _check, '개념 이해', 25, 'H3-SL-03-K', tidyGen(_t3Check)),
    stage('고3-수열극한-03', 'compute', _c, '부분분수 · 부분합의 극한 · 일반항의 극한', 45, 'H3-SL-03-C', tidyGen(_t3Calc)),
    stage('고3-수열극한-03', 'compute2', _c, '여러 칸 지우기 · 수렴 조건으로 극한 구하기', 60, 'H3-SL-03-D', tidyGen(_t3Deep)),
  ],
);

// ───────────────────────── 04 등비급수 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('첫째항이 0이 아닌 등비급수 ∑_{n=1}{∞} arⁿ⁻¹은 −1 < r < 1일 때만 수렴한다.', true, '|r| ≥ 1이면 일반항이 0으로 가지 않아 발산해요.'),
  ('−1 < r < 1이면 ∑_{n=1}{∞} arⁿ⁻¹ = {a/1 − r}이다.', true, 'Sₙ = {a(1 − rⁿ)/1 − r}에서 rⁿ → 0이에요.'),
  ('등비급수 ∑_{n=1}{∞} rⁿ⁻¹은 r = 1일 때 1에 수렴한다.', false, 'r = 1이면 Sₙ = n이라 발산해요. 등비수열 {rⁿ}의 수렴 조건(−1 < r ≤ 1)과 헷갈리지 않아요.'),
  ('등비급수 ∑_{n=1}{∞} ({1/2})ⁿ의 합은 1이다.', true, '첫째항 {1/2}, 공비 {1/2}라 {{1/2}/1 − {1/2}} = 1이에요.'),
  ('등비급수 ∑_{n=1}{∞} ({1/3})ⁿ⁻¹의 합은 {1/2}이다.', false, '첫째항이 1이라 {1/1 − {1/3}} = {3/2}예요.'),
  ('순환소수 0.\\dot{3}은 등비급수 0.3 + 0.03 + 0.003 + …의 합이다.', true, '첫째항 0.3, 공비 0.1인 등비급수라 {0.3/0.9} = {1/3}이에요.'),
  ('0.\\dot{9} = 1이다.', true, '0.9 + 0.09 + … = {0.9/1 − 0.1} = 1이에요.'),
  ('등비급수의 공비가 −1이면 합은 0이다.', false, '부분합이 a, 0, a, 0, …으로 진동해서 발산해요.'),
  ('등비급수 ∑_{n=1}{∞} (x − 1)ⁿ이 수렴하면 0 < x < 2이다.', true, '공비 x − 1이 −1 < x − 1 < 1이어야 해요.'),
  ('첫째항이 0이 아닌 등비급수 ∑_{n=1}{∞} arⁿ⁻¹이 수렴하면 등비수열 {arⁿ⁻¹}도 수렴한다.', true, '급수가 수렴하면 −1 < r < 1이라 수열은 0에 수렴해요.'),
  ('등비수열 {rⁿ}이 수렴하면 등비급수 ∑_{n=1}{∞} rⁿ도 수렴한다.', false, 'r = 1이면 수열은 1에 수렴하지만 급수는 1 + 1 + …로 발산해요.'),
  ('닮음비가 {1/2}인 닮은 도형을 한없이 그릴 때, 모든 도형의 넓이의 합은 처음 도형의 넓이의 2배이다.', false, '넓이의 비는 닮음비의 제곱 {1/4}이라 합은 {1/1 − {1/4}} = {4/3}배예요.'),
];

const List<Fr> _cvRatios = [Fr.c(1, 2), Fr.c(-1, 2), Fr.c(1, 3), Fr.c(-1, 3), Fr.c(2, 3), Fr.c(-2, 3), Fr.c(1, 4), Fr.c(3, 4), Fr.c(-3, 4), Fr.c(2, 5)];

ElemProblem _geoSumOx(Random r) {
  final q = pick(r, _cvRatios), a = nz(r, -4, 6);
  final v = fi(a) / (fi(1) - q);
  final t = r.nextBool();
  final shown = t ? v : pick(r, [fi(a) / (fi(1) + q), fi(a) * q / (fi(1) - q), v + fi(1), -v].where((w) => w != v).toList());
  return h1Ox('${ser('${a == 1 ? '' : (a == -1 ? '−' : numText(a))}${powT(q, 'ⁿ⁻¹')}')} = ${shown.text}이다.', t,
      '첫째항 ${numText(a)}, 공비 ${fen(q.text)} −1 < r < 1이라 수렴해요. 합은 {${numText(a)}/1 − ${par0(q)}} = ${fyo(v.text)}');
}

/// 순환소수 0.\dot{ab} 또는 0.a\dot{b}.
(String, Fr) _repDec(Random r) {
  if (r.nextBool()) {
    final ab = rnd(r, 10, 98);
    if (ab % 11 == 0) return _repDec(r);
    return ('0.\\dot{$ab}', Fr(ab, 99));
  }
  final a = rnd(r, 1, 9), b = rnd(r, 1, 8);
  if (a == b) return _repDec(r);
  return ('0.$a\\dot{$b}', Fr(10 * a + b - a, 90));
}

ElemProblem _t4Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 4:
      return _fact(r, _t4Facts);
    case 1:
      return _geoSumOx(r);
    case 2:
      final q = pick(r, _cvRatios), a = nz(r, -5, 6);
      final v = fi(a) / (fi(1) - q);
      return frPick(r, '${ser('${a == 1 ? '' : (a == -1 ? '−' : numText(a))}${powT(q, 'ⁿ⁻¹')}')}의 값은?', v, [fi(a) / (fi(1) + q), fi(a) * q / (fi(1) - q), ...frNear(v)],
          '첫째항 ${numText(a)}, 공비 ${q.text}인 등비급수라 {${numText(a)}/1 − ${par0(q)}} = ${fyo(v.text)}');
    default:
      final (t, v) = _repDec(r);
      return frPick(r, '순환소수 ${feul(t)} 등비급수로 나타내어 분수로 고친 것은?', v, [Fr(v.n + 1, v.d), Fr(v.n, v.d + 1), v + Fr(1, 10), v - Fr(1, 10), Fr(v.n * 10 % 97 + 1, 99), Fr(v.n, 90), Fr(v.n, 100)],
          '반복되는 부분을 등비급수로 보면 공비는 {1/100} 또는 {1/10}이에요. 합을 구해 정리하면 ${fyo(v.text)}');
  }
}

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final q = pick(r, _cvRatios), a = nz(r, -6, 9);
      final v = fi(a) / (fi(1) - q);
      return frQ(r, '${ser('${a == 1 ? '' : (a == -1 ? '−' : numText(a))}${powT(q, 'ⁿ⁻¹')}')}의 값은?', v, [fi(a) / (fi(1) + q), fi(a) * q / (fi(1) - q), ...frNear(v)],
          '첫째항 ${numText(a)}, 공비 ${q.text}(−1 < r < 1)라 {${numText(a)}/1 − ${par0(q)}} = ${fyo(v.text)}');
    case 1:
      final qd = rnd(r, 3, 6), p = rnd(r, 1, qd - 1);
      final v = Fr(p, qd * (qd - p));
      return frQ(r, '${ser('{$pⁿ/$qd^{n+1}}')}의 값은?', v, [Fr(p, qd - p), Fr(p, qd), Fr(1, qd - p), ...frNear(v)],
          '{$pⁿ/$qd^{n+1}} = {1/$qd}({$p/$qd})ⁿ이라 첫째항은 {$p/${qd * qd}}, 공비는 {$p/$qd}예요. {{$p/${qd * qd}}/1 − {$p/$qd}} = ${fyo(v.text)}');
    case 2:
      final a = rnd(r, -3, 3), b = rnd(r, 2, 6);
      return numQ('급수 ${fga(ser('({${xm(a)}/$b})ⁿ'))} 수렴하도록 하는 정수 x의 개수는?', 2 * b - 1,
          '공비 {${xm(a)}/$b}가 −1 < {${xm(a)}/$b} < 1이어야 해요. ${numText(a - b)} < x < ${fira(numText(a + b))} 양 끝이 빠지고 정수는 ${2 * b - 1}개예요. 등비수열의 수렴 조건과 달리 공비 1도 안 돼요.');
    case 3:
      final (t, v) = _repDec(r);
      return frQ(r, '순환소수 ${feul(t)} 등비급수의 합으로 나타내어 구한 값은?', v, [Fr(v.n + 1, v.d), v + Fr(1, 10), v - Fr(1, 10), Fr(v.n, v.d + 1)],
          t.contains('0.\\dot')
              ? '$t = {${(v * fi(99)).n}/100} + {${(v * fi(99)).n}/100²} + …이라 첫째항 {${(v * fi(99)).n}/100}, 공비 {1/100}예요. 합은 {${(v * fi(99)).n}/99} = ${fyo(v.text)}'
              : '$t = 0.${t[2]} + (0.0${t[t.length - 2]} + 0.00${t[t.length - 2]} + …)이라 뒤는 첫째항 0.0${t[t.length - 2]}, 공비 {1/10}인 등비급수예요. 정리하면 ${fyo(v.text)}');
    default:
      final p = rnd(r, 1, 3), q = rnd(r, p + 1, 5), m = p * q;
      final big = rnd(r, q + 1, q + 4);
      final d = m > big ? m : big;
      if (d <= p || d <= q) return _t4Calc(r, i);
      final v = Fr(p, d - p) + Fr(q, d - q);
      return frQ(r, '${ser('{$pⁿ + $qⁿ/$dⁿ}')}의 값은?', v, [Fr(p + q, d - p - q <= 0 ? 1 : d - p - q), Fr(p, d - p), Fr(q, d - q), ...frNear(v)],
          '두 등비급수로 나눠요. ${ser('({$p/$d})ⁿ')} = {$p/${d - p}}, ${ser('({$q/$d})ⁿ')} = {$q/${d - q}}라서 합은 ${fyo(v.text)}');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final s = rnd(r, 2, 12) * 2;
      if (r.nextBool()) {
        return numQ('넓이가 $s인 정사각형의 네 변의 중점을 이어 정사각형을 만드는 과정을 한없이 되풀이할 때, 처음 정사각형을 포함한 모든 정사각형의 넓이의 합은?', 2 * s,
            '중점을 이은 정사각형은 넓이가 {1/2}배예요(대각선이 처음 한 변과 같아요). 첫째항 $s, 공비 {1/2}인 등비급수라 {$s/1 − {1/2}} = ${fyo('${2 * s}')}');
      }
      final s3 = rnd(r, 1, 8) * 3;
      return numQ('넓이가 $s3인 정삼각형의 세 변의 중점을 이어 정삼각형을 만드는 과정을 한없이 되풀이할 때, 처음 정삼각형을 포함한 모든 정삼각형의 넓이의 합은?', 4 * s3 ~/ 3,
          '중점을 이은 정삼각형은 닮음비 {1/2}, 넓이비 {1/4}예요. 첫째항 $s3, 공비 {1/4}라 {$s3/1 − {1/4}} = ${fyo('${4 * s3 ~/ 3}')}');
    case 1:
      final q = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(3, 4), Fr.c(1, 4)]);
      final h = q.d * (q.d - q.n) * rnd(r, 1, 3);
      final v = fi(h) * (fi(1) + q) / (fi(1) - q);
      return frQ(r, '높이가 $h m인 곳에서 공을 떨어뜨렸더니 땅에 닿을 때마다 직전 높이의 ${q.text}배만큼 튀어 오른다. 공이 멈출 때까지 움직인 거리의 합은 몇 m인가?', v,
          [fi(h) / (fi(1) - q), fi(h) * fi(2) / (fi(1) - q), ...frNear(v)],
          '처음 $h m를 내려온 뒤, 튀어 오른 높이만큼 올라갔다 내려와요. 튀어 오른 높이의 합은 {$h × ${q.text}/1 − ${q.text}} = ${fira((fi(h) * q / (fi(1) - q)).text)} '
          '$h + 2 × ${(fi(h) * q / (fi(1) - q)).text} = ${fyo(v.text)}');
    case 2:
      final q = pick(r, _cvRatios.where((w) => w.sign > 0).toList()), a = rnd(r, 1, 6) * q.d;
      final sum = fi(a) / (fi(1) - q);
      return frQ(r, '첫째항이 ${figo(a)} 합이 ${sum.text}인 등비급수의 공비는?', q, [fi(1) - q, Fr(1, 2), Fr(1, 3), -q, q * fi(2)].where((w) => w != q).toList(),
          '{$a/1 − r} = ${sum.text}에서 1 − r = $a ÷ ${sum.text} = ${(fi(1) - q).text}라서 r = ${fyo(q.text)}');
    default:
      final q = pick(r, const [Fr.c(1, 2), Fr.c(-1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(-1, 3)]), a = rnd(r, 1, 4);
      final v = fi(a * a) / (fi(1) - q * q);
      return frQ(r, '첫째항이 ${figo(a)} 공비가 ${q.text}인 등비수열 {aₙ}에 대하여 ${ser('aₙ²')}의 값은?', v, [fi(a) / (fi(1) - q), fi(a * a) / (fi(1) - q), ...frNear(v)],
          'aₙ²은 첫째항 ${a * a}, 공비 (${q.text})² = ${(q * q).text}인 등비수열이에요. 합은 {${a * a}/1 − ${(q * q).text}} = ${fyo(v.text)}');
  }
}

final ElemTree _h3SeqLim4 = manuscriptTree(
  id: '고3-수열극한-04',
  title: '등비급수',
  codes: _codes4,
  summary: '첫째항 a(≠ 0), 공비 r인 등비급수는 −1 < r < 1일 때만 수렴하고 합은 {a/1 − r}이에요. 순환소수는 공비 {1/10} · {1/100}인 등비급수예요. '
      '도형을 닮음비 k로 한없이 그리면 넓이는 공비 k²인 등비급수로 더해요.',
  stages: [
    stage('고3-수열극한-04', 'check', _check, '개념 이해', 25, 'H3-SL-04-K', tidyGen(_t4Check)),
    stage('고3-수열극한-04', 'compute', _c, '등비급수의 합 · 수렴 조건 · 순환소수', 45, 'H3-SL-04-C', tidyGen(_t4Calc)),
    stage('고3-수열극한-04', 'compute2', _c, '도형 · 공 튀기기 · 거꾸로 공비 · 제곱의 합', 60, 'H3-SL-04-D', tidyGen(_t4Deep)),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h3SeqLimApplied = appliedTree(
  id: '고3-수열극한-응용',
  title: '수열의 극한 응용',
  codes: _codesAll,
  summary: '분수식 · 근호 차 · 등비수열의 극한, 급수와 등비급수의 합을 거꾸로 쓰거나 두 단계로 이어 써요. '
      '「수렴하면 일반항 → 0」, 「가장 큰 밑으로 나누기」, 「{a/1 − r}」 세 가지가 가장 자주 쓰여요.',
  remember: 'lim_{n→∞} {an + b/cn + d} = {a/c} · −1 < r ≤ 1이면 {rⁿ} 수렴 · ∑ aₙ 수렴 → aₙ → 0 · 등비급수 {a/1 − r} (−1 < r < 1)',
  core: '수열의 극한은 가장 빨리 커지는 항으로 나눠 보고, 급수는 부분합으로 바꾸거나 부분분수로 지워요. 등비급수는 공비가 −1과 1 사이인지부터 확인해요',
  typePrefix: 'H3-SLX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: tidyGen((r, i) {
    if (i.isEven) {
      final k = rnd(r, 2, 9);
      final s = Fr(k, k - 1);
      return numQ('${ser('({1/□})ⁿ⁻¹')} = ${s.text}일 때, □ 안에 알맞은 자연수는?', k, '{1/1 − {1/□}} = {□/□ − 1} = {$k/${k - 1}}이라 □ = ${fyo('$k')}');
    }
    final c = rnd(r, 1, 5), v = rnd(r, 1, 6), d = rnd(r, -5, 5), b = rnd(r, -5, 5);
    return numQ('$kLimN {□n${tail(b)}/${poly([c, d], 'n')}} = $v일 때, □ 안에 알맞은 수는?', c * v, '최고차항 계수의 비 {□/$c} = ${fira(v)} □ = ${fyo('${c * v}')}');
  }),
  reverse: tidyGen((r, i) {
    if (i.isEven) {
      final c = rnd(r, 1, 4), v = nz(r, -5, 5), b = rnd(r, -5, 5), d = rnd(r, -4, 4);
      return signedQ(r, '$kLimN {an²${termS(b, 'n')}/${poly([c, 0, d], 'n')}} = ${numText(v)}일 때, 상수 a의 값은?', c * v, '최고차항 계수의 비 {a/$c} = ${fira(numText(v))} a = ${fyo(numText(c * v))}');
    }
    final qd = rnd(r, 3, 7), p = rnd(r, 1, qd - 1);
    final s = Fr(p, qd - p);
    return numQ('${ser('({a/$qd})ⁿ')} = ${s.text}일 때, 자연수 a의 값은? (단, a < $qd이다.)', p,
        '첫째항과 공비가 모두 {a/$qd}라 {{a/$qd}/1 − {a/$qd}} = {a/$qd − a} = ${fira(s.text)} a = ${fyo('$p')}');
  }),
  mix: tidyGen((r, i) {
    final q = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(1, 4)]);
    final a = rnd(r, 1, 6), c = rnd(r, 1, 3);
    final v = q / (fi(1) - q) + Fr(a, c);
    return frQ(r, '${ser(powT(q, 'ⁿ'))} + $kLimN {${a}n + 1/${c}n + 2}의 값은?', v, [fi(1) / (fi(1) - q) + Fr(a, c), q / (fi(1) - q) + fi(a), ...frNear(v)],
        '등비급수는 첫째항 ${q.text}, 공비 ${q.text}라 ${(q / (fi(1) - q)).text}, 극한은 {$a/$c}예요. 더하면 ${fyo(v.text)}');
  }),
  twoStep: tidyGen((r, i) {
    final q = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(1, 4), Fr.c(3, 4)]), a1 = rnd(r, 1, 9) * q.d * q.d;
    final s12 = fi(a1) * (fi(1) + q), s34 = s12 * q * q;
    final v = fi(a1) / (fi(1) - q);
    return frQ(r, '모든 항이 양수인 등비수열 {aₙ}에 대하여 a₁ + a₂ = ${s12.text}, a₃ + a₄ = ${s34.text}일 때, ${ser('aₙ')}의 값은?', v, [s12 / (fi(1) - q), fi(a1), ...frNear(v)],
        '(a₃ + a₄) ÷ (a₁ + a₂) = r² = ${figo((q * q).text)} 모든 항이 양수라 r = ${fyo(q.text)}. a₁(1 + r) = ${fira(s12.text)} a₁ = $a1, 합은 {$a1/1 − ${q.text}} = ${fyo(v.text)}');
  }),
  speed: tidyGen((r, i) {
    if (i.isEven) {
      final a = nz(r, -9, 9), c = rnd(r, 1, 9);
      final v = Fr(a, c);
      return frQ(r, '$kLimN {${poly([a, rnd(r, -5, 5)], 'n')}/${poly([c, rnd(r, -5, 5)], 'n')}}의 값은?', v, frNear(v), '최고차항 계수의 비 {${numText(a)}/$c} = ${fyo(v.text)}');
    }
    final k = rnd(r, 2, 9);
    final v = Fr(1, k - 1);
    return frQ(r, '${ser('({1/$k})ⁿ')}의 값은?', v, [Fr(1, k), Fr(k, k - 1), ...frNear(v)], '첫째항 {1/$k}, 공비 {1/$k}라 {{1/$k}/1 − {1/$k}} = ${fyo(v.text)}');
  }),
);

/// 고3 「미적분Ⅱ」 1단원 「수열의 극한」.
final ElemUnit unitH3SeqLim = ElemUnit(
  id: 'h3-seqlim',
  grade: 12,
  term: 2,
  title: '수열의 극한',
  achievementCodes: _codesAll,
  trees: [_h3SeqLim1, _h3SeqLim2, _h3SeqLim3, _h3SeqLim4],
  applied: _h3SeqLimApplied,
);
