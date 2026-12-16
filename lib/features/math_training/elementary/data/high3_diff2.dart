/// 고3 「미적분Ⅱ」 2단원 「여러 가지 미분법」 (고3 과정 grade 12, 2022 개정 미적분Ⅱ 둘째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h3-diff2.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h3_diff2_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2, 최상위 Lv 5는 뒤에 이어 붙임) → 대단원 평가.
///
/// 소단원
/// - 고3-미분법-01 지수 · 로그함수의 극한과 미분 (e의 정의, {eˣ − 1/x} → 1, {ln(1 + x)/x} → 1, (eˣ)′ · (ln x)′ · (aˣ)′ · (log_{a} x)′)
/// - 고3-미분법-02 삼각함수의 덧셈정리 · 극한 · 미분 (sin(α ± β) · tan(α ± β), {sin x/x} → 1, (sin x)′ · (cos x)′)
/// - 고3-미분법-03 몫 · 합성함수의 미분 ({f/g}′, (f(g(x)))′ = f′(g(x))g′(x), (tan x)′ = sec²x)
/// - 고3-미분법-04 매개변수 · 음함수 · 역함수의 미분과 이계도함수
/// - 고3-미분법-05 도함수의 활용 (접선, 극값 · 최댓값, 변곡점 · 오목 · 볼록, 방정식 · 부등식, 평면 운동의 속력)
///
/// 고2 「미분」(h2-diff: 미분계수 · 도함수 · 접선 · 극값)을 지수 · 로그 · 삼각함수(h2-explog · h2-trig)로 넓히고,
/// 고3 「수열의 극한」(h3-seqlim)에서 만든 극한 감각으로 e를 정의한다.
/// 단계 key 규칙은 고2 · 고3 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_calc_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes1 = ['12미적Ⅱ-02-01', '12미적Ⅱ-02-02'];
const List<String> _codes2 = ['12미적Ⅱ-02-03', '12미적Ⅱ-02-04'];
const List<String> _codes3 = ['12미적Ⅱ-02-05', '12미적Ⅱ-02-06'];
const List<String> _codes4 = ['12미적Ⅱ-02-07', '12미적Ⅱ-02-08', '12미적Ⅱ-02-09'];
const List<String> _codes5 = ['12미적Ⅱ-02-10', '12미적Ⅱ-02-11', '12미적Ⅱ-02-12'];
const List<String> _codesAll = [..._codes1, ..._codes2, ..._codes3, ..._codes4, ..._codes5];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 「함수 f(x) = … 에 대하여 f′(k)의 값은?」 문장.
String dfQ(String fx, String at) => '함수 f(x) = $fx에 대하여 f′($at)의 값은?';

/// 일차식 곱 인수: linE(2, 1) → (2x + 1), linE(3, 0) → 3x, linE(1, 0) → x.
String linE(int a, int b) => b == 0 ? axT(a) : '(${poly([a, b])})';

/// 정수 답(음수면 5지선다).
ElemProblem intQ(Random r, String prompt, int ans, String why) => signedQ(r, prompt, ans, why);

/// k·e 꼴 값 보기(정답 k·e^p).
ElemProblem keQ(Random r, String prompt, int k, int p, String why) => valChoice(
    r, prompt, rvKe(k, p), [for (final d in const [1, -1, 2, -2, 3]) rvKe(k + d, p), rvKe(k, p + 1), if (p > 0) rvKe(k, p - 1), rvInt(k)], why);

/// 피타고라스 세 수(빗변 c, 두 변 a · b).
const List<(int, int, int)> _triples = [(3, 4, 5), (5, 12, 13), (8, 15, 17), (7, 24, 25), (6, 8, 10)];

// ───────────────────────── 01 지수 · 로그함수의 극한과 미분 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('lim_{x→0} (1 + x)^{{1/x}} = e이다.', true, 'e는 이 극한값으로 정의한 수예요. e = 2.718…인 무리수예요.'),
  ('lim_{x→0} {eˣ − 1/x} = 1이다.', true, 'eˣ의 x = 0에서의 미분계수가 1이라는 뜻이에요. e를 그렇게 고른 수라고 봐도 돼요.'),
  ('lim_{x→0} {ln(1 + x)/x} = e이다.', false, '{ln(1 + x)/x} = ln(1 + x)^{{1/x}} → ln e = 1이에요. 극한값은 e가 아니라 1이에요.'),
  ('(eˣ)′ = eˣ이다.', true, '{e^{x + h} − eˣ/h} = eˣ × {eʰ − 1/h} → eˣ × 1이에요. 미분해도 모양이 그대로인 함수예요.'),
  ('(eˣ)′ = xeˣ⁻¹이다.', false, 'xⁿ의 미분 공식은 지수가 상수일 때만 써요. eˣ는 밑이 상수, 지수가 변수라서 (eˣ)′ = eˣ예요.'),
  ('x > 0일 때 (ln x)′ = {1/x}이다.', true, '{ln(x + h) − ln x/h} = {1/x} × {ln(1 + {h/x})/{h/x}} → {1/x}예요.'),
  ('(2ˣ)′ = 2ˣ이다.', false, '2ˣ = e^{xln 2}라서 (2ˣ)′ = 2ˣln 2예요. 밑이 e일 때만 그대로예요.'),
  ('(aˣ)′ = aˣln a이다. (단, a > 0, a ≠ 1이다.)', true, 'aˣ = e^{xln a}로 바꾸면 미분할 때 ln a가 곱해져요.'),
  ('(log_{2} x)′ = {1/xln 2}이다.', true, 'log_{2} x = {ln x/ln 2}라서 {1/ln 2} × {1/x}예요.'),
  ('(ln 3)′ = {1/3}이다.', false, 'ln 3은 상수라서 미분하면 0이에요. {1/x}에 3을 넣는 것과 헷갈리지 않아요.'),
  ('lim_{x→0} {e^{2x} − 1/x} = 2이다.', true, '{e^{2x} − 1/2x} × 2 → 1 × 2 = 2예요.'),
  ('lim_{x→∞} (1 + {1/x})ˣ = 1이다.', false, '1 + {1/x}이 1에 가까워져도 거듭제곱 횟수 x가 한없이 커지므로 1이 아니라 e에 수렴해요.'),
];

ElemProblem _t1Check(Random r, int i) {
  switch (i % 5) {
    case 1:
      final a = rnd(r, 1, 6), b = rnd(r, 1, 6);
      final v = Fr(a, b);
      return frPick(r, '${limXT('0')} {${ePow(axT(a))} − 1/${axT(b)}}의 값은?', v, [Fr(b, a), fi(a), fi(a * b), v + fi(1)],
          '{${ePow(axT(a))} − 1/${axT(b)}} = {${ePow(axT(a))} − 1/${axT(a)}} × {$a/$b}이고 앞의 극한이 1이라 값은 ${fyo(v.text)}');
    case 2:
      final a = rnd(r, 1, 4), b = rnd(r, 1, 4);
      return valChoice(r, '${limXT('0')} (1 + ${axT(a)})^{{$b/x}}의 값은?', rvKe(1, a * b),
          [rvKe(1, a), rvKe(1, b), rvKe(1, a + b), rvInt(1), rvInt(0), rvKe(a * b, 1), rvKe(1, a * b + 1), rvKe(1, a * b + 2), rvKe(1, -a * b), rvKe(2, a * b)],
          '(1 + ${axT(a)})^{{$b/x}} = {(1 + ${axT(a)})^{{1/${axT(a)}}}}^{${a * b}}이고 안쪽은 e로 가요. 그래서 값은 ${fyo(kePow(1, a * b))}');
    case 3:
      final a = rnd(r, 1, 5), b = nz(r, -5, 5);
      final f = '(${poly([a, b])})eˣ';
      return exprChoice(r, '함수 f(x) = $f의 도함수 f′(x)는?', 'f′(x) = (${poly([a, a + b])})eˣ',
          ['f′(x) = ${a == 1 ? '' : a}eˣ', 'f′(x) = (${poly([a, b - a])})eˣ', 'f′(x) = (${poly([a, b])})eˣ', 'f′(x) = ${coefOf(a, 'xeˣ')}', 'f′(x) = (${poly([a, a * b])})eˣ'],
          '곱의 미분이에요. f′(x) = ${coefOf(a, 'eˣ')} + (${poly([a, b])})eˣ = (${poly([a, a + b])})eˣ. eˣ는 미분해도 eˣ라 앞의 일차식만 미분해 더하면 돼요.');
    default:
      return _fact(r, _t1Facts);
  }
}

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = nz(r, -6, 6), b = rnd(r, 1, 6);
      final v = Fr(a, b);
      return frQ(r, '${limXT('0')} {${ePow(axT(a))} − 1/${axT(b)}}의 값은?', v, [Fr(b, a), fi(a), ...frNear(v)],
          '{${ePow(axT(a))} − 1/${axT(a)}} → 1을 쓰려고 분모를 ${fro(axT(a))} 맞춰요. {${ePow(axT(a))} − 1/${axT(b)}} = {${ePow(axT(a))} − 1/${axT(a)}} × {${numText(a)}/$b} → ${fyo(v.text)}');
    case 1:
      final a = rnd(r, 1, 6), b = nz(r, -6, 6);
      final v = Fr(a, b);
      return frQ(r, '${limXT('0')} {ln(1 + ${axT(a)})/${axT(b)}}의 값은?', v, [Fr(b, a), fi(a), ...frNear(v)],
          '{ln(1 + ${axT(a)})/${axT(a)}} → 1이에요. {ln(1 + ${axT(a)})/${axT(b)}} = {ln(1 + ${axT(a)})/${axT(a)}} × {$a/${numText(b)}} → ${fyo(v.text)}');
    case 2:
      final a = nz(r, -3, 3), b = rnd(r, 1, 3);
      final p = a * b;
      return valChoice(r, '${limXT('0')} (1${termS(a, 'x')})^{{$b/x}}의 값은?', rvKe(1, p),
          [rvKe(1, a), rvKe(1, b), rvKe(1, -p), rvKe(1, p + 1), rvKe(1, p - 1), rvKe(1, p + 2), rvKe(1, p - 2), rvInt(1), rvInt(0)],
          't = ${fro(axT(a))} 놓으면 x → 0일 때 t → 0이고 {$b/x} = {${numText(p)}/t}예요. (1 + t)^{{1/t}} → e라서 값은 ${fyo(kePow(1, p))}');
    case 3:
      final a = nz(r, -5, 5), b = rnd(r, -6, 6);
      return intQ(r, dfQ('${linE(a, b)}eˣ', '0'), a + b,
          'f′(x) = ${coefOf(a, 'eˣ')} + (${poly([a, b])})eˣ = (${poly([a, a + b])})eˣ이라 f′(0) = ${fyo(numText(a + b))}');
    default:
      final a = nz(r, -5, 5), b = rnd(r, -6, 6);
      return intQ(r, dfQ('${linE(a, b)}ln x', '1'), a + b,
          'f′(x) = ${coefOf(a, 'ln x')} + (${poly([a, b])}) × {1/x}이에요. x = 1이면 ln 1 = 0이라 f′(1) = ${numText(a)} × 0 + ${par(a + b)} = ${fyo(numText(a + b))}');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = pick(r, const [2, 3, 5, 6, 7, 10]);
      return valChoice(r, dfQ('$aˣ', '0'), rvLn(1, a), [RV('{1/ln $a}', 1 / log(a)), rvInt(1), rvInt(a), rvLn(a, a), rvInt(0)],
          '$aˣ = e^{xln $a}이라 f′(x) = $aˣln ${fyo(a)}. x = 0이면 $a⁰ = 1이라 f′(0) = ${fyo('ln $a')}');
    case 1:
      final a = pick(r, const [2, 3, 4, 5, 6, 7, 10]);
      return valChoice(r, dfQ('log_{$a} x', '1'), RV('{1/ln $a}', 1 / log(a)), [rvLn(1, a), rvInt(1), RV('{1/$a}', 1 / a), rvInt(a), RV('{$a/ln $a}', a / log(a))],
          'log_{$a} x = {ln x/ln $a}라 f′(x) = {1/xln $a}예요. x = 1을 넣으면 f′(1) = ${fyo('{1/ln $a}')}');
    case 2:
      final a = nz(r, -6, 6);
      var b = nz(r, -6, 6);
      if (b == a) b = a + 1 == 0 ? a + 2 : a + 1;
      return intQ(r, '${limXT('0')} {${ePow(axT(a))} − ${ePow(axT(b))}/x}의 값은?', a - b,
          '분자에 1을 빼고 더해요. {${ePow(axT(a))} − 1/x} − {${ePow(axT(b))} − 1/x} → ${numText(a)} − ${par(b)} = ${fyo(numText(a - b))}');
    case 3:
      var c = rnd(r, -2, 4);
      if (c == -3) c = 0;
      return keQ(r, dfQ(c == 0 ? 'x²eˣ' : '(x²${tail(c)})eˣ', '1'), 3 + c, 1,
          'f′(x) = 2xeˣ + (x²${tail(c)})eˣ = (x² + 2x${tail(c)})eˣ예요. x = 1이면 (1 + 2${tail(c)})e = ${fyo(kePow(3 + c, 1))}');
    default:
      final a = nz(r, -6, 6);
      final v = Fr(-1, a);
      return frQ(r, '곡선 y = ${ePow(axT(a))} 위의 점 (0, 1)에서의 접선의 x절편은?', v, [Fr(1, a), fi(a), fi(-a), ...frNear(v)],
          'y′ = ${fira(coefOf(a, ePow(axT(a))))} x = 0에서 기울기는 ${fyo(numText(a))}. 접선 y = ${axT(a)} + 1에서 y = 0이면 x = ${fyo(v.text)}');
  }
}

final ElemTree _h3Diff1 = manuscriptTree(
  id: '고3-미분법-01',
  title: '지수 · 로그함수의 극한과 미분',
  codes: _codes1,
  summary: 'e는 lim_{x→0} (1 + x)^{{1/x}}로 정의한 수예요. {eˣ − 1/x} → 1, {ln(1 + x)/x} → 1을 써서 (eˣ)′ = eˣ, (ln x)′ = {1/x}를 얻어요. '
      '밑이 a이면 (aˣ)′ = aˣln a, (log_{a} x)′ = {1/xln a}예요.',
  stages: [
    stage('고3-미분법-01', 'check', _check, '개념 이해', 25, 'H3-DF-01-K', tidyGen(_t1Check)),
    stage('고3-미분법-01', 'compute', _c, 'e의 정의 · 지수 · 로그의 극한 · 곱의 미분', 45, 'H3-DF-01-C', tidyGen(_t1Calc)),
    stage('고3-미분법-01', 'compute2', _c, 'aˣ · log_{a} x의 미분 · 극한 변형 · 접선', 60, 'H3-DF-01-D', tidyGen(_t1Deep)),
  ],
);

// ───────────────────────── 02 삼각함수의 덧셈정리 · 극한 · 미분 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('sin(α + β) = sin α cos β + cos α sin β이다.', true, '덧셈정리예요. 단위원 위의 두 점 사이 거리를 두 가지로 구해 cos(α − β)를 먼저 얻고, 거기서 나머지를 끌어내요.'),
  ('sin(α + β) = sin α + sin β이다.', false, 'α = β = {π/2}이면 왼쪽은 sin π = 0, 오른쪽은 2예요. 삼각함수는 일차식처럼 나눠지지 않아요.'),
  ('cos(α + β) = cos α cos β − sin α sin β이다.', true, 'cos의 덧셈정리는 부호가 바뀌어요. 더하면 −, 빼면 +예요.'),
  ('tan(α + β) = {tan α + tan β/1 − tan α tan β}이다.', true, 'sin(α + β)를 cos(α + β)로 나누고 분자 · 분모를 cos α cos β로 나눠요.'),
  ('lim_{x→0} {sin x/x} = 1이다. (단, x의 단위는 라디안이다.)', true, '부채꼴 넓이로 sin x < x < tan x를 얻고 조이기로 1을 얻어요.'),
  ('lim_{x→0} {sin 3x/x} = 1이다.', false, '{sin 3x/3x} × 3 → 3이에요. 각과 분모를 같은 것으로 맞춰야 1이 돼요.'),
  ('(sin x)′ = cos x이다.', true, '덧셈정리로 sin(x + h)를 펼치고 {sin h/h} → 1, {1 − cos h/h} → 0을 써요.'),
  ('(cos x)′ = sin x이다.', false, '(cos x)′ = −sin x예요. 부호를 놓치기 쉬워요.'),
  ('lim_{x→0} {1 − cos x/x²} = {1/2}이다.', true, '분자 · 분모에 1 + cos x를 곱하면 {sin²x/x²(1 + cos x)} → {1/2}이에요.'),
  ('lim_{x→0} {tan x/x} = 1이다.', true, '{tan x/x} = {sin x/x} × {1/cos x} → 1 × 1이에요.'),
  ('x를 육십분법(도)으로 쓰더라도 lim_{x→0} {sin x/x} = 1이다.', false, '1이 되는 것은 라디안일 때뿐이에요. 미적분에서 각을 라디안으로 쓰는 까닭이에요.'),
  ('cos(α − β) = cos α cos β − sin α sin β이다.', false, '빼는 꼴은 cos(α − β) = cos α cos β + sin α sin β예요. cos은 부호가 거꾸로예요.'),
  ('(tan x)′ = −sec²x이다.', false, '(tan x)′ = {1/cos²x} = sec²x예요. 앞에 −가 붙지 않아요.'),
  ('lim_{x→0} {1 − cos x/x} = 1이다.', false, '{1 − cos x/x} = {sin²x/x(1 + cos x)} = {sin x/x} × {sin x/1 + cos x} → 1 × 0 = 0이에요.'),
];

/// 덧셈정리용 예각 하나: (sin, cos)를 피타고라스 세 수에서 고른다.
(Fr, Fr) _acute(Random r) {
  final (a, b, c) = pick(r, _triples.sublist(0, 4));
  return r.nextBool() ? (Fr(a, c), Fr(b, c)) : (Fr(b, c), Fr(a, c));
}

ElemProblem _t2Check(Random r, int i) {
  switch (i % 5) {
    case 1:
      final (sa, ca) = _acute(r);
      final (sb, cb) = _acute(r);
      final v = sa * cb + ca * sb;
      return frPick(r, '0 < α < {π/2}, 0 < β < {π/2}이고 sin α = ${sa.text}, sin β = ${sb.text}일 때, sin(α + β)의 값은?', v,
          [sa * cb - ca * sb, sa + sb, sa * sb, ca * cb - sa * sb],
          'cos α = ${ca.text}, cos β = ${fyo(cb.text)}(예각이라 양수). sin(α + β) = sin α cos β + cos α sin β = ${(sa * cb).text} + ${(ca * sb).text} = ${fyo(v.text)}');
    case 2:
      final a = rnd(r, 1, 7), b = rnd(r, 1, 7);
      final v = Fr(a, b);
      return frPick(r, '${limXT('0')} {sin ${axT(a)}/${axT(b)}}의 값은?', v, [Fr(b, a), fi(1), fi(a), fi(a * b)],
          '{sin ${axT(a)}/${axT(a)}} → 1이 되도록 맞춰요. {sin ${axT(a)}/${axT(b)}} = {sin ${axT(a)}/${axT(a)}} × {$a/$b} → ${fyo(v.text)}');
    case 3:
      final a = rnd(r, 1, 5), b = rnd(r, 2, 5);
      return exprChoice(r, '함수 f(x) = ${coefOf(a, 'sin x')}${termS(b, 'cos x')}의 도함수 f′(x)는?', 'f′(x) = ${coefOf(a, 'cos x')}${termS(-b, 'sin x')}',
          ['f′(x) = ${coefOf(a, 'cos x')}${termS(b, 'sin x')}', 'f′(x) = ${coefOf(-a, 'cos x')}${termS(b, 'sin x')}', 'f′(x) = ${coefOf(-a, 'cos x')}${termS(-b, 'sin x')}', 'f′(x) = ${coefOf(a, 'sin x')}${termS(-b, 'cos x')}'],
          '(sin x)′ = cos x, (cos x)′ = −sin x라서 f′(x) = ${coefOf(a, 'cos x')}${fyo(termS(-b, 'sin x'))}.');
    default:
      return _fact(r, _t2Facts);
  }
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final (sa, ca) = _acute(r);
      final (sb, cb) = _acute(r);
      if (r.nextBool()) {
        final v = ca * cb + sa * sb;
        return frQ(r, '0 < α < {π/2}, 0 < β < {π/2}이고 cos α = ${ca.text}, cos β = ${cb.text}일 때, cos(α − β)의 값은?', v, [ca * cb - sa * sb, ca - cb, ...frNear(v)],
            'sin α = ${sa.text}, sin β = ${fyo(sb.text)}. cos(α − β) = cos α cos β + sin α sin β = ${(ca * cb).text} + ${(sa * sb).text} = ${fyo(v.text)}');
      }
      final v = sa * cb - ca * sb;
      return frQ(r, '0 < α < {π/2}, 0 < β < {π/2}이고 sin α = ${sa.text}, sin β = ${sb.text}일 때, sin(α − β)의 값은?', v, [sa * cb + ca * sb, sa - sb, ...frNear(v)],
          'cos α = ${ca.text}, cos β = ${fyo(cb.text)}. sin(α − β) = sin α cos β − cos α sin β = ${(sa * cb).text} − ${(ca * sb).text} = ${fyo(v.text)}');
    case 1:
      final p = Fr(nz(r, -4, 4), rnd(r, 1, 3)), q0 = Fr(nz(r, -4, 4), rnd(r, 1, 3));
      final q = (fi(1) - p * q0).isZero ? q0 + fi(1) : q0;
      if ((fi(1) - p * q).isZero) return _t2Calc(r, i);
      final v = (p + q) / (fi(1) - p * q);
      return frQ(r, 'tan α = ${p.text}, tan β = ${q.text}일 때, tan(α + β)의 값은?', v, [p + q, if (!(fi(1) + p * q).isZero) (p + q) / (fi(1) + p * q), ...frNear(v)],
          'tan(α + β) = {tan α + tan β/1 − tan α tan β} = ${par0(p + q)} ÷ ${par0(fi(1) - p * q)} = ${fyo(v.text)}');
    case 2:
      final a = nz(r, -7, 7), b = rnd(r, 1, 7);
      final v = Fr(a, b);
      final sa = a < 0 ? 'sin(${axT(a)})' : 'sin ${axT(a)}';
      return frQ(r, '${limXT('0')} {$sa/${axT(b)}}의 값은?', v, [Fr(b, a), fi(1), ...frNear(v)],
          '{$sa/${axT(a)}} → 1을 써요. 분모를 ${fro(axT(a))} 맞추면 {${numText(a)}/$b}이 곱해져 값은 ${fyo(v.text)}');
    case 3:
      final a = rnd(r, 1, 6);
      final v = Fr(a * a, 2);
      return frQ(r, '${limXT('0')} {1 − cos ${axT(a)}/x²}의 값은?', v, [Fr(a, 2), fi(a * a), Fr(1, 2), ...frNear(v)],
          '분자 · 분모에 1 + cos ${feul(axT(a))} 곱하면 {sin²${axT(a)}/x²(1 + cos ${axT(a)})} = ({sin ${axT(a)}/x})² × {1/1 + cos ${axT(a)}} → ${a * a} × {1/2} = ${fyo(v.text)}');
    default:
      final a = nz(r, -5, 5), b = nz(r, -5, 5), c = rnd(r, -5, 5);
      return intQ(r, dfQ('${coefOf(a, 'sin x')}${termS(b, 'cos x')}${termS(c, 'x')}', '{π/2}'), c - b,
          'f′(x) = ${coefOf(a, 'cos x')}${termS(-b, 'sin x')}${fyo(tail(c))}. cos {π/2} = 0, sin {π/2} = 1이라 f′({π/2}) = ${numText(-b)}${tail(c)} = ${fyo(numText(c - b))}');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 6), b = rnd(r, 1, 6);
      final v = Fr(a, b);
      return frQ(r, '${limXT('0')} {tan ${axT(a)}/sin ${axT(b)}}의 값은?', v, [Fr(b, a), fi(1), ...frNear(v)],
          '분자 · 분모를 x로 나누면 {tan ${axT(a)}/x} → $a, {sin ${axT(b)}/x} → ${fira('$b')} 값은 ${fyo(v.text)}');
    case 1:
      final a = nz(r, -6, 6), b = rnd(r, 1, 6);
      final v = Fr(a, b);
      return frQ(r, '${limXT('0')} {${ePow(axT(a))} − 1/sin ${axT(b)}}의 값은?', v, [Fr(b, a), fi(a), ...frNear(v)],
          '분자 · 분모를 x로 나눠요. {${ePow(axT(a))} − 1/x} → ${numText(a)}, {sin ${axT(b)}/x} → ${fira('$b')} 값은 ${fyo(v.text)}');
    case 2:
      final p = Fr(rnd(r, 1, 4), rnd(r, 1, 3)), s = Fr(rnd(r, 2, 6), 1);
      if ((fi(1) + s * p).isZero || s == p) return _t2Deep(r, i + 5);
      final v = (s - p) / (fi(1) + s * p);
      return frQ(r, 'tan α = ${p.text}, tan(α + β) = ${s.text}일 때, tan β의 값은?', v, [s - p, if (!(fi(1) - s * p).isZero) (s + p) / (fi(1) - s * p), ...frNear(v)],
          'β = (α + β) − α로 봐요. tan β = {tan(α + β) − tan α/1 + tan(α + β)tan α} = ${(s - p).text} ÷ ${(fi(1) + s * p).text} = ${fyo(v.text)}');
    case 3:
      final (a, b, c) = pick(r, _triples);
      return numQ('함수 f(x) = ${coefOf(a, 'sin x')} + ${coefOf(b, 'cos x')}의 최댓값은?', c,
          '삼각함수의 합성으로 f(x) = √{$a² + $b²}sin(x + θ) 꼴이에요. sin은 최대 1이라 최댓값은 √{${a * a + b * b}} = ${fyo('$c')}');
    default:
      final m1 = nz(r, -4, 4);
      var m2 = nz(r, -4, 4);
      if (m2 == m1 || 1 + m1 * m2 == 0) m2 = m1 + 1 == 0 ? 2 : m1 + 1;
      if (1 + m1 * m2 == 0) return _t2Deep(r, i + 5);
      final v = Fr((m1 - m2).abs(), (1 + m1 * m2).abs());
      return frQ(r, '두 직선 y = ${axT(m1)}, y = ${fga(axT(m2))} 이루는 예각의 크기를 θ라 할 때, tan θ의 값은?', v, [Fr(m1 - m2, 1 + m1 * m2), Fr(m1 + m2, 1), ...frNear(v)],
          '두 직선이 x축과 이루는 각을 α, β라 하면 tan α = ${numText(m1)}, tan β = ${fyo(numText(m2))}. tan(α − β)의 절댓값이 예각의 tan이라 '
          '|${numText(m1 - m2)} ÷ ${par(1 + m1 * m2)}| = ${fyo(v.text)}');
  }
}

final ElemTree _h3Diff2 = manuscriptTree(
  id: '고3-미분법-02',
  title: '삼각함수의 덧셈정리 · 극한 · 미분',
  codes: _codes2,
  summary: 'sin(α ± β) = sin α cos β ± cos α sin β, cos(α ± β) = cos α cos β ∓ sin α sin β예요. 라디안에서 lim_{x→0} {sin x/x} = 1이고, '
      '이것으로 (sin x)′ = cos x, (cos x)′ = −sin x를 얻어요.',
  stages: [
    stage('고3-미분법-02', 'check', _check, '개념 이해', 25, 'H3-DF-02-K', tidyGen(_t2Check)),
    stage('고3-미분법-02', 'compute', _c, '덧셈정리 · {sin x/x} 극한 · 삼각함수의 미분', 45, 'H3-DF-02-C', tidyGen(_t2Calc)),
    stage('고3-미분법-02', 'compute2', _c, 'tan 극한 · 거꾸로 덧셈정리 · 합성 · 두 직선의 각', 60, 'H3-DF-02-D', tidyGen(_t2Deep)),
  ],
);

// ───────────────────────── 03 몫 · 합성함수의 미분 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('({f(x)/g(x)})′ = {f′(x)g(x) − f(x)g′(x)/{g(x)}²}이다. (단, g(x) ≠ 0이다.)', true, '{f/g} = f × {1/g}로 보고 곱의 미분과 ({1/g})′ = −{g′/g²}를 합쳐요.'),
  ('({f(x)/g(x)})′ = {f′(x)/g′(x)}이다.', false, '몫의 미분은 도함수끼리 나누는 것이 아니에요. f(x) = x², g(x) = x이면 {f/g} = x라서 도함수는 1이지만 {2x/1} = 2x예요.'),
  ('y = f(g(x))이면 y′ = f′(g(x))g′(x)이다.', true, '합성함수의 미분(연쇄법칙)이에요. 바깥 함수를 미분하고 안쪽 함수의 도함수를 곱해요.'),
  ('y = sin 2x이면 y′ = cos 2x이다.', false, '안쪽 2x의 도함수 2를 곱해야 해요. y′ = 2cos 2x예요.'),
  ('(tan x)′ = sec²x이다.', true, 'tan x = {sin x/cos x}를 몫의 미분으로 미분하면 {cos²x + sin²x/cos²x} = {1/cos²x}예요.'),
  ('({1/x})′ = −{1/x²}이다.', true, '몫의 미분 또는 x⁻¹의 미분 −x⁻²로 얻어요.'),
  ('(e^{2x})′ = e^{2x}이다.', false, '합성함수라서 안쪽 2x의 도함수 2가 곱해져 2e^{2x}예요.'),
  ('(ln|x|)′ = {1/x}이다. (단, x ≠ 0이다.)', true, 'x < 0이면 ln(−x)를 미분해 {−1/−x} = {1/x}이에요. 그래서 부호와 상관없이 {1/x}예요.'),
  ('(xⁿ)′ = nxⁿ⁻¹은 n이 정수일 때도 성립한다.', true, 'n이 음의 정수이면 xⁿ = {1/x^{−n}}을 몫의 미분으로 확인할 수 있어요.'),
  ('(√{x})′ = {1/2√{x}}이다. (단, x > 0이다.)', true, '√{x} = x^{{1/2}}로 보면 {1/2}x^{−{1/2}}예요.'),
  ('y = (2x + 1)³이면 y′ = 3(2x + 1)²이다.', false, '안쪽 2x + 1의 도함수 2를 곱해야 해요. y′ = 6(2x + 1)²예요.'),
  ('(cos² x)′ = −sin² x이다.', false, 'cos² x = (cos x)²라서 2cos x × (−sin x) = −2sin x cos x예요.'),
  ('(ln 2x)′ = {1/2x}이다.', false, 'ln 2x = ln 2 + ln x라서 도함수는 {1/x}예요. 합성함수로 보아도 {2/2x} = {1/x}예요.'),
];

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 1:
      final a = rnd(r, 2, 6), b = rnd(r, -5, 5);
      return exprChoice(r, '함수 f(x) = sin(${poly([a, b])})의 도함수 f′(x)는?', 'f′(x) = ${a}cos(${poly([a, b])})',
          ['f′(x) = cos(${poly([a, b])})', 'f′(x) = −${a}cos(${poly([a, b])})', 'f′(x) = ${a}sin(${poly([a, b])})', 'f′(x) = −cos(${poly([a, b])})', 'f′(x) = ${a}xcos(${poly([a, b])})'],
          '바깥 sin을 미분하면 cos(${poly([a, b])}), 안쪽 ${poly([a, b])}의 도함수는 ${fyo('$a')}. 둘을 곱해 ${a}cos(${poly([a, b])})예요.');
    case 2:
      final a = rnd(r, 1, 5), b = nz(r, -5, 5), c = nz(r, -5, 5);
      if (c == 0) return _t3Check(r, i + 5);
      final v = Fr(a * c - b, c * c);
      return frPick(r, dfQ('{${poly([a, b])}/${poly([1, c])}}', '0'), v, [Fr(a, 1), Fr(a * c + b, c * c), Fr(b - a * c, c * c), Fr(a, c)],
          '몫의 미분으로 f′(x) = {$a(${poly([1, c])}) − (${poly([a, b])})/(${poly([1, c])})²}예요. x = 0이면 {${numText(a * c)} − ${par(b)}/${c * c}} = ${fyo(v.text)}');
    case 3:
      final a = rnd(r, 2, 5);
      final t = r.nextBool();
      return h1Ox('함수 f(x) = e^{${axT(a)}}에 대하여 f′(0) = ${t ? a : 1}이다.', t,
          'f′(x) = ${a}e^{${axT(a)}}이므로 f′(0) = $a × 1 = ${fyo('$a')}.${t ? '' : ' 안쪽의 도함수 ${feul(a)} 곱하는 것을 빠뜨리면 1이 나와요.'}');
    default:
      return _fact(r, _t3Facts);
  }
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = nz(r, -5, 5), b = rnd(r, -5, 5), c = nz(r, -5, 5);
      final v = Fr(a * c - b, c * c);
      return frQ(r, dfQ('{${poly([a, b])}/${poly([1, c])}}', '0'), v, [Fr(a * c + b, c * c), Fr(a, c), ...frNear(v)],
          'f′(x) = {${coefOf(a, '(${poly([1, c])})')} − (${poly([a, b])}) × 1/(${poly([1, c])})²}에 x = 0을 넣으면 {${numText(a * c)} − ${par(b)}/${c * c}} = ${fyo(v.text)}');
    case 1:
      final a = nz(r, -3, 3), n = rnd(r, 2, 4);
      final v = n * pow(1 + a, n - 1).toInt() * 2;
      return intQ(r, dfQ('(x²${tail(a)})${sup(n)}', '1'), v,
          '바깥은 □${sup(n)}, 안쪽은 x²${fyo(tail(a))}. f′(x) = $n(x²${tail(a)})${sup(n - 1)} × 2x라서 f′(1) = $n × ${par(1 + a)}${sup(n - 1)} × 2 = ${fyo(numText(v))}');
    case 2:
      if (r.nextBool()) {
        final a = nz(r, -6, 6);
        return intQ(r, dfQ(ePow('x²${termS(a, 'x')}'), '0'), a,
            'f′(x) = (2x${tail(a)})${fyo(ePow('x²${termS(a, 'x')}'))}. x = 0이면 지수가 0이라 e⁰ = 1, f′(0) = ${fyo(numText(a))}');
      }
      final a = rnd(r, 1, 8);
      final v = Fr(2, 1 + a);
      return frQ(r, dfQ('ln(x² + $a)', '1'), v, [Fr(1, 1 + a), Fr(2, a), ...frNear(v)],
          'f′(x) = {2x/x² + $a}예요. x = 1이면 {2/${1 + a}} = ${fyo(v.text)}');
    case 3:
      final g1 = rnd(r, -4, 4), gp = nz(r, -5, 5), fp = nz(r, -5, 5);
      return intQ(r, '미분가능한 두 함수 f(x), g(x)에 대하여 g(1) = ${numText(g1)}, g′(1) = ${numText(gp)}, f′(${numText(g1)}) = ${numText(fp)}일 때, 함수 h(x) = f(g(x))의 h′(1)의 값은?', fp * gp,
          'h′(x) = f′(g(x))g′(x)라서 h′(1) = f′(g(1))g′(1) = f′(${numText(g1)}) × ${par(gp)} = ${numText(fp)} × ${par(gp)} = ${fyo(numText(fp * gp))}');
    default:
      final a = nz(r, -5, 5), b = rnd(r, -6, 6);
      if (r.nextBool()) {
        return intQ(r, dfQ('${coefOf(a, 'tan x')}${termS(b, 'x')}', '{π/4}'), 2 * a + b,
            '(tan x)′ = sec²x = {1/cos²x}이고 cos {π/4} = {√{2}/2}라 sec²{π/4} = 2예요. f′({π/4}) = ${numText(a)} × 2${tail(b)} = ${fyo(numText(2 * a + b))}');
      }
      return intQ(r, dfQ('${coefOf(a, 'tan x')}${termS(b, 'x')}', '{π/3}'), 4 * a + b,
          '(tan x)′ = {1/cos²x}이고 cos {π/3} = {1/2}라 {1/cos²{π/3}} = 4예요. f′({π/3}) = ${numText(a)} × 4${tail(b)} = ${fyo(numText(4 * a + b))}');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = nz(r, -5, 5);
      final v = Fr(a - 1, a * a);
      return frQ(r, dfQ('{eˣ/${poly([1, a])}}', '0'), v, [Fr(a + 1, a * a), Fr(1, a), ...frNear(v)],
          'f′(x) = {eˣ(${poly([1, a])}) − eˣ/(${poly([1, a])})²}예요. x = 0이면 {${numText(a)} − 1/${a * a}} = ${fyo(v.text)}');
    case 1:
      final a = nz(r, -5, 5), b = rnd(r, -5, 5);
      return intQ(r, dfQ('{${coefOf(a, 'ln x')}${tail(b)}/x}', '1'), a - b,
          '몫의 미분으로 f′(x) = {${numText(a)} − (${coefOf(a, 'ln x')}${tail(b)})/x²}이에요(분자의 앞 항은 {${numText(a)}/x} × x). x = 1이면 ln 1 = 0이라 ${numText(a)} − ${par(b)} = ${fyo(numText(a - b))}');
    case 2:
      final k = rnd(r, 1, 3), c = rnd(r, -3, 3), fp = nz(r, -5, 5);
      final at = k * k + c;
      return intQ(r, '미분가능한 함수 f(x)에 대하여 f′(${numText(at)}) = ${numText(fp)}일 때, 함수 g(x) = f(x²${tail(c)})의 g′($k)의 값은?', 2 * k * fp,
          'g′(x) = f′(x²${tail(c)}) × 2x예요. x = $k이면 f′(${numText(at)}) × ${2 * k} = ${numText(fp)} × ${2 * k} = ${fyo(numText(2 * k * fp))}');
    case 3:
      final (a, b, c) = pick(r, _triples);
      final v = Fr(a, c);
      return frQ(r, dfQ('√{x² + ${b * b}}', '$a'), v, [Fr(b, c), Fr(a, b), Fr(1, 2 * c), ...frNear(v)],
          'f′(x) = {2x/2√{x² + ${b * b}}} = {x/√{x² + ${b * b}}}예요. x = $a이면 √{${a * a} + ${b * b}} = ${fira(c)} ${fyo(v.text)}');
    default:
      final a = nz(r, -4, 4), b = rnd(r, -4, 4), p = nz(r, -5, 5);
      return intQ(r, '미분가능한 함수 f(x)에 대하여 f′(${numText(a + b)}) = ${numText(p)}일 때, 함수 g(x) = f(${poly([a, b])})의 g′(1)의 값은?', a * p,
          'g′(x) = ${coefOf(a, 'f′(${poly([a, b])})')}예요. x = 1이면 ${coefOf(a, 'f′(${numText(a + b)})')} = ${numText(a)} × ${par(p)} = ${fyo(numText(a * p))}');
  }
}

final ElemTree _h3Diff3 = manuscriptTree(
  id: '고3-미분법-03',
  title: '몫 · 합성함수의 미분',
  codes: _codes3,
  summary: '몫의 미분 ({f/g})′ = {f′g − fg′/g²}, 합성함수의 미분 (f(g(x)))′ = f′(g(x))g′(x)예요. '
      '(tan x)′ = sec²x, (ln|x|)′ = {1/x}, (e^{g(x)})′ = g′(x)e^{g(x)}도 여기서 나와요.',
  stages: [
    stage('고3-미분법-03', 'check', _check, '개념 이해', 25, 'H3-DF-03-K', tidyGen(_t3Check)),
    stage('고3-미분법-03', 'compute', _c, '몫의 미분 · 연쇄법칙 · tan의 미분', 45, 'H3-DF-03-C', tidyGen(_t3Calc)),
    stage('고3-미분법-03', 'compute2', _c, 'eˣ · ln의 몫 · 합성 표 · 근호 미분', 60, 'H3-DF-03-D', tidyGen(_t3Deep)),
  ],
);

// ───────────────────────── 04 매개변수 · 음함수 · 역함수의 미분과 이계도함수 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('x = f(t), y = g(t)이고 f′(t) ≠ 0이면 {dy/dx} = {g′(t)/f′(t)}이다.', true, '{dy/dt}를 {dx/dt}로 나눈 것이에요. 연쇄법칙 {dy/dt} = {dy/dx} × {dx/dt}에서 나와요.'),
  ('x = f(t), y = g(t)이면 {dy/dx} = {f′(t)/g′(t)}이다.', false, '분자 · 분모가 바뀌었어요. y의 변화를 x의 변화로 나누니 {g′(t)/f′(t)}예요.'),
  ('원 x² + y² = 25 위의 점 (3, 4)에서의 접선의 기울기는 −{3/4}이다.', true, '양변을 x로 미분하면 2x + 2y{dy/dx} = 0, {dy/dx} = −{x/y} = −{3/4}이에요.'),
  ('음함수의 미분에서 y²을 x로 미분하면 2y이다.', false, 'y는 x의 함수라서 연쇄법칙으로 2y{dy/dx}예요.'),
  ('미분가능한 함수 f(x)의 역함수 g(x)에 대하여 g′(f(a)) = {1/f′(a)}이다. (단, f′(a) ≠ 0이다.)', true, 'f(g(x)) = x를 미분하면 f′(g(x))g′(x) = 1이에요. x = f(a)를 넣으면 돼요.'),
  ('함수 f(x)의 역함수 g(x)에 대하여 g′(a) = {1/f′(a)}이다.', false, 'g′(a) = {1/f′(g(a))}예요. f′에 넣는 값은 a가 아니라 g(a)예요.'),
  ('f(x) = eˣ이면 f″(x) = eˣ이다.', true, '두 번 미분해도 eˣ예요.'),
  ('f(x) = sin x이면 f″(x) = sin x이다.', false, 'f′(x) = cos x, f″(x) = −sin x예요.'),
  ('이계도함수 f″(x)는 도함수 f′(x)의 도함수이다.', true, '기울기 f′(x)가 변하는 빠르기예요. 그래프가 휘는 방향과 이어져요.'),
  ('{dy/dx}는 dy를 dx로 나눈 분수이므로 x = f(t)에서 {dx/dy} = {1/{dy/dx}}가 항상 성립한다.', false, '{dy/dx} ≠ 0일 때만 성립해요. {dy/dx} = 0인 곳에서는 역수가 정의되지 않아요.'),
];

ElemProblem _t4Check(Random r, int i) {
  switch (i % 5) {
    case 1:
      final a = rnd(r, -3, 3), k = rnd(r, 1, 3);
      if (2 * k + a == 0) return _t4Check(r, i + 5);
      final v = Fr(3 * k * k, 2 * k + a);
      return frPick(r, '매개변수 t로 나타낸 곡선 x = t²${termS(a, 't')}, y = t³에서 t = $k일 때 {dy/dx}의 값은?', v, [Fr(2 * k + a, 3 * k * k), fi(3 * k * k), Fr(k * k * k, k * k + a * k == 0 ? 1 : k * k + a * k), fi(2 * k + a)],
          '{dx/dt} = 2t${tail(a)}, {dy/dt} = 3t²이라 {dy/dx} = {3t²/2t${tail(a)}}예요. t = $k이면 {${3 * k * k}/${numText(2 * k + a)}} = ${fyo(v.text)}');
    case 2:
      final (a, b, c) = pick(r, _triples);
      final v = Fr(-a, b);
      return frPick(r, '곡선 x² + y² = ${c * c} 위의 점 ($a, $b)에서의 접선의 기울기는?', v, [Fr(a, b), Fr(b, a), Fr(-b, a), Fr(-a, c)],
          '양변을 x로 미분하면 2x + 2y{dy/dx} = 0이라 {dy/dx} = −{x/y}예요. 점 ($a, $b)에서 ${fyo(v.text)}');
    case 3:
      final a = rnd(r, 2, 5), t = r.nextBool();
      return h1Ox('함수 f(x) = x³ + ${axT(a)}의 역함수를 g(x)라 할 때, g′(0) = ${t ? '{1/$a}' : '$a'}이다.', t,
          'f(0) = 0이라 g(0) = 0이에요. g′(0) = {1/f′(g(0))} = {1/f′(0)} = {1/$a}이에요.${t ? '' : ' 역함수의 미분계수는 f′의 역수예요.'}');
    default:
      return _fact(r, _t4Facts);
  }
}

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, -4, 4), b = rnd(r, -4, 4), k = rnd(r, -2, 3);
      if (2 * k + a == 0) return _t4Calc(r, i + 5);
      final v = Fr(3 * k * k + b, 2 * k + a);
      return frQ(r, '매개변수 t로 나타낸 곡선 x = t²${termS(a, 't')}, y = t³${termS(b, 't')}에서 t = ${numText(k)}일 때 {dy/dx}의 값은?', v, [Fr(2 * k + a, 3 * k * k + b == 0 ? 1 : 3 * k * k + b), ...frNear(v)],
          '{dy/dx} = {3t²${tail(b)}/2t${tail(a)}}예요. t = ${numText(k)}이면 {${numText(3 * k * k + b)}/${numText(2 * k + a)}} = ${fyo(v.text)}');
    case 1:
      final (a0, b0, c) = pick(r, _triples);
      final sa = r.nextBool() ? 1 : -1, sb = r.nextBool() ? 1 : -1;
      final a = sa * a0, b = sb * b0;
      final v = Fr(-a, b);
      return frQ(r, '곡선 x² + y² = ${c * c} 위의 점 (${numText(a)}, ${numText(b)})에서의 접선의 기울기는?', v, [Fr(a, b), Fr(b, a), ...frNear(v)],
          '2x + 2y{dy/dx} = 0에서 {dy/dx} = −{x/y}예요. 점 ${feul('(${numText(a)}, ${numText(b)})')} 넣으면 ${fyo(v.text)}');
    case 2:
      final p = nz(r, -3, 3), q = nz(r, -3, 3), a = nz(r, -3, 3);
      if (a * p + 2 * q == 0) return _t4Calc(r, i + 5);
      final c = p * p + a * p * q + q * q;
      final v = Fr(-(2 * p + a * q), a * p + 2 * q);
      return frQ(r, '곡선 x²${termS(a, 'xy')} + y² = ${numText(c)} 위의 점 (${numText(p)}, ${numText(q)})에서의 접선의 기울기는?', v, [Fr(2 * p + a * q, a * p + 2 * q), Fr(-p, q), ...frNear(v)],
          '양변을 x로 미분하면 2x${termS(a, 'y')}${termS(a, 'x')}{dy/dx} + 2y{dy/dx} = 0이에요. {dy/dx} = −{2x${termS(a, 'y')}/${axT(a)} + 2y}에 점을 넣으면 '
          '분자 ${numText(2 * p + a * q)}, 분모 ${fira(numText(a * p + 2 * q))} 기울기는 ${fyo(v.text)}');
    case 3:
      final a = rnd(r, 1, 5), b = rnd(r, -5, 5), k = rnd(r, -2, 2);
      final fk = k * k * k + a * k + b;
      final v = Fr(1, 3 * k * k + a);
      return frQ(r, '함수 f(x) = x³ + ${axT(a)}${tail(b)}의 역함수를 g(x)라 할 때, g′(${numText(fk)})의 값은?', v, [fi(3 * k * k + a), Fr(1, a), ...frNear(v)],
          'f(${numText(k)}) = ${fira(numText(fk))} g(${numText(fk)}) = ${fyo(numText(k))}. f′(x) = 3x² + ${fira(a)} g′(${numText(fk)}) = {1/f′(${numText(k)})} = {1/${3 * k * k + a}} = ${fyo(v.text)}');
    default:
      if (r.nextBool()) {
        final a = rnd(r, -5, 5);
        return intQ(r, '함수 f(x) = ${xeT(a)}에 대하여 f″(0)의 값은?', a + 2,
            'f′(x) = ${xeT(a + 1)}, f″(x) = ${xeT(a + 2)}예요. 미분할 때마다 상수항이 1씩 늘어요. f″(0) = ${fyo(numText(a + 2))}');
      }
      final a = nz(r, -4, 4);
      return intQ(r, '함수 f(x) = ${coefOf(a, 'x²')} + ln x에 대하여 f″(1)의 값은?', 2 * a - 1,
          'f′(x) = ${coefOf(2 * a, 'x')} + {1/x}, f″(x) = ${numText(2 * a)} − {1/x²}라서 f″(1) = ${numText(2 * a)} − 1 = ${fyo(numText(2 * a - 1))}');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 6), b = rnd(r, 1, 6);
      final v = Fr(-b, a);
      return frQ(r, '매개변수 t로 나타낸 곡선 x = ${coefOf(a, 'cos t')}, y = ${coefOf(b, 'sin t')}에서 t = {π/4}일 때 {dy/dx}의 값은?', v, [Fr(b, a), Fr(-a, b), ...frNear(v)],
          '{dx/dt} = ${coefOf(-a, 'sin t')}, {dy/dt} = ${fira(coefOf(b, 'cos t'))} {dy/dx} = −{${coefOf(b, 'cos t')}/${coefOf(a, 'sin t')}}예요. t = {π/4}이면 sin t = cos t라 ${fyo(v.text)}');
    case 1:
      final a = rnd(r, 1, 6);
      final v = Fr(1, a + 1);
      return frQ(r, '함수 f(x) = ${axT(a)} + eˣ의 역함수를 g(x)라 할 때, g′(1)의 값은?', v, [fi(a + 1), Fr(1, a), ...frNear(v)],
          'f(0) = 0 + 1 = 1이라 g(1) = 0이에요. f′(x) = $a + eˣ라 g′(1) = {1/f′(0)} = {1/${a + 1}} = ${fyo(v.text)}');
    case 2:
      final p = nz(r, -3, 3), q = nz(r, -3, 3);
      final c = p * p * p + q * q * q;
      if (c == 0) return _t4Deep(r, i + 5);
      final v = Fr(-p * p, q * q);
      return frQ(r, '곡선 x³ + y³ = ${numText(c)} 위의 점 (${numText(p)}, ${numText(q)})에서의 접선의 기울기는?', v, [Fr(p * p, q * q), Fr(-p, q), ...frNear(v)],
          '3x² + 3y²{dy/dx} = 0에서 {dy/dx} = −{x²/y²}예요. 점을 넣으면 −{${p * p}/${q * q}} = ${fyo(v.text)}');
    case 3:
      final a = rnd(r, 2, 6);
      if (r.nextBool()) {
        return numQ('함수 y = sin ${fga(axT(a))} 모든 실수 x에 대하여 y″ + ky = 0을 만족시킬 때, 상수 k의 값은?', a * a,
            'y′ = ${a}cos ${axT(a)}, y″ = −${a * a}sin ${axT(a)} = −${a * a}y예요. 그래서 y″ + ${a * a}y = 0, k = ${fyo('${a * a}')}');
      }
      return numQ('함수 y = e^{${axT(a)}}가 모든 실수 x에 대하여 y″ = ky를 만족시킬 때, 상수 k의 값은?', a * a,
          'y′ = ${a}e^{${axT(a)}}, y″ = ${a * a}e^{${axT(a)}} = ${a * a}y예요. 그래서 k = ${fyo('${a * a}')}');
    default:
      final a = nz(r, -4, 4), b = nz(r, -4, 4);
      final v = Fr(b, a);
      return frQ(r, '매개변수 t로 나타낸 곡선 x = e^{${axT(a, 't')}}, y = e^{${axT(b, 't')}}에서 t = 0일 때 {dy/dx}의 값은?', v, [Fr(a, b), fi(b), ...frNear(v)],
          '{dx/dt} = ${coefOf(a, 'e^{${axT(a, 't')}}')}, {dy/dt} = ${coefOf(b, 'e^{${axT(b, 't')}}')}예요. t = 0이면 e⁰ = 1이라 {${numText(b)}/${numText(a)}} = ${fyo(v.text)}');
  }
}

final ElemTree _h3Diff4 = manuscriptTree(
  id: '고3-미분법-04',
  title: '매개변수 · 음함수 · 역함수의 미분과 이계도함수',
  codes: _codes4,
  summary: '매개변수로 나타낸 곡선은 {dy/dx} = {dy/dt} ÷ {dx/dt}, 음함수는 y를 x의 함수로 보고 양변을 미분해요. 역함수는 g′(f(a)) = {1/f′(a)}, '
      '이계도함수 f″(x)는 f′(x)를 한 번 더 미분한 것이에요.',
  stages: [
    stage('고3-미분법-04', 'check', _check, '개념 이해', 25, 'H3-DF-04-K', tidyGen(_t4Check)),
    stage('고3-미분법-04', 'compute', _c, '매개변수 · 음함수 · 역함수 · 이계도함수', 45, 'H3-DF-04-C', tidyGen(_t4Calc)),
    stage('고3-미분법-04', 'compute2', _c, '타원 · 세제곱 곡선 · eˣ의 역함수 · 미분방정식 꼴', 60, 'H3-DF-04-D', tidyGen(_t4Deep)),
  ],
);

// ───────────────────────── 05 도함수의 활용 ─────────────────────────

const List<_Fact> _t5Facts = [
  ('어떤 구간에서 f″(x) > 0이면 곡선 y = f(x)는 그 구간에서 아래로 볼록하다.', true, '기울기 f′(x)가 커지니 곡선이 위로 휘어 올라가요. 접선이 곡선 아래에 놓여요.'),
  ('f″(a) = 0이면 점 (a, f(a))는 반드시 곡선 y = f(x)의 변곡점이다.', false, 'f(x) = x⁴이면 f″(0) = 0이지만 x = 0 양쪽에서 f″(x) > 0이라 변곡점이 아니에요. f″의 부호가 바뀌어야 해요.'),
  ('함수 f(x) = xeˣ는 x = −1에서 극솟값 −{1/e}을 갖는다.', true, 'f′(x) = (x + 1)eˣ의 부호가 x = −1에서 −에서 +로 바뀌어요. f(−1) = −e⁻¹ = −{1/e}이에요.'),
  ('함수 f(x) = {ln x/x}의 최댓값은 e이다.', false, 'f′(x) = {1 − ln x/x²} = 0에서 x = e이고 f(e) = {1/e}이에요. 최댓값은 {1/e}이에요.'),
  ('f′(a) = 0이고 f″(a) < 0이면 f(x)는 x = a에서 극댓값을 갖는다.', true, 'x = a에서 기울기가 0이고 위로 볼록하니 그 근처에서 가장 높아요.'),
  ('곡선 y = eˣ는 모든 실수 x에서 아래로 볼록하다.', true, 'y″ = eˣ > 0이에요.'),
  ('곡선 y = ln x는 x > 0에서 아래로 볼록하다.', false, 'y″ = −{1/x²} < 0이라 위로 볼록해요.'),
  ('좌표평면 위를 움직이는 점 (x(t), y(t))의 속력은 √{({dx/dt})² + ({dy/dt})²}이다.', true, '속도 벡터 ({dx/dt}, {dy/dt})의 크기예요.'),
  ('모든 실수 x에 대하여 eˣ ≥ x + 1이다.', true, 'f(x) = eˣ − x − 1은 x = 0에서 최솟값 0을 가져요. 곡선 y = eˣ가 접선 y = x + 1보다 위에 있어요.'),
  ('x > 0이면 ln x ≥ x − 1이다.', false, 'ln x ≤ x − 1이에요. y = ln x는 위로 볼록해서 x = 1에서의 접선 y = x − 1 아래에 있어요.'),
];

ElemProblem _t5Check(Random r, int i) {
  switch (i % 5) {
    case 1:
      final a = rnd(r, -4, 4);
      final x0 = -a - 2;
      return h1Choice(r, '곡선 y = ${xeT(a)}의 변곡점의 x좌표는?', numText(x0), [numText(-a - 1), numText(-a), numText(-a + 1), numText(-a - 3)],
          'y′ = ${xeT(a + 1)}, y″ = ${xeT(a + 2)}예요. eˣ > 0이라 y″의 부호는 x${tail(a + 2)}의 부호이고, x = ${numText(x0)}에서 바뀌어요.');
    case 2:
      final a = rnd(r, 1, 9);
      return valChoice(r, 'x > 0에서 정의된 함수 f(x) = ${coefOf(a, 'x')}ln x의 최솟값은?', RV('−{$a/e}', -a / e),
          [rvKe(-a, 1), rvInt(0), rvInt(-a), RV('{$a/e}', a / e), RV('−{1/e}', -1 / e), RV('−{$a/e²}', -a / (e * e))],
          'f′(x) = ${a == 1 ? '' : a}(ln x + 1)  = 0에서 x = {1/e}이고, 그 양쪽에서 부호가 −에서 +로 바뀌어요. f({1/e}) = $a × {1/e} × (−1) = ${fyo('−{$a/e}')}');
    case 3:
      final k = pick(r, const [-3, -2, -1, 1, 2, 3, 4, 5]);
      final n = k < 0 ? 1 : (k < 3 ? 0 : 2);
      return h1Choice(r, '방정식 eˣ = ${axT(k)}의 서로 다른 실근의 개수는?', '$n', const ['0', '1', '2', '3', '4'].where((s) => s != '$n'),
          '직선 y = ${fen(axT(k))} 원점을 지나요. 원점에서 y = eˣ에 그은 접선은 점 (1, e)에서 닿는 y = ex예요. '
          '${k < 0 ? '기울기가 음수이면 한 번 만나요.' : (k < 3 ? '기울기가 e보다 작은 양수이면 만나지 않아요.' : '기울기가 e보다 크면 두 번 만나요.')} 그래서 실근은 $n개예요.');
    default:
      return _fact(r, _t5Facts);
  }
}

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, -4, 4);
      return intQ(r, '곡선 y = eˣ 위의 x = ${numText(a)}인 점에서의 접선의 x절편은?', a - 1,
          '접선은 y = ${kePow(1, a)}(${poly([1, -a])}) + ${fyo(kePow(1, a))}. y = 0이면 ${poly([1, -a])} = −1, x = ${fyo(numText(a - 1))}');
    case 1:
      final a = rnd(r, -4, 4);
      return intQ(r, '함수 f(x) = ${xeT(a)}가 극솟값을 갖는 x의 값은?', -a - 1,
          'f′(x) = eˣ + ${xeT(a)} = ${xeT(a + 1)}예요. x = ${numText(-a - 1)}에서 부호가 −에서 +로 바뀌어 극소예요.');
    case 2:
      final a = rnd(r, -4, 4);
      return intQ(r, '곡선 y = ${xeT(a)}의 변곡점의 x좌표는?', -a - 2,
          'y″ = ${xeT(a + 2)}이고 eˣ > 0이라 x = ${numText(-a - 2)}의 양쪽에서 y″의 부호가 바뀌어요.');
    case 3:
      final k = rnd(r, 1, 7);
      return numQ('x > 0에서 정의된 함수 f(x) = x² − ${2 * k * k}ln x가 극솟값을 갖는 x의 값은?', k,
          'f′(x) = 2x − {${2 * k * k}/x} = {2(x² − ${k * k})/x}예요. x > 0에서 x = $k일 때 부호가 −에서 +로 바뀌어요.');
    default:
      final (p, q, s) = pick(r, _triples.sublist(0, 3));
      final k = rnd(r, 1, 3);
      final a = p - 2 * k;
      return numQ('좌표평면 위를 움직이는 점 P의 시각 t에서의 위치 (x, y)가 x = t²${termS(a, 't')}, y = ${coefOf(q, 't')}일 때, 시각 t = $k에서 점 P의 속력은?', s,
          '{dx/dt} = 2t${tail(a)}, {dy/dt} = ${fyo('$q')}. t = $k이면 속도는 ($p, $q)라 속력은 √{$p² + $q²} = ${fyo('$s')}');
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = pick(r, const [2, 3, 4, 5, 6, 7, 8, 9, 10]);
      return valChoice(r, '함수 f(x) = eˣ − ${axT(a)}의 최솟값은?', RV('$a − ${a}ln $a', a - a * log(a)),
          [RV('${a}ln $a − $a', a * log(a) - a), rvInt(1), RV('1 − ln $a', 1 - log(a)), RV('$a − ln $a', a - log(a)), rvInt(1 - a)],
          'f′(x) = eˣ − $a = 0에서 x = ln ${figo(a)}, 그 양쪽에서 부호가 −에서 +로 바뀌어요. f(ln $a) = $a − ${a}ln ${fyo(a)}');
    case 1:
      final k = pick(r, const [-3, -2, -1, 1, 2, 3, 4, 5]);
      final n = k < 0 ? 1 : (k < 3 ? 0 : 2);
      return numQ('방정식 eˣ = ${axT(k)}의 서로 다른 실근의 개수는?', n,
          '원점을 지나는 직선 y = kx가 곡선 y = eˣ에 접할 때 접점을 (t, eᵗ)라 하면 eᵗ = teᵗ, t = 1이라 k = e예요. '
          '${k < 0 ? 'k < 0이면 곡선과 한 번 만나요.' : (k < 3 ? '0 < k < e이면 만나지 않아요.' : 'k > e이면 두 번 만나요.')} k = ${fira(numText(k))} 실근은 $n개예요.');
    case 2:
      final a = rnd(r, 1, 9);
      return valChoice(r, 'x > 0에서 정의된 함수 f(x) = {${coefOf(a, 'ln x')}/x}의 최댓값은?', RV('{$a/e}', a / e),
          [RV(a == 1 ? 'e' : '${a}e', a * e), rvInt(a), RV('{1/e}', 1 / e), RV('{$a/e²}', a / (e * e)), RV('{${2 * a}/e}', 2 * a / e)],
          'f′(x) = {${a == 1 ? '' : a}(1 − ln x)/x²} = 0에서 x = e이고, 부호가 +에서 −로 바뀌어요. f(e) = {$a/e}예요.');
    case 3:
      final a = rnd(r, 1, 6);
      return keQ(r, 'x > 0인 모든 실수 x에 대하여 xln x − ${axT(a)} ≥ k가 성립하도록 하는 실수 k의 최댓값은?', -1, a - 1,
          'f(x) = xln x − ${axT(a)}라 하면 f′(x) = ln x + 1 − $a = 0에서 x = ${figo(kePow(1, a - 1))}, 그 양쪽에서 부호가 −에서 +로 바뀌어 여기서 최솟값을 가져요. '
          '최솟값은 f(${kePow(1, a - 1)}) = ${kePow(1, a - 1)} × (${a - 1} − $a) = ${fira(kePow(-1, a - 1))} k의 최댓값은 ${fyo(kePow(-1, a - 1))}');
    default:
      final a = rnd(r, 1, 9);
      return numQ('좌표평면 위를 움직이는 점 P의 시각 t에서의 위치 (x, y)가 x = ${coefOf(a, '(t − sin t)')}, y = ${coefOf(a, '(1 − cos t)')}일 때, 시각 t = π에서 점 P의 속력은?', 2 * a,
          '{dx/dt} = ${coefOf(a, '(1 − cos t)')}, {dy/dt} = ${fyo(coefOf(a, 'sin t'))}. t = π이면 cos π = −1, sin π = 0이라 속도는 (${2 * a}, 0), 속력은 ${fyo('${2 * a}')}');
  }
}

final ElemTree _h3Diff5 = manuscriptTree(
  id: '고3-미분법-05',
  title: '도함수의 활용',
  codes: _codes5,
  summary: '접선은 y − f(a) = f′(a)(x − a), 극값은 f′의 부호 변화, 변곡점은 f″의 부호 변화로 찾아요. eˣ · ln x가 섞인 함수의 최댓값 · 최솟값, '
      '방정식의 실근 개수와 부등식, 평면 위의 운동(속력 √{({dx/dt})² + ({dy/dt})²})에 써요.',
  stages: [
    stage('고3-미분법-05', 'check', _check, '개념 이해', 25, 'H3-DF-05-K', tidyGen(_t5Check)),
    stage('고3-미분법-05', 'compute', _c, '접선 · 극값 · 변곡점 · 속력', 45, 'H3-DF-05-C', tidyGen(_t5Calc)),
    stage('고3-미분법-05', 'compute2', _c, '최솟값 · 실근의 개수 · 부등식 · 사이클로이드', 60, 'H3-DF-05-D', tidyGen(_t5Deep)),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h3Diff2Applied = appliedTree(
  id: '고3-미분법-응용',
  title: '여러 가지 미분법 응용',
  codes: _codesAll,
  summary: 'e의 정의 · {sin x/x} 극한에서 출발한 미분 공식을 몫 · 합성 · 매개변수 · 음함수 · 역함수로 넓히고, 극값 · 변곡점 · 실근의 개수 · 속력에 써요.',
  remember: '(eˣ)′ = eˣ · (ln x)′ = {1/x} · (sin x)′ = cos x · (cos x)′ = −sin x · (f(g(x)))′ = f′(g(x))g′(x) · g′(f(a)) = {1/f′(a)}',
  core: '모르는 함수의 극한은 아는 극한({eˣ − 1/x} · {ln(1 + x)/x} · {sin x/x})의 꼴로 맞추고, 복잡한 함수는 바깥 · 안쪽으로 나눠 미분해요',
  typePrefix: 'H3-DFX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: tidyGen((r, i) {
    final v = rnd(r, 1, 6), b = rnd(r, 1, 4);
    if (i.isEven) {
      return numQ('${limXT('0')} {e^{□x} − 1/${axT(b)}} = $v일 때, □ 안에 알맞은 자연수는?', v * b, '{e^{□x} − 1/□x} → 1이라 값은 {□/$b} = ${fira('$v')} □ = ${fyo('${v * b}')}');
    }
    return numQ('${limXT('0')} {sin □x/${axT(b)}} = $v일 때, □ 안에 알맞은 자연수는?', v * b, '{sin □x/□x} → 1이라 값은 {□/$b} = ${fira('$v')} □ = ${fyo('${v * b}')}');
  }),
  reverse: tidyGen((r, i) {
    if (i.isEven) {
      final a = nz(r, -5, 5), b = rnd(r, -5, 5);
      return intQ(r, '함수 f(x) = (ax${tail(b)})eˣ에 대하여 f′(0) = ${numText(a + b)}일 때, 상수 a의 값은?', a,
          'f′(x) = (ax + a${tail(b)})eˣ이라 f′(0) = a${tail(b)} = ${fira(numText(a + b))} a = ${fyo(numText(a))}');
    }
    final a = rnd(r, 1, 5), k = rnd(r, 0, 2);
    final fk = k * k * k + a * k;
    final d = 3 * k * k + a;
    return numQ('함수 f(x) = x³ + ax (a > 0)의 역함수 g(x)에 대하여 g(${numText(fk)}) = $k, g′(${numText(fk)}) = {1/$d}일 때, 상수 a의 값은?', a,
        k == 0
            ? 'g(0) = 0이라 g′(0) = {1/f′(0)} = {1/a}이에요. a = ${fyo('$a')}'
            : 'g′(${numText(fk)}) = {1/f′($k)} = {1/${3 * k * k} + a}이라 ${3 * k * k} + a = $d, a = ${fyo('$a')}');
  }),
  mix: tidyGen((r, i) {
    final a = nz(r, -6, 6), b = rnd(r, 1, 7);
    final v = Fr(a, 1) + Fr(b, 1);
    return frQ(r, '${limXT('0')} {${ePow(axT(a))} − 1/x} + ${limXT('0')} {sin ${axT(b)}/x}의 값은?', v, [fi(a * b), fi(2), ...frNear(v)],
        '앞의 극한은 ${numText(a)}, 뒤의 극한은 ${fyo('$b')}. 더하면 ${fyo(v.text)}');
  }),
  twoStep: tidyGen((r, i) {
    final a = rnd(r, -5, 5), c0 = rnd(r, 1, 4);
    // 문제 글에 숫자가 하나는 있어야 회 안 중복 판정이 글로 이뤄진다.
    final c = a == 0 && c0 == 1 ? 2 : c0;
    final x0 = -a - 1;
    final cs = c == 1 ? '' : '$c';
    return valChoice(r, '함수 f(x) = $cs${xeT(a)}의 극솟값은?', RV(kePow(-c, x0), -c * exp(x0.toDouble())),
        [rvKe(c, x0), rvInt(-c), rvInt(0), rvKe(-c, x0 - 1), rvKe(-c, x0 + 1), rvKe(-c - 1, x0)],
        'f′(x) = $cs${fira(xeT(a + 1))} x = ${numText(x0)}에서 부호가 −에서 +로 바뀌어 극소예요. f(${numText(x0)}) = ${c == 1 ? '' : '$c × '}(${numText(x0)}${tail(a)}) × ${kePow(1, x0)} = ${fyo(kePow(-c, x0))}');
  }),
  speed: tidyGen((r, i) {
    if (i.isEven) {
      final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
      final v = Fr(a, b);
      return frQ(r, '${limXT('0')} {sin ${axT(a)}/${axT(b)}}의 값은?', v, frNear(v), '{sin ${axT(a)}/${axT(a)}} → 1이라 {$a/$b} = ${fyo(v.text)}');
    }
    final a = nz(r, -9, 9);
    return intQ(r, dfQ(ePow(axT(a)), '0'), a, 'f′(x) = ${fira(coefOf(a, ePow(axT(a))))} f′(0) = ${fyo(numText(a))}');
  }),
);

/// 고3 「미적분Ⅱ」 2단원 「여러 가지 미분법」.
final ElemUnit unitH3Diff2 = ElemUnit(
  id: 'h3-diff2',
  grade: 12,
  term: 2,
  title: '여러 가지 미분법',
  achievementCodes: _codesAll,
  trees: [_h3Diff1, _h3Diff2, _h3Diff3, _h3Diff4, _h3Diff5],
  applied: _h3Diff2Applied,
);
