/// 고1 「방정식과 부등식」 02권 고난도 부등식 추가 유형 (02권 01~07번, 7유형 · 35문항).
///
/// 홍련(도토) 입력 지침:
/// - 기존 h1_equation_advanced.dart의 01권 슬롯(08~15번)과 ID를 절대 변경하지 말고,
///   각 레벨의 typeTitles · gen · h1EquationStudyPlans 끝에만 이 파일의 유형을 이어 붙인다.
/// - UI(ElemCoachingScreen / ElemAdvancedStudyScreen)는 절대 임의 수정하지 않는다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_coaching.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

typedef _Q = (String prompt, String answer, List<String> choices, String explain);

ElemAdvancedItem _pick(Random r, List<_Q> bank) {
  final q = bank[r.nextInt(bank.length)];
  return ElemAdvancedItem(
    ElemProblem(prompt: q.$1, answer: q.$2, choices: q.$3, explanation: q.$4),
  );
}

// ───────────────────────── Lv 2 응용: 02-03 ─────────────────────────

const _t203Bank = <_Q>[
  (
    'x에 대한 부등식 (7 − a)x² + 2(a − 3)x + (a + 3) ≥ 0이 모든 실수 x에 대하여 성립하도록 하는 모든 정수 a의 값의 합은?',
    '20',
    ['15', '20', '21', '27', '14'],
    'a = 7이면 8x + 10 ≥ 0이라 모든 실수에서 성립하지 않아요. a < 7에서 판별식 D/4 = (a − 3)² − (7 − a)(a + 3) = 2a² − 10a − 12 = 2(a + 1)(a − 6) ≤ 0이므로 −1 ≤ a ≤ 6이에요. 정수 a의 합은 −1 + 0 + … + 6 = 20이에요.',
  ),
  (
    'x에 대한 부등식 (6 − a)x² + 2(a − 2)x + (a + 2) ≥ 0이 모든 실수 x에 대하여 성립하도록 하는 모든 정수 a의 값의 합은?',
    '10',
    ['6', '10', '15', '21', '14'],
    'a = 6이면 8x + 8 ≥ 0으로 탈락해요. a < 6에서 D/4 = (a − 2)² − (6 − a)(a + 2) = 2a² − 8a − 8 ≤ 0, 즉 2 − 2√{2} ≤ a ≤ 2 + 2√{2}이므로 정수 a는 0, 1, 2, 3, 4이고 합은 10이에요.',
  ),
  (
    'x에 대한 부등식 (8 − a)x² + 2(a − 4)x + (a + 4) ≥ 0이 모든 실수 x에 대하여 성립하도록 하는 모든 정수 a의 값의 합은?',
    '27',
    ['20', '27', '28', '35', '21'],
    'a = 8이면 8x + 12 ≥ 0으로 탈락해요. a < 8에서 D/4 = 2a² − 12a − 16 ≤ 0, 즉 3 − √{17} ≤ a ≤ 3 + √{17}이므로 정수 a는 −1, 0, …, 7이고 합은 27이에요.',
  ),
  (
    'x에 대한 부등식 (5 − a)x² + 2(a − 2)x + (a + 5) ≥ 0이 모든 실수 x에 대하여 성립하도록 하는 모든 정수 a의 값의 합은?',
    '7',
    ['5', '7', '10', '12', '9'],
    'a = 5이면 6x + 10 ≥ 0으로 탈락해요. a < 5에서 D/4 = 2a² − 4a − 21 ≤ 0, 즉 −2.39… ≤ a ≤ 4.39…이므로 정수 a는 −2, −1, 0, 1, 2, 3, 4이고 합은 7이에요.',
  ),
  (
    'x에 대한 부등식 (7 − a)x² + 2(a − 4)x + (a + 8) ≥ 0이 모든 실수 x에 대하여 성립하도록 하는 모든 정수 a의 값의 합은?',
    '15',
    ['10', '15', '18', '21', '22'],
    'a = 7이면 6x + 15 ≥ 0으로 탈락해요. a < 7에서 D/4 = 2a² − 7a − 40 ≤ 0, 즉 −3.05… ≤ a ≤ 6.55…이므로 정수 a는 −3, −2, …, 6이고 합은 15예요.',
  ),
];

// ───────────────────────── Lv 3 심화 Lv1: 02-01, 02-04 ─────────────────────────

const _t201Bank = <_Q>[
  (
    '정수 a에 대하여 x에 대한 연립부등식 |2x − a| ≤ 4, |x − 5| ≥ 2를 동시에 만족시키는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합은?',
    '40',
    ['20', '30', '40', '50', '35'],
    '첫 식은 {a − 4/2} ≤ x ≤ {a + 4/2}, 둘째 식은 x ≤ 3 또는 x ≥ 7이에요. a가 짝수면 구간 길이가 4로 정수 5개, 홀수면 정수 4개를 포함해요. 제외 구간 {4, 5, 6}과 겹치는 개수를 세면 정수해가 3개 되는 경우는 a = 5, 6, 14, 15뿐이고 합은 40이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 연립부등식 |2x − a| ≤ 4, |x − 4| ≥ 2를 동시에 만족시키는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합은?',
    '32',
    ['24', '28', '32', '36', '40'],
    '제외되는 정수는 {3, 4, 5}예요. 첫 식의 정수 구간과 겹치지 않는 정수해가 정확히 3개인 경우는 a = 3, 4, 12, 13이고 합은 32예요.',
  ),
  (
    '정수 a에 대하여 x에 대한 연립부등식 |2x − a| ≤ 4, |x − 3| ≥ 2를 동시에 만족시키는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합은?',
    '24',
    ['16', '20', '24', '28', '32'],
    '제외되는 정수는 {2, 3, 4}예요. 정수해가 정확히 3개인 경우는 a = 1, 2, 10, 11이고 합은 24예요.',
  ),
  (
    '정수 a에 대하여 x에 대한 연립부등식 |2x − a| ≤ 6, |x − 5| ≥ 2를 동시에 만족시키는 정수 x의 개수가 4가 되도록 하는 모든 정수 a의 값의 합은?',
    '70',
    ['50', '60', '70', '80', '64'],
    '첫 식은 짝수 a에서 7개, 홀수 a에서 6개의 정수를 포함해요. {4, 5, 6}을 뺐을 때 4개 남는 경우는 a = 5, 6, 8, 10, 12, 14, 15이고 합은 70이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 연립부등식 |2x − a| ≤ 4, |x − 6| ≥ 2를 동시에 만족시키는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합은?',
    '48',
    ['40', '44', '48', '52', '56'],
    '제외되는 정수는 {5, 6, 7}이에요. 정수해가 3개인 경우는 a = 7, 8, 16, 17이고 합은 48이에요.',
  ),
];

const _t204Bank = <_Q>[
  (
    '실수 x에 대하여 [x]를 x보다 크지 않은 최대의 정수라 하자. 부등식 [x]² − 6[x] + 5 < 0을 만족하는 실수 x 전체의 집합을 A라 할 때, A의 모든 원소 x에 대하여 x² − 12x − a ≤ 0이 성립하도록 하는 정수 a의 최솟값은?',
    '−20',
    ['−35', '−21', '−20', '−19', '−16'],
    '([x] − 1)([x] − 5) < 0에서 [x] ∈ {2, 3, 4}이므로 A = {x | 2 ≤ x < 5}예요. f(x) = x² − 12x는 [2, 5)에서 감소하므로 최댓값은 f(2) = 4 − 24 = −20이에요. 따라서 a ≥ −20에서 최솟값은 −20이에요.',
  ),
  (
    '실수 x에 대하여 [x]를 x보다 크지 않은 최대의 정수라 하자. 부등식 [x]² − 6[x] + 5 < 0을 만족하는 실수 x 전체의 집합을 A라 할 때, A의 모든 원소 x에 대하여 x² − 10x − a ≤ 0이 성립하도록 하는 정수 a의 최솟값은?',
    '−16',
    ['−25', '−17', '−16', '−15', '−20'],
    'A = {x | 2 ≤ x < 5}에서 f(x) = x² − 10x는 x = 5까지 감소하므로 최댓값은 f(2) = 4 − 20 = −16이에요. 따라서 정수 a의 최솟값은 −16이에요.',
  ),
  (
    '실수 x에 대하여 [x]를 x보다 크지 않은 최대의 정수라 하자. 부등식 [x]² − 8[x] + 12 < 0을 만족하는 실수 x 전체의 집합을 A라 할 때, A의 모든 원소 x에 대하여 x² − 14x − a ≤ 0이 성립하도록 하는 정수 a의 최솟값은?',
    '−33',
    ['−48', '−34', '−33', '−32', '−24'],
    '([x] − 2)([x] − 6) < 0에서 [x] ∈ {3, 4, 5}, 즉 A = [3, 6)이에요. f(x) = x² − 14x는 [3, 6)에서 감소하므로 최댓값은 f(3) = 9 − 42 = −33이에요.',
  ),
  (
    '실수 x에 대하여 [x]를 x보다 크지 않은 최대의 정수라 하자. 부등식 [x]² − 7[x] + 6 < 0을 만족하는 실수 x 전체의 집합을 A라 할 때, A의 모든 원소 x에 대하여 x² − 14x − a ≤ 0이 성립하도록 하는 정수 a의 최솟값은?',
    '−24',
    ['−48', '−25', '−24', '−23', '−20'],
    '[x] ∈ {2, 3, 4, 5}이므로 A = [2, 6)이에요. f(x) = x² − 14x는 [2, 6)에서 감소하므로 f(2) = 4 − 28 = −24가 최댓값이에요.',
  ),
  (
    '실수 x에 대하여 [x]를 x보다 크지 않은 최대의 정수라 하자. 부등식 [x]² − 4[x] < 0을 만족하는 실수 x 전체의 집합을 A라 할 때, A의 모든 원소 x에 대하여 x² − 10x − a ≤ 0이 성립하도록 하는 정수 a의 최솟값은?',
    '−9',
    ['−24', '−10', '−9', '−8', '−16'],
    '[x] ∈ {1, 2, 3}이므로 A = [1, 4)예요. f(x) = x² − 10x는 [1, 4)에서 감소하므로 최댓값은 f(1) = 1 − 10 = −9예요.',
  ),
];

// ───────────────────────── Lv 4 심화 Lv2: 02-02, 02-05, 02-06 ─────────────────────────

const _t202Bank = <_Q>[
  (
    '정수 a에 대하여 x에 대한 부등식 |2x − a| + |x + 1| ≤ 8의 해가 되는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합은?',
    '−8',
    ['−16', '−8', '−4', '0', '8'],
    '|2x − a| + |x + 1| ≤ 8은 네 일차부등식의 교집합이므로 max({a − 9/3}, a − 7) ≤ x ≤ min({a + 7/3}, a + 9)와 같아요. a ≥ 7에서는 a − 7 ≤ x ≤ {a + 7/3}이 되어 a = 10일 때 {3, 4, 5}(3개), a = 11일 때 {4, 5, 6}(3개)이고, 대칭(a′ = −4 − a)으로 a = −14({−7, −6, −5}), a = −15({−8, −7, −6})까지 총 4개이므로 합은 −8이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 부등식 |2x − a| + |x + 1| ≤ 7의 해가 되는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합은?',
    '−8',
    ['−12', '−8', '−4', '4', '8'],
    '경계를 나누어 정수해 개수를 확인하면 정확히 3개인 경우는 a = −13, −12, 8, 9이고 합은 −8이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 부등식 |2x − a| + |x + 2| ≤ 8의 해가 되는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합은?',
    '−16',
    ['−20', '−16', '−12', '−8', '16'],
    '평행이동 대칭성으로 중심이 a = −4에 놓여요. 정수해가 3개인 경우는 a = −17, −16, 8, 9이고 합은 −16이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 부등식 |2x − a| + |x + 1| ≤ 9의 해가 되는 정수 x의 개수가 4가 되도록 하는 모든 정수 a의 값의 합은?',
    '−4',
    ['−8', '−4', '0', '4', '8'],
    '정수해가 4개인 경우는 a = −15, 11 두 개뿐이고 합은 −4예요.',
  ),
  (
    '정수 a에 대하여 x에 대한 부등식 |2x − a| + |x − 1| ≤ 8의 해가 되는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합은?',
    '8',
    ['−8', '0', '4', '8', '16'],
    '대칭 중심이 a = 2이므로 정수해가 3개인 경우는 a = −11, −10, 14, 15이고 합은 8이에요.',
  ),
];

const _t205Bank = <_Q>[
  (
    '정수 a에 대하여 x에 대한 부등식 (x² − 4x − a)(x² − 4x − a − 5) ≤ 0을 만족시키는 정수 x의 개수가 5가 되도록 하는 모든 정수 a의 값의 합은?',
    '−9',
    ['−13', '−9', '−5', '−4', '9'],
    't = x² − 4x = (x − 2)² − 4로 치환하면 a ≤ t ≤ a + 5예요. 대칭축 x = 2 덕분에 홀수 개(5개) 정수해가 되려면 꼭짓점 x = 2(t = −4)가 반드시 포함되고 좌우 2쌍(t = −3, 0)까지 포함, t = 5는 제외돼야 해요. 즉 −5 ≤ a ≤ −4이고 합은 −9예요.',
  ),
  (
    '정수 a에 대하여 x에 대한 부등식 (x² − 4x − a)(x² − 4x − a − 4) ≤ 0을 만족시키는 정수 x의 개수가 5가 되도록 하는 모든 정수 a의 값의 합은?',
    '−4',
    ['−9', '−5', '−4', '−3', '4'],
    'a ≤ (x − 2)² − 4 ≤ a + 4에서 t = −4, −3, 0이 포함되고 t = 5가 제외되려면 a ≤ −4이면서 a + 4 ≥ 0, 즉 a = −4 하나뿐이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 부등식 (x² − 6x − a)(x² − 6x − a − 5) ≤ 0을 만족시키는 정수 x의 개수가 5가 되도록 하는 모든 정수 a의 값의 합은?',
    '−19',
    ['−21', '−19', '−18', '−10', '19'],
    't = (x − 3)² − 9의 값은 −9, −8, −5, 0, …이에요. 5개(−9, −8, −5)만 포함하려면 −10 ≤ a ≤ −9이므로 합은 −19예요.',
  ),
  (
    '정수 a에 대하여 x에 대한 부등식 (x² − 2x − a)(x² − 2x − a − 5) ≤ 0을 만족시키는 정수 x의 개수가 5가 되도록 하는 모든 정수 a의 값의 합은?',
    '−3',
    ['−5', '−3', '−2', '−1', '3'],
    't = (x − 1)² − 1의 값은 −1, 0, 3, 8, …이에요. t = −1, 0, 3만 포함하려면 −2 ≤ a ≤ −1이므로 합은 −3이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 부등식 (x² − 4x − a)(x² − 4x − a − 6) ≤ 0을 만족시키는 정수 x의 개수가 5가 되도록 하는 모든 정수 a의 값의 합은?',
    '−15',
    ['−18', '−15', '−11', '−9', '15'],
    't = −4, −3, 0이 포함되고 t = 5가 제외되려면 a ≤ −4이고 0 ≤ a + 6 < 5, 즉 a = −6, −5, −4이고 합은 −15예요.',
  ),
];

const _t206Bank = <_Q>[
  (
    '정수 a에 대하여 x에 대한 연립부등식 x² − 4x + 3 ≤ 0, x² − 2ax + a² − a ≤ 0의 해가 되는 정수 x의 개수가 2가 되도록 하는 모든 정수 a의 값의 합은?',
    '8',
    ['4', '7', '8', '10', '12'],
    '첫 식은 1 ≤ x ≤ 3(정수 1, 2, 3), 둘째 식은 (x − a)² ≤ a예요. a ≤ 0이면 해가 0~1개뿐이고, a = 1({1, 2}), a = 2({1, 2, 3}), a = 3({2, 3}), a = 4({2, 3}), a ≥ 5(최대 1개)이므로 a = 1, 3, 4이고 합은 8이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 연립부등식 x² − 6x + 8 ≤ 0, x² − 2ax + a² − a ≤ 0의 해가 되는 정수 x의 개수가 2가 되도록 하는 모든 정수 a의 값의 합은?',
    '7',
    ['5', '7', '9', '11', '12'],
    '첫 식의 정수 후보는 {2, 3, 4}예요. (x − a)² ≤ a를 확인하면 a = 2({2, 3}), a = 3({2, 3, 4}), a = 4({2, 3, 4}), a = 5({3, 4})이므로 가능한 a는 2, 5이고 합은 7이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 연립부등식 x² − 5x + 4 ≤ 0, x² − 2ax + a² − a ≤ 0의 해가 되는 정수 x의 개수가 2가 되도록 하는 모든 정수 a의 값의 합은?',
    '6',
    ['5', '6', '8', '10', '11'],
    '첫 식의 정수 후보는 {1, 2, 3, 4}예요. a = 1({1, 2}), a = 2({1, 2, 3}), a = 3({2, 3, 4}), a = 4({2, 3, 4}), a = 5({3, 4})이므로 a = 1, 5이고 합은 6이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 연립부등식 x² − 7x + 10 ≤ 0, x² − 2ax + a² − a ≤ 0의 해가 되는 정수 x의 개수가 2가 되도록 하는 모든 정수 a의 값의 합은?',
    '8',
    ['6', '8', '10', '12', '14'],
    '첫 식의 정수 후보는 {2, 3, 4, 5}예요. 정확히 2개만 만족시키는 정수 a는 2({2, 3})와 6({4, 5})뿐이고 합은 8이에요.',
  ),
  (
    '정수 a에 대하여 x에 대한 연립부등식 x² − 4x + 3 ≤ 0, x² − 2ax + a² − a ≤ 0의 해가 되는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합은?',
    '2',
    ['1', '2', '3', '5', '6'],
    '{1, 2, 3} 세 개가 모두 (x − a)² ≤ a를 만족하려면 a = 2(1 ≤ 2, 0 ≤ 2, 1 ≤ 2) 하나뿐이에요.',
  ),
];

// ───────────────────────── Lv 5 최상위: 02-07 ─────────────────────────

const _t207Bank = <_Q>[
  (
    '정수 k에 대하여 x에 대한 부등식 x² − 4x + 3 ≤ |x − k|를 만족시키는 정수 x의 개수가 4가 되도록 하는 모든 정수 k의 값의 합은?',
    '16',
    ['8', '12', '16', '20', '24'],
    'f(x) = (x − 1)(x − 3)의 정수값은 f(1)=f(3)=0, f(2)=−1, f(0)=f(4)=3, f(−1)=f(5)=8이에요. x = 1, 2, 3은 항상 해가 되므로 0 또는 4 중 딱 하나만 추가되어야 해요. 대칭축 x = 2 기준 k = −2, −1, 0, 1과 3, 4, 5, 6에서 4개가 되어 합은 16이에요.',
  ),
  (
    '정수 k에 대하여 x에 대한 부등식 x² − 5x + 4 ≤ |x − k|를 만족시키는 정수 x의 개수가 5가 되도록 하는 모든 정수 k의 값의 합은?',
    '25',
    ['15', '20', '25', '30', '35'],
    'x = 1, 2, 3, 4는 항상 해가 되고 f(0) = f(5) = 4, f(−1) = f(6) = 10이에요. 0 또는 5 중 하나만 추가되는 정수 k는 −3, −2, −1, 0, 1과 4, 5, 6, 7, 8이고 합은 25예요.',
  ),
  (
    '정수 k에 대하여 x에 대한 부등식 x² − 6x + 8 ≤ |x − k|를 만족시키는 정수 x의 개수가 4가 되도록 하는 모든 정수 k의 값의 합은?',
    '24',
    ['16', '20', '24', '28', '32'],
    '평행이동으로 x = 2, 3, 4가 항상 해이고 1 또는 5 중 하나만 추가되는 정수 k는 −1, 0, 1, 2, 4, 5, 6, 7이며 합은 24예요.',
  ),
  (
    '정수 k에 대하여 x에 대한 부등식 x² − 2x ≤ |x − k|를 만족시키는 정수 x의 개수가 4가 되도록 하는 모든 정수 k의 값의 합은?',
    '8',
    ['4', '8', '12', '16', '0'],
    'x = 0, 1, 2가 항상 해이고 −1 또는 3 중 하나만 추가되는 정수 k는 −3, −2, −1, 0, 2, 3, 4, 5이며 합은 8이에요.',
  ),
  (
    '정수 k에 대하여 x에 대한 부등식 x² − 8x + 15 ≤ |x − k|를 만족시키는 정수 x의 개수가 4가 되도록 하는 모든 정수 k의 값의 합은?',
    '32',
    ['24', '28', '32', '36', '40'],
    'x = 3, 4, 5가 항상 해이고 2 또는 6 중 하나만 추가되는 정수 k는 0, 1, 2, 3, 5, 6, 7, 8이며 합은 32예요.',
  ),
];

// ───────────────────────── 단계별 유추 코칭 대본 (7유형) ─────────────────────────

const h1IneqCoach03 = ElemCoachingScript(
  typeId: 'h1_ineq_hd_03',
  problemTitle: '항상 성립하는 이차부등식과 퇴화 경계',
  representativeProblem:
      'x에 대한 부등식 (7 − a)x² + 2(a − 3)x + (a + 3) ≥ 0이 모든 실수 x에 대하여 성립하도록 하는 정수 a의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 「부등식」과 「이차부등식」의 차이 확인',
      horongPrompt: '문제에 「이차부등식」이 아니라 그냥 「x에 대한 부등식」이라고 적혀 있어! 판별식을 쓰기 전에 가장 먼저 따로 확인해야 할 a의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '최고차항 계수가 0이 되는 a = 7', feedback: '정확해! a = 7이면 8x + 10 ≥ 0인 일차부등식이 되어 x = −2에서 음수가 나오므로 탈락이야.'),
        ElemCoachingOption(label: 'B', text: '상수항이 0이 되는 a = −3', feedback: '상수항보다 최고차항 계수 7 − a가 0인지부터 봐야 이차인지 일차인지 갈려!'),
      ],
      correctIndex: 0,
      keyTakeaway: 'a = 7 → 8x + 10 ≥ 0 (모든 실수 성립 불가, 탈락).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 아래로 볼록 + 판별식 조건 세우기',
      horongPrompt: '이제 이차부등식이 모든 실수 x에서 0 이상이 되려면 최고차항 계수 7 − a와 판별식 D/4의 부호는?',
      options: [
        ElemCoachingOption(label: 'A', text: '7 − a > 0 그리고 D/4 < 0', feedback: '≥ 0 조건이므로 중근(D = 0)이어도 항상 0 이상이야! 등호를 빠뜨리면 경계 정수가 날아가.'),
        ElemCoachingOption(label: 'B', text: '7 − a > 0 그리고 D/4 ≤ 0 (접하는 경우 포함!)', feedback: '완벽해! 부등호가 ≥ 0이므로 x축에 접하는 D = 0까지 허용해야 해.'),
      ],
      correctIndex: 1,
      keyTakeaway: '7 − a > 0 (a < 7) 그리고 D/4 ≤ 0.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 판별식 부등식 풀기',
      horongPrompt: 'D/4 = (a − 3)² − (7 − a)(a + 3) = 2a² − 10a − 12 = 2(a + 1)(a − 6) ≤ 0을 풀면?',
      options: [
        ElemCoachingOption(label: 'A', text: '−1 ≤ a ≤ 6 (모두 a < 7을 만족!)', feedback: '깔끔해! −1, 0, 1, 2, 3, 4, 5, 6 총 8개 정수가 모두 조건을 만족해.'),
        ElemCoachingOption(label: 'B', text: '−6 ≤ a ≤ 1', feedback: '인수분해 부호 주의! 2(a + 1)(a − 6) ≤ 0이므로 −1 ≤ a ≤ 6이야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '−1 ≤ a ≤ 6 (정수 −1, 0, 1, 2, 3, 4, 5, 6).',
    ),
    ElemCoachingStep(
      title: 'Step 4. 정수 a의 합 계산',
      horongPrompt: '−1 + 0 + 1 + 2 + 3 + 4 + 5 + 6의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '21', feedback: 'a = −1을 빠뜨리고 0부터 6까지만 더했어! −1을 포함해 20이야.'),
        ElemCoachingOption(label: 'B', text: '20', feedback: '정확해! −1과 +1이 상쇄되고 2 + 3 + 4 + 5 + 6 = 20이야.'),
      ],
      correctIndex: 1,
      keyTakeaway: '정수 a의 합 = 20.',
    ),
  ],
  finalSummary: '항상 성립하는 부등식은 ① 최고차항 = 0인 퇴화 경계 먼저 확인 ② 위로/아래로 볼록 부호 + 판별식(≥ 0이면 D ≤ 0!)을 빠짐없이 챙기자.',
);

const h1IneqCoach01 = ElemCoachingScript(
  typeId: 'h1_ineq_hd_01',
  problemTitle: '연립절댓값 부등식과 홀짝 경계 분류',
  representativeProblem:
      '정수 a에 대하여 x에 대한 연립부등식 |2x − a| ≤ 4, |x − 5| ≥ 2를 동시에 만족시키는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 두 부등식의 정수 범위 정리하기',
      horongPrompt: '첫 식 |2x − a| ≤ 4는 {a − 4/2} ≤ x ≤ {a + 4/2}, 둘째 식 |x − 5| ≥ 2는 x ≤ 3 또는 x ≥ 7이야. 둘째 식 때문에 빠지는 정수는 무엇일까?',
      options: [
        ElemCoachingOption(label: 'A', text: '정수 3, 4, 5, 6, 7 다섯 개가 제외된다.', feedback: '|x − 5| ≥ 2는 등호가 있어서 x = 3, 7은 살아남아! 제외되는 건 {4, 5, 6}뿐이야.'),
        ElemCoachingOption(label: 'B', text: '정수 4, 5, 6 세 개가 제외된다.', feedback: '정확해! 3과 7은 ≥ 2에 포함되고 가운데 {4, 5, 6}만 구멍이 뚫려 있어.'),
      ],
      correctIndex: 1,
      keyTakeaway: '첫 식: [{a − 4/2}, {a + 4/2}], 제외 정수: {4, 5, 6}.',
    ),
    ElemCoachingStep(
      title: 'Step 2. a의 홀짝에 따른 첫 식의 정수 개수',
      horongPrompt: '구간 [{a − 4/2}, {a + 4/2}] 안에 들어 있는 정수의 개수는 a가 짝수일 때와 홀수일 때 어떻게 다를까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'a가 짝수면 끝점이 정수라 5개, 홀수면 끝점이 반정수라 4개!', feedback: '핵심을 짚었어! 그래서 짝수 a는 {4, 5, 6}과 2개 겹쳐야 3개가 남고, 홀수 a는 1개만 겹쳐야 3개가 남아!'),
        ElemCoachingOption(label: 'B', text: '구간 길이가 항상 4이므로 a와 무관하게 언제나 5개다.', feedback: '예를 들어 a = 5이면 [0.5, 4.5]라서 정수가 1, 2, 3, 4 네 개뿐이야! 홀짝 분류가 필수야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '짝수 a → 5개(구멍과 2개 겹침 필요), 홀수 a → 4개(구멍과 1개 겹침 필요).',
    ),
    ElemCoachingStep(
      title: 'Step 3. 왼쪽·오른쪽에서 가능한 a 찾기',
      horongPrompt: '왼쪽에서 {4, 5, 6}과 1개(4만) 겹치는 홀수 a와 2개(4, 5) 겹치는 짝수 a, 그리고 오른쪽 대칭쌍을 구하면?',
      options: [
        ElemCoachingOption(label: 'A', text: '짝수만 생각해서 a = 6, 14 두 개뿐이다.', feedback: '홀수 a = 5(정수 1, 2, 3, 4 → 4 제외 시 3개)와 a = 15도 놓치면 안 돼!'),
        ElemCoachingOption(label: 'B', text: '왼쪽 a = 5, 6 / 오른쪽(a = 20 − 대칭) a = 14, 15', feedback: '완벽해! 중심 x = 5 기준 a = 10에 대칭이므로 (5, 15), (6, 14) 두 쌍이 딱 나와.'),
      ],
      correctIndex: 1,
      keyTakeaway: '가능한 정수 a ∈ {5, 6, 14, 15}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 모든 정수 a의 합',
      horongPrompt: '5 + 6 + 14 + 15의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '40', feedback: '정확해! 대칭쌍 (5 + 15) + (6 + 14) = 40이야.'),
        ElemCoachingOption(label: 'B', text: '20', feedback: '대칭쌍 중 한쪽만 더하거나 홀수를 빼먹었어! 네 수의 합은 40이야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '5 + 6 + 14 + 15 = 40.',
    ),
  ],
  finalSummary: '|2x − a| ≤ R 꼴은 a의 홀짝에 따라 구간 내 정수 개수가 달라진다. 제외 구간과의 겹침 개수를 홀짝별로 나누고 대칭성으로 검산하자.',
);

const h1IneqCoach04 = ElemCoachingScript(
  typeId: 'h1_ineq_hd_04',
  problemTitle: '가우스 기호 해집합과 열린 끝점 경계',
  representativeProblem:
      '실수 x에 대하여 [x]를 x보다 크지 않은 최대의 정수라 하자. 부등식 [x]² − 6[x] + 5 < 0을 만족하는 실수 x 전체의 집합을 A라 하자. A의 모든 원소 x에 대하여 부등식 x² − 12x − a ≤ 0이 성립하도록 하는 정수 a의 최솟값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. [x]의 정수 값 구하기',
      horongPrompt: '([x] − 1)([x] − 5) < 0이므로 1 < [x] < 5야. [x]는 정수이므로 가능한 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '[x] = 2, 3, 4', feedback: '정확해! 이제 이 세 정수에 해당하는 실수 x의 구간을 이어 붙여 보자.'),
        ElemCoachingOption(label: 'B', text: '[x] = 1, 2, 3, 4, 5', feedback: '엄격한 부등호 < 0이라서 1과 5는 제외해야 해!'),
      ],
      correctIndex: 0,
      keyTakeaway: '[x] ∈ {2, 3, 4}.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 실수 집합 A의 정확한 끝점 잡기',
      horongPrompt: '[x] = 2는 2 ≤ x < 3, [x] = 3은 3 ≤ x < 4, [x] = 4는 4 ≤ x < 5야. 세 구간을 합친 집합 A는?',
      options: [
        ElemCoachingOption(label: 'A', text: 'A = {x | 2 ≤ x ≤ 4}', feedback: '큰 함정이야! x = 4.5도 [4.5] = 4라서 집합 A에 들어가. 끝점은 5 미만이야!'),
        ElemCoachingOption(label: 'B', text: 'A = {x | 2 ≤ x < 5} (5는 미포함!)', feedback: '정확해! [x] = 4라고 해서 x ≤ 4로 착각하면 안 되고, 4.999…까지 포함해 2 ≤ x < 5야.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'A = [2, 5).',
    ),
    ElemCoachingStep(
      title: 'Step 3. A 위에서 x² − 12x의 최댓값 찾기',
      horongPrompt: 'x² − 12x ≤ a가 [2, 5)의 모든 x에서 성립하려면 a ≥ (x² − 12x의 최댓값)이어야 해. f(x) = (x − 6)² − 36은 [2, 5)에서 어떻게 움직일까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'x = 5에서 최댓값 f(5) = −35를 갖는다.', feedback: 'x = 6이 최솟점이므로 x = 2가 더 높은 값이야! f(2) = −20 ≥ f(5) = −35야.'),
        ElemCoachingOption(label: 'B', text: '축 x = 6의 왼쪽이라 [2, 5)에서 계속 감소하므로 x = 2에서 최댓값 f(2) = −20!', feedback: '완벽해! f(2) = 4 − 24 = −20이고 f(5) = −35보다 훨씬 커.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'f(x) = x² − 12x는 [2, 5)에서 감소 → 최댓값 f(2) = −20.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 정수 a의 최솟값 확정',
      horongPrompt: 'x = 2는 A에 포함되므로 a ≥ −20이어야 해. 정수 a의 최솟값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '−20', feedback: '정확해! a = −20이면 x = 2에서 0 ≤ 0 성립하고 2 < x < 5에서는 모두 음수야.'),
        ElemCoachingOption(label: 'B', text: '−19', feedback: '부등호가 ≤ 0이라서 x = 2에서 등호가 성립하는 a = −20까지 가능해!'),
      ],
      correctIndex: 0,
      keyTakeaway: '정수 a의 최솟값 = −20.',
    ),
  ],
  finalSummary: '[x] ∈ {m, …, n}의 실수 해집합은 [m, n]이 아니라 [m, n + 1)이다. 이차함수의 축 위치와 구간 끝점을 비교해 최댓값을 구하자.',
);

const h1IneqCoach02 = ElemCoachingScript(
  typeId: 'h1_ineq_hd_02',
  problemTitle: '두 절댓값의 합과 최솟점 분류',
  representativeProblem:
      '정수 a에 대하여 x에 대한 부등식 |2x − a| + |x + 1| ≤ 8의 해가 되는 정수 x의 개수가 3이 되도록 하는 모든 정수 a의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 그래프의 꺾이는 두 점과 최솟점 찾기',
      horongPrompt: 'f(x) = |2x − a| + |x + 1|은 기울기가 −3 → ±1 → +3으로 바뀌는 꺾은선이야. 어느 점에서 최솟값을 가질까?',
      options: [
        ElemCoachingOption(label: 'A', text: '언제나 x = −1에서 최소다.', feedback: '|2x − a|의 기울기 크기가 2로 더 커서 최솟점은 항상 x = {a/2}에 고정돼!'),
        ElemCoachingOption(label: 'B', text: '계수가 더 큰 절댓값이 0이 되는 x = {a/2}에서 최소!', feedback: '정확해! x = {a/2} 왼쪽은 기울기 ≤ −1, 오른쪽은 기울기 ≥ +1이라 무조건 x = {a/2}가 최솟점이야.'),
      ],
      correctIndex: 1,
      keyTakeaway: '최솟점 x = {a/2}, 최솟값 |{a/2} + 1|.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 최솟값과 정수해 개수의 관계',
      horongPrompt: '|2x − a| + |x + 1| ≤ 8을 구간별로 풀면 a ≥ 7일 때 a − 7 ≤ x ≤ {a + 7/3}이야. 정수해 개수는 정수 격자 경계에 따라 달라지므로 직접 대입해 보자! a ≥ 7에서 정수해가 정확히 3개인 정수 a와 그 해집합은?',
      options: [
        ElemCoachingOption(label: 'A', text: 'a = 10일 때 {3, 4, 5}(3개), a = 11일 때 {4, 5, 6}(3개)', feedback: '정확해! a = 10이면 3 ≤ x ≤ {17/3}에서 {3, 4, 5}(3개), a = 11이면 4 ≤ x ≤ 6에서 {4, 5, 6}(3개)야. a = 9는 {2, 3, 4, 5}(4개), a = 12는 {5, 6}(2개)로 탈락해.'),
        ElemCoachingOption(label: 'B', text: 'a = 10 하나뿐이다.', feedback: 'a = 11일 때도 4 ≤ x ≤ 6으로 정수해가 {4, 5, 6} 정확히 3개야! 짝수·홀수 경계를 둘 다 확인해야 해.'),
      ],
      correctIndex: 0,
      keyTakeaway: '오른쪽 해: a = 10, 11.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 대칭성으로 왼쪽 a 바로 찾기',
      horongPrompt: 'x = −1 대칭을 쓰면 (a + 2)의 부호를 뒤집은 값, 즉 a′ = −4 − a에서도 정수해 개수가 완전히 같아! 오른쪽 a = 10, 11에 대응하는 왼쪽 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: 'a = −14, −15', feedback: '엄청 빠르고 정확해! −4 − 10 = −14, −4 − 11 = −15야.'),
        ElemCoachingOption(label: 'B', text: 'a = −10, −11', feedback: '중심이 a = 0이 아니라 a = −2(x = −1)야! 대칭 변환은 a′ = −4 − a이므로 −14, −15가 맞아.'),
      ],
      correctIndex: 0,
      keyTakeaway: '대칭 중심 a = −2 ⇒ 왼쪽 해 a = −14, −15.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 네 값의 합 구하기',
      horongPrompt: '−15 + (−14) + 10 + 11의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '0', feedback: '대칭 중심이 0이 아니라 −2라서 합은 4 × (−2) = −8이야!'),
        ElemCoachingOption(label: 'B', text: '−8', feedback: '완벽해! 대칭쌍 평균이 −2이고 4개이므로 (−2) × 4 = −8로 바로 검산도 돼!'),
      ],
      correctIndex: 1,
      keyTakeaway: '합 = −15 − 14 + 10 + 11 = −8.',
    ),
  ],
  finalSummary: '|2x − a| + |x + b| ≤ K는 계수 큰 쪽 x = {a/2}가 최솟점이고 중심 a = −2b에 대칭이다. 한쪽 경계(짝수·홀수)를 찾고 대칭쌍으로 합을 검산하자.',
);

const h1IneqCoach05 = ElemCoachingScript(
  typeId: 'h1_ineq_hd_05',
  problemTitle: '치환 부등식과 대칭축의 홀수 정수해',
  representativeProblem:
      '정수 a에 대하여 x에 대한 부등식 (x² − 4x − a)(x² − 4x − a − 5) ≤ 0을 만족시키는 정수 x의 개수가 5가 되도록 하는 모든 정수 a의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 공통부분 치환으로 구간 부등식 만들기',
      horongPrompt: 't = x² − 4x = (x − 2)² − 4로 치환하면 (t − a)(t − a − 5) ≤ 0이야. 이건 t에 대해 어떤 범위일까?',
      options: [
        ElemCoachingOption(label: 'A', text: 't ≤ a 또는 t ≥ a + 5', feedback: '부등호가 ≤ 0이므로 두 근 사이의 구간 a ≤ t ≤ a + 5야.'),
        ElemCoachingOption(label: 'B', text: 'a ≤ t ≤ a + 5 (길이 5인 닫힌 구간)', feedback: '정확해! 이제 정수 x를 넣었을 때 나오는 t값들이 이 길이 5 구간에 몇 개 들어가는지만 세면 돼!'),
      ],
      correctIndex: 1,
      keyTakeaway: 't = (x − 2)² − 4가 [a, a + 5] 안에 들어가는 정수 x가 5개.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 왜 「홀수 개(5개)」가 결정적 단서일까?',
      horongPrompt: 't = (x − 2)² − 4는 x = 2에 대칭이야! x = 2를 제외한 모든 정수 x는 (1, 3), (0, 4), (−1, 5)처럼 짝을 이루어 같은 t값을 가져. 그럼 해가 홀수 개(5개)이려면 반드시 어떤 점이 포함돼야 할까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'x = 2가 빠져도 5개를 만들 수 있다.', feedback: 'x = 2가 빠지면 나머지는 모두 대칭쌍(2개씩)이라 정수해 개수가 무조건 짝수가 돼!'),
        ElemCoachingOption(label: 'B', text: '꼭짓점 x = 2 (t = −4)가 반드시 포함되고, 좌우로 2쌍(t = −3, t = 0)까지 포함돼야 한다!', feedback: '최고의 통찰이야! 1 + 2 + 2 = 5개이므로 포함되는 t값은 {−4, −3, 0}, 제외되는 다음 값은 t = 5야.'),
      ],
      correctIndex: 1,
      keyTakeaway: 't ∈ {−4, −3, 0} 포함, t = 5 제외.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 정수 a의 부등식 세우기',
      horongPrompt: '구간 [a, a + 5]가 {−4, −3, 0}을 모두 포함하고 5는 포함하지 않으려면?',
      options: [
        ElemCoachingOption(label: 'A', text: 'a ≤ −4 그리고 0 ≤ a + 5 < 5 ⇒ −5 ≤ a ≤ −4', feedback: '정확해! 따라서 정수 a는 −5와 −4 두 개뿐이야.'),
        ElemCoachingOption(label: 'B', text: '−5 ≤ a ≤ 0', feedback: 'a = −3이면 t = −4(x = 2)가 빠져서 해가 4개로 줄어들어! 반드시 a ≤ −4여야 해.'),
      ],
      correctIndex: 0,
      keyTakeaway: 'a ∈ {−5, −4}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 정수 a의 합',
      horongPrompt: '(−5) + (−4)의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '−9', feedback: '완벽해! 대칭축 덕분에 경우의 수가 단번에 압축됐어.'),
        ElemCoachingOption(label: 'B', text: '−4', feedback: 'a = −5일 때 [−5, 0]에도 t = −4, −3, 0이 딱 들어가서 5개가 돼! 둘 다 더해 −9야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '(−5) + (−4) = −9.',
    ),
  ],
  finalSummary: '대칭축이 정수인 이차식 치환 부등식에서 정수해가 홀수 개이면 꼭짓점이 반드시 포함된다. 정수 x의 함숫값 표 {−4, −3, 0, 5, …}를 적어 구간 경계를 잡자.',
);

const h1IneqCoach06 = ElemCoachingScript(
  typeId: 'h1_ineq_hd_06',
  problemTitle: '연립이차부등식과 무리수 경계 비교',
  representativeProblem:
      '정수 a에 대하여 x에 대한 연립부등식 x² − 4x + 3 ≤ 0, x² − 2ax + a² − a ≤ 0의 해가 되는 정수 x의 개수가 2가 되도록 하는 모든 정수 a의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 첫째 부등식으로 정수 후보 3개 고정하기',
      horongPrompt: '첫째 식 (x − 1)(x − 3) ≤ 0을 만족하는 정수는 x = 1, 2, 3 세 개뿐이야! 둘째 식 (x − a)² ≤ a를 굳이 무리수 근으로 풀지 않고 더 쉽게 보는 방법은?',
      options: [
        ElemCoachingOption(label: 'A', text: '후보 x = 1, 2, 3을 직접 (x − a)² ≤ a에 넣어 성립하는 개수가 2개인 정수 a를 찾는다!', feedback: '엄청 똑똑해! 어차피 후보가 3개뿐이니까 직접 대입하면 무리수 근사 실수가 0%야.'),
        ElemCoachingOption(label: 'B', text: 'a ± √{a}를 소수 첫째 자리까지 일일이 근사한다.', feedback: '근사로도 되지만 x = 1, 2, 3을 (x − a)² ≤ a에 넣는 게 10배 빠르고 오차가 없어!'),
      ],
      correctIndex: 0,
      keyTakeaway: '후보 x ∈ {1, 2, 3} 중 (x − a)² ≤ a를 만족하는 개수가 정확히 2개인 a 찾기.',
    ),
    ElemCoachingStep(
      title: 'Step 2. a ≤ 0과 a = 1, 2 확인하기',
      horongPrompt: 'a < 0이면 (x − a)² ≥ 0 > a라 해가 없어. a = 0이면 x = 0이라 0개. 이제 a = 1과 a = 2를 넣으면 {1, 2, 3} 중 몇 개가 통과할까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'a = 1 → {1, 2} (2개 합격!), a = 2 → {1, 2, 3} (3개 탈락!)', feedback: '정확해! a = 2일 때는 (1−2)²=1≤2, (2−2)²=0≤2, (3−2)²=1≤2라 3개 전부 통과해 버려.'),
        ElemCoachingOption(label: 'B', text: 'a = 1, 2 모두 2개 합격이다.', feedback: 'a = 2에서는 1, 2, 3 세 개 모두 (x − 2)² ≤ 2를 만족해 3개가 돼!'),
      ],
      correctIndex: 0,
      keyTakeaway: 'a = 1 합격(2개), a = 2 탈락(3개).',
    ),
    ElemCoachingStep(
      title: 'Step 3. a = 3, 4, 5 확인하기 (a = 4 함정 주의!)',
      horongPrompt: 'a = 3이면 {2, 3} (2개 합격!). 그럼 a = 4와 a = 5는 어떨까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'a = 4에서는 x = 3 하나뿐이라 탈락이다.', feedback: 'a = 4에 x = 2를 넣어 봐! (2 − 4)² = 4 ≤ 4로 등호가 딱 성립해 x = 2도 해가 돼!'),
        ElemCoachingOption(label: 'B', text: 'a = 4 → (2−4)²=4≤4, (3−4)²=1≤4로 {2, 3} 2개 합격! a = 5 → {3} 1개 탈락!', feedback: '제일 많이 놓치는 a = 4를 정확히 잡았어! a − √{a} = 4 − 2 = 2라서 x = 2가 딱 경계에 걸려 포함돼!'),
      ],
      correctIndex: 1,
      keyTakeaway: 'a = 3 합격, a = 4 합격(경계 x = 2 포함!), a ≥ 5 탈락.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 모든 정수 a의 합',
      horongPrompt: '합격한 정수 a = 1, 3, 4의 합은?',
      options: [
        ElemCoachingOption(label: 'A', text: '1 + 3 = 4', feedback: 'a = 4에서 (2 − 4)² = 4 ≤ 4를 놓쳤어! 1 + 3 + 4 = 8이야.'),
        ElemCoachingOption(label: 'B', text: '1 + 3 + 4 = 8', feedback: '완벽해! 경계 등호 a = 4까지 깔끔하게 챙겼어.'),
      ],
      correctIndex: 1,
      keyTakeaway: '1 + 3 + 4 = 8.',
    ),
  ],
  finalSummary: '한쪽 부등식의 정수 후보가 적으면 무리수 근사 대신 후보 정수를 직접 대입해 개수를 세자. 특히 완전제곱수 a = 4처럼 경계에 등호가 걸리는 순간을 놓치지 말자.',
);

const h1IneqCoach07 = ElemCoachingScript(
  typeId: 'h1_ineq_hd_07',
  problemTitle: '이차부등식과 절댓값 V자 그래프의 정수해',
  representativeProblem:
      '정수 k에 대하여 x에 대한 부등식 x² − 4x + 3 ≤ |x − k|를 만족시키는 정수 x의 개수가 4가 되도록 하는 모든 정수 k의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. k와 무관하게 항상 해가 되는 정수 찾기',
      horongPrompt: '좌변 f(x) = (x − 1)(x − 3)과 우변 |x − k| ≥ 0을 비교해 보자. k가 어떤 정수든 f(x) ≤ 0인 x는 무조건 해가 돼! 그런 정수는 몇 개일까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'x = 1, 2, 3 세 개는 언제나 해가 된다!', feedback: '엄청난 단서야! 이미 3개가 확보됐으니, 바깥 정수 중에서 딱 1개만 추가로 해가 되면 전체가 4개가 돼!'),
        ElemCoachingOption(label: 'B', text: 'x = 2 한 개만 항상 해가 된다.', feedback: 'f(1) = f(3) = 0 ≤ |x − k|이므로 x = 1, 2, 3 세 개가 항상 해가 돼!'),
      ],
      correctIndex: 0,
      keyTakeaway: 'x = 1, 2, 3은 k에 관계없이 항상 해(3개 확보).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 추가로 1개만 더 들어올 수 있는 바깥 정수 확인',
      horongPrompt: '바깥 정수의 함숫값은 f(0) = f(4) = 3, f(−1) = f(5) = 8이야. 대칭축 x = 2의 오른쪽(k ≥ 3)으로 V자 꼭짓점 k를 옮기면 x = 0과 x = 4 중 어느 쪽이 더 쉽게 |x − k| ≥ 3을 만족할까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'k = 2일 때 x = 0, 4 중 하나만 통과한다.', feedback: 'k = 2는 대칭이라 |0 − 2| = |4 − 2| = 2 < 3이므로 둘 다 탈락해서 해가 3개뿐이야!'),
        ElemCoachingOption(label: 'B', text: 'k ≥ 3이면 x = 0이 k에서 멀어져서 |0 − k| = k ≥ 3(항상 통과!), 대신 x = 4와 x = −1은 막혀야 한다.', feedback: '완벽한 논리야! k ≥ 3일 때 x = 0은 통과하고, x = −1(|−1 − k| = k + 1 < 8 → k ≤ 6)과 x = 4(|4 − k| < 3 → 2 ≤ k ≤ 6)가 막히면 딱 4개야!'),
      ],
      correctIndex: 1,
      keyTakeaway: 'k ≥ 3에서 추가 1개(x = 0만) 조건: 3 ≤ k ≤ 6.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 대칭성으로 k ≤ 1 쪽까지 모두 모으기',
      horongPrompt: 'f(x)는 x = 2 대칭이므로 k를 4 − k로 바꿔도 정수해 개수가 완전히 똑같아! k = 3, 4, 5, 6에 대칭인 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: 'k = 1, 0, −1, −2 (총 8개의 정수 k)', feedback: '정확해! k = −2, −1, 0, 1에서는 x = 4만 추가로 통과해서 4개가 돼.'),
        ElemCoachingOption(label: 'B', text: 'k = −3, −4, −5, −6', feedback: '대칭축이 x = 2이므로 대칭 변환은 4 − k야! 4 − 3 = 1부터 4 − 6 = −2까지야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '가능한 정수 k ∈ {−2, −1, 0, 1, 3, 4, 5, 6}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 8개 정수 k의 합 구하기',
      horongPrompt: '평균이 2인 대칭쌍 4개(총 8개)의 합은?',
      options: [
        ElemCoachingOption(label: 'A', text: '18', feedback: 'k = 2는 해가 3개라 빠져 있어! 4쌍 × 4 = 16이야.'),
        ElemCoachingOption(label: 'B', text: '8 × 2 = 16', feedback: '깔끔해! 대칭성 덕분에 암산으로도 16이 완벽히 검증돼.'),
      ],
      correctIndex: 1,
      keyTakeaway: '합 = 16.',
    ),
  ],
  finalSummary: 'f(x) ≤ |x − k|의 정수해 문제는 ① f(x) ≤ 0인 고정 해를 먼저 확보하고 ② 바깥 정수의 함숫값 f(0), f(−1)과 거리 |x − k|를 비교한 뒤 ③ 포물선 축 대칭으로 반대쪽까지 한 번에 구하자.',
);

// ───────────────────────── h1_equation_advanced.dart 연결용 헬퍼 ─────────────────────────

ElemAdvancedItem h1IneqGenLv2(Random r) => _pick(r, _t203Bank);
ElemAdvancedItem h1IneqGenLv3(Random r, int sub) => sub == 0 ? _pick(r, _t201Bank) : _pick(r, _t204Bank);
ElemAdvancedItem h1IneqGenLv4(Random r, int sub) => switch (sub) {
  0 => _pick(r, _t202Bank),
  1 => _pick(r, _t205Bank),
  _ => _pick(r, _t206Bank),
};
ElemAdvancedItem h1IneqGenLv5(Random r) => _pick(r, _t207Bank);
