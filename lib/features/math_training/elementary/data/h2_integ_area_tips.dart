/// 고2 「적분」 패치: 소단원 고2-적분-06 「넓이 공식 팁」.
///
/// 넓이 공식 {|a|/6}(β − α)³(포물선과 x축 · 직선 · 포물선), {|a|/12}(β − α)⁴(삼차함수와 접선),
/// 평행이동으로 구간 한쪽을 0으로 옮기기, 우함수 · 기함수 · 점대칭 단축, 「정석 vs 공식」 풀이 비교를 다룬다.
///
/// 적용: high2_integ.dart의 unitH2Integ.trees 끝에 [h2IntegAreaTipsTree]를 더하고,
/// docs/elementary_concepts/h2-integ.md 끝에 h2-integ-area-tips.md 원고를 붙인다(MANIFEST.md 참고).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high_absfn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes6 = ['12미적Ⅰ-03-05'];

/// a(x − α)(x − β) 계수.
List<int> _aq(int a, int al, int be) => [for (final c in rootsQuad(al, be)) a * c];

List<int> _add(List<int> p, List<int> q) {
  final n = max(p.length, q.length);
  final pp = [for (var i = 0; i < n - p.length; i++) 0, ...p];
  final qq = [for (var i = 0; i < n - q.length; i++) 0, ...q];
  return [for (var i = 0; i < n; i++) pp[i] + qq[i]];
}

/// {|a|/6}(β − α)³.
Fr _six(int a, int al, int be) => sixth(a, al, be);

/// {|a|/12}(β − α)⁴.
Fr _twelve(int a, int al, int be) {
  final d = (be - al).abs();
  return Fr(a.abs() * d * d * d * d, 12);
}

ElemProblem _areaQ(Random r, String prompt, Fr v, String why) =>
    frChoice(r, prompt, v, [v * fi(2), Fr(v.n, v.d * 2), v + fi(1), v * Fr(1, 2) + fi(1)], why);

const List<AbsFact> _t6Facts = [
  ('곡선 y = a(x − α)(x − β)와 x축으로 둘러싸인 부분의 넓이는 {|a|/6}(β − α)³이다. (단, α < β)', true, '평행이동해 α를 0으로 옮기면 |a|∫_{0}{d}u(d − u)du = {|a|/6}d³이에요.'),
  ('포물선 y = x² + px + q와 직선이 두 점 x = α, x = β에서 만나면 둘러싸인 부분의 넓이는 {1/6}(β − α)³이다. (단, α < β)', true, '두 식의 차가 (x − α)(x − β)라 x²의 계수 1을 그대로 써요.'),
  ('두 포물선 y = 2x² + …, y = x² + …로 둘러싸인 부분의 넓이 공식에서 |a|에는 3을 넣는다.', false, '두 식의 차의 x²의 계수 2 − 1 = 1을 넣어요.'),
  ('삼차함수와 그 접선으로 둘러싸인 부분의 넓이는 {|a|/12}(β − α)⁴이다. (단, a는 최고차항의 계수이고, α는 접점의 x좌표, β는 다른 교점의 x좌표이다.)', true, '차가 a(x − α)²(x − β)라 평행이동해 계산하면 {|a|/12}(β − α)⁴이에요.'),
  ('넓이 공식 {|a|/6}(β − α)³은 삼차함수와 x축 사이의 넓이에도 그대로 쓸 수 있다.', false, '이 공식은 이차식의 차일 때만 성립해요.'),
  ('∫_{α}{β}(x − α)(x − β)dx = {1/6}(β − α)³이다. (단, α < β)', false, '두 근 사이에서 (x − α)(x − β) < 0이라 값은 −{1/6}(β − α)³이에요. 넓이는 그 절댓값이에요.'),
  ('∫_{−a}{a}x³dx = 0이다.', true, 'x³은 원점에 대하여 대칭이라 양쪽이 상쇄돼요.'),
  ('∫_{−a}{a}x²dx = 0이다.', false, 'x²은 y축에 대하여 대칭이라 2∫_{0}{a}x²dx예요.'),
  ('∫_{1}{3}(x − 2)³dx = 0이다.', true, '(x − 2)³은 점 (2, 0)에 대하여 대칭이고 구간이 x = 2를 가운데에 두어 상쇄돼요.'),
  ('∫_{a}{b}f(x)dx = ∫_{0}{b − a}f(x − a)dx이다.', false, 'x = u + a로 바꾸면 f(u + a)가 돼요. ∫_{0}{b − a}f(x + a)dx가 맞아요.'),
];

ElemProblem _t6Check(Random r, int i) => switch (i % 4) {
      0 || 3 => absFact(r, _t6Facts),
      1 => _areaOx(r),
      _ => _areaChoice(r),
    };

ElemProblem _areaOx(Random r) {
  final (al, be) = twoDistinct(r, -3, 3);
  final a = pick<int>(r, const [1, 2, 3, -1, -2]);
  final v = _six(a, al, be);
  final truth = r.nextBool();
  final shown = truth ? v : pick<Fr>(r, [v * fi(2), Fr(v.n, v.d * 2), v + fi(1)]);
  return h1Ox('곡선 ${fwa('y = ${poly(_aq(a, al, be))}')} x축으로 둘러싸인 부분의 넓이는 ${shown.text}이다.', truth,
      '${poly(_aq(a, al, be))} = ${a == 1 ? '' : (a == -1 ? '−' : numText(a))}${fira(fct([(al, 1), (be, 1)]))} 넓이는 {${a.abs()}/6} × ${(be - al).abs()}³ = ${fyo(v.text)}.');
}

ElemProblem _areaChoice(Random r) {
  final (al, be) = twoDistinct(r, -3, 3);
  final m = rnd(r, -2, 2), n = rnd(r, -3, 3);
  final f = _add(rootsQuad(al, be), [m, n]);
  final v = _six(1, al, be);
  return _areaQ(r, '곡선 ${fwa('y = ${poly(f)}')} 직선 ${fro('y = ${lin(m, n)}')} 둘러싸인 부분의 넓이는?', v,
      '두 식의 차가 ${fira(fct([(al, 1), (be, 1)]))} 교점은 x = ${numText(min(al, be))}, x = ${fyo(numText(max(al, be)))}. 넓이는 {1/6} × ${(be - al).abs()}³ = ${fyo(v.text)}.');
}

ElemProblem _t6Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (al, be) = twoDistinct(r, -3, 3);
      final a = pick<int>(r, const [1, 2, 3, -1, -2, -3]);
      final v = _six(a, al, be);
      return _areaQ(r, '곡선 ${fwa('y = ${poly(_aq(a, al, be))}')} x축으로 둘러싸인 부분의 넓이는?', v,
          'x절편이 ${numText(min(al, be))}, ${fira(numText(max(al, be)))} {|a|/6}(β − α)³ = {${a.abs()}/6} × ${(be - al).abs()}³ = ${fyo(v.text)}.');
    case 1:
      final (al, be) = twoDistinct(r, -3, 3);
      final a = pick<int>(r, const [1, 2, -1]);
      final m = rnd(r, -3, 3), n = rnd(r, -4, 4);
      final f = _add(_aq(a, al, be), [m, n]);
      final v = _six(a, al, be);
      return _areaQ(r, '곡선 ${fwa('y = ${poly(f)}')} 직선 ${fro('y = ${lin(m, n)}')} 둘러싸인 부분의 넓이는?', v,
          '두 식의 차는 ${fyo('${a == 1 ? '' : (a == -1 ? '−' : numText(a))}${fct([(al, 1), (be, 1)])}')}. 교점의 x좌표 차가 ${fira('${(be - al).abs()}')} 넓이는 {${a.abs()}/6} × ${(be - al).abs()}³ = ${fyo(v.text)}.');
    case 2:
      final (al, be) = twoDistinct(r, -3, 3);
      final a1 = pick<int>(r, const [2, 3, -1]);
      final d = pick<int>(r, [for (final c in const [1, -1, 2]) if (c != a1) c]);
      final a2 = a1 - d;
      final g = [a2, rnd(r, -3, 3), rnd(r, -3, 3)];
      final f = _add(g, _aq(d, al, be));
      final v = _six(d, al, be);
      return _areaQ(r, '두 곡선 y = ${poly(f)}, ${fro('y = ${poly(g)}')} 둘러싸인 부분의 넓이는?', v,
          '두 식의 차는 ${d == 1 ? '' : (d == -1 ? '−' : numText(d))}${fira(fct([(al, 1), (be, 1)]))} x²의 계수 차 ${fyo(numText(d))}. 넓이는 {${d.abs()}/6} × ${(be - al).abs()}³ = ${fyo(v.text)}.');
    default:
      final (al, be) = twoDistinct(r, -2, 2);
      final a = pick<int>(r, const [1, -1, 2]);
      final m = rnd(r, -3, 3), n = rnd(r, -3, 3);
      final cub = [for (final c in fctPoly([(al, 2), (be, 1)])) a * c];
      final f = _add(cub, [m, n]);
      final fa = polyAt(f, al);
      final v = _twelve(a, al, be);
      return _areaQ(r, '곡선 y = ${poly(f)} 위의 점 ${pt(al, fa)}에서의 접선과 이 곡선으로 둘러싸인 부분의 넓이는?', v,
          '접선은 y = ${lin(m, n)}이고 두 식의 차는 ${a == 1 ? '' : (a == -1 ? '−' : numText(a))}${fyo(fct([(al, 2), (be, 1)]))}. 넓이는 {${a.abs()}/12} × ${(be - al).abs()}⁴ = ${fyo(v.text)}.');
  }
}

ElemProblem _t6Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (al, be) = twoDistinct(r, -3, 3);
      final lo = min(al, be), hi = max(al, be);
      final v = -_six(1, lo, hi);
      return frChoice(r, '${defA(lo, hi, fct([(lo, 1), (hi, 1)]))}의 값은?', v, [-v, v * fi(2), Fr(v.n, v.d * 2), v + fi(1)],
          '${lo == 0 ? '한쪽 끝이 이미 0이라 ${defA(0, hi, 'x(x − $hi)')}' : '${xm(lo)} = u로 평행이동하면 ${defA(0, hi - lo, 'u(u − ${hi - lo})', 'u')}'}이고 −{1/6} × ${hi - lo}³ = ${fyo(v.text)}.');
    case 1:
      final a = rnd(r, 1, 3);
      final c = [nz(r, 1, 3), 3 * rnd(r, -2, 2), nz(r, 1, 4), rnd(r, -3, 3)];
      final v = Fr(2 * c[1] * a * a * a, 3) + fi(2 * c[3] * a);
      return frOrSigned(r, '${defA(-a, a, poly(c))}의 값은?', v, [-v, v * fi(2), v + fi(1)],
          '${fen('${coefOf(c[0], 'x³')}${termS(c[2], 'x')}')} 원점에 대하여 대칭이라 0이에요. 나머지는 2${defA(0, a, poly([c[1], 0, c[3]]))} = ${fyo(v.text)}.');
    case 2:
      final p = nz(r, 1, 3), a = rnd(r, 1, 3), k = nz(r, 1, 4);
      final v = 2 * a * k;
      return signedQ(r, '${defA(p - a, p + a, '${xf(p)}³${tail(k)}')}의 값은?', v,
          '${xf(p)}³은 점 ${pt(p, 0)}에 대하여 대칭이고 구간의 가운데가 x = ${fira(numText(p))} 0이에요. 남은 ${defA(p - a, p + a, '$k')} = ${fyo(numText(v))}.');
    default:
      return _compare(r);
  }
}

/// 풀이 비교: 정석(적분) vs 공식.
ElemProblem _compare(Random r) {
  final (al, be) = twoDistinct(r, -2, 3);
  final lo = min(al, be), hi = max(al, be);
  final a = pick<int>(r, const [2, 3, -2, -3]);
  final v = _six(a, lo, hi);
  final d = hi - lo;
  final lead = '곡선 ${fwa('y = ${poly(_aq(a, lo, hi))}')} x축으로 둘러싸인 부분의 넓이를';
  final g1 = '풀이 1: x절편 ${numText(lo)}, ${numText(hi)} 사이에서 |${defA(lo, hi, poly(_aq(a, lo, hi)))}|를 계산하면 넓이는 ${v.text}이다.';
  final g2 = '풀이 2: 넓이 공식 {|a|/6}(β − α)³에 ${feul('a = ${numText(a)}, β − α = $d')} 넣으면 넓이는 ${v.text}이다.';
  final w1 = Fr(d * d * d, 6);
  final b1 = '풀이 1: 넓이 공식 {1/6}(β − α)³에 ${feul('β − α = $d')} 넣으면 넓이는 ${w1.text}이다.';
  final w2 = Fr(a.abs() * d * d * d, 3);
  final b2 = '풀이 2: 넓이 공식 {|a|/3}(β − α)³에 ${feul('a = ${numText(a)}')} 넣으면 넓이는 ${w2.text}이다.';
  final variant = r.nextInt(4);
  final whys = [
    '두 풀이 모두 옳아요. 넓이는 ${fyo(v.text)}.',
    '풀이 1이 옳아요. 풀이 2는 공식의 분모 6을 3으로 잘못 썼어요.',
    '풀이 2가 옳아요. 풀이 1은 x²의 계수 ${feul(numText(a))} 빠뜨렸어요.',
    '두 풀이 모두 옳지 않아요. {|a|/6}(β − α)³ = ${fyo(v.text)}.',
  ];
  return cmpProblem(lead, variant, (g1, g2), (b1, b2), whys, '두 근이 보이는 이차식의 넓이는 「x²의 계수 · 근의 차」 두 수만 읽어 {|a|/6}(β − α)³. 공식이 헷갈리면 α를 0으로 평행이동해 정석으로 검산해요.');
}

/// 소단원 고2-적분-06 「넓이 공식 팁」. unitH2Integ.trees 끝에 더한다.
final ElemTree h2IntegAreaTipsTree = manuscriptTree(
  id: '고2-적분-06',
  title: '넓이 공식 팁',
  codes: _codes6,
  summary: '포물선과 직선 · 포물선이 만드는 넓이는 {|a|/6}(β − α)³, 삼차함수와 접선은 {|a|/12}(β − α)⁴예요. '
      '평행이동으로 구간 한쪽을 0으로, 대칭으로 반만 계산하면 빨라져요.',
  stages: [
    stage('고2-적분-06', 'check', _check, '개념 이해', 25, 'H2-IN-06-K', _t6Check),
    stage('고2-적분-06', 'compute', _c, '{|a|/6} · {|a|/12} 넓이 공식', 45, 'H2-IN-06-C', _t6Calc),
    stage('고2-적분-06', 'compute2', _c, '평행이동 · 대칭 단축 · 풀이 비교(정석 vs 공식)', 55, 'H2-IN-06-D', _t6Deep),
  ],
);
