/// 고3 「분류와 예측」 심화 사다리 Lv 2~4(최상위 Lv 5는 [h3AiPredLadder.steps] 끝에 붙이기만 하면 된다).
///
/// - Lv 2 응용: 최소제곱 추세선 ㄱ·ㄴ·ㄷ, 평균과 기울기로 예측, 「풀이 1 vs 풀이 2」 추세선의 기울기.
/// - Lv 3 심화 Lv1: 조건부확률 · 베이즈 ㄱ·ㄴ·ㄷ, AI 진단기의 양성 예측도, 「풀이 1 vs 풀이 2」 표와 베이즈 정리.
/// - Lv 4 심화 Lv2: 의사결정트리 ㄱ·ㄴ·ㄷ, 정보 이득이 가장 큰 질문, 「풀이 1 vs 풀이 2」 가중 지니 불순도.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

String _d(Fr f) => frD(f, decimal: true);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final c = rnd(r, 2, 9), k = rnd(r, 2, 3);
  return aiHap(r, '자료 (x₁, y₁), …, (xₙ, yₙ)의 최소제곱 추세선 ŷ = ax + b에 대하여', [
    ('모든 yᵢ에 ${feul(c)} 더하면 b만 $c만큼 커진다.', 'ȳ만 커지고 편차는 그대로라 기울기는 같아요', '모든 yᵢ에 ${feul(c)} 더하면 a도 $c만큼 커진다.', '편차 yᵢ − ȳ가 그대로라 기울기는 바뀌지 않아요'),
    ('모든 yᵢ를 $k배 하면 a도 $k배가 된다.', '분자 ∑(x − x̄)(y − ȳ)만 $k배가 돼요', '모든 yᵢ를 $k배 하면 a는 바뀌지 않는다.', '분자가 $k배라 기울기도 $k배예요'),
    ('잔차의 합은 0이다.', '추세선이 평균점을 지나서 양 · 음 잔차가 지워져요', '잔차의 제곱의 합은 0이다.', '모든 점이 한 직선 위에 있을 때만 0이에요'),
    ('a > 0이면 x가 커질 때 예측값 ŷ도 커진다.', '기울기가 양수인 직선이에요', 'a > 0이면 모든 자료에서 x가 큰 쪽의 y가 더 크다.', '경향일 뿐, 개별 자료는 거꾸로일 수 있어요'),
  ], '추세선 문장은 「평균점을 지난다」와 「기울기 = 편차곱의 합 ÷ 편차제곱의 합」 두 사실로 판단해요.');
}

ElemAdvancedItem _lv2Pred(Random r) {
  final mx = rnd(r, 3, 9), my = rnd(r, 30, 70), sxx = pick<int>(r, const [10, 20, 40, 50]), sxy = rnd(r, 5, 40) * pick<int>(r, const [1, -1]);
  final x0 = mx + rnd(r, 1, 4);
  final a = Fr(sxy, sxx);
  final v = fi(my) + a * fi(x0 - mx);
  final p0 = aiFrQ(r, '공부 시간 x와 점수 y의 자료에서 x̄ = $mx, ȳ = $my, ∑(x − x̄)² = $sxx, ∑(x − x̄)(y − ȳ) = ${numText(sxy)}이다. 최소제곱 추세선으로 x = $x0일 때 예측한 점수는?', v,
      [fi(my) + a * fi(x0), fi(my) + fi(sxy) * fi(x0 - mx), a * fi(x0)],
      aiDeep('기울기 a = ${numText(sxy)} ÷ $sxx = ${_d(a)}이라 추세선은 평균점을 지나서 ŷ = ${_d(a)}(x − $mx) + ${fyo(my)}. x = ${feul(x0)} 넣으면 ${fyo(_d(v))}',
          'y절편을 따로 구하지 않고 「평균점을 지나는 직선」 꼴 ŷ = a(x − x̄) + ȳ로 쓰면 계산이 한 줄이에요.',
          'b = ȳ − ax̄를 먼저 구한 뒤 ŷ = ax + b에 넣어도 같지만, 큰 수끼리 빼고 더하다 실수하기 쉬워요.',
          '고1 「점과 기울기로 직선의 방정식 세우기」 y − y₁ = m(x − x₁)과 같아요.'),
      decimal: true);
  return aiRec(aiTrig(p0, '추세선 예측은 ŷ = a(x − x̄) + ȳ. 평균점에서 출발해 기울기만큼 올라가요.'), 'predms', [mx, my, sxx, sxy, x0]);
}

ElemAdvancedItem _lv2Compare(Random r) {
  final ys = [for (var k = 1; k <= 5; k++) rnd(r, 1, 6) + 2 * k];
  final xs = [1, 2, 3, 4, 5];
  final my = Fr(sumI(ys), 5);
  var sxy = fi(0);
  for (var k = 0; k < 5; k++) {
    sxy = sxy + fi(xs[k] - 3) * (fi(ys[k]) - my);
  }
  final a = sxy * Fr(1, 10);
  final w1 = sxy * Fr(1, 5), w2 = Fr(dot(xs, ys), 55);
  if (w1 == a || w2 == a) return _lv2Compare(r);
  return aiRec(
      aiCompare(r, '다섯 점 ${[for (var k = 0; k < 5; k++) '(${numText(xs[k])}, ${numText(ys[k])})'].join(', ')}에 대한 최소제곱 추세선의 기울기를', (
        '풀이 1: x̄ = 3이고 ∑(x − x̄)(y − ȳ) = ${_d(sxy)}, ∑(x − x̄)² = 10이므로 값은 ${_d(a)}이다.',
        '풀이 2: x − x̄가 −2, −1, 0, 1, 2이므로 ∑(x − x̄)y = ${feul(_d(sxy))} 10으로 나누므로 값은 ${_d(a)}이다.',
      ), (
        '풀이 1: ∑(x − x̄)(y − ȳ) = ${feul(_d(sxy))} 자료의 개수 5로 나누므로 값은 ${_d(w1)}이다.',
        '풀이 2: ∑xy = ${aiEul(dot(xs, ys))} ∑x² = 55로 나누므로 값은 ${_d(w2)}이다.',
      ),
          ans: _d(a),
          better: '풀이 2는 ∑(x − x̄) = 0이라 ȳ를 빼지 않아도 된다는 점을 써서 계산이 짧아요. x가 1 ~ 5처럼 고르게 놓이면 풀이 2가 빨라요.',
          bad1: '분모는 자료의 개수가 아니라 ∑(x − x̄)²이에요.',
          bad2: '∑xy ÷ ∑x²은 원점을 지나는 직선 ŷ = wx의 기울기예요. 절편이 있는 추세선은 평균을 빼고 계산해요.',
          trigger: '기울기 = 편차곱의 합 ÷ x 편차제곱의 합. ∑(x − x̄) = 0이라 y 쪽 편차는 생략할 수 있어요.'),
      'cmpslope', ys);
}

ElemAdvancedItem h3AiPredLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Pred(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final p = pick(r, const [Fr.c(1, 10), Fr.c(1, 5), Fr.c(1, 4)]);
  return aiHap(r, '스팸 메일 분류에서 사건 S를 「스팸이다」, W를 「「무료」가 들어 있다」라 할 때', [
    ('P(S | W) = {P(W | S)P(S)/P(W)}이다.', '베이즈 정리예요', 'P(S | W) = P(W | S)이다.', '조건과 결과를 바꾸면 보통 값이 달라요'),
    ('P(W) = P(W | S)P(S) + P(W | 정상)P(정상)이다.', '스팸 · 정상으로 나누어 더한 전확률이에요', 'P(W) = P(W | S) + P(W | 정상)이다.', '각각에 P(S), P(정상)을 곱해 더해야 해요'),
    ('P(S) = ${_d(p)}이고 P(W | S) = P(W | 정상)이면 P(S | W) = ${fida(_d(p))}.', 'W가 S와 독립이라 W를 봐도 확률이 그대로예요', 'P(S) = ${_d(p)}이고 P(W | S) = P(W | 정상)이면 P(S | W) = 0.5이다.', '두 조건부확률이 같으면 W는 정보가 없어 P(S | W) = P(S)예요'),
    ('나이브 베이즈는 S가 주어졌을 때 단어들이 서로 독립이라고 가정한다.', '그래서 단어 확률을 곱해요', '나이브 베이즈는 단어들의 순서를 고려해 확률을 계산한다.', '단어의 등장만 보고 순서는 보지 않아요'),
  ], '조건부확률 문장은 「무엇으로 범위를 좁혔나」를 먼저 읽어요. | 뒤가 좁힌 범위예요.');
}

ElemAdvancedItem _lv3Diag(Random r) {
  final n = 10000;
  final p = pick(r, const [Fr.c(1, 100), Fr.c(1, 50), Fr.c(1, 20)]), sens = pick(r, const [Fr.c(9, 10), Fr.c(19, 20)]), fp = pick(r, const [Fr.c(1, 20), Fr.c(1, 50), Fr.c(1, 100)]);
  final tp = fi(n) * p * sens, fpos = fi(n) * (fi(1) - p) * fp;
  final v = tp / (tp + fpos);
  final p0 = aiFrQ(r, '어떤 질병의 유병률이 ${_d(p)}이다. AI 진단기는 환자를 ${_d(sens)}의 확률로 양성이라 판정하고, 환자가 아닌 사람을 ${_d(fp)}의 확률로 양성이라 잘못 판정한다. 양성 판정을 받은 사람이 실제 환자일 확률은?', v,
      [sens, fi(1) - fp, p * sens],
      aiDeep('$n명으로 생각하면 환자이면서 양성 ${tp.n}명, 환자가 아니면서 양성 ${fpos.n}명이에요. 양성 ${tp.n + fpos.n}명 중 환자는 ${tp.n}명이라 ${fyo(v.text)}',
          '확률을 「사람 수」로 바꾸면 조건(양성)으로 범위를 좁히는 모습이 눈에 보여요.',
          '베이즈 정리 {P(양성 | 환자)P(환자)/P(양성)}에 바로 넣어도 같지만, 소수끼리 곱하다 자리 실수를 하기 쉬워요.',
          '고3 「조건부확률」의 표 그리기와 같은 방법이에요.'));
  return aiRec(aiTrig(p0, '유병률이 작으면 정확한 진단기도 양성 예측도가 낮을 수 있어요. 사람 수로 바꿔 세요.'), 'diag', [n, p.n, p.d, sens.n, sens.d, fp.n, fp.d]);
}

ElemAdvancedItem _lv3Compare(Random r) {
  final sw = rnd(r, 6, 30), sn = rnd(r, 2, 20), nw = rnd(r, 2, 20), nn = rnd(r, 20, 60);
  final tot = sw + sn + nw + nn;
  final v = Fr(sw, sw + nw);
  final w1 = Fr(sw, sw + sn), w2 = Fr(sw, tot);
  if (w1 == v || w2 == v) return _lv3Compare(r);
  return aiRec(
      aiCompare(r, '메일 $tot개 중 스팸이면서 「무료」가 든 메일이 $sw개, 스팸이면서 「무료」가 없는 메일이 $sn개, 정상이면서 「무료」가 든 메일이 $nw개, 나머지는 정상이면서 「무료」가 없을 때 P(스팸 | 「무료」)를', (
        '풀이 1: 「무료」가 든 메일 ${sw + nw}개 중 스팸이 $sw개이므로 값은 ${v.text}이다.',
        '풀이 2: P(스팸 ∩ 「무료」) = ${aiEul(Fr(sw, tot).text)} P(「무료」) = ${fro(Fr(sw + nw, tot).text)} 나누므로 값은 ${v.text}이다.',
      ), (
        '풀이 1: 스팸 ${sw + sn}개 중 「무료」가 든 메일이 $sw개이므로 값은 ${w1.text}이다.',
        '풀이 2: 전체 $tot개 중 스팸이면서 「무료」가 든 메일이 $sw개이므로 값은 ${w2.text}이다.',
      ),
          ans: v.text,
          better: '표가 있으면 풀이 1처럼 조건(「무료」) 쪽 칸만 보면 돼서 빨라요. 풀이 2는 확률만 주어진 문제에서도 그대로 쓸 수 있는 정의예요.',
          bad1: 'P(「무료」 | 스팸)을 구했어요. 조건과 결과가 뒤바뀌었어요.',
          bad2: 'P(스팸 ∩ 「무료」)를 구했어요. 조건부확률은 조건으로 범위를 좁혀야 해요.',
          trigger: 'P(A | B)는 「B인 것들 중에서 A의 비율」. 분모는 늘 B의 개수예요.'),
      'cmpcond', [sw, sn, nw, nn]);
}

ElemAdvancedItem h3AiPredLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Diag(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  final a = rnd(r, 2, 6);
  return aiHap(r, '두 범주의 자료가 있는 의사결정트리의 마디에 대하여', [
    ('두 범주가 각각 $a개씩이면 지니 불순도는 {1/2}이다.', '1 − {1/4} − {1/4} = {1/2}이에요', '두 범주가 각각 $a개씩이면 지니 불순도는 1이다.', '두 범주 지니 불순도의 최댓값은 {1/2}이에요'),
    ('한 범주만 있는 마디의 지니 불순도는 0이다.', '1 − 1² = 0이에요', '한 범주만 있는 마디의 지니 불순도는 1이다.', '섞임이 없으면 0이에요'),
    ('정보 이득이 0인 질문은 나눈 뒤 가중 불순도가 나누기 전과 같다.', '이득 = 전 − 후예요', '정보 이득이 큰 질문일수록 나눈 뒤 가중 불순도도 크다.', '이득이 클수록 나눈 뒤 불순도는 작아요'),
    ('두 마디의 범주 비율이 부모 마디와 같게 나누면 정보 이득은 0이다.', '각 마디의 불순도가 부모와 같아요', '자료를 절반씩 나누기만 하면 정보 이득은 항상 양수이다.', '비율이 그대로면 이득은 0이에요'),
  ], '불순도 문장은 「반반이면 최대 {1/2}, 한 범주면 0」 두 끝값으로 판단해요.');
}

ElemAdvancedItem _lv4Best(Random r) {
  final a = rnd(r, 4, 8), b = rnd(r, 4, 8);
  final splits = <(List<int>, List<int>)>[];
  final gains = <Fr>{};
  var guard = 0;
  while (splits.length < 3 && guard++ < 400) {
    final la = rnd(r, 0, a), lb = rnd(r, 0, b);
    if (la + lb == 0 || la + lb == a + b) continue;
    final s = ([la, lb], [a - la, b - lb]);
    final g = gini([a, b]) - giniSplit([s.$1, s.$2]);
    if (gains.contains(g)) continue;
    gains.add(g);
    splits.add(s);
  }
  if (splits.length < 3) return _lv4Best(r);
  final gs = [for (final s in splits) gini([a, b]) - giniSplit([s.$1, s.$2])];
  var best = gs.first;
  for (final g in gs) {
    if (g.n * best.d > best.n * g.d) best = g;
  }
  const names = ['질문 A', '질문 B', '질문 C'];
  final p0 = aiFrQ(r, '범주 X $a개, Y $b개의 자료를 나누는 세 질문의 결과가 (X, Y) 개수로 ${[for (var k = 0; k < 3; k++) '${names[k]}: (${splits[k].$1.join(', ')}) | (${splits[k].$2.join(', ')})'].join(', ')}이다. 세 질문 중 정보 이득(지니 불순도 기준)의 최댓값은?',
      best, [for (final g in gs) if (g != best) g, gini([a, b])],
      aiDeep('나누기 전 지니 불순도는 ${gini([a, b]).text}이라 세 질문의 정보 이득은 ${fyo([for (var k = 0; k < 3; k++) '${names[k]} ${gs[k].text}'].join(', '))}. 최댓값은 ${fyo(best.text)}',
          '나누기 전 불순도는 모든 질문에서 같아서, 정보 이득이 가장 큰 질문은 나눈 뒤 가중 불순도가 가장 작은 질문이에요.',
          '가중 불순도만 견줘 질문을 고른 뒤 그 질문만 이득을 계산하면 계산이 줄어요.',
          '가중 평균은 중3 「대푯값」의 가중평균과 같은 계산이에요.'));
  return aiRec(aiTrig(p0, '정보 이득 최대 ⇔ 나눈 뒤 가중 불순도 최소.'), 'bestgain', [a, b, for (final s in splits) ...[...s.$1, ...s.$2]]);
}

ElemAdvancedItem _lv4Compare(Random r) {
  final a = rnd(r, 3, 8), b = rnd(r, 3, 8);
  final la = rnd(r, 1, a), lb = rnd(r, 0, b - 1);
  final L = [la, lb], R = [a - la, b - lb];
  final v = giniSplit([L, R]);
  final w1 = (gini(L) + gini(R)) * Fr(1, 2), w2 = gini([a, b]);
  if (w1 == v || w2 == v) return _lv4Compare(r);
  final nl = la + lb, nr = a + b - nl;
  return aiRec(
      aiCompare(r, '범주 X $a개, Y $b개의 자료를 (X, Y)가 (${L.join(', ')}), (${R.join(', ')})인 두 마디로 나누었을 때, 나눈 뒤의 가중 지니 불순도를', (
        '풀이 1: 두 마디의 불순도 ${gini(L).text}, ${gini(R).text}에 자료 수 비율 ${Fr(nl, a + b).text}, ${aiEul(Fr(nr, a + b).text)} 곱해 더하므로 값은 ${v.text}이다.',
        '풀이 2: 마디마다 (자료 수) × (불순도)를 구해 더한 뒤 전체 자료 수 ${fro(a + b)} 나누므로 값은 ${v.text}이다.',
      ), (
        '풀이 1: 두 마디의 불순도 ${gini(L).text}, ${aiEul(gini(R).text)} 그냥 평균하므로 값은 ${w1.text}이다.',
        '풀이 2: 나누기 전 마디의 불순도를 구하므로 값은 ${w2.text}이다.',
      ),
          ans: v.text,
          better: '풀이 2는 분수를 한 번만 나눠서 계산 실수가 적고, 풀이 1은 비율의 뜻이 잘 보여요.',
          bad1: '자료 수가 다른 두 마디를 같은 무게로 평균했어요.',
          bad2: '나누기 전의 불순도를 구했어요. 묻는 것은 나눈 뒤의 가중 불순도예요.',
          trigger: '가중 불순도 = ∑ (마디 자료 수 ÷ 전체 자료 수) × 마디 불순도.'),
      'cmpwgini', [a, b, ...L, ...R]);
}

ElemAdvancedItem h3AiPredLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Best(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h3AiPredLadder = ElemAdvancedLadder(
  unitId: 'h3-ai-pred',
  treeId: '고3-AI예측-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '추세선 ㄱ·ㄴ·ㄷ · 평균과 기울기로 예측 · 풀이 비교(기울기)',
      summary: '최소제곱 추세선의 성질을 ㄱ·ㄴ·ㄷ으로 판단하고, 요약 통계로 예측값을 구하고, 기울기를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 최소제곱 추세선', '평균과 기울기로 예측', '풀이 1 vs 풀이 2 추세선의 기울기'],
      seconds: 80,
      gen: h3AiPredLv2,
      guideSource: h3AiPredGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '조건부확률 · 베이즈 ㄱ·ㄴ·ㄷ · AI 진단기 · 풀이 비교(조건부확률)',
      summary: '베이즈 정리와 전확률을 판단하고, 진단기의 양성 예측도를 구하고, 조건부확률을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 조건부확률 · 베이즈', 'AI 진단기의 양성 예측도', '풀이 1 vs 풀이 2 표와 정의'],
      seconds: 100,
      gen: h3AiPredLv3,
      guideSource: h3AiPredGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '의사결정트리 ㄱ·ㄴ·ㄷ · 가장 좋은 질문 · 풀이 비교(가중 불순도)',
      summary: '지니 불순도와 정보 이득을 판단하고, 정보 이득이 가장 큰 질문을 고르고, 가중 불순도를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 의사결정트리', '정보 이득이 가장 큰 질문', '풀이 1 vs 풀이 2 가중 지니 불순도'],
      seconds: 120,
      gen: h3AiPredLv4,
      guideSource: h3AiPredGuideLv4,
    ),
  ],
);
