/// 고3 「자료의 표현」 심화 사다리 Lv 2~4(최상위 Lv 5는 [h3AiDataLadder.steps] 끝에 붙이기만 하면 된다).
///
/// - Lv 2 응용: 텍스트 빈도 벡터 ㄱ·ㄴ·ㄷ, 두 문장의 빈도 벡터 내적, 「풀이 1 vs 풀이 2」 코사인 유사도.
/// - Lv 3 심화 Lv1: 픽셀 행렬 ㄱ·ㄴ·ㄷ, 2 × 2 필터(합성곱) 한 칸, 「풀이 1 vs 풀이 2」 평균 풀링.
/// - Lv 4 심화 Lv2: 내적 · 코사인 유사도 ㄱ·ㄴ·ㄷ, 수직이 되는 성분, 「풀이 1 vs 풀이 2」 정수 크기 벡터의 cos.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

const List<List<int>> _pyth = [
  [3, 4], [4, 3], [5, 12], [12, 5], [6, 8], [8, 6], [8, 15], [15, 8], [0, 5], [5, 0], [7, 24], [24, 7],
];

const List<String> _words = ['인공지능', '수학', '데이터', '학습', '모델'];

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final n = rnd(r, 4, 7), k = rnd(r, 2, 4);
  return aiHap(r, '단어 목록의 순서대로 등장 횟수를 적은 빈도 벡터에 대하여 (코사인 유사도를 구하는 벡터는 모두 영벡터가 아니라고 하자)', [
    (
      '단어 목록에 단어가 $n개이면 모든 문장의 빈도 벡터는 $n차원이다.',
      '목록의 단어마다 한 성분씩이에요',
      '단어 목록에 단어가 $n개이면 문장이 길수록 빈도 벡터의 차원이 커진다.',
      '차원은 목록의 단어 수 ${fyo(n)}. 문장 길이는 성분의 값에만 영향을 줘요'
    ),
    (
      '빈도 벡터는 단어의 순서가 바뀐 두 문장을 구별하지 못한다.',
      '등장 횟수만 세니 「개가 사람을 문다」와 「사람이 개를 문다」의 벡터가 같아요',
      '빈도 벡터는 단어의 순서가 다른 두 문장을 항상 구별한다.',
      '횟수만 세서 순서 정보가 사라져요'
    ),
    (
      '문장을 $k번 되풀이해 이어 붙이면 빈도 벡터는 $k배가 되지만 코사인 유사도는 그대로이다.',
      '방향이 같아 cos는 바뀌지 않아요',
      '문장을 $k번 되풀이해 이어 붙이면 다른 문장과의 코사인 유사도도 $k배가 된다.',
      '벡터의 크기만 $k배라 cos는 그대로예요'
    ),
    (
      '공통 단어가 하나도 없는 두 문장의 빈도 벡터의 내적은 0이다.',
      '같은 자리에서 둘 다 0이 아닌 성분이 없어요',
      '공통 단어가 하나도 없는 두 문장의 코사인 유사도는 −1이다.',
      '빈도는 0 이상이라 내적이 0, cos는 0이에요'
    ),
  ], '빈도 벡터 문장은 「순서는 버리고 개수만 남긴다」를 떠올려 판단해요.');
}

ElemAdvancedItem _lv2Dot(Random r) {
  final a = [for (var k = 0; k < 5; k++) rnd(r, 0, 3)], b = [for (var k = 0; k < 5; k++) rnd(r, 0, 3)];
  if (dot(a, b) == 0) return _lv2Dot(r);
  final v = dot(a, b);
  final ta = [for (var k = 0; k < 5; k++) '${_words[k]} ${a[k]}회'].join(', '), tb = [for (var k = 0; k < 5; k++) '${_words[k]} ${b[k]}회'].join(', ');
  final p0 = numQ('단어 목록 (${_words.join(', ')})로 두 글의 빈도 벡터를 만든다. 글 A는 $ta, 글 B는 $tb이다. 두 빈도 벡터의 내적은?', v,
      aiDeep('A = ${vecT(a)}, B = ${vecT(b)}이고 같은 자리끼리 곱해 더하면 ${fyo(v)}',
          '내적은 「두 글에 함께 나온 단어가 얼마나 많은가」를 재요. 한쪽이라도 0인 단어는 더해지지 않아요.',
          '공통 단어만 골라 곱해 더해도 같은 값이에요. 성분이 많을 때는 0인 자리를 먼저 지우면 빨라요.',
          '고3 「평면벡터의 내적」의 성분 계산을 5차원으로 늘린 것이에요.'));
  return aiRec(aiTrig(p0, '빈도 벡터의 내적은 두 글에 모두 나온 단어만 곱해 더해요.'), 'dot', [...a, ...b]);
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = pick(r, _pyth), b = pick(r, _pyth);
  final na = radParts(norm2(a)).$1, nb = radParts(norm2(b)).$1;
  final d = dot(a, b);
  final v = Fr(d, na * nb);
  final w1 = fi(d), w2 = Fr(d, na + nb);
  if (d == 0 || w1 == v || w2 == v) return _lv2Compare(r);
  return aiRec(
      aiCompare(r, '두 벡터 ${vecT(a)}, ${vecT(b)}의 코사인 유사도를', (
        '풀이 1: 내적 ${feul(numText(d))} 두 크기의 곱 ${fro('$na × $nb')} 나누므로 값은 ${v.text}이다.',
        '풀이 2: 두 벡터를 각각 크기로 나눈 단위벡터 (${Fr(a[0], na).text}, ${Fr(a[1], na).text}), (${Fr(b[0], nb).text}, ${Fr(b[1], nb).text})의 내적을 구하므로 값은 ${v.text}이다.',
      ), (
        '풀이 1: 내적이 곧 코사인 유사도이므로 값은 ${numText(d)}이다.',
        '풀이 2: 내적 ${feul(numText(d))} 두 크기의 합 $na + $nb로 나누므로 값은 ${w2.text}이다.',
      ),
          ans: v.text,
          better: '풀이 1이 기본이고, 풀이 2는 단위벡터로 바꿔 두면 여러 벡터와 견줄 때 크기 계산을 한 번만 해도 돼서 좋아요.',
          bad1: '크기로 나누지 않았어요. 내적은 크기에 따라 커져서 −1 ~ 1 범위가 아니에요.',
          bad2: '크기의 곱이 아니라 합으로 나눴어요.',
          trigger: '코사인 유사도 = 내적 ÷ (크기 × 크기), 즉 단위벡터끼리의 내적이에요.'),
      'cmpcos', [...a, ...b]);
}

ElemAdvancedItem h3AiDataLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Dot(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final m = rnd(r, 3, 8);
  var n = rnd(r, 3, 8);
  while (n == m) { n = rnd(r, 3, 8); }
  final v = rnd(r, 1, 254);
  return aiHap(r, '0(검정) ~ 255(흰색)의 밝기로 나타낸 흑백 이미지의 픽셀 행렬에 대하여', [
    (
      '가로 $n픽셀, 세로 $m픽셀인 이미지는 $m × $n 행렬이다.',
      '행은 세로 줄 수, 열은 가로 칸 수예요',
      '가로 $n픽셀, 세로 $m픽셀인 이미지는 $n × $m 행렬이다.',
      '행렬은 「행 × 열」 순서라 세로 $m행 × 가로 ${fyo('$n열')}'
    ),
    (
      '밝기가 $v인 픽셀을 반전하면 ${fga(255 - v)} 된다.',
      '반전은 255에서 빼서 255 − $v = ${fyo(255 - v)}',
      '밝기가 $v인 픽셀을 반전하면 ${fga(256 - v)} 된다.',
      '반전은 255 − 밝기라 ${fyo(255 - v)}'
    ),
    (
      '모든 픽셀에 같은 양수를 더하고 255를 넘는 값은 255로 제한하면 어느 픽셀도 어두워지지 않는다.',
      '밝기 값은 감소하지 않아요. 이미 255인 픽셀은 그대로예요',
      '모든 픽셀에 같은 수를 곱하면 이미지의 행렬 크기가 커진다.',
      '값만 바뀌고 행 · 열 수는 그대로예요'
    ),
    (
      '겹치지 않게 2 × 2 최대 풀링(보폭 2, 패딩 없음)을 적용하면 4 × 4 행렬을 2 × 2 행렬로 줄인다.',
      '겹치지 않는 2 × 2 영역마다 한 값을 남겨요',
      '겹치지 않게 2 × 2 최대 풀링(보폭 2, 패딩 없음)을 적용하면 4 × 4 행렬을 3 × 3 행렬로 줄인다.',
      '영역이 겹치지 않아 가로 · 세로가 반씩 줄어 2 × 2예요'
    ),
  ], '픽셀 문장은 「행 = 세로, 열 = 가로」, 「반전 = 255 − 값」 두 약속부터 확인해요.');
}

ElemAdvancedItem _lv3Conv(Random r) {
  final m = [for (var i = 0; i < 3; i++) [for (var j = 0; j < 3; j++) rnd(r, 0, 9)]];
  final k = [[rnd(r, -1, 1), rnd(r, -1, 1)], [rnd(r, -1, 1), rnd(r, -1, 1)]];
  if (k.every((row) => row.every((x) => x == 0))) return _lv3Conv(r);
  final i0 = rnd(r, 0, 1), j0 = rnd(r, 0, 1);
  final v = k[0][0] * m[i0][j0] + k[0][1] * m[i0][j0 + 1] + k[1][0] * m[i0 + 1][j0] + k[1][1] * m[i0 + 1][j0 + 1];
  String mt(List<List<int>> x) => x.map((row) => '(${row.map(numText).join(', ')})').join(', ');
  final prompt = '3 × 3 픽셀 행렬의 각 행이 차례로 ${mt(m)}이고, 2 × 2 필터의 각 행이 차례로 ${fwas(mt(k))}. 필터를 ${i0 + 1}행 ${j0 + 1}열이 왼쪽 위가 되도록 겹쳐 같은 자리끼리 곱해 더한 값은?';
  final why = aiDeep('겹친 네 칸은 ${m[i0][j0]}, ${m[i0][j0 + 1]}, ${m[i0 + 1][j0]}, ${m[i0 + 1][j0 + 1]}이라 필터 값과 곱해 더하면 ${fyo(numText(v))}',
      '필터는 「이 모양이 여기 있나?」를 재는 작은 벡터예요. 겹친 픽셀과의 내적이 클수록 그 모양과 닮았어요.',
      '행렬 전체를 계산할 필요 없이 겹친 네 칸만 보면 돼요. 필터에 0인 칸이 있으면 그 칸은 건너뛰어요.',
      '내적(같은 자리끼리 곱해 더하기)을 2 × 2 행렬에 쓴 것이에요.');
  final p0 = v >= 0 ? numQ(prompt, v, why) : aiIntPick(r, prompt, v, [-v], why);
  return aiRec(aiTrig(p0, '합성곱 한 칸 = 겹친 부분과 필터의 내적.'), 'conv', [for (final row in m) ...row, for (final row in k) ...row, i0, j0]);
}

ElemAdvancedItem _lv3Compare(Random r) {
  final q = [rnd(r, 0, 20) * 10, rnd(r, 0, 20) * 10, rnd(r, 0, 20) * 10, rnd(r, 0, 20) * 10];
  final v = Fr(sumI(q), 4);
  final mx = q.reduce(max);
  final w2 = Fr(sumI(q), 2);
  if (fi(mx) == v || w2 == v) return _lv3Compare(r);
  final t = frD(v, decimal: true);
  return aiRec(
      aiCompare(r, '2 × 2 영역의 픽셀 값이 ${q.join(', ')}일 때, 이 영역의 평균 풀링 값을', (
        '풀이 1: 네 값의 합 ${feul(sumI(q))} 4로 나누므로 값은 $t이다.',
        '풀이 2: 윗줄 평균 ${aiWa(frD(Fr(q[0] + q[1], 2), decimal: true))} 아랫줄 평균 ${aiEul(frD(Fr(q[2] + q[3], 2), decimal: true))} 다시 평균하므로 값은 $t이다.',
      ), (
        '풀이 1: 가장 큰 값을 고르므로 값은 $mx이다.',
        '풀이 2: 네 값의 합을 2로 나누므로 값은 ${frD(w2, decimal: true)}이다.',
      ),
          ans: t,
          better: '두 풀이 모두 맞아요. 개수가 같은 묶음의 평균을 다시 평균하면 전체 평균이 된다는 점을 쓰면 풀이 2처럼 나눠 계산할 수 있어요.',
          bad1: '최대 풀링과 헷갈렸어요. 평균 풀링은 네 값의 평균이에요.',
          bad2: '값이 4개인데 2로 나눴어요.',
          trigger: '풀링 이름이 곧 계산이에요. 평균 풀링은 평균, 최대 풀링은 최댓값.'),
      'cmppool', q);
}

ElemAdvancedItem h3AiDataLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Conv(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  final a = pick(r, _pyth);
  final s = rnd(r, 2, 4);
  return aiHap(r, '영벡터가 아닌 두 벡터의 코사인 유사도에 대하여', [
    (
      '벡터 ${aiWa(vecT(a))} ${vecT([s * a[0], s * a[1]])}의 코사인 유사도는 1이다.',
      '방향이 같아요',
      '벡터 ${aiWa(vecT(a))} ${vecT([s * a[0], s * a[1]])}의 코사인 유사도는 ${fida(s)}.',
      '크기만 $s배라 cos는 1이에요'
    ),
    (
      '두 벡터의 내적이 0이면 코사인 유사도도 0이다.',
      'cos = 내적 ÷ (크기의 곱)이에요',
      '두 벡터의 내적이 0이면 두 벡터 중 하나는 영벡터이다.',
      '수직인 두 벡터도 내적이 0이에요'
    ),
    (
      '코사인 유사도는 −1 이상 1 이하이다.',
      'cos θ의 범위예요',
      '코사인 유사도는 두 벡터가 길수록 커진다.',
      '크기로 나누니 길이와 상관없이 방향만 봐요'
    ),
    (
      '벡터 ${aiWa(vecT(a))} ${vecT([-a[0], -a[1]])}의 코사인 유사도는 −1이다.',
      '정반대 방향이에요',
      '벡터 ${aiWa(vecT(a))} ${vecT([-a[0], -a[1]])}의 코사인 유사도는 0이다.',
      '정반대 방향이라 −1이에요'
    ),
  ], '코사인 유사도는 「방향만 본다」. 크기를 바꾼 문장은 늘 그대로인지 확인해요.');
}

ElemAdvancedItem _lv4Perp(Random r) {
  final a = [rnd(r, 1, 6), rnd(r, -4, 4), rnd(r, 1, 5)];
  final b0 = rnd(r, -4, 4), b1 = rnd(r, -4, 4);
  if (b0 == 0 && b1 == 0) return _lv4Perp(r);
  // a · (b0, b1, k) = 0 → k = −(a0 b0 + a1 b1)/a2
  final k = Fr(-(a[0] * b0 + a[1] * b1), a[2]);
  final p0 = aiFrQ(r, '두 특징 벡터 ${vecT(a)}, (${numText(b0)}, ${numText(b1)}, k)의 코사인 유사도가 0일 때, k의 값은?', k, [Fr(a[0] * b0 + a[1] * b1, a[2]), Fr(-(a[0] * b0 + a[1] * b1), 1)],
      aiDeep('코사인 유사도가 0이면 내적이 0이에요. ${par(a[0])} × ${par(b0)} + ${par(a[1])} × ${par(b1)} + ${a[2]}k = 0에서 k = ${fyo(k.text)}',
          'cos = 내적 ÷ (크기의 곱)이고 분모는 0이 아니니 분자(내적)가 0이어야 해요. 크기는 계산할 필요가 없어요.',
          '크기까지 구해 cos 식을 세우면 근호가 생겨 복잡해요. 「cos = 0 ⇔ 내적 = 0」으로 바로 가는 편이 훨씬 짧아요.',
          '고3 「평면벡터」의 수직 조건 a · b = 0을 3차원으로 늘린 것이에요.'));
  return aiRec(aiTrig(p0, '코사인 유사도 0 ⇔ 내적 0 ⇔ 수직.'), 'perpk', [...a, b0, b1]);
}

ElemAdvancedItem _lv4Compare(Random r) {
  final a = pick(r, _pyth), b = pick(r, _pyth);
  final na = radParts(norm2(a)).$1, nb = radParts(norm2(b)).$1;
  final d = dot(a, b);
  final v = Fr(d, na * nb);
  final w1 = Fr(d, norm2(a) * norm2(b)), w2 = Fr(a[0] * b[0], na * nb);
  if (d == 0 || w1 == v || w2 == v || a == b) return _lv4Compare(r);
  return aiRec(
      aiCompare(r, '두 문서의 특징 벡터 ${vecT(a)}, ${vecT(b)}의 코사인 유사도를', (
        '풀이 1: 내적 ${feul(numText(d))} 크기의 곱 ${fro(na * nb)} 나누므로 값은 ${v.text}이다.',
        '풀이 2: |a − b|² = |a|² + |b|² − 2a · b에서 a · b = ${numText(d)}이고, 이를 크기의 곱 ${fro(na * nb)} 나누므로 값은 ${v.text}이다.',
      ), (
        '풀이 1: 내적 ${feul(numText(d))} 크기의 제곱의 곱 ${fro(norm2(a) * norm2(b))} 나누므로 값은 ${w1.text}이다.',
        '풀이 2: 첫째 성분의 곱 ${feul(numText(a[0] * b[0]))} 크기의 곱 ${fro(na * nb)} 나누므로 값은 ${w2.text}이다.',
      ),
          ans: v.text,
          better: '풀이 1이 가장 짧아요. 풀이 2는 두 벡터 사이 거리를 이미 알 때 내적을 거꾸로 구하는 방법이라, 거리 문제와 이어질 때 쓸모 있어요.',
          bad1: '크기 대신 크기의 제곱으로 나눴어요.',
          bad2: '내적은 모든 성분의 곱을 더해야 하는데 첫째 성분만 곱했어요.',
          trigger: 'cos를 구할 때는 「내적 · 크기 · 크기」 세 수를 먼저 적어 두고 나눠요.'),
      'cmpcos', [...a, ...b]);
}

ElemAdvancedItem h3AiDataLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Perp(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h3AiDataLadder = ElemAdvancedLadder(
  unitId: 'h3-ai-data',
  treeId: '고3-AI자료-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '빈도 벡터 ㄱ·ㄴ·ㄷ · 두 글의 내적 · 풀이 비교(코사인 유사도)',
      summary: '빈도 벡터의 성질을 ㄱ·ㄴ·ㄷ으로 판단하고, 두 글의 빈도 벡터 내적을 구하고, 코사인 유사도를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 빈도 벡터', '두 글의 빈도 벡터 내적', '풀이 1 vs 풀이 2 코사인 유사도'],
      seconds: 80,
      gen: h3AiDataLv2,
      guideSource: h3AiDataGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '픽셀 행렬 ㄱ·ㄴ·ㄷ · 필터 한 칸 · 풀이 비교(평균 풀링)',
      summary: '픽셀 행렬의 크기 · 반전 · 풀링을 판단하고, 2 × 2 필터를 겹친 한 칸의 값을 구하고, 평균 풀링을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 픽셀 행렬', '2 × 2 필터(합성곱) 한 칸', '풀이 1 vs 풀이 2 평균 풀링'],
      seconds: 100,
      gen: h3AiDataLv3,
      guideSource: h3AiDataGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '코사인 유사도 ㄱ·ㄴ·ㄷ · 수직이 되는 성분 · 풀이 비교(문서 유사도)',
      summary: '코사인 유사도의 성질을 판단하고, 유사도가 0이 되는 성분을 구하고, 두 문서 벡터의 유사도를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 코사인 유사도', '코사인 유사도가 0이 되는 성분', '풀이 1 vs 풀이 2 문서 유사도'],
      seconds: 120,
      gen: h3AiDataLv4,
      guideSource: h3AiDataGuideLv4,
    ),
  ],
);
