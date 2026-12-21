/// 고3 「미적분Ⅱ」 3단원 「여러 가지 적분법」 (고3 과정 grade 12, 2022 개정 미적분Ⅱ 셋째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h3-integ2.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h3_integ2_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2, 최상위 Lv 5는 뒤에 이어 붙임) → 대단원 평가.
///
/// 소단원
/// - 고3-적분법-01 여러 가지 함수의 적분 (∫eˣdx · ∫{1/x}dx = ln|x| · ∫aˣdx · 삼각함수의 적분)
/// - 고3-적분법-02 치환적분과 부분적분 (∫f(g(x))g′(x)dx, ∫{f′(x)/f(x)}dx = ln|f(x)|, ∫f(x)g′(x)dx = fg − ∫f′g dx)
/// - 고3-적분법-03 정적분과 급수의 합 · 넓이 (구분구적법 lim_{n→∞} ∑ f(x_k)Δx = ∫, 곡선과 x축 · 두 곡선 사이의 넓이)
/// - 고3-적분법-04 부피 · 속도와 거리 (단면적 S(x)의 적분, 평면 운동의 이동 거리, 곡선의 길이)
///
/// 고2 「적분」(h2-integ: 부정적분 · 정적분 · 넓이)을 여러 가지 함수로 넓히고, 「여러 가지 미분법」(h3-diff2)의 역연산 ·
/// 「수열의 극한」(h3-seqlim)의 급수와 이어진다. 단계 key 규칙은 고2 · 고3 단원과 같다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_calc_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes1 = ['12미적Ⅱ-03-01'];
const List<String> _codes2 = ['12미적Ⅱ-03-02', '12미적Ⅱ-03-03'];
const List<String> _codes3 = ['12미적Ⅱ-03-04', '12미적Ⅱ-03-05'];
const List<String> _codes4 = ['12미적Ⅱ-03-06', '12미적Ⅱ-03-07'];
const List<String> _codesAll = [..._codes1, ..._codes2, ..._codes3, ..._codes4];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 「… 의 값은?」 정적분 문장.
String _iq(String a, String b, String body) => '${integ(a, b, body)}의 값은?';

/// 거듭제곱 글(지수 1이면 생략): _pw('k', 1) → k, _pw('n', 3) → n³.
String _pw(String v, int p) => p == 1 ? v : '$v${sup(p)}';

/// 앞 계수 글(1이면 생략).
String _co(int a) => a == 1 ? '' : '$a';

/// 계수 a를 붙인 e 꼴 글: aeT(2, 1) → 2e + 1, aeT(1, −1) → e − 1.
String _aeT(int a, int b) => '${kePow(a, 1)}${tail(b)}';
RV _rvAe(int a, int b) => RV(_aeT(a, b), a * e + b);

// ───────────────────────── 01 여러 가지 함수의 적분 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('∫eˣdx = eˣ + C이다. (단, C는 적분상수이다.)', true, '(eˣ)′ = eˣ라서 미분해서 eˣ가 되는 함수도 eˣ예요.'),
  ('∫{1/x}dx = ln|x| + C이다. (단, C는 적분상수이다.)', true, '(ln|x|)′ = {1/x}라서 x < 0에서도 성립하도록 절댓값을 붙여요.'),
  ('∫{1/x}dx = {x⁰/0} + C이다.', false, '∫xⁿdx = {xⁿ⁺¹/n + 1} + C는 n ≠ −1일 때만 써요. n = −1이면 ln|x|예요.'),
  ('∫2ˣdx = {2ˣ/ln 2} + C이다. (단, C는 적분상수이다.)', true, '(2ˣ)′ = 2ˣln 2라서 ln 2로 나눠 줘요.'),
  ('∫2ˣdx = 2ˣln 2 + C이다.', false, '미분 공식과 헷갈렸어요. 적분은 ln 2로 나눠 {2ˣ/ln 2} + C예요.'),
  ('∫sin x dx = −cos x + C이다. (단, C는 적분상수이다.)', true, '(−cos x)′ = sin x예요.'),
  ('∫cos x dx = −sin x + C이다.', false, '(sin x)′ = cos x라서 ∫cos x dx = sin x + C예요.'),
  ('∫sec²x dx = tan x + C이다. (단, C는 적분상수이다.)', true, '(tan x)′ = sec²x예요.'),
  ('∫_{1}{e} {1/x}dx = 1이다.', true, '[ln x]의 위끝 · 아래끝 값 차는 ln e − ln 1 = 1이에요.'),
  ('∫e^{2x}dx = e^{2x} + C이다. (단, C는 적분상수이다.)', false, '(e^{2x})′ = 2e^{2x}라서 {1/2}을 곱해 {1/2}e^{2x} + C예요.'),
  ('∫_{0}{π} sin x dx = 0이다.', false, '0 ≤ x ≤ π에서 sin x ≥ 0이라 값은 양수예요. [−cos x]로 계산하면 1 + 1 = 2예요.'),
];

ElemProblem _t1Check(Random r, int i) {
  switch (i % 5) {
    case 1:
      final a = rnd(r, 1, 5);
      return valChoice(r, _iq('0', '1', a == 1 ? 'eˣ' : '${a}eˣ'), _rvAe(a, -a), [rvKe(a, 1), _rvAe(a, a), rvInt(a), _rvAe(a, -1), RV('{${kePow(a, 1)}/2}', a * e / 2)],
          '∫${_co(a)}eˣdx = ${_co(a)}eˣ + C라서 위끝 · 아래끝 값의 차는 ${kePow(a, 1)} − $a = ${fyo(_aeT(a, -a))}');
    case 2:
      final a = rnd(r, 1, 6), k = rnd(r, 1, 3);
      return h1Choice(r, _iq('1', kePow(1, k), '{$a/x}'), '${a * k}', ['$a', '${a * k + 1}', '$k', '${a + k}', '${a * k - 1}', '0', '${a * k + 2}', '${2 * a * k}', '${a * k + 3}'],
          '∫{$a/x}dx = ${a == 1 ? '' : a}ln|x| + C예요. ${a == 1 ? '' : a}(ln ${kePow(1, k)} − ln 1) = $a × $k = ${fyo('${a * k}')}');
    case 3:
      final a = rnd(r, 2, 5);
      return exprChoice(r, '부정적분 ∫sin ${a}x dx는? (단, C는 적분상수이다.)', '−{1/$a}cos ${a}x + C',
          ['{1/$a}cos ${a}x + C', '−${a}cos ${a}x + C', '${a}cos ${a}x + C', '−cos ${a}x + C', '{1/$a}sin ${a}x + C'],
          '(cos ${a}x)′ = −${a}sin ${a}x라서 −{1/$a}cos ${a}x를 미분하면 sin ${a}x예요. 안쪽의 ${fro(a)} 나누는 것이 핵심이에요.');
    default:
      return _fact(r, _t1Facts);
  }
}

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = nz(r, -6, 6), k = rnd(r, 1, 4);
      return signedQ(r, _iq('1', kePow(1, k), '{${numText(a)}/x}'), a * k,
          '∫{${numText(a)}/x}dx = ${coefOf(a, 'ln|x|')} + C예요. ${coefOf(a, '(ln ${kePow(1, k)} − ln 1)')} = ${numText(a)} × $k = ${fyo(numText(a * k))}');
    case 1:
      final a = rnd(r, 2, 9);
      return numQ(_iq('0', 'ln $a', 'eˣ'), a - 1, '∫eˣdx = eˣ + C라서 e^{ln $a} − e⁰ = $a − 1 = ${fyo('${a - 1}')}');
    case 2:
      final a = nz(r, -6, 6);
      if (r.nextBool()) {
        return signedQ(r, _iq('0', 'π', coefOf(a, 'sin x')), 2 * a,
            '∫${coefOf(a, 'sin x')} dx = ${coefOf(-a, 'cos x')} + C예요. ${coefOf(-a, '(cos π − cos 0)')} = ${numText(-a)} × (−2) = ${fyo(numText(2 * a))}');
      }
      return signedQ(r, _iq('0', '{π/2}', coefOf(a, 'cos x')), a,
          '∫${coefOf(a, 'cos x')} dx = ${coefOf(a, 'sin x')} + C예요. ${coefOf(a, '(sin {π/2} − sin 0)')} = ${fyo(numText(a))}');
    case 3:
      final a = pick(r, const [2, 3, 4, 5, 10]);
      return valChoice(r, _iq('0', '1', '$aˣ'), RV('{${a - 1}/ln $a}', (a - 1) / log(a)),
          [RV(kLn(a - 1, a), (a - 1) * log(a)), rvInt(a - 1), RV('{$a/ln $a}', a / log(a)), RV('{1/ln $a}', 1 / log(a)), rvLn(1, a), RV('{${a + 1}/ln $a}', (a + 1) / log(a)), rvInt(a)],
          '∫$aˣdx = {$aˣ/ln $a} + C예요. {$a − 1/ln $a} = ${fyo('{${a - 1}/ln $a}')}');
    default:
      final a = nz(r, -4, 4), b = nz(r, -4, 4);
      return valChoice(r, _iq('1', 'e', '{${poly([a, b])}/x}'), _rvAe(a, b - a), [_rvAe(a, b), _rvAe(a, -a), rvKe(a, 1), _rvAe(b, a - b), rvInt(a + b), _rvAe(a, b - a + 1), _rvAe(a, b - a - 1), _rvAe(a + 1 == 0 ? a + 2 : a + 1, b - a)],
          '{${poly([a, b])}/x} = ${numText(a)} + {${numText(b)}/x}로 나눠요. 부정적분은 ${axT(a)}${termS(b, 'ln|x|')} + C라서 ${coefOf(a, '(e − 1)')}${tail(b)} = ${fyo(_aeT(a, b - a))}');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 6);
      final fn = r.nextBool() ? 'sin²x' : 'cos²x';
      return valChoice(r, _iq('0', 'π', coefOf(a, fn)), rvPi(Fr(a, 2)), [rvPi(fi(a)), rvPi(Fr(a, 4)), rvInt(a), rvPi(Fr(1, 2)), rvPi(Fr(3 * a, 2))],
          '반각 공식 $fn = {1 ${fn.startsWith('sin') ? '−' : '+'} cos 2x/2}로 바꾸면 cos 2x는 0에서 π까지 적분하면 0이라 {${numText(a)}/2} × π = ${fyo(piK(Fr(a, 2)))}');
    case 1:
      final a = nz(r, -6, 6);
      final v = Fr(a, 2);
      return frQ(r, _iq('0', '{π/2}', '${coefOf(a, 'sin x')} cos x'), v, [fi(a), Fr(a, 4), ...frNear(v)],
          'sin x cos x = {1/2}sin 2x예요. ∫_{0}{{π/2}} sin 2x dx = [−{1/2}cos 2x]의 값 차 = 1이라 ${numText(a)} × {1/2} = ${fyo(v.text)}');
    case 2:
      final k = rnd(r, 1, 8);
      return valChoice(r, _iq('0', '$k', '{1/x + 1}'), rvLn(1, k + 1), [rvLn(1, k), RV('{1/${k + 1}}', 1 / (k + 1)), rvInt(k), rvLn(1, k + 2), rvLn(2, k + 1)],
          '∫{1/x + 1}dx = ln|x + 1| + C라서 ln ${k + 1} − ln 1 = ${fyo('ln ${k + 1}')}');
    case 3:
      final a = rnd(r, 1, 4), c = nz(r, -5, 5);
      return signedQ(r, _iq(numText(-a), '$a', 'x³ + sin x${tail(c)}'), 2 * a * c,
          'x³과 sin x는 기함수(f(−x) = −f(x))라서 −$a부터 $a까지 적분하면 0이에요. 남는 것은 상수 ${numText(c)}의 적분 ${numText(c)} × ${2 * a} = ${fyo(numText(2 * a * c))}');
    default:
      final a = nz(r, -3, 3);
      final v = Fr(pow(2, a.abs()).toInt() - 1, a.abs()) * (a < 0 ? Fr(1, pow(2, -a).toInt()) : fi(1));
      return frQ(r, _iq('0', 'ln 2', ePow(axT(a))), v, [Fr(pow(2, a.abs()).toInt(), a), fi(pow(2, a.abs()).toInt() - 1), ...frNear(v)],
          '∫${ePow(axT(a))}dx = {1/${numText(a)}}${ePow(axT(a))} + C예요. x = ln 2이면 ${ePow(axT(a))} = 2^{${numText(a)}}이라 {1/${numText(a)}}(2^{${numText(a)}} − 1) = ${fyo(v.text)}');
  }
}

final ElemTree _h3Integ1 = manuscriptTree(
  id: '고3-적분법-01',
  title: '여러 가지 함수의 적분',
  codes: _codes1,
  summary: '미분 공식을 거꾸로 읽어요. ∫eˣdx = eˣ + C, ∫{1/x}dx = ln|x| + C (0을 포함하지 않는 구간), ∫aˣdx = {aˣ/ln a} + C (a > 0, a ≠ 1)예요. a = 1이면 ∫1dx = x + C예요. ∫sin x dx = −cos x + C, ∫cos x dx = sin x + C, ∫sec²x dx = tan x + C (cos x ≠ 0인 구간)예요.',
  stages: [
    stage('고3-적분법-01', 'check', _check, '개념 이해', 25, 'H3-IN-01-K', tidyGen(_t1Check)),
    stage('고3-적분법-01', 'compute', _c, 'eˣ · {1/x} · aˣ · 삼각함수의 정적분', 45, 'H3-IN-01-C', tidyGen(_t1Calc)),
    stage('고3-적분법-01', 'compute2', _c, '반각 공식 · 배각 · 기함수 · e^{ax}의 정적분', 60, 'H3-IN-01-D', tidyGen(_t1Deep)),
  ],
);

// ───────────────────────── 02 치환적분과 부분적분 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('∫f(g(x))g′(x)dx에서 g(x) = t로 놓으면 ∫f(t)dt이다.', true, 'g′(x)dx = dt라서 식이 t 하나로 바뀌어요. 합성함수의 미분을 거꾸로 쓴 거예요.'),
  ('∫{f′(x)/f(x)}dx = ln|f(x)| + C이다. (단, C는 적분상수이다.)', true, 'f(x) = t로 치환하면 ∫{1/t}dt = ln|t| + C예요.'),
  ('정적분을 치환적분할 때 위끝 · 아래끝은 그대로 둔다.', false, 'x의 범위를 t의 범위로 바꿔야 해요. t = g(x)이면 위끝 · 아래끝도 g(b), g(a)로 바뀌어요.'),
  ('∫f(x)g′(x)dx = f(x)g(x) − ∫f′(x)g(x)dx이다.', true, '곱의 미분 (fg)′ = f′g + fg′를 적분해서 옮긴 부분적분이에요.'),
  ('∫xeˣdx = {x²/2}eˣ + C이다.', false, '곱의 적분은 각각 적분해서 곱하면 안 돼요. 부분적분으로 (x − 1)eˣ + C예요.'),
  ('∫ln x dx = xln x − x + C이다. (단, C는 적분상수이다.)', true, 'ln x × 1로 보고 부분적분해요. ∫ln x dx = xln x − ∫x × {1/x}dx예요.'),
  ('부분적분에서 미분할 쪽은 미분할수록 간단해지는 함수(다항식 · 로그)로 고른다.', true, '다항식은 미분하면 차수가 내려가고, ln x는 {1/x}로 바뀌어요.'),
  ('∫2xe^{x²}dx = e^{x²} + C이다. (단, C는 적분상수이다.)', true, 'x² = t로 놓으면 2x dx = dt라서 ∫eᵗdt예요.'),
  ('∫{2x/x² + 1}dx = ln(x² + 1)² + C이다.', false, '분자가 분모의 도함수라서 ln(x² + 1) + C예요. 제곱이 붙지 않아요.'),
  ('∫sin x cos x dx = sin x × (−cos x) + C이다.', false, '곱을 각각 적분해서 곱하면 안 돼요. sin x = t로 치환하면 {1/2}sin²x + C예요.'),
  ('∫_{0}{1} 2xe^{x²}dx를 x² = t로 치환하면 ∫_{0}{1} eᵗdt가 되고, 위끝은 x = 1이 아니라 t = 1로 읽는다.', true, 'x = 0이면 t = 0, x = 1이면 t = 1이라 범위가 우연히 같아요. 범위는 언제나 t로 바꿔 읽어요.'),
  ('∫eˣsin x dx는 부분적분을 한 번만 하면 구할 수 있다.', false, '두 번 부분적분하면 처음 적분이 다시 나와요. 그 식을 방정식처럼 풀어 구해요.'),
  ('∫tan x dx = −ln|cos x| + C이다. (단, C는 적분상수이다.)', true, 'tan x = {sin x/cos x}이고 분자 sin x는 분모 cos x의 도함수에 −를 붙인 거예요.'),
];

ElemProblem _t2Check(Random r, int i) {
  switch (i % 5) {
    case 1:
      final a = rnd(r, 2, 8);
      final ex = '${_co(a)}x²';
      return exprChoice(r, '부정적분 ∫xe^{$ex}dx는? (단, C는 적분상수이다.)', '{1/${2 * a}}e^{$ex} + C',
          ['${2 * a}e^{$ex} + C', 'e^{$ex} + C', '{x²/2}e^{$ex} + C', '{1/${a == 1 ? 3 : a}}e^{$ex} + C', '{1/${2 * a}}xe^{$ex} + C'],
          '$ex = t로 놓으면 ${2 * a}x dx = dt, x dx = {1/${2 * a}}dt예요. ∫{1/${2 * a}}eᵗdt = {1/${2 * a}}eᵗ + C예요.');
    case 2:
      final n = rnd(r, 2, 7);
      final v = Fr(pow(2, n + 1).toInt() - 1, n + 1);
      return frPick(r, _iq('0', '1', '2x(x² + 1)${sup(n)}'), v, [Fr(pow(2, n + 1).toInt(), n + 1), fi(pow(2, n).toInt()), Fr(pow(2, n).toInt() - 1, n), v + fi(1)],
          'x² + 1 = t로 놓으면 2x dx = dt이고 x가 0 → 1일 때 t는 1 → 2예요. ∫_{1}{2} t${sup(n)}dt = {2${sup(n + 1)} − 1/${n + 1}} = ${fyo(v.text)}');
    case 3:
      final t = r.nextBool();
      return h1Ox('∫_{1}{e} ln x dx = ${t ? '1' : 'e − 1'}이다.', t,
          '부분적분으로 ∫ln x dx = xln x − x + C예요. (e − e) − (0 − 1) = 1이에요.${t ? '' : ' e − 1은 ∫_{1}{e} 1 dx처럼 길이만 잰 값이에요.'}');
    case 4:
      final a = rnd(r, 1, 9), t = r.nextBool();
      final right = a == 1 ? 'ln 2' : 'ln {${a + 1}/$a}', wrong = a == 1 ? '2ln 2' : 'ln ${a + 1}';
      return h1Ox('∫_{0}{1} {2x/x² + $a}dx = ${t ? right : wrong}이다.', t,
          '분자 2x가 분모 x² + $a의 도함수라 ∫{2x/x² + $a}dx = ln(x² + $a) + C예요. 값은 ln ${a + 1} − ln $a = ${fyo(right)}');
    default:
      return _fact(r, _t2Facts);
  }
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final n = rnd(r, 2, 5);
      final v = Fr(pow(2, n + 1).toInt() - 1, n + 1);
      return frQ(r, _iq('0', '1', '2x(x² + 1)${sup(n)}'), v, [Fr(pow(2, n + 1).toInt(), n + 1), Fr(pow(2, n).toInt() - 1, n), ...frNear(v)],
          'x² + 1 = t로 놓으면 2x dx = dt, 범위는 t: 1 → 2예요. [{t${sup(n + 1)}/${n + 1}}]의 값 차 = {${pow(2, n + 1)} − 1/${n + 1}} = ${fyo(v.text)}');
    case 1:
      final a = rnd(r, 1, 5);
      final t = a == 1 ? 'e − 1' : '$a(e − 1)';
      return valChoice(r, _iq('0', '1', '${2 * a}xe^{x²}'), RV(t, a * (e - 1)), [rvKe(a, 1), RV('{${_co(a)}(e − 1)/2}', a * (e - 1) / 2), _rvAe(a, -2 * a), RV('${2 * a}(e − 1)', 2 * a * (e - 1)), rvInt(a)],
          'x² = t로 놓으면 2x dx = dt, 범위는 t: 0 → 1이에요. ${a == 1 ? '' : a}∫_{0}{1} eᵗdt = ${a == 1 ? '' : a}(e − 1)이라 ${fyo(t)}');
    case 2:
      final n = rnd(r, 2, 6);
      final v = Fr(1, n + 1);
      return frQ(r, _iq('1', 'e', '{(ln x)${sup(n)}/x}'), v, [Fr(1, n), fi(1), ...frNear(v)],
          'ln x = t로 놓으면 {1/x}dx = dt, 범위는 t: 0 → 1이에요. ∫_{0}{1} t${sup(n)}dt = ${fyo(v.text)}');
    case 3:
      final a = nz(r, -4, 4), b = rnd(r, 1, 4);
      return valChoice(r, _iq('0', '1', '(${poly([a, b])})eˣ'), _rvAe(b, a - b), [_rvAe(a + b, -b), _rvAe(b, -b), _rvAe(a + b, a - b), rvKe(b, 1), _rvAe(b, a)],
          '부분적분: u = ${poly([a, b])}, v′ = eˣ로 두면 ∫ = (${poly([a, b])})eˣ − ∫${coefOf(a, 'eˣ')}dx = (${poly([a, b - a])})eˣ + C예요. '
          'x = 1이면 ${kePow(b, 1)}, x = 0이면 ${fira(numText(b - a))} 값은 ${fyo(_aeT(b, a - b))}');
    default:
      if (r.nextBool()) {
        final a = rnd(r, 1, 6);
        return numQ(_iq('1', 'e', coefOf(a, 'ln x')), a, '∫ln x dx = xln x − x + C라서 (e − e) − (0 − 1) = 1이에요. ${a == 1 ? '그래서 값은 1이에요.' : '${feul(a)} 곱해 ${fyo('$a')}'}');
      }
      return valChoice(r, _iq('1', 'e', 'xln x'), RV('{e² + 1/4}', (e * e + 1) / 4), [RV('{e² − 1/4}', (e * e - 1) / 4), RV('{e²/2}', e * e / 2), rvInt(1), RV('{e² + 1/2}', (e * e + 1) / 2), RV('{e/2}', e / 2)],
          '부분적분: u = ln x, v′ = x로 두면 ∫ = {x²/2}ln x − ∫{x/2}dx = {x²/2}ln x − {x²/4} + C예요. ({e²/2} − {e²/4}) − (0 − {1/4}) = {e² + 1/4}이에요.');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 9);
      if (r.nextBool()) {
        return valChoice(r, _iq('0', 'π', coefOf(a, 'xsin x')), rvPi(fi(a)), [rvPi(fi(2 * a)), rvPi(Fr(a, 2)), rvInt(a), rvInt(2 * a), rvPi(fi(a + 1))],
            '부분적분: u = x, v′ = sin x로 두면 ∫xsin x dx = −xcos x + sin x + C예요. 0부터 π까지 −π × (−1) + 0 − 0 = π라서 ${a == 1 ? '값은 π예요' : '$a배 하면 ${fyo(piK(fi(a)))}'}');
      }
      return valChoice(r, _iq('0', '{π/2}', 'xcos x'), RV('{π/2} − 1', pi / 2 - 1), [rvPi(Fr(1, 2)), RV('{π/2} + 1', pi / 2 + 1), rvInt(1), RV('1 − {π/2}', 1 - pi / 2), RV('π − 1', pi - 1)],
          '부분적분: u = x, v′ = cos x로 두면 ∫xcos x dx = xsin x + cos x + C예요. ({π/2} + 0) − (0 + 1) = {π/2} − 1이에요.');
    case 1:
      final n = rnd(r, 2, 9);
      final v = Fr(1, n + 1);
      final f = r.nextBool();
      return frQ(r, _iq('0', '{π/2}', f ? 'sin${sup(n)}x cos x' : 'cos${sup(n)}x sin x'), v, [Fr(1, n), fi(1), ...frNear(v)],
          '${fro(f ? 'sin x = t' : 'cos x = t')} 놓으면 ${fyo(f ? 'cos x dx = dt' : 'sin x dx = −dt')}. 범위를 바꾸면 ∫_{0}{1} t${sup(n)}dt = ${fyo(v.text)}');
    case 2:
      final a = rnd(r, 0, 9);
      final den = a == 0 ? 'x² + 1' : 'x²${termS(a, 'x')} + 1';
      return valChoice(r, _iq('0', '1', '{2x${tail(a)}/$den}'), rvLn(1, a + 2), [rvLn(1, a + 1), rvLn(2, a + 2), RV('{1/${a + 2}}', 1 / (a + 2)), rvLn(1, a + 3), rvInt(1)],
          '분자 2x${fga(tail(a))} 분모의 도함수라서 ∫ = ln|$den| + C예요. ln ${a + 2} − ln 1 = ${fyo('ln ${a + 2}')}');
    case 3:
      final k = rnd(r, 2, 9);
      RV lnFr(Fr q) => RV('ln ${q.text}', log(q.n / q.d));
      final ans = lnFr(Fr(k + 1, 2));
      return valChoice(r, _iq('0', 'ln $k', '{eˣ/eˣ + 1}'), ans,
          [rvLn(1, k + 1), lnFr(Fr(k + 2, 2)), lnFr(Fr(k, 2)), RV('{1/2}', 0.5), lnFr(Fr(k + 1, 3))],
          '분자 eˣ가 분모 eˣ + 1의 도함수라서 부정적분은 ln(eˣ + 1) + C예요. ln ${k + 1} − ln 2 = ${fyo(ans.text)}');
    default:
      final k = rnd(r, 2, 9);
      return valChoice(r, _iq('e', kePow(1, k), '{1/xln x}'), rvLn(1, k), [rvInt(k - 1), rvLn(1, k - 1), RV('{1/$k}', 1 / k), rvLn(1, k + 1), rvInt(1)],
          'ln x = t로 놓으면 {1/x}dx = dt이고 t의 범위는 1 → ${fyo(k)}. ∫_{1}{$k} {1/t}dt = ${fyo('ln $k')}');
  }
}

final ElemTree _h3Integ2 = manuscriptTree(
  id: '고3-적분법-02',
  title: '치환적분과 부분적분',
  codes: _codes2,
  summary: '치환적분은 합성함수의 미분을 거꾸로 써요. g(x) = t로 놓으면 g′(x)dx = dt이고, 정적분이면 위끝 · 아래끝도 바꿔요. '
      '부분적분은 곱의 미분을 거꾸로 쓴 ∫fg′dx = fg − ∫f′g dx예요.',
  stages: [
    stage('고3-적분법-02', 'check', _check, '개념 이해', 25, 'H3-IN-02-K', tidyGen(_t2Check)),
    stage('고3-적분법-02', 'compute', _c, '치환적분 · ln x 치환 · 부분적분', 45, 'H3-IN-02-C', tidyGen(_t2Calc)),
    stage('고3-적분법-02', 'compute2', _c, '삼각함수 부분적분 · {f′/f} 꼴 · 치환 범위', 60, 'H3-IN-02-D', tidyGen(_t2Deep)),
  ],
);

// ───────────────────────── 03 정적분과 급수의 합 · 넓이 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('함수 f(x)가 [0, 1]에서 연속이면 lim_{n→∞} ∑_{k=1}{n} f({k/n}){1/n} = ∫_{0}{1} f(x)dx이다.', true, '[0, 1]을 n등분한 직사각형 넓이의 합이 곡선 아래 넓이에 가까워져요(구분구적법).'),
  ('lim_{n→∞} ∑_{k=1}{n} {1/n}({k/n})² = {1/2}이다.', false, '∫_{0}{1} x²dx = {1/3}이에요. {1/2}은 x의 적분값이에요.'),
  ('lim_{n→∞} ∑_{k=1}{n} {2/n}f(1 + {2k/n}) = ∫_{1}{3} f(x)dx이다.', true, '폭 {2/n}, 오른쪽 끝 1 + {2k/n}이라 구간은 [1, 3]이에요.'),
  ('곡선 y = f(x)와 x축 및 두 직선 x = a, x = b로 둘러싸인 부분의 넓이는 ∫_{a}{b} |f(x)|dx이다. (단, a < b이다.)', true, 'x축 아래에 있는 부분은 부호를 바꿔 더해야 넓이가 돼요.'),
  ('0 ≤ x ≤ 2π에서 곡선 y = sin x와 x축으로 둘러싸인 부분의 넓이는 ∫_{0}{2π} sin x dx = 0이다.', false, '넓이는 |sin x|를 적분해요. 0부터 π까지 2, π부터 2π까지 2라서 넓이는 4예요.'),
  ('두 곡선 y = f(x), y = g(x) 사이의 넓이는 ∫_{a}{b} |f(x) − g(x)|dx이다. (단, a < b이다.)', true, '위의 곡선에서 아래 곡선을 빼서 적분해요.'),
  ('곡선 y = eˣ와 x축 및 두 직선 x = 0, x = 1로 둘러싸인 부분의 넓이는 e이다.', false, '∫_{0}{1} eˣdx = e − 1이에요.'),
  ('곡선 y = {1/x}와 x축 및 두 직선 x = 1, x = e로 둘러싸인 부분의 넓이는 1이다.', true, '∫_{1}{e} {1/x}dx = ln e − ln 1 = 1이에요.'),
];

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 1:
      final p = rnd(r, 1, 4);
      final v = Fr(1, p + 1);
      return frPick(r, '$kLimN ∑_{k=1}{n} {${_pw('k', p)}/${_pw('n', p + 1)}}의 값은?', v, [Fr(1, p), fi(1), Fr(1, p + 2), Fr(2, p + 1)],
          '{${_pw('k', p)}/${_pw('n', p + 1)}} = ${p == 1 ? '{k/n}' : '({k/n})${sup(p)}'} × {1/n}라서 ∫_{0}{1} ${_pw('x', p)}dx = ${fyo(v.text)}');
    case 2:
      final a = rnd(r, 2, 9);
      return h1Choice(r, '곡선 y = eˣ와 x축 및 두 직선 x = 0, x = ln ${fro(a)} 둘러싸인 부분의 넓이는?', '${a - 1}', ['$a', '${a + 1}', '${a - 2}', '${a * 2 - 1}', '1', '${a + 2}', '${a * 2}', '${a * a}'],
          'eˣ > 0이라 넓이는 ∫_{0}{ln $a} eˣdx = $a − 1 = ${fyo('${a - 1}')}');
    case 3:
      final t = r.nextBool();
      return h1Ox('lim_{n→∞} ∑_{k=1}{n} {1/n}e^{{k/n}} = ${t ? 'e − 1' : 'e'}이다.', t,
          '{k/n}을 x, {1/n}을 dx로 보면 ∫_{0}{1} eˣdx = e − 1이에요.${t ? '' : ' 구간 [0, 1]의 아래끝 값 e⁰ = 1을 빼야 해요.'}');
    case 4:
      final a = rnd(r, 1, 9), t = r.nextBool();
      final v = Fr(a * a * a, 3), w = Fr(a * a * a, 2);
      return h1Ox('곡선 y = x²과 x축 및 직선 x = ${fro(a)} 둘러싸인 부분의 넓이는 ${(t ? v : w).text}이다.', t,
          '넓이는 ∫_{0}{$a} x² dx = {$a³/3} = ${fyo(v.text)}');
    default:
      return _fact(r, _t3Facts);
  }
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final p = rnd(r, 1, 5), a = rnd(r, 1, 4);
      final v = Fr(a, p + 1);
      final body = '{${_co(a)}${_pw('k', p)}/${_pw('n', p + 1)}}';
      return frQ(r, '$kLimN ∑_{k=1}{n} $body의 값은?', v, [Fr(a, p), fi(a), ...frNear(v)],
          '$body = ${_co(a)}${p == 1 ? '{k/n}' : '({k/n})${sup(p)}'} × {1/n}로 보면 ${_co(a)}∫_{0}{1} ${_pw('x', p)}dx = ${fyo(v.text)}');
    case 1:
      final p = rnd(r, 1, 3), a = rnd(r, 1, 3);
      final v = Fr(a * (pow(2, p + 1).toInt() - 1), p + 1);
      final pw = p == 1 ? '(1 + {k/n})' : '(1 + {k/n})${sup(p)}';
      return frQ(r, '$kLimN ∑_{k=1}{n} {${a == 1 ? '1' : a}/n}$pw의 값은?', v, [Fr(a, p + 1), Fr(a * pow(2, p + 1).toInt(), p + 1), ...frNear(v)],
          'x = 1 + {k/n}, 폭 {1/n}로 보면 구간은 [1, 2]예요. ${_co(a)}∫_{1}{2} ${_pw('x', p)}dx = ${a == 1 ? '' : '$a × '}{2${sup(p + 1)} − 1/${p + 1}} = ${fyo(v.text)}');
    case 2:
      final a = rnd(r, 1, 5);
      final t = a == 1 ? 'e − 1' : '$a(e − 1)';
      return valChoice(r, '$kLimN ∑_{k=1}{n} {${a == 1 ? '1' : a}/n}e^{{k/n}}의 값은?', RV(t, a * (e - 1)), [rvKe(a, 1), RV('${a + 1}(e − 1)', (a + 1) * (e - 1)), rvInt(a), _rvAe(a, 1), RV('{${a == 1 ? '' : a}e/2}', a * e / 2)],
          '{k/n}을 x, {1/n}을 dx로 보면 ${a == 1 ? '' : a}∫_{0}{1} eˣdx = ${fyo(t)}');
    case 3:
      final a = rnd(r, 1, 6), k = rnd(r, 1, 3);
      return numQ('곡선 y = {$a/x}와 x축 및 두 직선 x = 1, x = ${fro(kePow(1, k))} 둘러싸인 부분의 넓이는?', a * k,
          'x > 0에서 {$a/x} > 0이라 넓이는 ∫_{1}{${kePow(1, k)}} {$a/x}dx = $a(ln ${kePow(1, k)} − 0) = ${fyo('${a * k}')}');
    default:
      final a = rnd(r, 1, 6);
      if (r.nextBool()) {
        return numQ('0 ≤ x ≤ 2π에서 곡선 y = ${fwa(coefOf(a, 'sin x'))} x축으로 둘러싸인 부분의 넓이는?', 4 * a,
            'π ≤ x ≤ 2π에서는 x축 아래라 부호를 바꿔요. ∫_{0}{π} ${coefOf(a, 'sin x')} dx = ${fga(2 * a)} 두 번이라 ${fyo('${4 * a}')}');
      }
      return numQ('0 ≤ x ≤ π에서 곡선 y = ${fwa(coefOf(a, 'cos x'))} x축 및 직선 x = π로 둘러싸인 부분의 넓이는?', 2 * a,
          '0 ≤ x ≤ {π/2}에서 $a, {π/2} ≤ x ≤ π에서도 넓이 ${fyo(a)}(x축 아래는 부호를 바꿔요). 합은 ${fyo('${2 * a}')}');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 9);
      return valChoice(r, '$kLimN ∑_{k=1}{n} {${a == 1 ? '1' : a}/n + k}의 값은?', rvLn(a, 2), [rvLn(a, 3), rvInt(a), rvFr(Fr(a, 2)), rvLn(a + 1, 2), rvInt(0)],
          '{${a == 1 ? '1' : a}/n + k} = {${a == 1 ? '1' : a}/1 + {k/n}} × {1/n}로 보면 ${a == 1 ? '' : a}∫_{0}{1} {1/1 + x}dx = ${a == 1 ? '' : a}ln 2예요.');
    case 1:
      final a = rnd(r, 1, 9);
      return numQ('$kLimN ∑_{k=1}{n} {${a == 1 ? '' : a}π/n}sin {kπ/n}의 값은?', 2 * a,
          '{kπ/n}을 x, {π/n}을 dx로 보면 구간은 [0, π]예요. ${a == 1 ? '' : a}∫_{0}{π} sin x dx = ${a == 1 ? '' : '$a × '}2 = ${fyo('${2 * a}')}');
    case 2:
      final a = rnd(r, 1, 9);
      return numQ('곡선 y = ${fwa(coefOf(a, 'ln x'))} x축 및 직선 x = e로 둘러싸인 부분의 넓이는?', a,
          '1 ≤ x ≤ e에서 ln x ≥ 0이에요. 부분적분으로 ∫ln x dx = xln x − x + C이고 1부터 e까지의 값 차는 1이라 넓이는 ${a == 1 ? '1이에요' : '$a × 1 = ${fyo('$a')}'}');
    case 3:
      final c = rnd(r, 1, 6);
      final ce = c == 1 ? 'e' : '${c}e';
      final t = '{${3 * c} − $ce/2}';
      return valChoice(r, '곡선 y = $ceˣ와 두 점 (0, $c), (1, $ce)를 잇는 선분으로 둘러싸인 부분의 넓이는?', RV(t, c * (3 - e) / 2),
          [RV('$ce − $c', c * (e - 1)), RV('{$ce + $c/2}', c * (e + 1) / 2), RV('{$ce − ${2 * c}/2}', c * (e - 2) / 2), RV('{${3 * c} − $ce/4}', c * (3 - e) / 4), RV('${3 * c} − $ce', c * (3 - e))],
          '아래로 볼록한 곡선이라 선분이 위에 있어요. 선분 아래 사다리꼴 넓이 {$c + $ce/2}에서 ∫_{0}{1} ${c == 1 ? '' : c}eˣdx = $ce − ${feul(c)} 빼면 ${fyo(t)}');
    default:
      final k = rnd(r, 2, 5);
      final s = Fr(k * k + 1, k);
      final lead = Fr(k * k * k * k - 1, 2 * k * k);
      return valChoice(r, '곡선 y = {1/x}와 직선 y = −x + ${fro(s.text)} 둘러싸인 부분의 넓이는?', RV('${lead.text} − 2ln $k', lead.n / lead.d - 2 * log(k)),
          [RV('${lead.text} − ln $k', lead.n / lead.d - log(k)), RV('${lead.text} + 2ln $k', lead.n / lead.d + 2 * log(k)), RV('2ln $k', 2 * log(k)), RV('${(lead * fi(2)).text} − 2ln $k', 2 * lead.n / lead.d - 2 * log(k))],
          '{1/x} = −x + ${s.text}에서 x = {1/$k}, ${fyo(k)}. 그 사이에서 직선이 위라 ∫_{{1/$k}}{$k} (−x + ${s.text} − {1/x})dx = ${s.text}($k − {1/$k}) − {1/2}(${k * k} − {1/${k * k}}) − 2ln $k = ${fyo('${lead.text} − 2ln $k')}');
  }
}

final ElemTree _h3Integ3 = manuscriptTree(
  id: '고3-적분법-03',
  title: '정적분과 급수의 합 · 넓이',
  codes: _codes3,
  summary: '구간을 n등분한 직사각형 넓이의 합의 극한이 정적분이에요: lim_{n→∞} ∑_{k=1}{n} f({k/n}){1/n} = ∫_{0}{1} f(x)dx. '
      '넓이는 |f(x)| 또는 (위 곡선 − 아래 곡선)을 적분해요.',
  stages: [
    stage('고3-적분법-03', 'check', _check, '개념 이해', 25, 'H3-IN-03-K', tidyGen(_t3Check)),
    stage('고3-적분법-03', 'compute', _c, '구분구적법 · 곡선과 x축 사이의 넓이', 45, 'H3-IN-03-C', tidyGen(_t3Calc)),
    stage('고3-적분법-03', 'compute2', _c, '로그 · 삼각 급수의 합 · 두 곡선 사이의 넓이', 60, 'H3-IN-03-D', tidyGen(_t3Deep)),
  ],
);

// ───────────────────────── 04 부피 · 속도와 거리 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('x축에 수직인 평면으로 자른 단면의 넓이가 S(x)인 입체의 부피는 ∫_{a}{b} S(x)dx이다. (단, a ≤ x ≤ b이다.)', true, '얇게 썬 조각의 부피 S(x)Δx를 모두 더한 극한이에요.'),
  ('수직선 위를 움직이는 점의 속도가 v(t)일 때, t = a에서 t = b까지 움직인 거리는 ∫_{a}{b} v(t)dt이다.', false, '움직인 거리는 ∫_{a}{b} |v(t)|dt예요. ∫ v(t)dt는 위치의 변화량이에요.'),
  ('평면 위를 움직이는 점 (x(t), y(t))가 t = a에서 t = b까지 움직인 거리는 ∫_{a}{b} √{({dx/dt})² + ({dy/dt})²}dt이다.', true, '속력을 시간에 대해 적분해요.'),
  ('곡선 y = f(x) (a ≤ x ≤ b)의 길이는 ∫_{a}{b} √{1 + {f′(x)}²}dx이다.', true, 'x = t, y = f(t)로 보면 속력이 √{1 + {f′(t)}²}예요.'),
  ('곡선 y = f(x) (a ≤ x ≤ b)의 길이는 ∫_{a}{b} {1 + f′(x)}dx이다.', false, '작은 조각의 길이는 √{(Δx)² + (Δy)²}라서 제곱근이 필요해요.'),
  ('반지름의 길이가 r인 원의 둘레는 ∫_{0}{2π} √{(−rsin t)² + (rcos t)²}dt = 2πr이다.', true, 'x = rcos t, y = rsin t로 놓으면 속력이 r이에요.'),
  ('위치가 x = cos t인 점이 t = 0에서 t = π까지 움직인 거리는 0이다.', false, '1에서 −1로 움직여 거리는 2예요. 위치의 변화량은 −2이고, 0이 되는 것은 t = 2π까지의 변화량이에요.'),
];

ElemProblem _t4Check(Random r, int i) {
  switch (i % 5) {
    case 1:
      final a = rnd(r, 1, 5), h = rnd(r, 1, 4);
      final v = Fr(a * h * h * h, 3);
      return frPick(r, '0 ≤ x ≤ $h에서 x축에 수직인 평면으로 자른 단면의 넓이가 ${coefOf(a, 'x²')}인 입체의 부피는?', v, [fi(a * h * h), Fr(a * h * h * h, 2), fi(a * h * h * h), v + fi(1)],
          '부피는 ∫_{0}{$h} ${coefOf(a, 'x²')}dx = {${a * h * h * h}/3} = ${fyo(v.text)}');
    case 2:
      final a = rnd(r, 1, 6);
      return h1Choice(r, '수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t) = ${coefOf(a, 'sin t')}일 때, t = 0에서 t = 2π까지 점 P가 움직인 거리는?', '${4 * a}',
          ['0', '${2 * a}', '${8 * a}', '$a', '${3 * a}'],
          'π < t < 2π에서는 v(t) < 0이에요. 거리는 ∫|v(t)|dt라서 ${2 * a} + ${2 * a} = ${fyo('${4 * a}')}');
    case 3:
      final rr = rnd(r, 1, 4), t = r.nextBool();
      final full = rr == 1 ? '2π' : '${2 * rr}π', half = rr == 1 ? 'π' : '$rrπ';
      return h1Ox('반지름의 길이가 $rr인 원의 둘레를 곡선의 길이 공식으로 구하면 ${t ? full : half}이다.', t,
          'x = ${coefOf(rr, 'cos t')}, y = ${coefOf(rr, 'sin t')} (0 ≤ t ≤ 2π)로 놓으면 속력이 ${fira(rr)} ∫_{0}{2π} $rr dt = ${fyo(full)}');
    case 4:
      final a = rnd(r, 1, 6), b = rnd(r, 1, 5), t = r.nextBool();
      final v = Fr(a * b * b, 2), w = fi(a * b);
      return h1Ox('수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t) = ${coefOf(a, 't')}일 때, t = 0에서 t = $b까지 점 P가 움직인 거리는 ${(t ? v : w).text}이다.', t,
          '0 ≤ t ≤ $b에서 v(t) ≥ 0이라 거리는 ∫_{0}{$b} ${coefOf(a, 't')} dt = ${fyo(v.text)}.${t ? '' : ' 시각 $b의 속도 ${fwa(numText(a * b))} 헷갈리면 안 돼요.'}');
    default:
      return _fact(r, _t4Facts);
  }
}

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 6), h = rnd(r, 1, 4);
      final v = Fr(a * h * h * h, 3);
      return frQ(r, '0 ≤ x ≤ $h에서 x축에 수직인 평면으로 자른 단면의 넓이가 ${coefOf(a, 'x²')}인 입체의 부피는?', v, [fi(a * h * h), Fr(a * h * h * h, 2), ...frNear(v)],
          '∫_{0}{$h} ${coefOf(a, 'x²')}dx = {${a * h * h * h}/3} = ${fyo(v.text)}');
    case 1:
      final a = rnd(r, 1, 5), b = rnd(r, 2, 6);
      return numQ('0 ≤ x ≤ ln $b에서 x축에 수직인 평면으로 자른 단면의 넓이가 ${coefOf(a, 'eˣ')}인 입체의 부피는?', a * (b - 1),
          '∫_{0}{ln $b} ${coefOf(a, 'eˣ')}dx = ${_co(a)}($b − 1) = ${fyo('${a * (b - 1)}')}');
    case 2:
      final b = rnd(r, 2, 9);
      return numQ('수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t) = eᵗ일 때, t = 0에서 t = ln $b까지 점 P가 움직인 거리는?', b - 1,
          'v(t) = eᵗ > 0이라 거리 = 위치의 변화량 = ∫_{0}{ln $b} eᵗdt = $b − 1 = ${fyo('${b - 1}')}');
    case 3:
      final a = rnd(r, 1, 6);
      return numQ('좌표평면 위를 움직이는 점 P의 시각 t에서의 위치 (x, y)가 x = ${coefOf(a, '(t − sin t)')}, y = ${coefOf(a, '(1 − cos t)')}일 때, t = 0에서 t = 2π까지 점 P가 움직인 거리는?', 8 * a,
          '속력은 ${_co(a)}√{(1 − cos t)² + sin²t} = ${_co(a)}√{2 − 2cos t} = ${2 * a}sin {t/2} (0 ≤ t ≤ 2π)예요. ∫_{0}{2π} ${2 * a}sin {t/2} dt = ${2 * a} × 4 = ${fyo('${8 * a}')}');
    default:
      final m = rnd(r, 2, 4);
      final b = m * m - 1;
      final v = Fr(2 * (m * m * m - 1), 3);
      return frQ(r, '0 ≤ x ≤ $b에서 곡선 y = {2/3}x√{x}의 길이는?', v, [Fr(2 * m * m * m, 3), Fr(m * m * m - 1, 3), ...frNear(v)],
          'y′ = √{x}라서 길이는 ∫_{0}{$b} √{1 + x}dx = [{2/3}(1 + x)√{1 + x}]의 값 차 = {2/3}(${m * m * m} − 1) = ${fyo(v.text)}');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 9);
      return numQ('1 ≤ x ≤ e에서 x축에 수직인 평면으로 자른 단면이 한 변의 길이가 √{${coefOf(a, 'ln x')}}인 정사각형인 입체의 부피는?', a,
          '단면의 넓이는 ${fyo(coefOf(a, 'ln x'))}. 부분적분으로 ∫_{1}{e} ln x dx = [xln x − x]의 값 차 = 1이라 부피는 ${fyo('$a')}');
    case 1:
      final a = rnd(r, 1, 8);
      return valChoice(r, '0 ≤ x ≤ π에서 x축에 수직인 평면으로 자른 단면이 한 변의 길이가 2√{${coefOf(a, 'sin x')}}인 정삼각형인 입체의 부피는?', RV('${2 * a}√{3}', 2 * a * sqrt(3)),
          [RV('$a√{3}', a * sqrt(3)), rvInt(2 * a), RV('${4 * a}√{3}', 4 * a * sqrt(3)), RV('{$a√{3}/2}', a * sqrt(3) / 2), RV('${2 * a}√{2}', 2 * a * sqrt(2))],
          '한 변이 s인 정삼각형의 넓이는 {√{3}/4}s²이라 단면은 {√{3}/4} × ${4 * a}sin x = ${a == 1 ? '' : a}√{3}sin x예요. ∫_{0}{π} sin x dx = 2라 ${fyo('${2 * a}√{3}')}');
    case 2:
      final a = rnd(r, 1, 9);
      return numQ('수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t) = ${coefOf(a, 'cos t')}일 때, t = 0에서 t = 2π까지 점 P가 움직인 거리는?', 4 * a,
          '{π/2} < t < {3π/2}에서 v(t) < 0이에요. |v(t)|를 적분하면 $a × 4 = ${fyo('${4 * a}')}');
    case 3:
      final a = rnd(r, 2, 9);
      final v = Fr(a * a - 1, 2 * a);
      return frQ(r, '0 ≤ x ≤ ln $a에서 곡선 y = {eˣ + e^{−x}/2}의 길이는?', v, [Fr(a * a + 1, 2 * a), Fr(a - 1, 1), ...frNear(v)],
          'y′ = {eˣ − e^{−x}/2}라 1 + y′² = ({eˣ + e^{−x}/2})²이에요. 길이는 ∫{eˣ + e^{−x}/2}dx = [{eˣ − e^{−x}/2}]의 값 차 = {$a − {1/$a}/2} = ${fyo(v.text)}');
    default:
      final b = rnd(r, 2, 5);
      final v = Fr(b * b * b - 1, 3) + Fr(1, 4) - Fr(1, 4 * b);
      return frQ(r, '1 ≤ x ≤ $b에서 곡선 y = {x³/3} + {1/4x}의 길이는?', v, [Fr(b * b * b - 1, 3), Fr(b * b * b - 1, 3) - Fr(1, 4) + Fr(1, 4 * b), ...frNear(v)],
          'y′ = x² − {1/4x²}라 1 + y′² = (x² + {1/4x²})²이에요. 길이는 ∫_{1}{$b} (x² + {1/4x²})dx = {${b * b * b} − 1/3} + {1/4}(1 − {1/$b}) = ${fyo(v.text)}');
  }
}

final ElemTree _h3Integ4 = manuscriptTree(
  id: '고3-적분법-04',
  title: '부피 · 속도와 거리',
  codes: _codes4,
  summary: '단면의 넓이가 S(x)인 입체의 부피는 ∫S(x)dx예요. 움직인 거리는 속력 |v(t)| 또는 √{({dx/dt})² + ({dy/dt})²}를 적분하고, '
      '곡선 y = f(x)의 길이는 ∫√{1 + {f′(x)}²}dx예요.',
  stages: [
    stage('고3-적분법-04', 'check', _check, '개념 이해', 25, 'H3-IN-04-K', tidyGen(_t4Check)),
    stage('고3-적분법-04', 'compute', _c, '단면 · 움직인 거리 · 곡선의 길이', 45, 'H3-IN-04-C', tidyGen(_t4Calc)),
    stage('고3-적분법-04', 'compute2', _c, 'ln · sin 단면 · 진동 운동 · 현수선 길이', 60, 'H3-IN-04-D', tidyGen(_t4Deep)),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h3Integ2Applied = appliedTree(
  id: '고3-적분법-응용',
  title: '여러 가지 적분법 응용',
  codes: _codesAll,
  summary: '미분 공식을 거꾸로 읽은 적분 공식, 치환 · 부분적분, 구분구적법, 넓이 · 부피 · 거리를 거꾸로 쓰거나 두 단계로 이어 써요.',
  remember: '∫{1/x}dx = ln|x| + C · ∫{f′/f}dx = ln|f| + C · ∫fg′dx = fg − ∫f′g dx · lim ∑ f({k/n}){1/n} = ∫_{0}{1} f(x)dx · 거리 = ∫|v(t)|dt',
  core: '적분은 「무엇을 미분하면 이 식이 되나」를 거꾸로 묻는 거예요. 안쪽의 도함수가 곁에 있으면 치환, 서로 다른 함수의 곱이면 부분적분을 떠올려요',
  typePrefix: 'H3-INX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: tidyGen((r, i) {
    if (i.isEven) {
      final a = rnd(r, 2, 20);
      return numQ('${integ('0', 'ln □', 'eˣ')} = ${a - 1}일 때, □ 안에 알맞은 자연수는?', a, 'e^{ln □} − 1 = □ − 1 = ${fira('${a - 1}')} □ = ${fyo('$a')}');
    }
    final a = rnd(r, 1, 9), k = rnd(r, 1, 5);
    return numQ('${integ('1', 'e^{□}', '{$a/x}')} = ${a * k}일 때, □ 안에 알맞은 자연수는?', k, '${coefOf(a, '(ln e^{□} − ln 1)')} = ${a == 1 ? '□' : '$a × □'} = ${fira('${a * k}')} □ = ${fyo('$k')}');
  }),
  reverse: tidyGen((r, i) {
    if (i.isEven) {
      final a = rnd(r, 1, 15);
      return numQ('양수 a에 대하여 ${integ('0', 'π', 'asin x')} = ${2 * a}일 때, a의 값은?', a, '∫_{0}{π} sin x dx = 2라서 2a = ${fira('${2 * a}')} a = ${fyo('$a')}');
    }
    final k = rnd(r, 2, 20);
    return numQ('곡선 y = eˣ와 x축 및 두 직선 x = 0, x = ln a로 둘러싸인 부분의 넓이가 ${k - 1}일 때, 상수 a의 값은? (단, a > 1이다.)', k,
        '넓이는 ∫_{0}{ln a} eˣdx = a − 1 = ${fira('${k - 1}')} a = ${fyo('$k')}');
  }),
  mix: tidyGen((r, i) {
    final a = rnd(r, 1, 8), b = rnd(r, 1, 6);
    return numQ('${integ('1', 'e', '{$a/x}')} + ${integ('0', 'π', '${b == 1 ? '' : b}sin x')}의 값은?', a + 2 * b, '앞은 ${coefOf(a, '(ln e − ln 1)')} = $a, 뒤는 ${b == 1 ? '' : '$b × '}2 = ${fira('${2 * b}')} 합은 ${fyo('${a + 2 * b}')}');
  }),
  twoStep: tidyGen((r, i) {
    final n = rnd(r, 2, 7), c = rnd(r, 1, 7);
    final v = Fr(c, n + 1);
    final f = coefOf(c, '(ln x)${sup(n)}');
    return frQ(r, '함수 f(x) = $f에 대하여 ${integ('1', 'e', '{f(x)/x}')}의 값은?', v, [Fr(c, n), fi(c), ...frNear(v)],
        '{f(x)/x} = {$f/x}이에요. ln x = t로 놓으면 {1/x}dx = dt, 범위 0 → 1이라 ∫_{0}{1} ${coefOf(c, 't${sup(n)}')}dt = ${fyo(v.text)}');
  }),
  speed: tidyGen((r, i) {
    if (i.isEven) {
      final p = rnd(r, 1, 9);
      final v = Fr(1, p + 1);
      return frQ(r, '$kLimN ∑_{k=1}{n} {${_pw('k', p)}/${_pw('n', p + 1)}}의 값은?', v, frNear(v), '∫_{0}{1} ${_pw('x', p)}dx = ${fyo(v.text)}');
    }
    final a = nz(r, -15, 15);
    return signedQ(r, '${integ('1', 'e', '{${numText(a)}/x}')}의 값은?', a, '${coefOf(a, '(ln e − ln 1)')} = ${fyo(numText(a))}');
  }),
);

/// 고3 「미적분Ⅱ」 3단원 「여러 가지 적분법」.
final ElemUnit unitH3Integ2 = ElemUnit(
  id: 'h3-integ2',
  grade: 12,
  term: 2,
  title: '여러 가지 적분법',
  achievementCodes: _codesAll,
  trees: [_h3Integ1, _h3Integ2, _h3Integ3, _h3Integ4],
  applied: _h3Integ2Applied,
);
