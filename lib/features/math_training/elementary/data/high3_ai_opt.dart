/// 고3 「인공지능 수학」 4단원 「최적화와 의사결정」.
///
/// 흐름: 소통형 개념(원고 docs/elementary_concepts/h3-ai-opt.md, 「경사하강법 미니 실험실(학습률 슬라이더)」 AI 체험 포함)
/// → 개념 이해(O/X · 잘 모르겠다 · 5지선다) → 연산 2단계 → 2순환 응용 → 심화 사다리(advanced/h3_ai_opt_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고3-AI최적-01 손실함수 (오차제곱합 · 평균제곱오차 MSE · 가장 좋은 상수 = 평균 · ŷ = wx의 가장 좋은 w)
/// - 고3-AI최적-02 경사하강법과 학습률 (w ← w − ηL′(w) · 수렴 조건 · 발산)
/// - 고3-AI최적-03 지역 최솟값 주의 (f′(w) = 4(w − α)(w − β)(w − γ) · 출발점에 따른 도착점 · 전역 최솟값)
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes1 = ['12인수04-03'];
const List<String> _codes2 = ['12인수04-04'];
const List<String> _codes3 = ['12인수05-01', '12인수05-02'];
const List<String> _codesAll = [..._codes1, ..._codes2, ..._codes3];

typedef _Fact = (String, bool, String);

/// 사실 O/X: 먼저 O · X를 반반으로 정하고 그쪽 문장에서 고른다(O 비율이 문장 수에 끌려가지 않게).
ElemProblem _fact(Random r, List<_Fact> facts) {
  final want = r.nextBool();
  final pool = [for (final f in facts) if (f.$2 == want) f];
  final (s, t, why) = pick(r, pool.isEmpty ? facts : pool);
  return H3AiAudit.rec(h1Ox(s, t, why), 'fact', [t]);
}

String _d(Fr f) => frD(f, decimal: true);
String _pd(Fr f) => f.sign < 0 ? '(${_d(f)})' : _d(f);
String _list(List<int> xs) => xs.map(numText).join(', ');

// ───────────────────────── 01 손실함수 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('손실함수는 모델의 예측이 실제값에서 얼마나 벗어났는지를 수로 나타낸 것이다.', true, '손실이 작을수록 좋은 모델이에요. 학습은 손실을 줄이는 과정이에요.'),
  ('평균제곱오차(MSE)는 오차의 제곱을 모두 더해 자료의 개수로 나눈 값이다.', true, 'MSE = {1/n}∑(yᵢ − ŷᵢ)²이에요.'),
  ('MSE는 음수가 될 수 있다.', false, '제곱의 평균이라 0 이상이에요. 모든 예측이 정확할 때만 0이에요.'),
  ('모든 자료를 하나의 상수 c로 예측할 때 MSE를 가장 작게 하는 c는 자료의 평균이다.', true, '{1/n}∑(yᵢ − c)²은 c에 대한 이차함수이고 꼭짓점이 c = ȳ예요.'),
  ('오차를 제곱하면 큰 오차가 더 크게 반영된다.', true, '오차 1은 1, 오차 3은 9로 커져서 크게 틀린 예측을 더 무겁게 벌줘요.'),
  ('MSE를 가장 작게 하는 상수 c는 자료의 중앙값이다.', false, 'MSE는 평균, 절대오차의 평균(MAE)은 중앙값에서 가장 작아요.'),
  ('ŷ = wx 모델의 MSE는 w에 대한 이차함수이다.', true, '(yᵢ − wxᵢ)²을 펼치면 w²의 계수가 양수인 이차식이 돼요.'),
  ('오차제곱합이 가장 작은 모델은 MSE도 가장 작다.', true, '같은 자료라면 MSE는 오차제곱합을 n으로 나눈 값이라 순서가 같아요.'),
  ('MSE는 오차를 제곱하지 않고 모두 더해 자료의 개수로 나눈 값이다.', false, '오차를 그대로가 아니라 제곱해서 더한 뒤 나눠요.'),
  ('오차를 제곱하면 작은 오차가 큰 오차보다 더 크게 반영된다.', false, '제곱하면 큰 오차가 훨씬 더 크게 반영돼요.'),
  ('ŷ = wx 모델의 MSE는 w에 대한 일차함수이다.', false, '오차 y − wx를 제곱해 더하므로 w에 대한 이차함수예요.'),
  ('모든 예측이 실제값과 같아도 MSE는 0보다 크다.', false, '오차가 모두 0이면 MSE도 0이에요.'),
];

(List<int>, List<int>) _yy(Random r, int n) {
  final ys = [for (var k = 0; k < n; k++) rnd(r, 2, 15)];
  final ps = [for (final y in ys) y + rnd(r, -3, 3)];
  return (ys, ps);
}

int _sse(List<int> a, List<int> b) => sumI([for (var k = 0; k < a.length; k++) (a[k] - b[k]) * (a[k] - b[k])]);

ElemProblem _mseOx(Random r) {
  final (ys, ps) = _yy(r, 4);
  final m = Fr(_sse(ys, ps), 4);
  final t = r.nextBool();
  final shown = t ? m : pick(r, [fi(_sse(ys, ps)), m + Fr(1, 2), m * fi(2), m + fi(1)].where((x) => x != m).toList());
  return H3AiAudit.rec(
      h1Ox('실제값 ${_list(ys)}에 대한 예측값이 ${fwas(_list(ps))}. 이때 평균제곱오차는 ${fida(_d(shown))}.', t,
          '오차의 제곱의 합은 ${_sse(ys, ps)}이라 4로 나누면 ${fyo(_d(m))}'),
      'ox:mse', [...ys, ...ps, shown.n, shown.d]);
}

ElemProblem _msePick(Random r) {
  final (ys, ps) = _yy(r, 5);
  final m = Fr(_sse(ys, ps), 5);
  return H3AiAudit.rec(
      aiFrPick(r, '실제값 ${_list(ys)}에 대한 예측값이 각각 ${_list(ps)}일 때, 평균제곱오차는?', m, [fi(_sse(ys, ps)), Fr(_sse(ys, ps), 4)],
          '오차의 제곱의 합 ${feul(_sse(ys, ps))} 5로 나누면 ${fyo(_d(m))}', decimal: true),
      'mse', [...ys, ...ps]);
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _mseOx(r),
      2 => _msePick(r),
      3 => _fact(r, _t1Facts),
      _ => _mseOx(r),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final (ys, ps) = _yy(r, 4);
      final s = _sse(ys, ps);
      return H3AiAudit.rec(numQ('실제값 ${_list(ys)}에 대한 예측값이 각각 ${_list(ps)}일 때, 오차제곱합은?', s,
          '오차는 ${_list([for (var k = 0; k < 4; k++) ys[k] - ps[k]])}이라 제곱의 합은 ${fyo(s)}'), 'sse', [...ys, ...ps]);
    case 1:
      final (ys, ps) = _yy(r, 4);
      final m = Fr(_sse(ys, ps), 4);
      return H3AiAudit.rec(aiFrQ(r, '실제값 ${_list(ys)}에 대한 예측값이 각각 ${_list(ps)}일 때, 평균제곱오차는?', m, [fi(_sse(ys, ps))],
          '오차제곱합 ${_sse(ys, ps)} ÷ 4 = ${fyo(_d(m))}', decimal: true), 'mse', [...ys, ...ps]);
    case 2:
      final w = rnd(r, 2, 5);
      final xs = [1, 2, 3, 4], ys = [for (final x in xs) w * x + rnd(r, -2, 2)];
      final ww = w + pick<int>(r, const [-1, 1]);
      final m = Fr(_sse(ys, [for (final x in xs) ww * x]), 4);
      return H3AiAudit.rec(aiFrQ(r, '자료 ${aiEul([for (var k = 0; k < 4; k++) '(${numText(xs[k])}, ${numText(ys[k])})'].join(', '))} 모델 ŷ = ${ww}x로 예측할 때, 평균제곱오차는?', m, [m * fi(4)],
          '예측값은 ${_list([for (final x in xs) ww * x])}이고 오차제곱합 ${feul(_sse(ys, [for (final x in xs) ww * x]))} 4로 나누면 ${fyo(_d(m))}', decimal: true), 'msew', [ww, ...ys]);
    case 3:
      final ys = [for (var k = 0; k < 5; k++) rnd(r, 1, 20)];
      final c = meanFr(ys);
      return H3AiAudit.rec(aiFrQ(r, '자료 ${feul(_list(ys))} 하나의 상수 c로 예측할 때, 평균제곱오차를 가장 작게 하는 c의 값은?', c, [fi(sumI(ys))],
          'MSE를 가장 작게 하는 상수는 평균이에요. ${sumI(ys)} ÷ 5 = ${fyo(_d(c))}', decimal: true), 'bestc', ys);
    default:
      final (ys, ps) = _yy(r, 4);
      final m = Fr(sumI([for (var k = 0; k < 4; k++) (ys[k] - ps[k]).abs()]), 4);
      return H3AiAudit.rec(aiFrQ(r, '실제값 ${_list(ys)}에 대한 예측값이 각각 ${_list(ps)}일 때, 오차의 절댓값의 평균(MAE)은?', m, [Fr(_sse(ys, ps), 4)],
          '오차의 절댓값의 합 ${feul(sumI([for (var k = 0; k < 4; k++) (ys[k] - ps[k]).abs()]))} 4로 나누면 ${fyo(_d(m))}', decimal: true), 'mae', [...ys, ...ps]);
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final xs = [for (var k = 0; k < 3; k++) rnd(r, 1, 4)], ys = [for (var k = 0; k < 3; k++) rnd(r, 1, 12)];
      final sxy = dot(xs, ys), sxx = dot(xs, xs);
      final w = Fr(sxy, sxx);
      return H3AiAudit.rec(aiFrQ(r, '자료 ${[for (var k = 0; k < 3; k++) '(${numText(xs[k])}, ${numText(ys[k])})'].join(', ')}의 세 점을 모델 ŷ = wx로 예측할 때, 평균제곱오차를 가장 작게 하는 w의 값은?', w, [Fr(sxx, sxy), Fr(sumI(ys), sumI(xs))],
          'L(w) = {1/3}∑(yᵢ − wxᵢ)²을 미분해 0으로 두면 w = {∑xᵢyᵢ/∑xᵢ²}예요. ∑xᵢyᵢ = $sxy, ∑xᵢ² = $sxx이라 w = ${fyo(w.text)}'), 'bestw', [...xs, ...ys]);
    case 1:
      final ys = [for (var k = 0; k < 4; k++) rnd(r, 1, 12)];
      final c = meanFr(ys);
      var v = fi(0);
      for (final y in ys) {
        v = v + (fi(y) - c) * (fi(y) - c);
      }
      v = v * Fr(1, 4);
      return H3AiAudit.rec(aiFrQ(r, '자료 ${feul(_list(ys))} 하나의 상수로 예측할 때, 평균제곱오차의 최솟값은?', v, [c, v * fi(4)],
          '가장 좋은 상수는 평균 ${_d(c)}이라 그때의 MSE는 분산과 같아 ${fyo(_d(v))}', decimal: true), 'minmse', ys);
    case 2:
      final xs = [for (var k = 0; k < 3; k++) rnd(r, 1, 4)], ys = [for (var k = 0; k < 3; k++) rnd(r, 1, 12)];
      final sxy = dot(xs, ys), sxx = dot(xs, xs), syy = dot(ys, ys);
      final m = (fi(syy) - Fr(sxy * sxy, sxx)) * Fr(1, 3);
      return H3AiAudit.rec(aiFrQ(r, '자료 ${[for (var k = 0; k < 3; k++) '(${numText(xs[k])}, ${numText(ys[k])})'].join(', ')}의 세 점을 모델 ŷ = wx로 예측할 때, 평균제곱오차의 최솟값은?', m, [fi(syy) * Fr(1, 3), Fr(sxy, sxx)],
          'L(w) = {1/3}(${sxx}w² − ${2 * sxy}w + $syy)이고 w = ${Fr(sxy, sxx).text}에서 최소예요. 최솟값은 {1/3}($syy − ${Fr(sxy * sxy, sxx).text}) = ${fyo(m.text)}'),
          'minmsew', [...xs, ...ys]);
    default:
      final (ys, ps) = _yy(r, 4);
      final qs = [for (final y in ys) y + rnd(r, -3, 3)];
      final a = Fr(_sse(ys, ps), 4), b = Fr(_sse(ys, qs), 4);
      if (a == b) return _t1Deep(r, i);
      final lo = a.n * b.d < b.n * a.d ? a : b;
      return H3AiAudit.rec(aiFrQ(r, '실제값 ${_list(ys)}에 대하여 모델 A의 예측값은 ${_list(ps)}, 모델 B의 예측값은 ${fida(_list(qs))}. 두 모델 중 평균제곱오차가 더 작은 모델의 평균제곱오차는?', lo, [a == lo ? b : a],
          'A의 MSE는 ${_d(a)}, B의 MSE는 ${_d(b)}이라 더 작은 값은 ${fyo(_d(lo))}', decimal: true), 'msecmp', [...ys, ...ps, ...qs]);
  }
}

final ElemTree _h3AiOpt1 = manuscriptTree(
  id: '고3-AI최적-01',
  title: '손실함수와 평균제곱오차',
  codes: _codes1,
  summary: '손실함수는 예측이 틀린 정도예요. 평균제곱오차 MSE = {1/n}∑(yᵢ − ŷᵢ)²이고, 상수 예측이면 평균에서, ŷ = wx이고 ∑xᵢ² > 0이면 w = {∑xᵢyᵢ/∑xᵢ²}에서 가장 작아요. 모든 xᵢ가 0이면 모든 w에서 손실이 같아요.',
  stages: [
    stage('고3-AI최적-01', 'check', _check, '개념 이해', 25, 'H3-AI-OP-01-K', _t1Check),
    stage('고3-AI최적-01', 'compute', _c, '오차제곱합 · MSE · 가장 좋은 상수 · MAE', 45, 'H3-AI-OP-01-C', _t1Calc),
    stage('고3-AI최적-01', 'compute2', _c, '가장 좋은 w · MSE의 최솟값 · 모델 견주기', 70, 'H3-AI-OP-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 경사하강법과 학습률 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('경사하강법은 w ← w − η × L′(w)로 손실이 줄어드는 쪽으로 조금씩 움직인다.', true, '기울기가 양수면 왼쪽, 음수면 오른쪽으로 가서 내려가요.'),
  ('L′(w) > 0인 곳에서 경사하강법을 한 번 하면 w는 커진다.', false, 'w − η × (양수)라 w는 작아져요.'),
  ('학습률 η가 너무 크면 최솟값을 지나쳐 왔다 갔다 하거나 발산할 수 있다.', true, '한 걸음이 너무 크면 골짜기 건너편으로 넘어가요.'),
  ('학습률 η가 너무 작으면 수렴은 하지만 아주 느리다.', true, '걸음이 작아 많은 단계가 필요해요.'),
  ('L(w) = (w − 3)² + 1에서 η = 0.5이면 한 번에 w = 3에 도착한다.', true, 'w − 0.5 × 2(w − 3) = 3이에요.'),
  ('L(w) = (w − 3)² + 1에서 η = 1.5이면 w는 3에 수렴한다.', false, '오차가 매번 (1 − 2 × 1.5) = −2배가 되어 점점 커지는(발산하는) 쪽이에요.'),
  ('최솟값 위치에서는 L′(w) = 0이라 경사하강법으로 더 움직이지 않는다.', true, '기울기가 0이면 w − η × 0 = w예요.'),
  ('경사하강법은 학습률과 상관없이 항상 같은 속도로 수렴한다.', false, '학습률에 따라 수렴 속도도, 수렴 여부도 달라져요.'),
  ('경사하강법에서 학습률 η는 클수록 항상 좋다.', false, '너무 크면 최솟값을 지나쳐 진동하거나 발산해요.'),
  ('L′(w) < 0인 곳에서 경사하강법을 한 번 하면 w는 작아진다.', false, 'w − η × (음수)라 w는 커져요.'),
];

/// L(w) = a(w − p)² + q.
class _Q {
  _Q(this.a, this.p, this.q);
  final int a, p, q;
  Fr d(Fr w) => fi(2 * a) * (w - fi(p));
  Fr step(Fr w, Fr eta) => w - eta * d(w);
  Fr l(Fr w) => fi(a) * (w - fi(p)) * (w - fi(p)) + fi(q);
  String get t => 'L(w) = ${a == 1 ? '' : a}${aiW(p)}²${tail(q)}';
  List<int> get data => [a, p, q];
}

const List<Fr> _etas1 = [Fr.c(1, 10), Fr.c(1, 5), Fr.c(1, 4), Fr.c(3, 10), Fr.c(2, 5)];
const List<Fr> _etas2 = [Fr.c(1, 20), Fr.c(1, 10), Fr.c(1, 5), Fr.c(1, 4)];

(_Q, Fr, Fr) _gd(Random r) {
  final a = rnd(r, 1, 2);
  final g = _Q(a, rnd(r, -3, 5), rnd(r, 0, 4));
  final eta = pick(r, a == 1 ? _etas1 : _etas2);
  var w0 = rnd(r, -4, 10);
  if (w0 == g.p) w0 += 3;
  return (g, eta, fi(w0));
}

ElemProblem _nextOx(Random r) {
  final (g, eta, w0) = _gd(r);
  final w1 = g.step(w0, eta);
  final t = r.nextBool();
  final shown = t ? w1 : pick(r, [w0 + eta * g.d(w0), w0 - g.d(w0), w1 + fi(1)].where((x) => x != w1).toList());
  return H3AiAudit.rec(
      h1Ox('${g.t}에서 w₀ = ${numText(w0.n)}, 학습률 η = ${fro(_d(eta))} 경사하강법을 한 번 하면 w₁ = ${fida(_d(shown))}.', t,
          'L′(w) = ${2 * g.a}(w${tail(-g.p)})이라 L′(${numText(w0.n)}) = ${_d(g.d(w0))}이라 w₁ = ${numText(w0.n)} − ${_d(eta)} × ${_pd(g.d(w0))} = ${fyo(_d(w1))}'),
      'ox:next', [...g.data, eta.n, eta.d, w0.n, shown.n, shown.d]);
}

ElemProblem _convOx(Random r) {
  final a = rnd(r, 1, 3), p = rnd(r, -2, 5);
  final eta = pick(r, const [Fr.c(1, 10), Fr.c(1, 4), Fr.c(1, 2), Fr.c(3, 4), Fr.c(1, 1), Fr.c(3, 2)]);
  final f = fi(1) - fi(2 * a) * eta;
  final conv = f.n.abs() < f.d;
  final g = _Q(a, p, 1);
  return H3AiAudit.rec(
      h1Ox('${g.t}에서 학습률 η = ${fro(_d(eta))} 경사하강법을 되풀이하면 w는 ${numText(p)}에 수렴한다.', conv,
          '${aiEn('w${tail(-p)}')} 한 번마다 (1 − ${2 * a} × ${_d(eta)}) = ${fyo(_d(f))}. 이 수의 절댓값이 1보다 작아야 수렴해요. 그래서 ${conv ? '수렴해요.' : '수렴하지 않아요.'}'),
      'ox:conv', [a, p, eta.n, eta.d]);
}

ElemProblem _w1Pick(Random r) {
  final (g, eta, w0) = _gd(r);
  final w1 = g.step(w0, eta);
  return H3AiAudit.rec(
      aiFrPick(r, '${g.t}에서 w₀ = ${numText(w0.n)}, 학습률 η = ${fro(_d(eta))} 경사하강법을 한 번 했을 때, w₁의 값은?', w1, [w0 + eta * g.d(w0), w0 - g.d(w0), fi(g.p)],
          'L′(${numText(w0.n)}) = ${_d(g.d(w0))}이라 w₁ = ${numText(w0.n)} − ${_d(eta)} × ${_pd(g.d(w0))} = ${fyo(_d(w1))}', decimal: true),
      'w1', [...g.data, eta.n, eta.d, w0.n]);
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _nextOx(r),
      2 => _w1Pick(r),
      3 => _convOx(r),
      _ => _fact(r, _t2Facts),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final (g, _, w0) = _gd(r);
      final v = g.d(w0).n;
      final prompt = '${g.t}일 때, L′(${numText(w0.n)})의 값은?';
      final why = 'L′(w) = ${2 * g.a}(w${tail(-g.p)})이라 ${2 * g.a} × ${par(w0.n - g.p)} = ${fyo(numText(v))}';
      return H3AiAudit.rec(v >= 0 ? numQ(prompt, v, why) : aiIntPick(r, prompt, v, [-v], why), 'dl', [...g.data, w0.n]);
    case 1:
      final (g, eta, w0) = _gd(r);
      final w1 = g.step(w0, eta);
      return H3AiAudit.rec(
          aiFrQ(r, '${g.t}에서 w₀ = ${numText(w0.n)}, 학습률 η = ${fro(_d(eta))} 경사하강법을 한 번 했을 때, w₁의 값은?', w1, [w0 + eta * g.d(w0)],
              'w₁ = ${numText(w0.n)} − ${_d(eta)} × ${_pd(g.d(w0))} = ${fyo(_d(w1))}', decimal: true),
          'w1', [...g.data, eta.n, eta.d, w0.n]);
    case 2:
      final (g, eta, w0) = _gd(r);
      final w1 = g.step(w0, eta), w2 = g.step(w1, eta);
      return H3AiAudit.rec(
          aiFrQ(r, '${g.t}에서 w₀ = ${numText(w0.n)}, 학습률 η = ${fro(_d(eta))} 경사하강법을 두 번 했을 때, w₂의 값은?', w2, [w1, w0 + eta * g.d(w0)],
              'w₁ = ${_d(w1)}이라 w₂ = ${_d(w1)} − ${_d(eta)} × ${_pd(g.d(w1))} = ${fyo(_d(w2))}', decimal: true),
          'w2', [...g.data, eta.n, eta.d, w0.n]);
    case 3:
      final (g, eta, w0) = _gd(r);
      final w1 = g.step(w0, eta);
      final l1 = g.l(w1);
      return H3AiAudit.rec(
          aiFrQ(r, '${g.t}에서 w₀ = ${numText(w0.n)}, 학습률 η = ${fro(_d(eta))} 경사하강법을 한 번 했을 때, L(w₁)의 값은?', l1, [g.l(w0), fi(g.q)],
              'w₁ = ${_d(w1)}이라 L(w₁) = ${fyo(_d(l1))}', decimal: true),
          'lw1', [...g.data, eta.n, eta.d, w0.n]);
    default:
      final (g, eta, w0) = _gd(r);
      final mv = eta * Fr(g.d(w0).n.abs());
      return H3AiAudit.rec(
          aiFrQ(r, '${g.t}에서 w₀ = ${numText(w0.n)}, 학습률 η = ${fro(_d(eta))} 경사하강법을 한 번 했을 때, w가 움직인 거리 |w₁ − w₀|의 값은?', mv, [Fr(g.d(w0).n.abs())],
              '움직인 거리는 η × |L′(w₀)| = ${_d(eta)} × ${g.d(w0).n.abs()} = ${fyo(_d(mv))}', decimal: true),
          'move', [...g.data, eta.n, eta.d, w0.n]);
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, 1, 5), p = rnd(r, -3, 5), q = rnd(r, 0, 4);
      final g = _Q(a, p, q);
      final k = Fr(1, a);
      return H3AiAudit.rec(
          aiFrQ(r, '${g.t}에 경사하강법을 쓸 때, 어떤 출발점에서도 w가 ${numText(p)}에 수렴하게 하는 학습률 η의 범위가 0 < η < k이다. k의 값은?', k, [Fr(1, 2 * a), Fr(2, a)],
              '${aiEn('w${tail(-p)}')} 한 번마다 (1 − ${2 * a}η)배가 돼요. |1 − ${2 * a}η| < 1에서 0 < η < ${fyo(k.text)}'),
          'etamax', [a, p, q]);
    case 1:
      final a = rnd(r, 1, 5), p = rnd(r, -3, 5);
      final g = _Q(a, p, 2);
      final e = Fr(1, 2 * a);
      return H3AiAudit.rec(
          aiFrQ(r, '${g.t}에서 어느 출발점에서든 경사하강법 한 번 만에 최솟값 위치에 도착하게 하는 학습률 η의 값은?', e, [Fr(1, a), Fr(1, 4 * a)],
              'w − η × ${2 * a}${aiW(p)} = ${fga(numText(p))} 늘 성립하려면 1 − ${2 * a}η = 0, η = ${fyo(e.text)}'),
          'etaone', [a, p]);
    case 2:
      final a = rnd(r, 1, 3), p = rnd(r, -2, 4);
      final g = _Q(a, p, 0);
      final eta = Fr(1, 4 * a);
      final d0 = rnd(r, 5, 60);
      var n = 0, d = fi(d0);
      while (!(d.n < d.d)) {
        d = d * Fr(1, 2);
        n++;
      }
      return H3AiAudit.rec(
          numQ('${g.t}에서 w₀ = ${numText(p + d0)}, 학습률 η = ${fro(_d(eta))} 경사하강법을 되풀이할 때, |wₙ${tail(-p)}| < 1을 처음으로 만족시키는 자연수 n의 값은?', n,
              '한 번마다 ${aiEn('w${tail(-p)}')} (1 − ${2 * a} × ${_d(eta)}) = {1/2}배가 돼요. $d0 × ({1/2})ⁿ < 1을 처음 만족하는 n은 ${fyo(n)}'),
          'steps', [a, p, d0]);
    default:
      final p = rnd(r, -2, 4), q = rnd(r, -2, 4);
      final eta = pick(r, const [Fr.c(1, 10), Fr.c(1, 5), Fr.c(1, 4)]);
      final w0 = rnd(r, -3, 6), b0 = rnd(r, -3, 6);
      final w1 = fi(w0) - eta * fi(2 * (w0 - p)), b1 = fi(b0) - eta * fi(4 * (b0 - q));
      final s = w1 + b1;
      return H3AiAudit.rec(
          aiFrQ(r, 'L(w, b) = ${aiW(p)}² + 2(b${tail(-q)})²에서 (w₀, b₀) = (${numText(w0)}, ${numText(b0)}), 학습률 η = ${fro(_d(eta))} w, b를 동시에 한 번 갱신했을 때, w₁ + b₁의 값은?', s,
              [fi(w0 + b0), fi(w0) - eta * fi(2 * (w0 - p)) + fi(b0) - eta * fi(2 * (b0 - q))],
              'w 쪽 기울기 2${aiW(p)}, b 쪽 기울기 4(b${tail(-q)})예요. w₁ = ${_d(w1)}, b₁ = ${_d(b1)}이라 합은 ${fyo(_d(s))}', decimal: true),
          'gd2', [p, q, eta.n, eta.d, w0, b0]);
  }
}

final ElemTree _h3AiOpt2 = manuscriptTree(
  id: '고3-AI최적-02',
  title: '경사하강법과 학습률',
  codes: _codes2,
  summary: '경사하강법은 w ← w − ηL′(w)로 기울기 반대쪽으로 내려가요. L(w) = a(w − p)² + q이면 오차가 매번 (1 − 2aη)배가 되어 0 < η < {1/a}일 때 수렴하고, η가 너무 크면 발산해요.',
  stages: [
    stage('고3-AI최적-02', 'check', _check, '개념 이해', 25, 'H3-AI-OP-02-K', _t2Check),
    stage('고3-AI최적-02', 'compute', _c, '기울기 · 한 번 · 두 번 갱신 · 손실 · 움직인 거리', 50, 'H3-AI-OP-02-C', _t2Calc),
    stage('고3-AI최적-02', 'compute2', _c, '수렴 조건 · 한 번에 도착 · 몇 번 만에 · 두 변수', 75, 'H3-AI-OP-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 지역 최솟값 주의 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('한 걸음으로 골짜기 경계를 넘었다면 반대쪽 최솟값에 반드시 수렴한다.', false, '첫 위치는 알 수 있지만 이후 걸음 크기에 따라 다시 경계를 넘거나 발산할 수도 있어요.'),
  ('경사하강법은 출발점에 따라 전역 최솟값이 아닌 지역 최솟값에 멈출 수 있다.', true, '가까운 골짜기 바닥에서 기울기가 0이 되어 멈춰요.'),
  ('미분 가능한 손실함수의 정의역 내부에서 극소이면 L′(w) = 0이다.', true, '미분 가능한 함수의 극소에서는 기울기가 0이에요.'),
  ('L′(w) = 0인 점은 모두 극소이다.', false, '극대이거나 극값이 아닐 수도 있어요. 좌우에서 L′의 부호를 확인해야 해요.'),
  ('양쪽 끝에서 값이 무한히 커지는 사차함수에서는 극솟값 중 가장 작은 것이 전역 최솟값이다.', true, '양 끝으로 갈수록 커지는 사차함수라면 극솟값 중 가장 작은 값이 최솟값이에요.'),
  ('여러 출발점에서 경사하강법을 해 보고 손실이 가장 작은 결과를 고르면 지역 최솟값에 갇힐 위험을 줄일 수 있다.', true, '여러 골짜기를 시험해 보는 셈이에요.'),
  ('극대인 점에서 정확히 출발하면 경사하강법은 바로 옆 극소로 움직인다.', false, '그 점에서는 기울기가 0이라 움직이지 않아요.'),
  ('f′(w) = 4(w − 1)²(w − 3)이면 w = 1에서 극소이다.', false, 'w = 1 좌우에서 f′의 부호가 둘 다 음수라 극값이 아니에요. 극소는 w = 3뿐이에요.'),
  ('최고차항의 계수가 양수인 이차 손실함수는 꼭짓점에서 전역 최솟값을 가진다.', true, '아래로 볼록한 이차함수는 꼭짓점 하나가 최솟값이에요.'),
  ('경사하강법은 출발점과 상관없이 언제나 전역 최솟값에 도착한다.', false, '출발점에 따라 지역 최솟값에 멈출 수 있어요.'),
  ('지역 최솟값의 함숫값은 항상 전역 최솟값보다 작다.', false, '전역 최솟값이 가장 작은 값이에요. 지역 최솟값은 그보다 크거나 같아요.'),
];

/// f′(w) = 4(w − α)(w − β)(w − γ), α < β < γ, α + β + γ는 3의 배수(계수 정수).
class _Quartic {
  _Quartic(this.al, this.be, this.ga)
      : c3 = -4 * (al + be + ga) ~/ 3,
        c2 = 2 * (al * be + be * ga + ga * al),
        c1 = -4 * al * be * ga;
  final int al, be, ga, c3, c2, c1;
  int f(int w) => w * w * w * w + c3 * w * w * w + c2 * w * w + c1 * w;
  int d(int w) => 4 * (w - al) * (w - be) * (w - ga);
  int get glob => f(al) <= f(ga) ? al : ga;
  int dest(int w0) => w0 < be ? al : (w0 > be ? ga : be);
  String get t {
    final parts = <String>['w⁴'];
    void add(int c, String v) {
      if (c == 0) return;
      final a = c.abs();
      parts.add('${c > 0 ? '+' : '−'} ${a == 1 && v.isNotEmpty ? '' : a}$v');
    }
    add(c3, 'w³');
    add(c2, 'w²');
    add(c1, 'w');
    return 'f(w) = ${parts.join(' ')}';
  }

  String get dt {
    final fs = [aiW(al), aiW(be), aiW(ga)]..sort((x, y) => (x == 'w' ? 0 : 1).compareTo(y == 'w' ? 0 : 1));
    return 'f′(w) = 4${fs.join()}';
  }
  List<int> get data => [al, be, ga];
}

_Quartic _quart(Random r) {
  for (;;) {
    final al = rnd(r, -4, 1), be = al + rnd(r, 1, 4), ga = be + rnd(r, 1, 4);
    if ((al + be + ga) % 3 != 0) continue;
    final q = _Quartic(al, be, ga);
    if (q.f(al) == q.f(ga)) continue;
    return q;
  }
}

ElemProblem _minOx(Random r) {
  final q = _quart(r);
  final w = pick(r, [q.al, q.be, q.ga]);
  final t = w != q.be;
  return H3AiAudit.rec(
      h1Ox('${q.dt}일 때, 함수 f(w)는 w = ${numText(w)}에서 극소이다.', t,
          'f′의 부호가 w = ${numText(q.al)}에서 − → +, w = ${numText(q.be)}에서 + → −, w = ${numText(q.ga)}에서 − → +로 바뀌어요. 극소는 w = ${numText(q.al)}, ${fyo(numText(q.ga))}.'),
      'ox:min', [...q.data, w]);
}

ElemProblem _globPick(Random r) {
  final q = _quart(r);
  final g = q.glob;
  return H3AiAudit.rec(
      aiIntPick(r, '${q.t}의 최솟값(전역 최솟값)을 주는 w의 값은?', g, [q.al, q.be, q.ga],
          'f′(w) = 4(w${tail(-q.al)})(w${tail(-q.be)})(w${tail(-q.ga)})라 극소는 w = ${numText(q.al)}, ${fyo(numText(q.ga))}. f(${numText(q.al)}) = ${numText(q.f(q.al))}, f(${numText(q.ga)}) = ${numText(q.f(q.ga))}이라 더 작은 쪽은 w = ${fyo(numText(g))}'),
      'glob', q.data);
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _minOx(r),
      2 => _globPick(r),
      3 => _fact(r, _t3Facts),
      _ => _minOx(r),
    };

ElemProblem _intQ(Random r, String prompt, int v, Iterable<int> wrong, String why) => v >= 0 ? numQ(prompt, v, why) : aiIntPick(r, prompt, v, wrong, why);

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final q = _quart(r);
      final s = q.al + q.ga;
      return H3AiAudit.rec(_intQ(r, '${q.dt}일 때, 함수 f(w)가 극소가 되는 모든 w의 값의 합은?', s, [q.al + q.be + q.ga, q.be],
          '부호가 − → +로 바뀌는 w = ${numText(q.al)}, ${numText(q.ga)}에서 극소라 합은 ${fyo(numText(s))}'), 'minsum', q.data);
    case 1:
      final q = _quart(r);
      var w0 = rnd(r, q.al - 1, q.ga + 1);
      if (w0 == q.al || w0 == q.be || w0 == q.ga) w0 = q.ga + 1;
      final v = q.d(w0);
      return H3AiAudit.rec(_intQ(r, '${q.dt}일 때, f′(${numText(w0)})의 값은?', v, [-v], '4 × ${par(w0 - q.al)} × ${par(w0 - q.be)} × ${par(w0 - q.ga)} = ${fyo(numText(v))}'),
          'dval', [...q.data, w0]);
    case 2:
      final q = _quart(r);
      final cands = [for (var w = q.al - 2; w <= q.ga + 2; w++) if (w != q.al && w != q.be && w != q.ga) w];
      final w0 = pick(r, cands);
      final g = q.dest(w0);
      return H3AiAudit.rec(aiIntPick(r, '${q.dt}인 함수 f(w)에 대하여 w₀ = ${numText(w0)}에서 출발해 충분히 작은 학습률로 경사하강법을 되풀이할 때, w가 가까워지는 값은?', g, [q.al, q.be, q.ga],
          '${aiEn('w₀ = ${numText(w0)}')} 극대점 w = ${numText(q.be)}의 ${w0 < q.be ? '왼쪽' : '오른쪽'}이라 그쪽 골짜기 바닥 w = ${fro(numText(g))} 내려가요.'),
          'dest', [...q.data, w0]);
    case 3:
      final q = _quart(r);
      final v = q.f(q.al) - q.f(q.ga);
      return H3AiAudit.rec(_intQ(r, '${q.t}에서 f(${numText(q.al)}) − f(${numText(q.ga)})의 값은?', v, [-v],
          'f(${numText(q.al)}) = ${numText(q.f(q.al))}, f(${numText(q.ga)}) = ${numText(q.f(q.ga))}이라 차는 ${fyo(numText(v))}'), 'fdiff', q.data);
    default:
      final q = _quart(r);
      final lo = q.al - 3, hi = q.ga + 3;
      final g = q.glob;
      final cnt = [for (var w = lo; w <= hi; w++) w].where((w) => w != q.be && q.dest(w) == g).length;
      return H3AiAudit.rec(numQ('${q.t}에 대하여 정수 w₀ (${numText(lo)} ≤ w₀ ≤ ${numText(hi)})에서 출발해 충분히 작은 학습률로 경사하강법을 할 때, 전역 최솟값의 위치에 가까워지는 w₀의 개수는?', cnt,
          '전역 최솟값은 w = ${fyo(numText(g))}. 극대점 w = ${numText(q.be)}의 ${g < q.be ? '왼쪽' : '오른쪽'}에서 출발한 정수만 세면 $cnt개예요.'), 'startcnt', [...q.data, lo, hi]);
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final q = _quart(r);
      final v = q.f(q.glob);
      return H3AiAudit.rec(_intQ(r, '${q.t}의 최솟값은?', v, [q.f(q.al) == v ? q.f(q.ga) : q.f(q.al), q.f(q.be)],
          '극소 w = ${numText(q.al)}, ${numText(q.ga)}에서 f의 값은 ${numText(q.f(q.al))}, ${numText(q.f(q.ga))}이라 최솟값은 ${fyo(numText(v))}'), 'fmin', q.data);
    case 1:
      final a = rnd(r, -3, 3), b = a + rnd(r, 1, 4);
      final twice = r.nextBool();
      final dbl = twice ? a : b, sgl = twice ? b : a;
      return H3AiAudit.rec(aiIntPick(r, 'f′(w) = 4${aiW(dbl)}²${aiW(sgl)}일 때, 함수 f(w)가 극소가 되는 w의 값은?', sgl, [dbl],
          'w = ${numText(dbl)}의 좌우에서 ${aiW(dbl)}² ≥ 0이라 f′의 부호가 바뀌지 않아 극값이 아니에요. 부호가 − → +로 바뀌는 w = ${fyo(numText(sgl))}'), 'dbl', [dbl, sgl]);
    case 2:
      final q = _quart(r);
      final g = q.glob, loc = g == q.al ? q.ga : q.al;
      final cands = [for (var w = q.al - 2; w <= q.ga + 2; w++) if (w != q.be && q.dest(w) == loc) w];
      final w0 = pick(r, cands);
      final v = q.f(loc) - q.f(g);
      return H3AiAudit.rec(numQ('${q.t}에 대하여 w₀ = ${numText(w0)}에서 출발해 충분히 작은 학습률로 경사하강법을 할 때, 도착하는 곳의 함숫값과 f(w)의 최솟값의 차는?', v,
          'w₀ = ${numText(w0)}에서는 w = ${numText(loc)}(지역 최솟값)에 갇혀요. f(${numText(loc)}) − f(${numText(g)}) = ${numText(q.f(loc))} − ${par(q.f(g))} = ${fyo(v)}'),
          'trap', [...q.data, w0]);
    default:
      final q = _quart(r);
      final v = q.f(q.be);
      return H3AiAudit.rec(_intQ(r, '${q.t}의 극댓값은?', v, [q.f(q.al), q.f(q.ga)], '극대는 부호가 + → −로 바뀌는 w = ${fyo(numText(q.be))}. f(${numText(q.be)}) = ${fyo(numText(v))}'),
          'fmax', q.data);
  }
}

final ElemTree _h3AiOpt3 = manuscriptTree(
  id: '고3-AI최적-03',
  title: '지역 최솟값 주의',
  codes: _codes3,
  summary: '경사하강법은 기울기 0인 골짜기 바닥에서 멈춰요. 골짜기가 여러 개면 출발점에 따라 지역 최솟값에 갇힐 수 있어서, 극솟값을 견주어 전역 최솟값을 확인해요.',
  stages: [
    stage('고3-AI최적-03', 'check', _check, '개념 이해', 25, 'H3-AI-OP-03-K', _t3Check),
    stage('고3-AI최적-03', 'compute', _c, '극소의 위치 · f′의 값 · 도착점 · 극솟값 비교 · 출발점 세기', 55, 'H3-AI-OP-03-C', _t3Calc),
    stage('고3-AI최적-03', 'compute2', _c, '최솟값 · 중근 함정 · 갇힘의 손해 · 극댓값', 75, 'H3-AI-OP-03-D', _t3Deep),
  ],
);

// ───────────────────────── 응용 트리 ─────────────────────────

final ElemTree _h3AiOptApplied = appliedTree(
  id: '고3-AI최적-응용',
  title: '최적화와 의사결정 응용',
  codes: _codesAll,
  summary: '손실 · 경사하강 · 극소를 거꾸로 쓰거나 이어 써요. 「최소에서는 기울기 0」, 「한 걸음은 η × 기울기」, 「갇힐 수 있으니 극솟값 비교」 세 가지가 핵심이에요.',
  remember: 'MSE = {1/n}∑(yᵢ − ŷᵢ)² · 가장 좋은 상수 = 평균 · w ← w − ηL′(w) · 0 < η < {1/a}이면 수렴 · 극소는 f′의 부호가 − → +',
  core: '손실을 정하고, 기울기 반대쪽으로 알맞은 걸음으로 내려가되, 지역 최솟값에 갇히지 않았는지 확인해요',
  typePrefix: 'H3-AI-OPX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 20,
  blank: (r, i) {
    if (i.isEven) {
      final ys = [for (var k = 0; k < 3; k++) rnd(r, 1, 12)];
      final base = (sumI(ys) + 3) ~/ 4;
      final m = rnd(r, base + 1, base + 5);
      final x = 4 * m - sumI(ys);
      return H3AiAudit.rec(numQ('자료 ${_list(ys)}, □를 하나의 상수로 예측할 때 MSE를 가장 작게 하는 상수가 $m일 때, □ 안에 알맞은 수는?', x,
          '가장 좋은 상수는 평균이라 ${sumI(ys)} + □ = ${4 * m}, □ = ${fyo(x)}'), 'blankmean', [...ys, m]);
    }
    final p = rnd(r, 1, 6), w0 = p + rnd(r, 2, 8);
    final eta = Fr(1, 4);
    final w1 = fi(w0) - eta * fi(2 * (w0 - p));
    return H3AiAudit.rec(aiFrQ(r, 'L(w) = (w − $p)²에서 w₀ = □, 학습률 η = 0.25로 경사하강법을 한 번 했더니 w₁ = ${fida(_d(w1))}. □ 안에 알맞은 수는?', fi(w0), [w1],
        'w₁ = w₀ − 0.5(w₀ − $p) = (w₀ + $p) ÷ 2라 w₀ = 2 × ${_d(w1)} − $p = ${fyo(w0)}'), 'blankw0', [p, w1.n, w1.d]);
  },
  reverse: (r, i) {
    if (i.isEven) {
      final a = rnd(r, 1, 3), p = rnd(r, 1, 6), w0 = p + rnd(r, 1, 6);
      final eta = pick(r, const [Fr.c(1, 10), Fr.c(1, 5)]);
      final dl = fi(2 * a * (w0 - p));
      final w1 = fi(w0) - eta * dl;
      return H3AiAudit.rec(aiFrQ(r, 'w₀ = $w0, w₁ = ${_d(w1)}이고 L′(w₀) = ${dl.n}일 때, 사용한 학습률 η의 값은?', eta, [dl, eta * fi(2)],
          'η = (w₀ − w₁) ÷ L′(w₀) = ${_d(fi(w0) - w1)} ÷ ${dl.n} = ${fyo(_d(eta))}', decimal: true), 'reveta', [w0, w1.n, w1.d, dl.n]);
    }
    final a = rnd(r, 2, 6);
    return H3AiAudit.rec(numQ('L(w) = a(w − 1)² + 2에 경사하강법이 수렴하는 학습률 η의 범위가 0 < η < {1/$a}일 때, 자연수 a의 값은?', a, '수렴 조건은 0 < η < {1/a}라 a = ${fyo(a)}'), 'reva', [a]);
  },
  mix: (r, i) {
    final (ys, ps) = _yy(r, 4);
    final s = _sse(ys, ps);
    final m = Fr(s, 4);
    final v = fi(s) + m;
    return H3AiAudit.rec(aiFrQ(r, '실제값 ${_list(ys)}에 대한 예측값이 각각 ${_list(ps)}일 때, 오차제곱합과 평균제곱오차의 합은?', v, [fi(s), m],
        '오차제곱합 $s, MSE ${_d(m)}이라 합은 ${fyo(_d(v))}', decimal: true), 'mixsse', [...ys, ...ps]);
  },
  twoStep: (r, i) {
    final ys = [for (var k = 0; k < 4; k++) rnd(r, 1, 12)];
    final c = meanFr(ys);
    final eta = Fr(1, 4);
    final w0 = fi(0);
    // L(w) = (1/4)∑(yᵢ − w)²,  L′(w) = 2(w − ȳ)
    final w1 = w0 - eta * fi(2) * (w0 - c);
    return H3AiAudit.rec(aiFrQ(r, '자료 ${aiEul(_list(ys))} 상수 w로 예측하는 손실 L(w) = {1/4}∑(yᵢ − w)²에 대하여 L′(w) = 2(w − ȳ)이다. w₀ = 0, 학습률 η = 0.25로 경사하강법을 한 번 했을 때, w₁의 값은?', w1, [c, c * fi(2)],
        'ȳ = ${_d(c)}이라 w₁ = 0 − 0.25 × 2 × (0 − ${_d(c)}) = ${fyo(_d(w1))}', decimal: true), 'twoconst', ys);
  },
  speed: (r, i) {
    final p = rnd(r, 1, 6), w0 = p + rnd(r, 1, 6);
    return H3AiAudit.rec(numQ('L(w) = (w − $p)²에서 w₀ = $w0, 학습률 η = 0.5로 경사하강법을 한 번 했을 때, w₁의 값은?', p, '$w0 − 0.5 × 2($w0 − $p) = ${fyo(p)}'), 'speedhalf', [p, w0]);
  },
);

/// 고3 「인공지능 수학」 4단원 「최적화와 의사결정」.
final ElemUnit unitH3AiOpt = ElemUnit(
  id: 'h3-ai-opt',
  grade: 12,
  term: 2,
  title: '최적화와 의사결정',
  achievementCodes: _codesAll,
  trees: [_h3AiOpt1, _h3AiOpt2, _h3AiOpt3],
  applied: _h3AiOptApplied,
);
