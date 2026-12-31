/// 고1 「원의 방정식」 · 「도형의 이동」 03권 고난도 추가 유형 (03권 09~15번, 7유형 · 35문항).
///
/// 홍련(도토) 입력 지침:
/// - h1_circle_advanced.dart:
///   기존 Lv2~Lv4의 기존 3유형(슬롯 0, 1, 2)과 ID를 절대 변경하지 말고,
///   Lv2 끝에 03-10(슬롯 3), Lv3 끝에 03-09(슬롯 3), Lv4 끝에 03-11(슬롯 3)을 추가하며,
///   Lv5 최상위(ElemAdvancedLevel.challenge)를 신설해 03-12(슬롯 0), 03-13(슬롯 1)을 연결한다.
/// - data/high1_movement.dart (h1MovementLadder):
///   기존 Lv2~Lv5(각 1슬롯)가 이미 존재하므로 Lv5를 신설하지 말고 기존 슬롯 0 뒤에 append한다!
///   기존 _appliedMovement / _sameEndpoint는 index의 짝/홀 변형을 쓰므로,
///   결합 gen에서 기존 쪽에 index ~/ 2를 넘기고 plan 슬롯은 기존 [0, 2], 신규 [1]로 지정한다.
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

// ───────────────────────── h1-circle Lv 2 응용: 03-10 ─────────────────────────

const _t310Bank = <_Q>[
  (
    '두 원 C₁ : x² + y² = 9, C₂ : (x − a)² + (y − 4)² = 25가 서로 다른 두 점에서 만나도록 하는 모든 자연수 a의 값의 합은?',
    '21',
    ['15', '18', '21', '28', '36'],
    '중심거리 d = √{a² + 16}, 두 반지름 r₁ = 3, r₂ = 5예요. 두 교점 조건 2 < √{a² + 16} < 8에서 4 < a² + 16 < 64 ⇒ a² < 48이므로 자연수 a는 1, 2, 3, 4, 5, 6이고 합은 21이에요.',
  ),
  (
    '두 원 C₁ : x² + y² = 4, C₂ : (x − a)² + (y − 3)² = 25가 서로 다른 두 점에서 만나도록 하는 모든 자연수 a의 값의 합은?',
    '21',
    ['15', '18', '21', '24', '28'],
    '3 < √{a² + 9} < 7에서 9 < a² + 9 < 49 ⇒ 0 < a² < 40이므로 자연수 a는 1, 2, 3, 4, 5, 6이고 합은 21이에요.',
  ),
  (
    '두 원 C₁ : x² + y² = 16, C₂ : (x − a)² + (y − 3)² = 25가 서로 다른 두 점에서 만나도록 하는 모든 자연수 a의 값의 합은?',
    '36',
    ['28', '32', '36', '40', '45'],
    '1 < √{a² + 9} < 9에서 1 < a² + 9 < 81 ⇒ a² < 72이므로 자연수 a는 1~8이고 합은 36이에요.',
  ),
  (
    '두 원 C₁ : x² + y² = 9, C₂ : (x − a)² + (y − 6)² = 25가 서로 다른 두 점에서 만나도록 하는 모든 자연수 a의 값의 합은?',
    '15',
    ['10', '12', '15', '18', '21'],
    '2 < √{a² + 36} < 8에서 a² + 36 < 64 ⇒ a² < 28이므로 자연수 a는 1~5이고 합은 15예요.',
  ),
  (
    '두 원 C₁ : x² + y² = 1, C₂ : (x − a)² + (y − 4)² = 25가 서로 다른 두 점에서 만나도록 하는 모든 자연수 a의 값의 합은?',
    '10',
    ['6', '10', '14', '15', '21'],
    '4 < √{a² + 16} < 6에서 16 < a² + 16 < 36 ⇒ 0 < a² < 20이므로 자연수 a는 1, 2, 3, 4이고 합은 10이에요.',
  ),
];

// ───────────────────────── h1-circle Lv 3 심화 Lv1: 03-09 ─────────────────────────

const _t309Bank = <_Q>[
  (
    '두 원 C₁ : x² + y² = 25, C₂ : x² + y² − 6x − 8y + k = 0의 공통현의 길이가 8이 되도록 하는 모든 실수 k의 값의 합은?',
    '−50',
    ['−60', '−50', '−40', '−25', '50'],
    '공통현 직선 6x + 8y − (25 + k) = 0에서 원점 O까지 거리 d = {|25 + k|/10}이에요. 현의 길이 8 = 2√{25 − d²}에서 d = 3 ⇒ |25 + k| = 30 ⇒ k = 5 또는 k = −55예요. 둘 다 C₂의 반지름² = 25 − k > 0을 만족하므로 합은 −50이에요.',
  ),
  (
    '두 원 C₁ : x² + y² = 25, C₂ : x² + y² − 6x − 8y + k = 0의 공통현의 길이가 6이 되도록 하는 모든 실수 k의 값의 합은?',
    '−50',
    ['−60', '−50', '−40', '−30', '50'],
    'd = 4 ⇒ |25 + k| = 40 ⇒ k = 15 또는 k = −65(둘 다 25 − k > 0)이므로 합은 −50이에요.',
  ),
  (
    '두 원 C₁ : x² + y² = 100, C₂ : x² + y² − 12x − 16y + k = 0의 공통현의 길이가 16이 되도록 하는 모든 실수 k의 값의 합은?',
    '−200',
    ['−240', '−200', '−160', '−100', '200'],
    '공통현 12x + 16y − (100 + k) = 0에서 d = {|100 + k|/20} = 6 ⇒ k = 20 또는 k = −220(둘 다 반지름² = 100 − k > 0)이므로 합은 −200이에요.',
  ),
  (
    '두 원 C₁ : x² + y² = 169, C₂ : x² + y² − 10x − 24y + k = 0의 공통현의 길이가 24가 되도록 하는 모든 실수 k의 값의 합은?',
    '−338',
    ['−360', '−338', '−300', '−169', '338'],
    'd = {|169 + k|/26} = 5 ⇒ k = −39 또는 k = −299(둘 다 169 − k > 0)이므로 합은 −338이에요.',
  ),
  (
    '두 원 C₁ : x² + y² = 25, C₂ : x² + y² − 8x − 6y + k = 0의 공통현의 길이가 8이 되도록 하는 모든 실수 k의 값의 합은?',
    '−50',
    ['−60', '−50', '−40', '−25', '50'],
    'd = {|25 + k|/10} = 3 ⇒ k = 5 또는 k = −55이므로 합은 −50이에요.',
  ),
];

// ───────────────────────── h1-circle Lv 4 심화 Lv2: 03-11 ─────────────────────────

const _t311Bank = <_Q>[
  (
    '좌표평면 위의 원 C : (x − 2)² + (y − 1)² = 16 위의 점 P와 점 A(k, 1) 사이의 거리의 최댓값과 최솟값의 합이 10이 되도록 하는 모든 실수 k의 값의 곱은?',
    '−21',
    ['−24', '−21', '−18', '−12', '21'],
    '중심 (2, 1), 반지름 r = 4이고 중심거리 d = |k − 2|예요. 원 밖(d ≥ 4)이면 (d + 4) + (d − 4) = 2d = 10 ⇒ d = 5 ⇒ k = 7 또는 −3! 원 안(d < 4)이면 (4 + d) + (4 − d) = 8 ≠ 10이라 해가 없어요. 따라서 곱은 7 × (−3) = −21이에요.',
  ),
  (
    '좌표평면 위의 원 C : (x − 3)² + (y − 1)² = 16 위의 점 P와 점 A(k, 1) 사이의 거리의 최댓값과 최솟값의 합이 12가 되도록 하는 모든 실수 k의 값의 곱은?',
    '−27',
    ['−36', '−27', '−18', '−9', '27'],
    '원 밖(d ≥ 4)에서 2d = 12 ⇒ |k − 3| = 6 ⇒ k = 9 또는 −3이므로 곱은 −27이에요.',
  ),
  (
    '좌표평면 위의 원 C : (x − 1)² + (y − 2)² = 9 위의 점 P와 점 A(k, 2) 사이의 거리의 최댓값과 최솟값의 합이 10이 되도록 하는 모든 실수 k의 값의 곱은?',
    '−24',
    ['−25', '−24', '−20', '−16', '24'],
    'r = 3, 원 밖에서 2d = 10 ⇒ |k − 1| = 5 ⇒ k = 6 또는 −4이므로 곱은 −24예요.',
  ),
  (
    '좌표평면 위의 원 C : (x − 2)² + (y − 3)² = 9 위의 점 P와 점 A(k, 3) 사이의 거리의 최댓값과 최솟값의 합이 12가 되도록 하는 모든 실수 k의 값의 곱은?',
    '−32',
    ['−36', '−32', '−28', '−24', '32'],
    'r = 3, 원 밖에서 2d = 12 ⇒ |k − 2| = 6 ⇒ k = 8 또는 −4이므로 곱은 −32예요.',
  ),
  (
    '좌표평면 위의 원 C : (x − 4)² + (y − 1)² = 25 위의 점 P와 점 A(k, 1) 사이의 거리의 최댓값과 최솟값의 합이 14가 되도록 하는 모든 실수 k의 값의 곱은?',
    '−33',
    ['−49', '−35', '−33', '−21', '33'],
    'r = 5, 원 밖에서 2d = 14 ⇒ |k − 4| = 7 ⇒ k = 11 또는 −3이므로 곱은 −33이에요.',
  ),
];

// ───────────────────────── h1-circle Lv 5 최상위: 03-12, 03-13 ─────────────────────────

const _t312Bank = <_Q>[
  (
    '원 x² + y² = 25와 직선 3x + 4y + k = 0이 서로 다른 두 점에서 만날 때, 잘린 현의 길이가 정수가 되도록 하는 정수 k의 개수는?',
    '5',
    ['3', '5', '7', '9', '11'],
    '원점까지 거리 d = {|k|/5} < 5이고 현의 길이 L = 2√{25 − d²} = {2/5}√{625 − k²}이에요. L이 정수이려면 625 − k² = 25m²/4 꼴이어야 하므로 k = 0(L=10), k = ±15(L=8), k = ±20(L=6)으로 총 5개예요!',
  ),
  (
    '원 x² + y² = 625와 직선 3x + 4y + k = 0이 서로 다른 두 점에서 만날 때, 잘린 현의 길이가 정수가 되도록 하는 정수 k의 개수는?',
    '9',
    ['5', '7', '9', '11', '13'],
    'L = {2/5}√{15625 − k²}이 정수가 되는 정수 k는 0, ±35, ±75, ±100, ±120의 9개예요.',
  ),
  (
    '원 x² + y² = 100과 직선 3x + 4y + k = 0이 서로 다른 두 점에서 만날 때, 잘린 현의 길이가 정수가 되도록 하는 정수 k의 개수는?',
    '5',
    ['3', '5', '7', '9', '11'],
    'L = {2/5}√{2500 − k²}이 정수가 되는 정수 k는 0(L=20), ±30(L=16), ±40(L=12)으로 총 5개예요.',
  ),
  (
    '원 x² + y² = 169와 직선 5x + 12y + k = 0이 서로 다른 두 점에서 만날 때, 잘린 현의 길이가 정수가 되도록 하는 정수 k의 개수는?',
    '5',
    ['3', '5', '7', '9', '11'],
    'L = {2/13}√{28561 − k²}이 정수가 되는 정수 k는 0(L=26), ±65(L=24), ±156(L=10)으로 총 5개예요.',
  ),
  (
    '원 x² + y² = 625와 직선 4x + 3y + k = 0이 서로 다른 두 점에서 만날 때, 잘린 현의 길이가 정수가 되도록 하는 정수 k의 개수는?',
    '9',
    ['5', '7', '9', '11', '13'],
    '3x + 4y와 대칭 구조이므로 정수 k는 0, ±35, ±75, ±100, ±120의 9개예요.',
  ),
];

const _t313Bank = <_Q>[
  (
    '원 C : x² + y² = 25 위의 점 P와 직선 l : 3x + 4y − 20 = 0 사이의 거리가 음이 아닌 정수가 되도록 하는 점 P의 개수는?',
    '20',
    ['16', '18', '19', '20', '22'],
    '원점에서 직선까지 거리 d₀ = {20/5} = 4 < 5이므로 직선이 원을 잘라요! 거리 0인 교점 2개, 직선의 원점 반대쪽(최대거리 1): 거리 1인 접점 1개, 원점 쪽(최대거리 9): 거리 1~8은 각 2개씩(16개), 거리 9인 접점 1개! 총 2 + 1 + 16 + 1 = 20개예요.',
  ),
  (
    '원 C : x² + y² = 25 위의 점 P와 직선 l : 3x + 4y − 15 = 0 사이의 거리가 음이 아닌 정수가 되도록 하는 점 P의 개수는?',
    '20',
    ['16', '18', '19', '20', '22'],
    'd₀ = 3이므로 거리 0(2개), 반대쪽(최대 2): 거리 1(2개)+거리 2(1개), 원점쪽(최대 8): 거리 1~7(14개)+거리 8(1개). 합은 2 + 3 + 15 = 20개예요.',
  ),
  (
    '원 C : x² + y² = 25 위의 점 P와 직선 l : 3x + 4y − 10 = 0 사이의 거리가 음이 아닌 정수가 되도록 하는 점 P의 개수는?',
    '20',
    ['16', '18', '19', '20', '22'],
    'd₀ = 2이므로 거리 0(2개), 반대쪽(최대 3): 5개, 원점쪽(최대 7): 13개. 총 20개예요.',
  ),
  (
    '원 C : x² + y² = 25 위의 점 P와 직선 l : 3x + 4y − 25 = 0 사이의 거리가 음이 아닌 정수가 되도록 하는 점 P의 개수는?',
    '20',
    ['18', '19', '20', '21', '22'],
    'd₀ = 5(접선!)이므로 거리 0(1개), 거리 1~9(각 2개 = 18개), 거리 10(1개). 총 20개예요!',
  ),
  (
    '원 C : x² + y² = 36 위의 점 P와 직선 l : 3x + 4y − 20 = 0 사이의 거리가 음이 아닌 정수가 되도록 하는 점 P의 개수는?',
    '24',
    ['20', '22', '23', '24', '26'],
    'r = 6, d₀ = 4이므로 거리 0(2개), 반대쪽(최대 2): 3개, 원점쪽(최대 10): 19개. 총 24개(항상 4r개!)예요.',
  ),
];

// ───────────────────────── h1-movement Lv 3 심화 Lv1: 03-14 ─────────────────────────

const _t314Bank = <_Q>[
  (
    '좌표평면 위의 두 점 A(1, 5), B(3, 4)와 직선 l : x − y − 1 = 0 위를 움직이는 점 P에 대하여 AP + BP가 최소가 되도록 하는 점 P를 P₀라 하자. 선분 AP₀의 길이가 {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '32',
    ['23', '27', '32', '35', '39'],
    'A, B는 모두 x − y − 1 < 0 쪽(같은 쪽)에 있어요. A(1, 5)를 직선 x − y − 1 = 0에 대칭이동한 점은 A′(6, 0)이에요. 직선 A′B와 l의 교점 P₀에서 AP₀ = A′P₀이고 닮음비로 AP₀ = {25/7}이므로 p + q = 32예요.',
  ),
  (
    '좌표평면 위의 두 점 A(0, 6), B(3, 4)와 직선 l : x − y = 0 위를 움직이는 점 P에 대하여 AP + BP가 최소가 되도록 하는 점 P를 P₀라 하자. 선분 AP₀의 길이가 {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '37',
    ['29', '33', '37', '41', '45'],
    'A′(6, 0)과 B(3, 4) 사이 거리는 5이고, 직선 A′B와 y = x의 교점은 P₀({24/7}, {24/7})이에요. AP₀ = A′P₀ = {30/7}이므로 p + q = 37이에요.',
  ),
  (
    '좌표평면 위의 두 점 A(1, 5), B(1, 4)와 직선 l : x − y = 0 위를 움직이는 점 P에 대하여 AP + BP가 최소가 되도록 하는 점 P를 P₀라 하자. 선분 AP₀의 길이가 {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '27',
    ['21', '24', '27', '30', '33'],
    'A′(5, 1)과 B(1, 4) 사이 거리는 5, 교점 P₀({19/7}, {19/7})에서 AP₀ = {20/7}이므로 p + q = 27이에요.',
  ),
  (
    '좌표평면 위의 두 점 A(0, 5), B(3, 3)과 직선 l : x − y − 1 = 0 위를 움직이는 점 P에 대하여 AP + BP가 최소가 되도록 하는 점 P를 P₀라 하자. 선분 AP₀의 길이가 {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '37',
    ['29', '33', '37', '41', '45'],
    'A′(6, −1)과 B(3, 3) 사이 거리는 5, l과의 교점 P₀에서 AP₀ = {30/7}이므로 p + q = 37이에요.',
  ),
  (
    '좌표평면 위의 두 점 A(0, 12), B(0, 5)와 직선 l : x − y = 0 위를 움직이는 점 P에 대하여 AP + BP가 최소가 되도록 하는 점 P를 P₀라 하자. 선분 AP₀의 길이가 {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '173',
    ['153', '163', '173', '183', '193'],
    'A′(12, 0)과 B(0, 5) 사이 거리는 13, 교점 P₀({60/17}, {60/17})에서 AP₀ = {156/17}이므로 p + q = 173이에요.',
  ),
];

// ───────────────────────── h1-movement Lv 5 최상위: 03-15 ─────────────────────────

const _t315Bank = <_Q>[
  (
    '원 C : (x − 1)² + (y − 3)² = 25를 x축에 대하여 대칭이동한 원을 C₁이라 하고, 원 C₁을 직선 y = x + a에 대하여 대칭이동한 원을 C₂라 하자. 두 원 C와 C₂의 공통현의 길이가 8이 되도록 하는 모든 실수 a의 값의 합은?',
    '−2',
    ['−6', '−4', '−2', '2', '4'],
    'C의 중심 (1, 3) → C₁의 중심 (1, −3) → y = x + a 대칭이동한 C₂의 중심은 (−3 − a, 1 + a)예요. 반지름이 모두 5이므로 공통현 길이 8 ⇔ 중심거리 = 6! (4 + a)² + (2 − a)² = 36 ⇒ a² + 2a − 8 = 0이므로 모든 실수 a의 합은 −2예요.',
  ),
  (
    '원 C : (x − 2)² + (y − 3)² = 25를 x축에 대하여 대칭이동한 원을 C₁이라 하고, 원 C₁을 직선 y = x + a에 대하여 대칭이동한 원을 C₂라 하자. 두 원 C와 C₂의 공통현의 길이가 8이 되도록 하는 모든 실수 a의 값의 합은?',
    '−4',
    ['−6', '−4', '−2', '2', '4'],
    'C₂의 중심 (−3 − a, 2 + a)와 C(2, 3) 사이 거리² = (5 + a)² + (1 − a)² = 36 ⇒ 2a² + 8a − 10 = 0이므로 합은 −4예요.',
  ),
  (
    '원 C : (x − 3)² + (y − 2)² = 25를 x축에 대하여 대칭이동한 원을 C₁이라 하고, 원 C₁을 직선 y = x + a에 대하여 대칭이동한 원을 C₂라 하자. 두 원 C와 C₂의 공통현의 길이가 8이 되도록 하는 모든 실수 a의 값의 합은?',
    '−6',
    ['−8', '−6', '−4', '−2', '6'],
    'C₂의 중심 (−2 − a, 3 + a)와 C(3, 2) 사이 거리² = (5 + a)² + (−1 − a)² = 36 ⇒ 2a² + 12a − 10 = 0이므로 합은 −6이에요.',
  ),
  (
    '원 C : (x − 1)² + (y − 4)² = 25를 x축에 대하여 대칭이동한 원을 C₁이라 하고, 원 C₁을 직선 y = x + a에 대하여 대칭이동한 원을 C₂라 하자. 두 원 C와 C₂의 공통현의 길이가 6이 되도록 하는 모든 실수 a의 값의 합은?',
    '−2',
    ['−6', '−4', '−2', '2', '4'],
    '공통현 길이 6 ⇔ 중심거리 = 8! C₂ 중심 (−4 − a, 1 + a)와 C(1, 4) 사이 거리² = (5 + a)² + (3 − a)² = 64 ⇒ 2a² + 4a − 30 = 0이므로 합은 −2예요.',
  ),
  (
    '원 C : (x + 2)² + (y − 3)² = 25를 x축에 대하여 대칭이동한 원을 C₁이라 하고, 원 C₁을 직선 y = x + a에 대하여 대칭이동한 원을 C₂라 하자. 두 원 C와 C₂의 공통현의 길이가 8이 되도록 하는 모든 실수 a의 값의 합은?',
    '4',
    ['−4', '−2', '2', '4', '6'],
    'C₂ 중심 (−3 − a, −2 + a)와 C(−2, 3) 사이 거리² = (1 + a)² + (5 − a)² = 36 ⇒ 2a² − 8a − 10 = 0이므로 합은 4예요.',
  ),
];

// ───────────────────────── 단계별 유추 코칭 대본 (7유형) ─────────────────────────

const h1CircleCoach10 = ElemCoachingScript(
  typeId: 'h1_cir_hd_10',
  problemTitle: '두 원의 위치 관계 (서로 다른 두 교점)',
  representativeProblem:
      '두 원 C₁ : x² + y² = 9, C₂ : (x − a)² + (y − 4)² = 25가 서로 다른 두 점에서 만나도록 하는 모든 자연수 a의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 두 원이 서로 다른 두 점에서 만날 조건',
      horongPrompt: '두 원의 반지름이 r₁ = 3, r₂ = 5이고 중심거리가 d야. 서로 다른 두 점에서 만나려면 d는 어떤 범위에 있어야 할까?',
      options: [
        ElemCoachingOption(label: 'A', text: '|r₂ − r₁| < d < r₁ + r₂, 즉 2 < d < 8', feedback: '정확해! 내접(d = 2)과 외접(d = 8) 사이라는 뜻이야.'),
        ElemCoachingOption(label: 'B', text: '0 < d < 8', feedback: 'd ≤ 2이면 작은 원이 큰 원 안에 들어가 버려서(내접·내부) 두 점에서 만나지 않아!'),
      ],
      correctIndex: 0,
      keyTakeaway: '2 < d < 8.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 중심거리 d를 a로 표현하고 제곱하기',
      horongPrompt: '중심이 (0, 0)과 (a, 4)이므로 d² = a² + 16이야. 2 < d < 8을 제곱하면?',
      options: [
        ElemCoachingOption(label: 'A', text: '4 < a² + 16 < 64 ⇒ −12 < a² < 48', feedback: '깔끔해! a² ≥ 0이므로 왼쪽 부등식은 자동으로 성립하고 a² < 48만 보면 돼.'),
        ElemCoachingOption(label: 'B', text: '2 < a² + 16 < 8', feedback: 'd가 아니라 d² = a² + 16이므로 2² = 4와 8² = 64와 비교해야 해!'),
      ],
      correctIndex: 0,
      keyTakeaway: 'a² < 48.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 자연수 a 모두 찾기',
      horongPrompt: 'a² < 48을 만족하는 자연수 a는?',
      options: [
        ElemCoachingOption(label: 'A', text: '1, 2, 3, 4, 5, 6, 7', feedback: 'a = 7이면 d² = 49 + 16 = 65 > 64라 두 원이 만나지 않아!'),
        ElemCoachingOption(label: 'B', text: '1, 2, 3, 4, 5, 6 (6² = 36 < 48 < 49 = 7²)', feedback: '정확해! 7은 49 > 48이라 탈락이야.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'a ∈ {1, 2, 3, 4, 5, 6}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 자연수 a의 합 구하기',
      horongPrompt: '1 + 2 + 3 + 4 + 5 + 6의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '28', feedback: '7까지 더한 값이야! 1부터 6까지의 합은 21이야.'),
        ElemCoachingOption(label: 'B', text: '21', feedback: '완벽해! 내접·외접 경계를 정확히 걸러냈어.'),
      ],
      correctIndex: 1,
      keyTakeaway: '합 = 21.',
    ),
  ],
  finalSummary: '두 원의 두 교점 조건은 |r₂ − r₁| < d < r₁ + r₂이다. 제곱해서 중심거리 식을 정리한 뒤 자연수/정수 범위를 깔끔히 세자.',
);

const h1CircleCoach09 = ElemCoachingScript(
  typeId: 'h1_cir_hd_09',
  problemTitle: '두 원의 공통현의 길이와 원의 성립 조건',
  representativeProblem:
      '두 원 C₁ : x² + y² = 25, C₂ : x² + y² − 6x − 8y + k = 0의 공통현의 길이가 8이 되도록 하는 모든 실수 k의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 공통현의 방정식 한 줄로 뽑기',
      horongPrompt: '두 원의 식에서 x² + y²을 소거하면 공통현을 품은 직선이 나와! C₁ − C₂를 계산하면?',
      options: [
        ElemCoachingOption(label: 'A', text: '6x + 8y − (25 + k) = 0', feedback: '정확해! 이제 중심이 원점(0, 0)이고 반지름이 5인 C₁을 기준으로 현의 길이를 쓰면 훨씬 편해!'),
        ElemCoachingOption(label: 'B', text: '6x + 8y + 25 − k = 0', feedback: '부호 주의! (x²+y²−25) − (x²+y²−6x−8y+k) = 6x + 8y − (25 + k) = 0이야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '공통현 직선: 6x + 8y − (25 + k) = 0.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 피타고라스 정리로 원점에서 직선까지 거리 d 구하기',
      horongPrompt: '원 C₁의 반지름이 5이고 현의 길이가 8(절반 = 4)이야. 원점에서 공통현까지 거리 d는 얼마여야 할까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'd = √{25 − 8} = √{17}', feedback: '현의 길이 8의 절반인 4를 제곱해서 빼야 해! √{5² − 4²} = 3이야.'),
        ElemCoachingOption(label: 'B', text: 'd = √{5² − 4²} = 3', feedback: '3-4-5 직각삼각형으로 바로 d = 3이야!'),
      ],
      correctIndex: 1,
      keyTakeaway: 'd = {|25 + k|/10} = 3.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 절댓값 풀고 C₂가 실제 원인지 검증하기!',
      horongPrompt: '|25 + k| = 30에서 k = 5 또는 k = −55야. 여기서 절대 빼먹으면 안 되는 검증은?',
      options: [
        ElemCoachingOption(label: 'A', text: 'C₂ : (x − 3)² + (y − 4)² = 25 − k의 반지름 제곱 25 − k > 0 확인! (둘 다 합격!)', feedback: '고난도 필수 습관이야! k = 5일 때 20 > 0, k = −55일 때 80 > 0이라 둘 다 원이 돼.'),
        ElemCoachingOption(label: 'B', text: 'k는 반드시 양수여야 하므로 k = 5만 택한다.', feedback: 'k는 실수야! k = −55여도 반지름이 √{80}인 아주 멀쩡한 원이야.'),
      ],
      correctIndex: 0,
      keyTakeaway: 'k = 5, −55 모두 25 − k > 0 만족.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 모든 실수 k의 합 구하기',
      horongPrompt: '5 + (−55)의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '50', feedback: '25 + k = ±30이므로 k = −25 ± 30, 합은 −50이야!'),
        ElemCoachingOption(label: 'B', text: '−50', feedback: '완벽해! 절댓값 중심이 −25이므로 두 해의 합은 항상 −50이야.'),
      ],
      correctIndex: 1,
      keyTakeaway: '합 = −50.',
    ),
  ],
  finalSummary: '공통현 문제는 ① 두 식을 빼 공통현 직선 ② 더 단순한 원에서 d = √{r² − (L/2)²} ③ 다른 원의 반지름 제곱 > 0 확인 순서로 풀자.',
);

const h1CircleCoach11 = ElemCoachingScript(
  typeId: 'h1_cir_hd_11',
  problemTitle: '원 위 점과 정점 사이 거리의 최대·최소 (내부/외부 분기)',
  representativeProblem:
      '좌표평면 위의 원 C : (x − 2)² + (y − 1)² = 16 위의 점 P와 점 A(k, 1) 사이의 거리의 최댓값과 최솟값의 합이 10이 되도록 하는 모든 실수 k의 값의 곱을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 점 A가 원의 밖에 있을 때 vs 안에 있을 때!',
      horongPrompt: '원의 중심은 O(2, 1), 반지름 r = 4, 중심거리 d = |k − 2|야. 최댓값은 항상 d + r이지만, 최솟값은 |d − r|이라서 원 밖(d ≥ 4)과 원 안(d < 4)의 합이 완전히 달라져! 각각 얼마일까?',
      options: [
        ElemCoachingOption(label: 'A', text: '위치에 상관없이 항상 2d이다.', feedback: 'd < r이면 최솟값이 r − d라서 합이 2r(지름)이 돼! 꼭 나누어 따져야 해.'),
        ElemCoachingOption(label: 'B', text: '원 밖(d ≥ 4): (d + 4) + (d − 4) = 2d / 원 안(d < 4): (4 + d) + (4 − d) = 8', feedback: '이 분기가 이 문제의 핵심이야! 원 안에 있으면 거리의 합이 항상 지름 8로 고정돼!'),
      ],
      correctIndex: 1,
      keyTakeaway: 'd ≥ 4 ⇒ 합 = 2d, d < 4 ⇒ 합 = 8.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 합이 10이 되는 구간 판별하기',
      horongPrompt: '문제에서 최대 + 최소 = 10이야. 어느 구간에서만 해가 나올까?',
      options: [
        ElemCoachingOption(label: 'A', text: '원 안에서는 합이 8 ≠ 10이므로 해 없음! 원 밖(d ≥ 4)에서만 2d = 10 ⇒ d = 5!', feedback: '정확해! d = 5 ≥ 4이므로 원 밖 조건에도 완벽히 맞아떨어져.'),
        ElemCoachingOption(label: 'B', text: '원 안에서도 2r = 10을 풀 수 있다.', feedback: '반지름 r = 4로 고정되어 있으므로 2r = 8 ≠ 10이야!'),
      ],
      correctIndex: 0,
      keyTakeaway: 'd = |k − 2| = 5.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 실수 k 모두 구하기',
      horongPrompt: '|k − 2| = 5에서 k의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: 'k = 7만 가능', feedback: 'k는 실수이므로 왼쪽으로 5만큼 떨어진 k = −3도 당연히 포함이야!'),
        ElemCoachingOption(label: 'B', text: 'k = 7 또는 k = −3', feedback: '정확해!'),
      ],
      correctIndex: 1,
      keyTakeaway: 'k = 7, −3.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 모든 실수 k의 곱 구하기',
      horongPrompt: '7 × (−3)의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '−21', feedback: '완벽해! 원 안/밖 분기 습관까지 확실히 잡았어.'),
        ElemCoachingOption(label: 'B', text: '−20', feedback: '7 × (−3) = −21이야! 마지막 곱셈 실수를 조심하자.'),
      ],
      correctIndex: 0,
      keyTakeaway: '곱 = −21.',
    ),
  ],
  finalSummary: '원 위 점과 정점 거리의 최대+최소는 d ≥ r이면 2d, d < r이면 2r(지름)이다. 항상 내부·외부 두 경우를 나누어 판별하자.',
);

const h1CircleCoach12 = ElemCoachingScript(
  typeId: 'h1_cir_hd_12',
  problemTitle: '현의 길이가 정수가 되는 정수 k의 개수',
  representativeProblem:
      '원 x² + y² = 25와 직선 3x + 4y + k = 0이 서로 다른 두 점에서 만날 때, 잘린 현의 길이가 정수가 되도록 하는 정수 k의 개수를 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 현의 길이 L을 k에 대한 식으로 나타내기',
      horongPrompt: '원점에서 직선 3x + 4y + k = 0까지 거리 d = {|k|/5}야. 서로 다른 두 점에서 만나려면 |k| < 25이고, 현의 길이 L = 2√{25 − d²}은?',
      options: [
        ElemCoachingOption(label: 'A', text: 'L = {2/5}√{625 − k²} (0 < L ≤ 10)', feedback: '정확해! 분모 5를 바깥으로 꺼내면 √{625 − k²}가 깔끔히 보여.'),
        ElemCoachingOption(label: 'B', text: 'L = √{625 − k²}', feedback: 'd = {|k|/5}이므로 2√{25 − k²/25} = {2/5}√{625 − k²}야!'),
      ],
      correctIndex: 0,
      keyTakeaway: 'L = {2/5}√{625 − k²}, |k| < 25.',
    ),
    ElemCoachingStep(
      title: 'Step 2. L이 정수일 때 k²의 부정방정식 세우기',
      horongPrompt: '5L = 2√{625 − k²}을 양변 제곱하면 4k² + 25L² = 2500이야! 여기서 L의 짝수·홀수 성질이 바로 보이는데?',
      options: [
        ElemCoachingOption(label: 'A', text: 'L은 1부터 10까지 모든 정수가 다 가능하다.', feedback: 'L이 홀수면 25L²이 홀수인데 2500 − 4k²은 짝수라 정수 k가 절대 나올 수 없어!'),
        ElemCoachingOption(label: 'B', text: '4k²와 2500이 모두 4의 배수이므로 25L²도 4의 배수 ⇒ L은 반드시 짝수(L = 2m)!', feedback: '대단한 수론 직관이야! L = 2m을 넣으면 k² + 25m² = 625 ⇒ (k)² + (5m)² = 25²이라는 피타고라스 방정식이 돼!'),
      ],
      correctIndex: 1,
      keyTakeaway: 'L = 2m ⇒ k² + (5m)² = 25² (1 ≤ m ≤ 5).',
    ),
    ElemCoachingStep(
      title: 'Step 3. 피타고라스 쌍으로 모든 정수 k 찾기',
      horongPrompt: 'k² = 25² − (5m)² = 25(25 − m²)이 완전제곱수가 되는 m ∈ {1, 2, 3, 4, 5}는?',
      options: [
        ElemCoachingOption(label: 'A', text: 'm = 5(k = 0), m = 4(k = 15), m = 3(k = 20) 총 3개', feedback: 'k는 음의 정수도 가능해! ±15, ±20을 잊지 말고 모두 세야 해.'),
        ElemCoachingOption(label: 'B', text: 'm = 5(k = 0), m = 4(k = ±15), m = 3(k = ±20)', feedback: '완벽해! 25 − m²이 제곱수인 경우는 0, 9, 16 딱 세 가지야.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'k ∈ {0, ±15, ±20}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 정수 k의 개수 세기',
      horongPrompt: 'k = 0, 15, −15, 20, −20이므로 총 몇 개일까?',
      options: [
        ElemCoachingOption(label: 'A', text: '5개', feedback: '최상위 문제 완벽 정복이야! 짝수 판정 + 피타고라스 쌍으로 빈틈없이 5개를 구했어.'),
        ElemCoachingOption(label: 'B', text: '6개', feedback: 'k = 0은 ± 부호가 없으므로 1개로 세야 해! 1 + 2 + 2 = 5개야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '개수 = 5개.',
    ),
  ],
  finalSummary: '직선 ax + by + k = 0의 법선 길이 n = √{a² + b²}이 정수일 때 4k² + n²L² = 4n²r²으로 바꾼다. n이 홀수이면 L은 반드시 짝수이므로 피타고라스 쌍과 ± 부호를 빠짐없이 세자.',
);

const h1CircleCoach13 = ElemCoachingScript(
  typeId: 'h1_cir_hd_13',
  problemTitle: '원 위 점에서 직선까지 거리가 정수인 점의 개수',
  representativeProblem:
      '원 C : x² + y² = 25 위의 점 P와 직선 l : 3x + 4y − 20 = 0 사이의 거리가 음이 아닌 정수가 되도록 하는 점 P의 개수를 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 원과 직선의 위치 관계 먼저 확인하기!',
      horongPrompt: '원의 반지름 r = 5이고, 중심 (0, 0)에서 직선 3x + 4y − 20 = 0까지 거리 d₀는 얼마일까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'd₀ = 20 > 5이므로 만나지 않는다.', feedback: '분모 √{3² + 4²} = 5로 나누어야 해! d₀ = 4야.'),
        ElemCoachingOption(label: 'B', text: 'd₀ = {20/5} = 4 < 5이므로 직선이 원을 두 점에서 자른다!', feedback: '핵심 발견이야! 직선이 원을 자르기 때문에 직선 양쪽 영역으로 나누어 최대 거리를 각각 따져야 해.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'd₀ = 4 < r = 5 (직선이 원을 자름).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 직선의 양쪽 영역별 최대 거리 구하기',
      horongPrompt: '직선 l 위에는 거리 0인 교점이 2개 있어. 그럼 직선의 「원점 쪽」 호와 「원점 반대쪽」 호의 최대 거리는 각각 얼마일까?',
      options: [
        ElemCoachingOption(label: 'A', text: '원점 쪽 최대 거리 = r + d₀ = 9 / 원점 반대쪽 최대 거리 = r − d₀ = 1', feedback: '그림이 머릿속에 딱 그려지지! 중심을 지나고 l에 수직인 지름의 양 끝점이 바로 그 두 최대 거리 점이야.'),
        ElemCoachingOption(label: 'B', text: '양쪽 모두 최대 거리가 5이다.', feedback: '직선이 원의 중심을 지나지 않으므로 원점 쪽으로 4 + 5 = 9, 반대쪽으로 5 − 4 = 1만큼 뻗어 있어!'),
      ],
      correctIndex: 0,
      keyTakeaway: '거리 0(2개), 반대쪽 (0, 1], 원점쪽 (0, 9].',
    ),
    ElemCoachingStep(
      title: 'Step 3. 각 정수 거리별 교점 개수(접점 1개 vs 할선 2개) 세기',
      horongPrompt: '직선과 평행하게 이동하면서 각 정수 거리의 점 개수를 세어 보자!',
      options: [
        ElemCoachingOption(label: 'A', text: '거리 0: 2개 / 반대쪽 거리 1: 접점 1개 / 원점쪽 거리 1~8: 각 2개(16개), 거리 9: 접점 1개', feedback: '한 점도 빠짐없이 완벽해! 끝점(거리 1, 거리 9)만 접점 1개씩이고 중간은 전부 2개씩이야.'),
        ElemCoachingOption(label: 'B', text: '원점 쪽만 보고 거리 0(2개) + 거리 1~8(16개) + 거리 9(1개) = 19개이다.', feedback: '직선의 원점 반대쪽 호(최대 거리 5 − 4 = 1)에도 거리 1인 접점이 1개 더 있어! 양쪽 영역을 모두 세면 20개야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '2 + 1 + 16 + 1 = 20개.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 아름다운 불변 성질 확인',
      horongPrompt: '총합 2 + 1 + 16 + 1 = 20개야! 반지름 r과 중심거리 d₀가 모두 정수이고 0 ≤ d₀ ≤ r일 때, 전체 정수 거리 점 개수는 항상 4r = 20개가 돼. 최종 답은?',
      options: [
        ElemCoachingOption(label: 'A', text: '18개', feedback: '거리 0인 교점 2개를 빠뜨리면 18개가 돼! 문제에 「음이 아닌 정수」라고 했으니 0도 꼭 포함해 20개야.'),
        ElemCoachingOption(label: 'B', text: '20개 (r, d₀가 정수이고 0 ≤ d₀ ≤ r이면 4r개)', feedback: '최상위 기하 감각 완성!'),
      ],
      correctIndex: 1,
      keyTakeaway: '답 = 20개.',
    ),
  ],
  finalSummary: '직선이 원을 자를 때 정수 거리 점 개수는 ① 직선 위(거리 0) ② 원점 쪽(최대 r + d₀) ③ 반대쪽(최대 r − d₀)으로 나누고, 최대 거리 접점만 1개씩 세자.',
);

const h1MovCoach14 = ElemCoachingScript(
  typeId: 'h1_mov_hd_14',
  problemTitle: '대칭이동을 이용한 반사 최단경로와 교점 거리',
  representativeProblem:
      '좌표평면 위의 두 점 A(1, 5), B(3, 4)와 직선 l : x − y − 1 = 0 위를 움직이는 점 P에 대하여 AP + BP가 최소가 되도록 하는 점 P를 P₀라 하자. 선분 AP₀의 길이가 {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 두 점 A, B가 직선 l의 같은 쪽에 있는지 먼저 확인!',
      horongPrompt: 'F(x, y) = x − y − 1에 A(1, 5)와 B(3, 4)를 대입하면 F(A) = −5, F(B) = −2로 둘 다 음수(같은 쪽)야! 이럴 때 최단경로 점 P₀는 어떻게 찾을까?',
      options: [
        ElemCoachingOption(label: 'A', text: '직선 AB와 직선 l의 교점을 구한다.', feedback: 'A, B가 같은 쪽에 있으므로 선분 AB는 l과 만나지 않아! 한 점을 반드시 대칭이동해야 해.'),
        ElemCoachingOption(label: 'B', text: '점 A를 직선 l에 대칭이동한 점 A′을 구해 직선 A′B와 l의 교점을 찾는다!', feedback: '정석 중의 정석! AP = A′P이므로 AP + BP = A′P + BP ≥ A′B야.'),
      ],
      correctIndex: 1,
      keyTakeaway: '같은 쪽 ⇒ A를 l에 대칭이동한 A′과 B를 연결.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 점 A(1, 5)를 직선 y = x − 1에 대칭이동하기',
      horongPrompt: '기울기가 +1인 직선 y = x + c 대칭은 (y − c, x + c)로 바로 나와! (참고: 기울기 −1인 y = −x + c는 (c − y, c − x)야.) y = x − 1(c = −1)에 대한 A(1, 5)의 대칭점 A′은?',
      options: [
        ElemCoachingOption(label: 'A', text: 'A′(5, 1)', feedback: '그건 y = x에 대한 대칭점이야! y = x − 1이므로 x′ = y + 1 = 6, y′ = x − 1 = 0이야.'),
        ElemCoachingOption(label: 'B', text: 'A′(6, 0) (x′ = 5 + 1 = 6, y′ = 1 − 1 = 0)', feedback: '엄청 빠르지! 중점 ({7/2}, {5/2})가 y = x − 1 위이고 기울기 −1로 검산도 완료!'),
      ],
      correctIndex: 1,
      keyTakeaway: 'A′(6, 0), A′B = √{3² + 4²} = 5.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 닮음(또는 교점)으로 AP₀ = A′P₀ 길이를 깔끔하게 구하기',
      horongPrompt: 'A′B = 5이고, l까지 거리의 비가 |F(A′)| : |F(B)| = |5| : |−2| = 5 : 2야! 그럼 AP₀ = A′P₀는 A′B의 몇 분의 몇일까?',
      options: [
        ElemCoachingOption(label: 'A', text: '5 × {5/5 + 2} = {25/7}!', feedback: '교점 좌표까지 구하지 않아도 닮음비 5 : 2로 3초 만에 {25/7}이 나와! (교점 P₀({27/7}, {20/7})로 구해도 똑같아!)'),
        ElemCoachingOption(label: 'B', text: '5 × {2/7} = {10/7}', feedback: '{10/7}은 BP₀의 길이야! 문제가 묻는 건 AP₀ = A′P₀ = {25/7}이야.'),
      ],
      correctIndex: 0,
      keyTakeaway: 'AP₀ = {25/7}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. p + q 구하기',
      horongPrompt: 'AP₀ = {25/7}에서 p + q의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '25 + 7 = 32', feedback: '완벽해! 기울기 1 직선 대칭 공식 + 닮음비 조합이 정말 강력하지?'),
        ElemCoachingOption(label: 'B', text: '17', feedback: 'BP₀ = {10/7}의 p + q를 구했어! AP₀ = {25/7}이므로 32야.'),
      ],
      correctIndex: 0,
      keyTakeaway: 'p + q = 32.',
    ),
  ],
  finalSummary: '두 점 A, B가 직선의 같은 쪽에 있을 때 대칭이동(y = x + c는 (y − c, x + c), y = −x + c는 (c − y, c − x))으로 반사점을 구하고, AP₀ = A′B × {|F(A)|/(|F(A)| + |F(B)|)} 닮음비로 계산하자.',
);

const h1MovCoach15 = ElemCoachingScript(
  typeId: 'h1_mov_hd_15',
  problemTitle: '합성 대칭이동과 두 원의 공통현 조건',
  representativeProblem:
      '원 C : (x − 1)² + (y − 3)² = 25를 x축에 대하여 대칭이동한 원을 C₁이라 하고, 원 C₁을 직선 y = x + a에 대하여 대칭이동한 원을 C₂라 하자. 두 원 C와 C₂의 공통현의 길이가 8이 되도록 하는 모든 실수 a의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 원의 대칭이동은 「중심만 이동 + 반지름 유지」!',
      horongPrompt: '원 C의 중심 (1, 3)을 x축 대칭하면 C₁의 중심은 (1, −3)이야. 이제 (1, −3)을 직선 y = x + a에 대칭이동한 C₂의 중심은?',
      options: [
        ElemCoachingOption(label: 'A', text: '(−3 − a, 1 + a) (x′ = y − a, y′ = x + a 대입!)', feedback: '정확해! 기울기 1 직선 y = x + a 대칭은 (y − a, x + a)로 바로 나와!'),
        ElemCoachingOption(label: 'B', text: '(−3 + a, 1 − a)', feedback: 'x = y − a, y = x + a이므로 (−3 − a, 1 + a)야! 중점이 y = x + a 위인지로 검산할 수 있어.'),
      ],
      correctIndex: 0,
      keyTakeaway: 'C₂ 중심: (−3 − a, 1 + a), 반지름 5.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 반지름이 같은 두 원의 공통현 길이 8의 조건',
      horongPrompt: '두 원 C와 C₂는 모두 반지름이 5인 합동인 원이야! 공통현의 길이가 8(절반 = 4)이라면 두 중심 사이의 거리 d는 얼마여야 할까?',
      options: [
        ElemCoachingOption(label: 'A', text: '각 중심에서 공통현까지 거리가 √{5² − 4²} = 3이므로 중심거리 d = 2 × 3 = 6!', feedback: '완벽해! 두 원이 합동이므로 공통현이 중심선분을 수직이등분해! 그래서 d = 6이야.'),
        ElemCoachingOption(label: 'B', text: '중심거리 d = 3', feedback: '3은 한 원의 중심에서 공통현까지의 거리야! 두 중심 사이 거리는 그 2배인 6이야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '중심거리 d = 6 ⇒ d² = 36.',
    ),
    ElemCoachingStep(
      title: 'Step 3. a에 대한 이차방정식 세우기',
      horongPrompt: 'C(1, 3)과 C₂(−3 − a, 1 + a) 사이 거리의 제곱이 36이라는 식을 정리하면?',
      options: [
        ElemCoachingOption(label: 'A', text: '(a + 4)² + (a + 2)² = 36', feedback: 'y좌표 차이는 (1 + a) − 3 = a − 2야!'),
        ElemCoachingOption(label: 'B', text: '(a + 4)² + (a − 2)² = 36 ⇒ 2a² + 4a − 16 = 0 ⇒ a² + 2a − 8 = 0', feedback: '정확해! (a + 4)(a − 2) = 0으로 인수분해까지 깔끔해! (실근 a = −4, 2)'),
      ],
      correctIndex: 1,
      keyTakeaway: 'a² + 2a − 8 = 0 (서로 다른 두 실근 존재).',
    ),
    ElemCoachingStep(
      title: 'Step 4. 모든 실수 a의 합 구하기',
      horongPrompt: 'a² + 2a − 8 = 0의 두 실근 a = −4, 2의 합은?',
      options: [
        ElemCoachingOption(label: 'A', text: '2', feedback: '근과 계수의 관계로 합은 −{2/1} = −2야!'),
        ElemCoachingOption(label: 'B', text: '−2', feedback: '완벽해! 두 번의 대칭이동과 공통현 조건이 깔끔하게 연결됐어.'),
      ],
      correctIndex: 1,
      keyTakeaway: '합 = −2.',
    ),
  ],
  finalSummary: '원의 연속 대칭이동은 중심만 추적한다. 반지름 r로 합동인 서로 다른 두 원의 공통현 길이가 L(0 < L < 2r)이면 중심거리 d = 2√{r² − (L/2)²}이다.',
);

// ───────────────────────── 연결용 헬퍼 ─────────────────────────

ElemAdvancedItem h1CircleHardGenLv2(Random r) => _pick(r, _t310Bank);
ElemAdvancedItem h1CircleHardGenLv3(Random r) => _pick(r, _t309Bank);
ElemAdvancedItem h1CircleHardGenLv4(Random r) => _pick(r, _t311Bank);
ElemAdvancedItem h1CircleHardGenLv5(Random r, int sub) => sub == 0 ? _pick(r, _t312Bank) : _pick(r, _t313Bank);

ElemAdvancedItem h1MovHardGenLv3(Random r) => _pick(r, _t314Bank);
ElemAdvancedItem h1MovHardGenLv5(Random r) => _pick(r, _t315Bank);
