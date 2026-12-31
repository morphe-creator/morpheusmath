/// 고1 「다항식」 고난도 심화 사다리 Lv 2~4 (01권 01~07번).
///
/// - Lv 2 응용: 두 몫의 차와 계수 역추적(03), 공통 이차인수와 두 식의 차(06)
/// - Lv 3 심화 Lv1: 사차다항식의 대칭축과 계수 비교(01), 두 이차 제수와 사차 나머지정리(02), 두 중근 인수 조건과 삼차다항식(05)
/// - Lv 4 심화 Lv2: 서로 다른 네 정수근의 부호·약수 분류(04), 기본대칭식과 순환 유리식의 값(07)
///
/// 모든 변형문제는 SymPy로 유일성·정답·경계 조건을 교차 검산했다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_coaching.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

typedef _Q = (String prompt, String answer, List<String> choices, String explain);

ElemAdvancedItem _pick(Random r, List<_Q> bank) {
  final q = bank[r.nextInt(bank.length)];
  return ElemAdvancedItem(
    ElemProblem(
      prompt: q.$1,
      answer: q.$2,
      choices: q.$3,
      explanation: q.$4,
    ),
  );
}

// ───────────────────────── Lv 2 응용 ─────────────────────────

const _t03Bank = <_Q>[
  (
    '최고차항의 계수가 1인 사차다항식 P(x)를 x − 1로 나눈 몫을 Q(x), x + 1로 나눈 몫을 R(x)라 하자. Q(x) − R(x) = 2x² − 4x + 8이고 P(1) = 8, P(2) = 20일 때, P(0)의 값은?',
    '4',
    ['2', '4', '6', '8', '−4'],
    'P(x) = x⁴ + ax³ + bx² + cx + d로 두면 Q(x) − R(x) = 2x² + 2ax + (2b + 2)예요. 계수를 비교하면 a = −2, b = 3이고, P(1) = 8에서 c + d = 6, P(2) = 20에서 2c + d = 8이므로 c = 2, d = 4예요. 따라서 P(0) = 4예요.',
  ),
  (
    '최고차항의 계수가 1인 사차다항식 P(x)를 x − 1로 나눈 몫을 Q(x), x + 1로 나눈 몫을 R(x)라 하자. Q(x) − R(x) = 2x² + 2x − 2이고 P(1) = 8, P(2) = 27일 때, P(0)의 값은?',
    '5',
    ['3', '5', '7', '−5', '2'],
    'Q(x) − R(x) = 2x² + 2ax + (2b + 2)에서 2a = 2, 2b + 2 = −2이므로 a = 1, b = −2예요. P(1) = 8에서 c + d = 8, P(2) = 27에서 2c + d = 11이므로 c = 3, d = 5예요. 따라서 P(0) = 5예요.',
  ),
  (
    '최고차항의 계수가 1인 사차다항식 P(x)를 x − 1로 나눈 몫을 Q(x), x + 1로 나눈 몫을 R(x)라 하자. Q(x) − R(x) = 2x² − 6x + 6이고 P(1) = 5, P(2) = 4일 때, P(0)의 값은?',
    '6',
    ['4', '5', '6', '8', '−6'],
    '2a = −6, 2b + 2 = 6에서 a = −3, b = 2예요. P(1) = 5에서 c + d = 5, P(2) = 4에서 2c + d = 4이므로 c = −1, d = 6이에요. 따라서 P(0) = 6이에요.',
  ),
  (
    '최고차항의 계수가 1인 사차다항식 P(x)를 x − 1로 나눈 몫을 Q(x), x + 1로 나눈 몫을 R(x)라 하자. Q(x) − R(x) = 2x² + 4x + 4이고 P(1) = 3, P(2) = 31일 때, P(0)의 값은?',
    '3',
    ['−1', '1', '3', '5', '7'],
    '2a = 4, 2b + 2 = 4에서 a = 2, b = 1이에요. P(1) = 3에서 c + d = −1, P(2) = 31에서 2c + d = −5이므로 c = −4, d = 3이에요. 따라서 P(0) = 3이에요.',
  ),
  (
    '최고차항의 계수가 1인 사차다항식 P(x)를 x − 1로 나눈 몫을 Q(x), x + 1로 나눈 몫을 R(x)라 하자. Q(x) − R(x) = 2x² − 2x − 4이고 P(1) = 0, P(2) = 4일 때, P(0)의 값은?',
    '−2',
    ['−4', '−2', '0', '2', '5'],
    '2a = −2, 2b + 2 = −4에서 a = −1, b = −3이에요. P(1) = 0에서 c + d = 3, P(2) = 4에서 2c + d = 8이므로 c = 5, d = −2예요. 따라서 P(0) = −2예요.',
  ),
];

const _t06Bank = <_Q>[
  (
    '두 사차다항식 f(x) = x⁴ + ax³ + bx² − 9, g(x) = x⁴ + ax³ + (b − 2)x² − 4x − 3이 차수가 2인 공통인수를 가질 때, f(2)의 값은? (단, a, b는 상수)',
    '55',
    ['35', '45', '55', '65', '−55'],
    '공통 이차인수 H(x)는 f(x) − g(x) = 2x² + 4x − 6 = 2(x² + 2x − 3)을 나누므로 H(x) = x² + 2x − 3이에요. f(x) = (x² + 2x − 3)(x² + ux + v)에서 −3v = −9, 2v − 3u = 0이므로 v = 3, u = 2예요. 따라서 f(2) = (4 + 4 − 3)(4 + 4 + 3) = 55예요.',
  ),
  (
    '두 사차다항식 f(x) = x⁴ + ax³ + bx² − 8, g(x) = x⁴ + ax³ + (b − 3)x² − 3x − 2가 차수가 2인 공통인수를 가질 때, f(2)의 값은? (단, a, b는 상수)',
    '48',
    ['32', '40', '48', '56', '64'],
    'f(x) − g(x) = 3x² + 3x − 6 = 3(x² + x − 2)이므로 공통 이차인수는 H(x) = x² + x − 2예요. f(x) = (x² + x − 2)(x² + ux + v)에서 −2v = −8, v − 2u = 0이므로 v = 4, u = 2예요. 따라서 f(2) = 4 × 12 = 48이에요.',
  ),
  (
    '두 사차다항식 f(x) = x⁴ + ax³ + bx² − 9, g(x) = x⁴ + ax³ + (b − 2)x² + 4x − 3이 차수가 2인 공통인수를 가질 때, f(2)의 값은? (단, a, b는 상수)',
    '−9',
    ['−15', '−9', '−3', '9', '15'],
    'f(x) − g(x) = 2x² − 4x − 6 = 2(x² − 2x − 3)이므로 H(x) = x² − 2x − 3이에요. f(x) = (x² − 2x − 3)(x² + ux + v)에서 −3v = −9, −2v − 3u = 0이므로 v = 3, u = −2예요. 따라서 f(2) = (−3) × 3 = −9예요.',
  ),
  (
    '두 사차다항식 f(x) = x⁴ + ax³ + bx² − 4, g(x) = x⁴ + ax³ + (b − 3)x² − 9x + 2가 차수가 2인 공통인수를 가질 때, f(2)의 값은? (단, a, b는 상수)',
    '96',
    ['72', '84', '96', '108', '48'],
    'f(x) − g(x) = 3x² + 9x − 6 = 3(x² + 3x − 2)이므로 H(x) = x² + 3x − 2예요. f(x) = (x² + 3x − 2)(x² + ux + v)에서 −2v = −4, 3v − 2u = 0이므로 v = 2, u = 3이에요. 따라서 f(2) = 8 × 12 = 96이에요.',
  ),
  (
    '두 사차다항식 f(x) = x⁴ + ax³ + bx² − 4, g(x) = x⁴ + ax³ + (b − 3)x² + 3x + 2가 차수가 2인 공통인수를 가질 때, f(3)의 값은? (단, a, b는 상수)',
    '32',
    ['16', '24', '32', '40', '−32'],
    'f(x) − g(x) = 3x² − 3x − 6 = 3(x² − x − 2)이므로 H(x) = x² − x − 2예요. f(x) = (x² − x − 2)(x² + ux + v)에서 −2v = −4, −v − 2u = 0이므로 v = 2, u = −1이에요. 따라서 f(3) = 4 × 8 = 32예요.',
  ),
];

// ───────────────────────── Lv 3 심화 Lv1 ─────────────────────────

const _t01Bank = <_Q>[
  (
    '최고차항의 계수가 1인 사차다항식 P(x)가 모든 실수 x에 대하여 P(3 − x) = P(x + 1), P(x) + P(−x) = 2x⁴ + 8x² + C (C는 상수)이고 P(2) = 9일 때, P(0) + P(1) + P(4) + P(5)의 값은?',
    '−210',
    ['−210', '−180', '−155', '−120', '210'],
    'P(3 − x) = P(x + 1)은 직선 x = 2 대칭이므로 P(x) = (x − 2)⁴ + A(x − 2)² + B예요. P(x) + P(−x)의 x² 계수는 48 + 2A = 8에서 A = −20이고, P(2) = B = 9예요. 따라서 P(0) = P(4) = −55, P(1) = −10, P(5) = −90이므로 합은 −210이에요.',
  ),
  (
    '최고차항의 계수가 1인 사차다항식 P(x)가 모든 실수 x에 대하여 P(1 − x) = P(x + 1), P(x) + P(−x) = 2x⁴ − 8x² + C (C는 상수)이고 P(1) = 5일 때, P(−1) + P(0) + P(2) + P(3)의 값은?',
    '−46',
    ['−54', '−46', '−38', '−26', '46'],
    '대칭축은 x = 1이므로 P(x) = (x − 1)⁴ + A(x − 1)² + 5예요. P(x) + P(−x)의 x² 계수는 12 + 2A = −8에서 A = −10이에요. P(−1) = P(3) = −19, P(0) = P(2) = −4이므로 합은 −46이에요.',
  ),
  (
    '최고차항의 계수가 1인 사차다항식 P(x)가 모든 실수 x에 대하여 P(5 − x) = P(x + 1), P(x) + P(−x) = 2x⁴ + 60x² + C (C는 상수)이고 P(3) = 7일 때, P(1) + P(2) + P(4) + P(5)의 값은?',
    '−178',
    ['−198', '−178', '−158', '−146', '178'],
    '대칭축은 x = 3이므로 P(x) = (x − 3)⁴ + A(x − 3)² + 7이에요. P(x) + P(−x)의 x² 계수는 108 + 2A = 60에서 A = −24예요. P(1) = P(5) = −73, P(2) = P(4) = −16이므로 합은 −178이에요.',
  ),
  (
    '최고차항의 계수가 1인 사차다항식 P(x)가 모든 실수 x에 대하여 P(3 − x) = P(x + 1), P(x) + P(−x) = 2x⁴ + 20x² + C (C는 상수)이고 P(2) = 4일 때, P(0) + P(1) + P(3) + P(4)의 값은?',
    '−90',
    ['−108', '−90', '−72', '−54', '90'],
    '대칭축은 x = 2이므로 P(x) = (x − 2)⁴ + A(x − 2)² + 4예요. 48 + 2A = 20에서 A = −14예요. P(0) = P(4) = −36, P(1) = P(3) = −9이므로 합은 −90이에요.',
  ),
  (
    '최고차항의 계수가 1인 사차다항식 P(x)가 모든 실수 x에 대하여 P(−3 − x) = P(x + 1), P(x) + P(−x) = 2x⁴ − 12x² + C (C는 상수)이고 P(−1) = 6일 때, P(−3) + P(−2) + P(0) + P(1)의 값은?',
    '−62',
    ['−74', '−62', '−50', '−38', '62'],
    '대칭축은 x = −1이므로 P(x) = (x + 1)⁴ + A(x + 1)² + 6이에요. 12 + 2A = −12에서 A = −12예요. P(−3) = P(1) = −26, P(−2) = P(0) = −5이므로 합은 −62예요.',
  ),
];

const _t02Bank = <_Q>[
  (
    '다항식 P(x)를 x² + x + 1로 나눈 나머지는 3x + 2이고, x² − x + 1로 나눈 나머지는 −x이다. P(x)를 x⁴ + x² + 1로 나눈 나머지를 R(x)라 할 때, R(2)의 값은?',
    '1',
    ['−3', '−1', '1', '3', '5'],
    'x⁴ + x² + 1 = (x² + x + 1)(x² − x + 1)이므로 R(x) = ax³ + bx² + cx + d로 두어요. x² + x + 1에서 x³ ≡ 1, x² ≡ −x − 1이라 a − b + d = 2, c − b = 3이고, x² − x + 1에서 x³ ≡ −1, x² ≡ x − 1이라 −a − b + d = 0, b + c = −1이에요. 풀면 R(x) = x³ − 2x² + x − 1이므로 R(2) = 1이에요.',
  ),
  (
    '다항식 P(x)를 x² + x + 1로 나눈 나머지는 4x + 4이고, x² − x + 1로 나눈 나머지는 2x이다. P(x)를 x⁴ + x² + 1로 나눈 나머지를 R(x)라 할 때, R(2)의 값은?',
    '19',
    ['11', '15', '19', '23', '27'],
    'R(x) = ax³ + bx² + cx + d에서 c − b = 4, b + c = 2이므로 c = 3, b = −1이에요. 상수항 비교 a − b + d = 4, −a − b + d = 0에서 a = 2, d = 1이에요. R(x) = 2x³ − x² + 3x + 1이므로 R(2) = 19예요.',
  ),
  (
    '다항식 P(x)를 x² + x + 1로 나눈 나머지는 −3x + 3이고, x² − x + 1로 나눈 나머지는 −x + 1이다. P(x)를 x⁴ + x² + 1로 나눈 나머지를 R(x)라 할 때, R(2)의 값은?',
    '11',
    ['5', '8', '11', '14', '−11'],
    'c − b = −3, b + c = −1에서 c = −2, b = 1이에요. a − b + d = 3, −a − b + d = 1에서 a = 1, d = 3이에요. R(x) = x³ + x² − 2x + 3이므로 R(2) = 11이에요.',
  ),
  (
    '다항식 P(x)를 x² + x + 1로 나눈 나머지는 −x − 5이고, x² − x + 1로 나눈 나머지는 3x − 3이다. P(x)를 x⁴ + x² + 1로 나눈 나머지를 R(x)라 할 때, R(3)의 값은?',
    '−8',
    ['−14', '−8', '−2', '4', '8'],
    'c − b = −1, b + c = 3에서 c = 1, b = 2예요. a − b + d = −5, −a − b + d = −3에서 a = −1, d = −2예요. R(x) = −x³ + 2x² + x − 2이므로 R(3) = −27 + 18 + 3 − 2 = −8이에요.',
  ),
  (
    '다항식 P(x)를 x² + x + 1로 나눈 나머지는 2x + 7이고, x² − x + 1로 나눈 나머지는 −4x + 3이다. P(x)를 x⁴ + x² + 1로 나눈 나머지를 R(x)라 할 때, R(−2)의 값은?',
    '−24',
    ['−32', '−24', '−16', '−8', '24'],
    'c − b = 2, b + c = −4에서 c = −1, b = −3이에요. a − b + d = 7, −a − b + d = 3에서 a = 2, d = 2예요. R(x) = 2x³ − 3x² − x + 2이므로 R(−2) = −16 − 12 + 2 + 2 = −24예요.',
  ),
];

const _t05Bank = <_Q>[
  (
    '삼차다항식 P(x)에 대하여 P(x) − 1은 (x − 1)²으로 나누어떨어지고, P(x) + 1은 (x + 1)²으로 나누어떨어질 때, P(3)의 값은?',
    '−9',
    ['−18', '−9', '−3', '9', '18'],
    'P(x) = 1 + (x − 1)²(ax + b) = −1 + (x + 1)²(ax + c)로 두고 계수를 비교하면 b = −1, c = 1, a = −{1/2}예요. 따라서 P(x) = −{1/2}x³ + {3/2}x이고 P(3) = −{27/2} + {9/2} = −9예요.',
  ),
  (
    '삼차다항식 P(x)에 대하여 P(x) − 2는 (x − 1)²으로 나누어떨어지고, P(x) + 2는 (x + 1)²으로 나누어떨어질 때, P(2)의 값은?',
    '−2',
    ['−6', '−2', '0', '2', '6'],
    '두 인수 표현에서 계수를 비교하면 P(x) = −x³ + 3x예요. 따라서 P(2) = −8 + 6 = −2예요.',
  ),
  (
    '삼차다항식 P(x)에 대하여 P(x) − 2는 (x − 1)²으로 나누어떨어지고, P(x) + 2는 (x + 1)²으로 나누어떨어질 때, P(3)의 값은?',
    '−18',
    ['−27', '−18', '−9', '9', '18'],
    'P(x) = −x³ + 3x이므로 P(3) = −27 + 9 = −18이에요.',
  ),
  (
    '삼차다항식 P(x)에 대하여 P(x) − 4는 (x − 2)²으로 나누어떨어지고, P(x) + 4는 (x + 2)²으로 나누어떨어질 때, P(4)의 값은?',
    '−4',
    ['−12', '−4', '0', '4', '12'],
    'P(x) = 4 + (x − 2)²(ax + b) = −4 + (x + 2)²(ax + c)에서 계수를 비교하면 P(x) = −{1/4}x³ + 3x예요. 따라서 P(4) = −16 + 12 = −4예요.',
  ),
  (
    '삼차다항식 P(x)에 대하여 P(x) − 8은 (x − 2)²으로 나누어떨어지고, P(x) + 8은 (x + 2)²으로 나누어떨어질 때, P(6)의 값은?',
    '−72',
    ['−108', '−72', '−36', '36', '72'],
    'P(x) = −{1/2}x³ + 6x이므로 P(6) = −108 + 36 = −72예요.',
  ),
];

// ───────────────────────── Lv 4 심화 Lv2 ─────────────────────────

const _t04Bank = <_Q>[
  (
    '최고차항의 계수가 1이고 상수항이 16인 사차다항식 f(x)의 네 근이 모두 서로 다른 정수이고, 네 근의 합이 6일 때, f(2)의 값은?',
    '−72',
    ['−96', '−72', '−48', '48', '72'],
    '네 근의 곱이 16 > 0이고 모두 양수면 곱이 최소 64라 불가능, 모두 음수면 합이 음수라 양근 2개·음근 2개예요. 약수 쌍을 나누면 {−2, −1, 1, 8}만 합이 6이에요. 따라서 f(2) = 4 × 3 × 1 × (−6) = −72예요.',
  ),
  (
    '최고차항의 계수가 1이고 상수항이 16인 사차다항식 f(x)의 네 근이 모두 서로 다른 정수이고, 네 근의 합이 −6일 때, f(3)의 값은?',
    '88',
    ['44', '66', '88', '110', '−88'],
    '양근 2개·음근 2개에서 합이 −6이 되는 유일한 조합은 {−8, −1, 1, 2}예요. 따라서 f(3) = 11 × 4 × 2 × 1 = 88이에요.',
  ),
  (
    '최고차항의 계수가 1이고 상수항이 8인 사차다항식 f(x)의 네 근이 모두 서로 다른 정수이고, 네 근의 합이 2일 때, f(2)의 값은?',
    '−24',
    ['−36', '−24', '−12', '12', '24'],
    '곱이 8이고 서로 다른 네 정수근은 양근 2개·음근 2개여야 해요. 합이 2가 되는 유일한 조합은 {−2, −1, 1, 4}예요. 따라서 f(2) = 4 × 3 × 1 × (−2) = −24예요.',
  ),
  (
    '최고차항의 계수가 1이고 상수항이 12인 사차다항식 f(x)의 네 근이 모두 서로 다른 정수이고, 네 근의 합이 4일 때, f(2)의 값은?',
    '−48',
    ['−60', '−48', '−36', '36', '48'],
    '곱이 12인 양근 2개·음근 2개 중 합이 4가 되는 유일한 조합은 {−2, −1, 1, 6}이에요. 따라서 f(2) = 4 × 3 × 1 × (−4) = −48이에요.',
  ),
  (
    '최고차항의 계수가 1이고 상수항이 32인 사차다항식 f(x)의 네 근이 모두 서로 다른 정수이고, 네 근의 합이 14일 때, f(2)의 값은?',
    '−168',
    ['−196', '−168', '−140', '−112', '168'],
    '곱이 32인 서로 다른 네 정수근 중 합이 14가 되는 유일한 조합은 {−2, −1, 1, 16}이에요. 따라서 f(2) = 4 × 3 × 1 × (−14) = −168이에요.',
  ),
];

const _t07Bank = <_Q>[
  (
    '서로 다른 세 실수 x, y, z가 x + y + z = 3, x² + y² + z² = 7, x³ + y³ + z³ = 15를 만족시킬 때, {x/y + z} + {y/z + x} + {z/x + y}의 값은?',
    '{9/2}',
    ['{7/2}', '{9/2}', '{11/2}', '{15/2}', '3'],
    'e₁ = 3에서 e₂ = xy + yz + zx = 1, e₃ = xyz = −1이에요. {x/3 − x} = {3/3 − x} − 1이므로 3∑{1/3 − x} − 3을 계산해요. (3 − x)(3 − y)(3 − z) = 4, 두 개씩 곱의 합은 3² + 1 = 10이므로 3 × {10/4} − 3 = {9/2}예요.',
  ),
  (
    '서로 다른 세 실수 x, y, z가 x + y + z = 4, x² + y² + z² = 12, x³ + y³ + z³ = 34를 만족시킬 때, {x/y + z} + {y/z + x} + {z/x + y}의 값은?',
    '{21/5}',
    ['{17/5}', '{19/5}', '{21/5}', '{23/5}', '{36/5}'],
    'e₁ = 4, e₂ = 2, e₃ = −2예요. u = 4 − x 등으로 두면 곱은 4 × 2 − (−2) = 10, 두 개씩 곱의 합은 4² + 2 = 18이므로 4 × {18/10} − 3 = {21/5}예요.',
  ),
  (
    '서로 다른 세 실수 x, y, z가 x + y + z = 2, x² + y² + z² = 10, x³ + y³ + z³ = 23을 만족시킬 때, {x/y + z} + {y/z + x} + {z/x + y}의 값은?',
    '−{17/5}',
    ['−{19/5}', '−{17/5}', '−{13/5}', '{13/5}', '{17/5}'],
    'e₁ = 2, e₂ = −3, e₃ = −1이에요. 곱은 2(−3) − (−1) = −5, 두 개씩 곱의 합은 2² + (−3) = 1이므로 2 × {1/−5} − 3 = −{17/5}예요.',
  ),
  (
    '서로 다른 세 실수 x, y, z가 x + y + z = 5, x² + y² + z² = 17, x³ + y³ + z³ = 59를 만족시킬 때, {x/y + z} + {y/z + x} + {z/x + y}의 값은?',
    '{79/22}',
    ['{71/22}', '{75/22}', '{79/22}', '{83/22}', '{145/22}'],
    'e₁ = 5, e₂ = 4, e₃ = −2예요. 곱은 5 × 4 − (−2) = 22, 두 개씩 곱의 합은 5² + 4 = 29이므로 5 × {29/22} − 3 = {79/22}예요.',
  ),
  (
    '서로 다른 세 실수 x, y, z가 x + y + z = 3, x² + y² + z² = 13, x³ + y³ + z³ = 39를 만족시킬 때, {x/y + z} + {y/z + x} + {z/x + y}의 값은?',
    '−{33/4}',
    ['−{35/4}', '−{33/4}', '−{29/4}', '−{21/4}', '{33/4}'],
    'e₁ = 3, e₂ = −2, e₃ = −2예요. 곱은 3(−2) − (−2) = −4, 두 개씩 곱의 합은 3² + (−2) = 7이므로 3 × {7/−4} − 3 = −{33/4}예요.',
  ),
];

// ───────────────────────── 단계별 유추 코칭 대본 (7유형) ─────────────────────────

const _coach03 = ElemCoachingScript(
  typeId: 'h1_poly_hd_03',
  problemTitle: '두 몫의 차와 계수 역추적',
  representativeProblem:
      '최고차항의 계수가 1인 사차다항식 P(x)에 대하여 Q(x)는 P(x)를 x − 1로 나눈 몫, R(x)는 P(x)를 x + 1로 나눈 몫이다.\n(가) Q(x) − R(x) = 2x² − 4x + 8\n(나) P(1) = 8, P(2) = 20\n일 때, P(0)의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 식 세우기 방향 잡기',
      horongPrompt: 'P(x)는 최고차항 계수가 1인 사차식이야. Q(x) − R(x)가 이차식으로 주어졌는데, 가장 먼저 무엇을 문자로 놓는 게 좋을까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'P(x) = x⁴ + ax³ + bx² + cx + d로 두고 두 몫 Q(x), R(x)를 직접 나타낸다.',
          feedback: '정확해! x − 1과 x + 1로 나눈 몫은 조립제법으로 바로 계수가 나오고, 빼면 x³ 항이 깔끔하게 사라져!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'Q(x)와 R(x)를 각각 문자가 4개인 삼차식으로 따로 놓는다.',
          feedback: '미지수가 8개나 늘어나서 식이 너무 복잡해져. 원래 식 P(x) 하나만 미지수 4개로 잡으면 두 몫이 한 번에 묶여!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'P(x) = x⁴ + ax³ + bx² + cx + d로 두면 Q(x), R(x)가 모두 a, b, c로 표현된다.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 두 몫의 차에서 살아남는 계수 찾기',
      horongPrompt: '조립제법으로 구하면 Q(x) = x³ + (a + 1)x² + (a + b + 1)x + (a + b + c + 1), R(x) = x³ + (a − 1)x² + (b − a + 1)x + (c − b + a − 1)이야. Q(x) − R(x)를 계산하면 어떻게 될까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '2x² + 2ax + (2b + 2)로, a와 b가 바로 드러난다.',
          feedback: '딱 맞았어! x³과 c 항이 모두 지워져서 Q(x) − R(x)만으로 a와 b를 즉시 확정할 수 있어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '2x² + 2bx + 2c가 되어 c가 먼저 결정된다.',
          feedback: 'x + 1로 나눌 때는 부호가 번갈아 바뀌어서 상수항 쪽 c는 같은 부호라 빼면 사라져! 계수 부호를 다시 비교해 봐.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'Q(x) − R(x) = 2x² + 2ax + (2b + 2) = 2x² − 4x + 8 → a = −2, b = 3.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 남은 조건 (나) 연결하기',
      horongPrompt: '이제 P(x) = x⁴ − 2x³ + 3x² + cx + d까지 줄어들었어. 남은 미지수 c, d는 어떻게 구할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'P(1) = 8과 P(2) = 20을 대입해 c, d의 연립방정식을 푼다.',
          feedback: '완벽해! c + d = 6과 2c + d = 8을 빼면 c = 2, d = 4가 한 번에 나와.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'P(1) = 8이니까 Q(1) = 8이라고 놓고 푼다.',
          feedback: '조심! P(x) = (x − 1)Q(x) + P(1)에서 8은 몫 Q(1)이 아니라 나머지 P(1)이야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'c + d = 6, 2c + d = 8 → c = 2, d = 4.',
    ),
    ElemCoachingStep(
      title: 'Step 4. P(0) 마무리하기',
      horongPrompt: 'P(x) = x⁴ − 2x³ + 3x² + 2x + 4가 완성됐어. 구하는 값 P(0)은 얼마일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'P(0) = d = 4',
          feedback: '정확해! x = 0을 넣으면 상수항 d만 남으니 답은 4야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'P(0) = c + d = 6',
          feedback: 'c + d는 x = 1을 넣었을 때 일차항 이하의 합이야. P(0)은 오직 상수항 d만 남겨야 해!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'P(0) = d = 4 (검산: Q − R = 2x² − 4x + 8 일치).',
    ),
  ],
  finalSummary: '일차식으로 나눈 두 몫의 차가 주어지면 P(x)의 계수로 두 몫을 직접 표현해 빼 보자. 최고차항과 일부 계수가 지워지면서 앞 계수부터 도미노처럼 풀린다.',
);

const _coach06 = ElemCoachingScript(
  typeId: 'h1_poly_hd_06',
  problemTitle: '공통 이차인수와 두 식의 차',
  representativeProblem:
      '두 사차다항식 f(x) = x⁴ + ax³ + bx² − 9, g(x) = x⁴ + ax³ + (b − 2)x² − 4x − 3이 차수가 2인 공통인수를 가질 때, f(2)의 값을 구하시오. (단, a, b는 상수)',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 공통인수를 끌어내는 첫 단서',
      horongPrompt: 'f(x)와 g(x) 모두 미지수 a, b가 들어 있는데, 사차항과 삼차항 계수가 똑같아! 공통인수 H(x)를 먼저 찾으려면 두 식을 어떻게 해야 할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '두 식을 빼서 f(x) − g(x)를 구한다.',
          feedback: '정확해! H(x)가 f(x)와 g(x)를 모두 나누면 그 차 f(x) − g(x)도 반드시 나누어떨어져. 게다가 a, b가 한 번에 사라져!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'f(x) = 0의 근의 공식을 바로 적용한다.',
          feedback: 'a, b를 모르는 사차식은 바로 인수분해할 수 없어. 먼저 공통인수가 두 식의 차를 나눈다는 성질로 a, b를 없애야 해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '공통인수 H(x)는 f(x) − g(x) = 2x² + 4x − 6도 나눈다.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 공통 이차인수 H(x) 확정하기',
      horongPrompt: 'f(x) − g(x) = 2x² + 4x − 6 = 2(x² + 2x − 3)이 나왔어. 차수가 2인 공통인수 H(x)는 어떻게 정하면 깔끔할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '최고차항 계수를 1로 맞춰 H(x) = x² + 2x − 3으로 둔다.',
          feedback: '좋아! 차수가 2인 식이 이차식 2(x² + 2x − 3)을 나누려면 상수배 차이뿐이니 최고차항 계수 1로 정규화하면 돼.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '일차인수 x − 1만 공통인수로 잡는다.',
          feedback: '문제에서 공통인수의 차수가 2라고 했어! 이차식 전체 x² + 2x − 3을 그대로 써야 해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'H(x) = x² + 2x − 3 = (x − 1)(x + 3).',
    ),
    ElemCoachingStep(
      title: 'Step 3. f(x)의 숨은 조건 읽기',
      horongPrompt: 'f(x) = (x² + 2x − 3)(x² + ux + v)로 놓았어. f(x) = x⁴ + ax³ + bx² − 9에서 u, v를 바로 결정해 주는 두 항은 무엇일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '상수항(−9)과 일차항 계수가 0이라는 조건!',
          feedback: '핵심을 딱 짚었어! −3v = −9에서 v = 3, 일차항 2v − 3u = 0에서 u = 2가 바로 나와!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '삼차항 계수 a와 이차항 계수 b를 먼저 비교한다.',
          feedback: 'a, b는 아직 모르는 값이라 먼저 쓸 수 없어. 이미 숫자로 알려진 상수항 −9와 빠진 일차항(0·x)을 먼저 봐야 해!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '−3v = −9 → v = 3, 일차항 2v − 3u = 0 → u = 2.',
    ),
    ElemCoachingStep(
      title: 'Step 4. f(2) 빠르게 계산하기',
      horongPrompt: 'f(x) = (x² + 2x − 3)(x² + 2x + 3)이 완성됐어. f(2)는 얼마일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '(4 + 4 − 3)(4 + 4 + 3) = 5 × 11 = 55',
          feedback: '깔끔해! 전개하지 않고 인수분해된 식에 x = 2를 바로 넣으면 실수도 줄어들어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '(4 + 4 − 3) + (4 + 4 + 3) = 16',
          feedback: '두 인수를 더하는 게 아니라 곱해야 해! 5 × 11 = 55야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'f(2) = 5 × 11 = 55.',
    ),
  ],
  finalSummary: '두 다항식의 공통인수는 두 식의 차도 나눈다. 차에서 공통인수 H(x)를 먼저 확정하고, 원식에서 알려진 항(상수항·0인 일차항)으로 나머지 인수를 결정하자.',
);

const _coach01 = ElemCoachingScript(
  typeId: 'h1_poly_hd_01',
  problemTitle: '사차다항식의 대칭축과 계수 비교',
  representativeProblem:
      '최고차항의 계수가 1인 사차다항식 P(x)가 다음 조건을 만족시킨다.\n(가) 모든 실수 x에 대하여 P(3 − x) = P(x + 1)\n(나) 모든 실수 x에 대하여 P(x) + P(−x) = 2x⁴ + 8x² + C (단, C는 상수)\n(다) P(2) = 9\nP(0) + P(1) + P(4) + P(5)의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 조건 (가)에서 대칭축 읽어내기',
      horongPrompt: '(가) P(3 − x) = P(x + 1)은 P(x)의 그래프가 어떤 직선에 대해 대칭이라는 뜻일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '직선 x = 2 대칭 (두 입력 3 − x와 x + 1의 평균이 2)',
          feedback: '정확해! x + 1 = t로 두면 3 − x = 4 − t라서 P(4 − t) = P(t), 즉 x = 2 대칭이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'y축(x = 0) 대칭인 우함수',
          feedback: '우함수는 P(−x) = P(x)일 때야! 여기선 (3 − x) + (x + 1) = 4이므로 가운데 축이 x = 2로 옮겨져 있어.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'P(3 − x) = P(x + 1) ⇒ 직선 x = 2 대칭.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 대칭축을 반영한 사차식 형태 잡기',
      horongPrompt: '최고차항 계수가 1이고 x = 2에 대칭인 사차다항식 P(x)는 어떤 꼴로 놓으면 미지수가 가장 적을까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'P(x) = (x − 2)⁴ + A(x − 2)² + B',
          feedback: '완벽해! (x − 2)의 짝수 거듭제곱만 남기면 미지수가 4개에서 단 2개(A, B)로 줄어들어!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'P(x) = x⁴ + Ax² + B',
          feedback: '이건 x = 0 대칭(우함수) 식이야. 축이 x = 2이므로 반드시 (x − 2)로 평행이동해서 써야 해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'P(x) = (x − 2)⁴ + A(x − 2)² + B (미지수 2개로 압축).',
    ),
    ElemCoachingStep(
      title: 'Step 3. 조건 (나)에서 C를 신경 쓰지 않고 A 구하기',
      horongPrompt: 'P(x) + P(−x) = {(x − 2)⁴ + (x + 2)⁴} + A{(x − 2)² + (x + 2)²} + 2B = 2x⁴ + (48 + 2A)x² + (상수)야. 조건 (나)의 2x⁴ + 8x² + C와 비교할 때 어느 항만 보면 될까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'x²의 계수만 비교해 48 + 2A = 8 → A = −20을 구한다.',
          feedback: '정확해! C는 모르는 상수니까 신경 쓸 필요 없이 x² 계수만으로 A = −20이 바로 나와.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '먼저 상수 C의 값을 0으로 가정하고 B를 구한다.',
          feedback: 'C는 임의의 상수지 0이 아니야! B는 조건 (다) P(2) = 9에서 바로 B = 9로 나오니 C를 건드리지 마.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '48 + 2A = 8 → A = −20, 그리고 P(2) = B = 9.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 대칭성으로 함숫값 네 개 합치기',
      horongPrompt: 'P(x) = (x − 2)⁴ − 20(x − 2)² + 9야. x = 0, 1, 4, 5를 대입할 때 x = 2 대칭을 쓰면 P(4) = P(0) = −55, P(1) = −10, P(5) = −90이야. 네 값의 합은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '−55 − 10 − 55 − 90 = −210',
          feedback: '완벽해! 대칭축을 잡으면 식 세우기부터 마지막 대입까지 계산량이 절반으로 줄어들어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '−55 − 10 − 90 = −155',
          feedback: 'P(0)과 P(4)가 같더라도 합에서는 둘 다 더해야 해! −55를 두 번 더해 −210이야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'P(0) + P(1) + P(4) + P(5) = −55 − 10 − 55 − 90 = −210.',
    ),
  ],
  finalSummary: 'P(a − x) = P(x + b)는 평균 x = {a + b/2} 대칭이다. (x − c)의 짝수 차수만으로 식을 줄인 뒤, 모르는 상수 C는 피하고 필요한 차수의 계수만 비교하자.',
);

const _coach02 = ElemCoachingScript(
  typeId: 'h1_poly_hd_02',
  problemTitle: '두 이차 제수와 사차 나머지정리',
  representativeProblem:
      '다항식 P(x)를 x² + x + 1로 나눈 나머지는 3x + 2이고, x² − x + 1로 나눈 나머지는 −x이다. P(x)를 x⁴ + x² + 1로 나눈 나머지를 R(x)라 할 때, R(2)의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 사차 제수와 두 이차 제수의 관계 보기',
      horongPrompt: '세 식 x² + x + 1, x² − x + 1, x⁴ + x² + 1 사이에 어떤 곱셈 관계가 숨어 있을까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '(x² + x + 1)(x² − x + 1) = x⁴ + x² + 1이다.',
          feedback: '정확해! (x² + 1)² − x² 합차 공식이야. 그래서 R(x)를 각 이차식으로 나눈 나머지가 P(x)의 나머지와 똑같아져!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '두 이차식을 더하면 x⁴ + x² + 1이 된다.',
          feedback: '더하면 2x² + 2가 돼. 곱해야 (x² + 1)² − x² = x⁴ + x² + 1이 나와!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'x⁴ + x² + 1 = (x² + x + 1)(x² − x + 1), R(x)는 3차 이하 다항식.',
    ),
    ElemCoachingStep(
      title: 'Step 2. x² + x + 1로 나눈 나머지 줄이기',
      horongPrompt: 'R(x) = ax³ + bx² + cx + d라 하자. x² + x + 1 = 0일 때 x² = −x − 1이고 x³ = 1이야. R(x)를 일차식으로 줄이면?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'a + b(−x − 1) + cx + d = (c − b)x + (a − b + d)',
          feedback: '아주 깔끔해! 이것이 3x + 2와 같으므로 c − b = 3, a − b + d = 2를 얻어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '−a + b(−x − 1) + cx + d',
          feedback: '부호 주의! (x − 1)(x² + x + 1) = x³ − 1이므로 x² + x + 1에서는 x³ ≡ +1이야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'mod (x² + x + 1): x³ ≡ 1 → c − b = 3, a − b + d = 2.',
    ),
    ElemCoachingStep(
      title: 'Step 3. x² − x + 1의 부호 함정 피하기',
      horongPrompt: '이번엔 x² − x + 1이야. x² = x − 1일 때 x³은 +1일까, −1일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '(x + 1)(x² − x + 1) = x³ + 1이므로 x³ ≡ −1이다.',
          feedback: '정확해! 그래서 R(x) ≡ (b + c)x + (−a − b + d) = −x가 되어 b + c = −1, −a − b + d = 0이 나와.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '앞과 똑같이 x³ ≡ +1이다.',
          feedback: '제일 많이 틀리는 함정이야! x² − x + 1에 x + 1을 곱하면 x³ + 1이므로 x³ = −1로 부호가 뒤집혀.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'mod (x² − x + 1): x³ ≡ −1 → b + c = −1, −a − b + d = 0.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 연립방정식 풀고 R(2) 구하기',
      horongPrompt: 'c − b = 3과 b + c = −1에서 b = −2, c = 1이야. 이를 넣으면 a + d = 0, −a + d = −2이므로 a = 1, d = −1이야. R(2)의 값은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'R(2) = 8 − 8 + 2 − 1 = 1',
          feedback: '완벽해! P(x) 자체는 몰라도 사차 제수로 나눈 나머지 R(x)는 유일하게 정해져.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'R(2) = 8 + 8 + 2 − 1 = 17',
          feedback: 'b = −2이므로 −2x² 항에 x = 2를 넣으면 −8이야. 부호를 다시 확인해 봐!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'R(x) = x³ − 2x² + x − 1 → R(2) = 1.',
    ),
  ],
  finalSummary: 'x⁴ + x² + 1 = (x² + x + 1)(x² − x + 1)처럼 인수분해되면, R(x)에 각 이차식의 차수 내리기(x³ ≡ +1 vs x³ ≡ −1)를 적용해 계수 4개를 연립으로 풀자.',
);

const _coach05 = ElemCoachingScript(
  typeId: 'h1_poly_hd_05',
  problemTitle: '두 중근 인수 조건과 삼차다항식',
  representativeProblem:
      '삼차다항식 P(x)가 다음 두 조건을 만족시킨다.\n(가) P(x) − 1은 (x − 1)²으로 나누어떨어진다.\n(나) P(x) + 1은 (x + 1)²으로 나누어떨어진다.\nP(3)의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 두 인수 표현을 같은 최고차항으로 묶기',
      horongPrompt: 'P(x)는 삼차식이야. (가)에서 P(x) = 1 + (x − 1)²(ax + b)로 썼을 때, (나)의 P(x) + 1 = (x + 1)²( ? )에서 일차식의 x 계수는 어떻게 두어야 할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '같은 최고차항 계수 a를 써서 P(x) = −1 + (x + 1)²(ax + c)로 둔다.',
          feedback: '정확해! 두 식 모두 P(x)의 삼차항 계수 a를 공유하므로 문자를 하나 줄일 수 있어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '새 문자 px + q를 써서 미지수를 4개로 둔다.',
          feedback: 'p = a라는 당연한 사실을 놓치면 식이 불필요하게 길어져. 최고차항 계수는 바로 맞춰 주자!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'P(x) = 1 + (x − 1)²(ax + b) = −1 + (x + 1)²(ax + c).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 계수 비교로 b, c 먼저 확정하기',
      horongPrompt: '두 식을 전개하면 일차항은 a − 2b = a + 2c, 상수항은 b + 1 = c − 1이야. 여기서 b와 c는 얼마일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'c = −b와 c = b + 2에서 b = −1, c = 1',
          feedback: '깔끔해! a가 소거되면서 b와 c가 먼저 툭 튀어나와.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'b = 1, c = −1',
          feedback: 'b + 1 = c − 1이면 c − b = 2야! b = 1, c = −1을 넣으면 c − b = −2라 부호가 반대야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '일차항·상수항 비교 → b = −1, c = 1.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 이차항 비교로 a 구하기',
      horongPrompt: '이제 이차항 b − 2a = c + 2a에 b = −1, c = 1을 넣어 보자. a의 값은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '4a = b − c = −2이므로 a = −{1/2}',
          feedback: '정확해! 최고차항 계수가 분수라도 괜찮아, 삼차식 P(x) = −{1/2}x³ + {3/2}x가 완벽히 결정됐어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'a = −2',
          feedback: '4a = −2에서 양변을 4로 나누어야 해! a = −{1/2}이야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '4a = −2 → a = −{1/2}, P(x) = −{1/2}x³ + {3/2}x.',
    ),
    ElemCoachingStep(
      title: 'Step 4. P(3) 계산과 대칭 검산',
      horongPrompt: 'P(x) = −{1/2}x³ + {3/2}x는 홀수 차수만 있는 기함수야! P(3)의 값은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '−{27/2} + {9/2} = −9',
          feedback: '완벽해! 실제로 P(1) = 1, P(−1) = −1도 딱 맞아떨어져.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '−{27/2} − {9/2} = −18',
          feedback: '일차항 부호가 +{3/2}x야! −{27/2} + {9/2} = −9로 계산해야 해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'P(3) = −{27/2} + {9/2} = −9.',
    ),
  ],
  finalSummary: '두 중근 인수 조건이 주어지면 같은 최고차항 계수 a를 공유하는 두 인수 표현으로 세운 뒤, 상수항·일차항에서 나머지 계수 b, c를 먼저 확정하자.',
);

const _coach04 = ElemCoachingScript(
  typeId: 'h1_poly_hd_04',
  problemTitle: '서로 다른 네 정수근의 부호·약수 분류',
  representativeProblem:
      '최고차항의 계수가 1이고 상수항이 16인 사차다항식 f(x)의 네 근이 모두 서로 다른 정수이고, 네 근의 합이 6이다. f(2)의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 근의 곱과 합에서 부호 개수 좁히기',
      horongPrompt: '네 근의 곱 αβγδ = 16 > 0이고 합이 6이야. 서로 다른 네 정수근의 양수·음수 개수는 어떻게 될까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '양수 2개, 음수 2개만 가능하다.',
          feedback: '정확해! 모두 양수면 최소 곱이 1 × 2 × 4 × 8 = 64 > 16이라 불가능, 모두 음수면 합이 음수라 불가능해.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '모두 양수 4개도 가능하다.',
          feedback: '16의 서로 다른 양의 약수 4개를 제일 작게 골라도 1, 2, 4, 8이고 곱이 64라서 16을 넘어가 버려!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '곱 = 16 > 0, 합 = 6 > 0 ⇒ 양근 2개(0 < p < q) + 음근 2개(−u, −v).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 숨은 함정 확인하기 (절댓값이 같은 두 근)',
      horongPrompt: '양근 2개를 p < q, 음근 2개를 −u, −v (u < v)라 하면 pquv = 16이야. 여기서 p = u (예: 1과 −1)처럼 절댓값이 같아도 될까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '된다! 1과 −1은 부호가 다르므로 서로 다른 정수근이다.',
          feedback: '가장 중요한 함정을 피했어! 절댓값까지 달라야 한다고 착각하면 정답 조합을 놓치게 돼.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '안 된다! 네 근의 절댓값이 모두 달라야 한다.',
          feedback: '잠깐! 1과 −1은 서로 다른 수야. 부호가 다르니 절댓값이 같아도 「서로 다른 네 정수」 조건을 완벽히 만족해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '부호가 다르면 절댓값이 같아도 서로 다른 근이다(−1과 1 허용).',
    ),
    ElemCoachingStep(
      title: 'Step 3. (pq, uv) 경우 나누기로 유일한 조합 찾기',
      horongPrompt: 'p + q − (u + v) = 6 > 0이려면 양근 쪽 합이 더 커야 해. (pq, uv) = (8, 2)일 때 양근 후보 {1, 8} 또는 {2, 4}, 음근 절댓값 후보 {1, 2} 중 합이 6이 되는 조합은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '양근 {1, 8}(합 9), 음근 {−2, −1}(합 −3) → 네 근은 −2, −1, 1, 8',
          feedback: '딱 하나뿐이야! {2, 4}는 합이 6이라 −3을 더하면 3이 되어 탈락이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '양근 {2, 4}, 음근 {−2, −1}',
          feedback: '2 + 4 − 2 − 1 = 3이라서 근의 합 6과 맞지 않아! {1, 8}과 {−2, −1}을 확인해 봐.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '유일한 네 정수근: {−2, −1, 1, 8}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 인수분해 식에서 f(2) 구하기',
      horongPrompt: 'f(x) = (x + 2)(x + 1)(x − 1)(x − 8)이야. f(2)의 값은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '4 × 3 × 1 × (−6) = −72',
          feedback: '완벽해! 음수 부호 하나가 살아 있으므로 −72가 정확해.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '4 × 3 × 1 × 6 = 72',
          feedback: 'x − 8에 x = 2를 넣으면 −6이야! 부호를 놓치지 마.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'f(2) = 4 × 3 × 1 × (−6) = −72.',
    ),
  ],
  finalSummary: '정수근 곱·합 문제는 ① 곱의 부호와 최소 곱으로 양·음 근의 개수를 좁히고 ② 절댓값이 같은 반대 부호 근을 허용하며 ③ (pq, uv) 표로 유일한 조합을 찾자.',
);

const _coach07 = ElemCoachingScript(
  typeId: 'h1_poly_hd_07',
  problemTitle: '기본대칭식과 순환 유리식의 값',
  representativeProblem:
      '서로 다른 세 실수 x, y, z가 다음을 만족시킨다.\n(가) x + y + z = 3\n(나) x² + y² + z² = 7\n(다) x³ + y³ + z³ = 15\n{x/y + z} + {y/z + x} + {z/x + y}의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 기본대칭식 e₁, e₂, e₃ 구하기',
      horongPrompt: 'e₁ = x + y + z = 3이야. (나) x² + y² + z² = e₁² − 2e₂ = 7과 (다) x³ + y³ + z³ = e₁³ − 3e₁e₂ + 3e₃ = 15에서 e₂, e₃는 얼마일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'e₂ = 1, e₃ = −1',
          feedback: '정확해! 9 − 2e₂ = 7에서 e₂ = 1, 27 − 9 + 3e₃ = 15에서 e₃ = −1이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'e₂ = 1, e₃ = 1',
          feedback: '27 − 9 + 3e₃ = 15이면 18 + 3e₃ = 15라서 3e₃ = −3, 즉 e₃ = −1이야!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'e₁ = 3, e₂ = xy + yz + zx = 1, e₃ = xyz = −1.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 유리식을 한 문자로 깔끔하게 변형하기',
      horongPrompt: '분모 y + z가 3 − x라는 걸 이용하면 {x/y + z} = {x/3 − x}야. 분자의 x를 없애려면 어떻게 쪼개는 게 가장 편할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '{x/3 − x} = {3/3 − x} − 1로 바꾸어 ∑{1/3 − x}만 구한다.',
          feedback: '아주 훌륭해! 분자가 상수 3으로 고정되니 통분 계산이 엄청 간단해져.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'x, y, z의 근호 값을 직접 구해 유리화해서 더한다.',
          feedback: 't = 1, 1 ± √{2}를 직접 넣어도 답은 나오지만 계산 실수가 나기 쉬워. 기본대칭식 변형이 훨씬 빠르고 안전해!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '∑{x/y + z} = 3∑{1/3 − x} − 3.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 세 수 3 − x, 3 − y, 3 − z의 곱과 쌍의 곱의 합',
      horongPrompt: 'u₁ = 3 − x, u₂ = 3 − y, u₃ = 3 − z라 하자. P(t) = (t − x)(t − y)(t − z) = t³ − 3t² + t + 1을 쓰면 u₁u₂u₃ = P(3) = 4야. 그럼 u₁u₂ + u₂u₃ + u₃u₁은 얼마일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '27 − 3 × 6 + 1 = 10 (일반적으로 e₁² + e₂ = 9 + 1 = 10)',
          feedback: '정확해! (3 − x)(3 − y) 등을 다 더하면 3·3² − 2·3(x + y + z) + e₂ = e₁² + e₂ = 10이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '27 − 3 × 3 + 1 = 19',
          feedback: '(x + y) + (y + z) + (z + x) = 2(x + y + z) = 6이야! 2배를 빠뜨리면 안 돼.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'u₁u₂u₃ = 4, u₁u₂ + u₂u₃ + u₃u₁ = 10 → ∑{1/3 − x} = {10/4} = {5/2}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 최종 답 계산하기',
      horongPrompt: '이제 3∑{1/3 − x} − 3에 {5/2}를 넣으면 답은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '3 × {5/2} − 3 = {9/2}',
          feedback: '완벽해! 마지막 −3을 잊지 않고 챙겼어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '3 × {5/2} = {15/2}',
          feedback: 'Step 2에서 쪼갤 때 생긴 −1이 세 항에 있어 총 −3을 빼 주어야 해!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '3 × {5/2} − 3 = {9/2}.',
    ),
  ],
  finalSummary: '세 변수 대칭 유리식은 ① e₁, e₂, e₃를 먼저 구하고 ② y + z = e₁ − x로 분자를 상수화한 뒤 ③ u = e₁ − x의 곱(e₁e₂ − e₃)과 쌍곱합(e₁² + e₂)으로 한 번에 끝내자.',
);

// ───────────────────────── 사다리 및 학습 플랜 등록 ─────────────────────────

final ElemAdvancedLadder h1PolynomialLadder = ElemAdvancedLadder(
  unitId: 'h1-polynomial',
  treeId: '고1-다항식-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '몫의 차 역추적 · 공통 이차인수',
      summary: '두 몫의 차와 두 다항식의 차를 이용해 미정계수를 체계적으로 결정해요.',
      typeTitles: const [
        '두 몫의 차와 계수 역추적',
        '공통 이차인수와 두 식의 차',
      ],
      seconds: 90,
      gen: (r, index) => switch (index % 2) {
        0 => _pick(r, _t03Bank),
        _ => _pick(r, _t06Bank),
      },
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '대칭축 · 사차 나머지정리 · 두 중근 인수',
      summary: '대칭 조건, 사차 제수 합동식, 중근 인수정리를 결합해 다항식을 확정해요.',
      typeTitles: const [
        '사차다항식의 대칭축과 계수 비교',
        '두 이차 제수와 사차 나머지정리',
        '두 중근 인수 조건과 삼차다항식',
      ],
      seconds: 120,
      gen: (r, index) => switch (index % 3) {
        0 => _pick(r, _t01Bank),
        1 => _pick(r, _t02Bank),
        _ => _pick(r, _t05Bank),
      },
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '정수근 부호 분류 · 기본대칭식 유리식',
      summary: '약수·부호 경우 분류와 세 변수 대칭식 변형으로 고난도 추론 문항을 풀어요.',
      typeTitles: const [
        '서로 다른 네 정수근의 부호·약수 분류',
        '기본대칭식과 순환 유리식의 값',
      ],
      seconds: 150,
      gen: (r, index) => switch (index % 2) {
        0 => _pick(r, _t04Bank),
        _ => _pick(r, _t07Bank),
      },
    ),
  ],
);

/// [ElemAdvancedStudyCatalog]에서 연결하는 고1 다항식 유형별 코칭·문제풀이 플랜.
List<ElemAdvancedTypePlan>? h1PolynomialStudyPlans(ElemAdvancedStep step) {
  return switch (step.level.number) {
    2 => const [
      ElemAdvancedTypePlan([0], [], coaching: _coach03),
      ElemAdvancedTypePlan([1], [], coaching: _coach06),
    ],
    3 => const [
      ElemAdvancedTypePlan([0], [], coaching: _coach01),
      ElemAdvancedTypePlan([1], [], coaching: _coach02),
      ElemAdvancedTypePlan([2], [], coaching: _coach05),
    ],
    4 => const [
      ElemAdvancedTypePlan([0], [], coaching: _coach04),
      ElemAdvancedTypePlan([1], [], coaching: _coach07),
    ],
    _ => null,
  };
}
