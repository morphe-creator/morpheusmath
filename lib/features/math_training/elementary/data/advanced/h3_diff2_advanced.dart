/// 고3 「여러 가지 미분법」 심화 사다리 Lv 2~4(최상위 Lv 5는 [h3Diff2Ladder.steps] 끝에 붙이기만 하면 된다).
///
/// - Lv 2 응용: 지수 · 삼각 · 역함수의 미분 ㄱ·ㄴ·ㄷ, 극한값으로 미정계수 정하기, 「풀이 1 vs 풀이 2」 {sin ax/x}의 극한.
/// - Lv 3 심화 Lv1: (x + a)eˣ의 그래프 ㄱ·ㄴ·ㄷ, 역함수와 합성함수의 미분, 「풀이 1 vs 풀이 2」 곡선 밖의 점에서 그은 접선.
/// - Lv 4 심화 Lv2: y = {ln x/x}의 그래프 ㄱ·ㄴ·ㄷ, 평면 위를 도는 점의 속력, 「풀이 1 vs 풀이 2」 a sin x + b cos x의 최댓값.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_calc_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_diff2_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_calc_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final want = calcTarget(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final a = rnd(r, 2, 6), b = pick(r, const [2, 3, 5, 7]), c = rnd(r, 2, 5);
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        return t
            ? (text: 'lim_{x→0} {e^{${a}x} − 1/x} = $a이다.', truth: true, why: '{e^{${a}x} − 1/${a}x} × $a → 1 × $a = ${fyo(a)}')
            : (text: 'lim_{x→0} {e^{${a}x} − 1/x} = 1이다.', truth: false, why: '지수와 분모가 같아야 1이에요. 분모를 ${a}x로 맞추면 ${fga(a)} 곱해져 값은 ${fyo(a)}');
      case 1:
        return t
            ? (text: '함수 f(x) = $bˣ에 대하여 f′(0) = ln $b이다.', truth: true, why: 'f′(x) = $bˣln ${figo(b)} $b⁰ = 1이에요')
            : (text: '함수 f(x) = $bˣ에 대하여 f′(0) = 1이다.', truth: false, why: '밑이 e가 아니면 ln ${fga(b)} 곱해져요. f′(0) = ln $b ≠ 1이에요');
      case 2:
        return t
            ? (text: '함수 f(x) = sin ${c}x에 대하여 f′(0) = $c이다.', truth: true, why: 'f′(x) = ${c}cos ${c}x라서 f′(0) = ${fyo(c)}')
            : (text: '함수 f(x) = sin ${c}x에 대하여 f′(0) = 1이다.', truth: false, why: '안쪽 ${c}x의 도함수 ${feul(c)} 곱해야 해요. f′(0) = ${fyo(c)}');
      default:
        return t
            ? (text: '함수 f(x) = x³ + ${a}x의 역함수 g(x)에 대하여 g′(0) = {1/$a}이다.', truth: true, why: 'g(0) = 0이고 g′(0) = {1/f′(0)} = {1/$a}이에요')
            : (text: '함수 f(x) = x³ + ${a}x의 역함수 g(x)에 대하여 g′(0) = $a이다.', truth: false, why: '역함수의 미분계수는 역수예요. g′(0) = {1/f′(0)} = {1/$a}이에요');
    }
  }

  return calcHap('지수함수 · 로그함수 · 삼각함수의 극한과 미분에 대하여', [for (var j = 0; j < 3; j++) make(kinds[j], want[j])],
      '미분 공식은 「밑이 e인가 · 안쪽이 x 하나인가 · 역함수인가」를 먼저 확인하고 써요.');
}

ElemAdvancedItem _lv2Coef(Random r) {
  final a = nz(r, -6, 6);
  final p0 = signedQ(r, '두 상수 a, b에 대하여 lim_{x→0} {e^{ax} − b/x} = ${numText(a)}일 때, a + b의 값은?', a + 1,
      deepWhy('x → 0일 때 분모가 0으로 가는데 극한값이 있으니 분자도 0으로 가야 해요. e⁰ − b = 0에서 b = 1이에요. 그러면 {e^{ax} − 1/x} → a라서 a = ${numText(a)}, a + b = ${fyo(numText(a + 1))}',
          '「분모 → 0이고 극한값이 있으면 분자 → 0」은 극한이 존재하기 위한 필요조건이에요. 이 조건으로 먼저 b를 잡아야 아는 극한 {eᵗ − 1/t} → 1의 꼴이 나와요.',
          '처음부터 아는 극한으로 바꾸려 하면 e^{ax} − b가 e^{ax} − 1 꼴인지 몰라 막혀요. b를 먼저 정하는 순서가 핵심이에요.',
          '고2 「함수의 극한」의 미정계수 결정(분모 → 0이면 분자 → 0)과 고3 지수함수의 극한을 이은 문제예요.'));
  return calcTrig(p0, '분모 → 0인데 극한값이 있다 → 분자 → 0으로 상수부터 정해요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = rnd(r, 2, 7);
  return calcCompare(r, '$kLim0 {sin ${a}x/x}의 값을', (
    '풀이 1: {sin ${a}x/x} = {sin ${a}x/${a}x} × ${figo(a)} {sin ${a}x/${a}x} → 1이므로 값은 $a이다.',
    '풀이 2: f(x) = sin ${a}x라 하면 f(0) = 0이므로 구하는 극한은 f′(0)이고, f′(x) = ${a}cos ${a}x에서 값은 $a이다.',
  ), (
    '풀이 1: lim_{x→0} {sin x/x} = 1이므로 {sin ${a}x/x}도 1로 가고, 값은 1이다.',
    '풀이 2: f(x) = sin ${a}x라 하면 구하는 극한은 f′(0)이고, f′(x) = cos ${a}x에서 값은 1이다.',
  ),
      ans: '$a',
      better: '풀이 1은 {sin t/t} → 1의 꼴로 맞추는 기본 풀이라 tan · 1 − cos 꼴에도 그대로 써요. 풀이 2는 「극한 = 미분계수」로 보는 풀이라 합성함수의 미분을 알면 한 줄로 끝나요. 풀이 1로 극한의 원리를, 풀이 2로 미분계수의 뜻을 함께 확인해요.',
      bad1: '{sin t/t} → 1은 sin 안의 각과 분모가 같을 때만 성립해요. 분모를 ${a}x로 맞추지 않아 ${feul(a)} 빠뜨렸어요.',
      bad2: 'sin ${a}x를 미분할 때 안쪽 ${a}x의 도함수 ${feul(a)} 곱하지 않았어요. 합성함수의 미분이에요.',
      trigger: '삼각함수의 극한은 「각 = 분모」가 되도록 맞추거나, f(0) = 0인 함수의 미분계수로 봐요.');
}

ElemAdvancedItem h3Diff2Lv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Coef(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final want = calcTarget(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final a = rnd(r, -3, 3);
  final m = -a - 1, ip = -a - 2;
  final minV = kePow(-1, m);
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        return t
            ? (text: 'f(x)는 x = ${numText(m)}에서 극솟값 ${feul(minV)} 갖는다.', truth: true, why: 'f′(x) = ${xeT(a + 1)}의 부호가 x = ${numText(m)}에서 −에서 +로 바뀌고 f(${numText(m)}) = ${fyo(minV)}')
            : (text: 'f(x)는 x = ${numText(-a)}에서 극솟값을 갖는다.', truth: false, why: 'x = ${fen(numText(-a))} f(x) = 0인 점이에요. 극소는 f′(x) = 0인 x = ${numText(m)}에서예요');
      case 1:
        return t
            ? (text: '곡선 y = f(x)의 변곡점의 x좌표는 ${numText(ip)}이다.', truth: true, why: 'f″(x) = ${xeT(a + 2)}의 부호가 x = ${numText(ip)}에서 바뀌어요')
            : (text: '곡선 y = f(x)의 변곡점의 x좌표는 ${numText(m)}이다.', truth: false, why: 'x = ${fen(numText(m))} f′(x) = 0인 극소점이에요. 변곡점은 f″(x) = 0이고 부호가 바뀌는 x = ${fyo(numText(ip))}');
      case 2:
        return t
            ? (text: '방정식 f(x) = k가 서로 다른 두 실근을 갖도록 하는 실수 k의 범위는 $minV < k < 0이다.', truth: true,
                why: 'x → −∞이면 f(x) → 0이고 0보다 작은 쪽에서 가까워져요. 극솟값 ${fwa(minV)} 0 사이의 k에서만 두 번 만나요')
            : (text: '방정식 f(x) = k가 서로 다른 두 실근을 갖도록 하는 실수 k의 범위는 k > $minV이다.', truth: false,
                why: 'k ≥ 0이면 한 번만 만나요. x → −∞에서 f(x)는 0에 가까워질 뿐 0보다 커지지 않아요. 범위는 $minV < k < 0이에요');
      default:
        return t
            ? (text: 'x < ${numText(ip)}에서 곡선 y = f(x)는 위로 볼록하다.', truth: true, why: 'x < ${numText(ip)}이면 f″(x) < 0이에요')
            : (text: 'x < ${numText(ip)}에서 곡선 y = f(x)는 아래로 볼록하다.', truth: false, why: 'x < ${numText(ip)}이면 x${tail(a + 2)} < 0이라 f″(x) < 0, 위로 볼록해요');
    }
  }

  return calcHap('함수 f(x) = ${xeT(a)}에 대하여', [for (var j = 0; j < 3; j++) make(kinds[j], want[j])],
      'eˣ가 곱해진 함수는 f′ · f″도 (일차식) × eˣ 꼴이라 일차식의 부호만 보면 돼요. x → −∞에서의 행동(0에 가까워짐)도 꼭 확인해요.');
}

ElemAdvancedItem _lv3Inverse(Random r) {
  final a = rnd(r, 1, 5), b = rnd(r, -3, 3), k = rnd(r, 0, 2), c = rnd(r, 1, 4);
  final fk = k * k * k + a * k + b;
  final d = 3 * k * k + a;
  final v = Fr(c, d);
  final p0 = frQ(r, '함수 f(x) = x³ + ${axT(a)}${tail(b)}의 역함수를 g(x)라 하고 h(x) = g(${poly([c, fk])})라 할 때, h′(0)의 값은?', v, [fi(c * d), Fr(1, d), Fr(c, a), ...frNear(v)],
      deepWhy('h′(x) = ${c}g′(${poly([c, fk])})라서 h′(0) = ${c}g′(${numText(fk)})예요. f(${numText(k)}) = ${fira(numText(fk))} g(${numText(fk)}) = ${figo(numText(k))}, '
          'g′(${numText(fk)}) = {1/f′(${numText(k)})} = {1/$d}이에요. 그래서 h′(0) = ${fyo(v.text)}',
          '역함수 g(x)의 식은 삼차방정식을 풀어야 해서 직접 구할 수 없어요. 그래서 「g′(f(t)) = {1/f′(t)}」로 식 없이 미분계수만 구해요.',
          'g(x)를 구하려고 x³ + ${axT(a)}${tail(b)} = y를 x에 대해 풀려 하면 막혀요. 대신 g(${numText(fk)})의 값만 f(t) = ${numText(fk)}인 t를 찾아 얻는 쪽이 훨씬 빨라요.',
          '고1 「역함수」(f(g(x)) = x)와 합성함수의 미분(연쇄법칙)을 합친 문제예요.'));
  return calcTrig(p0, '역함수의 미분계수는 「f(t) = 값」인 t부터 찾고 역수를 취해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final k = rnd(r, 0, 1);
  final p = -k - 1;
  final ans = p == -1 ? '{1/e}' : '{1/e²}';
  return calcCompare(r, '점 (0, ${numText(k)})에서 곡선 y = ln x에 그은 접선의 기울기를', (
    '풀이 1: 접점을 (t, ln t)라 하면 접선은 y = {1/t}(x − t) + ln t이고, 점 ${feul('(0, ${numText(k)})')} 지나므로 ${numText(k)} = −1 + ln t, t = ${kePow(1, k + 1)}이다. 기울기 {1/t}의 값은 $ans이다.',
    '풀이 2: 기울기가 m인 직선 y = mx${fga(tail(k))} 곡선에 접하면 접점에서 {1/x} = m이므로 x = {1/m}이고, ln {1/m} = 1${tail(k)}에서 기울기 m의 값은 $ans이다.',
  ), (
    '풀이 1: 곡선 y = ln x 위의 점 (1, 0)에서의 기울기를 구하면 {1/1}이므로 값은 1이다.',
    '풀이 2: 접점을 (t, ln t)라 하면 ln t = ${numText(k)}이므로 t = ${figo(kePow(1, k))}, 기울기 {1/t}의 값은 ${k == 0 ? '1' : '{1/e}'}이다.',
  ),
      ans: ans,
      better: '풀이 1은 「접점을 t로 두기」라서 곡선 밖의 점에서 그은 접선이면 어디에나 써요. 풀이 2는 「기울기를 m으로 두기」라서 접선이 지나는 점이 y축 위에 있을 때 식이 짧아요. 두 풀이 모두 미지수(t 또는 m)를 하나 두고 「접한다」를 식으로 바꿨어요.',
      bad1: '점 ${fen('(0, ${numText(k)})')} 곡선 위의 점이 아닌데 곡선 위의 아무 점 (1, 0)에서 기울기를 구했어요. 접점부터 미지수로 둬야 해요.',
      bad2: '접선이 ${feul('(0, ${numText(k)})')} 지나는 조건을 「ln t = ${numText(k)}」로 잘못 세웠어요. 접선 식에 x = 0을 넣으면 −1 + ln t = ${fyo(numText(k))}.',
      trigger: '곡선 밖의 점에서 그은 접선은 「접점을 (t, f(t))로 두고 지나는 점을 대입」해요.');
}

ElemAdvancedItem h3Diff2Lv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Inverse(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  final want = calcTarget(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        return t
            ? (text: 'f(x)의 최댓값은 {1/e}이다.', truth: true, why: 'f′(x) = {1 − ln x/x²}의 부호가 x = e에서 +에서 −로 바뀌고 f(e) = {1/e}이에요')
            : (text: 'f(x)의 최댓값은 e이다.', truth: false, why: '최대가 되는 x가 e이고, 최댓값은 f(e) = {1/e}이에요');
      case 1:
        return t
            ? (text: '방정식 ln x = kx가 서로 다른 두 실근을 갖도록 하는 실수 k의 범위는 0 < k < {1/e}이다.', truth: true,
                why: 'ln x = kx ⇔ f(x) = k예요. f(x)는 0 < x < e에서 증가해 {1/e}까지, x > e에서 감소해 0에 가까워져요')
            : (text: '방정식 ln x = kx가 서로 다른 두 실근을 갖도록 하는 실수 k의 범위는 0 < k < e이다.', truth: false,
                why: 'k가 {1/e}보다 크면 y = k가 그래프와 만나지 않아요. 범위는 0 < k < {1/e}이에요');
      case 2:
        return t
            ? (text: 'e^{π} > π^{e}이다.', truth: true, why: 'x > e에서 f(x)는 감소해 f(π) < f(e), {ln π/π} < {1/e}예요. 정리하면 eln π < π, π^{e} < e^{π}예요')
            : (text: 'π^{e} > e^{π}이다.', truth: false, why: 'f(π) < f(e)에서 eln π < π라 π^{e} < e^{π}예요. 크기 비교를 함수의 증가 · 감소로 바꿔요');
      default:
        return t
            ? (text: '곡선 y = f(x)의 변곡점의 x좌표는 e^{{3/2}}이다.', truth: true, why: 'f″(x) = {2ln x − 3/x³}이라 ln x = {3/2}에서 부호가 바뀌어요')
            : (text: '곡선 y = f(x)의 변곡점의 x좌표는 e이다.', truth: false, why: 'x = e는 f′(x) = 0인 최대점이에요. f″(x) = {2ln x − 3/x³}이 0이 되는 곳은 x = e^{{3/2}}예요');
    }
  }

  return calcHap('x > 0에서 정의된 함수 f(x) = {ln x/x}에 대하여', [for (var j = 0; j < 3; j++) make(kinds[j], want[j])],
      '두 수의 크기 비교 · 방정식의 실근 개수는 한 함수의 그래프로 바꿔 생각해요. {ln x/x}는 x = e에서 최대라는 것이 열쇠예요.');
}

ElemAdvancedItem _lv4Speed(Random r) {
  final a = rnd(r, 2, 6);
  final s2 = sqrt(2);
  final p0 = valChoice(r, '좌표평면 위를 움직이는 점 P의 시각 t에서의 위치 (x, y)가 x = eᵗcos t, y = eᵗsin t일 때, 시각 t = ln $a에서 점 P의 속력은?', RV('$a√{2}', a * s2),
      [rvInt(a), rvInt(2 * a), RV('√{2}', s2), RV('${a * a}√{2}', a * a * s2), RV('$a√{3}', a * sqrt(3)), RV('{$a√{2}/2}', a * s2 / 2)],
      deepWhy('{dx/dt} = eᵗ(cos t − sin t), {dy/dt} = eᵗ(sin t + cos t)예요. 제곱해 더하면 e^{2t}{(cos t − sin t)² + (sin t + cos t)²} = 2e^{2t}이라 속력은 √{2}eᵗ예요. '
          't = ln $a이면 eᵗ = ${fira(a)} 속력은 ${fyo('$a√{2}')}',
          '각 성분의 제곱을 더하면 교차항 −2sin t cos t와 +2sin t cos t가 지워져요. 그래서 t에 값을 넣기 전에 먼저 정리해요.',
          't = ln ${feul(a)} 처음부터 넣으면 cos(ln $a) · sin(ln $a)처럼 값을 모르는 수가 나와 막혀요. 식을 정리하면 삼각함수가 모두 사라져요.',
          '곱의 미분 · sin²t + cos²t = 1(고2 삼각함수) · e^{ln a} = a(지수와 로그의 관계)를 함께 써요.'));
  return calcTrig(p0, '속력은 값을 넣기 전에 ({dx/dt})² + ({dy/dt})²부터 정리해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  const triples = [(3, 4, 5), (4, 3, 5), (5, 12, 13), (12, 5, 13), (6, 8, 10), (8, 6, 10)];
  final (a, b, c) = pick(r, triples);
  return calcCompare(r, '함수 f(x) = ${a}sin x + ${b}cos x의 최댓값을', (
    '풀이 1: 삼각함수의 합성으로 f(x) = √{$a² + $b²}sin(x + θ) = ${c}sin(x + θ)이므로 값은 $c이다.',
    '풀이 2: f′(x) = ${a}cos x − ${b}sin x = 0에서 sin x = {$a/$c}, cos x = {$b/$c}일 때 최대이고, 이때 f(x) = {$a × $a + $b × $b/$c}를 정리하면 값은 $c이다.',
  ), (
    '풀이 1: sin x와 cos x의 최댓값이 각각 1이므로 값은 $a + $b = ${a + b}이다.',
    '풀이 2: sin x가 최대인 x = {π/2}에서 f({π/2}) = $a이므로 값은 $a이다.',
  ),
      ans: '$c',
      better: '풀이 1(합성)은 최댓값 · 최솟값을 한 번에 주는 가장 빠른 풀이예요. 풀이 2(미분)는 합성을 몰라도 쓸 수 있고, 최대가 되는 x에서의 sin x · cos x 값까지 알려 줘요.',
      bad1: 'sin x와 cos x가 동시에 1이 될 수는 없어요(sin²x + cos²x = 1). 따로 최대를 더하면 실제보다 커져요.',
      bad2: 'sin x만 최대로 만들고 cos x의 몫을 무시했어요. 최대는 f′(x) = 0인 곳에서 따져야 해요.',
      trigger: 'a sin x + b cos x는 √{a² + b²}sin(x + θ)로 합성하거나, f′ = 0에서 tan x = {a/b}를 써요.');
}

ElemAdvancedItem h3Diff2Lv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Speed(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h3Diff2Ladder = ElemAdvancedLadder(
  unitId: 'h3-diff2',
  treeId: '고3-미분법-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '미분 공식 ㄱ·ㄴ·ㄷ · 극한값으로 미정계수 · 풀이 비교({sin ax/x})',
      summary: '지수 · 삼각 · 역함수의 미분 공식을 ㄱ·ㄴ·ㄷ으로 판단하고, 극한이 존재할 조건으로 상수를 정하고, {sin ax/x}의 극한을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 미분 공식', '극한값으로 미정계수 정하기', '풀이 1 vs 풀이 2 삼각함수의 극한'],
      seconds: 80,
      gen: tidyAdv(h3Diff2Lv2),
      guideSource: h3Diff2GuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '(x + a)eˣ의 그래프 ㄱ·ㄴ·ㄷ · 역함수와 합성 · 풀이 비교(곡선 밖의 점에서 그은 접선)',
      summary: '극값 · 변곡점 · 실근의 개수를 한 그래프로 판단하고, 식을 모르는 역함수의 미분계수를 구하고, 곡선 밖의 점에서 그은 접선을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ (x + a)eˣ의 그래프', '역함수와 합성함수의 미분', '풀이 1 vs 풀이 2 곡선 밖의 점에서 그은 접선'],
      seconds: 100,
      gen: tidyAdv(h3Diff2Lv3),
      guideSource: h3Diff2GuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '{ln x/x}의 그래프 ㄱ·ㄴ·ㄷ · 평면 운동의 속력 · 풀이 비교(a sin x + b cos x)',
      summary: '{ln x/x}의 그래프로 최댓값 · 실근의 개수 · 크기 비교를 판단하고, 나선 운동의 속력을 정리해 구하고, 삼각함수 최댓값의 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ {ln x/x}의 그래프', '평면 위를 도는 점의 속력', '풀이 1 vs 풀이 2 삼각함수의 최댓값'],
      seconds: 120,
      gen: tidyAdv(h3Diff2Lv4),
      guideSource: h3Diff2GuideLv4,
    ),
  ],
);
