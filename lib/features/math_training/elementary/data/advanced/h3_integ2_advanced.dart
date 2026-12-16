/// 고3 「여러 가지 적분법」 심화 사다리 Lv 2~4(최상위 Lv 5는 [h3Integ2Ladder.steps] 끝에 붙이기만 하면 된다).
///
/// - Lv 2 응용: 적분 공식 ㄱ·ㄴ·ㄷ, 정적분이 든 함수식(∫ f = 상수로 놓기), 「풀이 1 vs 풀이 2」 ∫xeˣdx.
/// - Lv 3 심화 Lv1: 치환 · 부분적분 · 대칭 ㄱ·ㄴ·ㄷ, 정적분으로 정의된 함수의 최솟값, 「풀이 1 vs 풀이 2」 구분구적법.
/// - Lv 4 심화 Lv2: 넓이 · 부피 · 거리 ㄱ·ㄴ·ㄷ, 접선과 로그곡선 사이의 넓이, 「풀이 1 vs 풀이 2」 반원 위를 움직인 거리.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_calc_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_integ2_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_calc_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final want = calcTarget(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final a = rnd(r, 2, 6), k = rnd(r, 2, 4), b = pick(r, const [2, 3, 5]);
  HapStmt make(int kd, bool t) {
    switch (kd) {
      case 0:
        return t
            ? (text: '∫_{1}{${kePow(1, k)}} {$a/x}dx = ${a * k}이다.', truth: true, why: '$a(ln ${kePow(1, k)} − ln 1) = $a × $k = ${fyo(a * k)}')
            : (text: '∫_{1}{${kePow(1, k)}} {$a/x}dx = ${a * k - a}이다.', truth: false, why: 'ln 1 = 0이에요. 값은 $a × $k = ${fyo(a * k)}');
      case 1:
        return t
            ? (text: '∫$bˣdx = {$bˣ/ln $b} + C이다. (단, C는 적분상수이다.)', truth: true, why: '($bˣ)′ = $bˣln $b라서 ln ${fro(b)} 나눠요')
            : (text: '∫$bˣdx = $bˣln $b + C이다. (단, C는 적분상수이다.)', truth: false, why: '미분 공식과 바뀌었어요. 적분은 ln ${fro(b)} 나눠요');
      case 2:
        return t
            ? (text: '∫_{0}{π} sin x dx = 2이다.', truth: true, why: '[−cos x]의 값 차는 1 − (−1) = 2예요')
            : (text: '∫_{0}{π} sin x dx = 0이다.', truth: false, why: '0 ≤ x ≤ π에서 sin x ≥ 0이라 값은 양수 2예요');
      default:
        return t
            ? (text: '∫_{−$a}{$a} sin x dx = 0이다.', truth: true, why: 'sin x는 기함수라 대칭 구간에서 적분하면 0이에요')
            : (text: '∫_{−$a}{$a} cos x dx = 0이다.', truth: false, why: 'cos x는 우함수라 2∫_{0}{$a} cos x dx = 2sin $a ≠ 0이에요');
    }
  }

  return calcHap('여러 가지 함수의 적분에 대하여', [for (var j = 0; j < 3; j++) make(kinds[j], want[j])],
      '적분 공식은 「미분해서 확인」이 가장 확실해요. 대칭 구간이면 기함수 · 우함수부터 봐요.');
}

ElemAdvancedItem _lv2Const(Random r) {
  final a = pick(r, const [-1, -2, -3]);
  final d = 1 - a;
  final t = '{e − 1/$d}';
  final p0 = valChoice(r, '함수 f(x)가 모든 실수 x에 대하여 f(x) = eˣ ${a < 0 ? '−' : '+'} ${a.abs() == 1 ? '' : a.abs()}∫_{0}{1} f(t)dt를 만족시킬 때, ∫_{0}{1} f(x)dx의 값은?', RV(t, (e - 1) / d),
      [RV('e − 1', e - 1), RV('{e − 1/${d + 1}}', (e - 1) / (d + 1)), RV('{e/$d}', e / d), RV('{e + 1/$d}', (e + 1) / d), RV('{e − 1/${-a}}', (e - 1) / -a), RV('{e − 2/$d}', (e - 2) / d)],
      deepWhy('∫_{0}{1} f(t)dt는 상수라서 k로 놓으면 f(x) = eˣ ${a < 0 ? '−' : '+'} ${a.abs() == 1 ? '' : a.abs()}k예요. 양변을 0부터 1까지 적분하면 k = (e − 1) ${a < 0 ? '−' : '+'} ${a.abs() == 1 ? '' : a.abs()}k, '
          '${d}k = e − 1이라 k = ${fyo(t)}',
          '위끝 · 아래끝이 모두 상수인 정적분은 x에 따라 변하지 않는 「수」예요. 그래서 k로 놓으면 함수식이 확정되고, 다시 적분해 k에 대한 일차방정식을 얻어요.',
          'f(x) = eˣ라고 두고 바로 e − 1로 답하면 뒤의 ${a.abs() == 1 ? '' : a.abs()}∫ f(t)dt 항을 무시한 거예요. 상수로 놓고 방정식을 세우는 풀이가 빠짐없이 정확해요.',
          '고2 「적분」의 정적분으로 정의된 함수(∫_{a}{b} f(t)dt는 상수)와 eˣ의 적분을 이은 문제예요.'));
  return calcTrig(p0, '위끝 · 아래끝이 상수인 정적분은 「상수 k」로 놓아요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = rnd(r, 1, 5);
  final c = a == 1 ? '' : '$a';
  return calcCompare(r, '∫_{0}{1} ${c}xeˣdx의 값을', (
    '풀이 1: u = ${c}x, v′ = eˣ로 부분적분하면 ${c}xeˣ − ∫${c}eˣdx = $c(x − 1)eˣ + C이고, 1과 0을 대입해 빼면 값은 $a이다.',
    '풀이 2: ((x − 1)eˣ)′ = eˣ + (x − 1)eˣ = xeˣ임을 확인하면 ∫${c}xeˣdx = $c(x − 1)eˣ + C이므로 값은 $a이다.',
  ), (
    '풀이 1: ∫x dx × ∫eˣdx로 나누면 {1/2} × (e − 1)이므로 값은 ${a == 1 ? '' : '$a × '}{e − 1/2}이다.',
    '풀이 2: x는 그대로 두고 eˣ만 적분해 ${c}xeˣ의 값 차를 구하면 값은 ${kePow(a, 1)}이다.',
  ),
      ans: '$a',
      better: '풀이 1(부분적분)은 다항식 × 지수함수 꼴에 늘 통하는 방법이에요. 풀이 2는 답이 될 함수를 미분해 확인하는 방법이라, 원시함수를 짐작할 수 있을 때 빠르고 검산에도 좋아요.',
      bad1: '곱의 적분은 각각 적분해서 곱할 수 없어요. 곱의 미분이 각각 미분해서 곱하는 것이 아닌 것과 같아요.',
      bad2: 'x를 상수처럼 두고 eˣ만 적분했어요. 그 식을 미분하면 xeˣ + eˣ가 되어 맞지 않아요.',
      trigger: '다항식 × eˣ는 다항식을 미분할 쪽(u)으로 두고 부분적분해요.');
}

ElemAdvancedItem h3Integ2Lv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Const(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final want = calcTarget(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final n = rnd(r, 2, 4);
  HapStmt make(int kd, bool t) {
    switch (kd) {
      case 0:
        return t
            ? (text: '∫_{1}{e} {(ln x)${sup(n)}/x}dx = {1/${n + 1}}이다.', truth: true, why: 'ln x = t로 치환하면 ∫_{0}{1} t${sup(n)}dt = {1/${n + 1}}이에요')
            : (text: '∫_{1}{e} {(ln x)${sup(n)}/x}dx = {1/$n}이다.', truth: false, why: '치환하면 ∫_{0}{1} t${sup(n)}dt = {1/${n + 1}}이에요. 지수에 1을 더해 나눠요');
      case 1:
        return t
            ? (text: '∫_{1}{e} ln x dx = 1이다.', truth: true, why: '부분적분으로 [xln x − x]의 값 차는 0 − (−1) = 1이에요')
            : (text: '∫_{1}{e} ln x dx = e − 1이다.', truth: false, why: 'ln x의 원시함수는 xln x − x예요. 값은 1이에요');
      case 2:
        return t
            ? (text: '∫_{0}{1} {2x/x² + 1}dx = ln 2이다.', truth: true, why: '분자가 분모의 도함수라 [ln(x² + 1)]의 값 차 = ln 2예요')
            : (text: '∫_{0}{1} {2x/x² + 1}dx = 1이다.', truth: false, why: '{f′/f} 꼴이라 ln(x² + 1)로 적분해 ln 2예요');
      default:
        return t
            ? (text: '∫_{0}{π} xsin x dx = π이다.', truth: true, why: '부분적분으로 [−xcos x + sin x]의 값 차 = π예요')
            : (text: '∫_{0}{π} xsin x dx = 2이다.', truth: false, why: 'x를 빼고 sin x만 적분한 값이에요. 부분적분하면 π예요');
    }
  }

  return calcHap('치환적분과 부분적분에 대하여', [for (var j = 0; j < 3; j++) make(kinds[j], want[j])],
      '안쪽의 도함수가 곁에 있으면 치환, 서로 다른 종류의 함수가 곱해져 있으면 부분적분이에요.');
}

ElemAdvancedItem _lv3Min(Random r) {
  final a = rnd(r, 1, 3);
  final t = '${a + 1} − ${kePow(1, a)}';
  final p0 = valChoice(r, '함수 F(x) = ∫_{0}{x} (t − $a)eᵗdt의 최솟값은?', RV(t, a + 1 - exp(a.toDouble())),
      [RV('${kePow(1, a)} − ${a + 1}', exp(a.toDouble()) - a - 1), RV('$a − ${kePow(1, a)}', a - exp(a.toDouble())), rvInt(0), RV('−${kePow(1, a)}', -exp(a.toDouble())), RV('${a + 2} − ${kePow(1, a)}', a + 2 - exp(a.toDouble()))],
      deepWhy('F′(x) = (x − $a)eˣ라서 x = $a에서 부호가 −에서 +로 바뀌어 최소예요. 부분적분으로 ∫(t − $a)eᵗdt = (t − ${a + 1})eᵗ + C이고, '
          'F($a) = (−1) × ${kePow(1, a)} − (−${a + 1}) = ${fyo(t)}',
          '정적분으로 정의된 함수는 미분하면 적분 안의 식이 돼요. 그래서 최솟값이 되는 x는 적분하지 않고 F′(x)의 부호로 먼저 찾아요.',
          'F(x)를 먼저 모두 적분해서 식으로 만든 뒤 미분해도 되지만 한 번 더 계산해야 해요. F′부터 보면 x = ${feul(a)} 바로 알고, 적분은 한 번만 해요.',
          '고2 「적분」의 {d/dx}∫_{a}{x} f(t)dt = f(x)와 부분적분 · 극값 판정을 이었어요.'));
  return calcTrig(p0, '정적분으로 정의된 함수의 최대 · 최소는 F′(x) = (적분 안의 식)의 부호부터 봐요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final a = rnd(r, 1, 4);
  final c = a == 1 ? '1' : '$a';
  final ans = kLn(a, 2);
  return calcCompare(r, '$kLimN ∑_{k=1}{n} {$c/n + k}의 값을', (
    '풀이 1: {$c/n + k} = {$c/1 + {k/n}} × {1/n}이므로 ${a == 1 ? '' : a}∫_{0}{1} {1/1 + x}dx이고, 값은 $ans이다.',
    '풀이 2: 1 + {k/n}을 x로 보면 구간은 [1, 2]이므로 ${a == 1 ? '' : a}∫_{1}{2} {1/x}dx이고, 값은 $ans이다.',
  ), (
    '풀이 1: n이 커지면 각 항 {$c/n + k}가 0으로 가므로 합의 극한도 0이고, 값은 0이다.',
    '풀이 2: 1 + {k/n}을 x로 보고 구간을 [0, 2]로 잡으면 ${a == 1 ? '' : a}∫_{0}{2} {1/1 + x}dx이므로 값은 ${kLn(a, 3)}이다.',
  ),
      ans: ans,
      better: '풀이 1은 {k/n}을 x로, 풀이 2는 1 + {k/n}을 x로 본 거예요. 어느 쪽이든 「폭 {1/n}과 구간의 길이 1」이 맞으면 같은 값이 나와요. 식이 간단해지는 쪽을 고르면 돼요.',
      bad1: '항이 0으로 가도 항의 개수 n이 함께 늘어나서 합은 0이 아닐 수 있어요. 구분구적법은 이 「0 × ∞」 꼴을 넓이로 바꾸는 방법이에요.',
      bad2: '{k/n}이 0에서 1까지 움직이니 1 + {k/n}은 1에서 2까지예요. 구간 길이가 폭 × n = 1이어야 하는데 2로 잡았어요.',
      trigger: '∑ {1/n}f(□)는 □가 움직이는 범위를 구간으로, {1/n}을 dx로 바꿔요.');
}

ElemAdvancedItem h3Integ2Lv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Min(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  final want = calcTarget(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final a = rnd(r, 1, 5);
  HapStmt make(int kd, bool t) {
    switch (kd) {
      case 0:
        return t
            ? (text: '0 ≤ x ≤ 2π에서 곡선 y = ${fwa(coefOf(a, 'sin x'))} x축으로 둘러싸인 부분의 넓이는 ${4 * a}이다.', truth: true, why: '|${coefOf(a, 'sin x')}|를 적분하면 ${2 * a} + ${2 * a} = ${fyo(4 * a)}')
            : (text: '0 ≤ x ≤ 2π에서 곡선 y = ${fwa(coefOf(a, 'sin x'))} x축으로 둘러싸인 부분의 넓이는 0이다.', truth: false, why: '넓이는 |y|를 적분해요. 0은 ∫ y dx의 값이에요');
      case 1:
        return t
            ? (text: '속도가 v(t) = ${coefOf(a, 'cos t')}인 점이 t = 0에서 t = π까지 움직인 거리는 ${2 * a}이다.', truth: true, why: '{π/2} < t < π에서 v < 0이라 $a + $a = ${fyo(2 * a)}')
            : (text: '속도가 v(t) = ${coefOf(a, 'cos t')}인 점이 t = 0에서 t = π까지 움직인 거리는 0이다.', truth: false, why: '0은 위치의 변화량이에요. 거리는 |v(t)|를 적분해 ${fyo(2 * a)}');
      case 2:
        return t
            ? (text: '0 ≤ x ≤ $a에서 단면의 넓이가 3x²인 입체의 부피는 ${a * a * a}이다.', truth: true, why: '∫_{0}{$a} 3x²dx = ${fyo(a * a * a)}')
            : (text: '0 ≤ x ≤ $a에서 단면의 넓이가 3x²인 입체의 부피는 ${3 * a * a * a}이다.', truth: false, why: '3x²의 원시함수는 x³이에요. 부피는 ${fyo(a * a * a)}');
      default:
        return t
            ? (text: '0 ≤ x ≤ 3에서 곡선 y = {2/3}x√{x}의 길이는 {14/3}이다.', truth: true, why: 'y′ = √{x}라 ∫_{0}{3} √{1 + x}dx = {2/3}(8 − 1) = {14/3}이에요')
            : (text: '0 ≤ x ≤ 3에서 곡선 y = {2/3}x√{x}의 길이는 2√{3}이다.', truth: false, why: '2√{3}은 y의 값 차예요. 길이는 ∫√{1 + y′²}dx = {14/3}이에요');
    }
  }

  return calcHap('정적분의 활용에 대하여', [for (var j = 0; j < 3; j++) make(kinds[j], want[j])],
      '넓이 · 거리는 절댓값(|y| · |v|)을, 길이는 √{1 + y′²}를 적분해요. 그냥 ∫y dx는 부호가 있는 양이에요.');
}

ElemAdvancedItem _lv4Tangent(Random r) {
  final a = rnd(r, 2, 6);
  // a · e / 2를 글로: 짝수면 (a/2)e, 홀수면 {ae/2}.
  final he = a.isEven ? (a == 2 ? 'e' : '${a ~/ 2}e') : (a == 1 ? '{e/2}' : '{${a}e/2}');
  final ae = a == 1 ? 'e' : '${a}e';
  final t = '$he − $a';
  final y = a == 1 ? 'ln x' : '${a}ln x';
  final p0 = valChoice(r, '원점에서 곡선 y = $y에 그은 접선과 곡선 y = $y 및 x축으로 둘러싸인 부분의 넓이는?', RV(t, a * (e / 2 - 1)),
      [RV('$ae − $a', a * (e - 1)), RV(he, a * e / 2), rvInt(a),
        RV(a.isEven ? '$he − ${a ~/ 2}' : '{$ae − $a/2}', a * (e - 1) / 2), RV('${2 * a} − $he', a * (2 - e / 2))],
      deepWhy('접점을 (t, ${a == 1 ? '' : a}ln t)라 하면 접선 y = {$a/t}x가 원점을 지나는 조건에서 ln t = 1, t = e이고 접선은 y = {$a/e}x예요. '
          '넓이는 삼각형(밑변 e, 높이 $a)의 넓이 $he에서 ∫_{1}{e} $y dx = ${feul(a)} 뺀 ${fyo(t)}',
          '곡선과 접선이 이루는 영역은 「접선 아래 삼각형 − 곡선 아래 부분」으로 나누면 적분을 한 번만 해요. 곡선 아래 넓이는 부분적분 ∫ln x dx = xln x − x로 구해요.',
          'y축 방향으로 보고 x = e^{y}를 적분해도 같아요: ∫_{0}{$a} (e^{{y/$a}} − {e/$a}y)dy. 식은 더 깔끔하지만 x를 y로 바꾸는 과정이 하나 더 있어요.',
          '「여러 가지 미분법」의 곡선 밖의 점에서 그은 접선과 부분적분 · 넓이를 이었어요.'));
  return calcTrig(p0, '곡선과 접선 사이의 넓이는 「도형의 넓이 − 곡선 아래 넓이」로 나눠요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final a = rnd(r, 1, 6);
  final ans = a == 1 ? 'π' : '$aπ';
  return calcCompare(r, '점 P(${coefOf(a, 'cos t')}, ${coefOf(a, 'sin t')})가 t = 0에서 t = π까지 움직인 거리를', (
    '풀이 1: 속력은 √{(${coefOf(-a, 'sin t')})² + (${coefOf(a, 'cos t')})²} = $a이므로 ∫_{0}{π} $a dt에서 값은 $ans이다.',
    '풀이 2: 점 P는 반지름의 길이가 $a인 원 위를 반 바퀴 돌므로 반원의 호의 길이를 구하면 값은 $ans이다.',
  ), (
    '풀이 1: 처음 위치 ($a, 0)과 나중 위치 (−$a, 0) 사이의 거리를 구하면 값은 ${2 * a}이다.',
    '풀이 2: x, y 방향으로 움직인 거리 ∫|{dx/dt}|dt, ∫|{dy/dt}|dt를 각각 구해 더하면 값은 ${4 * a}이다.',
  ),
      ans: ans,
      better: '풀이 1(속력의 적분)은 어떤 곡선 운동에도 쓰는 공식이에요. 풀이 2(도형으로 보기)는 경로가 원 · 선분처럼 길이를 아는 도형일 때 계산 없이 빨라요. 둘 다 「지나온 길의 길이」를 구했어요.',
      bad1: '처음과 나중 위치 사이의 직선 거리(변위의 크기)를 구했어요. 점이 움직인 길은 반원이라 더 길어요.',
      bad2: 'x 방향 거리와 y 방향 거리를 따로 더하면 실제 길보다 길어져요. 작은 조각의 길이는 √{(Δx)² + (Δy)²}예요.',
      trigger: '움직인 거리 = ∫(속력)dt, 경로가 원이면 호의 길이로 검산해요.');
}

ElemAdvancedItem h3Integ2Lv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Tangent(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h3Integ2Ladder = ElemAdvancedLadder(
  unitId: 'h3-integ2',
  treeId: '고3-적분법-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '적분 공식 ㄱ·ㄴ·ㄷ · 정적분이 든 함수식 · 풀이 비교(∫xeˣdx)',
      summary: '여러 가지 함수의 적분 공식을 ㄱ·ㄴ·ㄷ으로 판단하고, ∫ f를 상수로 놓아 함수식을 정하고, 부분적분과 미분 검산 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 적분 공식', '정적분이 든 함수식', '풀이 1 vs 풀이 2 다항식 × eˣ의 적분'],
      seconds: 80,
      gen: tidyAdv(h3Integ2Lv2),
      guideSource: h3Integ2GuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '치환 · 부분적분 ㄱ·ㄴ·ㄷ · 정적분으로 정의된 함수의 최솟값 · 풀이 비교(구분구적법)',
      summary: '치환적분과 부분적분 결과를 ㄱ·ㄴ·ㄷ으로 판단하고, F′(x)로 최솟값을 찾고, 급수의 합을 정적분으로 바꾼 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 치환 · 부분적분', '정적분으로 정의된 함수의 최솟값', '풀이 1 vs 풀이 2 구분구적법'],
      seconds: 100,
      gen: tidyAdv(h3Integ2Lv3),
      guideSource: h3Integ2GuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '넓이 · 부피 · 거리 ㄱ·ㄴ·ㄷ · 접선과 로그곡선 사이의 넓이 · 풀이 비교(움직인 거리)',
      summary: '넓이 · 거리 · 부피 · 길이 공식을 ㄱ·ㄴ·ㄷ으로 판단하고, 접선과 곡선 사이의 넓이를 나눠 구하고, 원 위를 움직인 거리의 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 넓이 · 부피 · 거리', '접선과 로그곡선 사이의 넓이', '풀이 1 vs 풀이 2 움직인 거리'],
      seconds: 120,
      gen: tidyAdv(h3Integ2Lv4),
      guideSource: h3Integ2GuideLv4,
    ),
  ],
);
