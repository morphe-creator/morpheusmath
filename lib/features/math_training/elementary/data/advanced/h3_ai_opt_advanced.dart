/// 고3 「최적화와 의사결정」 심화 사다리 Lv 2~4(최상위 Lv 5는 [h3AiOptLadder.steps] 끝에 붙이기만 하면 된다).
///
/// - Lv 2 응용: 손실함수 · MSE ㄱ·ㄴ·ㄷ, ŷ = wx의 가장 좋은 w, 「풀이 1 vs 풀이 2」 MSE를 가장 작게 하는 상수.
/// - Lv 3 심화 Lv1: 경사하강법 · 학습률 ㄱ·ㄴ·ㄷ, 수렴하는 학습률 중 가장 빠른 것, 「풀이 1 vs 풀이 2」 두 번 갱신.
/// - Lv 4 심화 Lv2: 지역 최솟값 ㄱ·ㄴ·ㄷ, 갇힘의 손해, 「풀이 1 vs 풀이 2」 사차함수의 최솟값.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

String _d(Fr f) => frD(f, decimal: true);
String _pd(Fr f) => f.sign < 0 ? '(${_d(f)})' : _d(f);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final e = rnd(r, 2, 5);
  return aiHap(r, '실제값 y₁, …, yₙ과 예측값 ŷ₁, …, ŷₙ의 평균제곱오차(MSE)에 대하여', [
    ('모든 예측이 $e만큼씩 크면 MSE는 ${fida(e * e)}.', '오차가 모두 −$e라 제곱의 평균이 ${fyo(e * e)}', '모든 예측이 $e만큼씩 크면 MSE는 ${fida(e)}.', '오차를 제곱해서 ${fyo(e * e)}'),
    ('MSE가 0이면 모든 예측이 정확하다.', '제곱의 합이 0이면 오차가 모두 0이에요', 'MSE가 0이면 예측의 평균만 실제값의 평균과 같다.', '제곱의 합이 0이면 오차가 하나하나 모두 0이에요'),
    ('상수 c로 예측할 때 MSE는 c = ȳ에서 가장 작다.', 'c에 대한 이차함수의 꼭짓점이 ȳ예요', '상수 c로 예측할 때 MSE는 c = 0에서 가장 작다.', 'c = ȳ에서 가장 작아요'),
    ('오차 하나가 2배가 되면 그 오차의 제곱은 4배가 된다.', '(2e)² = 4e²이에요', 'MSE는 오차의 절댓값의 평균과 늘 같다.', '제곱의 평균과 절댓값의 평균은 보통 달라요'),
  ], 'MSE 문장은 「오차를 제곱해 평균」을 그대로 계산해 보면 판단돼요.');
}

ElemAdvancedItem _lv2BestW(Random r) {
  final xs = [for (var k = 0; k < 4; k++) rnd(r, 1, 5)], ys = [for (var k = 0; k < 4; k++) rnd(r, 1, 15)];
  final sxy = dot(xs, ys), sxx = dot(xs, xs);
  final w = Fr(sxy, sxx);
  final p0 = aiFrQ(r, '자료 ${aiEul([for (var k = 0; k < 4; k++) '(${numText(xs[k])}, ${numText(ys[k])})'].join(', '))} 원점을 지나는 모델 ŷ = wx로 예측할 때, 평균제곱오차를 가장 작게 하는 w의 값은?', w,
      [Fr(sumI(ys), sumI(xs)), Fr(sxx, sxy), Fr(sxy, 4)],
      aiDeep('L(w) = {1/4}∑(yᵢ − wxᵢ)²이고 L′(w) = −{1/2}∑xᵢ(yᵢ − wxᵢ) = 0에서 w = {∑xᵢyᵢ/∑xᵢ²} = {$sxy/$sxx}라 ${fyo(w.text)}',
          'L(w)는 w에 대한 아래로 볼록한 이차함수라 L′(w) = 0인 곳이 바로 최솟값이에요.',
          '각 점의 기울기 {yᵢ/xᵢ}의 평균을 쓰면 답이 달라요. 오차제곱합을 줄이는 w는 x가 큰 점에 더 큰 무게를 주는 {∑xᵢyᵢ/∑xᵢ²}예요.',
          '고2 「미분」에서 이차함수의 최솟값을 도함수 0으로 찾은 것과 같아요.'));
  return aiRec(aiTrig(p0, '손실을 최소로 하는 모수는 「손실의 도함수 = 0」에서 나와요.'), 'bestw', [...xs, ...ys]);
}

ElemAdvancedItem _lv2Compare(Random r) {
  final ys = [for (var k = 0; k < 5; k++) rnd(r, 1, 20)];
  final m = meanFr(ys);
  final sorted = [...ys]..sort();
  final med = fi(sorted[2]);
  final w2 = Fr(sorted.first + sorted.last, 2);
  if (med == m || w2 == m) return _lv2Compare(r);
  return aiRec(
      aiCompare(r, '자료 ${feul(ys.join(', '))} 하나의 상수 c로 예측할 때, 평균제곱오차를 가장 작게 하는 c를', (
        '풀이 1: L(c) = {1/5}∑(yᵢ − c)²을 미분해 0으로 두면 c = {∑yᵢ/5}이므로 값은 ${_d(m)}이다.',
        '풀이 2: MSE를 가장 작게 하는 상수는 평균이므로 ${sumI(ys)} ÷ 5를 계산하여 값은 ${_d(m)}이다.',
      ), (
        '풀이 1: 가운데 값이 오차를 가장 작게 하므로 중앙값을 골라 값은 ${_d(med)}이다.',
        '풀이 2: 가장 작은 값과 가장 큰 값의 가운데이므로 값은 ${_d(w2)}이다.',
      ),
          ans: _d(m),
          better: '풀이 1은 「왜 평균인지」를 보여 주는 증명이고, 풀이 2는 그 결과를 바로 쓰는 빠른 풀이예요. 처음 한 번은 풀이 1로 이해하고 그 뒤엔 풀이 2를 쓰면 좋아요.',
          bad1: '중앙값은 오차의 절댓값의 평균(MAE)을 가장 작게 하는 값이에요.',
          bad2: '양 끝값의 가운데는 가장 큰 오차를 줄이는 값이지, 제곱 평균을 줄이는 값이 아니에요.',
          trigger: '손실이 제곱이면 평균, 절댓값이면 중앙값.'),
      'cmpbestc', ys);
}

ElemAdvancedItem h3AiOptLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2BestW(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final a = rnd(r, 1, 4), p = rnd(r, -2, 5);
  final lead = 'L(w) = ${a == 1 ? '' : a}${aiW(p)}² + 1에 학습률 η로 경사하강법 w ← w − ηL′(w)를 쓸 때 (단, 시작값은 ${numText(p)}가 아니다)';
  return aiHap(r, lead, [
    ('η = ${Fr(1, 2 * a).text}이면 어느 출발점에서든 한 번에 w = ${numText(p)}에 도착한다.', '1 − ${2 * a}η = 0이에요', 'η = ${Fr(1, a).text}이면 어느 출발점에서든 한 번에 w = ${numText(p)}에 도착한다.', '1 − ${2 * a}η = −1이라 반대편으로 같은 거리만큼 튀어 왕복해요'),
    ('η = ${Fr(1, a).text}이면 w는 두 값을 번갈아 오간다.', '오차가 매번 −1배라 왔다 갔다 해요', 'η = ${Fr(1, a).text}이면 w는 ${numText(p)}에 수렴한다.', '오차가 매번 −1배라 줄지 않아요'),
    ('η = ${Fr(3, 2 * a).text}이면 w는 발산한다.', '오차가 매번 −2배가 돼요', 'η = ${Fr(3, 2 * a).text}이면 w는 수렴하지만 느리다.', '|1 − 3| = 2 > 1이라 발산해요'),
    ('0 < η < ${Fr(1, 2 * a).text}이면 w는 한쪽에서 ${numText(p)}에 다가간다.', '1 − ${2 * a}η가 0과 1 사이라 부호가 바뀌지 않아요', '0 < η < ${Fr(1, 2 * a).text}이면 w는 ${numText(p)}의 양쪽을 번갈아 오가며 다가간다.', '1 − ${2 * a}η가 양수라 늘 같은 쪽에서 다가가요'),
  ], '학습률 문장은 「오차가 한 번에 (1 − 2aη)배」 하나로 모두 판단해요.');
}

ElemAdvancedItem _lv3Fast(Random r) {
  final a = rnd(r, 1, 4);
  final cands = [for (final k in const [1, 2, 3, 4, 5, 6, 7, 8]) Fr(k, 8 * a)];
  // |1 − 2aη|가 가장 작은 η: k = 4 (η = 1/(2a))
  final shown = ([...cands]..shuffle(r)).take(5).toList();
  if (!shown.contains(Fr(1, 2 * a))) {
    shown[0] = Fr(1, 2 * a);
  }
  shown.sort((x, y) => (x.n * y.d).compareTo(y.n * x.d));
  final best = Fr(1, 2 * a);
  final p0 = h1Fixed( 'L(w) = ${a == 1 ? '' : a}(w − 1)²에 경사하강법을 쓸 때, 학습률 후보 ${shown.map((e) => e.text).join(', ')} 중 w를 가장 빨리 1에 가까워지게 하는 학습률은? (단, 처음 w ≠ 1이다.)', best.text,
      [for (final e in shown) e.text],
      aiDeep('w − 1은 한 번마다 (1 − ${2 * a}η)배가 돼요. 이 수의 절댓값이 가장 작은 η가 가장 빨라서 η = ${fyo(best.text)}',
          '수렴 속도는 「한 번에 남는 오차의 비율」 |1 − 2aη|로 정해져요. 0에 가까울수록 빨라요.',
          '후보마다 두세 번 직접 갱신해 볼 수도 있지만, 비율 하나만 견주면 계산 없이 끝나요.',
          '고2 「등비수열」에서 공비의 절댓값이 작을수록 빨리 0에 가까워지는 것과 같아요.'));
  return aiRec(aiTrig(p0, '경사하강법의 오차는 공비 (1 − 2aη)인 등비수열이에요.'), 'fasteta', [a, for (final e in shown) ...[e.n, e.d]]);
}

ElemAdvancedItem _lv3Compare(Random r) {
  final a = rnd(r, 1, 2), p = rnd(r, -2, 4), d0 = rnd(r, 2, 8) * pick<int>(r, const [1, -1]);
  final eta = pick(r, a == 1 ? const [Fr.c(1, 10), Fr.c(1, 5), Fr.c(1, 4)] : const [Fr.c(1, 10), Fr.c(1, 8)]);
  final w0 = p + d0;
  final f = fi(1) - fi(2 * a) * eta;
  final w1 = fi(p) + f * fi(d0), w2 = fi(p) + f * f * fi(d0);
  final up = fi(1) + fi(2 * a) * eta;
  final bad1 = fi(p) + up * up * fi(d0);
  final fa = fi(1) - fi(a) * eta;
  final bad2 = fi(p) + fa * fa * fi(d0);
  if (bad1 == w2 || bad2 == w2) return _lv3Compare(r);
  final lt = 'L(w) = ${a == 1 ? '' : a}${aiW(p)}²';
  return aiRec(
      aiCompare(r, '$lt에서 w₀ = ${numText(w0)}, 학습률 η = ${fro(_d(eta))} 경사하강법을 두 번 했을 때 w₂를', (
        '풀이 1: w₁ = ${numText(w0)} − ${_d(eta)} × ${_pd(fi(2 * a * d0))} = ${_d(w1)}이고, 한 번 더 갱신하므로 값은 ${_d(w2)}이다.',
        '풀이 2: ${fga('w${tail(-p)}')} 한 번마다 ${_d(f)}배가 되므로 w₂ = ${numText(p)} + ${_pd(f * f)} × ${fro(_pd(fi(d0)))} 값은 ${_d(w2)}이다.',
      ), (
        '풀이 1: 기울기 방향으로 w ← w + ηL′(w)를 두 번 하므로 값은 ${_d(bad1)}이다.',
        '풀이 2: ${fga('w${tail(-p)}')} 한 번마다 ${_d(fa)}배가 되므로 값은 ${_d(bad2)}이다.',
      ),
          ans: _d(w2),
          better: '풀이 1은 정의대로라 늘 맞고, 풀이 2는 오차가 등비수열이라는 점을 써서 여러 번 갱신해도 거듭제곱 한 번으로 끝나요.',
          bad1: '경사하강법은 기울기의 반대 방향(w − ηL′(w))으로 가요. 더하면 손실이 커지는 쪽으로 가요.',
          bad2: 'L′(w) = ${2 * a}${aiW(p)}라 비율은 1 − ${2 * a}η예요. 미분할 때 지수 2를 내리지 않았어요.',
          trigger: '이차 손실의 경사하강법은 「오차 × (1 − 2aη)」를 되풀이하는 등비수열.'),
      'cmpw2', [a, p, eta.n, eta.d, w0]);
}

ElemAdvancedItem h3AiOptLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Fast(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// f′(w) = 4(w − α)(w − β)(w − γ) (α + β + γ는 3의 배수).
(int, int, int, int Function(int)) _quart(Random r) {
  for (;;) {
    final al = rnd(r, -4, 1), be = al + rnd(r, 1, 4), ga = be + rnd(r, 1, 4);
    if ((al + be + ga) % 3 != 0) continue;
    final c3 = -4 * (al + be + ga) ~/ 3, c2 = 2 * (al * be + be * ga + ga * al), c1 = -4 * al * be * ga;
    int f(int w) => w * w * w * w + c3 * w * w * w + c2 * w * w + c1 * w;
    if (f(al) == f(ga)) continue;
    return (al, be, ga, f);
  }
}

String _dt(int al, int be, int ga) => 'f′(w) = 4${aiW(al)}${aiW(be)}${aiW(ga)}';

ElemAdvancedItem _lv4Hap(Random r) {
  final (al, be, ga, _) = _quart(r);
  return aiHap(r, '${_dt(al, be, ga)}인 손실함수 f(w)에 충분히 작은 학습률로 경사하강법을 쓸 때', [
    ('w₀ = ${numText(be - 1 == al ? al - 1 : be - 1)}에서 출발하면 w는 ${numText(al)}에 가까워진다.', '극대점 w = ${numText(be)}의 왼쪽 골짜기 바닥이 w = ${fyo(numText(al))}',
        'w₀ = ${numText(be - 1 == al ? al - 1 : be - 1)}에서 출발하면 w는 ${numText(ga)}에 가까워진다.', '극대점 w = ${aiEul(numText(be))} 넘어가지 못해 왼쪽 바닥 w = ${fro(numText(al))} 가요'),
    ('w₀ = ${numText(be)}에서 출발하면 w는 움직이지 않는다.', 'f′(${numText(be)}) = 0이에요', 'w₀ = ${numText(be)}에서 출발하면 w는 더 낮은 극소로 움직인다.', 'f′(${numText(be)}) = 0이라 그 자리에 멈춰요'),
    ('f는 극소가 되는 점이 2개이다.', 'w = ${numText(al)}, ${numText(ga)}에서 극소예요', 'f는 극소가 되는 점이 3개이다.', 'w = ${aiEn(numText(be))} 극대예요'),
    ('도착한 점에서 f′(w) = 0이어도 그 점이 최솟값을 주는지는 따로 확인해야 한다.', '지역 최솟값일 수 있어요', '도착한 점에서 f′(w) = 0이면 그 점에서 f는 최솟값을 가진다.', '지역 최솟값일 수 있어요'),
  ], '극대점이 골짜기의 경계예요. 출발점이 경계의 어느 쪽인지만 보면 도착점이 정해져요.');
}

ElemAdvancedItem _lv4Trap(Random r) {
  final (al, be, ga, f) = _quart(r);
  final g = f(al) < f(ga) ? al : ga, loc = g == al ? ga : al;
  final v = f(loc) - f(g);
  final w0 = loc == al ? al - 1 : ga + 1;
  final p0 = numQ('${_dt(al, be, ga)}이고 f(0) = 0인 손실함수 f(w)에 대하여 w₀ = ${numText(w0)}에서 출발해 충분히 작은 학습률로 경사하강법을 할 때, 도착한 곳의 함숫값과 f(w)의 최솟값의 차는?', v,
      aiDeep('f(w) = w⁴ + …를 적분해 구하면 f(${numText(al)}) = ${numText(f(al))}, f(${numText(ga)}) = ${fyo(numText(f(ga)))}. w₀ = ${fen(numText(w0))} w = ${numText(loc)} 골짜기라 그곳에 갇히고, 차는 ${fyo(v)}',
          '경사하강법은 가까운 골짜기의 바닥으로만 가요. 그래서 도착점과 전역 최솟값을 견줘 손해를 재요.',
          '여러 출발점에서 돌려 가장 낮은 값을 고르면 이 손해를 피할 수 있어요.',
          '고2 「도함수의 활용」에서 극솟값들을 견줘 최솟값을 찾은 것과 같아요.'));
  return aiRec(aiTrig(p0, '도착점이 전역 최솟값인지는 극솟값들을 모두 견줘 확인해요.'), 'trap', [al, be, ga, w0]);
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (al, be, ga, f) = _quart(r);
  final m = min(f(al), f(ga));
  final bad1 = f(al), bad2 = f(be);
  if (bad1 == m || bad2 == m) return _lv4Compare(r);
  return aiRec(
      aiCompare(r, '${_dt(al, be, ga)}이고 f(0) = 0인 함수 f(w)의 최솟값을', (
        '풀이 1: 극소가 되는 w = ${numText(al)}, ${numText(ga)}에서 f의 값 ${numText(f(al))}, ${numText(f(ga))} 중 작은 쪽을 고르므로 값은 ${numText(m)}이다.',
        '풀이 2: f는 w → ±∞일 때 한없이 커지므로 최소는 두 극솟값 중 작은 쪽이고, 둘을 견주면 값은 ${numText(m)}이다.',
      ), (
        '풀이 1: 가장 왼쪽 임계점 w = ${fga(numText(al))} 최솟값을 주므로 값은 ${numText(bad1)}이다.',
        '풀이 2: f′(w) = 0인 가운데 점 w = ${numText(be)}에서 최소이므로 값은 ${numText(bad2)}이다.',
      ),
          ans: numText(m),
          better: '풀이 2는 「사차함수는 양 끝이 위로 올라가서 최솟값이 반드시 극솟값 중에 있다」는 근거까지 밝혀서 더 탄탄해요. 계산은 두 풀이가 같아요.',
          bad1: '임계점의 위치만 보고 골랐어요. 함숫값을 견줘야 해요.',
          bad2: 'w = ${fen(numText(be))} f′의 부호가 + → −로 바뀌는 극대예요.',
          trigger: '최솟값 = 극솟값들(과 끝값) 중 가장 작은 값. 극소 · 극대는 f′의 부호 변화로 가려요.'),
      'cmpfmin', [al, be, ga]);
}

ElemAdvancedItem h3AiOptLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Trap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h3AiOptLadder = ElemAdvancedLadder(
  unitId: 'h3-ai-opt',
  treeId: '고3-AI최적-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: 'MSE ㄱ·ㄴ·ㄷ · 가장 좋은 w · 풀이 비교(가장 좋은 상수)',
      summary: '평균제곱오차의 성질을 ㄱ·ㄴ·ㄷ으로 판단하고, ŷ = wx의 가장 좋은 w를 구하고, MSE를 가장 작게 하는 상수를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 손실함수 · MSE', 'ŷ = wx의 가장 좋은 w', '풀이 1 vs 풀이 2 가장 좋은 상수'],
      seconds: 80,
      gen: h3AiOptLv2,
      guideSource: h3AiOptGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '경사하강법 ㄱ·ㄴ·ㄷ · 가장 빠른 학습률 · 풀이 비교(두 번 갱신)',
      summary: '학습률에 따른 수렴 · 진동 · 발산을 판단하고, 가장 빨리 수렴하는 학습률을 고르고, 두 번 갱신한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 경사하강법 · 학습률', '가장 빨리 수렴하는 학습률', '풀이 1 vs 풀이 2 두 번 갱신'],
      seconds: 100,
      gen: h3AiOptLv3,
      guideSource: h3AiOptGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '지역 최솟값 ㄱ·ㄴ·ㄷ · 갇힘의 손해 · 풀이 비교(최솟값)',
      summary: '출발점에 따른 도착점과 극소 · 극대를 판단하고, 지역 최솟값에 갇혔을 때의 손해를 구하고, 사차함수의 최솟값을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 지역 최솟값', '지역 최솟값에 갇힌 손해', '풀이 1 vs 풀이 2 사차함수의 최솟값'],
      seconds: 120,
      gen: h3AiOptLv4,
      guideSource: h3AiOptGuideLv4,
    ),
  ],
);
