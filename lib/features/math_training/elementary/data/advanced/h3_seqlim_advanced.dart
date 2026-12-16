/// 고3 「수열의 극한」 심화 사다리 Lv 2~4(최상위 Lv 5는 [h3SeqLimLadder.steps] 끝에 붙이기만 하면 된다).
///
/// - Lv 2 응용: 수열의 극한 성질 ㄱ·ㄴ·ㄷ, {aₙ/n}의 극한으로 다른 극한 구하기, 「풀이 1 vs 풀이 2」 근호 차의 극한.
/// - Lv 3 심화 Lv1: 급수 · 등비급수 ㄱ·ㄴ·ㄷ, 극한으로 정의된 함수의 연속 조건, 「풀이 1 vs 풀이 2」 여러 칸 지우는 부분분수.
/// - Lv 4 심화 Lv2: 극한으로 정의된 함수 ㄱ·ㄴ·ㄷ, 원과 정사각형을 되풀이한 넓이의 합(등비급수 + π), 「풀이 1 vs 풀이 2」 공 튀기기 거리.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_calc_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_seqlim_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_calc_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final want = calcTarget(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final al = pick(r, const [2, 3, 4, 5]), b = rnd(r, 2, 4), a = pick(r, const [2, 4, 6, 8]);
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final v = Fr(al + 1, 2 * al - 1);
        return t
            ? (text: 'lim_{n→∞} aₙ = $al이면 lim_{n→∞} {aₙ + 1/2aₙ − 1} = ${v.text}이다.', truth: true, why: '분모의 극한 ${fga(2 * al - 1)} 0이 아니라 그대로 넣어 {${al + 1}/${2 * al - 1}}이에요')
            : (text: 'lim_{n→∞} aₙ = $al이면 lim_{n→∞} {aₙ + 1/2aₙ − 1} = {1/2}이다.', truth: false, why: '{1/2}은 최고차항 계수의 비를 잘못 쓴 값이에요. 수렴하는 수열은 극한값을 넣어 {${al + 1}/${2 * al - 1}}이에요');
      case 1:
        return t
            ? (text: '수열 {({x/$b})ⁿ}이 수렴하도록 하는 정수 x는 ${2 * b}개이다.', truth: true, why: '−$b < x ≤ $b라 ${2 * b}개예요')
            : (text: '수열 {({x/$b})ⁿ}이 수렴하도록 하는 정수 x는 ${2 * b + 1}개이다.', truth: false, why: '공비 −1은 진동이라 x = −${fen(b)} 빠져요. −$b < x ≤ $b의 ${2 * b}개예요');
      case 2:
        return t
            ? (text: 'lim_{n→∞} (√{n² + ${a}n} − n) = ${a ~/ 2}이다.', truth: true, why: '유리화하면 {${a}n/√{n² + ${a}n} + n} → {$a/2} = ${fyo(a ~/ 2)}')
            : (text: 'lim_{n→∞} (√{n² + ${a}n} − n) = $a이다.', truth: false, why: '√{n² + ${a}n}을 n + ${fro(a)} 어림하면 틀려요. 유리화하면 {$a/2}예요');
      default:
        return t
            ? (text: '급수 ∑_{n=1}{∞} ${fga('(aₙ − $al)')} 수렴하면 lim_{n→∞} aₙ = $al이다.', truth: true, why: '수렴하는 급수의 일반항은 0으로 가요')
            : (text: '급수 ∑_{n=1}{∞} ${fga('(aₙ − $al)')} 수렴하면 lim_{n→∞} aₙ = 0이다.', truth: false, why: '0으로 가는 것은 일반항 aₙ − ${fyo(al)}. 그래서 aₙ → ${fyo(al)}');
    }
  }

  return calcHap('수열 {aₙ}에 대하여', [for (var j = 0; j < 3; j++) make(kinds[j], want[j])],
      '극한의 성질은 「각각 수렴할 때만」 나눠 쓸 수 있어요. 문장마다 수렴 조건부터 확인해요.');
}

ElemAdvancedItem _lv2Ratio(Random r) {
  final p = pick(r, const [2, 3, 4, 5, -1, -2, 3]), q = nz(r, -4, 4);
  final v = Fr(p + q, p - 1);
  final p0 = valChoice(r, '수열 {aₙ}이 $kLimN {aₙ/n} = ${feul(numText(p))} 만족시킬 때, $kLimN {aₙ${termS(q, 'n')}/aₙ − n}의 값은?', rvFr(v),
      rvsFr([Fr(p, p - 1), fi(p + q), Fr(q, p == 0 ? 1 : p), ...frNear(v)]),
      deepWhy('분자와 분모를 n으로 나누면 {{aₙ/n}${termS(q, '')}/{aₙ/n} − 1}이고, {aₙ/n} → ${fira(numText(p))} {${numText(p)}${tail(q)}/${numText(p)} − 1} = ${fyo(v.text)}',
          'aₙ 자체는 발산할 수 있지만 {aₙ/n}의 극한은 알아요. 그래서 아는 꼴 {aₙ/n}이 나오도록 n으로 나눠요.',
          'aₙ = ${coefOf(p, 'n')}처럼 특정 수열을 넣어 풀면 답은 맞을 수 있지만, 다른 수열(예: ${coefOf(p, 'n')} + √{n})에서도 같은지 보장하지 못해요. n으로 나누는 풀이는 모든 경우를 한 번에 다뤄요.',
          '고2 「함수의 극한」에서 x → ∞일 때 최고차항으로 나눈 것과 같은 생각이에요.'));
  return calcTrig(p0, '모르는 수열은 「극한을 아는 덩어리」가 나오도록 나눠서 바꿔 써요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = pick(r, const [2, 4, 6, 8, 10]);
  final h = a ~/ 2;
  return calcCompare(r, '$kLimN (√{n² + ${a}n} − n)의 값을', (
    '풀이 1: 분자를 유리화하면 {${a}n/√{n² + ${a}n} + n}이고, 분자 · 분모를 n으로 나누면 {$a/√{1 + {$a/n}} + 1}이라 값은 $h이다.',
    '풀이 2: n² + ${a}n = (n + $h)² − ${h * h}이므로 √{n² + ${a}n}과 n + $h의 차는 {${h * h}/√{n² + ${a}n} + n + $h}로 0에 가까워지므로 (n + $h) − n의 극한을 구하면 값은 $h이다.',
  ), (
    '풀이 1: √{n² + ${a}n}과 n은 모두 양의 무한대로 발산하고 ∞ − ∞ = 0이므로 값은 0이다.',
    '풀이 2: √{n² + ${a}n}은 n이 클 때 n + $a에 가까우므로 값은 $a이다.',
  ),
      ans: '$h',
      better: '풀이 1(유리화)은 어떤 근호 차에도 그대로 쓸 수 있는 기본 풀이예요. 풀이 2(완전제곱식 만들기)는 근호 안이 n² + an 꼴일 때 암산이 빨라요. 시험에서는 풀이 1로 확인하고 풀이 2로 검산하면 좋아요.',
      bad1: '∞ − ∞를 0으로 놓았어요. ∞ − ∞는 값이 정해진 꼴이 아니라서 유리화해서 정리해야 해요.',
      bad2: '√{n² + ${a}n}을 n + ${fro(a)} 어림했어요. (n + $a)² = n² + ${2 * a}n + ${fira(a * a)} 근호 안과 맞지 않아요. 맞는 어림은 n + ${fyo(h)}.',
      trigger: '근호 차의 ∞ − ∞ 꼴은 유리화, 근호 안이 n² + an이면 (n + {a/2})²과 비교해요.');
}

ElemAdvancedItem h3SeqLimLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Ratio(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final want = calcTarget(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final b = rnd(r, 2, 4), m = rnd(r, 2, 5);
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        return t
            ? (text: '급수 ∑_{n=1}{∞} ({x/$b})ⁿ이 수렴하도록 하는 정수 x는 ${2 * b - 1}개이다.', truth: true, why: '−1 < {x/$b} < 1에서 −$b < x < $b라 ${2 * b - 1}개예요')
            : (text: '급수 ∑_{n=1}{∞} ({x/$b})ⁿ이 수렴하도록 하는 정수 x는 ${2 * b}개이다.', truth: false, why: '공비 1이면 급수는 발산해요. 수열 {rⁿ}과 달리 x = $b도 빠져 ${2 * b - 1}개예요');
      case 1:
        return t
            ? (text: '두 급수 ∑_{n=1}{∞} aₙ, ∑_{n=1}{∞} bₙ이 수렴하면 급수 ∑_{n=1}{∞} (${m}aₙ − bₙ)도 수렴한다.', truth: true, why: '수렴하는 급수의 실수배와 차는 수렴해요')
            : (text: '급수 ∑_{n=1}{∞} (aₙ + bₙ)이 수렴하면 두 급수 ∑_{n=1}{∞} aₙ, ∑_{n=1}{∞} bₙ도 모두 수렴한다.', truth: false, why: 'aₙ = 1, bₙ = −1이면 ∑_{n=1}{∞} (aₙ + bₙ) = 0은 수렴하지만 ∑_{n=1}{∞} aₙ은 발산해요');
      case 2:
        return t
            ? (text: '등비급수 ∑_{n=1}{∞} rⁿ이 수렴하면 수열 {rⁿ}도 수렴한다.', truth: true, why: '급수가 수렴하면 −1 < r < 1이라 rⁿ → 0이에요')
            : (text: '수열 {rⁿ}이 수렴하면 등비급수 ∑_{n=1}{∞} rⁿ도 수렴한다.', truth: false, why: 'r = 1이면 수열은 1에 수렴하지만 급수는 1 + 1 + …로 발산해요');
      default:
        return t
            ? (text: '첫째항부터 제n항까지의 합이 Sₙ = {${m}n/n + 1}인 수열 {aₙ}에 대하여 ∑_{n=1}{∞} aₙ = $m이다.', truth: true, why: '급수의 합은 lim_{n→∞} Sₙ = ${fyo(m)}')
            : (text: '첫째항부터 제n항까지의 합이 Sₙ = {${m}n/n + 1}인 수열 {aₙ}에 대하여 ∑_{n=1}{∞} aₙ = 0이다.', truth: false, why: '0으로 가는 것은 일반항 aₙ이에요. 급수의 합은 lim_{n→∞} Sₙ = ${fyo(m)}');
    }
  }

  return calcHap('수열 {aₙ}, {bₙ}과 실수 r에 대하여', [for (var j = 0; j < 3; j++) make(kinds[j], want[j])],
      '수열의 수렴(−1 < r ≤ 1)과 급수의 수렴(−1 < r < 1)을 나란히 놓고, 급수는 늘 「부분합의 극한」으로 돌아가 판단해요.');
}

ElemAdvancedItem _lv3Cont(Random r) {
  final k = nz(r, -4, 4);
  final v = Fr(1, 2) + Fr(3 * k, 4);
  final p0 = frQ(r, '함수 f(x) = $kLimN {x^{2n+1} + ax² + bx${termS(k, '')}/x^{2n} + 1}이 실수 전체의 집합에서 연속일 때, f({1/2})의 값은? (단, a, b는 상수이다.)', v,
      [Fr(1, 2), Fr(k, 4) + Fr(1, 2), fi(k) + Fr(1, 2), ...frNear(v)],
      deepWhy(
          '|x| < 1이면 f(x) = ax² + bx${tail(k)}, |x| > 1이면 f(x) = x예요. x = 1에서 이어지려면 a + b${tail(k)} = 1, x = −1에서 이어지려면 a − b${tail(k)} = −1이에요. '
              '두 식에서 b = 1, a = ${numText(-k)}라서 f({1/2}) = {${numText(-k)}/4} + {1/2}${tail(k)} = ${fyo(v.text)}',
          'x^{2n}은 |x|와 1의 크기에 따라 0 · 1 · ∞로 갈라져요. 그래서 함수식이 구간마다 달라지고, 갈라지는 점 x = ±1에서 이어 붙이는 조건이 미정계수를 정해요.',
          'x = 1에서 f(1) = {1 + a + b${tail(k)}/2}를 구해 좌극한과 비교하는 풀이도 되지만, 「양쪽 식의 값이 같다」만 쓰면 f(1)은 저절로 같아져 계산이 줄어요.',
          '고2 「함수의 연속」에서 구간별 함수의 경계 값을 맞춘 것과 같은 조건이에요.'));
  return calcTrig(p0, 'x^{2n}이 보이면 |x| < 1, |x| > 1, x = ±1로 나누고, 경계에서 이어 붙여요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final c = pick(r, const [4, 8, 12, 2, 6]);
  final v = Fr(3 * c, 4), half = Fr(c, 2), wrong1 = Fr(3 * c, 2);
  return calcCompare(r, '${ser('{$c/n(n + 2)}')}의 값을', (
    '풀이 1: {$c/n(n + 2)} = ${half.text}({1/n} − {1/n + 2})로 쪼개면 남는 항은 ${half.text}(1 + {1/2})이므로 값은 ${v.text}이다.',
    '풀이 2: Sₙ = ${half.text}(1 + {1/2} − {1/n + 1} − {1/n + 2})를 먼저 구한 뒤 n → ∞로 보내면 값은 ${v.text}이다.',
  ), (
    '풀이 1: {$c/n(n + 2)} = $c({1/n} − {1/n + 2})로 쪼개면 남는 항은 $c(1 + {1/2})이므로 값은 ${(fi(c) * Fr(3, 2)).text}이다.',
    '풀이 2: {$c/n(n + 2)} = ${half.text}({1/n} − {1/n + 2})로 쪼개면 첫 항 ${half.text} × 1만 남으므로 값은 ${half.text}이다.',
  ),
      ans: v.text,
      better: '풀이 2처럼 Sₙ을 끝까지 써 두면 남는 항과 사라지는 항이 눈에 보여 실수가 적어요. 풀이 1은 「몇 칸 떨어져 지워지는지」만 세면 돼서 빨라요. 두 칸 이상 떨어진 부분분수는 풀이 2로 한 번 확인하는 습관이 좋아요.',
      bad1: '쪼갤 때 앞의 {1/2}을 빠뜨렸어요. {1/n} − {1/n + 2} = {2/n(n + 2)}이라 ${feul(half.text)} 곱해야 해요. 그래서 ${fga(wrong1.text)} 아니라 ${fyo(v.text)}.',
      bad2: '두 칸씩 떨어져 지워지니 앞의 두 항 1과 {1/2}이 함께 남아요. 첫 항만 남긴 것이 틀렸어요.',
      trigger: '부분분수가 k칸 떨어져 지워지면 앞쪽 k개 항이 남아요.');
}

ElemAdvancedItem h3SeqLimLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Cont(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  final want = calcTarget(r);
  final a = want[2] ? 1 : pick(r, const [2, 3, -1, -2]);
  final fm1 = Fr(-1 - a, 2);
  final stmts = <HapStmt>[
    want[0]
        ? (text: 'f(−1) = ${fm1.text}이다.', truth: true, why: 'x = −1이면 x^{2n} = 1, x^{2n+1} = −1이라 f(−1) = {−1 ${a > 0 ? '−' : '+'} ${a.abs()}/2} = ${fyo(fm1.text)}')
        : (text: 'f(−1) = ${a == 1 ? '0' : '−1'}이다.', truth: false, why: 'x = −1이면 x^{2n} = 1이라 분모가 2예요. f(−1) = {−1 ${a > 0 ? '−' : '+'} ${a.abs()}/2} = ${fyo(fm1.text)}'),
    want[1]
        ? (text: 'lim_{x→1−} f(x) = ${numText(a)}이다.', truth: true, why: '|x| < 1이면 f(x) = ${coefOf(a, 'x')}라서 좌극한은 ${fyo(numText(a))}')
        : (text: 'lim_{x→1−} f(x) = ${a == 1 ? '0' : '1'}이다.', truth: false, why: '|x| < 1에서는 f(x) = ${coefOf(a, 'x')}라 좌극한은 ${fyo(numText(a))} 1은 우극한 lim_{x→1+} f(x)의 값이에요'),
    want[2]
        ? (text: '함수 f(x)는 x = 1에서 연속이다.', truth: true, why: 'a = 1이면 좌극한 · 우극한 · f(1)이 모두 1이에요')
        : (text: '함수 f(x)는 x = 1에서 연속이다.', truth: false, why: '좌극한 ${numText(a)}, 우극한 1이 달라서 불연속이에요'),
  ];
  return calcHap('함수 f(x) = $kLimN {x^{2n+1}${termS(a, 'x')}/x^{2n} + 1}에 대하여', stmts,
      '극한으로 정의된 함수는 먼저 구간별 식(|x| < 1, |x| > 1, x = ±1)을 써 놓고 문장을 하나씩 대조해요.');
}

ElemAdvancedItem _lv4Circle(Random r) {
  final rr = rnd(r, 1, 6), k = rr * rr;
  RV pi(int a, int b) => RV(b == 0 ? '${a == 1 ? '' : a}π' : '${a == 1 ? '' : a}π − $b', a * pi0 - b);
  final ans = pi(2 * k, 4 * k);
  final p0 = valChoice(r, '반지름의 길이가 $rr인 원 C₁에 내접하는 정사각형을 R₁, R₁에 내접하는 원을 C₂, C₂에 내접하는 정사각형을 R₂라 하자. 이와 같은 과정을 한없이 되풀이할 때, '
          '원 Cₙ의 내부에서 정사각형 Rₙ의 외부인 부분의 넓이를 Sₙ이라 하자. ${ser('Sₙ')}의 값은?', ans,
      [pi(k, 2 * k), pi(4 * k, 8 * k), pi(2 * k, 2 * k), pi(3 * k, 6 * k), pi(k, k), RV('${2 * k}π', 2 * k * pi0), pi(4 * k, 4 * k)],
      deepWhy(
          'S₁ = (원의 넓이) − (정사각형의 넓이) = ${k == 1 ? '' : k}π − ${fyo(2 * k)}. 정사각형에 내접하는 원의 반지름은 한 변의 {1/2}, 곧 처음 반지름의 {1/√{2}}배라 넓이는 {1/2}배씩 줄어요. '
              '첫째항 ${k == 1 ? '' : k}π − ${2 * k}, 공비 {1/2}인 등비급수라 합은 2(${k == 1 ? '' : k}π − ${2 * k}) = ${fyo(ans.text)}',
          '도형이 계속 작아지는 문제는 「첫 넓이」와 「닮음비」만 알면 등비급수로 끝나요. 닮음비가 {1/√{2}}이니 넓이비는 그 제곱 {1/2}이에요.',
          'S₁, S₂, S₃을 모두 구해 규칙을 찾는 풀이도 되지만 계산이 늘고 실수할 곳도 많아요. 닮음비를 먼저 잡으면 S₁ 하나만 계산하면 돼요.',
          '중3 「원의 성질」(내접 정사각형의 대각선 = 지름)과 고2 「등비수열」의 공비가 함께 쓰여요.'));
  return calcTrig(p0, '되풀이되는 도형은 S₁과 넓이비(닮음비의 제곱)를 구해 {S₁/1 − 넓이비}로 더해요.');
}

const double pi0 = pi;

ElemAdvancedItem _lv4Compare(Random r) {
  final q = pick(r, const [Fr.c(1, 2), Fr.c(1, 3), Fr.c(2, 3), Fr.c(3, 4)]);
  final h = q.d * (q.d - q.n) * rnd(r, 1, 2);
  final up = fi(h) * q / (fi(1) - q);
  final v = fi(h) + up * fi(2);
  final down = fi(h) / (fi(1) - q);
  return calcCompare(r, '높이가 $h m인 곳에서 떨어뜨린 공이 땅에 닿을 때마다 직전 높이의 ${q.text}배만큼 튀어 오를 때, 공이 멈출 때까지 움직인 거리의 합을', (
    '풀이 1: 처음 $h m에 튀어 오른 높이의 합 ${feul(up.text)} 두 번(올라갔다 내려옴) 더하면 값은 ${v.text}이다.',
    '풀이 2: 내려간 거리의 합 {$h/1 − ${q.text}} = ${fwa(down.text)} 올라간 거리의 합 ${feul(up.text)} 더하면 값은 ${v.text}이다.',
  ), (
    '풀이 1: 내려간 거리만 첫째항 $h, 공비 ${q.text}인 등비급수로 더하면 값은 ${down.text}이다.',
    '풀이 2: 처음 $h m에 튀어 오른 높이의 합 ${feul(up.text)} 한 번 더하면 값은 ${(fi(h) + up).text}이다.',
  ),
      ans: v.text,
      better: '풀이 2는 내려간 길과 올라간 길을 각각 등비급수로 세워 빠뜨릴 걱정이 없어요. 풀이 1은 「처음 낙하 + 2 × 튀어 오른 높이의 합」 공식처럼 빨라요. 처음 한 번만 내려가고 그 뒤는 모두 왕복이라는 점이 핵심이에요.',
      bad1: '올라간 거리를 빠뜨렸어요. 튀어 오른 만큼 다시 내려오니 올라간 거리의 합 ${up.text}도 더해야 해요.',
      bad2: '튀어 오른 높이는 올라갈 때와 내려올 때 두 번 지나가요. 한 번만 더해서 틀렸어요.',
      trigger: '움직인 거리는 「내려간 길의 합 + 올라간 길의 합」으로 나눠 각각 등비급수로 세워요.');
}

ElemAdvancedItem h3SeqLimLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Circle(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder h3SeqLimLadder = ElemAdvancedLadder(
  unitId: 'h3-seqlim',
  treeId: '고3-수열극한-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '수열의 극한 ㄱ·ㄴ·ㄷ · {aₙ/n}으로 바꿔 쓰기 · 풀이 비교(근호 차)',
      summary: '극한의 성질과 수렴 조건을 ㄱ·ㄴ·ㄷ으로 판단하고, 아는 극한이 나오도록 식을 나누고, 근호 차의 극한을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 수열의 극한', '{aₙ/n}의 극한으로 바꿔 쓰기', '풀이 1 vs 풀이 2 근호 차의 극한'],
      seconds: 80,
      gen: tidyAdv(h3SeqLimLv2),
      guideSource: h3SeqLimGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '급수 · 등비급수 ㄱ·ㄴ·ㄷ · 극한으로 정의된 함수의 연속 · 풀이 비교(부분분수)',
      summary: '수열과 급수의 수렴 조건을 견줘 판단하고, x^{2n}이 든 함수가 연속이 되는 조건을 세우고, 두 칸 떨어진 부분분수 급수를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 급수 · 등비급수', '극한으로 정의된 함수의 연속', '풀이 1 vs 풀이 2 부분분수 급수'],
      seconds: 100,
      gen: tidyAdv(h3SeqLimLv3),
      guideSource: h3SeqLimGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '극한으로 정의된 함수 ㄱ·ㄴ·ㄷ · 되풀이한 도형의 넓이 · 풀이 비교(공 튀기기)',
      summary: '극한으로 정의된 함수의 값 · 극한 · 연속을 함께 판단하고, 원과 정사각형을 한없이 그린 넓이의 합을 구하고, 공이 움직인 거리를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 극한으로 정의된 함수', '원과 정사각형을 되풀이한 넓이의 합', '풀이 1 vs 풀이 2 움직인 거리'],
      seconds: 120,
      gen: tidyAdv(h3SeqLimLv4),
      guideSource: h3SeqLimGuideLv4,
    ),
  ],
);
