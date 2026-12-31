/// 고2 2학기 「적분」 (고2 과정 grade 11, 2022 개정 미적분Ⅰ 세 번째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h2-integ.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리 Lv 2~4(data/advanced/h2_integ_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고2-적분-01 부정적분과 다항함수의 부정적분 (원시함수 · 적분상수 C, F′(x) = f(x), 다항함수의 부정적분, 도함수가 주어진 함수)
/// - 고2-적분-02 정적분의 뜻과 성질 (정적분 계산, 구간 나누기 · 합치기, y축에 대하여 대칭 · 원점에 대하여 대칭, 절댓값 · 구간별 함수)
/// - 고2-적분-03 정적분으로 정의된 함수 (∫_{a}{x}f(t)dt의 미분과 대입, 상수 정적분 k로 놓기, 극한과 정적분)
/// - 고2-적분-04 정적분과 넓이 (곡선과 x축, 두 곡선 사이의 넓이, 6분의 공식, 넓이가 같을 조건)
/// - 고2-적분-05 속도와 거리 (위치의 변화량과 움직인 거리, 속도 그래프의 넓이, 다시 돌아오는 시각 · 최고 높이)
///
/// 단계 key 규칙은 고2 극한 · 미분 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
/// 소단원을 늘릴 때는 트리를 [unitH2Integ.trees] 끝에 붙이기만 한다(기존 단계 id · 진도 키는 그대로).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/h2_integ_area_tips.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 미적분Ⅰ 성취기준: [12미적Ⅰ-03-01] 부정적분의 뜻, [12미적Ⅰ-03-02] 다항함수의 부정적분,
/// [12미적Ⅰ-03-03] 정적분의 뜻, [12미적Ⅰ-03-04] 부정적분과 정적분의 관계 · 다항함수의 정적분,
/// [12미적Ⅰ-03-05] 곡선으로 둘러싸인 도형의 넓이, [12미적Ⅰ-03-06] 속도와 거리.
const List<String> _codes1 = ['12미적Ⅰ-03-01', '12미적Ⅰ-03-02'];
const List<String> _codes2 = ['12미적Ⅰ-03-03', '12미적Ⅰ-03-04'];
const List<String> _codes3 = ['12미적Ⅰ-03-04'];
const List<String> _codes4 = ['12미적Ⅰ-03-05'];
const List<String> _codes5 = ['12미적Ⅰ-03-06'];
const List<String> _codesAll = [
  '12미적Ⅰ-03-01',
  '12미적Ⅰ-03-02',
  '12미적Ⅰ-03-03',
  '12미적Ⅰ-03-04',
  '12미적Ⅰ-03-05',
  '12미적Ⅰ-03-06',
];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 부정적분이 정수 계수로 떨어지는 이차식 3ax² + 2bx + c (a ≠ 0).
List<int> _niceQ(Random r) => [3 * nz(r, -2, 2), 2 * rnd(r, -3, 3), rnd(r, -5, 5)];

/// 부정적분이 정수 계수로 떨어지는 일차식 2bx + c (b ≠ 0).
List<int> _niceL(Random r) => [2 * nz(r, -3, 3), rnd(r, -6, 6)];

/// 계수가 작은 이차식 px² + qx + s (p ≠ 0).
List<int> _quad(Random r) => [nz(r, -3, 3), rnd(r, -5, 5), rnd(r, -6, 6)];

/// 계수가 작은 삼차식(최고차항 ±1 · 2 · −2 · 4).
List<int> _cubic(Random r) => [pick<int>(r, const [1, -1, 2, 4, -2]), rnd(r, -3, 3), rnd(r, -4, 4), rnd(r, -5, 5)];

/// 유리수 오답 몇 개(정답과 다른 값).
List<Fr> _frWrong(Fr v) => [-v, v + fi(1), v - fi(1), v * fi(2), v + Fr(1, 2), v - Fr(1, 3)];

/// 정적분 값 풀이 글: F(x) = …라 F(b) − F(a) = ….
String _defWhy(List<int> c, int a, int b, [String v = 'x']) {
  final fa = antiAt(c, a), fb = antiAt(c, b);
  final F = frPoly([...antiCoef(c), fi(0)], v);
  return '한 부정적분은 F($v) = ${fira(F)} 값은 F(${numText(b)}) − F(${numText(a)}) = ${fb.text} − ${par0(fa)} = ${fyo((fb - fa).text)}';
}

// ───────────────────────── 01 부정적분 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('함수 F(x)의 도함수가 f(x)일 때, F(x)를 f(x)의 부정적분이라 한다.', true, 'F′(x) = f(x)이면 F(x)를 f(x)의 부정적분(원시함수)이라고 해요. 미분을 거꾸로 하는 셈이에요.'),
  ('함수 f(x)의 부정적분은 오직 하나뿐이다.', false, '상수를 더해도 도함수는 같아서 부정적분은 무수히 많아요. 그래서 F(x) + C처럼 적분상수 C를 붙여요.'),
  ('F(x)와 G(x)가 모두 f(x)의 부정적분이면 F(x) − G(x)는 상수이다.', true, '{F(x) − G(x)}′ = f(x) − f(x) = 0이라 F(x) − G(x)는 상수예요.'),
  ('∫f(x)dx = F(x) + C에서 C를 적분상수라 한다.', true, '부정적분끼리는 상수만큼 차이 나요. 그 상수를 C로 적고 적분상수라고 불러요.'),
  ('{d/dx}∫f(x)dx = f(x)이다.', true, '부정적분을 구한 뒤 미분하면 원래 함수로 돌아와요. 적분상수는 미분하면 0이에요.'),
  ('∫{d/dx}f(x)dx = f(x)이다.', false, '미분한 뒤 적분하면 상수가 사라졌다가 다시 붙어요. 그래서 f(x) + C예요.'),
  ('∫{d/dx}f(x)dx = f(x) + C이다.', true, '먼저 미분하면 상수항이 사라지고, 다시 적분하면 적분상수 C가 붙어요.'),
  ('n이 자연수일 때 ∫xⁿdx = {1/n + 1}xⁿ⁺¹ + C이다.', true, '{1/n + 1}xⁿ⁺¹을 미분하면 xⁿ이 돼요. 지수는 하나 올리고 그 수로 나눠요.'),
  ('n이 자연수일 때 ∫xⁿdx = nxⁿ⁻¹ + C이다.', false, 'nxⁿ⁻¹은 xⁿ의 도함수예요. 적분은 지수를 하나 올리고 그 수로 나눠서 {1/n + 1}xⁿ⁺¹ + C예요.'),
  ('k가 상수일 때 ∫k dx = kx + C이다.', true, 'kx를 미분하면 k예요. 그래서 상수 k의 부정적분은 kx + C예요.'),
  ('∫{f(x) + g(x)}dx = ∫f(x)dx + ∫g(x)dx이다.', true, '합의 미분은 미분의 합이라 적분도 항마다 따로 해서 더할 수 있어요.'),
  ('∫f(x)g(x)dx = ∫f(x)dx × ∫g(x)dx이다.', false, '곱의 적분은 적분의 곱이 아니에요. 곱은 먼저 전개한 뒤 항마다 적분해요.'),
  ('k가 0이 아닌 상수일 때 ∫kf(x)dx = k∫f(x)dx이다.', true, '실수배는 적분 기호 밖으로 꺼낼 수 있어요. 미분에서 {kF(x)}′ = kF′(x)인 것과 같아요.'),
  ('같은 한 구간에서 정의된 함수 f(x)의 두 부정적분 그래프는 한 그래프를 y축 방향으로 평행이동하면 겹친다.', true, '한 구간에서 두 부정적분의 차를 미분하면 0이라 차는 상수예요. 따라서 두 그래프는 y축 방향으로 평행이동하면 겹쳐요.'),
  ('∫0 dx = 0이다.', false, '미분해서 0이 되는 함수는 모든 상수예요. 그래서 ∫0 dx = C예요.'),
  ('∫x dx = x² + C이다.', false, 'x²을 미분하면 2x라서 아니에요. 지수를 하나 올리고 2로 나눠 ∫x dx = {1/2}x² + C예요.'),
  ('∫3x² dx = 6x + C이다.', false, '6x는 3x²의 도함수예요. 적분하면 지수를 하나 올리고 3으로 나눠 x³ + C예요.'),
  ('부정적분을 구할 때 적분상수 C는 생략해도 된다.', false, 'C를 빼면 부정적분 중 하나만 쓴 셈이라 모든 부정적분을 나타내지 못해요. 부정적분에는 꼭 C를 붙여요.'),
  ('∫{f(x) − g(x)}dx = ∫f(x)dx + ∫g(x)dx이다.', false, '차의 적분은 적분의 차예요. ∫f(x)dx − ∫g(x)dx가 맞아요.'),
  ('F′(x) = f(x)이고 F(0) = 0이면 F(x)는 f(x)의 부정적분이 아니다.', false, 'F(0)의 값과 상관없이 F′(x) = f(x)이면 F(x)는 f(x)의 부정적분이에요.'),
];

/// F(x) = …는 f(x) = …의 부정적분 중 하나이다.
ElemProblem _antiOx(Random r) {
  final c = r.nextBool() ? _niceQ(r) : _niceL(r);
  final k = rnd(r, -6, 6);
  final good = antiInt(c, k);
  final truth = r.nextBool();
  final shown = [...good];
  if (!truth) {
    final j = r.nextInt(shown.length - 1);
    shown[j] += pick<int>(r, const [1, -1, 2]);
  }
  final d = polyD(shown);
  return h1Ox('${fen('함수 F(x) = ${poly(shown)}')} 함수 f(x) = ${poly(c)}의 부정적분 중 하나이다.', truth,
      'F′(x) = ${poly(d)}${truth ? '${fnBatchim(poly(d)) ? '이라' : '라'} f(x)와 같아요. 그래서 부정적분이에요.' : '${fnBatchim(poly(d)) ? '이라' : '라'} f(x)와 달라요. 바른 부정적분은 ${poly(good.sublist(0, good.length - 1)..add(0))} + C 꼴이에요.'}');
}

/// ∫(…)dx = …이다.
ElemProblem _indefOx(Random r) {
  while (true) {
    final c = _quad(r);
    if (c[0] % 3 == 0) continue;
    final truth = r.nextBool();
    final co = antiCoef(c);
    final shown = truth ? frPoly([...co, fi(0)]) : frPoly([fi(c[0]), ...co.sublist(1), fi(0)]);
    return h1Ox('${indef(poly(c))} = $shown + C이다.', truth,
        truth
            ? '항마다 지수를 하나 올리고 그 수로 나눠요. ${poly([c[0], 0, 0])}의 부정적분은 ${frPoly([co[0], fi(0), fi(0), fi(0)])}이라 맞아요.'
            : '${poly([c[0], 0, 0])}의 부정적분은 지수 3으로 나눈 ${fyo(frPoly([co[0], fi(0), fi(0), fi(0)]))}. 바른 답은 ${fyo(antiText(c))}.');
  }
}

/// ∫(…)dx를 구한 것은?
ElemProblem _indefChoice(Random r) {
  while (true) {
    final c = _quad(r);
    if (c[0] % 3 == 0 || c[1] == 0 || c[2] == 0) continue;
    final co = antiCoef(c);
    final ans = antiText(c);
    final wrong = <String>[
      '${frPoly([fi(c[0]), ...co.sublist(1), fi(0)])} + C',
      '${poly(polyD(c))} + C',
      '${frPoly([co[0], co[1] * fi(2), co[2], fi(0)])} + C',
      '${frPoly([co[0], -co[1], co[2], fi(0)])} + C',
      '${frPoly([co[0] * fi(3), co[1] * fi(2), co[2], fi(0)])} + C',
    ];
    return h1Choice(r, '${feul(indef(poly(c)))} 구한 것은? (단, C는 적분상수이다.)', ans, wrong,
        '항마다 지수를 하나 올리고 그 수로 나눠요. ${poly([c[0], 0, 0])} → ${frPoly([co[0], fi(0), fi(0), fi(0)])}, ${poly([c[1], 0])} → ${frPoly([co[1], fi(0), fi(0)])}, '
        '${numText(c[2])} → ${fira(poly([c[2], 0]))} ${fyo(ans)}');
  }
}

/// F′(x) = f(x), F(0) = k일 때 F(a).
ElemProblem _fValChoice(Random r) {
  final c = _niceQ(r);
  final k = rnd(r, -5, 5), a = nz(r, -2, 2);
  final F = antiInt(c, k);
  final v = polyAt(F, a);
  return intChoice(r, '함수 f(x) = ${poly(c)}의 부정적분 F(x)에 대하여 F(0) = ${numText(k)}일 때, F(${numText(a)})의 값은?', v,
      'F(x) = ${poly(F.sublist(0, F.length - 1)..add(0))} + C이고 F(0) = C = ${fira(numText(k))} F(x) = ${fyo(poly(F))}. F(${numText(a)}) = ${fyo(numText(v))}.',
      extra: [polyAt(antiInt(c), a), v - 2 * k]);
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _antiOx(r),
      2 => _indefOx(r),
      3 => _indefChoice(r),
      _ => _fValChoice(r),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final c = _niceQ(r);
      final k = rnd(r, -6, 6), a = nz(r, -3, 3);
      final F = antiInt(c, k);
      return signedQ(r, '함수 f(x) = ${poly(c)}의 한 부정적분 F(x)에 대하여 F(0) = ${numText(k)}일 때, F(${numText(a)})의 값은?', polyAt(F, a),
          '∫(${poly(c)})dx = ${poly(F.sublist(0, F.length - 1)..add(0))} + C이고 F(0) = ${fira(numText(k))} C = ${fyo(numText(k))}. F(${numText(a)}) = ${fyo(numText(polyAt(F, a)))}.');
    case 1:
      final c = _quad(r);
      final co = antiCoef(c);
      final s = co[0] + co[1] + co[2];
      return frOrSigned(r, '${indef(poly(c))} = ax³ + bx² + cx + C일 때, 상수 a, b, c에 대하여 a + b + c의 값은? (단, C는 적분상수이다.)', s, _frWrong(s),
          '항마다 적분하면 ${fira(antiText(c))} a = ${co[0].text}, b = ${co[1].text}, c = ${fyo(co[2].text)}. a + b + c = ${fyo(s.text)}.');
    case 2:
      final p = rnd(r, -3, 3), q = rnd(r, -3, 3), k = rnd(r, -4, 4), a = nz(r, -3, 3);
      final c = polyMul([1, -p], [1, -q]);
      final v = antiAt(c, a) + fi(k);
      return frOrSigned(r, '함수 F(x) = ∫${xf(p)}${xf(q)}dx에 대하여 F(0) = ${numText(k)}일 때, F(${numText(a)})의 값은?', v, _frWrong(v),
          '먼저 전개하면 ${xf(p)}${xf(q)} = ${fyo(poly(c))}. F(x) = ${frPoly([...antiCoef(c), fi(0)])} + ${fira('C')} F(0) = ${fira(numText(k))} C = ${fyo(numText(k))}. '
          'F(${numText(a)}) = ${fyo(v.text)}.');
    default:
      final c = r.nextBool() ? _niceQ(r) : _niceL(r);
      final k = rnd(r, -6, 6), a = nz(r, -3, 3);
      final F = antiInt(c, k);
      return signedQ(r, '함수 f(x)에 대하여 f′(x) = ${poly(c)}이고 f(0) = ${numText(k)}일 때, f(${numText(a)})의 값은?', polyAt(F, a),
          'f(x) = ∫f′(x)dx = ${poly(F.sublist(0, F.length - 1)..add(0))} + C예요. f(0) = ${fira(numText(k))} f(x) = ${fyo(poly(F))}. f(${numText(a)}) = ${fyo(numText(polyAt(F, a)))}.');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final c = _niceQ(r);
      final p = rnd(r, -2, 2), b = pick<int>(r, [for (var v = -3; v <= 3; v++) if (v != p) v]);
      final base = antiInt(c);
      final q = rnd(r, -6, 6);
      final k = q - polyAt(base, p);
      final F = antiInt(c, k);
      return signedQ(r, '곡선 y = f(x) 위의 점 (x, f(x))에서의 접선의 기울기가 ${poly(c)}이고 곡선 y = f(x)가 점 ${feul(pt(p, q))} 지날 때, f(${numText(b)})의 값은?', polyAt(F, b),
          '접선의 기울기가 f′(x)라서 f(x) = ∫(${poly(c)})dx = ${poly(base.sublist(0, base.length - 1)..add(0))} + C예요. f(${numText(p)}) = ${fira(numText(q))} C = ${fyo(numText(k))}. '
          'f(${numText(b)}) = ${fyo(numText(polyAt(F, b)))}.');
    case 1:
      final a = rnd(r, -3, 3), b = rnd(r, -5, 5);
      final p = b, q = 3 + 2 * a + b;
      final v = 12 + 4 * a + b;
      return signedQ(r, '다항함수 f(x)에 대하여 ∫f(x)dx = x³ + ax² + bx + C이고 f(0) = ${numText(p)}, f(1) = ${numText(q)}일 때, f(2)의 값은? (단, a, b, C는 상수이다.)', v,
          '양변을 미분하면 f(x) = 3x² + 2ax + b예요. f(0) = b = ${fira(numText(p))} f(1) = 3 + 2a${tail(b)} = ${numText(q)}에서 a = ${fyo(numText(a))}. '
          'f(2) = 12 + 4 × ${par(a)}${tail(b)} = ${fyo(numText(v))}.');
    case 2:
      final al = pick<int>(r, const [2, -2, 4, -4]), be = rnd(r, -3, 3), k = rnd(r, -5, 5), n = nz(r, -3, 3);
      final f = [-3 * al ~/ 2, -2 * be, k];
      final v = polyAt(f, n);
      return signedQ(r, '다항함수 f(x)의 한 부정적분 F(x)가 모든 실수 x에 대하여 F(x) = ${feul('xf(x)${sTail(poly([al, be, 0, 0]))}')} 만족시키고 f(0) = ${numText(k)}일 때, f(${numText(n)})의 값은?', v,
          '양변을 미분하면 f(x) = f(x) + ${fira('xf′(x)${sTail(poly([3 * al, 2 * be, 0]))}')} xf′(x) = ${fyo(poly([-3 * al, -2 * be, 0]))}. 그래서 f′(x) = ${fira(poly([-3 * al, -2 * be]))} '
          'f(x) = ${poly([-3 * al ~/ 2, -2 * be, 0])} + C, f(0) = ${fira(numText(k))} f(${numText(n)}) = ${fyo(numText(v))}.');
    default:
      final m = rnd(r, -1, 2), s0 = m - rnd(r, 1, 2), b = m + rnd(r, 1, 3);
      final u = nz(r, -2, 2), w = rnd(r, -3, 3);
      final left = [2 * u, w];
      final right = r.nextBool() ? [rnd(r, -4, 4)] : [2 * nz(r, -2, 2), rnd(r, -3, 3)];
      final k = rnd(r, -5, 5);
      final fm = Fr(k) + defInt(left, s0, m);
      final v = fm + defInt(right, m, b);
      return frOrSigned(r, '모든 실수 x에서 연속인 함수 f(x)에 대하여 x < ${numText(m)}에서 f′(x) = ${poly(left)}, x > ${numText(m)}에서 f′(x) = ${poly(right)}이고 f(${numText(s0)}) = ${numText(k)}일 때, f(${numText(b)})의 값은?', v, _frWrong(v),
          '구간마다 적분해서 이어 붙여요. f(${numText(m)}) = f(${numText(s0)}) + ${defiP(s0, m, left)} = ${numText(k)} + ${par0(defInt(left, s0, m))} = ${fyo(fm.text)}. '
          '연속이라 이 값에서 이어지고, f(${numText(b)}) = f(${numText(m)}) + ${defiP(m, b, right)} = ${fm.text} + ${par0(defInt(right, m, b))} = ${fyo(v.text)}.');
  }
}

/// 음수 유리수는 괄호로.
String par0(Fr v) => v.sign < 0 ? '(${v.text})' : v.text;

final ElemTree _h2Integ1 = manuscriptTree(
  id: '고2-적분-01',
  title: '부정적분과 다항함수의 부정적분',
  codes: _codes1,
  summary: '한 구간에서 F′(x) = f(x)일 때 F(x)를 f(x)의 부정적분이라 하고 ∫f(x)dx = F(x) + C로 써요. '
      '다항함수는 항마다 지수를 하나 올리고 그 수로 나눠 적분해요. 적분상수 C는 조건(함숫값)으로 정해요.',
  stages: [
    stage('고2-적분-01', 'check', _check, '개념 이해', 25, 'H2-IN-01-K', _t1Check),
    stage('고2-적분-01', 'compute', _c, '다항함수의 부정적분 · 적분상수 정하기', 45, 'H2-IN-01-C', _t1Calc),
    stage('고2-적분-01', 'compute2', _c, '도함수가 주어진 함수 · 부정적분의 관계식 · 구간별 도함수', 60, 'H2-IN-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 정적분의 뜻과 성질 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('f(x)의 한 부정적분을 F(x)라 할 때 ∫_{a}{b}f(x)dx = F(b) − F(a)이다.', true, '정적분은 부정적분의 위끝 값에서 아래끝 값을 뺀 것이에요.'),
  ('정적분 ∫_{a}{b}f(x)dx의 값은 어떤 부정적분을 고르느냐에 따라 달라진다.', false, 'F(x) + C를 써도 {F(b) + C} − {F(a) + C}에서 C가 지워져요. 값은 늘 같아요.'),
  ('∫_{a}{a}f(x)dx = 0이다.', true, '위끝과 아래끝이 같으면 F(a) − F(a) = 0이에요.'),
  ('∫_{a}{b}f(x)dx = ∫_{b}{a}f(x)dx이다.', false, '위끝과 아래끝을 바꾸면 부호가 바뀌어요. ∫_{b}{a}f(x)dx = −∫_{a}{b}f(x)dx예요.'),
  ('∫_{b}{a}f(x)dx = −∫_{a}{b}f(x)dx이다.', true, 'F(a) − F(b) = −{F(b) − F(a)}라서 부호만 바뀌어요.'),
  ('세 실수 a, b, c의 대소에 관계없이 ∫_{a}{c}f(x)dx + ∫_{c}{b}f(x)dx = ∫_{a}{b}f(x)dx이다.', true, '{F(c) − F(a)} + {F(b) − F(c)} = F(b) − F(a)라서 c가 어디에 있든 성립해요.'),
  ('함수 y = f(x)의 그래프가 y축에 대하여 대칭이면 ∫_{−a}{a}f(x)dx = 2∫_{0}{a}f(x)dx이다.', true, '왼쪽 절반과 오른쪽 절반의 값이 같아서 오른쪽 절반의 2배예요.'),
  ('함수 y = f(x)의 그래프가 원점에 대하여 대칭이면 ∫_{−a}{a}f(x)dx = 0이다.', true, '왼쪽 절반과 오른쪽 절반의 값이 부호만 반대라서 더하면 0이에요.'),
  ('함수 y = f(x)의 그래프가 y축에 대하여 대칭이면 ∫_{−a}{a}f(x)dx = 0이다.', false, 'y축에 대하여 대칭이면 양쪽 값이 같아서 2∫_{0}{a}f(x)dx예요. 0이 되는 것은 원점에 대하여 대칭일 때예요.'),
  ('a가 0이 아닌 상수일 때 ∫_{−a}{a}x³dx = 2∫_{0}{a}x³dx이다.', false, 'y = x³의 그래프는 원점에 대하여 대칭이라 ∫_{−a}{a}x³dx = 0이에요. 2∫_{0}{a}x³dx = {a⁴/2}는 0이 아니에요.'),
  ('∫_{a}{b}f(x)dx = ∫_{a}{b}f(t)dt이다.', true, '정적분의 값은 적분 변수의 문자와 관계없어요. x 대신 t를 써도 같은 값이에요.'),
  ('정적분 ∫_{a}{b}f(x)dx의 값은 항상 0 이상이다.', false, '∫_{0}{1}(−1)dx = −1처럼 음수가 될 수 있어요. 넓이와 달리 부호가 있어요.'),
  ('∫_{a}{b}{f(x) + g(x)}dx = ∫_{a}{b}f(x)dx + ∫_{a}{b}g(x)dx이다.', true, '합의 정적분은 정적분의 합이에요. 부정적분의 성질에서 바로 나와요.'),
  ('∫_{a}{b}f(x)g(x)dx = ∫_{a}{b}f(x)dx × ∫_{a}{b}g(x)dx이다.', false, '∫_{0}{1}x × x dx = {1/3}이지만 ∫_{0}{1}x dx × ∫_{0}{1}x dx = {1/4}이에요. 곱은 전개한 뒤 적분해요.'),
  ('a, b가 상수일 때 정적분 ∫_{a}{b}f(x)dx는 x에 대한 함수이다.', false, '위끝 · 아래끝이 상수이면 정적분은 하나의 수(상수)예요. x는 적분 변수일 뿐이에요.'),
  ('∫_{a}{b}|f(x)|dx = |∫_{a}{b}f(x)dx|가 항상 성립한다.', false, '∫_{−1}{1}|x|dx = 1이지만 |∫_{−1}{1}x dx| = 0이에요. 절댓값은 구간을 나눠 적분해요.'),
];

/// 홀수 차 항과 짝수 차 항이 섞인 삼차식.
List<int> _mixCubic(Random r) => [nz(r, -3, 3), 3 * rnd(r, -2, 2), rnd(r, -4, 4), rnd(r, -4, 4)];

ElemProblem _defOx(Random r) {
  final c = r.nextBool() ? _quad(r) : _cubic(r);
  final (a, b) = twoDistinct(r, -2, 3);
  final v = defInt(c, a, b);
  final truth = r.nextBool();
  final shown = truth ? v : pick(r, [v + fi(1), v - fi(1), -v == v ? v + fi(2) : -v, v + Fr(1, 3)]);
  return h1Ox('${defiP(a, b, c)} = ${shown.text}이다.', truth, '${_defWhy(c, a, b)}.');
}

ElemProblem _symOx(Random r) {
  final c = _mixCubic(r);
  final a = rnd(r, 1, 3);
  final v = defInt(c, -a, a);
  final even = [0, c[1], 0, c[3]];
  final truth = r.nextBool();
  final shown = truth ? v : (r.nextBool() ? fi(2) * defInt(c, 0, a) : (v.isZero ? fi(1) : fi(0)));
  final s = shown == v ? v + Fr(2, 3) : shown;
  return h1Ox('${defiP(-a, a, c)} = ${(truth ? v : s).text}이다.', truth,
      '홀수 차 항은 원점에 대하여 대칭이라 지워지고, 짝수 차 항만 2배가 돼요. 2${defiP(0, a, even)} = ${fyo(v.text)}.');
}

ElemProblem _defChoice(Random r) {
  final c = _quad(r);
  final (a, b) = twoDistinct(r, -2, 3);
  final v = defInt(c, a, b);
  return frChoice(r, '${defiP(a, b, c)}의 값은?', v, [-v, antiAt(c, b), v + fi(1), v * fi(2), v - fi(2)], '${_defWhy(c, a, b)}.');
}

/// 두 정적분의 합과 같은 것 고르기.
ElemProblem _joinChoice(Random r) {
  while (true) {
    final c = _niceQ(r);
    final v3 = pickDistinct(r, 3, -2, 3)..shuffle(r);
    final a = v3[0], m = v3[1], b = v3[2];
    final f = poly(c);
    final val = defInt(c, a, b);
    final cand = <(String, Fr)>[
      (defi(m, a, f), defInt(c, m, a)),
      (defi(b, a, f), defInt(c, b, a)),
      (defi(a, m, f), defInt(c, a, m)),
      (defi(m, b, f), defInt(c, m, b)),
      ('2${defi(a, b, f)}', fi(2) * val),
    ];
    final wrong = [for (final (t, v) in cand) if (v != val) t];
    if (wrong.length < 4 || val.isZero) continue;
    return h1Choice(r, '${defi(a, m, f)} + ${defi(m, b, f)}의 값과 같은 것은?', defi(a, b, f), wrong,
        '구간 [${numText(a)}, ${numText(m)}]과 [${numText(m)}, ${numText(b)}]를 이어 붙이면 아래끝 ${numText(a)}에서 위끝 ${numText(b)}까지예요. '
        '그래서 ${fwa(defi(a, b, f))} 같고, 값은 ${fyo(val.text)}.');
  }
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _defOx(r),
      2 => _symOx(r),
      3 => _defChoice(r),
      _ => _joinChoice(r),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final c = r.nextBool() ? _quad(r) : _cubic(r);
      final (a, b) = twoDistinct(r, -2, 3);
      final v = defInt(c, a, b);
      return frOrSigned(r, '${defiP(a, b, c)}의 값은?', v, _frWrong(v), '${_defWhy(c, a, b)}.');
    case 1:
      final c = _quad(r);
      final v3 = pickDistinct(r, 3, -2, 3)..shuffle(r);
      final a = v3[0], m = v3[1], b = v3[2];
      final v = defInt(c, a, b);
      return frOrSigned(r, '${defiP(a, m, c)} + ${defiP(m, b, c)}의 값은?', v, _frWrong(v),
          '함수가 같으니 두 구간을 이어 붙여 ${fro(defiP(a, b, c))} 바꿔요. ${_defWhy(c, a, b)}.');
    case 2:
      final c = r.nextBool() ? _mixCubic(r) : [nz(r, -2, 2), rnd(r, -2, 2), 3 * rnd(r, -2, 2), rnd(r, -3, 3), rnd(r, -4, 4)];
      final a = rnd(r, 1, 3);
      final v = defInt(c, -a, a);
      final n = c.length - 1;
      final even = [for (var j = 0; j <= n; j++) (n - j).isEven ? c[j] : 0];
      return frOrSigned(r, '${defiP(-a, a, c)}의 값은?', v, _frWrong(v),
          '구간이 [−$a, $a]이라 홀수 차 항(원점에 대하여 대칭)은 0이 되고, 짝수 차 항(y축에 대하여 대칭)은 2배가 돼요. '
          '2${defiP(0, a, even)} = ${fyo(v.text)}.');
    default:
      final p = nz(r, -4, 4);
      final (a, b) = twoDistinct(r, -2, 3);
      final v = Fr(2 * p * (b * b - a * a));
      return frOrSigned(r, '${intHead(a, b)}(${lin(1, p)})²dx − ${intHead(a, b)}(${lin(1, -p)})²dx의 값은?', v, _frWrong(v),
          '구간이 같으니 한 정적분으로 묶어요. (${lin(1, p)})² − (${lin(1, -p)})² = ${fira(coefOf(4 * p, 'x'))} ${coefOf(4 * p, 'x')}의 한 부정적분 ${coefOf(2 * p, 'x²')}에 위끝 ${numText(b)}, 아래끝 ${feul(numText(a))} 넣어 빼면 '
          '${numText(2 * p)} × (${b * b} − ${a * a}) = ${fyo(v.text)}.');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      if (r.nextBool()) {
        final (a, b) = twoDistinct(r, -2, 4);
        if (b - a < 2) return _t2Deep(r, i);
        final cc = rnd(r, a + 1, b - 1);
        final v = absInt([1, -cc], a, b);
        return frOrSigned(r, '${intHead(a, b)}|${xm(cc)}|dx의 값은?', v, [defInt([1, -cc], a, b), v + fi(1), v * fi(2), v - Fr(1, 2)],
            'x = ${numText(cc)}에서 절댓값 안의 부호가 바뀌어요. ${defi(a, cc, lin(-1, cc))} + ${defi(cc, b, xm(cc))} = '
            '${Fr((cc - a) * (cc - a), 2).text} + ${Fr((b - cc) * (b - cc), 2).text} = ${fyo(v.text)}.');
      }
      final (p, q) = twoDistinct(r, -1, 3);
      final c = polyMul([1, -p], [1, -q]);
      final a = p - rnd(r, 0, 1), b = q + rnd(r, 0, 1);
      final v = absInt(c, a, b);
      return frOrSigned(r, '${intHead(a, b)}|${poly(c)}|dx의 값은?', v, [defInt(c, a, b), -defInt(c, a, b), v + fi(1), v * fi(2)],
          '${poly(c)} = ${xf(p)}${fira(xf(q))} x = ${numText(p)}, x = ${numText(q)}에서 부호가 바뀌어요. ${numText(p)} ≤ x ≤ ${numText(q)}에서는 음수라 −를 붙여 구간마다 적분해요. '
          '${a < p ? '${defiP(a, p, c)} + ' : ''}${intHead(p, q)}{−(${poly(c)})}dx${b > q ? ' + ${defiP(q, b, c)}' : ''} = ${fyo(v.text)}.');
    case 1:
      final cc = rnd(r, -1, 2);
      final c1 = [nz(r, -2, 2), rnd(r, -3, 3), rnd(r, -3, 3)];
      final m = nz(r, -3, 3);
      final c2 = [m, polyAt(c1, cc) - m * cc];
      final a = cc - rnd(r, 1, 2), b = cc + rnd(r, 1, 2);
      final v = defInt(c1, a, cc) + defInt(c2, cc, b);
      return frOrSigned(r, '함수 ${pieces('f', [(xLt(cc), poly(c1)), (xGe(cc), poly(c2))])}에 대하여 ${defi(a, b, 'f(x)')}의 값은?', v, _frWrong(v),
          'x = ${numText(cc)}에서 식이 바뀌니 구간을 나눠요. ${defiP(a, cc, c1)} + ${defiP(cc, b, c2)} = ${defInt(c1, a, cc).text} + ${par0(defInt(c2, cc, b))} = ${fyo(v.text)}.');
    case 2:
      final a = rnd(r, 1, 3), p = nz(r, -6, 8);
      if (r.nextBool()) {
        final k1 = nz(r, -3, 3), k2 = nz(r, -4, 4);
        final v = 2 * p;
        return signedQ(r, '함수 y = f(x)의 그래프가 y축에 대하여 대칭이고 ${defi(0, a, 'f(x)')} = ${numText(p)}일 때, ${intHead(-a, a)}{f(x)${termS(k1, 'x³')}${termS(k2, 'x')}}dx의 값은?', v,
            'f(x)는 y축에 대하여 대칭이라 ${defi(-a, a, 'f(x)')} = 2 × ${par(p)} = ${fyo(numText(v))}. ${poly([k1, 0, k2, 0])}의 그래프는 원점에 대하여 대칭이라 0이에요. 합은 ${fyo(numText(v))}.');
      }
      final k1 = nz(r, -3, 3), k2 = rnd(r, -4, 4);
      final v = Fr(2 * k1 * a * a * a, 3) + fi(2 * k2 * a);
      return frOrSigned(r, '함수 y = f(x)의 그래프가 원점에 대하여 대칭이고 ${defi(0, a, 'f(x)')} = ${numText(p)}일 때, ${intHead(-a, a)}{f(x)${termS(k1, 'x²')}${tail(k2)}}dx의 값은?', v, [v + fi(2 * p), v + fi(p), -v, v + fi(1)],
          'f(x)는 원점에 대하여 대칭이라 ${defi(-a, a, 'f(x)')} = 0이에요. 남은 ${fen(poly([k1, 0, k2]))} y축에 대하여 대칭이라 2${defiP(0, a, [k1, 0, k2])} = ${fyo(v.text)}.');
    default:
      final a = rnd(r, 1, 3), k = nz(r, -4, 4), p = rnd(r, -3, 3), q = rnd(r, -3, 3);
      final c = [1, k, p, q];
      final v = defInt(c, -a, a);
      return signedQ(r, '${defi(-a, a, poly([1, 0, p, q]).replaceFirst('x³', 'x³ + kx²'))} = ${v.text}일 때, 상수 k의 값은?', k,
          'x³${termS(p, 'x')}의 그래프는 원점에 대하여 대칭이라 0이에요. 남은 것은 2${defi(0, a, 'kx²${tail(q)}')} = ${fyo('${Fr(2 * a * a * a, 3).text}k${termSFr(fi(2 * q * a))}')}. '
          '${Fr(2 * a * a * a, 3).text}k${termSFr(fi(2 * q * a))} = ${fira(v.text)} k = ${fyo(numText(k))}.');
  }
}

/// 유리수 항을 부호와 함께: termSFr(Fr(3)) → ' + 3', termSFr(−{1/2}) → ' − {1/2}', 0이면 빈 글.
String termSFr(Fr v) => v.isZero ? '' : (v.sign > 0 ? ' + ${v.text}' : ' − ${(-v).text}');

/// 유리수 계수 항 글(앞 항 뒤에 붙음): termSFrV(Fr(−1, 1), 'k') → ' − k', termSFrV(Fr(1, 2), 'k') → ' + {1/2}k'.
String termSFrV(Fr v, String x) {
  if (v.isZero) return '';
  final m = v.sign > 0 ? v : -v;
  return '${v.sign > 0 ? ' + ' : ' − '}${m == fi(1) ? x : '${m.text}$x'}';
}

final ElemTree _h2Integ2 = manuscriptTree(
  id: '고2-적분-02',
  title: '정적분의 뜻과 성질',
  codes: _codes2,
  summary: '∫_{a}{b}f(x)dx = F(b) − F(a)예요. 위끝 · 아래끝을 바꾸면 부호가 바뀌고, 구간은 나누거나 이어 붙일 수 있어요. '
      '[−a, a]에서 y축에 대하여 대칭인 항은 2배, 원점에 대하여 대칭인 항은 0이 돼요.',
  stages: [
    stage('고2-적분-02', 'check', _check, '개념 이해', 25, 'H2-IN-02-K', _t2Check),
    stage('고2-적분-02', 'compute', _c, '정적분 계산 · 구간 합치기 · 대칭성', 45, 'H2-IN-02-C', _t2Calc),
    stage('고2-적분-02', 'compute2', _c, '절댓값 · 구간별 함수의 정적분 · 대칭성으로 미지수 구하기', 60, 'H2-IN-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 정적분으로 정의된 함수 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('a가 상수일 때 {d/dx}∫_{a}{x}f(t)dt = f(x)이다.', true, '∫_{a}{x}f(t)dt = F(x) − F(a)이고 F(a)는 상수라 미분하면 F′(x) = f(x)예요.'),
  ('a가 상수일 때 {d/dx}∫_{a}{x}f(t)dt = f(x) − f(a)이다.', false, 'F(x) − F(a)를 미분하면 F(a)는 상수라 사라지고 f(x)만 남아요.'),
  ('함수 g(x) = ∫_{a}{x}f(t)dt에 대하여 g(a) = 0이다.', true, '위끝과 아래끝이 같아지니 ∫_{a}{a}f(t)dt = 0이에요.'),
  ('a, b가 상수일 때 ∫_{a}{b}f(t)dt는 x에 대한 함수이다.', false, '위끝 · 아래끝이 모두 상수이면 정적분은 하나의 수예요. 그래서 k처럼 상수로 놓을 수 있어요.'),
  ('f(x) = x² + ∫_{0}{1}f(t)dt에서 ∫_{0}{1}f(t)dt는 상수이므로 k로 놓을 수 있다.', true, '위끝 · 아래끝이 상수인 정적분은 상수예요. k로 놓고 f(x) = x² + k를 다시 넣어 k를 구해요.'),
  ('a가 상수일 때 {d/dx}∫_{x}{a}f(t)dt = f(x)이다.', false, '∫_{x}{a}f(t)dt = −∫_{a}{x}f(t)dt라서 미분하면 −f(x)예요.'),
  ('lim_{h→0} {1/h}∫_{a}{a + h}f(t)dt = f(a)이다.', true, 'F(t)를 한 부정적분이라 하면 {F(a + h) − F(a)/h}의 극한이라 F′(a) = f(a)예요.'),
  ('lim_{h→0} {1/h}∫_{a}{a + h}f(t)dt = f′(a)이다.', false, '이 극한은 F′(a)이고, F′(a) = f(a)예요. f′(a)가 아니에요.'),
  ('lim_{x→a} {1/x − a}∫_{a}{x}f(t)dt = f(a)이다.', true, '{F(x) − F(a)/x − a}의 극한이라 F′(a) = f(a)예요.'),
  ('함수 g(x) = ∫_{0}{x}f(t)dt는 f(x)의 부호가 양에서 음으로 바뀌는 x에서 극대이다.', true, 'g′(x) = f(x)라서 f(x)의 부호가 양에서 음으로 바뀌는 곳이 g(x)의 극대예요.'),
  ('{d/dx}∫_{a}{x}xf(t)dt = xf(x)이다.', false, '적분 기호 안의 x는 t와 상관없는 수라 밖으로 꺼내 x∫_{a}{x}f(t)dt로 보고 곱의 미분법을 써요. 답은 ∫_{a}{x}f(t)dt + xf(x)예요.'),
  ('{d/dx}∫_{a}{x}(x − t)f(t)dt = ∫_{a}{x}f(t)dt이다.', true, 'x∫_{a}{x}f(t)dt − ∫_{a}{x}tf(t)dt로 나눠 미분하면 ∫_{a}{x}f(t)dt + xf(x) − xf(x)만 남아요.'),
  ('∫_{a}{x}f(t)dt에서 t는 적분 변수이고 x는 위끝이다.', true, '적분은 t에 대하여 하고, 그 결과는 위끝 x에 따라 정해지는 x의 함수예요.'),
  ('함수 g(x) = ∫_{1}{x}f(t)dt에 대하여 g(1)의 값은 f(1)이다.', false, 'g(1) = ∫_{1}{1}f(t)dt = 0이에요. f(1)과는 상관없어요.'),
];

ElemProblem _gOx(Random r) {
  final c = _quad(r);
  final a = rnd(r, -2, 2), b = rnd(r, -2, 3);
  final v = polyAt(c, b);
  final truth = r.nextBool();
  final shown = truth ? v : v + pick<int>(r, const [1, -1, 2, -2]);
  return h1Ox('함수 g(x) = ${defiP(a, 'x', c, 't')}에 대하여 ${dAt(b, 'g')} = ${numText(shown)}이다.', truth,
      'g′(x) = ${fira(poly(c))} ${dAt(b, 'g')} = ${fyo(numText(v))}. 아래끝 ${fwa(numText(a))} 관계없이 적분할 식의 t에 x를 넣으면 g′(x)예요.');
}

/// lim_{h→0} {1/h}∫_{a}{a + h}… 또는 lim_{x→a} {1/x − a}∫_{a}{x}…
String _limInt(int a, List<int> c, bool hForm) => hForm
    ? 'lim_{h→0} {1/h}${defiP(a, a == 0 ? 'h' : '${numText(a)} + h', c, 't')}'
    : 'lim_{x→${numText(a)}} {1/${xm(a)}}${defiP(a, 'x', c, 't')}';

ElemProblem _limOx(Random r) {
  final c = _quad(r);
  final a = rnd(r, -2, 2);
  final hForm = r.nextBool();
  final v = polyAt(c, a);
  final truth = r.nextBool();
  final shown = truth ? v : (r.nextBool() ? polyAt(polyD(c), a) : v + 1);
  final s = shown == v && !truth ? v + 2 : shown;
  return h1Ox('${_limInt(a, c, hForm)} = ${numText(s)}이다.', truth,
      'f(t) = ${poly(c, 't')}의 한 부정적분을 F(t)라 하면 이 극한은 F′(${numText(a)}) = f(${numText(a)})예요. 값은 ${fyo(numText(v))}.');
}

/// ∫_{a}{x}f(t)dt = P(x) 꼴: P(a) = 0이 되도록 상수항을 맞춘다.
(List<int>, int) _pOf(Random r, int a) {
  final p = [nz(r, -2, 2), rnd(r, -3, 3), rnd(r, -5, 5), 0];
  final s = -polyAt(p, a);
  return ([p[0], p[1], p[2], s], s);
}

ElemProblem _fFromP(Random r, {required bool choice}) {
  final a = rnd(r, -2, 2), b = rnd(r, -2, 3);
  final (P, _) = _pOf(r, a);
  final v = polyAt(polyD(P), b);
  final prompt = '함수 f(x)가 모든 실수 x에 대하여 ${defi(a, 'x', 'f(t)', 't')} = ${feul(poly(P))} 만족시킬 때, f(${numText(b)})의 값은?';
  final why = '양변을 x에 대하여 미분하면 f(x) = ${fyo(poly(polyD(P)))}. f(${numText(b)}) = ${fyo(numText(v))}.';
  return choice ? intChoice(r, prompt, v, why, extra: [polyAt(P, b)]) : signedQ(r, prompt, v, why);
}

ElemProblem _constFromP(Random r, {required bool choice}) {
  final a = nz(r, -2, 2);
  final (P, s) = _pOf(r, a);
  final head = poly([P[0], P[1], P[2], 0]);
  final prompt = '함수 f(x)가 모든 실수 x에 대하여 ${defi(a, 'x', 'f(t)', 't')} = $head + k를 만족시킬 때, 상수 k의 값은?';
  final why = '양변에 x = ${feul(numText(a))} 넣으면 왼쪽은 ${defi(a, a, 'f(t)', 't')} = 0이에요. 그래서 ${numText(polyAt(P, a) - s)} + k = 0, k = ${fyo(numText(s))}.';
  return choice ? intChoice(r, prompt, s, why) : signedQ(r, prompt, s, why);
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _gOx(r),
      2 => _limOx(r),
      3 => _fFromP(r, choice: true),
      _ => _constFromP(r, choice: true),
    };

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final c = _quad(r);
      final (a, b) = twoDistinct(r, -2, 3);
      final v = defInt(c, a, b);
      return frOrSigned(r, '함수 g(x) = ${defiP(a, 'x', c, 't')}에 대하여 g(${numText(b)})의 값은?', v, [...(_frWrong(v)), fi(polyAt(c, b))],
          'g(${numText(b)}) = ${fyo(defiP(a, b, c, 't'))}. ${_defWhy(c, a, b, 't')}.');
    case 1:
      return r.nextBool() ? _fFromP(r, choice: false) : _constFromP(r, choice: false);
    case 2:
      final c = _quad(r);
      final L = pick<int>(r, const [2, 2, 3]);
      final I = defInt(c, 0, L);
      final k = I / fi(1 - L);
      final b = rnd(r, -2, 3);
      final v = fi(polyAt(c, b)) + k;
      return frOrSigned(r, '함수 f(x)가 f(x) = ${poly(c)} + ${feul(defi(0, L, 'f(t)', 't'))} 만족시킬 때, f(${numText(b)})의 값은?', v, [...(_frWrong(v)), fi(polyAt(c, b))],
          '${defi(0, L, 'f(t)', 't')}는 상수라 k로 놓으면 f(x) = ${poly(c)} + k예요. k = ${defi(0, L, '${poly(c, 't')} + k', 't')} = ${I.text} + ${L}k에서 k = ${fyo(k.text)}. '
          'f(${numText(b)}) = ${numText(polyAt(c, b))} + ${par0(k)} = ${fyo(v.text)}.');
    default:
      final c = _quad(r);
      final a = rnd(r, -2, 2);
      final v = polyAt(c, a);
      return signedQ(r, '${_limInt(a, c, r.nextBool())}의 값은?', v,
          'f(t) = ${poly(c, 't')}의 한 부정적분을 F(t)라 하면 미분계수의 정의 꼴이라 F′(${numText(a)}) = f(${numText(a)}) = ${fyo(numText(v))}.');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = pick<int>(r, const [-2, -1, 1, 2]), k = rnd(r, -4, 4), b = rnd(r, -2, 3);
      final m = a * a * a + k * a * a;
      final v = 3 * b * b + 2 * k * b;
      return signedQ(r, '연속인 함수 f(x)와 상수 k에 대하여 모든 실수 x에서 ${defi(a, 'x', 'f(t)', 't')} = ${fga('x³ + kx²${tail(-m)}')} 성립할 때, f(${numText(b)})의 값은?', v,
          '양변에 x = ${feul(numText(a))} 넣으면 0 = ${numText(a * a * a)} + ${coefOf(a * a, 'k')}${tail(-m)}이라 k = ${fyo(numText(k))}. 양변을 미분하면 f(x) = 3x²${termS(2 * k, 'x')}, '
          'f(${numText(b)}) = ${fyo(numText(v))}.');
    case 1:
      final (p, q) = twoDistinct(r, -2, 3);
      final c = polyMul([1, -p], [1, -q]);
      final top = r.nextBool();
      final at = top ? p : q;
      final v = antiAt(c, at);
      return frOrSigned(r, '함수 g(x) = ${intHead(0, 'x')}${tf(p)}${tf(q)}dt의 ${top ? '극댓값' : '극솟값'}은?', v, [...(_frWrong(v)), antiAt(c, top ? q : p)],
          'g′(x) = ${xf(p)}${fira(xf(q))} x = ${numText(p)}에서 극대, x = ${numText(q)}에서 극소예요. ${top ? '극댓값' : '극솟값'}은 g(${numText(at)}) = ${defiP(0, at, c, 't')} = ${fyo(v.text)}.');
    case 2:
      final c = [nz(r, -3, 3), rnd(r, -4, 4), nz(r, -5, 5)];
      final (a, b) = twoDistinct(r, -2, 3);
      final v = defInt(c, a, b);
      return frOrSigned(r, '함수 g(x) = ${intHead(a, 'x')}(x − t)(${poly(c, 't')})dt에 대하여 ${dAt(b, 'g')}의 값은?', v, [...(_frWrong(v)), fi(polyAt(c, b))],
          'g(x) = x${defiP(a, 'x', c, 't')} − ${intHead(a, 'x')}t(${poly(c, 't')})dt로 나눠요. 곱의 미분법으로 g′(x) = ${defiP(a, 'x', c, 't')} + x(${poly(c)}) − x(${poly(c)}) = ${fyo(defiP(a, 'x', c, 't'))}. '
          '${dAt(b, 'g')} = ${fyo(defiP(a, b, c, 't'))}. ${_defWhy(c, a, b, 't')}.');
    default:
      final p = nz(r, -3, 3), q = pick<int>(r, const [-2, -1, 1, 3, 4]), s = rnd(r, -3, 3), b = rnd(r, -2, 2);
      final k = Fr(2 * p + 6 * s, 6 - 3 * q);
      final v = fi(p * b * b + s) + fi(q * b) * k;
      return frOrSigned(r, '함수 f(x)가 f(x) = ${feul('${coefOf(p, 'x²')}${termS(q, 'x${defi(0, 1, 'f(t)', 't')}')}${tail(s)}')} 만족시킬 때, f(${numText(b)})의 값은?', v, [...(_frWrong(v)), fi(p * b * b + s)],
          '${defi(0, 1, 'f(t)', 't')} = k로 놓으면 f(x) = ${fyo('${coefOf(p, 'x²')}${termS(q, 'kx')}${tail(s)}')}. k = ${defi(0, 1, '${coefOf(p, 't²')}${termS(q, 'kt')}${tail(s)}', 't')} = '
          '${Fr(p, 3).text}${termSFrV(Fr(q, 2), 'k')}${termSFr(fi(s))}에서 k = ${fyo(k.text)}. f(${numText(b)}) = ${fyo(v.text)}.');
  }
}

final ElemTree _h2Integ3 = manuscriptTree(
  id: '고2-적분-03',
  title: '정적분으로 정의된 함수',
  codes: _codes3,
  summary: '∫_{a}{x}f(t)dt는 x의 함수이고, 미분하면 f(x), x = a를 넣으면 0이에요. '
      '위끝 · 아래끝이 모두 상수인 정적분은 상수라 k로 놓고, lim_{h→0} {1/h}∫_{a}{a + h}f(t)dt = f(a)처럼 극한은 미분계수로 읽어요.',
  stages: [
    stage('고2-적분-03', 'check', _check, '개념 이해', 25, 'H2-IN-03-K', _t3Check),
    stage('고2-적분-03', 'compute', _c, '미분과 대입 · 상수 정적분 · 정적분과 극한', 45, 'H2-IN-03-C', _t3Calc),
    stage('고2-적분-03', 'compute2', _c, '미정계수 · 정적분으로 정의된 함수의 극값 · (x − t)가 들어간 적분', 60, 'H2-IN-03-D', _t3Deep),
  ],
);

// ───────────────────────── 04 정적분과 넓이 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('곡선 y = f(x)와 x축 및 두 직선 x = a, x = b(a < b)로 둘러싸인 부분의 넓이는 ∫_{a}{b}|f(x)|dx이다.', true, 'x축 아래에 있는 부분은 f(x) < 0이라 절댓값을 씌워야 넓이가 돼요.'),
  ('곡선 y = f(x)와 x축 및 두 직선 x = a, x = b(a < b)로 둘러싸인 부분의 넓이는 항상 ∫_{a}{b}f(x)dx이다.', false, 'f(x) < 0인 부분이 있으면 정적분은 그만큼 빼져요. 넓이는 ∫_{a}{b}|f(x)|dx예요.'),
  ('a < b이고 a ≤ x ≤ b에서 f(x) ≤ 0이면 곡선 y = f(x)와 x축 및 두 직선 x = a, x = b로 둘러싸인 부분의 넓이는 −∫_{a}{b}f(x)dx이다.', true, '정적분 값이 음수로 나오니 −를 붙여 양수로 만들어요.'),
  ('두 곡선 y = f(x), y = g(x)와 두 직선 x = a, x = b(a < b)로 둘러싸인 부분의 넓이는 ∫_{a}{b}|f(x) − g(x)|dx이다.', true, '위쪽 곡선에서 아래쪽 곡선을 뺀 길이를 쌓아 올린 것이라 차의 절댓값을 적분해요.'),
  ('두 곡선 y = f(x), y = g(x) 사이의 넓이는 어느 쪽이 위에 있든 ∫_{a}{b}{f(x) − g(x)}dx로 구한다.', false, 'g(x)가 위에 있는 구간에서는 음수가 나와요. 「위 − 아래」로 빼거나 절댓값을 씌워요.'),
  ('이차함수 y = a(x − α)(x − β)(α < β)의 그래프와 x축으로 둘러싸인 부분의 넓이는 {|a|(β − α)³/6}이다.', true, '∫_{α}{β}(x − α)(x − β)dx = −{(β − α)³/6}이라 |a|를 곱해 넓이로 바꿔요.'),
  ('이차함수 y = a(x − α)(x − β)(α < β)의 그래프와 x축으로 둘러싸인 부분의 넓이는 {|a|(β − α)³/3}이다.', false, '바른 공식은 6으로 나눠요. ∫_{α}{β}(x − α)(x − β)dx = −{(β − α)³/6}이에요.'),
  ('곡선 y = x²과 직선 y = 4로 둘러싸인 부분의 넓이는 {32/3}이다.', true, '교점은 x = −2, 2라서 ∫_{−2}{2}(4 − x²)dx = 16 − {16/3} = {32/3}이에요.'),
  ('a < b일 때 ∫_{a}{b}f(x)dx = 0이면 곡선 y = f(x)와 x축 사이의 넓이도 0이다.', false, 'x축 위쪽 넓이와 아래쪽 넓이가 같아서 정적분이 0이 될 수 있어요. 넓이는 0이 아니에요.'),
  ('a < b이고 곡선 y = f(x)가 구간에서 x축과 만날 때 ∫_{a}{b}f(x)dx = 0이면 x축 위쪽 부분의 넓이와 아래쪽 부분의 넓이가 같다.', true, '정적분은 (위쪽 넓이) − (아래쪽 넓이)라서 0이면 두 넓이가 같아요.'),
  ('곡선 y = x³과 x축 및 두 직선 x = −1, x = 1로 둘러싸인 부분의 넓이는 0이다.', false, '정적분은 0이지만 넓이는 2∫_{0}{1}x³dx = {1/2}예요.'),
  ('포물선 y = ax² + bx + c와 직선이 x = α, x = β(α < β)에서 만날 때 둘로 둘러싸인 부분의 넓이는 {|a|(β − α)³/6}이다.', true, '(포물선) − (직선)은 a(x − α)(x − β)라서 6분의 공식을 그대로 써요.'),
  ('넓이를 구할 때는 먼저 곡선이 x축과 만나는 점을 찾아 부호가 바뀌는 곳에서 구간을 나눈다.', true, '부호가 같은 구간끼리 적분해야 절댓값을 정확히 처리할 수 있어요.'),
  ('곡선 y = x² − 1과 x축으로 둘러싸인 부분의 넓이는 −{4/3}이다.', false, '넓이는 늘 0 이상이에요. 정적분 값 −{4/3}에 −를 붙여 {4/3}이에요.'),
];

/// y = a(x − α)(x − β) (α < β) 계수와 근.
(List<int>, int, int, int) _rootQuad(Random r) {
  final a = pick<int>(r, const [1, -1, 2, -2, 3, -1, 1]);
  final (al, be) = twoDistinct(r, -3, 3);
  return ([for (final v in polyMul([1, -al], [1, -be])) v * a], a, al, be);
}

String _sixWhy(int a, int al, int be) =>
    '곡선이 x축과 x = ${numText(al)}, x = ${feul(numText(be))} 지나요. 6분의 공식으로 넓이는 {${a.abs()} × (${numText(be)} − ${par(al)})³/6} = ${fyo(sixth(a, al, be).text)}';

ElemProblem _areaOx(Random r) {
  final (c, a, al, be) = _rootQuad(r);
  final v = sixth(a, al, be);
  final truth = r.nextBool();
  final shown = truth ? v : pick(r, [v * fi(2), -v, v + fi(1)]);
  return h1Ox('곡선 ${fwa(yDef(c))} x축으로 둘러싸인 부분의 넓이는 ${shown.text}이다.', truth, '${_sixWhy(a, al, be)}.');
}

ElemProblem _areaChoice(Random r) {
  final (c, a, al, be) = _rootQuad(r);
  final v = sixth(a, al, be);
  return frChoice(r, '곡선 ${fwa(yDef(c))} x축으로 둘러싸인 부분의 넓이는?', v, [v * fi(2), -v, v / fi(2), v + fi(1)], '${_sixWhy(a, al, be)}.');
}

/// 포물선 y = x² + d와 직선으로 둘러싸인 넓이(교점 α, β).
ElemProblem _paraLine(Random r, {required bool choice}) {
  final (al, be) = twoDistinct(r, -3, 3);
  final d = rnd(r, -3, 3);
  final line = [al + be, -al * be + d];
  final v = sixth(1, al, be);
  final prompt = '곡선 ${fwa('y = x²${tail(d)}')} 직선 ${fro(yLineI(line[0], line[1]))} 둘러싸인 부분의 넓이는?';
  final why = 'x²${tail(d)} = ${fira(poly(line))} ${poly([1, -line[0], d - line[1]])} = ${xf(al)}${xf(be)} = 0, 교점은 x = ${numText(al)}, x = ${fyo(numText(be))}. '
      '직선이 위에 있으니 넓이는 ${intHead(al, be)}{(${poly(line)}) − (x²${tail(d)})}dx = {(${numText(be)} − ${par(al)})³/6} = ${fyo(v.text)}.';
  return choice ? frChoice(r, prompt, v, [v * fi(2), -v, v + fi(1), v / fi(2)], why) : frOrSigned(r, prompt, v, [v * fi(2), v + fi(1)], why);
}

/// 곡선과 x축 및 두 직선 x = a, x = b로 둘러싸인 넓이(부호가 바뀌는 곳 포함).
ElemProblem _absArea(Random r, {required bool choice}) {
  while (true) {
    final (c, _, al, be) = _rootQuad(r);
    final a = rnd(r, -3, 1), b = rnd(r, a + 2, 4);
    if (!((a < al && al < b) || (a < be && be < b))) continue;
    final v = absInt(c, a, b);
    final prompt = '곡선 ${fwa(yDef(c))} x축 및 두 직선 x = ${numText(a)}, x = ${fro(numText(b))} 둘러싸인 부분의 넓이는?';
    final cuts = [a, for (final z in [al, be]) if (a < z && z < b) z, b];
    final parts = [for (var j = 0; j + 1 < cuts.length; j++) defInt(c, cuts[j], cuts[j + 1])];
    final why = '곡선은 x = ${numText(al)}, x = ${numText(be)}에서 x축과 만나 부호가 바뀌어요. 구간을 나눠 정적분의 절댓값을 더하면 '
        '${parts.map((p) => '|${p.text}|').join(' + ')} = ${fyo(v.text)}.';
    return choice ? frChoice(r, prompt, v, [defInt(c, a, b), -defInt(c, a, b), v + fi(1), v * fi(2)], why) : frOrSigned(r, prompt, v, [defInt(c, a, b), v + fi(1)], why);
  }
}

ElemProblem _t4Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t4Facts),
      1 => _areaOx(r),
      2 => _areaChoice(r),
      3 => _paraLine(r, choice: true),
      _ => _absArea(r, choice: true),
    };

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (c, a, al, be) = _rootQuad(r);
      final v = sixth(a, al, be);
      return frOrSigned(r, '곡선 ${fwa(yDef(c))} x축으로 둘러싸인 부분의 넓이는?', v, [v * fi(2), v + fi(1)], '${_sixWhy(a, al, be)}.');
    case 1:
      return _absArea(r, choice: false);
    case 2:
      return _paraLine(r, choice: false);
    default:
      final (al, be) = twoDistinct(r, -2, 3);
      final g = [-1, rnd(r, -3, 3), rnd(r, -3, 4)];
      final f = polyAdd(g, [for (final v in polyMul([1, -al], [1, -be])) 2 * v]);
      final v = sixth(2, al, be);
      return frOrSigned(r, '두 곡선 ${fwa(yDef(f))} ${fro(yDef(g))} 둘러싸인 부분의 넓이는?', v, [v * fi(2), v / fi(2), v + fi(1)],
          '두 식을 빼면 (${poly(g)}) − (${poly(f)}) = ${fira(poly([for (final w in polyMul([1, -al], [1, -be])) -2 * w]))} 교점은 x = ${numText(al)}, x = ${fyo(numText(be))}. '
          'x²의 계수 차가 2이니 6분의 공식으로 {2 × (${numText(be)} − ${par(al)})³/6} = ${fyo(v.text)}.');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final rs = pickDistinct(r, 3, -2, 3);
      final s = pick<int>(r, const [1, -1]);
      final c = [for (final v in polyMul(polyMul([1, -rs[0]], [1, -rs[1]]), [1, -rs[2]])) s * v];
      final v = absInt(c, rs[0], rs[2]);
      return frOrSigned(r, '곡선 ${fwa(yDef(c))} x축으로 둘러싸인 부분의 넓이는?', v, [defInt(c, rs[0], rs[2]), v * fi(2), v + fi(1)],
          '곡선은 x = ${numText(rs[0])}, ${numText(rs[1])}, ${numText(rs[2])}에서 x축과 만나 두 부분을 둘러싸요. 부호가 다르니 나눠서 '
          '|${defiP(rs[0], rs[1], c)}| + |${defiP(rs[1], rs[2], c)}| = |${defInt(c, rs[0], rs[1]).text}| + |${defInt(c, rs[1], rs[2]).text}| = ${fyo(v.text)}.');
    case 1:
      if (r.nextBool()) {
        final p = pick<int>(r, const [2, 4, 6]), s = pick<int>(r, const [1, -1]);
        final k = 3 * p ~/ 2;
        return numQ('곡선 ${fwa(yDef([s, -s * p, 0]))} x축 및 직선 x = k로 둘러싸인 두 부분의 넓이가 같을 때, 상수 k의 값은? (단, k > $p)', k,
            '두 부분의 넓이가 같으면 x축 위쪽과 아래쪽이 지워져 ${defiP(0, 'k', [s, -s * p, 0])} = 0이에요. ${s > 0 ? '' : '−'}({k³/3} − {${coefOf(p, 'k²')}/2}) = 0이라 '
            'k = {3 × $p/2} = ${fyo(numText(k))}.');
      }
      final p = rnd(r, 1, 3);
      return numQ('곡선 y = x(${xm(p)})(x − k)와 x축으로 둘러싸인 두 부분의 넓이가 같을 때, 상수 k의 값은? (단, k > $p)', 2 * p,
          '두 부분의 넓이가 같으면 ${defi(0, 'k', 'x(${xm(p)})(x − k)')} = 0이에요. 전개해 적분하면 {k⁴/4} − {($p + k)k³/3} + {${coefOf(p, 'k³')}/2} = {k³(${2 * p} − k)/12} = 0이라 '
          'k = ${fyo(numText(2 * p))}. 그래프가 점 (${numText(p)}, 0)에 대하여 대칭인 모양이에요.');
    case 2:
      final a = nz(r, -3, 3), d = rnd(r, -3, 3);
      final v = Fr(a.abs() * a * a, 3);
      return frOrSigned(r, '곡선 y = x²${tail(d)} 위의 점 ${pt(a, a * a + d)}에서의 접선과 이 곡선 및 y축으로 둘러싸인 부분의 넓이는?', v, [v * fi(2), Fr(a.abs() * a * a, 6), v + fi(1)],
          '접선은 y = ${coefOf(2 * a, 'x')}${tail(d - a * a)}이고 곡선에서 빼면 x²${termS(-2 * a, 'x')}${tail(a * a)} = ${fyo('${xf(a)}²')}. '
          '넓이는 ${intHead(a < 0 ? a : 0, a < 0 ? 0 : a)}${xf(a)}²dx = ${fyo(v.text)}.');
    default:
      final p = rnd(r, 1, 4), m = rnd(r, -p + 1, 3);
      final v = sixth(1, 0, p + m);
      return signedQ(r, '곡선 ${fwa('y = x² − ${coefOf(p, 'x')}')} 직선 y = mx로 둘러싸인 부분의 넓이가 ${v.text}일 때, 상수 m의 값은? (단, m > ${numText(-p)})',
          m,
          'x² − ${coefOf(p, 'x')} = mx에서 x = 0, x = ${fyo('$p + m')}. 넓이는 {($p + m)³/6} = ${fira(v.text)} $p + m = ${numText(p + m)}, m = ${fyo(numText(m))}.');
  }
}

final ElemTree _h2Integ4 = manuscriptTree(
  id: '고2-적분-04',
  title: '정적분과 넓이',
  codes: _codes4,
  summary: '넓이는 ∫|f(x)|dx, 두 곡선 사이는 ∫|(위) − (아래)|dx예요. 이차함수와 x축(또는 직선 · 다른 포물선)으로 둘러싸인 넓이는 6분의 공식 {|a|(β − α)³/6}으로 빨리 구하고, '
      '두 부분의 넓이가 같으면 정적분이 0이에요.',
  stages: [
    stage('고2-적분-04', 'check', _check, '개념 이해', 25, 'H2-IN-04-K', _t4Check),
    stage('고2-적분-04', 'compute', _c, '곡선과 x축 · 직선 · 두 곡선 사이의 넓이', 50, 'H2-IN-04-C', _t4Calc),
    stage('고2-적분-04', 'compute2', _c, '삼차함수의 넓이 · 넓이가 같을 조건 · 접선과 넓이 · 넓이로 미지수 구하기', 60, 'H2-IN-04-D', _t4Deep),
  ],
);

// ───────────────────────── 05 속도와 거리 ─────────────────────────

const List<_Fact> _t5Facts = [
  ('수직선 위를 움직이는 점의 속도가 v(t)일 때, 시각 t = a에서 t = b까지 위치의 변화량은 ∫_{a}{b}v(t)dt이다.', true, '위치를 미분하면 속도라서 속도를 적분하면 위치의 변화량이에요.'),
  ('수직선 위를 움직이는 점의 속도가 v(t)일 때, 시각 t = a에서 t = b까지 움직인 거리는 ∫_{a}{b}|v(t)|dt이다.', true, '거꾸로 움직인 부분도 거리에 더해야 하니 속도의 절댓값을 적분해요.'),
  ('수직선 위를 움직이는 점이 움직인 거리는 항상 위치의 변화량과 같다.', false, '되돌아오는 구간이 있으면 위치의 변화량은 줄어들지만 움직인 거리는 늘어요.'),
  ('위치의 변화량은 음수가 될 수 있다.', true, '음의 방향으로 더 많이 움직이면 위치의 변화량은 음수예요.'),
  ('움직인 거리는 음수가 될 수 있다.', false, '거리는 |v(t)|를 적분하니 늘 0 이상이에요.'),
  ('시각 t = 0에서의 위치가 x₀일 때, 시각 t = a에서의 위치는 x₀ + ∫_{0}{a}v(t)dt이다.', true, '처음 위치에 그동안의 위치의 변화량을 더하면 돼요.'),
  ('속도 v(t)의 그래프와 t축 사이의 넓이 중 t축 아래쪽 부분은 음의 방향으로 움직인 거리이다.', true, 'v(t) < 0이면 음의 방향으로 움직여요. 그 넓이만큼 거꾸로 간 거예요.'),
  ('a ≤ t ≤ b에서 v(t) ≥ 0이면 시각 t = a에서 t = b까지 움직인 거리와 위치의 변화량은 같다.', true, '방향이 바뀌지 않으니 |v(t)| = v(t)라 두 값이 같아요.'),
  ('원점을 출발한 점이 시각 t = c(c > 0)에서 다시 원점에 있으면 ∫_{0}{c}v(t)dt = 0이다.', true, '처음과 나중 위치가 같으니 위치의 변화량이 0이에요.'),
  ('점의 속도가 0인 순간에는 항상 운동 방향이 바뀐다.', false, 'v(t) = (t − 1)²처럼 0이 되었다가 다시 양수가 되면 방향은 그대로예요. 부호가 바뀌어야 방향이 바뀌어요.'),
  ('똑바로 위로 쏘아 올린 물체가 가장 높이 올라간 순간 물체의 속도는 0이다.', true, '올라가다가(v > 0) 내려오기(v < 0) 시작하는 순간이라 속도가 0이에요.'),
  ('움직인 거리는 항상 |∫_{a}{b}v(t)dt|와 같다.', false, '방향이 바뀌면 ∫|v(t)|dt가 더 커요. |∫v(t)dt|는 위치의 변화량의 크기일 뿐이에요.'),
  ('가속도를 시각 t = a에서 t = b까지 적분한 값은 그동안의 속도의 변화량이다.', true, '속도를 미분하면 가속도라서, 가속도를 적분하면 속도의 변화량이에요.'),
  ('위치의 변화량이 0이면 점은 전혀 움직이지 않았다.', false, '갔다가 같은 만큼 되돌아오면 위치의 변화량은 0이지만 움직인 거리는 0이 아니에요.'),
];

const String _lead = '수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 속도가';

/// 근이 0 이상의 정수인 속도 s(t − p)(t − q) 또는 k(t − p).
(List<int>, List<int>) _vel(Random r) {
  if (r.nextBool()) {
    final p = rnd(r, 1, 3), k = pick<int>(r, const [1, 2, 3, -1, -2]);
    return ([k, -k * p], [p]);
  }
  final (p, q) = twoDistinct(r, 0, 4);
  final s = pick<int>(r, const [1, -1, 3]);
  return ([for (final v in polyMul([1, -p], [1, -q])) s * v], [p, q]);
}

String _vText(List<int> v) => 'v(t) = ${poly(v, 't')}';

String _distWhy(List<int> v, List<int> roots, int b) {
  final cuts = [0, for (final z in roots) if (0 < z && z < b) z, b];
  final parts = [for (var j = 0; j + 1 < cuts.length; j++) defInt(v, cuts[j], cuts[j + 1])];
  return '${cuts.length > 2 ? 't = ${cuts.sublist(1, cuts.length - 1).map(numText).join(', ')}에서 속도의 부호가 바뀌어 방향이 바뀌어요. ' : ''}'
      '움직인 거리는 ${intHead(0, b)}|v(t)|dt = ${parts.map((p) => '|${p.text}|').join(' + ')} = ${fyo(absInt(v, 0, b).text)}';
}

ElemProblem _dispOx(Random r) {
  final (v, _) = _vel(r);
  final b = rnd(r, 1, 5);
  final d = defInt(v, 0, b);
  final truth = r.nextBool();
  final shown = truth ? d : pick(r, [absInt(v, 0, b) == d ? d + fi(1) : absInt(v, 0, b), d + fi(1), -d == d ? d + fi(2) : -d]);
  return h1Ox('$_lead ${_vText(v)}일 때, 시각 t = 0에서 t = $b까지 점 P의 위치의 변화량은 ${shown.text}이다.', truth,
      '위치의 변화량은 ${defiP(0, b, v, 't')} = ${fyo(d.text)}. 방향이 바뀌어도 그대로 적분해요.');
}

ElemProblem _distQ(Random r, {required bool choice}) {
  while (true) {
    final (v, roots) = _vel(r);
    final b = rnd(r, 2, 5);
    if (!roots.any((z) => 0 < z && z < b)) continue;
    final d = absInt(v, 0, b);
    final prompt = '$_lead ${_vText(v)}일 때, 시각 t = 0에서 t = $b까지 점 P가 움직인 거리는?';
    final why = '${_distWhy(v, roots, b)}.';
    return choice ? frChoice(r, prompt, d, [defInt(v, 0, b), -defInt(v, 0, b), d + fi(1), d * fi(2)], why) : frOrSigned(r, prompt, d, [defInt(v, 0, b), d + fi(1)], why);
  }
}

ElemProblem _posQ(Random r, {required bool choice}) {
  final (v, _) = _vel(r);
  final b = rnd(r, 1, 4), x0 = rnd(r, -4, 4);
  final x = fi(x0) + defInt(v, 0, b);
  final prompt = '$_lead ${_vText(v)}이고 시각 t = 0에서 점 P의 위치가 ${numText(x0)}일 때, 시각 t = $b에서 점 P의 위치는?';
  final why = '처음 위치에 위치의 변화량을 더해요. ${numText(x0)} + ${defiP(0, b, v, 't')} = ${numText(x0)} + ${par0(defInt(v, 0, b))} = ${fyo(x.text)}.';
  return choice ? frChoice(r, prompt, x, [defInt(v, 0, b), x + fi(1), -x, x - fi(2)], why) : frOrSigned(r, prompt, x, [defInt(v, 0, b), x + fi(1)], why);
}

/// 꺾은선 속도 그래프(양 끝 정수 점, 한 번 이상 t축 아래로).
List<VPt> _vGraph(Random r) {
  while (true) {
    final n = rnd(r, 3, 4);
    final ts = [0, ...pickDistinct(r, n, 1, 6)];
    final pts = [for (var j = 0; j < ts.length; j++) (ts[j], j == 0 ? rnd(r, 0, 3) : rnd(r, -3, 3))];
    if (!pts.any((p) => p.$2 < 0) || !pts.any((p) => p.$2 > 0)) continue;
    return pts;
  }
}

ElemProblem _graphQ(Random r, {required bool choice, bool? dist}) {
  final pts = _vGraph(r);
  final T = pts.last.$1;
  final isDist = dist ?? r.nextBool();
  final d = vDist(pts), x = vDisp(pts);
  final prompt = '원점을 출발하여 수직선 위를 움직이는 점 P의 시각 t(0 ≤ t ≤ $T)에서의 속도 v(t)의 그래프가 그림과 같을 때, '
      '${isDist ? '시각 t = 0에서 t = $T까지 점 P가 움직인 거리는?' : '시각 t = $T에서 점 P의 위치는?'}';
  final why = isDist
      ? '그래프와 t축 사이의 넓이를 위 · 아래 가리지 않고 모두 더하면 ${fyo(d.text)}. t축을 가로지르는 선분은 두 삼각형으로 나눠요.'
      : 't축 위쪽 넓이는 더하고 아래쪽 넓이는 빼요. 원점에서 출발했으니 위치는 ${fyo(x.text)}.';
  final ans = isDist ? d : x;
  final fig = vFigure(pts);
  return choice
      ? frChoice(r, prompt, ans, [isDist ? x : d, ans + fi(1), -ans, ans + Fr(1, 2)], why, figure: fig)
      : frOrSigned(r, prompt, ans, [isDist ? x : d, ans + fi(1)], why, figure: fig);
}

ElemProblem _t5Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t5Facts),
      1 => _dispOx(r),
      2 => _distQ(r, choice: true),
      3 => _posQ(r, choice: true),
      _ => _graphQ(r, choice: true),
    };

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (v, _) = _vel(r);
      final b = rnd(r, 1, 5);
      final d = defInt(v, 0, b);
      return frOrSigned(r, '$_lead ${_vText(v)}일 때, 시각 t = 0에서 t = $b까지 점 P의 위치의 변화량은?', d, _frWrong(d),
          '위치의 변화량은 ${defiP(0, b, v, 't')} = ${fyo(d.text)}.');
    case 1:
      return _distQ(r, choice: false);
    case 2:
      return _posQ(r, choice: false);
    default:
      final v0 = pick<int>(r, const [10, 20, 30, 40]), h0 = pick<int>(r, const [0, 0, 5, 10, 15, 20]);
      final top = v0 ~/ 10;
      final hMax = h0 + v0 * v0 ~/ 20;
      final where = h0 == 0 ? '지면에서' : '지면으로부터 높이가 $h0인 곳에서';
      return numQ('$where 똑바로 위로 쏘아 올린 물체의 t초 후의 속도가 v(t) = $v0 − 10t일 때, 이 물체가 도달하는 최고 높이는? (단, 높이의 단위는 m이다.)', hMax,
          '최고 높이에서 속도가 0이라 $v0 − 10t = 0, t = ${fyo(numText(top))}. 높이는 $h0 + ${defi(0, top, '$v0 − 10t', 't')} = $h0 + ${v0 * v0 ~/ 20} = ${fyo(numText(hMax))}.');
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      if (r.nextBool()) {
        final p = rnd(r, 1, 5);
        return numQ('원점을 출발하여 수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 속도가 v(t) = ${poly([3, -2 * p, 0], 't')}일 때, 점 P가 출발한 후 다시 원점을 지나는 시각 t의 값은?', p,
            '시각 t에서의 위치는 ${defiP(0, 't', [3, -2 * p, 0], 's')} = t³ − ${coefOf(p, 't²')} = ${fyo('t²${tf(p)}')}. t > 0에서 0이 되는 시각은 t = ${fyo(numText(p))}.');
      }
      final q = pick<int>(r, const [2, 4, 6]);
      final T = 3 * q ~/ 2;
      return numQ('원점을 출발하여 수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 속도가 v(t) = ${poly([-1, q, 0], 't')}일 때, 점 P가 출발한 후 다시 원점을 지나는 시각 t의 값은?', T,
          '시각 t에서의 위치는 −{t³/3} + ${coefOf(q ~/ 2, 't²')} = t²(−{t/3} + ${q ~/ 2})예요. t > 0에서 0이 되는 시각은 t = ${fyo(numText(T))}.');
    case 1:
      {
        final (p, q) = twoDistinct(r, 0, 3);
        final s = pick<int>(r, const [1, -1, 3]);
        final v = [for (final w in polyMul([1, -p], [1, -q])) s * w];
        final b = rnd(r, q + 1, 5);
        final d = absInt(v, 0, b);
        return frOrSigned(r, '$_lead ${_vText(v)}일 때, 시각 t = 0에서 t = $b까지 점 P가 움직인 거리는?', d, [defInt(v, 0, b), d + fi(1)], '${_distWhy(v, [p, q], b)}.');
      }
    case 2:
      return _graphQ(r, choice: false);
    default:
      final T = rnd(r, 1, 5), al = rnd(r, -4, 4), be = rnd(r, -4, 4);
      if (al + 2 * T == 0 && be == 0) return _t5Deep(r, i);
      final vp = [3, al, be], vq = [al + 2 * T, be];
      return numQ('원점을 동시에 출발하여 수직선 위를 움직이는 두 점 P, Q의 시각 t(t ≥ 0)에서의 속도가 각각 ${poly(vp, 't')}, ${poly(vq, 't')}일 때, 두 점 P, Q가 출발한 후 다시 만나는 시각 t의 값은?', T,
          '두 점의 위치의 차는 ${defi(0, 't', '${poly(vp, 's')} − (${poly(vq, 's')})', 's')} = t³ − ${coefOf(T, 't²')} = ${fyo('t²${tf(T)}')}. t > 0에서 0이 되는 시각은 t = ${fyo(numText(T))}.');
  }
}

final ElemTree _h2Integ5 = manuscriptTree(
  id: '고2-적분-05',
  title: '속도와 거리',
  codes: _codes5,
  summary: '속도 v(t)를 적분하면 위치의 변화량 ∫v(t)dt, 절댓값을 적분하면 움직인 거리 ∫|v(t)|dt예요. '
      '속도 그래프에서는 t축 위쪽 넓이는 앞으로, 아래쪽 넓이는 뒤로 간 거리예요.',
  stages: [
    stage('고2-적분-05', 'check', _check, '개념 이해', 25, 'H2-IN-05-K', _t5Check),
    stage('고2-적분-05', 'compute', _c, '위치의 변화량 · 움직인 거리 · 위치 · 최고 높이', 50, 'H2-IN-05-C', _t5Calc),
    stage('고2-적분-05', 'compute2', _c, '다시 돌아오는 시각 · 방향이 바뀌는 운동 · 속도 그래프 · 두 점이 만나는 시각', 60, 'H2-IN-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용(2순환) ─────────────────────────

final ElemTree _h2IntegApplied = appliedTree(
  id: '고2-적분-응용',
  title: '적분 응용',
  codes: _codesAll,
  summary: '부정적분 · 정적분의 성질 · 정적분으로 정의된 함수 · 넓이 · 속도와 거리를 거꾸로 쓰거나 두 단계로 이어 써요. '
      '미분이 「순간의 변화율(기울기)」을 구하는 도구였다면, 적분은 그 변화율을 모아 「전체의 변화량 · 넓이」를 구하는 도구예요. '
      '극한은 잘게 나눈 직사각형 넓이의 합이 정적분으로 다가가게 해 주는 다리예요.',
  remember: '∫xⁿdx = {1/n + 1}xⁿ⁺¹ + C · ∫_{a}{b}f(x)dx = F(b) − F(a) · {d/dx}∫_{a}{x}f(t)dt = f(x) · '
      '[−a, a]에서 y축에 대하여 대칭 → 2배, 원점에 대하여 대칭 → 0 · 넓이 = ∫|f(x)|dx · 6분의 공식 {|a|(β − α)³/6} · '
      '위치의 변화량 ∫v(t)dt, 움직인 거리 ∫|v(t)|dt',
  core: '미분과 적분은 서로 거꾸로 가는 길이에요. 미분(f′(x))은 「얼마나 빠르게 변하는가」, 적분(∫f(x)dx)은 「그래서 모두 얼마나 변했는가」를 물어요. '
      '정적분으로 정의된 함수는 미분해서 식을 얻고, 넓이 · 거리 문제는 부호가 바뀌는 곳을 먼저 찾아 구간을 나눠요',
  typePrefix: 'H2-INX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final b = rnd(r, 1, 3), p = nz(r, -3, 3), k = nz(r, -5, 5);
        final v = Fr(p * b * b * b, 3) + Fr(k * b * b, 2);
        return signedQ(r, '${defi(0, b, '${coefOf(p, 'x²')} + □x')} = ${v.text}일 때, □ 안에 알맞은 수는?', k,
            '${defi(0, b, '${coefOf(p, 'x²')} + □x')} = ${Fr(p * b * b * b, 3).text} + ${Fr(b * b, 2).text} × □예요. 이 값이 ${fira(v.text)} ${Fr(b * b, 2).text} × □ = ${fira((v - Fr(p * b * b * b, 3)).text)} □ = ${fyo(numText(k))}.');
      case 1:
        final a = rnd(r, -2, 2), b = nz(r, -3, 3), k = nz(r, -5, 5);
        final v = b * b + k * b;
        return signedQ(r, '함수 g(x) = ${defi(a, 'x', 't² + □t', 't')}에 대하여 ${dAt(b, 'g')} = ${numText(v)}일 때, □ 안에 알맞은 수는?', k,
            'g′(x) = x² + □x라서 ${dAt(b, 'g')} = ${b * b} ${b > 0 ? '+' : '−'} ${b.abs()} × □ = ${fyo(numText(v))}. □ = ${fyo(numText(k))}.');
      default:
        final k = rnd(r, 1, 6);
        final v = Fr(k * k * k, 6);
        return numQ('곡선 y = x² − □x와 x축으로 둘러싸인 부분의 넓이가 ${v.text}일 때, □ 안에 알맞은 양수는?', k,
            '곡선은 x = 0, x = □에서 x축과 만나요. 6분의 공식으로 넓이는 {□³/6} = ${fira(v.text)} □³ = ${k * k * k}, □ = ${fyo(numText(k))}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, 1, 5), p = rnd(r, 0, 4);
        final v = a * a + p * a;
        return numQ('${defi(0, 'a', lin(2, p))} = ${numText(v)}일 때, 양수 a의 값은?', a,
            '${defi(0, 'a', lin(2, p))} = a²${termS(p, 'a')}예요. a²${termS(p, 'a')} = ${fira(numText(v))} (a − $a)(a${tail(a + p)}) = 0, 양수 a = ${fyo(numText(a))}.');
      case 1:
        final k = 2 * rnd(r, -3, 3), c0 = rnd(r, -4, 4);
        final v = 1 + k ~/ 2 + c0;
        return signedQ(r, '함수 f(x)에 대하여 f′(x) = 3x² + kx이고 f(0) = ${numText(c0)}, f(1) = ${numText(v)}일 때, 상수 k의 값은?', k,
            'f(x) = x³ + {k/2}x² + C이고 f(0) = ${fira(numText(c0))} C = ${fyo(numText(c0))}. f(1) = 1 + {k/2} + ${par(c0)} = ${fira(numText(v))} k = ${fyo(numText(k))}.');
      default:
        final b = rnd(r, 1, 4), k = rnd(r, -4, 6);
        final v = b * b - k * b;
        return signedQ(r, '원점을 출발하여 수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 속도가 v(t) = 2t − k이고 시각 t = $b에서 점 P의 위치가 ${numText(v)}일 때, 상수 k의 값은?', k,
            '시각 t = $b에서의 위치는 ${defi(0, b, '2t − k', 't')} = ${b * b} − ${b == 1 ? '' : b}k예요. 이 값이 ${fira(numText(v))} k = ${fyo(numText(k))}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, -4, 4);
        final m = 3 + a;
        final v = 4 + 2 * a;
        return signedQ(r, '함수 f(x) = x³ + ax에 대하여 f′(1) = ${numText(m)}일 때, ${defi(0, 2, 'f(x)')}의 값은? (단, a는 상수이다.)', v,
            'f′(x) = 3x² + a라서 3 + a = ${fira(numText(m))} a = ${fyo(numText(a))}. ${defi(0, 2, 'x³${termS(a, 'x')}')} = 4${tail(2 * a)} = ${fyo(numText(v))}.');
      case 1:
        final p = rnd(r, -4, 4), q = rnd(r, -5, 5), a = rnd(r, -2, 2);
        final v = a * a + p * a + q;
        return signedQ(r, '함수 f(x) = ${defi(0, 'x', poly([1, p, q], 't'), 't')}에 대하여 lim_{h→0} {f(${a == 0 ? 'h' : '${numText(a)} + h'}) − f(${numText(a)})/h}의 값은?', v,
            '이 극한은 미분계수 f′(${numText(a)})예요. f′(x) = ${fira(poly([1, p, q]))} f′(${numText(a)}) = ${fyo(numText(v))}.');
      default:
        final p = rnd(r, 1, 3);
        final v = Fr(p * p * p * p, 12);
        return frOrSigned(r, '곡선 y = f(x) 위의 점 (x, f(x))에서의 접선의 기울기가 ${poly([3, -2 * p, 0])}이고 f(0) = 0일 때, 곡선 y = f(x)와 x축으로 둘러싸인 부분의 넓이는?', v, [v * fi(2), -v, v + fi(1)],
            'f(x) = ∫(${poly([3, -2 * p, 0])})dx = x³ − ${coefOf(p, 'x²')} + C, f(0) = 0이라 f(x) = x²${xf(p)}예요. 0 ≤ x ≤ $p에서 f(x) ≤ 0이라 넓이는 '
            '−${defiP(0, p, [1, -p, 0, 0])} = ${fyo(v.text)}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final a = nz(r, -3, 3), d = rnd(r, -3, 3);
        final v = Fr(a.abs() * a * a, 3);
        return frOrSigned(r, '곡선 y = x²${tail(d)}에 접하고 기울기가 ${numText(2 * a)}인 직선과 이 곡선 및 y축으로 둘러싸인 부분의 넓이는?', v, [v * fi(2), Fr(a.abs() * a * a, 6), v + fi(1)],
            '먼저 접점을 찾아요. 2x = ${fira(numText(2 * a))} x = ${numText(a)}, 접선은 ${fyo('y = ${coefOf(2 * a, 'x')}${tail(d - a * a)}')}. '
            '곡선에서 접선을 빼면 ${fyo('${xf(a)}²')}. 넓이는 ${intHead(a < 0 ? a : 0, a < 0 ? 0 : a)}${xf(a)}²dx = ${fyo(v.text)}.');
      case 1:
        final c = _niceQ(r);
        final I = defInt(c, 0, 2);
        final k = -I;
        final v = defInt(c, 0, 1) + k;
        return frOrSigned(r, '함수 f(x)가 f(x) = ${poly(c)} + ${feul(defi(0, 2, 'f(t)', 't'))} 만족시킬 때, ${defi(0, 1, 'f(x)')}의 값은?', v, [...(_frWrong(v)), defInt(c, 0, 1)],
            '먼저 ${defi(0, 2, 'f(t)', 't')} = k로 놓아요. k = ${I.text} + 2k에서 k = ${fyo(k.text)}. 그다음 ${defi(0, 1, 'f(x)')} = ${defInt(c, 0, 1).text} + ${par0(k)} = ${fyo(v.text)}.');
      default:
        final (p, q) = twoDistinct(r, 1, 4);
        final s = pick<int>(r, const [1, -1]);
        final v = [for (final w in polyMul([1, -p], [1, -q])) s * w];
        final d = absInt(v, 0, p);
        return frOrSigned(r, '$_lead ${_vText(v)}일 때, 점 P가 출발한 후 처음으로 운동 방향을 바꿀 때까지 움직인 거리는?', d, [defInt(v, 0, q), d + fi(1), d * fi(2)],
            '먼저 방향이 바뀌는 시각을 찾아요. v(t) = 0이고 부호가 바뀌는 첫 시각은 t = ${fyo(numText(p))}. 그때까지 움직인 거리는 |${defiP(0, p, v, 't')}| = ${fyo(d.text)}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final c = _niceQ(r);
        final v = c[0] ~/ 3 + c[1] ~/ 2 + c[2];
        return signedQ(r, '${defiP(0, 1, c)}의 값은?', v, '한 부정적분 ${poly(antiInt(c))}에 x = 1을 넣으면 ${fyo(numText(v))}.');
      case 1:
        final a = rnd(r, 1, 3), k1 = nz(r, -3, 3), k2 = rnd(r, -5, 5), k3 = nz(r, -4, 4);
        final v = 2 * k3 * a;
        return signedQ(r, '${defiP(-a, a, [k1, 0, k2, k3])}의 값은?', v, '홀수 차 항은 원점에 대하여 대칭이라 0이에요. 남은 상수항만 2${defi(0, a, numText(k3))} = ${fyo(numText(v))}.');
      default:
        final p = rnd(r, -4, 4), b = rnd(r, -2, 3), a = rnd(r, -1, 2);
        final v = b * b * b + p * b;
        return signedQ(r, '함수 g(x) = ${defi(a, 'x', poly([1, 0, p, 0], 't'), 't')}에 대하여 ${dAt(b, 'g')}의 값은?', v, 'g′(x) = ${fira(poly([1, 0, p, 0]))} ${dAt(b, 'g')} = ${fyo(numText(v))}.');
    }
  },
);

/// 고2 2학기 「적분」 단원.
final ElemUnit unitH2Integ = ElemUnit(
  id: 'h2-integ',
  grade: 11,
  term: 2,
  title: '적분',
  achievementCodes: _codesAll,
  trees: [_h2Integ1, _h2Integ2, _h2Integ3, _h2Integ4, _h2Integ5, h2IntegAreaTipsTree],
  applied: _h2IntegApplied,
);
