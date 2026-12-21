/// 고2 추가학습 「절댓값 함수의 미분과 적분」 (고2 과정 grade 11, 공식 교육과정 밖 보충 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h2-absfn.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 → 응용 → 2순환 응용 → 심화 사다리(응용 → 심화 Lv1 → 심화 Lv2 → 최상위,
/// data/advanced/h2_absfn_advanced.dart) → 단원 평가.
///
/// 소단원
/// - 고2-절댓값-01 연속과 미분가능성 (꺾이는 점의 좌 · 우미분계수, |f(x)|는 f(a) = 0일 때 f′(a) = 0이어야 미분가능, (x − a)|x − a|)
/// - 고2-절댓값-02 (x − k)|f(x)| 꼴의 미분가능성 (모의고사 핵심: 부호가 바뀌는 근에서 x − k가 0이 되어야 한다)
/// - 고2-절댓값-03 절댓값 함수의 정적분과 넓이 (구간 나누기, ∫|f(x)|dx는 넓이, 기함수 · 우함수)
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high_absfn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 공식 교육과정 밖 보충 단원이라 가장 가까운 성취기준(미분가능성 · 도함수의 활용 · 정적분의 넓이)을 붙인다.
const List<String> _codes = ['12미적Ⅰ-01-04', '12미적Ⅰ-02-01', '12미적Ⅰ-03-05'];

/// 이차식 (x − p)(x − q) 계수.
List<int> _pq(int p, int q) => rootsQuad(p, q);

/// 우 · 좌 「미분계수」 글.
String _side(bool right) => right ? '우미분계수' : '좌미분계수';

/// 분수 · 정수 답(0 이상 정수면 숫자 입력).
ElemProblem _frQ(Random r, String prompt, Fr v, String why) => frOrSigned(r, prompt, v, [-v, v + fi(1), v * fi(2), v - fi(1)], why);

// ───────────────────────── 01 연속과 미분가능성 ─────────────────────────

const List<AbsFact> _t1Facts = [
  ('함수 y = |x|는 x = 0에서 연속이다.', true, 'x → 0일 때 |x| → 0 = |0|이라 연속이에요.'),
  ('함수 y = |x|는 x = 0에서 미분가능하다.', false, '우미분계수는 1, 좌미분계수는 −1로 달라서 미분가능하지 않아요.'),
  ('x = a에서 미분가능한 함수는 x = a에서 연속이다.', true, '미분가능하면 연속이에요. 거꾸로는 성립하지 않아요.'),
  ('x = a에서 연속인 함수는 x = a에서 미분가능하다.', false, 'y = |x|는 x = 0에서 연속이지만 미분가능하지 않아요.'),
  ('함수 y = x|x|는 x = 0에서 미분가능하다.', true, 'x ≥ 0에서 x², x < 0에서 −x²이라 좌 · 우미분계수가 모두 0이에요.'),
  ('함수 y = |x²|은 x = 0에서 미분가능하지 않다.', false, '|x²| = x²이라 실수 전체에서 미분가능해요.'),
  ('함수 y = |x − 1|³은 x = 1에서 미분가능하다.', true, '좌 · 우미분계수가 모두 0이에요. 꺾이지 않고 매끄럽게 이어져요.'),
  ('다항함수 f(x)에 대하여 f(a) = 0, f′(a) = 0이면 함수 y = |f(x)|는 x = a에서 미분가능하다.', true, '근에서 기울기가 0이면 접어 올려도 좌 · 우미분계수가 모두 0이에요.'),
  ('다항함수 f(x)에 대하여 f(a) = 0, f′(a) ≠ 0이면 함수 y = |f(x)|는 x = a에서 미분가능하다.', false, '좌 · 우미분계수가 −|f′(a)|, |f′(a)|로 달라 뾰족하게 꺾여요.'),
  ('다항함수 f(x)에 대하여 f(a) ≠ 0이면 함수 y = |f(x)|는 x = a에서 미분가능하다.', true, 'x = a 근처에서 f(x)의 부호가 일정해 |f(x)|는 f(x) 또는 −f(x)와 같아요.'),
  ('함수 y = |x − 2|의 x = 2에서의 우미분계수와 좌미분계수의 차는 2이다.', true, '우미분계수 1, 좌미분계수 −1이라 차는 2예요.'),
  ('함수 y = |x² − 1|은 x = 0에서 미분가능하지 않다.', false, 'x = 0 근처에서 x² − 1 < 0이라 |x² − 1| = −x² + 1이고 미분가능해요.'),
];

ElemProblem _t1Check(Random r, int i) => switch (i % 4) {
      0 || 3 => absFact(r, _t1Facts),
      1 => _diffAtOx(r),
      _ => _rdChoice(r),
    };

/// |x − a|(x − b)의 x = a에서 미분가능성 O/X.
ElemProblem _diffAtOx(Random r) {
  final a = rnd(r, -4, 4);
  final truth = r.nextBool();
  final b = truth ? a : a + nz(r, 1, 3);
  return h1Ox('${jw('함수 f(x) = ${absProd(a, b)}', fen)} x = ${numText(a)}에서 미분가능하다.', truth,
      truth
          ? '${jw('f(x) = (${xm(a)})|${xm(a)}|', fira)} x = ${numText(a)}에서 좌 · 우미분계수가 모두 0이에요.'
          : 'x = ${numText(a)}에서 우미분계수는 ${fgo(numText(a - b))} 좌미분계수는 ${fyo(numText(b - a))}. 서로 달라 미분가능하지 않아요.');
}

/// |(x − p)(x − q)|의 x = p에서의 우 · 좌미분계수 고르기.
ElemProblem _rdChoice(Random r) {
  final (p, q) = twoDistinct(r, -4, 4);
  final right = r.nextBool();
  final at = r.nextBool() ? p : q, other = at == p ? q : p;
  final g = (at - other).abs();
  final v = right ? g : -g;
  return intChoice(r, '함수 f(x) = |${poly(_pq(p, q))}|의 x = ${numText(at)}에서의 ${_side(right)}는?', v,
      'g(x) = ${fira(poly(_pq(p, q)))} 하면 g′(${numText(at)}) = ${fyo(numText(at - other))}. '
      '|g(x)|는 x = ${numText(at)}에서 꺾여 우미분계수는 |g′(${numText(at)})| = $g, 좌미분계수는 ${fyo(numText(-g))}.',
      extra: [-v]);
}

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (p, q) = twoDistinct(r, -5, 5);
      final c = pick<int>(r, const [1, 2, -1, 3]);
      final at = r.nextBool() ? p : q, other = at == p ? q : p;
      final g = (c * (at - other)).abs();
      final right = r.nextBool();
      final co = [for (final v in _pq(p, q)) v * c];
      return signedQ(r, '함수 f(x) = |${poly(co)}|의 x = ${numText(at)}에서의 ${_side(right)}는?', right ? g : -g,
          '안쪽 식의 x = ${numText(at)}에서의 미분계수는 ${fyo(numText(c * (at - other)))}. 접어 올린 점에서 우미분계수는 $g, 좌미분계수는 ${fyo(numText(-g))}.');
    case 1:
      final a = rnd(r, -3, 3), b = rnd(r, -4, 4);
      var c = rnd(r, -4, 5);
      if (c == a) c = a + 2;
      final s = c > a ? 1 : -1;
      final v = s * (2 * c - a - b);
      return signedQ(r, '함수 f(x) = ${absProd(a, b)}에 대하여 f′(${numText(c)})의 값은?', v,
          'x ${c > a ? '>' : '<'} ${numText(a)}에서 ${fira('f(x) = ${s > 0 ? '' : '−'}${xf(a)}${xf(b)}')} f′(x) = ${s > 0 ? '' : '−'}(2x${tail(-a - b)})예요. 그래서 f′(${numText(c)}) = ${fyo(numText(v))}.');
    case 2:
      final rs = pickDistinct(r, 3, -4, 4);
      final es = [for (var j = 0; j < 3; j++) pick<int>(r, const [1, 1, 2, 3])];
      final fs = [for (var j = 0; j < 3; j++) (rs[j], es[j])];
      final n = es.where((e) => e == 1).length;
      return numQ('${jw('함수 f(x) = |${fct(fs)}|', fga)} 미분가능하지 않은 x의 개수는?', n,
          '|g(x)|는 g(a) = 0이고 g′(a) ≠ 0인 곳, 곧 홑근에서만 꺾여요. 짝수 번 · 세 번 곱해진 근에서는 미분계수가 0이라 매끄러워요. 홑근은 ${fyo('$n개')}.');
    default:
      final (p, q) = twoDistinct(r, -4, 4);
      final c = pick<int>(r, const [1, 2, 3, -1, -2]);
      final at = r.nextBool() ? p : q, other = at == p ? q : p;
      final v = 2 * (c * (at - other)).abs();
      final co = [for (final x in _pq(p, q)) x * c];
      return numQ('함수 f(x) = |${poly(co)}|의 x = ${numText(at)}에서의 우미분계수에서 좌미분계수를 뺀 값은?', v,
          '안쪽 식의 미분계수의 절댓값을 m이라 하면 우미분계수 m, 좌미분계수 −m이라 차는 2m이에요. m = ${fira('${v ~/ 2}')} 답은 ${fyo('$v')}.');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final m = rnd(r, -2, 2), c = m + rnd(r, 1, 3), d = rnd(r, -3, 3);
      final a = -1 - 2 * m;
      final b = c - m + d - m * m - a * m;
      return signedQ(
          r,
          '함수 ${pieces('f', [(xLt(m), 'x² + ax + b'), (xGe(m), '${absX(c)}${tail(d)}')])}가 x = ${numText(m)}에서 미분가능할 때, a + b의 값은? (단, a, b는 상수이다.)',
          a + b,
          'x = ${numText(m)} 근처의 오른쪽에서 ${absX(c)} = ${fira(lin(-1, c))} 우미분계수는 −1이에요. 좌미분계수 ${2 * m == 0 ? 'a' : '${numText(2 * m)} + a'} = −1에서 a = ${fyo(numText(a))}. '
          '연속이려면 ${numText(m * m)} + ${par(a)} × ${par(m)} + b = ${fira(numText(c - m + d))} b = ${fyo(numText(b))}. 그래서 a + b = ${fyo(numText(a + b))}.');
    case 1:
      final p = rnd(r, -3, 3);
      final g = r.nextInt(4) == 0 ? -2 * rnd(r, 1, 2) : 2 * rnd(r, 1, 3);
      final q = p + g;
      final v = q > p ? (q - p) * (q - p) ~/ 4 : 0;
      final mid = (p + q) ~/ 2;
      return numQ('함수 f(x) = ${xf(p) == 'x' ? 'x' : xf(p)}${absX(q)}의 극댓값은?', v,
          q > p
              ? 'x < ${numText(q)}에서 ${fen('f(x) = −${xf(p)}${xf(q)}')} 위로 볼록하고 x = ${numText(mid)}에서 가장 커요. 극댓값은 ${fyo('$v')}.'
              : 'x < ${numText(q)}에서 ${fen('f(x) = −${xf(p)}${xf(q)}')} 증가하다가 x = ${numText(q)}에서 꺾여 x > ${numText(q)}에서 감소해요. 극댓값은 f(${numText(q)}) = 0이에요.');
    case 2:
      final p = nz(r, 1, 6);
      return signedQ(r, '함수 f(x) = |${poly([1, -p, 0])}| + k|x|가 x = 0에서 미분가능할 때, 상수 k의 값은?', -p.abs(),
          'x = 0 근처에서 |${poly([1, -p, 0])}| = ${jw('|x| × |${xm(p)}|', fen)} |x| × ${fen('${p.abs()}')} 거의 같아 좌 · 우미분계수가 −${p.abs()}, ${fyo('${p.abs()}')}. '
          'k|x|의 좌 · 우미분계수는 −k, k라 합이 같으려면 ${p.abs()} + k = 0, k = ${fyo(numText(-p.abs()))}.');
    default:
      final a = rnd(r, -3, 3), c = nz(r, 1, 3), d = rnd(r, -4, 4);
      final v = 2 * c + 2 * d;
      return signedQ(r, '함수 f(x) = ${c == 1 ? '' : numText(c)}${xf(a)}${absX(a)}${termS(d, 'x')}에 대하여 f′(${numText(a)}) + f′(${numText(a + 1)})의 값은?', v,
          '(${xm(a)})|${xm(a)}|의 도함수는 2|${xm(a)}|예요. 그래서 f′(x) = ${numText(2 * c)}|${xm(a)}|${tail(d)}이고 f′(${numText(a)}) = ${fgo(numText(d))} f′(${numText(a + 1)}) = ${fyo(numText(2 * c + d))}. 합은 ${fyo(numText(v))}.');
  }
}

final ElemTree _h2Abs1 = manuscriptTree(
  id: '고2-절댓값-01',
  title: '연속과 미분가능성',
  codes: _codes,
  summary: '연속인 f에 절댓값을 씌우면 |f|도 연속이에요. 다항함수 f의 |f|는 f의 실수인 홑근에서만 꺾여 미분가능하지 않아요. '
      'f가 a에서 미분가능하고 f(a) = 0일 때, |f|도 a에서 미분가능하려면 f′(a) = 0이어야 해요.',
  stages: [
    stage('고2-절댓값-01', 'check', _check, '개념 이해', 25, 'H2-AB-01-K', _t1Check),
    stage('고2-절댓값-01', 'compute', _c, '좌 · 우미분계수 · 미분가능하지 않은 점', 45, 'H2-AB-01-C', _t1Calc),
    stage('고2-절댓값-01', 'compute2', _c, '미분가능 조건 · 극댓값 · (x − a)|x − a|', 60, 'H2-AB-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 (x − k)|f(x)| 꼴 ─────────────────────────

const List<AbsFact> _t2Facts = [
  ('함수 y = (x − 1)|x − 1|은 실수 전체에서 미분가능하다.', true, '(x − 1)|x − 1|의 도함수는 2|x − 1|이라 x = 1에서도 미분계수가 0이에요.'),
  ('함수 y = (x − 2)|x − 1|은 x = 1에서 미분가능하다.', false, '우미분계수는 −1, 좌미분계수는 1이라 달라요.'),
  ('다항함수 f(x)가 x = a에서 부호가 바뀌고 f′(a) ≠ 0이면 함수 y = (x − k)|f(x)|는 k = a일 때만 x = a에서 미분가능하다.', true, '좌 · 우미분계수의 차가 2(a − k)|f′(a)|라 k = a일 때만 0이에요.'),
  ('함수 y = (x − k)|(x − 1)(x − 3)|이 실수 전체에서 미분가능하도록 하는 상수 k가 존재한다.', false, '두 홑근 1, 3에서 모두 x − k가 0이어야 하는데 k가 동시에 1, 3일 수 없어요.'),
  ('함수 y = (x − k)|(x − 2)²|은 k의 값에 관계없이 실수 전체에서 미분가능하다.', true, '|(x − 2)²| = (x − 2)²이라 다항함수예요.'),
  ('함수 y = (x − 3)|(x − 3)(x − 1)²|은 실수 전체에서 미분가능하다.', true, '부호가 바뀌는 근은 3뿐이고 그곳에서 x − 3 = 0이라 미분가능해요.'),
  ('함수 y = x|x|의 도함수는 y′ = 2|x|이다.', true, 'x ≥ 0에서 x²의 도함수 2x, x < 0에서 −x²의 도함수 −2x라 합치면 2|x|예요.'),
  ('함수 y = |x|(x − 1)²은 x = 0에서 미분가능하다.', false, '부호가 바뀌는 근 0에서 (x − 1)² = 1 ≠ 0이라 꺾여요.'),
];

ElemProblem _t2Check(Random r, int i) => switch (i % 4) {
      0 || 3 => absFact(r, _t2Facts),
      1 => _gOx(r),
      _ => _gCountChoice(r),
    };

/// g(x) = (x − k)|(x − p)(x − q)²|의 미분가능성 O/X.
ElemProblem _gOx(Random r) {
  final (p, q) = twoDistinct(r, -4, 4);
  final truth = r.nextBool();
  final k = truth ? p : pick<int>(r, [q, p + 1, p - 1]);
  return h1Ox('${jw('함수 g(x) = ${xf(k)}|${fct([(p, 1), (q, 2)])}|', fen)} 실수 전체에서 미분가능하다.', truth,
      '부호가 바뀌는 근은 x = ${numText(p)}뿐이에요(${fen('x = ${numText(q)}')} 제곱이라 부호가 그대로예요). '
      '${truth ? 'x = ${numText(p)}에서 ${xm(k)} = 0이라 미분가능해요.' : 'x = ${numText(p)}에서 ${xm(k)} ≠ 0이라 꺾여요.'}');
}

/// (x − k)|(x − p)(x − q)|의 미분가능하지 않은 점 개수 고르기.
ElemProblem _gCountChoice(Random r) {
  final (p, q) = twoDistinct(r, -4, 4);
  final k = pick<int>(r, [p, q, p + q, rnd(r, -5, 5)]);
  final n = (k == p || k == q) ? 1 : 2;
  return countChoice(r, '${jw('함수 g(x) = ${xf(k)}|${poly(_pq(p, q))}|', fga)} 미분가능하지 않은 x의 개수는?', n,
      '홑근 ${numText(p)}, ${numText(q)}에서 ${fga(xm(k))} 0이 아니면 꺾여요. ${k == p || k == q ? 'x = ${numText(k)}에서는 ${xm(k)} = 0이라 매끄러워서 1개예요.' : '두 곳 모두 꺾여서 2개예요.'}');
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (p, q) = twoDistinct(r, -4, 4);
      final k = pick<int>(r, [p, q, rnd(r, -5, 5)]);
      final n = (k == p || k == q) ? 1 : 2;
      return numQ('${jw('함수 g(x) = ${xf(k)}|${poly(_pq(p, q))}|', fga)} 미분가능하지 않은 x의 개수는?', n,
          '부호가 바뀌는 근 x = ${numText(p)}, x = ${numText(q)} 중 ${xm(k)} = 0이 되는 곳만 매끄러워요. 그래서 ${fyo('$n개')}.');
    case 1:
      final (p, q) = twoDistinct(r, -3, 3);
      final c = fctPoly([(p, 1), (q, 2)]);
      return signedQ(r, '함수 f(x) = ${poly(c)}에 대하여 함수 g(x) = (x − k)|f(x)|가 실수 전체에서 미분가능할 때, 상수 k의 값은?', p,
          'f(x) = ${fyo(fct([(p, 1), (q, 2)]))}. 부호가 바뀌는 근은 x = ${numText(p)}뿐이라 그곳에서 x − k = 0이어야 해요. k = ${fyo(numText(p))}.');
    case 2:
      final a = nz(r, 1, 3), p = rnd(r, -4, 4);
      final q = -a * a - p * a;
      return signedQ(r, '${jw('함수 f(x) = (x²${termS(p, 'x')} + q)${absX(a)}', fga)} 실수 전체에서 미분가능할 때, 상수 q의 값은?', q,
          '${jw('|${xm(a)}|', fga)} 꺾이는 x = ${numText(a)}에서 곱하는 식이 0이어야 해요. ${numText(a * a)}${tail(p * a)} + q = 0에서 q = ${fyo(numText(q))}.');
    default:
      final (p, q) = twoDistinct(r, -5, 5);
      return signedQ(r, '${jw('함수 g(x) = (x − k)|${poly(_pq(p, q))}|', fga)} 미분가능하지 않은 x의 개수가 1이 되도록 하는 모든 실수 k의 값의 합은?', p + q,
          '홑근 ${numText(p)}, ${numText(q)} 중 하나에서만 x − k = 0이 되면 1개예요. k = ${numText(p)} 또는 k = ${fira(numText(q))} 합은 ${fyo(numText(p + q))}.');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (p, q) = twoDistinct(r, -3, 3);
      final s = rnd(r, -4, 0);
      final ks = [for (var j = 0; j < 5; j++) s + j];
      final tot = ks.fold<int>(0, (t, k) => t + ((k == p || k == q) ? 1 : 2));
      return numQ('${jw('함수 g(x) = (x − k)|${poly(_pq(p, q))}|', fga)} 미분가능하지 않은 x의 개수를 h(k)라 할 때, ${ks.map((k) => 'h(${numText(k)})').join(' + ')}의 값은?', tot,
          'k가 ${numText(p)} 또는 ${fmyeon(numText(q))} h(k) = 1, 아니면 h(k) = 2예요. 그래서 합은 ${fyo('$tot')}.');
    case 1:
      final (p, q) = twoDistinct(r, -3, 3);
      final c = fctPoly([(p, 2), (q, 1)]);
      var t = rnd(r, -3, 4);
      if (t == q) t = q + 1;
      final ft = polyAt(c, t);
      final v = (t - q) * ft.abs();
      return signedQ(r, '함수 f(x) = ${poly(c)}에 대하여 함수 g(x) = (x − k)|f(x)|가 실수 전체에서 미분가능할 때, g(${numText(t)})의 값은? (단, k는 상수이다.)', v,
          'f(x) = ${fira(fct([(p, 2), (q, 1)]))} 부호가 바뀌는 근은 x = ${numText(q)}뿐이에요. 그래서 k = ${fyo(numText(q))}. '
          'g(${numText(t)}) = ${par(t - q)} × |${numText(ft)}| = ${fyo(numText(v))}.');
    case 2:
      final a = rnd(r, -3, 3);
      var b = rnd(r, -3, 3);
      if (b == a) b = a + 1;
      final c = rnd(r, -2, 5);
      final v = (c - a) * (c - a);
      return numQ('최고차항의 계수가 1인 이차함수 f(x)가 f(${numText(a)}) = 0을 만족시킨다. 함수 g(x) = ${xf(b)}|f(x)|가 실수 전체에서 미분가능할 때, f(${numText(c)})의 값은?', v,
          'f(x) = (${xm(a)})(x − m)이라 하면, m ≠ ${fmyeon(numText(a))} x = ${numText(a)}에서 부호가 바뀌는데 ${xm(b)} ≠ 0이라 꺾여요. '
          '그래서 m = ${fira(numText(a))} f(x) = ${xf(a)}²이고 f(${numText(c)}) = ${fyo('$v')}.');
    default:
      final a = rnd(r, -3, 3), n = rnd(r, 1, 3);
      final v = Fr(n * n * n, 3);
      return _frQ(r, '${jw('함수 g(x) = (x − k)${absX(a)}', fga)} 실수 전체에서 미분가능할 때, ${defA(a, a + n, 'g(x)')}의 값은? (단, k는 상수이다.)', v,
          '꺾이는 x = ${numText(a)}에서 x − k = 0이어야 해서 k = ${fyo(numText(a))}. x ≥ ${numText(a)}에서 g(x) = ${xf(a)}²이라 적분값은 {${n * n * n}/3}이에요. 약분하면 ${fyo(v.text)}.');
  }
}

final ElemTree _h2Abs2 = manuscriptTree(
  id: '고2-절댓값-02',
  title: '(x − k)|f(x)| 꼴의 미분가능성',
  codes: _codes,
  summary: 'g(x) = (x − k)|f(x)|에서 f(x)가 부호를 바꾸는 근 a마다 좌 · 우미분계수의 차는 2(a − k)|f′(a)|예요. '
      '그래서 부호가 바뀌는 근에서 x − k = 0이 되어야 미분가능해요. 제곱으로 들어간 근은 부호가 그대로라 상관없어요.',
  stages: [
    stage('고2-절댓값-02', 'check', _check, '개념 이해', 25, 'H2-AB-02-K', _t2Check),
    stage('고2-절댓값-02', 'compute', _c, '미분가능하지 않은 점 · 미분가능 조건의 상수', 45, 'H2-AB-02-C', _t2Calc),
    stage('고2-절댓값-02', 'compute2', _c, '개수 함수 h(k) · 모의고사형 미분가능 조건', 65, 'H2-AB-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 정적분과 넓이 ─────────────────────────

const List<AbsFact> _t3Facts = [
  ('∫_{a}{b}|f(x)|dx는 곡선 y = f(x)와 x축 및 두 직선 x = a, x = b로 둘러싸인 부분의 넓이이다. (단, a < b)', true, '|f(x)|는 x축 아래를 접어 올린 것이라 적분하면 넓이 그대로예요.'),
  ('항상 ∫_{a}{b}|f(x)|dx = |∫_{a}{b}f(x)dx|이다.', false, 'f(x)가 구간 안에서 부호를 바꾸면 양수와 음수가 상쇄되어 |∫_{a}{b}f(x)dx|가 더 작아요.'),
  ('a < b일 때 ∫_{a}{b}|f(x)|dx ≥ |∫_{a}{b}f(x)dx|이다.', true, '상쇄가 없는 쪽이 더 크거나 같아요.'),
  ('∫_{−2}{2}|x|dx = 0이다.', false, '|x|는 y축에 대하여 대칭이라 ∫_{−2}{2}|x|dx = 2∫_{0}{2}x dx = 4예요.'),
  ('∫_{−3}{3}x|x|dx = 0이다.', true, 'x|x|는 원점에 대하여 대칭이라 양쪽이 상쇄돼요.'),
  ('|x − 2|를 적분하려면 x = 2에서 구간을 나눈다.', true, '절댓값 안이 0이 되는 곳에서 식이 바뀌어요.'),
  ('함수 g(x) = ∫_{0}{x}|t − 1|dt는 x = 1에서 미분가능하다.', true, 'g′(x) = |x − 1|이라 연속인 함수를 적분한 g는 실수 전체에서 미분가능해요.'),
  ('함수 g(x) = ∫_{0}{x}|t|dt는 감소하는 구간이 있다.', false, 'g′(x) = |x| ≥ 0이라 g는 실수 전체에서 증가해요.'),
];

ElemProblem _t3Check(Random r, int i) => switch (i % 4) {
      0 || 3 => absFact(r, _t3Facts),
      1 => _intOx(r),
      _ => _intChoice(r),
    };

Fr _absLin(int a, int b, int c) => absMulInt([1], [1, -c], a, b);

/// ∫|x − c|dx = |∫(x − c)dx| O/X.
ElemProblem _intOx(Random r) {
  final a = rnd(r, -3, 1), b = a + rnd(r, 2, 4);
  final c = pick<int>(r, [a, b, a + 1, b - 1, a - 1, b + 1]);
  final truth = c <= a || c >= b;
  return h1Ox('${defA(a, b, absX(c))} = |${defA(a, b, xm(c))}|이다.', truth,
      truth
          ? '${numText(a)} ≤ x ≤ ${numText(b)}에서 ${xm(c)}의 부호가 일정해서 두 값이 같아요.'
          : 'x = ${numText(c)}에서 ${xm(c)}의 부호가 바뀌어 상쇄가 생겨요. 왼쪽은 ${_absLin(a, b, c).text}, 오른쪽은 ${fyo((defInt([1, -c], a, b).sign < 0 ? -defInt([1, -c], a, b) : defInt([1, -c], a, b)).text)}.');
}

ElemProblem _intChoice(Random r) {
  final a = rnd(r, -3, 0), b = a + rnd(r, 2, 5), c = rnd(r, a, b);
  final v = _absLin(a, b, c);
  final raw = defInt([1, -c], a, b);
  return frChoice(r, '${defA(a, b, absX(c))}의 값은?', v, [raw, raw.sign < 0 ? -raw : raw + fi(1), Fr((b - a) * (b - a), 2)],
      'x = ${numText(c)}에서 나누면 두 삼각형의 넓이 ${Fr((c - a) * (c - a), 2).text} + ${Fr((b - c) * (b - c), 2).text} = ${fyo(v.text)}.');
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, -4, 0), b = a + rnd(r, 2, 6), c = rnd(r, a + 1, b - 1);
      final v = _absLin(a, b, c);
      return _frQ(r, '${defA(a, b, absX(c))}의 값은?', v,
          'x = ${numText(c)}에서 나눠요. ${defA(a, c, lin(-1, c))} + ${defA(c, b, xm(c))} = ${Fr((c - a) * (c - a), 2).text} + ${Fr((b - c) * (b - c), 2).text} = ${fyo(v.text)}.');
    case 1:
      final (p, q) = twoDistinct(r, -2, 3);
      final a = min(p, q) - rnd(r, 0, 1), b = max(p, q) + rnd(r, 0, 2);
      final co = _pq(p, q);
      final v = absMulInt([1], co, a, b);
      return _frQ(r, '${defA(a, b, '|${poly(co)}|')}의 값은?', v,
          '근 x = ${numText(min(p, q))}, x = ${numText(max(p, q))}에서 구간을 나누고, 식이 음수인 ${numText(min(p, q))} < x < ${numText(max(p, q))}에서는 부호를 바꿔 적분해요. 모두 더하면 ${fyo(v.text)}.');
    case 2:
      final c = rnd(r, -2, 3), a = c - rnd(r, 0, 2), b = c + rnd(r, 1, 3);
      final v = absMulInt([1, 0], [1, -c], a, b);
      return _frQ(r, '${defA(a, b, 'x${absX(c)}')}의 값은?', v,
          'x ≥ ${numText(c)}에서 x(${xm(c)}), x < ${numText(c)}에서 −x(${xm(c)})로 나눠 적분해요. 모두 더하면 ${fyo(v.text)}.');
    default:
      final m = rnd(r, -1, 2), a = m - rnd(r, 1, 2), b = m + rnd(r, 1, 3);
      final k = rnd(r, -2, 2);
      final left = defInt([1, 0, 0], a, m);
      final right = defInt([2, k], m, b);
      final v = left + right;
      return _frQ(r, '함수 ${pieces('f', [(xLt(m), 'x²'), (xGe(m), lin(2, k))])}에 대하여 ${defA(a, b, 'f(x)')}의 값은?', v,
          'x = ${numText(m)}에서 나눠요. ${defA(a, m, 'x²')} = ${fgo(left.text)} ${defA(m, b, lin(2, k))} = ${fira(right.text)} 합은 ${fyo(v.text)}.');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = 2 * rnd(r, 1, 4);
      return numQ('함수 g(t) = ${defA(0, a, '|x − t|')}의 최솟값은?', a * a ~/ 4,
          '0 ≤ t ≤ ${fmyeon('$a')} g(t) = {t²/2} + {($a − t)²/2}이고, t = ${numText(a ~/ 2)}에서 가장 작아요. 두 삼각형이 같아질 때라 최솟값은 ${fyo('${a * a ~/ 4}')}.');
    case 1:
      final m = rnd(r, 1, 2), s = rnd(r, -3, 3);
      final c = [1, 0, -3 * m * m, s];
      final a = -m - rnd(r, 0, 1), b = m + rnd(r, 0, 1);
      final v = absMulInt([1], dPoly(c), a, b);
      return _frQ(r, '함수 f(x) = ${poly(c)}에 대하여 ${defA(a, b, '|f′(x)|')}의 값은?', v,
          '${fen('f′(x) = ${poly(dPoly(c))}')} x = ±$m에서 부호가 바뀌어요. 구간마다 |f(끝) − f(처음)|을 더하면 ${fyo(v.text)}. 그래프가 오르내린 높이의 합이에요.');
    case 2:
      final c = rnd(r, -2, 3), d = rnd(r, -2, 5);
      if (r.nextBool()) {
        final v = (d - c).abs();
        return numQ('함수 g(x) = ${defA(0, 'x', '|${xm(c, 't')}|', 't')}에 대하여 g′(${numText(d)})의 값은?', v,
            '${jw('g′(x) = |${xm(c)}|', fira)} g′(${numText(d)}) = ${fyo('$v')}.');
      }
      final v = absMulInt([1], [1, -c], min(0, d), max(0, d)) * fi(d >= 0 ? 1 : -1);
      return _frQ(r, '함수 g(x) = ${defA(0, 'x', '|${xm(c, 't')}|', 't')}에 대하여 g(${numText(d)})의 값은?', v,
          '${defA(0, d, '|${xm(c, 't')}|', 't')}를 t = ${numText(c)}에서 나눠 계산하면 ${fyo(v.text)}.');
    default:
      final a = rnd(r, 1, 4), p = nz(r, 1, 3), q = nz(r, 1, 5);
      return numQ('${defA(-a, a, '|x|${termS(p, 'x³')}${termS(q, 'x')}')}의 값은?', a * a,
          '${fen('${coefOf(p, 'x³')}${termS(q, 'x')}')} 원점에 대하여 대칭이라 적분하면 0이에요. |x|는 y축에 대하여 대칭이라 2${defA(0, a, 'x')} = ${fyo('${a * a}')}.');
  }
}

final ElemTree _h2Abs3 = manuscriptTree(
  id: '고2-절댓값-03',
  title: '절댓값 함수의 정적분과 넓이',
  codes: _codes,
  summary: '∫_{a}{b}|f(x)|dx는 절댓값 안이 0이 되는 곳에서 구간을 나눠 계산해요. 값은 곧 넓이라 삼각형 · 대칭으로 빨리 셀 수 있어요. '
      '원점에 대하여 대칭인 부분은 ∫_{−a}{a}에서 0이 돼요.',
  stages: [
    stage('고2-절댓값-03', 'check', _check, '개념 이해', 25, 'H2-AB-03-K', _t3Check),
    stage('고2-절댓값-03', 'compute', _c, '구간 나누기 · |이차식| · x|x − c| · 구간함수의 적분', 50, 'H2-AB-03-C', _t3Calc),
    stage('고2-절댓값-03', 'compute2', _c, '적분으로 정의된 함수 · |f′(x)|의 적분 · 대칭', 65, 'H2-AB-03-D', _t3Deep),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _h2AbsApplied = appliedTree(
  id: '고2-절댓값-응용',
  title: '절댓값 함수의 미분과 적분 응용',
  codes: _codes,
  summary: '꺾이는 점의 좌 · 우미분계수, (x − k)|f(x)|의 미분가능 조건, 절댓값 적분을 거꾸로 쓰거나 두 단계로 이어 써요.',
  remember: '|f(x)|는 f(a) = 0, f′(a) ≠ 0인 곳에서 꺾임 · (x − k)|f(x)|는 부호가 바뀌는 근에서 x − k = 0 · ∫|f(x)|dx는 안이 0인 곳에서 나누기 · ∫_{−a}{a} 원점 대칭은 0, y축 대칭은 2배',
  core: '미분가능성은 「꺾이는 점에서 좌 · 우미분계수가 같은가」, 적분은 「절댓값 안이 0이 되는 곳에서 나누기」가 전부예요. (x − k)|f(x)|는 부호가 바뀌는 근에서 x − k = 0인지 확인해요',
  typePrefix: 'H2-ABX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final c = rnd(r, 1, 3), d = 2 * rnd(r, 1, 3);
        final bb = c + d;
        final v = Fr(c * c + d * d, 2);
        return numQ('${defA(0, '□', '|x − $c|')} = ${v.text}일 때, □ 안에 알맞은 수는? (단, □ > $c)', bb,
            '두 삼각형의 넓이 ${Fr(c * c, 2).text} + {(□ − $c)²/2} = ${fira(v.text)} (□ − $c)² = ${fira('${d * d}')} □ = ${fyo('$bb')}.');
      case 1:
        final a = rnd(r, 2, 5), s = rnd(r, 1, 4);
        return numQ('${defA(-a, a, '□|x| + ${coefOf(s, 'x')}')} = ${2 * a * a}일 때, □ 안에 알맞은 수는?', 2,
            '${coefOf(s, 'x')}는 원점에 대하여 대칭이라 적분하면 0이에요. □ × $a² = ${fira('${2 * a * a}')} □ = 2예요.');
      default:
        final a = nz(r, 1, 3), p = rnd(r, -4, 4);
        final q = -a * a - p * a;
        return signedQ(r, '${jw('함수 f(x) = (x² + □x${tail(q)})${absX(a)}', fga)} 실수 전체에서 미분가능할 때, □ 안에 알맞은 수는?', p,
            '꺾이는 x = ${numText(a)}에서 곱하는 식이 0이어야 해요. ${a * a} + □ × ${par(a)}${tail(q)} = 0에서 □ = ${fyo(numText(p))}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final (p, q) = twoDistinct(r, -3, 3);
        return signedQ(r, '${jw('함수 g(x) = (x − k)|${poly(_pq(p, q))}|', fga)} x = ${numText(q)}에서 미분가능할 때, 상수 k의 값은?', q,
            '${fen('x = ${numText(q)}')} 부호가 바뀌는 근이라 그곳에서 x − k = 0이어야 해요. k = ${fyo(numText(q))}.');
      case 1:
        final a = rnd(r, -3, 3), v = nz(r, 1, 4);
        final b = a - v;
        return signedQ(r, '함수 f(x) = ${absX(a)}(x − b)의 x = ${numText(a)}에서의 우미분계수가 ${numText(v)}일 때, 상수 b의 값은?', b,
            'x > ${numText(a)}에서 f(x) = (${xm(a)})(x − b)라 우미분계수는 ${numText(a)} − b예요. ${numText(a)} − b = ${fira(numText(v))} b = ${fyo(numText(b))}.');
      default:
        final a = 2 * rnd(r, 1, 4);
        return numQ('함수 g(t) = ${defA(0, a, '|x − t|')}가 t = m에서 최솟값을 가질 때, m의 값은?', a ~/ 2,
            'g(t)는 0 ≤ t ≤ $a에서 ${fira('{t²/2} + {($a − t)²/2}')} 두 삼각형이 같아지는 t = ${fyo('${a ~/ 2}')}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, -2, 2), c = rnd(r, 1, 3);
        final v = 2 * c + c;
        return numQ('함수 f(x) = ${cAbs(c, xm(a))}의 x = ${numText(a)}에서의 우미분계수에서 좌미분계수를 뺀 값을 m, ${defA(a - 1, a + 1, 'f(x)')}의 값을 n이라 할 때, m + n의 값은?', v,
            'm = $c − (−$c) = ${fyo('${2 * c}')}. n은 밑변 2, 높이 $c인 두 삼각형 넓이의 합 ${fyo('$c')}. 합은 ${fyo('$v')}.');
      case 1:
        final (p, q) = twoDistinct(r, -3, 3);
        final k = pick<int>(r, [p, q, p + q + 1]);
        final n = (k == p || k == q) ? 1 : 2;
        final v = n + (q - p).abs();
        return numQ('${jw('함수 g(x) = ${xf(k)}|${poly(_pq(p, q))}|', fga)} 미분가능하지 않은 x의 개수를 m, 방정식 |${poly(_pq(p, q))}| = 0의 두 근의 차를 d라 할 때, m + d의 값은?', v,
            '홑근 ${numText(p)}, ${numText(q)} 중 ${xm(k)} = 0인 곳은 매끄러워 m = ${fyo('$n')}. d = ${fira('${(q - p).abs()}')} 합은 ${fyo('$v')}.');
      default:
        final c = rnd(r, 1, 3), b = c + rnd(r, 1, 3);
        final v = _absLin(0, b, c) + fi(c);
        return _frQ(r, '함수 f(x) = ${absX(c)}에 대하여 ${defA(0, b, 'f(x)')} + f(0)의 값은?', v,
            '적분은 두 삼각형 ${Fr(c * c, 2).text} + ${Fr((b - c) * (b - c), 2).text} = ${fgo(_absLin(0, b, c).text)} f(0) = ${fira('$c')} 합은 ${fyo(v.text)}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final c = rnd(r, -2, 3), d = rnd(r, -2, 5);
        final g1 = (d - c).abs();
        final gv = absMulInt([1], [1, -c], min(0, d), max(0, d)) * fi(d >= 0 ? 1 : -1);
        final v = gv + fi(g1);
        return _frQ(r, '함수 g(x) = ${defA(0, 'x', '|${xm(c, 't')}|', 't')}에 대하여 g(${numText(d)}) + g′(${numText(d)})의 값은?', v,
            '${jw('g′(x) = |${xm(c)}|', fira)} g′(${numText(d)}) = ${fyo('$g1')}. ${fen('g(${numText(d)})')} t = ${numText(c)}에서 나눠 계산하면 ${fyo(gv.text)}. 합은 ${fyo(v.text)}.');
      case 1:
        final (p, q) = twoDistinct(r, -3, 3);
        final c = fctPoly([(p, 2), (q, 1)]);
        final v = q;
        return signedQ(r, '삼차함수 f(x) = ${poly(c)}에 대하여 함수 (x − k)|f(x)|가 실수 전체에서 미분가능할 때, 상수 k의 값은?', v,
            '먼저 인수분해하면 f(x) = ${fyo(fct([(p, 2), (q, 1)]))}. 부호가 바뀌는 근은 x = ${numText(q)}뿐이라 k = ${fyo(numText(q))}.');
      default:
        final a = rnd(r, -2, 2), b = rnd(r, -2, 2), t = rnd(r, 1, 3);
        final c = a + t;
        final v = 2 * c - a - b;
        return signedQ(r, '함수 f(x) = ${absProd(a, b)}에 대하여 lim_{h→0} {f(${numText(c)} + h) − f(${numText(c)})/h}의 값은?', v,
            '극한은 f′(${numText(c)})예요. x > ${numText(a)}에서 ${fira('f(x) = ${xf(a)}${xf(b)}')} f′(x) = 2x${tail(-a - b)}, f′(${numText(c)}) = ${fyo(numText(v))}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, 1, 6), b = rnd(r, 1, 6);
        final v = Fr(a * a + b * b, 2);
        return _frQ(r, '${defA(-a, b, '|x|')}의 값은?', v,
            '두 직각이등변삼각형의 넓이 ${Fr(a * a, 2).text} + ${feul(Fr(b * b, 2).text)} 더하면 ${fyo(v.text)}.');
      case 1:
        final a = rnd(r, -4, 4), m = rnd(r, 1, 3), right = r.nextBool();
        final f = '${m == 1 ? '' : '$m'}${absX(a)}';
        return intChoice(r, '함수 f(x) = $f의 x = ${numText(a)}에서의 ${right ? '우' : '좌'}미분계수는?', right ? m : -m,
            '${right ? '오른쪽' : '왼쪽'}에서는 ${fira('f(x) = ${right ? lin(m, -m * a) : lin(-m, m * a)}')} 기울기가 ${fyo(numText(right ? m : -m))}.',
            extra: [0, right ? -m : m]);
      default:
        final a = rnd(r, 1, 5), c = rnd(r, 1, 3);
        return numQ('${defA(-a, a, 'x|x|${tail(c)}')}의 값은?', 2 * a * c,
            'x|x|는 원점에 대하여 대칭이라 0이고, ${feul('$c')} 적분하면 ${fyo('${2 * a * c}')}.');
    }
  },
);

/// 고2 추가학습 「절댓값 함수의 미분과 적분」 단원.
final ElemUnit unitH2AbsFn = ElemUnit(
  id: 'h2-absfn',
  grade: 11,
  term: 2,
  title: '절댓값 함수의 미분과 적분(추가학습)',
  achievementCodes: _codes,
  trees: [_h2Abs1, _h2Abs2, _h2Abs3],
  applied: _h2AbsApplied,
);
