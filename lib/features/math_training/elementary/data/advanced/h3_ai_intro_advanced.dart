/// 고3 「인공지능과 수학」 심화 사다리 Lv 2~4(최상위 Lv 5는 [h3AiIntroLadder.steps] 끝에 붙이기만 하면 된다).
///
/// - Lv 2 응용: 특징 벡터 · 거리 · 정규화 ㄱ·ㄴ·ㄷ, k-최근접 이웃 거리, 「풀이 1 vs 풀이 2」 최소-최대 정규화.
/// - Lv 3 심화 Lv1: 퍼셉트론 ㄱ·ㄴ·ㄷ, AND 게이트가 되는 편향의 개수, 「풀이 1 vs 풀이 2」 가중합.
/// - Lv 4 심화 Lv2: 최근접 이웃 · 정규화의 함정 ㄱ·ㄴ·ㄷ, 퍼셉트론 학습 규칙 한 번, 「풀이 1 vs 풀이 2」 거리의 제곱.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

String _p(int v) => par(v);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final a = rnd(r, 1, 5), b = rnd(r, 1, 5), c = rnd(r, 6, 9);
  final lo = rnd(r, 10, 40), hi = lo + pick<int>(r, const [10, 20, 40, 50]);
  final x = lo + (hi - lo) ~/ 2;
  return aiHap(r, '자료를 수로 나타내는 방법에 대하여', [
    (
      '두 점 ($a, $b), ($c, $b) 사이의 거리의 제곱은 ${(c - a) * (c - a)}이다.',
      'y좌표가 같아 (${c - a})²이에요',
      '두 점 ($a, $b), ($c, $b) 사이의 거리의 제곱은 ${c - a}이다.',
      '${fen(c - a)} 거리 자체예요. 제곱하면 ${fyo((c - a) * (c - a))}'
    ),
    (
      '최솟값이 $lo, 최댓값이 $hi인 특징에서 ${aiEul(x)} 최소-최대 정규화하면 0.5이다.',
      '($x − $lo) ÷ ($hi − $lo) = 0.5예요',
      '최솟값이 $lo, 최댓값이 $hi인 특징에서 ${aiEul(x)} 최소-최대 정규화하면 ${decText(x / hi)}이다.',
      '최댓값으로만 나누면 안 돼요. 최솟값을 빼고 범위로 나눠 0.5예요'
    ),
    (
      '원-핫 벡터에서 서로 다른 두 범주 사이의 거리의 제곱은 항상 2이다.',
      '1인 자리가 두 곳 달라 1² + 1² = 2예요',
      '원-핫 벡터에서 서로 다른 두 범주 사이의 거리의 제곱은 범주의 개수와 같다.',
      '범주 수와 상관없이 다른 자리는 두 곳뿐이라 늘 2예요'
    ),
    (
      '맨해튼 거리는 각 성분의 차의 절댓값을 모두 더한 값이다.',
      '격자 길을 따라 걷는 거리예요',
      '맨해튼 거리는 언제나 유클리드 거리보다 작다.',
      '맨해튼 거리는 유클리드 거리보다 크거나 같아요(삼각형의 두 변의 합 ≥ 나머지 한 변)'
    ),
  ], '거리 · 정규화 문장은 작은 예(좌표 하나만 다를 때)를 직접 넣어 확인해요.');
}

ElemAdvancedItem _lv2Knn(Random r) {
  final q = [rnd(r, 2, 6), rnd(r, 2, 6)];
  final pts = <List<int>>[];
  final ds = <int>{};
  while (pts.length < 5) {
    final p = [rnd(r, 0, 9), rnd(r, 0, 9)];
    final d = (p[0] - q[0]) * (p[0] - q[0]) + (p[1] - q[1]) * (p[1] - q[1]);
    if (d == 0 || ds.contains(d)) continue;
    ds.add(d);
    pts.add(p);
  }
  final sorted = [...ds]..sort();
  final v = sorted[2];
  final p0 = numQ('새 자료 ${aiWa('(${q[0]}, ${q[1]})')} 학습 자료 ${aiGa(pts.map((p) => '(${p[0]}, ${p[1]})').join(', '))} 있다. 3-최근접 이웃으로 분류할 때 고르는 세 이웃 가운데 가장 먼 이웃까지의 거리의 제곱은?', v,
      aiDeep('거리의 제곱은 차례로 ${fyo([for (final p in pts) (p[0] - q[0]) * (p[0] - q[0]) + (p[1] - q[1]) * (p[1] - q[1])].join(', '))}. 작은 것부터 세 개는 ${sorted.take(3).join(', ')}이라 답은 ${fyo(v)}',
          '거리의 크기 순서는 제곱해도 그대로라 근호 없이 거리의 제곱만 견줘도 돼요.',
          '실제 거리(√{…})를 모두 구해 견줄 수도 있지만 계산이 길어지고 어림 실수가 생겨요.',
          '고1 「두 점 사이의 거리」 공식을 그대로 써요.'));
  return aiRec(aiTrig(p0, '가까운 순서만 필요하면 거리의 제곱으로 견줘요.'), 'knn3d', [...q, for (final p in pts) ...p]);
}

ElemAdvancedItem _lv2Compare(Random r) {
  final lo = rnd(r, 1, 6) * 10, span = pick<int>(r, const [20, 40, 50, 80]);
  final hi = lo + span;
  final x = lo + span * pick<int>(r, const [1, 3]) ~/ 4;
  final v = Fr(x - lo, span);
  final w1 = Fr(x, hi), w2 = Fr(x - lo, hi);
  if (w1 == v || w2 == v) return _lv2Compare(r);
  final t = frD(v, decimal: true);
  return aiRec(
      aiCompare(r, '키(cm)의 최솟값이 $lo, 최댓값이 $hi인 자료에서 ${feul(x)} 최소-최대 정규화한 값을', (
        '풀이 1: ($x − $lo) ÷ ($hi − $lo) = ${x - lo} ÷ $span이므로 값은 $t이다.',
        '풀이 2: ${feul(lo)} 0, ${feul(hi)} 1로 보면 ${fen(x)} 전체 구간 $span 중 ${x - lo}만큼 간 자리이므로 값은 $t이다.',
      ), (
        '풀이 1: 최댓값으로 나누어 $x ÷ $hi이므로 값은 ${frD(w1, decimal: true)}이다.',
        '풀이 2: 최솟값을 뺀 뒤 최댓값으로 나누어 ($x − $lo) ÷ $hi이므로 값은 ${frD(w2, decimal: true)}이다.',
      ),
          ans: t,
          better: '풀이 1은 공식을 그대로 넣어 언제나 맞고, 풀이 2는 「구간에서 몇 % 지점인가」로 읽어 암산이 빨라요. 두 풀이가 같은 식이라는 것을 알면 검산에도 좋아요.',
          bad1: '최솟값을 빼지 않았어요. 그러면 최솟값이 0이 되지 않아 0 ~ 1 범위로 맞춰지지 않아요.',
          bad2: '빼는 것은 맞지만 범위(최댓값 − 최솟값)가 아니라 최댓값으로 나눴어요.',
          trigger: '정규화는 「최솟값 → 0, 최댓값 → 1」이 되는지 두 끝을 넣어 확인해요.'),
      'cmpnorm', [lo, hi, x]);
}

ElemAdvancedItem h3AiIntroLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Knn(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final w1 = rnd(r, 1, 4), w2 = rnd(r, 1, 4), b = -rnd(r, 1, 3);
  final z11 = w1 + w2 + b;
  return aiHap(r, '입력 x₁, x₂가 0 또는 1이고 z = ${w1 == 1 ? '' : w1}x₁ + ${w2 == 1 ? '' : w2}x₂ − ${aiGa(-b)} 0 이상이면 1, 아니면 0을 내는 퍼셉트론에 대하여', [
    (
      '입력이 (1, 1)이면 z = ${numText(z11)}이다.',
      '$w1 + $w2 − ${-b} = ${fyo(numText(z11))}',
      '입력이 (1, 1)이면 z = ${numText(z11 + 1)}이다.',
      '편향 −${fen(-b)} 한 번만 더해요. z = ${fyo(numText(z11))}'
    ),
    (
      '입력이 (0, 0)이면 출력은 0이다.',
      'z = −${fga(-b)} 0보다 작아 0이에요',
      '입력이 (0, 0)이면 출력은 1이다.',
      'z = −${fga(-b)} 0보다 작아 출력은 0이에요'
    ),
    (
      '편향을 크게 하면 출력이 1이 되는 입력은 줄지 않는다.',
      'z가 모두 커지니 0 이상인 입력이 늘거나 그대로예요',
      '편향을 크게 하면 출력이 1이 되는 입력은 줄어든다.',
      '편향이 커지면 z가 모두 커져서 1이 되는 입력은 늘거나 그대로예요'
    ),
    (
      '퍼셉트론 하나의 판단 경계는 직선이다.',
      'w₁x₁ + w₂x₂ + b = 0은 직선이에요',
      '퍼셉트론 하나로 XOR를 정확히 나타낼 수 있다.',
      'XOR는 직선 하나로 나눌 수 없어 퍼셉트론 하나로는 안 돼요'
    ),
  ], '퍼셉트론 문장은 네 입력 (0, 0), (0, 1), (1, 0), (1, 1)의 z를 표로 적어 확인해요.');
}

ElemAdvancedItem _lv3And(Random r) {
  final a = rnd(r, 1, 6), c = rnd(r, 1, 6);
  final cnt = min(a, c);
  final p0 = numQ('가중치가 w₁ = $a, w₂ = $c인 퍼셉트론 z = ${a == 1 ? '' : a}x₁ + ${c == 1 ? '' : c}x₂ + b가 AND 게이트가 되도록 하는 정수 b의 개수는? (단, z ≥ 0이면 1, 아니면 0을 출력한다.)', cnt,
      aiDeep('AND가 되려면 (1, 1)만 1이어야 해요. $a + $c + b ≥ 0, $a + b < 0, $c + b < 0, b < 0이라 −${a + c} ≤ b < −${max(a, c)}, 정수 b는 ${fyo('$cnt개')}',
          '네 입력마다 「1이어야 하는지 0이어야 하는지」를 부등식으로 바꾸면 b의 범위가 한 번에 나와요.',
          'b를 하나씩 넣어 보는 풀이도 되지만 가중치가 커지면 길어져요. 부등식으로 범위를 구하면 개수를 바로 세요.',
          '중3 「부등식」과 고1 「연립부등식」의 공통 범위 구하기예요.'));
  return aiRec(aiTrig(p0, '논리 게이트 조건은 네 입력의 부등식으로 바꿔 공통 범위를 구해요.'), 'andb', [a, c]);
}

ElemAdvancedItem _lv3Compare(Random r) {
  final w = [rnd(r, -3, 4), rnd(r, 1, 4), rnd(r, -3, 3)], x = [rnd(r, 1, 5), rnd(r, 0, 4), rnd(r, 1, 5)];
  final b = rnd(r, -6, 6);
  final z = dot(w, x) + b;
  final bad1 = dot(w, x), bad2 = sumI([for (var k = 0; k < 3; k++) w[k].abs() * x[k]]) + b;
  if (bad1 == z || bad2 == z || b == 0) return _lv3Compare(r);
  return aiRec(
      aiCompare(r, '가중치 벡터 ${vecT(w)}, 입력 벡터 ${vecT(x)}, 편향 ${numText(b)}인 퍼셉트론의 가중합 z를', (
        '풀이 1: ${_p(w[0])} × ${x[0]} + ${_p(w[1])} × ${x[1]} + ${_p(w[2])} × ${x[2]} + ${aiEul(_p(b))} 차례로 계산하므로 값은 ${numText(z)}이다.',
        '풀이 2: 두 벡터의 내적 ${numText(dot(w, x))}에 편향 ${aiEul(_p(b))} 더하므로 값은 ${numText(z)}이다.',
      ), (
        '풀이 1: 두 벡터의 내적을 구하므로 값은 ${numText(bad1)}이다.',
        '풀이 2: 가중치의 크기만 보고 ${[for (var k = 0; k < 3; k++) '${w[k].abs()} × ${x[k]}'].join(' + ')} + ${aiEul(_p(b))} 계산하므로 값은 ${numText(bad2)}이다.',
      ),
          ans: numText(z),
          better: '두 풀이는 같은 계산이에요. 풀이 2처럼 「가중합 = 내적 + 편향」으로 보면 입력이 많아져도 한 줄로 쓸 수 있어요.',
          bad1: '편향을 더하지 않았어요.',
          bad2: '음수 가중치의 부호를 버렸어요. 음수 가중치는 그 특징이 클수록 z를 줄이는 역할이에요.',
          trigger: '가중합은 「내적 + 편향」. 부호 있는 가중치는 괄호로 감싸 계산해요.'),
      'cmpz', [...w, ...x, b]);
}

ElemAdvancedItem h3AiIntroLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3And(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  final k = pick<int>(r, const [3, 5, 7]);
  return aiHap(r, 'k-최근접 이웃 분류와 정규화에 대하여', [
    (
      'k = $k처럼 k를 홀수로 정하면 두 범주 분류에서 다수결이 비기지 않는다.',
      '홀수 개를 두 범주로 나누면 한쪽이 반드시 많아요',
      'k = ${k + 1}처럼 k를 짝수로 정해도 두 범주 분류에서 다수결은 비기지 않는다.',
      '짝수면 반반으로 비길 수 있어요'
    ),
    (
      '단위가 크게 다른 두 특징을 정규화하지 않으면 거리는 값의 범위가 큰 특징에 좌우된다.',
      '범위가 큰 특징의 차가 거리의 제곱을 거의 다 차지해요',
      '단위가 다른 두 특징을 정규화하든 안 하든 가장 가까운 이웃은 늘 같다.',
      '범위가 큰 특징이 거리를 좌우해서 이웃이 바뀔 수 있어요'
    ),
    (
      'k를 학습 자료의 개수와 같게 하면 모든 새 자료가 가장 많은 범주로 분류된다.',
      '모든 자료가 이웃이라 다수결 결과가 늘 같아요',
      'k를 크게 할수록 분류는 항상 더 정확해진다.',
      'k가 너무 크면 먼 자료까지 끼어 다수 범주로 쏠려요'
    ),
    (
      '거리의 제곱이 작을수록 거리도 작다.',
      '거리는 0 이상이라 제곱의 크기 순서와 같아요',
      '거리의 제곱이 2배이면 거리도 2배이다.',
      '거리는 √{2}배예요'
    ),
  ], 'k-최근접 이웃 문장은 「k가 아주 작을 때 · 아주 클 때」 두 끝을 떠올려 판단해요.');
}

ElemAdvancedItem _lv4Update(Random r) {
  final w = [rnd(r, -2, 2), rnd(r, -2, 2)], x = [rnd(r, 1, 3), rnd(r, 1, 3)];
  var b = rnd(r, -3, 1);
  final z0 = dot(w, x) + b;
  if (z0 >= 0) b -= z0 + 1;
  final z = dot(w, x) + b; // < 0 → 출력 0, 정답 1
  const eta = 1;
  final w2 = [w[0] + eta * x[0], w[1] + eta * x[1]], b2 = b + eta;
  final z2 = dot(w2, x) + b2;
  final prompt = '퍼셉트론의 가중치가 ${vecT(w)}, 편향이 ${numText(b)}이다. 입력 ${vecT(x)}의 정답이 1인데 출력이 0이라 학습 규칙 w ← w + x, b ← b + 1로 한 번 고쳤을 때, 같은 입력의 새 가중합 z는?';
  final why = aiDeep('처음 z = ${numText(z)} < 0이라 출력 0이에요. 새 가중치 ${vecT(w2)}, 새 편향 ${numText(b2)}이라 z = ${fyo(numText(z2))}',
      '틀린 쪽으로 기울어 있던 가중치를 입력 방향으로 끌어당기면 같은 입력의 z가 |x|² + 1만큼 커져요.',
      '새 z = 처음 z + (x₁² + x₂² + 1) = ${numText(z)} + ${fro(norm2(x) + 1)} 바로 구할 수도 있어요.',
      '내적의 성질 (w + x) · x = w · x + |x|²을 쓴 셈이에요.');
  final p0 = z2 >= 0 ? numQ(prompt, z2, why) : aiIntPick(r, prompt, z2, [z, z2 - 1], why);
  return aiRec(aiTrig(p0, '학습 규칙 한 번의 효과는 「z가 |x|² + 1만큼 바뀐다」로 한 줄에 셀 수 있어요.'), 'upd', [...w, b, ...x]);
}

ElemAdvancedItem _lv4Compare(Random r) {
  final a = [rnd(r, -3, 4), rnd(r, -3, 4), rnd(r, -3, 4)], b = [rnd(r, -3, 4), rnd(r, -3, 4), rnd(r, -3, 4)];
  final d = [for (var k = 0; k < 3; k++) a[k] - b[k]];
  final v = norm2(d);
  final bad1 = sumI(d) * sumI(d), bad2 = norm2(a) - norm2(b);
  if (bad1 == v || bad2 == v || v == 0) return _lv4Compare(r);
  return aiRec(
      aiCompare(r, '두 특징 벡터 ${vecT(a)}, ${vecT(b)} 사이의 거리의 제곱을', (
        '풀이 1: 성분의 차 ${aiEul(vecT(d))} 각각 제곱해 더하므로 값은 $v이다.',
        '풀이 2: |a|² + |b|² − 2a · b = ${norm2(a)} + ${norm2(b)} − ${_p(2 * dot(a, b))}이므로 값은 $v이다.',
      ), (
        '풀이 1: 성분의 차를 모두 더한 ${aiEul(numText(sumI(d)))} 제곱하므로 값은 $bad1이다.',
        '풀이 2: 두 벡터의 크기의 제곱의 차 |a|² − |b|²를 구하므로 값은 ${numText(bad2)}이다.',
      ),
          ans: '$v',
          better: '풀이 1은 차원이 작을 때 가장 빠르고, 풀이 2는 크기와 내적을 이미 알 때(코사인 유사도를 함께 구할 때) 편해요.',
          bad1: '차를 먼저 더한 뒤 제곱했어요. 각 성분의 차를 제곱한 뒤 더해야 해요.',
          bad2: '크기의 차는 거리가 아니에요. 방향이 다르면 크기가 같아도 멀리 떨어져 있어요.',
          trigger: '거리의 제곱 = 차의 제곱의 합 = |a|² + |b|² − 2a · b.'),
      'cmpd2', [...a, ...b]);
}

ElemAdvancedItem h3AiIntroLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Update(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h3AiIntroLadder = ElemAdvancedLadder(
  unitId: 'h3-ai-intro',
  treeId: '고3-AI기초-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '거리 · 정규화 ㄱ·ㄴ·ㄷ · k-최근접 이웃 · 풀이 비교(정규화)',
      summary: '거리 · 정규화 · 원-핫 벡터를 ㄱ·ㄴ·ㄷ으로 판단하고, k-최근접 이웃의 이웃을 고르고, 정규화한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 자료를 수로', 'k-최근접 이웃의 거리', '풀이 1 vs 풀이 2 최소-최대 정규화'],
      seconds: 80,
      gen: h3AiIntroLv2,
      guideSource: h3AiIntroGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '퍼셉트론 ㄱ·ㄴ·ㄷ · AND 게이트의 편향 · 풀이 비교(가중합)',
      summary: '퍼셉트론의 출력과 경계를 판단하고, AND 게이트가 되는 편향의 범위를 구하고, 가중합을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 퍼셉트론', 'AND 게이트가 되는 편향의 개수', '풀이 1 vs 풀이 2 가중합'],
      seconds: 100,
      gen: h3AiIntroLv3,
      guideSource: h3AiIntroGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: 'k-최근접 이웃 · 정규화의 함정 ㄱ·ㄴ·ㄷ · 퍼셉트론 학습 · 풀이 비교(거리의 제곱)',
      summary: 'k와 정규화가 분류에 주는 영향을 판단하고, 학습 규칙 한 번 뒤의 가중합을 구하고, 거리의 제곱을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ k와 정규화', '퍼셉트론 학습 규칙 한 번', '풀이 1 vs 풀이 2 거리의 제곱'],
      seconds: 120,
      gen: h3AiIntroLv4,
      guideSource: h3AiIntroGuideLv4,
    ),
  ],
);
