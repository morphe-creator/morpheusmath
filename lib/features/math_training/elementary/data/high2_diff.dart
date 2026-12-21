/// 고2 2학기 「미분」 (고2 과정 grade 11, 2022 개정 미적분Ⅰ 두 번째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h2-diff.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리 Lv 2~4(data/advanced/h2_diff_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고2-미분-01 평균변화율과 미분계수 (평균변화율, 미분계수의 정의 · 꼴 바꾸기, 미분가능성과 연속성, 구간별 함수의 미분가능 조건)
/// - 고2-미분-02 도함수와 다항함수의 미분법 (xⁿ · 합 · 차 · 실수배 · 곱의 미분법, {f(x)}ⁿ, 미분계수와 극한, 나머지정리와 미분)
/// - 고2-미분-03 접선의 방정식과 평균값 정리 (접점이 주어진 접선, 기울기가 주어진 접선, 곡선 밖의 점에서 그은 접선, 롤의 정리, 평균값 정리)
/// - 고2-미분-04 함수의 증가 · 감소와 극대 · 극소 (도함수의 부호, 실수 전체에서 증가할 조건, 삼차 · 사차함수의 극값, 도함수의 그래프)
/// - 고2-미분-05 도함수의 활용 (최댓값 · 최솟값, 방정식의 실근의 개수, 부등식, 속도 · 가속도)
///
/// 단계 key 규칙은 고1 · 고2 극한 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
/// 소단원을 늘릴 때는 트리를 [unitH2Diff.trees] 끝에 붙이기만 한다(기존 단계 id · 진도 키는 그대로).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high2_diff_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 미적분Ⅰ 성취기준: [12미적Ⅰ-02-01] 미분계수, [12미적Ⅰ-02-02] 미분가능성과 연속성, [12미적Ⅰ-02-03] 도함수 · 다항함수의 미분법,
/// [12미적Ⅰ-02-04] 접선의 방정식, [12미적Ⅰ-02-05] 평균값 정리, [12미적Ⅰ-02-06] 증가 · 감소 · 극대 · 극소, [12미적Ⅰ-02-07] 그래프의 개형,
/// [12미적Ⅰ-02-08] 방정식 · 부등식, [12미적Ⅰ-02-09] 속도 · 가속도.
const List<String> _codes1 = ['12미적Ⅰ-02-01', '12미적Ⅰ-02-02'];
const List<String> _codes2 = ['12미적Ⅰ-02-03'];
const List<String> _codes3 = ['12미적Ⅰ-02-04', '12미적Ⅰ-02-05'];
const List<String> _codes4 = ['12미적Ⅰ-02-06', '12미적Ⅰ-02-07'];
const List<String> _codes5 = ['12미적Ⅰ-02-07', '12미적Ⅰ-02-08', '12미적Ⅰ-02-09'];
const List<String> _codesAll = [
  '12미적Ⅰ-02-01',
  '12미적Ⅰ-02-02',
  '12미적Ⅰ-02-03',
  '12미적Ⅰ-02-04',
  '12미적Ⅰ-02-05',
  '12미적Ⅰ-02-06',
  '12미적Ⅰ-02-07',
  '12미적Ⅰ-02-08',
  '12미적Ⅰ-02-09',
];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// f( ) 안의 글 a + kh: _hArg(2, 3) → 2 + 3h, _hArg(0, −1) → −h, _hArg(−1, −2) → −1 − 2h.
String _hArg(int a, int k) {
  final hk = coefOf(k.abs(), 'h');
  if (a == 0) return k < 0 ? '−$hk' : hk;
  return '${numText(a)} ${k < 0 ? '−' : '+'} $hk';
}

/// 오차를 낸 값(0이 아닌 작은 수만큼 바꾼다).
int _off(Random r, int v) => v + pick<int>(r, const [1, -1, 2, -2, 3]);

/// 계수가 작은 이차식 px² + qx + s (p ≠ 0).
List<int> _quad(Random r) => [nz(r, -3, 3), rnd(r, -5, 5), rnd(r, -6, 6)];

/// 계수가 작은 삼차식 x³ 꼴(최고차항 ±1 · 2).
List<int> _cubic(Random r) => [pick<int>(r, const [1, 1, 2, -1]), rnd(r, -4, 4), rnd(r, -6, 6), rnd(r, -6, 6)];

/// 단항식 글 kxᵉ: _mono(3, 2) → 3x², _mono(2, 1) → 2x.
String _mono(int k, int e) => e == 0 ? numText(k) : '${coefOf(k, 'x')}${e == 1 ? '' : sup(e)}';

/// 다항식 값 글 f(a) = v.
String _fv(List<int> c, int a) => 'f(${numText(a)}) = ${numText(polyAt(c, a))}';

// ───────────────────────── 01 평균변화율과 미분계수 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('함수 y = f(x)에서 서로 다른 두 x값 a, b 사이의 평균변화율은 {f(b) − f(a)/b − a}이다.', true,
      '평균변화율은 y의 값의 변화량을 x의 값의 변화량으로 나눈 값이에요. 곡선 위의 두 점을 잇는 직선의 기울기와 같아요.'),
  ('평균변화율은 곡선 위의 한 점에서의 접선의 기울기이다.', false, '평균변화율은 두 점 (a, f(a)), (b, f(b))를 지나는 직선의 기울기예요. 한 점에서의 접선의 기울기는 미분계수예요.'),
  ('평균변화율은 곡선 위의 두 점을 지나는 직선의 기울기이다.', true, '{f(b) − f(a)/b − a}는 두 점 (a, f(a)), (b, f(b))를 지나는 직선의 기울기를 구하는 식과 같아요.'),
  ('x = a에서의 미분계수 f′(a)는 곡선 y = f(x) 위의 점 (a, f(a))에서의 접선의 기울기와 같다.', true,
      '두 점을 한없이 가깝게 하면 두 점을 지나는 직선이 접선에 다가가요. 그래서 미분계수는 접선의 기울기예요.'),
  ('f′(a) = lim_{h→0} {f(a + h) − f(a)/h}이다.', true, '미분계수의 정의예요. x의 값의 변화량 h를 0에 한없이 가깝게 한 평균변화율의 극한값이에요.'),
  ('f′(a) = lim_{h→0} {f(a + h) − f(a)/2h}이다.', false, '분모는 x의 값의 변화량과 같아야 해요. 변화량은 h라서 2h로 나누면 {1/2}f′(a)가 돼요.'),
  ('함수 f(x)가 x = a에서 미분가능하면 f(x)는 x = a에서 연속이다.', true, '미분가능하면 lim_{x→a} {f(x) − f(a)} = f′(a) × 0 = 0이라 연속이에요.'),
  ('함수 f(x)가 x = a에서 연속이면 f(x)는 x = a에서 미분가능하다.', false, 'f(x) = |x|는 x = 0에서 연속이지만 그래프가 꺾여 있어 미분가능하지 않아요. 거꾸로는 성립하지 않아요.'),
  ('함수 f(x) = |x|는 x = 0에서 미분가능하다.', false, 'x = 0에서 오른쪽의 기울기는 1, 왼쪽의 기울기는 −1이라 미분계수가 하나로 정해지지 않아요.'),
  ('함수 f(x) = |x|는 x = 0에서 연속이다.', true, 'lim_{x→0} |x| = 0 = f(0)이라 연속이에요. 그래프가 꺾여 있을 뿐 끊기지는 않아요.'),
  ('다항함수는 모든 실수 x에서 미분가능하다.', true, '다항함수는 어느 점에서나 미분계수의 극한값이 있어요. 그래프가 끊기거나 꺾이는 곳이 없어요.'),
  ('함수 f(x)가 x = a에서 미분가능할 때 lim_{x→a} {f(x) − f(a)/x − a} = f′(a)이다.', true, 'x − a = h로 놓으면 미분계수의 정의와 같은 식이 돼요.'),
  ('그래프가 x = a에서 꺾여 있어도 이어져 있으면 x = a에서 미분가능하다.', false, '꺾인 점에서는 왼쪽과 오른쪽에서 구한 기울기가 달라 미분가능하지 않아요. 이어져 있다는 것은 연속일 뿐이에요.'),
  ('함수 f(x) = x²에서 x의 값이 0에서 2까지 변할 때의 평균변화율은 4이다.', false, '{f(2) − f(0)/2 − 0} = {4/2} = 2예요. 4는 y의 값의 변화량이에요.'),
  ('상수함수의 미분계수는 어느 점에서나 0이다.', true, 'f(a + h) − f(a) = 0이라 평균변화율이 늘 0이고 극한값도 0이에요.'),
  ('함수 f(x)가 x = a에서 불연속이어도 x = a에서 미분가능할 수 있다.', false, '미분가능하면 반드시 연속이에요. 그래서 불연속인 점에서는 미분가능하지 않아요.'),
];

/// 평균변화율 · 미분계수 풀이 글(이차식은 정의로, 삼차식은 값으로).
String _avgWhy(List<int> c, int a, int b) {
  final fa = polyAt(c, a), fb = polyAt(c, b);
  final v = (fb - fa) ~/ (b - a);
  return '평균변화율은 {f(${numText(b)}) − f(${numText(a)})/${numText(b)} − ${par(a)}}예요. ${_fv(c, b)}, ${fira(_fv(c, a))} '
      '{${numText(fb)} − ${par(fa)}/${numText(b - a)}} = ${fyo(numText(v))}.';
}

ElemProblem _avgOx(Random r) {
  final c = r.nextBool() ? _quad(r) : _cubic(r);
  final (a, b) = twoDistinct(r, -3, 3);
  final v = (polyAt(c, b) - polyAt(c, a)) ~/ (b - a);
  final truth = r.nextBool();
  final shown = truth ? v : _off(r, v);
  return h1Ox('함수 ${fDef(c)}에서 x의 값이 ${numText(a)}에서 ${numText(b)}까지 변할 때의 평균변화율은 ${numText(shown)}이다.', truth, _avgWhy(c, a, b));
}

/// 이차식 px² + qx + s의 x = a에서의 미분계수를 정의로 구하는 풀이 글.
String _defWhy(List<int> c, int a) {
  final p = c[0], q = c[1];
  final d = 2 * p * a + q;
  final hTerm = '${coefOf(d, 'h')}${p > 0 ? ' + ' : ' − '}${coefOf(p.abs(), 'h²')}';
  final body = d == 0 ? coefOf(p, 'h²') : hTerm;
  return 'f(${_hArg(a, 1)}) − f(${numText(a)}) = ${fira(body)} h로 나누면 ${d == 0 ? coefOf(p, 'h') : '${numText(d)}${p > 0 ? ' + ' : ' − '}${coefOf(p.abs(), 'h')}'}이고, '
      'h → 0이면 ${fyo(numText(d))}. 그래서 f′(${numText(a)}) = ${fyo(numText(d))}';
}

ElemProblem _defOx(Random r) {
  final c = _quad(r);
  final a = rnd(r, -3, 3);
  final d = 2 * c[0] * a + c[1];
  final truth = r.nextBool();
  final shown = truth ? d : _off(r, d);
  return h1Ox('함수 ${fDef(c)}에 대하여 lim_{h→0} {f(${_hArg(a, 1)}) − f(${numText(a)})/h} = ${numText(shown)}이다.', truth, '${_defWhy(c, a)}.');
}

ElemProblem _avgChoice(Random r) {
  final c = _cubic(r);
  final (a, b) = twoDistinct(r, -3, 3);
  final fa = polyAt(c, a), fb = polyAt(c, b);
  final v = (fb - fa) ~/ (b - a);
  return intChoice(r, '함수 ${fDef(c)}에서 x의 값이 ${numText(a)}에서 ${numText(b)}까지 변할 때의 평균변화율은?', v, _avgWhy(c, a, b),
      extra: [fb - fa, -v, fb + fa]);
}

/// x = a에서 미분가능하지 않은 함수 고르기.
ElemProblem _notDiffChoice(Random r) {
  final a = rnd(r, -3, 3);
  final style = r.nextInt(2);
  // 같은 문제 글이면 정답도 같게(세션 중복 판정이 문제 글 · 정답으로 가린다): 정답 꼴은 a와 물음 꼴로 정한다.
  final k = 2 + (a + 3) % 2;
  final b = pick<int>(r, [for (var v = -3; v <= 3; v++) if (v != a) v]);
  final bad = ['y = |${xm(a)}|', 'y = $k|${xm(a)}|', 'y = |${xm(a)}| + x²'][(a + 3 + style) % 3];
  final good = <String>[
    'y = ${xf(a)}|${xm(a)}|',
    'y = |${xm(b)}|',
    'y = ${xf(a)}²',
    'y = ${poly([1, 0, -2 * a, 0])}',
    'y = |x² + ${rnd(r, 1, 4)}|',
  ]..shuffle(r);
  return h1Choice(r, style == 0 ? '다음 함수 중 x = ${numText(a)}에서 미분가능하지 않은 것은?' : '다음 중 x = ${numText(a)}에서 연속이지만 미분가능하지 않은 함수는?', bad, good,
      '${bad.substring(4)}의 그래프는 x = ${numText(a)}에서 꺾여 오른쪽 기울기와 왼쪽 기울기가 달라요. '
      '${xf(a)}|${xm(a)}|처럼 0이 되는 인수를 곱하면 양쪽 기울기가 모두 0이 되어 미분가능하고, 나머지는 x = ${numText(a)} 둘레에서 꺾이지 않아요.');
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _avgOx(r),
      2 => _defOx(r),
      3 => _avgChoice(r),
      _ => _notDiffChoice(r),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final c = r.nextBool() ? _quad(r) : _cubic(r);
      final (a, b) = twoDistinct(r, -3, 4);
      final v = (polyAt(c, b) - polyAt(c, a)) ~/ (b - a);
      return signedQ(r, '함수 ${fDef(c)}에서 x의 값이 ${numText(a)}에서 ${numText(b)}까지 변할 때의 평균변화율은?', v, _avgWhy(c, a, b));
    case 1:
      final c = _quad(r);
      final a = rnd(r, -3, 3);
      return signedQ(r, '함수 ${fDef(c)}의 x = ${numText(a)}에서의 미분계수는?', 2 * c[0] * a + c[1], '정의 f′(a) = lim_{h→0} {f(a + h) − f(a)/h}로 구해요. ${_defWhy(c, a)}.');
    case 2:
      final c = _quad(r);
      final a = rnd(r, -3, 3), k = pick<int>(r, const [2, 3, -1, -2, 4]);
      final d = 2 * c[0] * a + c[1];
      return signedQ(r, '함수 ${fDef(c)}에 대하여 lim_{h→0} {f(${_hArg(a, k)}) − f(${numText(a)})/h}의 값은?', k * d,
          '분모를 ${coefOf(k, 'h')}로 맞추면 {f(${_hArg(a, k)}) − f(${numText(a)})/${coefOf(k, 'h')}} × ${par(k)}이고, 앞의 극한값은 f′(${numText(a)})예요. '
          'f′(${numText(a)}) = ${fira(numText(d))} 구하는 값은 ${numText(k)} × ${par(d)} = ${fyo(numText(k * d))}.');
    default:
      final c = _quad(r);
      final a = rnd(r, -3, 3);
      final d = 2 * c[0] * a + c[1];
      final rest = lin(c[0], c[0] * a + c[1]);
      return signedQ(r, '함수 ${fDef(c)}에 대하여 lim_{x→${numText(a)}} {f(x) − f(${numText(a)})/${xm(a)}}의 값은?', d,
          'x − a = h로 놓으면 미분계수 ${fwa(dAt(a))} 같은 식이에요. 직접 풀면 f(x) − f(${numText(a)}) = ${fira('${xf(a)}($rest)')} 약분하고 x = ${feul(numText(a))} 넣으면 ${fyo(numText(d))}.');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, -3, 3), p = nz(r, -5, 5), m = rnd(r, 1, 3), n = rnd(r, 1, 3);
      return signedQ(r, '미분가능한 함수 f(x)에 대하여 ${dAt(a)} = ${numText(p)}일 때, lim_{h→0} {f(${_hArg(a, m)}) − f(${_hArg(a, -n)})/h}의 값은?', (m + n) * p,
          '가운데에 ${feul('f(${numText(a)})')} 빼고 더해 둘로 나눠요. {f(${_hArg(a, m)}) − f(${numText(a)})/h}의 극한값은 ${m == 1 ? '' : '$m'}f′(${numText(a)}), '
          '−{f(${_hArg(a, -n)}) − f(${numText(a)})/h}의 극한값은 ${n == 1 ? '' : '$n'}f′(${numText(a)})예요. 합은 ${m + n} × ${par(p)} = ${fyo(numText((m + n) * p))}.');
    case 1:
      while (true) {
        final a = nz(r, -3, 3), p = nz(r, -8, 8);
        final ans = Fr(p, 2 * a);
        return frOrSigned(r, '미분가능한 함수 f(x)에 대하여 ${dAt(a)} = ${numText(p)}일 때, lim_{x→${numText(a)}} {f(x) − f(${numText(a)})/${poly([1, 0, -a * a])}}의 값은?', ans,
            [Fr(p, a), fi(p), Fr(2 * a, p), -ans],
            '${poly([1, 0, -a * a])} = ${fro('${xf(a)}${xf(-a)}')} 나누어 보면 {f(x) − f(${numText(a)})/${xm(a)}} × {1/${xm(-a)}}예요. 앞의 극한값은 ${numText(p)}, 뒤는 ${fira(Fr(1, 2 * a).text)} 곱은 ${fyo(ans.text)}.');
      }
    case 2:
      final a = rnd(r, -3, 3), b = rnd(r, -4, 4);
      final pp = 2 * a + b, qq = -a * a;
      final def = pieces('f', [(xLt(a), poly([1, b, 0])), (xGe(a), 'px + q')]);
      return signedQ(r, '함수 $def가 x = ${numText(a)}에서 미분가능할 때, 상수 p, q에 대하여 p + q의 값은?', pp + qq,
          '미분가능하면 먼저 연속이라 ${numText(a * a + b * a)} = ${a == 0 ? 'q' : '${coefOf(a, 'p')} + q'}이고, 왼쪽 식 ${poly([1, b, 0])}의 x = ${numText(a)}에서의 미분계수 ${numText(2 * a)} + ${fga(par(b))} 오른쪽 기울기 p와 같아야 해요. '
          'p = ${fira(numText(pp))} q = ${fyo(numText(qq))}. p + q = ${fyo(numText(pp + qq))}.');
    default:
      final (a, b) = twoDistinct(r, -3, 4);
      final k = rnd(r, -5, 5), d = rnd(r, -3, 3);
      final v = a + b + k;
      return signedQ(r, '함수 f(x) = x² + kx에서 x의 값이 ${numText(a)}에서 ${numText(b)}까지 변할 때의 평균변화율이 ${numText(v)}일 때, ${dAt(d)}의 값은? (단, k는 상수이다.)', 2 * d + k,
          '평균변화율은 {(${numText(b)}² − ${par(a)}²) + k(${numText(b)} − ${par(a)})/${numText(b)} − ${par(a)}} = ${fyo(a + b == 0 ? 'k' : '${numText(a + b)} + k')}. 이 값이 ${fira(numText(v))} k = ${fyo(numText(k))}. '
          'f(x) = x² + kx의 x = ${numText(d)}에서의 미분계수는 정의로 ${numText(2 * d)} + k라서 ${fyo(numText(2 * d + k))}.');
  }
}

final ElemTree _h2Diff1 = manuscriptTree(
  id: '고2-미분-01',
  title: '평균변화율과 미분계수',
  codes: _codes1,
  summary: 'a ≠ b일 때 평균변화율 {f(b) − f(a)/b − a}는 두 점을 잇는 직선의 기울기예요. h ≠ 0인 평균변화율이 h가 양쪽에서 0으로 갈 때 같은 유한한 값에 가까워지면, 그 값이 미분계수 f′(a)이자 접선의 기울기예요. '
      '미분가능하면 연속이지만, 연속이라고 미분가능한 것은 아니에요.',
  stages: [
    stage('고2-미분-01', 'check', _check, '개념 이해', 25, 'H2-DF-01-K', _t1Check),
    stage('고2-미분-01', 'compute', _c, '평균변화율 · 정의로 구하는 미분계수', 40, 'H2-DF-01-C', _t1Calc),
    stage('고2-미분-01', 'compute2', _c, '미분계수의 꼴 바꾸기 · 미분가능할 조건', 50, 'H2-DF-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 도함수와 다항함수의 미분법 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('함수 f(x) = xⁿ(n은 자연수)의 도함수는 f′(x) = nxⁿ⁻¹이다.', true, '지수 n이 앞으로 내려와 곱해지고, 지수는 하나 줄어요. 예를 들어 (x³)′ = 3x²이에요.'),
  ('함수 f(x) = xⁿ(n은 자연수)의 도함수는 f′(x) = xⁿ⁻¹이다.', false, '지수를 하나 줄이기만 하면 안 돼요. 지수 n을 앞에 곱해야 해요. (x³)′ = 3x²이에요.'),
  ('상수함수 f(x) = c의 도함수는 f′(x) = 0이다.', true, 'y값이 변하지 않으니 어느 점에서나 기울기가 0이에요.'),
  ('상수함수 f(x) = c의 도함수는 f′(x) = c이다.', false, '상수함수의 그래프는 x축에 평행한 직선이라 기울기가 늘 0이에요. 그래서 도함수는 0이에요.'),
  ('두 함수 f(x), g(x)가 미분가능할 때 {f(x) + g(x)}′ = f′(x) + g′(x)이다.', true, '합의 미분법이에요. 각각 미분해서 더하면 돼요.'),
  ('두 함수 f(x), g(x)가 미분가능할 때 {f(x)g(x)}′ = f′(x)g′(x)이다.', false, '곱의 미분법은 f′(x)g(x) + f(x)g′(x)예요. 예를 들어 x × x = x²의 도함수는 2x인데 1 × 1 = 1이 아니에요.'),
  ('두 함수 f(x), g(x)가 미분가능할 때 {f(x)g(x)}′ = f′(x)g(x) + f(x)g′(x)이다.', true, '곱의 미분법이에요. 한 번에 하나씩만 미분하고 나머지는 그대로 두어 더해요.'),
  ('상수 c에 대하여 {cf(x)}′ = cf′(x)이다.', true, '실수배의 미분법이에요. 상수는 미분 기호 밖으로 꺼낼 수 있어요.'),
  ('{f(x)}²의 도함수는 2f(x)이다.', false, '{f(x)}² = f(x)f(x)에 곱의 미분법을 쓰면 2f(x)f′(x)예요. f′(x)를 빠뜨리면 안 돼요.'),
  ('{f(x)}²의 도함수는 2f(x)f′(x)이다.', true, '곱의 미분법으로 f′(x)f(x) + f(x)f′(x) = 2f(x)f′(x)예요.'),
  ('도함수 f′(x)는 하나의 수이다.', false, '도함수는 x마다 그 점의 미분계수를 대응시키는 함수예요. x = a를 넣은 f′(a)가 하나의 수예요.'),
  ('미분계수 f′(a)는 도함수 f′(x)에 x = a를 대입한 값이다.', true, '도함수를 먼저 구해 두면 여러 점의 미분계수를 대입만으로 구할 수 있어요.'),
  ('함수 f(x) = x³ + 5의 도함수는 f′(x) = 3x² + 5이다.', false, '상수항 5는 미분하면 0이에요. 도함수는 3x²이에요.'),
  ('두 함수 f(x), g(x)가 미분가능할 때 {f(x) − g(x)}′ = f′(x) + g′(x)이다.', false, '차의 미분법은 f′(x) − g′(x)예요. 부호는 그대로 둬요.'),
];

/// 흔한 실수로 만든 틀린 도함수: 0 지수를 곱하지 않음, 1 상수항을 남김, 2 지수를 줄이지 않음(차수 그대로), 3 한 항의 부호를 바꿈.
List<int> _wrongD(List<int> c, int kind) {
  final n = c.length - 1;
  switch (kind) {
    case 0:
      return [for (var i = 0; i < n; i++) c[i]];
    case 1:
      final d = polyD(c);
      return [...d.sublist(0, d.length - 1), d.last + c.last];
    case 2:
      return [for (var i = 0; i < n; i++) c[i] * (n - i), 0];
    default:
      final d = polyD(c);
      return [-d[0], ...d.sublist(1)];
  }
}

String _dWhy(List<int> c) => '각 항을 (xⁿ)′ = nxⁿ⁻¹로 미분하고 상수항은 0이 돼요. f′(x) = ${fyo(poly(polyD(c)))}';

ElemProblem _derivOx(Random r) {
  while (true) {
    final c = r.nextBool() ? _cubic(r) : [nz(r, -2, 2), rnd(r, -3, 3), rnd(r, -4, 4), rnd(r, -5, 5), nz(r, -5, 5)];
    final d = polyD(c);
    final truth = r.nextBool();
    final shown = truth ? d : _wrongD(c, rnd(r, 0, 3));
    if (!truth && poly(shown) == poly(d)) continue;
    return h1Ox('함수 ${fDef(c)}의 도함수는 f′(x) = ${poly(shown)}이다.', truth, '${_dWhy(c)}.');
  }
}

/// (x + a)(x² + b) 꼴의 두 인수.
(List<int>, List<int>) _prodPair(Random r) {
  final u = [1, nz(r, -4, 4)];
  final v = r.nextBool() ? [1, 0, nz(r, -5, 5)] : [1, nz(r, -3, 3), rnd(r, -4, 4)];
  return (u, v);
}

/// 곱셈 기호 옆에 놓을 식: 항이 여럿이거나 −로 시작하면 괄호로 묶는다.
String _pw(String e) => (e.startsWith('−') || e.contains(' + ') || e.contains(' − ')) ? '($e)' : e;

String _prodWhy(List<int> u, List<int> v, int a) {
  final ua = polyAt(u, a), va = polyAt(v, a), dua = polyAt(polyD(u), a), dva = polyAt(polyD(v), a);
  final ans = dua * va + ua * dva;
  return '곱의 미분법으로 f′(x) = ${_pw(poly(polyD(u)))} × ${_pw(poly(v))} + ${_pw(poly(u))} × ${fyo(_pw(poly(polyD(v))))}. '
      'x = ${feul(numText(a))} 넣으면 ${numText(dua)} × ${par(va)} + ${par(ua)} × ${par(dva)} = ${fyo(numText(ans))}';
}

int _prodAt(List<int> u, List<int> v, int a) => polyAt(polyD(polyMul(u, v)), a);

ElemProblem _prodOx(Random r) {
  final (u, v) = _prodPair(r);
  final a = rnd(r, -3, 3);
  final ans = _prodAt(u, v, a);
  final truth = r.nextBool();
  final shown = truth ? ans : _off(r, ans);
  return h1Ox('함수 f(x) = ${prodText(u, v)}에 대하여 ${dAt(a)} = ${numText(shown)}이다.', truth, '${_prodWhy(u, v, a)}.');
}

ElemProblem _derivChoice(Random r) {
  final c = _cubic(r);
  final d = polyD(c);
  final wrong = [for (var k = 0; k < 4; k++) poly(_wrongD(c, k)), poly([d[0], d[1], d[2] + 1]), poly([d[0], -d[1], d[2]])];
  return h1Choice(r, '함수 ${fDef(c)}의 도함수 f′(x)는?', poly(d), wrong, '${_dWhy(c)}.');
}

ElemProblem _fgChoice(Random r) {
  final a = rnd(r, -2, 3), p = nz(r, -4, 4), q = nz(r, -4, 4), s = nz(r, -4, 4), t = nz(r, -4, 4);
  final ans = q * s + p * t;
  return intChoice(r, '두 다항함수 f(x), g(x)에 대하여 ${vAt(a)} = ${numText(p)}, ${dAt(a)} = ${numText(q)}, ${vAt(a, 'g')} = ${numText(s)}, ${dAt(a, 'g')} = ${numText(t)}이다. '
      '함수 h(x) = f(x)g(x)일 때, ${dAt(a, 'h')}의 값은?', ans,
      '곱의 미분법으로 h′(x) = f′(x)g(x) + f(x)g′(x)예요. ${dAt(a, 'h')} = ${numText(q)} × ${par(s)} + ${par(p)} × ${par(t)} = ${fyo(numText(ans))}.',
      extra: [q * t, p * s + q * t, q * s - p * t]);
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _derivOx(r),
      2 => _prodOx(r),
      3 => _derivChoice(r),
      _ => _fgChoice(r),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final c = r.nextBool() ? _cubic(r) : [nz(r, -2, 2), rnd(r, -3, 3), rnd(r, -4, 4), rnd(r, -5, 5), rnd(r, -5, 5)];
      final a = rnd(r, -2, 2);
      final v = polyAt(polyD(c), a);
      return signedQ(r, '함수 ${fDef(c)}에 대하여 ${dAt(a)}의 값은?', v, '${_dWhy(c)}. x = ${feul(numText(a))} 넣으면 ${fyo(numText(v))}.');
    case 1:
      final (u, v) = _prodPair(r);
      final a = rnd(r, -3, 3);
      return signedQ(r, '함수 f(x) = ${prodText(u, v)}에 대하여 ${dAt(a)}의 값은?', _prodAt(u, v, a), '${_prodWhy(u, v, a)}.');
    case 2:
      if (r.nextBool()) {
        final u = [1, nz(r, -3, 3), rnd(r, -3, 3)];
        final a = rnd(r, -2, 2);
        final ua = polyAt(u, a), du = polyAt(polyD(u), a);
        return signedQ(r, '함수 f(x) = (${poly(u)})²에 대하여 ${dAt(a)}의 값은?', 2 * ua * du,
            '{g(x)}²의 도함수는 2g(x)g′(x)예요. g(x) = ${fira(poly(u))} g(${numText(a)}) = ${numText(ua)}, g′(${numText(a)}) = ${fyo(numText(du))}. '
            '${dAt(a)} = 2 × ${par(ua)} × ${par(du)} = ${fyo(numText(2 * ua * du))}.');
      }
      final m = pick<int>(r, const [1, 2, -1, 3]), n = nz(r, -3, 3), a = rnd(r, -2, 2);
      final ua = m * a + n;
      return signedQ(r, '함수 f(x) = (${lin(m, n)})³에 대하여 ${dAt(a)}의 값은?', 3 * ua * ua * m,
          '{g(x)}³의 도함수는 3{g(x)}²g′(x)예요. g(x) = ${fira(lin(m, n))} g(${numText(a)}) = ${numText(ua)}, g′(x) = ${fyo(numText(m))}. '
          '${dAt(a)} = 3 × ${par(ua)}² × ${par(m)} = ${fyo(numText(3 * ua * ua * m))}.');
    default:
      final a = rnd(r, -2, 3), p = nz(r, -5, 5), u = nz(r, -4, 4), v = nz(r, -4, 4);
      final ans = 2 * a * u + (a * a + p) * v;
      return signedQ(r, '다항함수 f(x)에 대하여 함수 g(x) = (${poly([1, 0, p])})f(x)이다. ${vAt(a)} = ${numText(u)}, ${dAt(a)} = ${numText(v)}일 때, ${dAt(a, 'g')}의 값은?', ans,
          '곱의 미분법으로 g′(x) = 2xf(x) + (${poly([1, 0, p])})f′(x)예요. ${dAt(a, 'g')} = ${numText(2 * a)} × ${par(u)} + ${par(a * a + p)} × ${par(v)} = ${fyo(numText(ans))}.');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final p = rnd(r, -4, 4), q = rnd(r, -5, 5);
      final (s, t) = pick<(int, int)>(r, const [(1, -1), (1, 2), (-1, 2), (0, 1), (-2, 1)]);
      final vs = 3 * s * s + 2 * p * s + q, vt = 3 * t * t + 2 * p * t + q;
      return signedQ(r, '함수 f(x) = x³ + ax² + bx에 대하여 ${dAt(s)} = ${numText(vs)}, ${dAt(t)} = ${numText(vt)}일 때, 상수 a, b에 대하여 a + b의 값은?', p + q,
          'f′(x) = 3x² + 2ax + ${fyo('b')}. ${dAt(s)} = ${numText(3 * s * s)}${termS(2 * s, 'a')} + b = ${numText(vs)}, '
          '${dAt(t)} = ${numText(3 * t * t)}${termS(2 * t, 'a')} + b = ${fyo(numText(vt))}. 두 식을 연립하면 a = ${numText(p)}, b = ${fira(numText(q))} a + b = ${fyo(numText(p + q))}.');
    case 1:
      if (r.nextBool()) {
        final (n, m) = twoDistinct(r, 2, 7);
        return numQ('lim_{x→1} {x${sup(n)} + x${sup(m)} − 2/x − 1}의 값은?', n + m,
            'f(x) = x${sup(n)} + x${fro(sup(m))} 놓으면 f(1) = 2라서 주어진 식은 lim_{x→1} {f(x) − f(1)/x − 1} = f′(1)이에요. f′(x) = ${_mono(n, n - 1)} + ${_mono(m, m - 1)}에서 f′(1) = ${fyo(n + m)}.');
      }
      final c = _cubic(r);
      final a = rnd(r, -2, 2);
      final v = polyAt(polyD(c), a);
      return signedQ(r, '함수 ${fDef(c)}에 대하여 lim_{x→${numText(a)}} {f(x) − f(${numText(a)})/${xm(a)}}의 값은?', v,
          '이 극한은 미분계수 ${dAt(a)}의 정의 그대로예요. ${_dWhy(c)}. x = ${feul(numText(a))} 넣으면 ${fyo(numText(v))}.');
    case 2:
      final n = rnd(r, 3, 8);
      final a = -n, b = n - 1;
      final kind = r.nextInt(3);
      final (label, ans) = switch (kind) { 0 => ('b − a', b - a), 1 => ('ab', a * b), _ => ('a + 2b', a + 2 * b) };
      return signedQ(r, '다항식 x${sup(n)} + ax + b가 (x − 1)²으로 나누어떨어질 때, 상수 a, b에 대하여 $label의 값은?', ans,
          'f(x) = x${sup(n)} + ax + b = (x − 1)²Q(x)로 놓으면 f(1) = 0이고, 미분한 f′(x) = 2(x − 1)Q(x) + (x − 1)²Q′(x)에서 f′(1) = 0이에요. '
          'f′(1) = $n + a = 0에서 a = ${fira(numText(a))} f(1) = 1 + a + b = 0에서 b = ${fyo(numText(b))}. $label = ${fyo(numText(ans))}.');
    default:
      final u = [nz(r, -2, 2), rnd(r, -4, 4)], v = [1, rnd(r, -3, 3), rnd(r, -4, 4)];
      final a = rnd(r, -2, 2);
      final ans = _prodAt(u, v, a);
      return signedQ(r, '두 함수 ${fDef(u)}, ${fDef(v, 'g')}에 대하여 lim_{h→0} {f(${_hArg(a, 1)})g(${_hArg(a, 1)}) − f(${numText(a)})g(${numText(a)})/h}의 값은?', ans,
          'h(x) = f(x)g(x)로 놓으면 주어진 식은 ${fyo(dAt(a, 'h'))}. ${_prodWhy(u, v, a)}.');
  }
}

final ElemTree _h2Diff2 = manuscriptTree(
  id: '고2-미분-02',
  title: '도함수와 다항함수의 미분법',
  codes: _codes2,
  summary: '도함수 f′(x)는 x마다 미분계수를 대응시키는 함수예요. (xⁿ)′ = nxⁿ⁻¹, 상수의 도함수는 0이고, 합 · 차 · 실수배는 각각 미분하며, '
      '곱은 {f(x)g(x)}′ = f′(x)g(x) + f(x)g′(x)로 미분해요.',
  stages: [
    stage('고2-미분-02', 'check', _check, '개념 이해', 25, 'H2-DF-02-K', _t2Check),
    stage('고2-미분-02', 'compute', _c, '다항함수 · 곱 · 거듭제곱의 미분', 40, 'H2-DF-02-C', _t2Calc),
    stage('고2-미분-02', 'compute2', _c, '미정계수 · 미분계수와 극한 · 나누어떨어질 조건', 55, 'H2-DF-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 접선의 방정식과 평균값 정리 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('곡선 y = f(x) 위의 점 (a, f(a))에서의 접선의 방정식은 y − f(a) = f′(a)(x − a)이다.', true,
      '접선은 점 (a, f(a))를 지나고 기울기가 f′(a)인 직선이에요. 한 점과 기울기로 직선의 방정식을 세운 거예요.'),
  ('곡선 y = f(x) 위의 점 (a, f(a))에서의 접선의 방정식은 y − f(a) = f(a)(x − a)이다.', false, '접선의 기울기는 함숫값 f(a)가 아니라 미분계수 f′(a)예요.'),
  ('함수 f(x)가 닫힌구간 [a, b]에서 연속이고 열린구간 (a, b)에서 미분가능하며 f(a) = f(b)이면 f′(c) = 0인 c가 열린구간 (a, b)에 적어도 하나 존재한다.', true,
      '롤의 정리예요. 양 끝의 y값이 같으면 그 사이 어딘가에 접선이 x축에 평행한 점이 있어요.'),
  ('함수 f(x)가 닫힌구간 [a, b]에서 연속이고 f(a) = f(b)이면 f′(c) = 0인 c가 열린구간 (a, b)에 반드시 존재한다.', false,
      '미분가능하다는 조건이 빠졌어요. f(x) = |x|는 [−1, 1]에서 연속이고 f(−1) = f(1)이지만 f′(c) = 0인 c가 없어요.'),
  ('평균값 정리는 평균변화율과 같은 미분계수를 갖는 점이 구간 안에 적어도 하나 있다는 뜻이다.', true,
      '{f(b) − f(a)/b − a} = f′(c)인 c가 열린구간 (a, b)에 있어요. 두 점을 잇는 직선과 평행한 접선이 있다는 뜻이에요.'),
  ('평균값 정리를 만족시키는 c는 항상 하나뿐이다.', false, '평균값 정리는 「적어도 하나」를 보장해요. 삼차함수처럼 c가 둘 이상인 경우도 있어요.'),
  ('롤의 정리는 평균값 정리에서 f(a) = f(b)인 경우이다.', true, 'f(a) = f(b)이면 평균변화율이 0이라 f′(c) = 0이 돼요.'),
  ('함수 f(x) = |x|는 닫힌구간 [−1, 1]에서 롤의 정리를 만족시킨다.', false, '|x|는 x = 0에서 미분가능하지 않아요. 그래서 롤의 정리의 조건을 만족시키지 않고, 실제로 f′(c) = 0인 c도 없어요.'),
  ('기울기가 m인 접선을 구할 때는 f′(t) = m을 만족시키는 접점의 x좌표 t부터 구한다.', true, '접점을 (t, f(t))로 놓고 접선의 기울기 f′(t)가 m과 같다는 식을 풀어요.'),
  ('곡선 밖의 한 점에서 곡선에 그은 접선은 언제나 하나뿐이다.', false, '점 (0, −1)에서 곡선 y = x²에는 접선을 두 개 그을 수 있어요. 접점을 (t, f(t))로 놓고 t의 개수를 세요.'),
  ('곡선 위의 점에서 그은 접선의 기울기가 m(m ≠ 0)일 때, 그 점에서 접선에 수직인 직선의 기울기는 −{1/m}이다.', true, '수직인 두 직선의 기울기의 곱은 −1이에요.'),
  ('곡선과 그 곡선 위의 한 점에서의 접선은 접점 말고는 만나지 않는다.', false, '곡선 y = x³ 위의 점 (1, 1)에서의 접선 y = 3x − 2는 점 (−2, −8)에서 곡선과 다시 만나요.'),
];

/// 접선 y = mx + n의 m, n.
(int, int) _tan(List<int> c, int a) {
  final m = polyAt(polyD(c), a);
  return (m, polyAt(c, a) - m * a);
}

String _tanWhy(List<int> c, int a) {
  final (m, n) = _tan(c, a);
  final fa = polyAt(c, a);
  return 'f(x) = ${fira(poly(c))} f′(x) = ${poly(polyD(c))}, 접선의 기울기는 ${dAt(a)} = ${fyo(numText(m))}. '
      '점 ${feul(pt(a, fa))} 지나니 y − ${par(fa)} = ${numText(m)}${xf(a)}, 정리하면 ${fyo(tanLine(m, n))}';
}

ElemProblem _tanSlopeOx(Random r) {
  final c = r.nextBool() ? _quad(r) : _cubic(r);
  final a = rnd(r, -2, 2);
  final (m, _) = _tan(c, a);
  final truth = r.nextBool();
  final shown = truth ? m : _off(r, m);
  return h1Ox('곡선 ${yDef(c)} 위의 점 ${pt(a, polyAt(c, a))}에서의 접선의 기울기는 ${numText(shown)}이다.', truth,
      '접선의 기울기는 미분계수예요. f′(x) = ${fira(poly(polyD(c)))} ${dAt(a)} = ${fyo(numText(m))}.');
}

ElemProblem _tanIcptOx(Random r) {
  final c = _cubic(r);
  final a = nz(r, -2, 2);
  final (_, n) = _tan(c, a);
  final truth = r.nextBool();
  final shown = truth ? n : _off(r, n);
  return h1Ox('곡선 ${yDef(c)} 위의 점 ${pt(a, polyAt(c, a))}에서의 접선의 y절편은 ${numText(shown)}이다.', truth, '${_tanWhy(c, a)}. y절편은 ${fyo(numText(n))}.');
}

ElemProblem _tanChoice(Random r) {
  final c = r.nextBool() ? _quad(r) : _cubic(r);
  var a = nz(r, -2, 2);
  // 기울기가 0인 점은 보기(기울기 · y절편 바꾸기)가 겹치니 피한다.
  while (_tan(c, a).$1 == 0) {
    a = nz(r, -2, 2);
  }
  final (m, n) = _tan(c, a);
  final fa = polyAt(c, a);
  return h1Choice(r, '곡선 ${yDef(c)} 위의 점 ${pt(a, fa)}에서의 접선의 방정식은?', tanLine(m, n),
      [tanLine(m, fa + m * a), tanLine(m, fa), tanLine(fa, fa - fa * a), tanLine(-m, fa + m * a), tanLine(m + 1, fa - (m + 1) * a), tanLine(m, n + 2), tanLine(m, n - 1)],
      '${_tanWhy(c, a)}.');
}

ElemProblem _mvtChoice(Random r) {
  if (r.nextInt(3) == 0) {
    final b = pick<int>(r, const [3, 6, 9]), k = rnd(r, -4, 4);
    final s2 = b * b ~/ 3;
    return radChoice(r, '함수 ${fDef([1, 0, k, 0])}에 대하여 닫힌구간 [0, $b]에서 평균값 정리를 만족시키는 실수 c의 값은?', s2, [b * b, s2 * 4, s2 ~/ 3 == 0 ? 2 : s2 ~/ 3, s2 + 1, s2 * 2],
        '평균변화율은 {f($b) − f(0)/$b} = ${numText(b * b + k)}이고 f′(c) = ${fyo('3c²${tail(k)}')}. 3c² = ${b * b}, c² = ${fira(s2)} 0 < c < $b에서 c = ${fyo(rad(s2))}.');
  }
  final c = _quad(r);
  final (a, b) = twoDistinct(r, -3, 4);
  final ans = Fr(a + b, 2);
  return frChoice(r, '함수 ${fDef(c)}에 대하여 닫힌구간 [${numText(a)}, ${numText(b)}]에서 평균값 정리를 만족시키는 실수 c의 값은?', ans,
      [fi(a + b), Fr(b - a, 2), fi(a), fi(b), Fr(a + b, 4)],
      '평균변화율은 ${_avgRate(c, a, b)}이고 f′(c) = ${fyo(lin(2 * c[0], c[1], 'c'))}. ${lin(2 * c[0], c[1], 'c')} = ${fira(_avgRate(c, a, b))} c = ${fyo(ans.text)}. 이차함수에서는 c가 늘 구간의 한가운데예요.');
}

/// 평균변화율 값 글.
String _avgRate(List<int> c, int a, int b) => numText((polyAt(c, b) - polyAt(c, a)) ~/ (b - a));

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _tanSlopeOx(r),
      2 => _tanIcptOx(r),
      3 => _tanChoice(r),
      _ => _mvtChoice(r),
    };

/// (x − u)²(x − w)를 펼친 계수.
List<int> _dbl(int u, int w) => polyMul(rootsQuad(u, u), [1, -w]);

ElemProblem _rolle(Random r) {
  while (true) {
    final u = rnd(r, -4, 4), w = u + pick<int>(r, const [3, -3, 6, -6]);
    if (w.abs() > 6) continue;
    final c = (u + 2 * w) ~/ 3;
    final lo = min(u, w), hi = max(u, w);
    return signedQ(r, '함수 ${fDef(_dbl(u, w))}에 대하여 닫힌구간 [${numText(lo)}, ${numText(hi)}]에서 롤의 정리를 만족시키는 실수 c의 값은?', c,
        'f(x) = ${fraseo('${xf(u)}²${xf(w)}')} f(${numText(lo)}) = f(${numText(hi)}) = 0이에요. 곱의 미분법으로 f′(x) = 2${xf(u)}${xf(w)} + ${xf(u)}² = ${xf(u)}(${lin(3, -u - 2 * w)})이고, '
        '열린구간 (${numText(lo)}, ${numText(hi)}) 안의 근은 c = ${fyo(numText(c))}.');
  }
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final c = _cubic(r);
      final a = rnd(r, -2, 2);
      final (m, n) = _tan(c, a);
      return signedQ(r, '곡선 ${yDef(c)} 위의 x = ${numText(a)}인 점에서의 접선의 방정식을 y = mx + n이라 할 때, 상수 m, n에 대하여 m + n의 값은?', m + n,
          '${_tanWhy(c, a)}. m + n = ${numText(m)} + ${par(n)} = ${fyo(numText(m + n))}.');
    case 1:
      final s = pick<int>(r, const [1, 1, -1, 2]), b = rnd(r, -4, 4), d = rnd(r, -5, 5), t = rnd(r, -3, 3);
      final c = [s, b, d];
      final m = 2 * s * t + b;
      final ans = polyAt(c, t) - m * t;
      return signedQ(r, '곡선 ${yDef(c)}에 접하고 기울기가 ${numText(m)}인 직선의 y절편은?', ans,
          '접점을 (t, f(t))로 놓으면 f′(t) = ${lin(2 * s, b, 't')} = ${fira(numText(m))} t = ${fyo(numText(t))}. 접점은 ${fira(pt(t, polyAt(c, t)))} '
          '접선은 ${fyo(tanLine(m, ans))}. y절편은 ${fyo(numText(ans))}.');
    case 2:
      final c = _quad(r);
      final (a, b) = twoDistinct(r, -3, 5);
      final ans = Fr(a + b, 2);
      return frOrSigned(r, '함수 ${fDef(c)}에 대하여 닫힌구간 [${numText(a)}, ${numText(b)}]에서 평균값 정리를 만족시키는 실수 c의 값은?', ans, [fi(a + b), Fr(b - a, 2), fi(a)],
          '평균변화율은 ${_avgRate(c, a, b)}이고 f′(c) = ${fyo(lin(2 * c[0], c[1], 'c'))}. ${lin(2 * c[0], c[1], 'c')} = ${fira(_avgRate(c, a, b))} c = ${fyo(ans.text)}.');
    default:
      return _rolle(r);
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final p = rnd(r, -3, 3), d = rnd(r, -3, 3), k = rnd(r, -6, 4);
        if (k - d >= p * p) continue;
        final sum = r.nextBool();
        final ans = sum ? 4 * p : 4 * (k - d);
        return signedQ(r, '점 ${pt(p, k)}에서 곡선 ${yDef([1, 0, d])}에 그은 두 접선의 기울기의 ${sum ? '합' : '곱'}은?', ans,
            '접점을 ${fro('(t, t²${tail(d)})')} 놓으면 접선은 y = ${fyo('2tx − t²${tail(d)}')}. 점 ${feul(pt(p, k))} 지나니 정리하면 ${poly([1, -2 * p, k - d], 't')} = 0이에요. '
            '판별식이 양수라 서로 다른 두 근 α, β가 있고, 두 접선의 기울기는 2α, 2β예요. 근과 계수의 관계로 α + β = ${numText(2 * p)}, αβ = ${fira(numText(k - d))} '
            '${sum ? '합은 2(α + β) = ${fyo(numText(ans))}' : '곱은 4αβ = ${fyo(numText(ans))}'}.');
      }
    case 1:
      while (true) {
        final b = rnd(r, -3, 3), cc = rnd(r, -4, 4), d = rnd(r, -4, 4), a = rnd(r, -2, 2);
        final rr = -b - 2 * a;
        if (rr == a) continue;
        final c = [1, b, cc, d];
        return signedQ(r, '곡선 ${yDef(c)} 위의 x = ${numText(a)}인 점에서의 접선이 이 곡선과 만나는 점 중 접점이 아닌 점의 x좌표는?', rr,
            '접선을 y = g(x)로 놓으면 f(x) − g(x) = 0은 x = ${feul(numText(a))} 중근으로 가져요. 남은 근을 k라 하면 f(x) − g(x) = ${xf(a)}²(x − k)예요. '
            'x²의 계수를 비교하면 −(${numText(2 * a)} + k) = ${fira(numText(b))} k = ${fyo(numText(rr))}.');
      }
    case 2:
      final s = rnd(r, -2, 2), cc = rnd(r, -6, 6), d = rnd(r, -4, 4);
      final c = [1, 3 * s, cc, d];
      final ans = cc - 3 * s * s;
      return signedQ(r, '곡선 ${yDef(c)}에 접하는 직선의 기울기의 최솟값은?', ans,
          '접선의 기울기는 f′(x) = ${fyo(poly(polyD(c)))}. 이차함수 f′(x) = 3${xf(-s)}²${tail(ans)}의 최솟값은 x = ${numText(-s)}일 때 ${fyo(numText(ans))}.');
    default:
      if (r.nextBool()) {
        final m = 2 * nz(r, -3, 3), n = rnd(r, -5, 5);
        final k = n + m * m ~/ 4;
        return signedQ(r, '직선 ${fga(tanLine(m, n))} 곡선 y = x² + k에 접할 때, 상수 k의 값은?', k,
            'x² + k = ${lin(m, n)}, 곧 x² ${m > 0 ? '−' : '+'} ${coefOf(m.abs(), 'x')} + k${tail(-n)} = 0이 중근을 가져야 해요. '
            '판별식 ${par(m)}² − ${n == 0 ? '4k' : '4(k${tail(-n)})'} = 0에서 k = ${fyo(numText(k))}.');
      }
      final b = rnd(r, -3, 3), cc = rnd(r, -4, 4), a = nz(r, -2, 2);
      final c = [1, b, cc, 0];
      final (_, n) = _tan(c, a);
      return signedQ(r, '곡선 ${yDef(c)} 위의 x = ${numText(a)}인 점에서의 접선의 y절편은?', n, '${_tanWhy(c, a)}. y절편은 ${fyo(numText(n))}.');
  }
}

final ElemTree _h2Diff3 = manuscriptTree(
  id: '고2-미분-03',
  title: '접선의 방정식과 평균값 정리',
  codes: _codes3,
  summary: '곡선 y = f(x) 위의 점 (a, f(a))에서의 접선은 y − f(a) = f′(a)(x − a)예요. 접점을 모르면 (t, f(t))로 놓고 조건을 세워요. '
      '롤의 정리와 평균값 정리는 평균변화율과 같은 미분계수를 갖는 점이 구간 안에 있다는 것을 보장해요.',
  stages: [
    stage('고2-미분-03', 'check', _check, '개념 이해', 25, 'H2-DF-03-K', _t3Check),
    stage('고2-미분-03', 'compute', _c, '접선의 방정식 · 평균값 정리 · 롤의 정리', 45, 'H2-DF-03-C', _t3Calc),
    stage('고2-미분-03', 'compute2', _c, '곡선 밖의 점에서 그은 접선 · 다시 만나는 점 · 접할 조건', 60, 'H2-DF-03-D', _t3Deep),
  ],
);

// ───────────────────────── 04 함수의 증가 · 감소와 극대 · 극소 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('열린구간 (a, b)에서 f′(x) > 0이면 함수 f(x)는 이 구간에서 증가한다.', true, '접선의 기울기가 늘 양수이면 x가 커질 때 y값도 커져요.'),
  ('함수 f(x)가 열린구간 (a, b)에서 증가하면 이 구간의 모든 x에서 f′(x) > 0이다.', false, 'f(x) = x³은 실수 전체에서 증가하지만 f′(0) = 0이에요. 증가해도 f′(x) = 0인 점이 있을 수 있어요.'),
  ('미분가능한 함수 f(x)가 열린구간 (a, b)에서 증가하면 이 구간의 모든 x에서 f′(x) ≥ 0이다.', true, '증가하는 곳에서 기울기는 음수가 될 수 없어요. 0이 되는 점은 있을 수 있어서 등호가 붙어요.'),
  ('f′(a) = 0이면 함수 f(x)는 x = a에서 반드시 극값을 갖는다.', false, 'f(x) = x³은 f′(0) = 0이지만 x = 0의 좌우에서 f′(x)의 부호가 바뀌지 않아 극값이 없어요.'),
  ('미분가능한 함수 f(x)가 x = a에서 극값을 가지면 f′(a) = 0이다.', true, '극대나 극소인 점에서는 접선이 x축에 평행해요. 그래서 미분계수가 0이에요.'),
  ('x = a의 좌우에서 f′(x)의 부호가 양에서 음으로 바뀌면 함수 f(x)는 x = a에서 극대이다.', true, '증가하다가 감소하니 x = a가 언덕 꼭대기예요.'),
  ('x = a의 좌우에서 f′(x)의 부호가 음에서 양으로 바뀌면 함수 f(x)는 x = a에서 극대이다.', false, '감소하다가 증가하니 x = a는 골짜기, 곧 극소예요.'),
  ('함수의 극댓값은 항상 극솟값보다 크다.', false, '극댓값은 그 점 둘레에서만 가장 큰 값이라, 다른 곳의 극솟값보다 작을 수도 있어요.'),
  ('함수 f(x) = x³은 x = 0에서 극값을 갖지 않는다.', true, 'f′(x) = 3x² ≥ 0이라 x = 0의 좌우에서 계속 증가해요. 부호가 바뀌지 않아 극값이 없어요.'),
  ('함수 f(x) = x³은 x = 0에서 극솟값을 갖는다.', false, 'x < 0에서도 x > 0에서도 증가해요. 감소하다 증가하는 곳이 아니라 극솟값이 아니에요.'),
  ('최고차항의 계수가 양수인 삼차함수 f(x)가 극값을 가지면 극댓값이 극솟값보다 크다.', true, '왼쪽 극대점에서 오른쪽 극소점까지 계속 감소하니 극댓값이 극솟값보다 커요.'),
  ('모든 삼차함수는 극댓값과 극솟값을 모두 갖는다.', false, 'f(x) = x³ + x는 f′(x) = 3x² + 1 > 0이라 계속 증가해서 극값이 없어요.'),
  ('최고차항의 계수가 양수인 삼차함수 f(x)가 실수 전체의 집합에서 증가하려면 이차방정식 f′(x) = 0의 판별식 D가 D ≤ 0이어야 한다.', true,
      '모든 x에서 f′(x) ≥ 0이어야 해요. 아래로 볼록한 이차함수 f′(x)가 x축 아래로 내려가지 않으려면 D ≤ 0이에요.'),
  ('이차함수는 극값을 갖지 않는다.', false, '이차함수는 꼭짓점에서 도함수의 부호가 바뀌어 극값을 하나 가져요.'),
];

/// 2x³ − 3(p + q)x² + 6pqx + k의 극댓값 · 극솟값(p < q).
(int, int) _mm(List<int> c, int p, int q) => (polyAt(c, p), polyAt(c, q));

/// 극값 x = p, q(p < q, 간격 1~4)를 고른다.
(int, int) _pq(Random r, {int lo = -3, int hi = 3, int gap = 4}) {
  while (true) {
    final (p, q) = twoDistinct(r, lo, hi);
    if (q - p <= gap) return (p, q);
  }
}

String _cubicWhy(List<int> c, int p, int q) {
  final (mx, mn) = _mm(c, p, q);
  return 'f′(x) = ${poly(polyD(c))} = 6${xf(p)}${fira(xf(q))} x = ${numText(p)}의 좌우에서 f′(x)의 부호가 양에서 음으로, x = ${numText(q)}의 좌우에서 음에서 양으로 바뀌어요. '
      '극댓값은 f(${numText(p)}) = ${numText(mx)}, 극솟값은 f(${numText(q)}) = ${fyo(numText(mn))}';
}

ElemProblem _incOx(Random r) {
  while (true) {
    final (p, q) = _pq(r);
    final c = cubicPQ(p, q, rnd(r, -3, 3));
    final inc = r.nextBool(), truth = r.nextBool();
    final ivs = <(int, int)>[
      for (var u = -4; u <= 4; u++)
        for (final w in [u + 1, u + 2])
          if (w <= 4 && (inc ? (w <= p || u >= q) : (p <= u && w <= q)) == truth) (u, w),
    ];
    if (ivs.isEmpty) continue;
    final (u, w) = pick(r, ivs);
    return h1Ox('함수 ${fen(fDef(c))} 열린구간 (${numText(u)}, ${numText(w)})에서 ${inc ? '증가' : '감소'}한다.', truth,
        'f′(x) = 6${xf(p)}${fira(xf(q))} x ≤ ${numText(p)} 또는 x ≥ ${numText(q)}에서 증가하고 ${numText(p)} ≤ x ≤ ${numText(q)}에서 감소해요. '
        '열린구간 ${truth ? '${fen('(${numText(u)}, ${numText(w)})')} 그 안에 들어 있어요' : '(${numText(u)}, ${numText(w)})에는 ${inc ? '감소하는' : '증가하는'} 부분이 섞여 있어요'}.');
  }
}

ElemProblem _extOx(Random r) {
  final (p, q) = _pq(r);
  final c = cubicPQ(p, q, rnd(r, -3, 3));
  final isMax = r.nextBool(), truth = r.nextBool();
  final s = truth ? (isMax ? p : q) : (r.nextBool() ? (isMax ? q : p) : pick<int>(r, [for (var v = -4; v <= 4; v++) if (v != p && v != q) v]));
  return h1Ox('함수 ${fen(fDef(c))} x = ${numText(s)}에서 ${isMax ? '극댓값' : '극솟값'}을 갖는다.', truth, '${_cubicWhy(c, p, q)}.');
}

ElemProblem _extChoice(Random r) {
  final (p, q) = _pq(r);
  final c = cubicPQ(p, q, rnd(r, -5, 5));
  final (mx, mn) = _mm(c, p, q);
  final isMax = r.nextBool();
  return intChoice(r, '함수 ${fDef(c)}의 ${isMax ? '극댓값' : '극솟값'}은?', isMax ? mx : mn, '${_cubicWhy(c, p, q)}.', extra: [isMax ? mn : mx, -(isMax ? mx : mn)]);
}

/// a² ≤ 3c인 정수 a의 개수.
int _incCount(int c) {
  var n = 0;
  for (var a = -20; a <= 20; a++) {
    if (a * a <= 3 * c) n++;
  }
  return n;
}

ElemProblem _monoChoice(Random r) {
  // c = 1이면 문제 글에 숫자가 없어 세션 중복 판정이 보기까지 보게 되니 2부터.
  final c = rnd(r, 2, 12);
  final up = r.nextBool();
  final ans = _incCount(c);
  final f = up ? 'x³ + ax² + ${coefOf(c, 'x')}' : '−x³ + ax² − ${coefOf(c, 'x')}';
  return countChoice(r, '함수 f(x) = $f가 실수 전체의 집합에서 ${up ? '증가' : '감소'}하도록 하는 정수 a의 개수는?', ans,
      '${up ? 'f′(x) = 3x² + 2ax + ${fga(c)} 모든 x에서 0 이상' : 'f′(x) = −3x² + 2ax − ${fga(c)} 모든 x에서 0 이하'}이어야 해요. '
      '이차방정식 f′(x) = 0의 판별식이 {D/4} = a² − ${3 * c} ≤ 0, 곧 a² ≤ ${fyo(3 * c)}. 이것을 만족시키는 정수 a는 $ans개예요.');
}

ElemProblem _t4Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t4Facts),
      1 => _incOx(r),
      2 => _extOx(r),
      3 => _extChoice(r),
      _ => _monoChoice(r),
    };

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (p, q) = _pq(r, gap: 3);
      final c = cubicPQ(p, q, rnd(r, -5, 5));
      final (mx, mn) = _mm(c, p, q);
      final plus = r.nextBool();
      return signedQ(r, '함수 ${fDef(c)}의 극댓값을 M, 극솟값을 m이라 할 때, ${plus ? 'M + m' : 'M − m'}의 값은?', plus ? mx + mn : mx - mn,
          '${_cubicWhy(c, p, q)}. ${plus ? 'M + m' : 'M − m'} = ${numText(mx)} ${plus ? '+' : '−'} ${par(mn)} = ${fyo(numText(plus ? mx + mn : mx - mn))}.');
    case 1:
      final (p, q) = _pq(r);
      final up = r.nextBool();
      final base = cubicPQ(p, q, 0);
      final c = [for (final v in base) up ? -v : v]..[3] = rnd(r, -4, 4);
      final sum = r.nextBool();
      final ans = sum ? p + q : p * q;
      return signedQ(r, '함수 ${fga(fDef(c))} ${up ? '증가' : '감소'}하는 구간이 닫힌구간 [α, β]일 때, ${sum ? 'α + β' : 'αβ'}의 값은?', ans,
          'f′(x) = ${poly(polyD(c))} = ${up ? '−6' : '6'}${xf(p)}${fyo(xf(q))}. ${numText(p)} ≤ x ≤ ${numText(q)}에서 f′(x) ${up ? '≥' : '≤'} 0이라 α = ${numText(p)}, β = ${fyo(numText(q))}. '
          '${sum ? 'α + β' : 'αβ'} = ${fyo(numText(ans))}.');
    case 2:
      final (p, q) = _pq(r);
      final k = rnd(r, -5, 5);
      final a = -3 * (p + q), b = 6 * p * q;
      final plus = r.nextBool();
      return signedQ(r, '함수 f(x) = ${fga('2x³ + ax² + bx${tail(k)}')} x = ${numText(p)}, x = ${numText(q)}에서 극값을 가질 때, 상수 a, b에 대하여 ${plus ? 'a + b' : 'a − b'}의 값은?', plus ? a + b : a - b,
          '극값을 갖는 x에서 f′(x) = 6x² + 2ax + b = 0이라 ${numText(p)}, ${fen(numText(q))} 6x² + 2ax + b = 0의 두 근이에요. '
          '근과 계수의 관계로 −{2a/6} = ${numText(p + q)}, {b/6} = ${fira(numText(p * q))} a = ${numText(a)}, b = ${fyo(numText(b))}. ${plus ? 'a + b' : 'a − b'} = ${fyo(numText(plus ? a + b : a - b))}.');
    default:
      while (true) {
        final (p, q) = twoDistinct(r, -2, 2);
        if (p == 0 || q == 0) continue;
        final c = quarticPQ(p, q, rnd(r, -4, 4));
        final s = [0, p, q]..sort();
        final askMax = r.nextBool();
        final ans = askMax ? polyAt(c, s[1]) : polyAt(c, s[0]) + polyAt(c, s[2]);
        return signedQ(r, '함수 ${fDef(c)}의 ${askMax ? '극댓값' : '모든 극솟값의 합'}은?', ans,
            'f′(x) = ${poly(polyD(c))} = 12x${xf(p)}${fyo(xf(q))}. f′(x) = 0인 x는 ${numText(s[0])}, ${numText(s[1])}, ${fen(numText(s[2]))} 부호가 음 → 양 → 음 → 양으로 바뀌어요. '
            'x = ${numText(s[1])}에서 극대, x = ${numText(s[0])}, ${numText(s[2])}에서 극소라 '
            '${askMax ? '극댓값은 f(${numText(s[1])}) = ${fyo(numText(ans))}' : '극솟값의 합은 ${numText(polyAt(c, s[0]))} + ${par(polyAt(c, s[2]))} = ${fyo(numText(ans))}'}.');
      }
  }
}

/// a² > 3c인 1 이상 10 이하의 자연수 a의 개수.
int _extCount(int c) {
  var n = 0;
  for (var a = 1; a <= 10; a++) {
    if (a * a > 3 * c) n++;
  }
  return n;
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (p, q) = _pq(r, gap: 3);
      final base = cubicPQ(p, q, 0);
      final (bx, bn) = _mm(base, p, q);
      final mx = rnd(r, -6, 10), k = mx - bx;
      final askMin = r.nextBool();
      final shown = askMin ? mx : bn + k;
      final ans = askMin ? bn + k : mx;
      return signedQ(r, '함수 f(x) = ${poly(base)} + k의 ${askMin ? '극댓값' : '극솟값'}이 ${numText(shown)}일 때, ${askMin ? '극솟값' : '극댓값'}은? (단, k는 상수이다.)', ans,
          'f′(x) = 6${xf(p)}${fira(xf(q))} x = ${numText(p)}에서 극대, x = ${numText(q)}에서 극소예요. f(${numText(p)}) = ${numText(bx)} + k, f(${numText(q)}) = ${numText(bn)} + ${fyo('k')}. '
          '${askMin ? '${numText(bx)} + k = ${numText(mx)}' : '${numText(bn)} + k = ${numText(bn + k)}'}에서 k = ${fira(numText(k))} 구하는 값은 ${fyo(numText(ans))}.');
    case 1:
      final c = rnd(r, 1, 30);
      final ans = _extCount(c);
      return numQ('함수 f(x) = x³ + ax² + ${coefOf(c, 'x')}가 극값을 갖도록 하는 10 이하의 자연수 a의 개수는?', ans,
          '극값을 가지려면 f′(x) = 3x² + 2ax + $c의 부호가 바뀌어야 해서 판별식 {D/4} = a² − ${3 * c} > 0이에요. a² > ${feul(3 * c)} 만족시키는 10 이하의 자연수 a는 $ans개예요.');
    case 2:
      final s = pick<int>(r, const [1, -1]);
      final (r1, r2) = _pq(r);
      final askMax = r.nextBool();
      final ans = (askMax == (s > 0)) ? r1 : r2;
      return signedQ(r, '다항함수 f(x)의 도함수 y = f′(x)의 그래프가 그림과 같을 때, 함수 f(x)가 ${askMax ? '극대' : '극소'}가 되는 x의 값은?', ans,
          '그래프에서 f′(x) = 0인 x는 ${numText(r1)}, ${fyo(numText(r2))}. ${s > 0 ? 'f′(x)는 x < ${numText(r1)}에서 양수, ${numText(r1)} < x < ${numText(r2)}에서 음수, x > ${numText(r2)}에서 양수' : 'f′(x)는 x < ${numText(r1)}에서 음수, ${numText(r1)} < x < ${numText(r2)}에서 양수, x > ${numText(r2)}에서 음수'}예요. '
          '부호가 ${askMax ? '양에서 음으로' : '음에서 양으로'} 바뀌는 x = ${numText(ans)}에서 ${askMax ? '극대' : '극소'}예요.',
          figure: derivFigure(s, r1, r2));
    default:
      final a = rnd(r, 1, 3), form = r.nextInt(3), k = rnd(r, -3, 3);
      final f = switch (form) { 0 => 'x³ − 3a²x', 1 => 'x³ − 3ax²', _ => 'x³ − 3a²x${tail(k)}' };
      final why = form == 1
          ? 'f′(x) = 3x² − 6ax = 3x(x − 2a)라서 x = 0에서 극대, x = 2a에서 극소예요. 차는 f(0) − f(2a) = 0 − (8a³ − 12a³) = 4a³이에요.'
          : 'f′(x) = 3x² − 3a² = 3(x + a)(x − a)라서 x = −a에서 극대, x = a에서 극소예요. 차는 f(−a) − f(a) = 2a³ − (−2a³) = 4a³이에요.';
      return numQ('함수 f(x) = $f의 극댓값과 극솟값의 차가 ${4 * a * a * a}일 때, 양수 a의 값은?', a, '$why 4a³ = ${fira(4 * a * a * a)} a³ = ${a * a * a}, a = ${fyo(a)}.');
  }
}

final ElemTree _h2Diff4 = manuscriptTree(
  id: '고2-미분-04',
  title: '함수의 증가 · 감소와 극대 · 극소',
  codes: _codes4,
  summary: 'f′(x) > 0인 구간에서는 증가, f′(x) < 0인 구간에서는 감소해요. f′(a) = 0이고 x = a의 좌우에서 f′(x)의 부호가 양에서 음으로 바뀌면 극대, '
      '음에서 양으로 바뀌면 극소예요. 부호가 바뀌지 않으면 f′(a) = 0이어도 극값이 아니에요.',
  stages: [
    stage('고2-미분-04', 'check', _check, '개념 이해', 25, 'H2-DF-04-K', _t4Check),
    stage('고2-미분-04', 'compute', _c, '삼차 · 사차함수의 극값 · 증가와 감소의 구간', 45, 'H2-DF-04-C', _t4Calc),
    stage('고2-미분-04', 'compute2', _c, '극값 조건 · 도함수의 그래프 · 극값이 있을 조건', 60, 'H2-DF-04-D', _t4Deep),
  ],
);

// ───────────────────────── 05 도함수의 활용 ─────────────────────────

const List<_Fact> _t5Facts = [
  ('방정식 f(x) = k의 서로 다른 실근의 개수는 곡선 y = f(x)와 직선 y = k의 교점의 개수와 같다.', true, '교점의 x좌표가 곧 방정식의 실근이라 개수가 같아요.'),
  ('방정식 f(x) = g(x)의 실근은 두 곡선 y = f(x), y = g(x)의 교점의 y좌표이다.', false, '실근은 교점의 x좌표예요. y좌표는 그때의 함숫값이에요.'),
  ('방정식 f(x) = g(x)의 실근은 두 곡선 y = f(x), y = g(x)의 교점의 x좌표이다.', true, '두 곡선이 만나는 점에서는 같은 x에서 y값이 같아요. 그 x가 f(x) = g(x)를 만족시켜요.'),
  ('모든 실수 x에 대하여 f(x) ≥ 0임을 보이려면 f(x)의 최솟값이 0 이상임을 보이면 된다.', true, '가장 작은 값이 0 이상이면 나머지 값도 모두 0 이상이에요.'),
  ('닫힌구간에서 다항함수의 최댓값은 항상 극댓값이다.', false, '양 끝값이 극댓값보다 클 수 있어요. 극값과 양 끝값을 모두 비교해야 해요.'),
  ('닫힌구간에서 다항함수의 최댓값은 극댓값과 양 끝값 중에서 가장 큰 값이다.', true, '최댓값 후보는 구간 안의 극댓값과 양 끝값이에요. 그중 가장 큰 값을 골라요.'),
  ('수직선 위를 움직이는 점의 위치 x를 시각 t에 대하여 미분하면 속도를 얻는다.', true, '속도는 위치의 순간변화율이라 위치를 t에 대하여 미분해요.'),
  ('수직선 위를 움직이는 점의 속도를 시각 t에 대하여 미분하면 위치를 얻는다.', false, '속도를 미분하면 가속도예요. 위치를 미분해야 속도가 나와요.'),
  ('수직선 위를 움직이는 점의 속도를 시각 t에 대하여 미분하면 가속도를 얻는다.', true, '가속도는 속도의 순간변화율이에요.'),
  ('수직선 위를 움직이는 점의 속도가 0인 순간에는 항상 운동 방향이 바뀐다.', false, '속도가 0이어도 그 앞뒤에서 부호가 같으면 방향은 그대로예요. 부호가 바뀌어야 방향이 바뀌어요.'),
  ('수직선 위를 움직이는 점의 속도의 부호가 바뀌는 순간 점은 운동 방향을 바꾼다.', true, '속도가 양수이면 오른쪽, 음수이면 왼쪽으로 움직여요. 부호가 바뀌면 방향이 바뀌어요.'),
  ('삼차방정식은 항상 서로 다른 세 실근을 갖는다.', false, 'x³ + x = 0은 x(x² + 1) = 0이라 실근이 x = 0 하나뿐이에요.'),
  ('삼차함수 f(x)의 극댓값과 극솟값의 곱이 음수이면 방정식 f(x) = 0은 서로 다른 세 실근을 갖는다.', true, '극댓값은 x축 위, 극솟값은 x축 아래라 그래프가 x축과 세 번 만나요.'),
  ('수직선 위를 움직이는 점의 속력은 음수일 수 있다.', false, '속력은 속도의 절댓값이라 0 이상이에요. 음수가 될 수 있는 것은 속도예요.'),
];

/// 삼차함수 2x³ − 3(p + q)x² + 6pqx (p < q)의 극댓값 M, 극솟값 m을 이용하는 근의 개수.
int _roots(int k, int mx, int mn) => k > mx || k < mn ? 1 : (k == mx || k == mn ? 2 : 3);

String _rootWhy(List<int> c, int p, int q, int k) {
  final (mx, mn) = _mm(c, p, q);
  final n = _roots(k, mx, mn);
  return '${_cubicWhy(c, p, q)}. 직선 y = ${fga(numText(k))} ${k > mx ? '극댓값보다 위에' : k < mn ? '극솟값보다 아래에' : k == mx ? '극댓값에 닿아' : k == mn ? '극솟값에 닿아' : '극댓값과 극솟값 사이에'} 있어 곡선과 $n번 만나요';
}

ElemProblem _rootOx(Random r) {
  final (p, q) = _pq(r, gap: 3);
  final pq = q - p < 2 ? (p, p + 2) : (p, q);
  final c = cubicPQ(pq.$1, pq.$2, 0);
  final (mx, mn) = _mm(c, pq.$1, pq.$2);
  final truth = r.nextBool();
  final k = truth ? rnd(r, mn + 1, mx - 1) : pick<int>(r, [mx, mn, mx + 1, mx + 2, mn - 1, mn - 3]);
  return h1Ox('방정식 ${poly(c)} = ${fen(numText(k))} 서로 다른 세 실근을 갖는다.', truth, '${_rootWhy(c, pq.$1, pq.$2, k)}.');
}

ElemProblem _velOx(Random r) {
  final c = [1, rnd(r, -4, 3), rnd(r, -5, 5), 0];
  final a = rnd(r, 0, 4);
  final acc = r.nextBool();
  final v = acc ? 6 * a + 2 * c[1] : polyAt(polyD(c), a);
  final truth = r.nextBool();
  final shown = truth ? v : _off(r, v);
  return h1Ox('수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 위치 x가 x = ${poly(c, 't')}일 때, 시각 t = $a에서 점 P의 ${acc ? '가속도' : '속도'}는 ${numText(shown)}이다.', truth,
      '속도는 v = {dx/dt} = ${fira(poly(polyD(c), 't'))} ${acc ? '가속도는 {dv/dt} = ${fyo(poly(polyD(polyD(c)), 't'))}. t = $a에서 가속도는 ${fyo(numText(v))}' : 't = $a에서 속도는 ${fyo(numText(v))}'}.');
}

ElemProblem _rootCountChoice(Random r) {
  final (p, q) = _pq(r, gap: 3);
  final c = cubicPQ(p, q, 0);
  final (mx, mn) = _mm(c, p, q);
  final k = pick<int>(r, [mx, mn, mx + 1, mn - 1, if (mx - mn >= 2) mn + 1, if (mx - mn >= 2) mx - 1]);
  final n = _roots(k, mx, mn);
  return countChoice(r, '방정식 ${poly(c)} = ${numText(k)}의 서로 다른 실근의 개수는?', n, '${_rootWhy(c, p, q, k)}. 서로 다른 실근은 $n개예요.');
}

/// 닫힌구간 [s, e]에서 다항식의 최댓값 · 최솟값(정수 점에서 극값을 갖는 삼차 [cubicPQ]).
(int, int) _closedMaxMin(List<int> c, int p, int q, int s, int e) {
  final cand = [polyAt(c, s), polyAt(c, e), if (p > s && p < e) polyAt(c, p), if (q > s && q < e) polyAt(c, q)];
  return (cand.reduce(max), cand.reduce(min));
}

String _closedWhy(List<int> c, int p, int q, int s, int e) {
  final (mx, mn) = _closedMaxMin(c, p, q, s, e);
  final inner = [for (final v in [p, q]) if (v > s && v < e) v];
  return 'f′(x) = 6${xf(p)}${fira(xf(q))} 구간 안에서 f′(x) = 0인 x는 ${inner.isEmpty ? '없어요' : fyo(inner.map(numText).join(', '))}. '
      '후보는 ${fgo([for (final v in [s, ...inner, e]) 'f(${numText(v)}) = ${numText(polyAt(c, v))}'].join(', '))}, 이 가운데 최댓값은 ${numText(mx)}, 최솟값은 ${fyo(numText(mn))}';
}

ElemProblem _maxMinChoice(Random r) {
  final (p, q) = _pq(r, gap: 3);
  final c = cubicPQ(p, q, rnd(r, -4, 4));
  final s = rnd(r, p - 2, p), e = rnd(r, q, q + 2);
  final (mx, mn) = _closedMaxMin(c, p, q, s, e);
  final askMax = r.nextBool();
  return intChoice(r, '닫힌구간 [${numText(s)}, ${numText(e)}]에서 함수 ${fDef(c)}의 ${askMax ? '최댓값' : '최솟값'}은?', askMax ? mx : mn, '${_closedWhy(c, p, q, s, e)}.',
      extra: [askMax ? polyAt(c, p) : polyAt(c, q), askMax ? mn : mx]);
}

ElemProblem _t5Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t5Facts),
      1 => _rootOx(r),
      2 => _velOx(r),
      3 => _rootCountChoice(r),
      _ => _maxMinChoice(r),
    };

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (p, q0) = _pq(r, gap: 3);
      final q = q0 - p < 2 ? p + 2 : q0;
      final c = cubicPQ(p, q, 0);
      final (mx, mn) = _mm(c, p, q);
      return numQ('방정식 ${poly(c)} = k가 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?', mx - mn - 1,
          '${_cubicWhy(c, p, q)}. 직선 y = k가 곡선과 세 번 만나려면 ${numText(mn)} < k < ${fira(numText(mx))} 정수 k는 ${mx - mn - 1}개예요.');
    case 1:
      final (p, q) = _pq(r, gap: 3);
      final c = cubicPQ(p, q, rnd(r, -4, 4));
      final s = rnd(r, p - 2, p + 1), e = rnd(r, max(s + 1, q - 1), q + 2);
      final (mx, mn) = _closedMaxMin(c, p, q, s, e);
      final what = r.nextInt(3);
      final (label, ans) = switch (what) { 0 => ('최댓값과 최솟값의 합', mx + mn), 1 => ('최댓값', mx), _ => ('최솟값', mn) };
      return signedQ(r, '닫힌구간 [${numText(s)}, ${numText(e)}]에서 함수 ${fDef(c)}의 $label은?', ans, '${_closedWhy(c, p, q, s, e)}. 구하는 값은 ${fyo(numText(ans))}.');
    case 2:
      switch (r.nextInt(3)) {
        case 0:
          final c = [1, rnd(r, -4, 3), rnd(r, -5, 5), 0];
          final a = rnd(r, 0, 4);
          final v = 6 * a + 2 * c[1];
          return signedQ(r, '수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 위치 x가 x = ${poly(c, 't')}일 때, 시각 t = $a에서 점 P의 가속도는?', v,
              '속도는 v = ${fira(poly(polyD(c), 't'))} 가속도는 a = ${fyo(poly(polyD(polyD(c)), 't'))}. t = ${feul(numText(a))} 넣으면 ${fyo(numText(v))}.');
        case 1:
          final c = [1, rnd(r, -4, 3), rnd(r, -5, 5), 0];
          final a = rnd(r, 0, 4);
          final v = polyAt(polyD(c), a);
          return signedQ(r, '수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 위치 x가 x = ${poly(c, 't')}일 때, 시각 t = $a에서 점 P의 속도는?', v,
              '속도는 v = ${fyo(poly(polyD(c), 't'))}. t = ${feul(numText(a))} 넣으면 ${fyo(numText(v))}.');
        default:
          final (p, q) = _pq(r, lo: 1, hi: 5);
          final c = cubicPQ(p, q, 0);
          return numQ('수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 위치 x가 x = ${poly(c, 't')}일 때, 점 P가 운동 방향을 바꾸는 모든 시각의 합은?', p + q,
              '속도는 v = ${poly(polyD(c), 't')} = 6(t − $p)(t − $q)예요. t = $p, t = $q의 좌우에서 속도의 부호가 바뀌어 운동 방향을 바꿔요. 합은 ${fyo(p + q)}.');
      }
    default:
      switch (r.nextInt(3)) {
        case 0:
          final a = rnd(r, 1, 4);
          return numQ('x ≥ 0인 모든 실수 x에 대하여 부등식 x³ − ${3 * a * a}x + k ≥ 0이 성립하도록 하는 실수 k의 최솟값은?', 2 * a * a * a,
              'f(x) = x³ − ${3 * a * a}x + k로 놓으면 f′(x) = 3(x + $a)(x − $a)라서 x ≥ 0에서 x = $a일 때 최소예요. 최솟값 f($a) = k − ${2 * a * a * a} ≥ 0에서 k ≥ ${fyo(2 * a * a * a)}. 최솟값은 ${fyo(2 * a * a * a)}.');
        case 1:
          final a = pick<int>(r, const [1, 2, -1, -2]);
          final c3 = 4 * a * a * a;
          final k = 3 * a * a * a * a;
          return numQ('모든 실수 x에 대하여 부등식 x⁴ ${c3 > 0 ? '−' : '+'} ${c3.abs()}x + k ≥ 0이 성립하도록 하는 실수 k의 최솟값은?', k,
              'f(x) = x⁴ ${c3 > 0 ? '−' : '+'} ${c3.abs()}x + k로 놓으면 f′(x) = 4x³ ${c3 > 0 ? '−' : '+'} ${c3.abs()} = 4(x³ ${a > 0 ? '−' : '+'} ${(a * a * a).abs()})라서 x = ${numText(a)}에서 최소예요. '
              'f(${numText(a)}) = k − ${fga(k)} 0 이상이어야 하니 k의 최솟값은 ${fyo(k)}.');
        default:
          final a = rnd(r, 1, 3);
          final k = a * a * a * a;
          return numQ('모든 실수 x에 대하여 부등식 x⁴ − ${2 * a * a}x² + k ≥ 0이 성립하도록 하는 실수 k의 최솟값은?', k,
              'f(x) = x⁴ − ${2 * a * a}x² + k로 놓으면 f′(x) = 4x(x + $a)(x − $a)라서 x = ±$a에서 최소예요. f($a) = k − ${fga(k)} 0 이상이어야 하니 k의 최솟값은 ${fyo(k)}.');
      }
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (p, q) = _pq(r, gap: 3);
      final c = cubicPQ(p, q, 0);
      final (mx, mn) = _mm(c, p, q);
      return signedQ(r, '방정식 ${poly(c)} = k가 서로 다른 두 실근을 갖도록 하는 모든 실수 k의 값의 합은?', mx + mn,
          '${_cubicWhy(c, p, q)}. 직선 y = k가 극대점이나 극소점에 닿을 때 서로 다른 실근이 2개라 k = ${numText(mx)} 또는 k = ${fyo(numText(mn))}. 합은 ${fyo(numText(mx + mn))}.');
    case 1:
      final p = rnd(r, 1, 5), s = pick<int>(r, const [1, -1, 2]);
      final c = [s, -s * p, 0, 0];
      return signedQ(r, '수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 위치 x가 x = ${poly(c, 't')}일 때, 점 P가 출발한 후 다시 원점을 지나는 순간의 속도는?', s * p * p,
          'x = ${fira('${coefOf(s, 't²')}(t − $p)')} 출발한 뒤 x = 0이 되는 때는 t = ${fyo(p)}. 속도는 v = ${fira(poly(polyD(c), 't'))} t = $p에서 ${fyo(numText(s * p * p))}.');
    case 2:
      final (p, q) = _pq(r, lo: 1, hi: 5, gap: 3);
      final c = cubicPQ(p, q, 0);
      final second = r.nextBool();
      final t = second ? q : p;
      final ans = 12 * t - 6 * (p + q);
      return signedQ(r, '수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 위치 x가 x = ${poly(c, 't')}일 때, 점 P가 ${second ? '두' : '첫'} 번째로 운동 방향을 바꾸는 순간의 가속도는?', ans,
          '속도는 v = 6(t − $p)(t − $q)라서 t = $p, t = $q에서 차례로 운동 방향을 바꿔요. 가속도는 a = ${fira(poly(polyD(polyD(c)), 't'))} t = $t에서 ${fyo(numText(ans))}.');
    default:
      final (p, q) = _pq(r, gap: 3);
      final base = cubicPQ(p, q, 0);
      final s = rnd(r, p - 2, p), e = rnd(r, q, q + 2);
      final (bx, bn) = _closedMaxMin(base, p, q, s, e);
      final mx = rnd(r, -5, 12), k = mx - bx;
      return signedQ(r, '닫힌구간 [${numText(s)}, ${numText(e)}]에서 함수 f(x) = ${poly(base)} + k의 최댓값이 ${numText(mx)}일 때, 최솟값은? (단, k는 상수이다.)', bn + k,
          'k = 0일 때를 먼저 보면 ${_closedWhy(base, p, q, s, e)}. 최댓값은 ${numText(bx)} + k = ${fira(numText(mx))} k = ${fyo(numText(k))}. 최솟값은 ${numText(bn)} + ${par(k)} = ${fyo(numText(bn + k))}.');
  }
}

final ElemTree _h2Diff5 = manuscriptTree(
  id: '고2-미분-05',
  title: '도함수의 활용',
  codes: _codes5,
  summary: '닫힌구간의 최댓값 · 최솟값은 극값과 양 끝값을 비교해 구해요. 방정식 f(x) = k의 실근의 개수는 곡선 y = f(x)와 직선 y = k의 교점의 개수이고, '
      '부등식은 최솟값으로 확인해요. 위치를 미분하면 속도, 속도를 미분하면 가속도예요.',
  stages: [
    stage('고2-미분-05', 'check', _check, '개념 이해', 25, 'H2-DF-05-K', _t5Check),
    stage('고2-미분-05', 'compute', _c, '최댓값 · 최솟값 · 실근의 개수 · 속도와 가속도 · 부등식', 50, 'H2-DF-05-C', _t5Calc),
    stage('고2-미분-05', 'compute2', _c, '실근 조건 · 운동 방향 · 미지수가 있는 최댓값과 최솟값', 60, 'H2-DF-05-D', _t5Deep),
  ],
);

// ───────────────────────── 응용(2순환) ─────────────────────────

final ElemTree _h2DiffApplied = appliedTree(
  id: '고2-미분-응용',
  title: '미분 응용',
  codes: _codesAll,
  summary: '미분계수 · 접선 · 극값 · 실근의 개수 · 속도를 거꾸로 쓰거나 두 단계로 이어 써요. 먼저 f′(x)를 구하고, 문제의 말을 「f′(a) = 0」 · 「접점 (t, f(t))」 · 「극댓값과 극솟값」 같은 식으로 옮기는 습관을 길러요.',
  remember: 'f′(a) = lim_{h→0} {f(a + h) − f(a)/h} · (xⁿ)′ = nxⁿ⁻¹ · {f(x)g(x)}′ = f′(x)g(x) + f(x)g′(x) · 접선 y − f(a) = f′(a)(x − a) · '
      '극값은 f′(x)의 부호가 바뀌는 곳 · 실근의 개수는 y = f(x)와 y = k의 교점의 개수 · 속도 v = {dx/dt}, 가속도 {dv/dt}',
  core: '미분 문제는 f′(x)부터 구해 두면 반은 풀려요. 접점을 모르면 (t, f(t))로 놓고, 극값 · 실근 문제는 극댓값과 극솟값을 먼저 적어 그래프를 떠올려요',
  typePrefix: 'H2-DFX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final a = nz(r, -3, 3), k = nz(r, -5, 5);
        final v = 3 * a * a + 2 * k * a;
        return signedQ(r, '함수 f(x) = x³ + □x²에 대하여 ${dAt(a)} = ${numText(v)}일 때, □ 안에 알맞은 수는?', k,
            'f′(x) = 3x² + 2 × □ × x라서 ${dAt(a)} = ${3 * a * a}${termS(2 * a, '□')} = ${fyo(numText(v))}. ${coefOf(2 * a, '□')} = ${fira(numText(v - 3 * a * a))} □ = ${fyo(numText(k))}.');
      case 1:
        final a = rnd(r, -3, 3), k = nz(r, -6, 6), d = rnd(r, -5, 5);
        final m = 2 * a + k;
        return signedQ(r, '곡선 y = x² + □x${tail(d)} 위의 x = ${numText(a)}인 점에서의 접선의 기울기가 ${numText(m)}일 때, □ 안에 알맞은 수는?', k,
            '접선의 기울기는 f′(${numText(a)}) = ${numText(2 * a)} + □예요. ${numText(2 * a)} + □ = ${fira(numText(m))} □ = ${fyo(numText(k))}.');
      default:
        while (true) {
          final p = nz(r, -3, 3), b = rnd(r, -4, 4);
          final other = Fr(-2 * b - 3 * p, 3);
          if (other == fi(p)) continue;
          final k = -3 * p * p - 2 * b * p;
          return signedQ(r, '함수 f(x) = x³${termS(b, 'x²')} + □x가 x = ${numText(p)}에서 극값을 가질 때, □ 안에 알맞은 수는?', k,
              '극값을 갖는 x에서 f′(x) = 0이에요. f′(x) = 3x²${termS(2 * b, 'x')} + □에 x = ${feul(numText(p))} 넣으면 ${3 * p * p}${tail(2 * b * p)} + □ = 0, □ = ${fyo(numText(k))}. '
              '이때 f′(x) = 0의 다른 근은 ${other.text}라서 x = ${numText(p)}의 좌우에서 부호가 바뀌어요.');
        }
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final (p, q) = _pq(r);
          if ((p + q).isOdd) continue;
          final a = -3 * (p + q) ~/ 2, b = 3 * p * q;
          final mx = rnd(r, -6, 10);
          final cc = mx - (p * p * p + a * p * p + b * p);
          return signedQ(r, '함수 f(x) = x³ + ax² + bx + c가 x = ${numText(p)}에서 극댓값 ${numText(mx)}, x = ${numText(q)}에서 극솟값을 가질 때, 상수 c의 값은?', cc,
              'f′(x) = 3x² + 2ax + b = 3${xf(p)}${fira(xf(q))} a = ${numText(a)}, b = ${fyo(numText(b))}. '
              'f(${numText(p)}) = ${p * p * p + a * p * p + b * p == 0 ? 'c' : '${numText(p * p * p + a * p * p + b * p)} + c'} = ${fira(numText(mx))} c = ${fyo(numText(cc))}.');
        }
      case 1:
        final s = nz(r, -2, 2), a = rnd(r, -4, 4);
        final v = -2 * s * s * s - a * s * s;
        return signedQ(r, '곡선 y = x³ + ax² 위의 x = ${numText(s)}인 점에서의 접선이 점 ${feul(pt(0, v))} 지날 때, 상수 a의 값은?', a,
            '접선은 y = f′(${numText(s)})(x − ${par(s)}) + f(${numText(s)})이고, y절편은 f(${numText(s)}) − ${par(s)}f′(${numText(s)}) = ${numText(-2 * s * s * s)}${termS(-s * s, 'a')}예요. '
            '이 값이 ${fira(numText(v))} a = ${fyo(numText(a))}.');
      default:
        final s = rnd(r, 1, 4), k = rnd(r, -5, 5);
        final a = -3 * s;
        return signedQ(r, '수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 위치 x가 x = t³ + at²${termS(k, 't')}일 때, 시각 t = $s에서 점 P의 가속도가 0이다. 상수 a의 값은?', a,
            '속도는 v = 3t² + 2at${tail(k)}, 가속도는 6t + 2a예요. t = $s에서 ${6 * s} + 2a = 0이라 a = ${fyo(numText(a))}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final s = nz(r, -3, 3), m = rnd(r, -4, 4), n = rnd(r, -5, 5);
        final fs = m * s + n;
        final ans = fs + s * m;
        return signedQ(r, '다항함수 f(x)에 대하여 곡선 y = f(x) 위의 x = ${numText(s)}인 점에서의 접선의 방정식이 ${tanLine(m, n)}이다. 함수 g(x) = xf(x)일 때, ${dAt(s, 'g')}의 값은?', ans,
            '접선이 점 (${numText(s)}, f(${numText(s)}))를 지나고 기울기가 f′(${numText(s)})라서 f(${numText(s)}) = ${numText(fs)}, f′(${numText(s)}) = ${fyo(numText(m))}. '
            '곱의 미분법으로 g′(x) = f(x) + xf′(x), ${dAt(s, 'g')} = ${numText(fs)} + ${par(s)} × ${par(m)} = ${fyo(numText(ans))}.');
      case 1:
        final (p, q) = _pq(r);
        final c = cubicPQ(p, q, rnd(r, -4, 4));
        final (mx, mn) = _mm(c, p, q);
        final ans = (mn - mx) ~/ (q - p);
        return signedQ(r, '함수 ${fDef(c)}의 그래프에서 극대가 되는 점과 극소가 되는 점을 지나는 직선의 기울기는?', ans,
            '${_cubicWhy(c, p, q)}. 두 점 (${numText(p)}, ${numText(mx)}), ${feul('(${numText(q)}, ${numText(mn)})')} 지나는 직선의 기울기는 {${numText(mn)} − ${par(mx)}/${numText(q)} − ${par(p)}} = ${fyo(numText(ans))}.');
      default:
        final c = _cubic(r);
        final a = rnd(r, -2, 2);
        final d = polyAt(polyD(c), a);
        return signedQ(r, '함수 ${fDef(c)}에 대하여 lim_{h→0} {f(${_hArg(a, 1)}) − f(${_hArg(a, -1)})/h}의 값은?', 2 * d,
            '가운데에 ${feul('f(${numText(a)})')} 빼고 더하면 두 극한값이 모두 ${fira(dAt(a))} 구하는 값은 ${fyo('2${dAt(a)}')}. ${_dWhy(c)}. ${dAt(a)} = ${fira(numText(d))} 답은 ${fyo(numText(2 * d))}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final c = _quad(r);
          final a = rnd(r, -2, 2);
          final (m, n) = _tan(c, a);
          if (m == 0) continue;
          final ans = Fr(-n, m);
          return frOrSigned(r, '곡선 ${yDef(c)} 위의 x = ${numText(a)}인 점에서의 접선이 x축과 만나는 점의 x좌표는?', ans, [Fr(n, m), Fr(m, n == 0 ? 1 : n), fi(a)],
              '${_tanWhy(c, a)}. y = 0을 넣으면 ${numText(m)}x${tail(n)} = 0이라 x = ${fyo(ans.text)}.');
        }
      case 1:
        while (true) {
          final a = nz(r, -3, 3), d = rnd(r, -4, 6);
          if (a * a == d) continue;
          final y0 = d - a * a;
          final area = Fr(y0 * y0, 4 * a.abs());
          return frOrSigned(r, '곡선 y = x²${tail(d)} 위의 x = ${numText(a)}인 점에서의 접선과 x축 및 y축으로 둘러싸인 부분의 넓이는?', area, [Fr(y0 * y0, 2 * a.abs()), Fr(y0.abs(), 2), fi(y0 * y0)],
              '접선은 y = ${fyo('${coefOf(2 * a, 'x')}${tail(y0)}')}. y절편은 ${numText(y0)}, x절편은 ${fyo(Fr(-y0, 2 * a).text)}. 넓이는 {1/2} × ${Fr(y0.abs(), 2 * a.abs()).text} × ${y0.abs()} = ${fyo(area.text)}.');
        }
      default:
        final (p, q0) = _pq(r, gap: 3);
        final q = q0 - p < 2 ? p + 2 : q0;
        final c = cubicPQ(p, q, 0);
        final (mx, mn) = _mm(c, p, q);
        final top = r.nextBool();
        final ans = top ? mx - 1 : mn + 1;
        return signedQ(r, '방정식 ${poly(c)} = k가 서로 다른 세 실근을 갖도록 하는 정수 k의 ${top ? '최댓값' : '최솟값'}은?', ans,
            '${_cubicWhy(c, p, q)}. 서로 다른 세 실근은 ${numText(mn)} < k < ${numText(mx)}일 때라 정수 k의 ${top ? '최댓값' : '최솟값'}은 ${fyo(numText(ans))}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final c = _quad(r);
        final a = rnd(r, -3, 3);
        final v = polyAt(polyD(c), a);
        return signedQ(r, '함수 ${fDef(c)}에 대하여 ${dAt(a)}의 값은?', v, 'f′(x) = ${fira(poly(polyD(c)))} ${dAt(a)} = ${fyo(numText(v))}.');
      case 1:
        final c = [1, rnd(r, -3, 3), rnd(r, -4, 4), rnd(r, -4, 4)];
        final a = rnd(r, -2, 2);
        final m = polyAt(polyD(c), a);
        return signedQ(r, '곡선 ${yDef(c)} 위의 x = ${numText(a)}인 점에서의 접선의 기울기는?', m, '기울기는 f′(${numText(a)})예요. f′(x) = ${fira(poly(polyD(c)))} ${fyo(numText(m))}.');
      default:
        final c = [1, rnd(r, -4, 3), rnd(r, -5, 5), 0];
        final a = rnd(r, 0, 3);
        final v = polyAt(polyD(c), a);
        return signedQ(r, '수직선 위를 움직이는 점 P의 시각 t(t ≥ 0)에서의 위치 x가 x = ${poly(c, 't')}일 때, 시각 t = $a에서 점 P의 속도는?', v,
            'v = ${fira(poly(polyD(c), 't'))} t = $a에서 ${fyo(numText(v))}.');
    }
  },
);

/// 고2 2학기 「미분」 단원.
final ElemUnit unitH2Diff = ElemUnit(
  id: 'h2-diff',
  grade: 11,
  term: 2,
  title: '미분',
  achievementCodes: _codesAll,
  trees: [_h2Diff1, _h2Diff2, _h2Diff3, _h2Diff4, _h2Diff5],
  applied: _h2DiffApplied,
);
