/// 고1 「방정식과 부등식」 고난도 심화 사다리 Lv 2~5 (01권 08~15번).
///
/// - Lv 2 응용: 완전제곱 정수근과 부호가 다른 두 근(09)
/// - Lv 3 심화 Lv1: 복소수의 음의 실수 조건과 켤레 차수 내리기(08), 이차방정식 근의 분리와 경계값 제외(10), 포물선과 직선 교점의 수직 조건(12)
/// - Lv 4 심화 Lv2: 이중 절댓값 우함수 그래프와 실근의 개수(11), 역수형 사차방정식 치환과 치역 경계(13)
/// - Lv 5 최상위: 대칭 연립방정식과 네 실수해의 존재 조건(14), 두 이차방정식의 서로 다른 네 정수근 추론(15)
///
/// 모든 변형문제는 SymPy로 유일성·정답·경계 조건을 교차 검산했다.
library;

import 'dart:math';

import 'h1_inequality_hard_addon.dart';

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

const _t09Bank = <_Q>[
  (
    '자연수 k에 대하여 x에 대한 이차방정식 x² − 2kx + k² − 9k = 0의 두 근 α, β가 서로 부호가 다른 정수일 때, 가능한 모든 k에 대하여 α² + β²의 값의 합은?',
    '124',
    ['104', '124', '144', '20', '324'],
    '(x − k)² = 9k이므로 두 근은 k ± √{9k}예요. 정수근이려면 k가 완전제곱수여야 하고, 부호가 다르려면 αβ = k(k − 9) < 0에서 0 < k < 9예요. 가능한 k는 1, 4뿐이고, 각각 α² + β² = 20, 104이므로 합은 124예요.',
  ),
  (
    '자연수 k에 대하여 x에 대한 이차방정식 x² − 2kx + k² − 16k = 0의 두 근 α, β가 서로 부호가 다른 정수일 때, 가능한 모든 k에 대하여 α² + β²의 값의 합은?',
    '644',
    ['450', '544', '644', '744', '194'],
    '(x − k)² = 16k이고 αβ = k(k − 16) < 0에서 0 < k < 16인 완전제곱수 k = 1, 4, 9예요. 각 경우 α² + β² = 34, 160, 450이므로 합은 644예요.',
  ),
  (
    '자연수 k에 대하여 x에 대한 이차방정식 x² − 2kx + k² − 25k = 0의 두 근이 서로 부호가 다른 정수일 때, 가능한 모든 자연수 k의 값의 합은?',
    '30',
    ['14', '25', '30', '55', '20'],
    '(x − k)² = 25k에서 k가 완전제곱수이고, αβ = k(k − 25) < 0에서 0 < k < 25예요. 따라서 k = 1, 4, 9, 16이고 합은 30이에요.',
  ),
  (
    '자연수 k에 대하여 x에 대한 이차방정식 x² − 2kx + k² − 16k = 0의 두 근이 서로 부호가 다른 정수일 때, 가능한 모든 자연수 k의 값의 합은?',
    '14',
    ['5', '10', '14', '30', '16'],
    'k가 완전제곱수이면서 0 < k < 16이어야 하므로 k = 1, 4, 9예요. 따라서 합은 1 + 4 + 9 = 14예요.',
  ),
  (
    '자연수 k에 대하여 x에 대한 이차방정식 x² − 2kx + k² − 25k = 0의 두 근 α, β가 서로 부호가 다른 정수일 때, 가능한 모든 k에 대하여 α² + β²의 값의 합은?',
    '2208',
    ['1312', '1808', '2208', '2408', '896'],
    '가능한 k는 1, 4, 9, 16이에요. 각각 α² + β² = 2k² + 50k이므로 52 + 232 + 612 + 1312 = 2208이에요.',
  ),
];

// ───────────────────────── Lv 3 심화 Lv1 ─────────────────────────

const _t08Bank = <_Q>[
  (
    '복소수 z와 그 켤레복소수 z̄가 z·z̄ = 4를 만족시키고, z² + z̄가 음의 실수일 때, z³ + z̄³의 값은?',
    '−11',
    ['−15', '−11', '−8', '11', '16'],
    'z = a + bi(a, b는 실수)라 하면 a² + b² = 4이고 z² + z̄의 허수부 b(2a − 1) = 0이에요. b = 0이면 z = ±2로 z² + z̄가 양수가 되어 탈락하고, a = {1/2}일 때 z² + z̄ = −3 < 0이 성립해요. z³ = −3z − z·z̄ = −3z − 4이므로 z³ + z̄³ = −3(z + z̄) − 8 = −3(1) − 8 = −11이에요.',
  ),
  (
    '복소수 z와 그 켤레복소수 z̄가 z·z̄ = 9를 만족시키고, z² + z̄가 음의 실수일 때, z³ + z̄³의 값은?',
    '−26',
    ['−34', '−26', '−18', '−8', '26'],
    'b = 0이면 z = ±3으로 z² + z̄ > 0이라 탈락해요. a = {1/2}이면 z² + z̄ = −8 < 0이고 z + z̄ = 1이에요. z³ + z̄³ = −8(z + z̄) − 2(9) = −8 − 18 = −26이에요.',
  ),
  (
    '복소수 z와 그 켤레복소수 z̄가 z·z̄ = 9를 만족시키고, z² + 2z̄가 음의 실수일 때, z³ + z̄³의 값은?',
    '−46',
    ['−54', '−46', '−36', '−26', '46'],
    '허수부 2b(a − 1) = 0에서 b = 0은 양수가 되어 탈락하고 a = 1이에요. 이때 z² + 2z̄ = −5 < 0이고 z + z̄ = 2예요. z³ = −5z − 2z·z̄ = −5z − 18이므로 z³ + z̄³ = −5(2) − 36 = −46이에요.',
  ),
  (
    '복소수 z와 그 켤레복소수 z̄가 z·z̄ = 16을 만족시키고, z² + z̄가 음의 실수일 때, z³ + z̄³의 값은?',
    '−47',
    ['−63', '−47', '−32', '−15', '47'],
    'a = {1/2}일 때 z² + z̄ = −15 < 0이고 z + z̄ = 1이에요. z³ + z̄³ = −15(1) − 2(16) = −47이에요.',
  ),
  (
    '복소수 z와 그 켤레복소수 z̄가 z·z̄ = 16을 만족시키고, z² + 2z̄가 음의 실수일 때, z³ + z̄³의 값은?',
    '−88',
    ['−96', '−88', '−64', '−48', '88'],
    'a = 1일 때 z² + 2z̄ = −12 < 0이고 z + z̄ = 2예요. z³ + z̄³ = −12(2) − 4(16) = −24 − 64 = −88이에요.',
  ),
];

const _t10Bank = <_Q>[
  (
    'x에 대한 이차방정식 x² − 2x + k² − 6k + 6 = 0이 서로 다른 두 실근 α, β를 갖고 −1 < α < 1 < β < 3을 만족하도록 하는 모든 정수 k의 값의 합은?',
    '6',
    ['3', '6', '9', '12', '4'],
    'f(x) = x² − 2x + k² − 6k + 6에서 f(1) = (k − 1)(k − 5) < 0이므로 k ∈ {2, 3, 4}예요. 또한 f(−1) = f(3) = (k − 3)² > 0이어야 하므로 경계근을 만드는 k = 3은 제외해요. 따라서 k = 2, 4이고 합은 6이에요.',
  ),
  (
    'x에 대한 이차방정식 x² − 4x + k² − 8k + 16 = 0이 서로 다른 두 실근 α, β를 갖고 0 < α < 2 < β < 4를 만족하도록 하는 모든 정수 k의 값의 합은?',
    '8',
    ['4', '8', '12', '16', '5'],
    'f(2) = (k − 4)² − 4 < 0에서 2 < k < 6, 즉 k ∈ {3, 4, 5}예요. f(0) = f(4) = (k − 4)² > 0에서 k ≠ 4이므로 k = 3, 5이고 합은 8이에요.',
  ),
  (
    'x에 대한 이차방정식 x² + k² − 4k − 5 = 0이 서로 다른 두 실근 α, β를 갖고 −3 < α < 0 < β < 3을 만족하도록 하는 모든 정수 k의 값의 합은?',
    '8',
    ['6', '8', '10', '12', '4'],
    'f(0) = (k − 2)² − 9 < 0에서 −1 < k < 5, 즉 k ∈ {0, 1, 2, 3, 4}예요. f(−3) = f(3) = (k − 2)² > 0에서 k ≠ 2이므로 k = 0, 1, 3, 4이고 합은 8이에요.',
  ),
  (
    'x에 대한 이차방정식 x² + 2x + k² − 2k − 2 = 0이 서로 다른 두 실근 α, β를 갖고 −3 < α < −1 < β < 1을 만족하도록 하는 모든 정수 k의 값의 합은?',
    '2',
    ['1', '2', '3', '4', '0'],
    'f(−1) = (k − 1)² − 4 < 0에서 −1 < k < 3, 즉 k ∈ {0, 1, 2}예요. f(−3) = f(1) = (k − 1)² > 0에서 k ≠ 1이므로 k = 0, 2이고 합은 2예요.',
  ),
  (
    'x에 대한 이차방정식 x² − 2x + k² − 10k + 17 = 0이 서로 다른 두 실근 α, β를 갖고 −2 < α < 1 < β < 4를 만족하도록 하는 모든 정수 k의 값의 합은?',
    '20',
    ['15', '20', '25', '30', '10'],
    'f(1) = (k − 5)² − 9 < 0에서 2 < k < 8, 즉 k ∈ {3, 4, 5, 6, 7}이에요. f(−2) = f(4) = (k − 5)² > 0에서 k ≠ 5이므로 k = 3, 4, 6, 7이고 합은 20이에요.',
  ),
];

const _t12Bank = <_Q>[
  (
    '직선 y = x + k가 이차함수 y = x² − 2x − 3의 그래프와 서로 다른 두 점 P, Q에서 만난다. 원점 O에 대하여 OP ⊥ OQ가 되도록 하는 모든 실수 k의 값의 합은?',
    '−1',
    ['−3', '−1', '1', '2', '3'],
    '교점의 x좌표 α, β는 x² − 3x − (k + 3) = 0의 두 근이에요. OP ⊥ OQ 조건 αβ + (α + k)(β + k) = 0에 근과 계수의 관계를 넣으면 k² + k − 6 = 0, 즉 k = −3 또는 2예요. 둘 다 판별식이 양수이므로 합은 −1이에요.',
  ),
  (
    '직선 y = x + k가 이차함수 y = x² − 3x − 4의 그래프와 서로 다른 두 점 P, Q에서 만난다. 원점 O에 대하여 OP ⊥ OQ가 되도록 하는 모든 실수 k의 값의 합은?',
    '−2',
    ['−4', '−2', '0', '2', '4'],
    'x² − 4x − (k + 4) = 0에서 수직 조건은 k² + 2k − 8 = 0, 즉 k = −4 또는 2예요. 둘 다 판별식이 양수이므로 합은 −2예요.',
  ),
  (
    '직선 y = x + k가 이차함수 y = x² − 4x − 5의 그래프와 서로 다른 두 점 P, Q에서 만난다. 원점 O에 대하여 OP ⊥ OQ가 되도록 하는 모든 실수 k의 값의 합은?',
    '−3',
    ['−5', '−3', '−1', '2', '3'],
    'x² − 5x − (k + 5) = 0에서 수직 조건은 k² + 3k − 10 = 0, 즉 k = −5 또는 2예요. 둘 다 판별식이 양수이므로 합은 −3이에요.',
  ),
  (
    '직선 y = x + k가 이차함수 y = x² − x − 2의 그래프와 서로 다른 두 점 P, Q에서 만난다. 원점 O에 대하여 OP ⊥ OQ가 되도록 하는 모든 실수 k의 값의 합은?',
    '0',
    ['−2', '−1', '0', '2', '4'],
    'x² − 2x − (k + 2) = 0에서 수직 조건은 k² − 4 = 0, 즉 k = −2 또는 2예요. 둘 다 판별식이 양수이므로 합은 0이에요.',
  ),
  (
    '직선 y = x + k가 이차함수 y = x² − 5x − 6의 그래프와 서로 다른 두 점 P, Q에서 만난다. 원점 O에 대하여 OP ⊥ OQ가 되도록 하는 모든 실수 k의 값의 합은?',
    '−4',
    ['−6', '−4', '−2', '2', '4'],
    'x² − 6x − (k + 6) = 0에서 수직 조건은 k² + 4k − 12 = 0, 즉 k = −6 또는 2예요. 둘 다 판별식이 양수이므로 합은 −4예요.',
  ),
];

// ───────────────────────── Lv 4 심화 Lv2 ─────────────────────────

const _t11Bank = <_Q>[
  (
    '방정식 |x² − 2|x| − 3| = k가 서로 다른 네 개의 실근을 갖도록 하는 모든 정수 k의 값의 합은?',
    '7',
    ['3', '6', '7', '10', '4'],
    'F(x) = |x² − 2|x| − 3|은 우함수이고 F(0) = 3, F(±1) = 4, F(±3) = 0이에요. y = k와 교점이 4개인 정수 k는 0 < k < 3인 1, 2와 봉우리 접점 k = 4예요(k = 3은 x = 0 포함 5개!). 따라서 합은 1 + 2 + 4 = 7이에요.',
  ),
  (
    '방정식 |x² − 2|x| − 4| = k가 서로 다른 네 개의 실근을 갖도록 하는 모든 정수 k의 값의 합은?',
    '11',
    ['6', '10', '11', '15', '5'],
    'F(0) = 4, F(±1) = 5예요. 교점이 4개인 정수 k는 1, 2, 3과 봉우리 k = 5예요(k = 4는 5개). 따라서 합은 1 + 2 + 3 + 5 = 11이에요.',
  ),
  (
    '방정식 |x² − 4|x| − 2| = k가 서로 다른 네 개의 실근을 갖도록 하는 모든 정수 k의 값의 합은?',
    '7',
    ['3', '6', '7', '9', '8'],
    'x ≥ 0에서 x² − 4x − 2 = (x − 2)² − 6이므로 F(0) = 2, F(±2) = 6이에요. 교점이 4개인 정수 k는 1과 봉우리 k = 6뿐이에요(k = 2는 5개, k = 3, 4, 5는 6개). 따라서 합은 7이에요.',
  ),
  (
    '방정식 |x² − 4|x| − 3| = k가 서로 다른 네 개의 실근을 갖도록 하는 모든 정수 k의 값의 합은?',
    '10',
    ['3', '7', '10', '13', '6'],
    'F(0) = 3, F(±2) = 7이에요. 교점이 4개인 정수 k는 1, 2와 봉우리 k = 7이에요. 따라서 합은 1 + 2 + 7 = 10이에요.',
  ),
  (
    '방정식 |x² − 2|x| − 5| = k가 서로 다른 네 개의 실근을 갖도록 하는 모든 정수 k의 값의 합은?',
    '16',
    ['10', '15', '16', '21', '11'],
    'F(0) = 5, F(±1) = 6이에요. 교점이 4개인 정수 k는 1, 2, 3, 4와 봉우리 k = 6이에요. 따라서 합은 16이에요.',
  ),
];

const _t13Bank = <_Q>[
  (
    'x에 대한 사차방정식 x⁴ − 2x³ + ax² − 2x + 1 = 0의 서로 다른 실근의 개수가 2가 되도록 하는 정수 a의 개수는?',
    '7',
    ['5', '6', '7', '8', '9'],
    'x ≠ 0이므로 양변을 x²으로 나누고 t = x + {1/x} (|t| ≥ 2)로 치환하면 (t − 1)² = 3 − a예요. 실근 x가 정확히 2개이려면 두 근 중 하나만 |t| > 2이고 다른 하나는 |t| < 2여야 해요. 즉 −6 < a < 2이므로 정수 a는 −5부터 1까지 7개예요.',
  ),
  (
    'x에 대한 사차방정식 x⁴ − 4x³ + ax² − 4x + 1 = 0의 서로 다른 실근의 개수가 2가 되도록 하는 정수 a의 개수는?',
    '15',
    ['13', '14', '15', '16', '17'],
    't = x + {1/x}로 치환하면 (t − 2)² = 6 − a예요. t = 2 ± √{6 − a}에서 하나만 |t| > 2, 나머지가 |t| < 2이려면 0 < √{6 − a} < 4, 즉 −10 < a < 6이에요. 따라서 정수 a는 −9부터 5까지 15개예요.',
  ),
  (
    'x에 대한 사차방정식 x⁴ + 2x³ + ax² + 2x + 1 = 0의 서로 다른 실근의 개수가 2가 되도록 하는 정수 a의 개수는?',
    '7',
    ['5', '6', '7', '8', '9'],
    't = x + {1/x}로 치환하면 (t + 1)² = 3 − a예요. 대칭성에 의해 −6 < a < 2에서 정확히 2개의 실근을 가지므로 정수 a는 7개예요.',
  ),
  (
    'x에 대한 사차방정식 x⁴ − 2x³ + ax² − 2x + 1 = 0의 서로 다른 실근의 개수가 3이 되도록 하는 정수 a의 값은?',
    '−6',
    ['−8', '−6', '−2', '2', '3'],
    '(t − 1)² = 3 − a에서 서로 다른 실근이 3개이려면 한 근이 |t| = 2(중근 1개)이고 다른 한 근이 |t| > 2(실근 2개)여야 해요. t = −2일 때 다른 근은 t = 4이므로 3 − a = 9, 즉 a = −6이에요.',
  ),
  (
    'x에 대한 사차방정식 x⁴ − 4x³ + ax² − 4x + 1 = 0의 서로 다른 실근의 개수가 3이 되도록 하는 정수 a의 값은?',
    '−10',
    ['−12', '−10', '−6', '2', '6'],
    '(t − 2)² = 6 − a에서 한 근이 t = −2(x = −1 중근 1개)이고 다른 한 근이 t = 6(실근 2개)일 때 총 3개예요. 6 − a = 16이므로 a = −10이에요.',
  ),
];

// ───────────────────────── Lv 5 최상위 ─────────────────────────

const _t14Bank = <_Q>[
  (
    '연립방정식 x² + y² = 10, xy − x − y = k가 서로 다른 네 개의 실수해 (x, y)를 갖도록 하는 모든 정수 k의 값의 합은?',
    '−15',
    ['−21', '−15', '−10', '−6', '15'],
    's = x + y, p = xy로 두면 (s − 1)² = 2k + 11이고, 실수해 조건 D = 20 − s² > 0에서 |s| < 2√{5}예요. 두 갈래 s = 1 ± √{2k + 11}이 모두 |s| < 2√{5}에 들어와야 4쌍이 생기므로 0 < 2k + 11 < (2√{5} − 1)² = 21 − 4√{5}, 즉 k ∈ {−5, −4, −3, −2, −1, 0}이고 합은 −15예요.',
  ),
  (
    '연립방정식 x² + y² = 8, xy − x − y = k가 서로 다른 네 개의 실수해 (x, y)를 갖도록 하는 모든 정수 k의 값의 합은?',
    '−10',
    ['−15', '−10', '−6', '−4', '10'],
    '(s − 1)² = 2k + 9이고 |s| < 4여야 해요. 0 < 2k + 9 < (4 − 1)² = 9에서 −{9/2} < k < 0이므로 k = −4, −3, −2, −1이고 합은 −10이에요.',
  ),
  (
    '연립방정식 x² + y² = 18, xy − 2x − 2y = k가 서로 다른 네 개의 실수해 (x, y)를 갖도록 하는 모든 정수 k의 값의 합은?',
    '−49',
    ['−55', '−49', '−42', '−35', '49'],
    '(s − 2)² = 2k + 22이고 |s| < 6이어야 해요. 0 < 2k + 22 < (6 − 2)² = 16에서 −11 < k < −3이므로 k = −10, −9, …, −4이고 합은 −49예요.',
  ),
  (
    '연립방정식 x² + y² = 13, xy − x − y = k가 서로 다른 네 개의 실수해 (x, y)를 갖도록 하는 모든 정수 k의 값의 합은?',
    '−20',
    ['−27', '−20', '−14', '−10', '20'],
    '(s − 1)² = 2k + 14이고 |s| < √{26} ≈ 5.099여야 해요. 0 < 2k + 14 < (√{26} − 1)² ≈ 16.80에서 −7 < k < 1.40이므로 k = −6, −5, …, 1이고 합은 −20이에요.',
  ),
  (
    '연립방정식 x² + y² = 5, xy − x − y = k가 서로 다른 네 개의 실수해 (x, y)를 갖도록 하는 모든 정수 k의 값의 합은?',
    '−3',
    ['−6', '−3', '−2', '−1', '3'],
    '(s − 1)² = 2k + 6이고 |s| < √{10} ≈ 3.162여야 해요. 0 < 2k + 6 < (√{10} − 1)² ≈ 4.675에서 −3 < k < −0.66이므로 k = −2, −1이고 합은 −3이에요.',
  ),
];

const _t15Bank = <_Q>[
  (
    '두 이차방정식 x² + ax + b = 0, x² + bx + a = 0의 근이 모두 정수이고, 네 근은 모두 0이 아니며 서로 다를 때, a + b의 값은?',
    '11',
    ['9', '10', '11', '12', '13'],
    '네 근이 모두 음수임을 보인 뒤 절댓값 p, q, t, w(p가 최대)로 두면 p + q = tw, t + w = pq예요. pq = t + w < 2p에서 q = 1이고 (t − 1)(w − 1) = 2에서 {t, w} = {2, 3}, p = 5예요. 따라서 {a, b} = {5, 6}이고 a + b = 11이에요.',
  ),
  (
    '두 이차방정식 x² + ax + b = 0, x² + bx + a = 0의 근이 모두 정수이고, 네 근은 모두 0이 아니며 서로 다를 때, ab의 값은?',
    '30',
    ['20', '24', '30', '36', '42'],
    '네 정수근은 {−5, −1}과 {−3, −2}뿐이므로 {a, b} = {5, 6}이에요. 따라서 ab = 30이에요.',
  ),
  (
    '두 이차방정식 x² + ax + b = 0, x² + bx + a = 0의 근이 모두 정수이고, 네 근은 모두 0이 아니며 서로 다를 때, a² + b²의 값은?',
    '61',
    ['41', '52', '61', '73', '85'],
    '{a, b} = {5, 6}이 유일하므로 a² + b² = 25 + 36 = 61이에요.',
  ),
  (
    '두 이차방정식 x² + ax + b = 0, x² + bx + a = 0의 근이 모두 정수이고, 네 근은 모두 0이 아니며 서로 다를 때, 네 근의 제곱의 합은?',
    '39',
    ['29', '35', '39', '45', '51'],
    '유일한 네 근은 −5, −3, −2, −1이에요. 제곱의 합은 25 + 9 + 4 + 1 = 39예요.',
  ),
  (
    '두 이차방정식 x² − ax + b = 0, x² − bx + a = 0의 근이 모두 정수이고, 네 근은 모두 0이 아니며 서로 다를 때, a + b의 값은?',
    '11',
    ['−11', '9', '11', '12', '13'],
    'x 대신 −x를 넣으면 앞과 같은 구조가 되어 네 근은 모두 양수 {1, 5}와 {2, 3}이에요. 따라서 {a, b} = {5, 6}이고 a + b = 11이에요.',
  ),
];

// ───────────────────────── 단계별 유추 코칭 대본 (8유형) ─────────────────────────

const _coach09 = ElemCoachingScript(
  typeId: 'h1_eq_hd_09',
  problemTitle: '완전제곱 정수근과 부호가 다른 두 근',
  representativeProblem:
      '자연수 k에 대하여 x에 대한 이차방정식 x² − 2kx + k² − 9k = 0의 두 근을 α, β라 하자. α, β가 서로 부호가 다른 정수일 때, 가능한 모든 k에 대하여 α² + β²의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 정수근 조건을 한눈에 보는 변형',
      horongPrompt: '식 앞부분 x² − 2kx + k²가 완전제곱이 딱 보이네! (x − k)² = 9k로 정리했을 때 두 근 α, β가 정수가 되려면 자연수 k는 어떤 수여야 할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '√{9k} = 3√{k}가 정수여야 하므로 k 자체가 완전제곱수(1, 4, 9, …)이다.',
          feedback: '정확해! 9는 이미 완전제곱수니까 k만 제곱수면 두 근 k ± 3√{k}가 깔끔한 정수가 돼.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'k가 3의 배수이기만 하면 된다.',
          feedback: '예를 들어 k = 3이면 √{27} = 3√{3}이라 정수가 아니야! k 자체가 완전제곱수여야 해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '(x − k)² = 9k ⇒ 정수근 조건: k는 완전제곱수.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 「서로 부호가 다른 두 근」 조건 번역하기',
      horongPrompt: '두 근 α, β의 부호가 서로 다르다는 조건은 근과 계수의 관계에서 어떤 부등식 하나로 깔끔하게 번역될까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '두 근의 곱 αβ = k² − 9k < 0 (즉 0 < k < 9)',
          feedback: '완벽해! 곱이 음수이면 판별식 D > 0은 자동으로 성립하고, k = 9(한 근이 0)까지 깔끔히 걸러져!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '판별식 D/4 = 9k > 0만 확인하면 된다.',
          feedback: '판별식이 양수여도 두 근이 모두 양수(예: k = 16이면 근이 4, 28)일 수 있어! 반드시 곱 αβ < 0이 필요해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'αβ = k(k − 9) < 0 ⇒ 0 < k < 9 (k = 9는 근 0이 포함되어 탈락).',
    ),
    ElemCoachingStep(
      title: 'Step 3. 가능한 자연수 k 추려내기',
      horongPrompt: '0 < k < 9 범위 안의 완전제곱수 k는 무엇일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'k = 1, 4 두 개뿐이다.',
          feedback: '정확해! k = 9는 αβ = 0이라 한 근이 0이 되어 「부호가 다른」 조건에서 빠져야 해.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'k = 1, 4, 9 세 개다.',
          feedback: 'k = 9를 넣으면 두 근이 0과 18이야. 0은 양수도 음수도 아니므로 제외해야 해!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '가능한 k = 1({−2, 4}), k = 4({−2, 10}).',
    ),
    ElemCoachingStep(
      title: 'Step 4. α² + β²의 값의 합 구하기',
      horongPrompt: 'k = 1일 때 α² + β² = 4 + 16 = 20, k = 4일 때 α² + β² = 4 + 100 = 104야. 합은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '20 + 104 = 124',
          feedback: '깔끔해! 완전제곱 조건 + 곱 음수 조건 두 가지만 잡으면 흔들리지 않아.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '1 + 4 = 5',
          feedback: 'k의 합이 아니라 각 k에 대한 α² + β²의 합을 묻고 있어! 20 + 104 = 124야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '20 + 104 = 124.',
    ),
  ],
  finalSummary: '완전제곱 꼴의 정수근 문제는 ① 제곱근 안이 완전제곱수 ② 부호가 다른 두 근은 αβ < 0(경계 0 제외!) 두 조건의 교집합으로 k를 압축하자.',
);

const _coach08 = ElemCoachingScript(
  typeId: 'h1_eq_hd_08',
  problemTitle: '복소수의 음의 실수 조건과 켤레 차수 내리기',
  representativeProblem:
      '복소수 z와 그 켤레복소수 z̄가 다음 두 조건을 만족시킨다.\n(가) z·z̄ = 4\n(나) z² + z̄는 음의 실수이다.\nz³ + z̄³의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. z² + z̄의 허수부가 0인 두 갈래 나누기',
      horongPrompt: 'z = a + bi(a, b는 실수)로 두면 z² + z̄ = (a² − b² + a) + b(2a − 1)i야. 이것이 실수이려면 어떤 두 경우가 생길까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'b = 0 또는 a = {1/2}',
          feedback: '정확해! 곱 b(2a − 1) = 0이므로 반드시 두 갈래로 나누어 확인해야 해.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'a = 0 또는 b = {1/2}',
          feedback: '허수부 식 b(2a − 1) = 0을 다시 봐! 2a − 1 = 0에서 a = {1/2}이야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '허수부 b(2a − 1) = 0 ⇒ b = 0 또는 a = {1/2}.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 「음의 실수」 조건으로 가짜 경우 제거하기',
      horongPrompt: '조건 (가) a² + b² = 4를 함께 보자. b = 0이면 z = ±2인데, 이때 z² + z̄는 음의 실수가 될까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'z = 2이면 6, z = −2이면 2로 둘 다 양수이므로 b = 0은 탈락한다.',
          feedback: '핵심 함정을 정확히 걸러냈어! 「실수」만 보고 b = 0을 살려 두면 안 돼. 따라서 a = {1/2}만 살아남아!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'z = −2일 때 음수가 되어 조건을 만족한다.',
          feedback: '(−2)² + (−2) = 4 − 2 = +2 > 0이야! 부호를 조심해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'b = 0 탈락 → a = {1/2}, z² + z̄ = −3 < 0 확정.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 복잡한 허수부 b를 대입하지 않고 z³ 줄이기',
      horongPrompt: 'a = {1/2}에서 z² + z̄ = −3, 즉 z² = −3 − z̄야. b = ±{√{15}/2}를 직접 세제곱하지 않고 z³을 줄이려면 양변에 무엇을 곱하면 좋을까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '양변에 z를 곱해 z³ = −3z − z·z̄ = −3z − 4로 차수를 내린다.',
          feedback: '엄청 깔끔해! 조건 (가) z·z̄ = 4가 여기서 마법처럼 쓰이면서 일차식으로 줄어들어!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'z = {1/2} + {√{15}/2}i를 직접 세제곱 전개한다.',
          feedback: '계산은 가능하지만 실수하기 쉬워. z² = −3 − z̄에 z를 곱하면 z·z̄ = 4 덕분에 2줄 만에 끝나!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'z³ = −3z − 4, 켤레를 취하면 z̄³ = −3z̄ − 4.',
    ),
    ElemCoachingStep(
      title: 'Step 4. z³ + z̄³ 마무리 계산',
      horongPrompt: 'z³ + z̄³ = −3(z + z̄) − 8이야. a = {1/2}이므로 z + z̄ = 2a = 1이지! 최종 답은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '−3 × 1 − 8 = −11',
          feedback: '완벽해! 근호 b를 한 번도 전개하지 않고 정확하게 −11을 얻었어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '−3 × {1/2} − 8 = −{19/2}',
          feedback: 'z + z̄ = a가 아니라 2a = 1이야! 켤레복소수의 합은 실수부의 2배야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'z³ + z̄³ = −3(1) − 8 = −11.',
    ),
  ],
  finalSummary: '복소수가 음의 실수일 때는 ① 허수부 = 0 분기 ② 실수부 < 0으로 실근 제거 ③ z² 식에 z를 곱해 z·z̄로 차수를 내리는 3단계로 깔끔히 풀자.',
);

const _coach10 = ElemCoachingScript(
  typeId: 'h1_eq_hd_10',
  problemTitle: '이차방정식 근의 분리와 경계값 제외',
  representativeProblem:
      'x에 대한 이차방정식 x² − 2x + k² − 6k + 6 = 0이 서로 다른 두 실근 α, β를 갖고, −1 < α < 1 < β < 3을 만족하도록 하는 모든 정수 k의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 근의 위치를 함수 부호 조건으로 바꾸기',
      horongPrompt: 'f(x) = x² − 2x + k² − 6k + 6은 아래로 볼록한 포물선이야. 두 근이 각각 (−1, 1)과 (1, 3) 안에 하나씩 들어가려면 어떤 부호 조건이 필요할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'f(−1) > 0, f(1) < 0, f(3) > 0 세 가지만 확인하면 충분하다.',
          feedback: '정확해! f(1) < 0이면 이미 x축 아래 점이 있으므로 판별식 D > 0은 자동으로 보장되고, 양쪽 끝이 양수이면 각 구간에서 정확히 한 번씩 x축을 지나!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '판별식 D > 0과 축의 위치만 확인하면 된다.',
          feedback: '판별식과 축만으로는 두 근이 (−1, 3) 밖으로 벗어나지 않는지 확인할 수 없어. 반드시 경계 함숫값의 부호를 봐야 해!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '−1 < α < 1 < β < 3 ⇔ f(−1) > 0, f(1) < 0, f(3) > 0.',
    ),
    ElemCoachingStep(
      title: 'Step 2. f(1) < 0으로 정수 k 후보 좁히기',
      horongPrompt: 'f(1) = 1 − 2 + k² − 6k + 6 = k² − 6k + 5 = (k − 1)(k − 5) < 0을 만족하는 정수 k는?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'k = 2, 3, 4',
          feedback: '좋아! 1 < k < 5이므로 일단 정수 후보 3개가 잡혔어. 이제 경계값 함정을 확인해 보자!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'k = 1, 2, 3, 4, 5',
          feedback: '엄격한 부등호 f(1) < 0이라서 0이 되는 k = 1, 5는 빼야 해!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'f(1) < 0 ⇒ 1 < k < 5 ⇒ 후보 k ∈ {2, 3, 4}.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 경계값 함정 k = 3 걸러내기',
      horongPrompt: 'f(−1) = f(3) = k² − 6k + 9 = (k − 3)²이야. k = 3은 조건을 만족할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'k = 3이면 f(−1) = f(3) = 0이라 근이 정확히 −1, 3에 걸려 등호 없는 조건에서 탈락한다.',
          feedback: '최고의 포인트야! (k − 3)²은 항상 0 이상이지만 「> 0」이려면 k ≠ 3을 반드시 빼 주어야 해.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '(k − 3)²은 제곱이므로 모든 k에 대해 양수여서 k = 3도 된다.',
          feedback: '제곱은 0이 될 수 있어! k = 3일 때 근이 α = −1, β = 3이 되어 −1 < α, β < 3을 위반해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'f(−1) = f(3) = (k − 3)² > 0 ⇒ k ≠ 3 → k = 2, 4만 가능.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 두 k의 합 구하기',
      horongPrompt: 'k = 2와 k = 4는 둘 다 같은 방정식 x² − 2x − 2 = 0을 만들지만 서로 다른 정수 k야. 합은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '2 + 4 = 6',
          feedback: '완벽해! k = 3을 제외하고 2와 4를 모두 더해 6이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '2 + 3 + 4 = 9',
          feedback: 'k = 3은 근이 경계 −1, 3에 놓여 탈락했어! 2 + 4 = 6이야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '가능한 정수 k = 2, 4 → 합 6.',
    ),
  ],
  finalSummary: '엄격한 부등호의 근의 분리(L < α < M < β < R)는 f(L) > 0, f(M) < 0, f(R) > 0을 쓰고, 제곱식 (k − c)² > 0에서 0이 되는 경계 k = c를 놓치지 말자.',
);

const _coach12 = ElemCoachingScript(
  typeId: 'h1_eq_hd_12',
  problemTitle: '포물선과 직선 교점의 수직 조건',
  representativeProblem:
      '직선 y = x + k가 이차함수 y = x² − 2x − 3의 그래프와 서로 다른 두 점 P, Q에서 만난다. 좌표평면의 원점을 O라 할 때, OP ⊥ OQ가 되도록 하는 모든 실수 k의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 교점의 x좌표와 근과 계수의 관계',
      horongPrompt: 'x² − 2x − 3 = x + k를 정리하면 x² − 3x − (k + 3) = 0이야. 두 교점 P(α, α + k), Q(β, β + k)에서 α + β와 αβ는?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'α + β = 3, αβ = −(k + 3) (판별식 21 + 4k > 0)',
          feedback: '정확해! 점 P, Q가 직선 y = x + k 위에 있으니 y좌표도 α + k, β + k로 한 문자에 묶어 두면 엄청 편해져.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'α + β = −3, αβ = k + 3',
          feedback: '부호 주의! x² − 3x − (k + 3) = 0에서 합은 +3, 곱은 −(k + 3)이야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'x² − 3x − (k + 3) = 0 ⇒ α + β = 3, αβ = −(k + 3).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 수직 조건의 함정 피하기 (기울기 곱 vs 좌표곱)',
      horongPrompt: '원점 O에서 OP ⊥ OQ 조건을 식으로 세울 때, 기울기의 곱 {(α + k)/α}·{(β + k)/β} = −1만 쓰면 어떤 위험이 있을까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'α = 0(교점이 y축 위)이면 분모가 0이라 해를 놓친다! 분모를 없앤 αβ + (α + k)(β + k) = 0을 써야 한다.',
          feedback: '가장 중요한 함정을 잡았어! 실제로 k = −3일 때 P(0, −3), Q(3, 0)으로 y축과 x축이 수직이 되는데, 기울기 식에서는 빠지기 쉬워.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '기울기의 곱 = −1로 풀어도 모든 해가 빠짐없이 나온다.',
          feedback: '아니야! 한 선분이 y축 위에 있으면 기울기가 정의되지 않아. 반드시 αβ + (α + k)(β + k) = 0(피타고라스/내적 꼴)을 써야 해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'OP ⊥ OQ ⇔ αβ + (α + k)(β + k) = 0 (y축 위 교점도 포함!).',
    ),
    ElemCoachingStep(
      title: 'Step 3. k에 대한 방정식 풀기',
      horongPrompt: 'αβ + (α + k)(β + k) = 2αβ + k(α + β) + k² = 0에 α + β = 3, αβ = −k − 3을 넣으면?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'k² + k − 6 = 0 ⇒ k = −3 또는 k = 2',
          feedback: '정확해! −2k − 6 + 3k + k² = k² + k − 6 = (k + 3)(k − 2) = 0이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'k² − k − 6 = 0 ⇒ k = 3 또는 k = −2',
          feedback: '−2k + 3k = +k야! 일차항 부호를 다시 확인해 봐.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'k² + k − 6 = 0 ⇒ k = −3, 2.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 서로 다른 두 교점 조건(판별식) 확인 후 합 구하기',
      horongPrompt: '판별식 21 + 4k > 0을 확인하면 k = −3일 때 9 > 0, k = 2일 때 29 > 0으로 둘 다 합격이야! 모든 실수 k의 값의 합은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '(−3) + 2 = −1',
          feedback: '완벽해! k = −3(y축 교점)을 놓치지 않고 둘 다 챙겨서 −1이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'k = −3은 기울기가 없으므로 제외해 2만 답이다.',
          feedback: '점 P(0, −3)과 Q(3, 0)은 엄연히 원점에서 OP ⊥ OQ를 만족해! k = −3도 반드시 포함해야 해.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '둘 다 판별식 > 0 → 합 = (−3) + 2 = −1.',
    ),
  ],
  finalSummary: '두 교점과 원점의 수직 조건 OP ⊥ OQ는 기울기 곱 대신 αβ + y₁y₂ = 0을 써야 y축 위 교점을 놓치지 않는다. 마지막에 판별식 > 0 확인도 필수!',
);

const _coach11 = ElemCoachingScript(
  typeId: 'h1_eq_hd_11',
  problemTitle: '이중 절댓값 우함수 그래프와 실근의 개수',
  representativeProblem:
      '방정식 |x² − 2|x| − 3| = k가 서로 다른 네 개의 실근을 갖도록 하는 모든 정수 k의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. x ≥ 0에서 먼저 그래프 그리기',
      horongPrompt: 'F(x) = |x² − 2|x| − 3|은 x 대신 −x를 넣어도 같은 우함수야! 먼저 x ≥ 0에서 g(x) = x² − 2x − 3 = (x − 1)² − 4를 그린 뒤 x축 아래를 접어 올리면 주요 점의 높이는?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'F(0) = 3, 꼭짓점 F(1) = 4, x절편 F(3) = 0',
          feedback: '정확해! x ≥ 0에서 (0, 3)에서 출발해 (1, 4) 봉우리를 찍고 (3, 0)까지 내려왔다가 다시 올라가는 모양이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'F(0) = 3, 꼭짓점 F(1) = 2, x절편 F(3) = 0',
          feedback: 'g(1) = 1 − 2 − 3 = −4이므로 절댓값을 씌우면 봉우리 높이는 4야!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '우함수 대칭: 중앙 F(0) = 3, 좌우 봉우리 F(±1) = 4, F(±3) = 0.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 가장 자주 빠지는 함정 — k = 3일 때 교점 개수',
      horongPrompt: '이제 수평선 y = k를 아래에서 위로 올려 보자. 0 < k < 3(즉 k = 1, 2)에서는 좌우 2개씩 총 4개야. 그럼 k = 3에서는 교점이 몇 개일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'x = 0에서 좌우가 하나로 만나므로 총 5개(탈락!)',
          feedback: '결정적 함정을 피했어! x > 0에서 2개, x < 0에서 2개, 그리고 가운데 x = 0에서 1개가 더해져 5개야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '중앙과 바깥쪽에서 만나 총 4개(합격!)',
          feedback: '잠깐! x > 0 쪽만 봐도 (0, 3)→(1, 4)→(3, 0)→∞이라 y = 3과 x = 0, x = 2, x = 1 + √{7} 세 번 만나. 좌우 합치면 5개야!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'k = 1, 2 → 4개(합격) / k = 3 → 5개(탈락!).',
    ),
    ElemCoachingStep(
      title: 'Step 3. k = 4(봉우리 접선) 확인하기',
      horongPrompt: '수평선을 더 올려서 좌우 봉우리 꼭대기 y = 4에 닿으면 교점은 몇 개일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '좌우 봉우리 x = ±1에서 각 1개 + 양 바깥쪽 2개 = 총 4개(합격!)',
          feedback: '정확해! 봉우리에서 접하면서 2개가 하나로 합쳐지니 다시 4개가 돼. k ≥ 5부터는 바깥쪽 2개뿐이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '봉우리 x = ±1 두 개뿐이므로 총 2개(탈락!)',
          feedback: '그래프 양 끝이 ∞로 계속 올라가고 있어! 바깥쪽 갈래와 만나는 2개까지 합쳐 총 4개야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'k = 4 → 4개(합격) / k ≥ 5 → 2개.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 조건을 만족하는 정수 k의 합',
      horongPrompt: '서로 다른 실근이 4개인 정수 k는 1, 2, 4야. 합은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '1 + 2 + 4 = 7',
          feedback: '완벽해! k = 3(5개)을 빼고 k = 4(4개)를 챙기는 게 이 유형의 핵심이야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '1 + 2 + 3 + 4 = 10',
          feedback: 'k = 3은 교점이 5개라서 제외해야 해! 1 + 2 + 4 = 7이야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '정수 k ∈ {1, 2, 4} → 합 = 7.',
    ),
  ],
  finalSummary: '|x² − 2a|x| − b| = k는 x ≥ 0 그래프를 접어 올린 뒤 좌우 대칭 복사하자. 중앙 y절편(k = b)은 홀수 개(5개), 좌우 봉우리(k = a² + b)는 접점으로 4개가 된다!',
);

const _coach13 = ElemCoachingScript(
  typeId: 'h1_eq_hd_13',
  problemTitle: '역수형 사차방정식 치환과 치역 경계',
  representativeProblem:
      'x에 대한 사차방정식 x⁴ − 2x³ + ax² − 2x + 1 = 0의 서로 다른 실근의 개수가 2가 되도록 하는 정수 a의 개수를 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 역수형 치환과 숨겨진 치역 조건',
      horongPrompt: 'x = 0은 근이 아니므로 양변을 x²으로 나누고 t = x + {1/x}로 치환하면 (t − 1)² = 3 − a가 돼. 실수 x ≠ 0이 존재하려면 t는 어떤 범위에 있어야 할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '|t| ≥ 2 (즉 t ≤ −2 또는 t ≥ 2)일 때만 실근 x가 생긴다.',
          feedback: '정확해! x² − tx + 1 = 0의 판별식이 t² − 4 ≥ 0이어야 하므로 |t| < 2는 실근 x를 하나도 만들지 못해!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 't가 실수이기만 하면 언제나 실근 x가 2개 생긴다.',
          feedback: '가장 큰 함정이야! 예를 들어 t = 1이면 x² − x + 1 = 0이라 허근만 나오고 실근 x는 0개야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 't = x + {1/x}: |t| > 2 → 실근 2개, |t| = 2 → 중근 1개, |t| < 2 → 0개.',
    ),
    ElemCoachingStep(
      title: 'Step 2. t의 두 근이 만드는 실근 x 개수 설계하기',
      horongPrompt: '(t − 1)² = 3 − a의 두 근은 t = 1 − d, 1 + d (d = √{3 − a} ≥ 0)야. 전체 실근 x의 개수가 정확히 2개가 되려면 두 근 1 − d와 1 + d가 어디에 놓여야 할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '큰 근 1 + d > 2 (실근 2개)이고, 작은 근은 −2 < 1 − d < 2 (실근 0개)여야 한다.',
          feedback: '완벽해! 중심이 1이라서 d가 커지면 오른쪽 1 + d가 먼저 2를 넘어가고(d > 1), 왼쪽 1 − d가 −2에 닿기 전(d < 3)까지 정확히 실근 2개를 유지해!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '두 근 모두 |t| > 2여야 한다.',
          feedback: '둘 다 |t| > 2이면 각각 2개씩 총 4개의 실근 x가 생겨 버려!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '1 + d > 2 그리고 1 − d > −2 ⇔ 1 < d < 3.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 경계값 d = 1, d = 3 확인하기',
      horongPrompt: 'd = 1(a = 2)과 d = 3(a = −6)일 때는 실근 x가 각각 몇 개일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'd = 1이면 t = 0, 2 → x = 1 한 개(중근) / d = 3이면 t = −2, 4 → 총 3개라서 둘 다 제외!',
          feedback: '완벽한 경계 검증이야! |t| = 2는 중근 1개라는 사실을 확인하면 등호가 절대 들어갈 수 없다는 게 확실해져.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'd = 1일 때 t = 2에서 실근이 2개 생기므로 a = 2를 포함한다.',
          feedback: 't = 2이면 x² − 2x + 1 = (x − 1)² = 0이라서 서로 다른 실근은 x = 1 딱 1개야!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '1 < √{3 − a} < 3 ⇔ 1 < 3 − a < 9 ⇔ −6 < a < 2.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 정수 a의 개수 세기',
      horongPrompt: '−6 < a < 2를 만족하는 정수 a는 −5, −4, −3, −2, −1, 0, 1이야. 총 몇 개일까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '7개',
          feedback: '정확해! 양 끝 −6과 2를 모두 제외한 7개야.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '9개',
          feedback: '−6과 2는 각각 실근이 3개, 1개라 탈락이야! 1 − (−5) + 1 = 7개야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '−6 < a < 2 ⇒ 정수 a는 7개.',
    ),
  ],
  finalSummary: '역수형 사차방정식은 t = x + {1/x} 치환 후 반드시 |t| > 2(2개), |t| = 2(중근 1개), |t| < 2(0개) 3구간으로 나누어 두 근의 위치를 판정하자.',
);

const _coach14 = ElemCoachingScript(
  typeId: 'h1_eq_hd_14',
  problemTitle: '대칭 연립방정식과 네 실수해의 존재 조건',
  representativeProblem:
      '연립방정식 x² + y² = 10, xy − x − y = k가 서로 다른 네 개의 실수해 (x, y)를 갖도록 하는 모든 정수 k의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 합 s와 곱 p로 치환하기',
      horongPrompt: 's = x + y, p = xy로 두면 x² + y² = s² − 2p = 10에서 p = {s² − 10/2}야. 이를 두 번째 식 p − s = k에 대입해 정리하면?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 's² − 2s − 10 = 2k ⇔ (s − 1)² = 2k + 11',
          feedback: '정확해! s의 값이 1 ± √{2k + 11} 두 갈래로 깔끔하게 정리돼.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '(s − 1)² = k + 11',
          feedback: '분모 2를 양변에 곱할 때 우변 k에도 2를 곱해 2k가 되어야 해!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '(s − 1)² = 2k + 11 ⇒ s = 1 ± √{2k + 11}.',
    ),
    ElemCoachingStep(
      title: 'Step 2. s 하나당 순서쌍 (x, y)가 2개 생길 조건',
      horongPrompt: 's가 하나 정해지면 x, y는 T² − sT + p = 0의 두 근이야. 여기서 서로 다른 두 순서쌍 (x, y)와 (y, x)가 실수로 나오려면 판별식 D = s² − 4p가 어때야 할까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'D = 20 − s² > 0, 즉 |s| < 2√{5}여야 순서쌍이 2개 생긴다.',
          feedback: '정확해! D = 0이면 x = y라 순서쌍이 1개뿐이고, D < 0이면 실수해가 없어. 따라서 |s| < 2√{5}가 핵심이야!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 's가 실수이기만 하면 항상 순서쌍이 2개 나온다.',
          feedback: '아니야! s² > 20이면 T² − sT + p = 0이 허근을 가져서 실수 (x, y)가 존재하지 않아.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'D = 20 − s² > 0 ⇔ |s| < 2√{5}일 때 s 하나당 해 2쌍.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 네 쌍(2 + 2)이 모두 살아남을 조건 묶기',
      horongPrompt: 'd = √{2k + 11}이라 하자. 두 갈래 s₁ = 1 + d와 s₂ = 1 − d가 서로 다르고 모두 (−2√{5}, 2√{5}) 안에 들어오려면 d의 범위는?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '0 < d < 2√{5} − 1 (더 큰 쪽 1 + d < 2√{5}가 더 빡빡한 조건!)',
          feedback: '정확해! 1 + d < 2√{5}가 성립하면 1 − d > −2√{5}도 자동으로 성립해. 이제 양변을 제곱해 k의 범위를 잡자!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '0 < d < 2√{5} + 1',
          feedback: 'd가 2√{5} − 1을 넘으면 s₁ = 1 + d가 2√{5}보다 커져서 s₁ 쪽 해 2쌍이 사라져 버려!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '0 < 2k + 11 < (2√{5} − 1)² = 21 − 4√{5}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 정수 k 범위 계산과 합 구하기',
      horongPrompt: '2k + 11 < 21 − 4√{5}에서 k < 5 − 2√{5} ≈ 0.528이고, 2k + 11 > 0에서 k > −5.5야. 정수 k와 그 합은?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'k = −5, −4, −3, −2, −1, 0 → 합은 −15',
          feedback: '완벽해! k = 1부터는 s₁ = 1 + √{13} > 2√{5}라 해가 2쌍으로 줄어드는 것까지 깔끔히 확인됐어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'k = −5, −4, −3, −2, −1 → 합은 −15 (0 제외)',
          feedback: '합은 우연히 같지만 k = 0도 0 < 0.528이라 포함돼(s = 1 ± √{11}, 둘 다 2√{5} ≈ 4.47보다 작아 4쌍!).',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '정수 k ∈ {−5, −4, −3, −2, −1, 0} → 합 = −15.',
    ),
  ],
  finalSummary: '대칭 연립방정식의 실수해 개수는 s = x + y로 정리한 뒤, 각 s가 |s| < √{2R} 안에 몇 개 들어오는지(1개당 2쌍)로 판정하자.',
);

const _coach15 = ElemCoachingScript(
  typeId: 'h1_eq_hd_15',
  problemTitle: '두 이차방정식의 서로 다른 네 정수근 추론',
  representativeProblem:
      '두 이차방정식 x² + ax + b = 0, x² + bx + a = 0의 근이 모두 정수이고, 네 근은 모두 0이 아니며 서로 다르다. 이때 a + b의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 근과 계수의 관계로 대칭 관계식 세우기',
      horongPrompt: '첫째 방정식의 두 근을 r, s, 둘째 방정식의 두 근을 u, v라 하면 r + s = −a, rs = b, u + v = −b, uv = a야. a, b를 소거하면 어떤 깔끔한 관계가 나올까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 'r + s = −uv 그리고 u + v = −rs',
          feedback: '정확해! 두 식의 합과 곱이 서로 꼬리를 물고 부호만 반대로 엮여 있어.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'r + s = uv 그리고 u + v = rs',
          feedback: '근의 합은 −a, −b로 마이너스 부호가 붙어! r + s = −uv, u + v = −rs야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: 'r + s = −uv, u + v = −rs (서로 다른 0이 아닌 네 정수).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 네 근의 부호 확정하기 (왜 모두 음수일까?)',
      horongPrompt: '만약 네 근이 모두 양수이면 r + s > 0인데 −uv < 0이라 모순이야! 한 쌍만 양수이거나 부호가 섞인 경우도 모두 모순이 되어, 결국 네 근의 부호는 어떻게 확정될까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '네 근 r, s, u, v가 모두 음의 정수이다.',
          feedback: '정확해! 한 쌍이 양수이고 한 쌍이 이부호이면 rs < r + s에서 한 근이 1이 되어 (A + 1)(B − 1) = 0 → 중복근 모순, 둘 다 이부호이면 A > C > A 모순이 생겨서 오직 모두 음수일 때만 살아남아!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '네 근이 모두 양의 정수이다.',
          feedback: '모두 양수면 좌변 r + s는 양수, 우변 −uv는 음수라 바로 모순이야!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '네 근은 모두 음수 → r = −p, s = −q, u = −t, v = −w (서로 다른 자연수).',
    ),
    ElemCoachingStep(
      title: 'Step 3. 최댓값 p를 잡아 가장 작은 수 q = 1 확정하기',
      horongPrompt: '이제 서로 다른 네 자연수 p, q, t, w가 p + q = tw, t + w = pq를 만족해. 대칭성에 의해 네 수 중 가장 큰 수를 p라 두면 pq = t + w의 크기를 어떻게 좁힐 수 있을까?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: 't, w ≤ p − 1이므로 pq = t + w ≤ (p − 1) + (p − 2) < 2p ⇒ q < 2, 즉 q = 1!',
          feedback: '킬러 문항을 단숨에 무너뜨리는 부등식 한 방이야! 가장 큰 수 p를 고정하자마자 q = 1이 튀어나와.',
        ),
        ElemCoachingOption(
          label: 'B',
          text: 'p, q, t, w가 임의로 커질 수 있으므로 숫자를 하나씩 찍어 본다.',
          feedback: '찍기만 하면 다른 해가 없는지 증명할 수 없어. 최댓값 p로 pq < 2p 부등식을 세우면 q = 1이 유일하게 증명돼!',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '최댓값 p 고정 → pq = t + w < 2p ⇒ q = 1.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 부정방정식으로 나머지 세 수와 a + b 구하기',
      horongPrompt: 'q = 1을 넣으면 p + 1 = tw, t + w = p이므로 tw = t + w + 1, 즉 (t − 1)(w − 1) = 2야! t, w ≥ 2인 서로 다른 자연수는?',
      options: [
        ElemCoachingOption(
          label: 'A',
          text: '{t, w} = {2, 3}, p = 5 → {a, b} = {5, 6}이므로 a + b = 11',
          feedback: '완벽해! 실제로 x² + 6x + 5 = (x + 1)(x + 5), x² + 5x + 6 = (x + 2)(x + 3)으로 유일한 해가 완성됐어!',
        ),
        ElemCoachingOption(
          label: 'B',
          text: '{t, w} = {1, 2}, p = 3 → a + b = 7',
          feedback: 'q = 1과 겹치지 않으려면 t, w ≥ 2여야 해! (t − 1)(w − 1) = 2에서 {t − 1, w − 1} = {1, 2}, 즉 {t, w} = {2, 3}이야.',
        ),
      ],
      correctIndex: 0,
      keyTakeaway: '(t − 1)(w − 1) = 2 → {p, q, t, w} = {5, 1, 3, 2} → a + b = 11.',
    ),
  ],
  finalSummary: '서로 계수가 맞물린 정수근 이차방정식은 ① 부호 배제로 양의 정수 절댓값 변환 ② 최댓값 p 고정으로 pq < 2p → q = 1 압축 ③ 부정방정식 (t − 1)(w − 1) = 2로 유일해를 확정하자.',
);

// ───────────────────────── 사다리 및 학습 플랜 등록 ─────────────────────────

final ElemAdvancedLadder h1EquationLadder = ElemAdvancedLadder(
  unitId: 'h1-equation',
  treeId: '고1-방정식-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '완전제곱 정수근 · 부호가 다른 두 근',
      summary: '완전제곱 변형과 두 근의 곱 조건을 결합해 정수근의 매개변수를 찾아요.',
      typeTitles: const [
        '완전제곱 정수근과 부호가 다른 두 근',
        '항상 성립하는 이차부등식과 퇴화 경계',
        '연립이차부등식과 무리수 경계 비교',
      ],
      seconds: 90,
      gen: (r, index) => switch (index % 3) {
        0 => _pick(r, _t09Bank),
        1 => h1IneqGenLv2(r),
        _ => h1IneqGenLv4(r, 2),
      },
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '복소수 음의 실수 · 근의 분리 · 교점 수직',
      summary: '복소수 켤레 차수 내리기, 경계 함숫값 부호 판별, 포물선과 직선 교점의 수직 조건을 다뤄요.',
      typeTitles: const [
        '복소수의 음의 실수 조건과 켤레 차수 내리기',
        '이차방정식 근의 분리와 경계값 제외',
        '포물선과 직선 교점의 수직 조건',
        '연립절댓값 부등식과 홀짝 경계 분류',
        '가우스 기호 해집합과 열린 끝점 경계',
        '이차부등식과 절댓값 V자 그래프의 정수해',
      ],
      seconds: 120,
      gen: (r, index) => switch (index % 6) {
        0 => _pick(r, _t08Bank),
        1 => _pick(r, _t10Bank),
        2 => _pick(r, _t12Bank),
        3 => h1IneqGenLv3(r, 0),
        4 => h1IneqGenLv3(r, 1),
        _ => h1IneqGenLv5(r),
      },
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '이중 절댓값 그래프 · 역수형 사차방정식',
      summary: '우함수 절댓값 그래프의 경계 교점과 역수형 치환의 치역 경계를 정밀하게 분류해요.',
      typeTitles: const [
        '이중 절댓값 우함수 그래프와 실근의 개수',
        '역수형 사차방정식 치환과 치역 경계',
        '두 절댓값의 합과 최솟점 분류',
        '치환 부등식과 대칭축의 홀수 정수해',
      ],
      seconds: 150,
      gen: (r, index) => switch (index % 4) {
        0 => _pick(r, _t11Bank),
        1 => _pick(r, _t13Bank),
        2 => h1IneqGenLv4(r, 0),
        _ => h1IneqGenLv4(r, 1),
      },
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '대칭 연립방정식 네 실수해 · 네 정수근 추론',
      summary: '수능 21·22번급 대칭 연립방정식의 순서쌍 개수와 정수근 부호·크기 압축 추론에 도전해요.',
      typeTitles: const [
        '대칭 연립방정식과 네 실수해의 존재 조건',
        '두 이차방정식의 서로 다른 네 정수근 추론',
      ],
      seconds: 180,
      gen: (r, index) => switch (index % 2) {
        0 => _pick(r, _t14Bank),
        _ => _pick(r, _t15Bank),
      },
    ),
  ],
);

/// [ElemAdvancedStudyCatalog]에서 연결하는 고1 방정식 유형별 코칭·문제풀이 플랜.
List<ElemAdvancedTypePlan>? h1EquationStudyPlans(ElemAdvancedStep step) {
  return switch (step.level.number) {
    2 => const [
      ElemAdvancedTypePlan([0], [], coaching: _coach09),
      ElemAdvancedTypePlan([1], [], coaching: h1IneqCoach03),
      ElemAdvancedTypePlan([2], [], coaching: h1IneqCoach06),
    ],
    3 => const [
      ElemAdvancedTypePlan([0], [], coaching: _coach08),
      ElemAdvancedTypePlan([1], [], coaching: _coach10),
      ElemAdvancedTypePlan([2], [], coaching: _coach12),
      ElemAdvancedTypePlan([3], [], coaching: h1IneqCoach01),
      ElemAdvancedTypePlan([4], [], coaching: h1IneqCoach04),
      ElemAdvancedTypePlan([5], [], coaching: h1IneqCoach07),
    ],
    4 => const [
      ElemAdvancedTypePlan([0], [], coaching: _coach11),
      ElemAdvancedTypePlan([1], [], coaching: _coach13),
      ElemAdvancedTypePlan([2], [], coaching: h1IneqCoach02),
      ElemAdvancedTypePlan([3], [], coaching: h1IneqCoach05),
    ],
    5 => const [
      ElemAdvancedTypePlan([0], [], coaching: _coach14),
      ElemAdvancedTypePlan([1], [], coaching: _coach15),
    ],
    _ => null,
  };
}
