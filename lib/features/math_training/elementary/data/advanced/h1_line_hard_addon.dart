/// 고1 「평면좌표와 직선의 방정식」 03권 고난도 추가 유형 (03권 01~08번, 8유형 · 40문항).
///
/// 홍련(도토) 입력 지침:
/// - 기존 h1_line_advanced.dart의 Lv2~Lv4 기존 3유형(슬롯 0, 1, 2)과 저장 ID를 절대 삭제·변경하지 말 것!
/// - 각 레벨의 typeTitles · gen 끝에 이 파일의 신규 슬롯을 추가하고,
///   elem_advanced_study_catalog.dart의 case 'h1-line'에서 기존 슬롯 0~2는 기존 guide, 신규 슬롯은 coaching으로 연결한다.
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

// ───────────────────────── Lv 2 응용: 03-07, 03-08 ─────────────────────────

const _t307Bank = <_Q>[
  (
    '좌표평면 위의 점 A(3, 4)와 직선 l : y = mx + 2(m은 실수)에 대하여, 직선 l 위의 점 P 중 AP = 2를 만족시키는 점 P가 오직 하나 존재하도록 하는 모든 실수 m의 값의 합을 S라 하자. S = {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '17',
    ['11', '14', '17', '19', '23'],
    'AP = 2인 점 P가 오직 하나이려면 점 A에서 직선 l까지의 거리가 정확히 2(접선)여야 해요. {|3m − 2|/√{m² + 1}} = 2에서 5m² − 12m = 0이므로 두 기울기의 합은 {12/5}예요. 따라서 p + q = 17이에요.',
  ),
  (
    '좌표평면 위의 점 A(3, 5)와 직선 l : y = mx + 1(m은 실수)에 대하여, 직선 l 위의 점 P 중 AP = 2를 만족시키는 점 P가 오직 하나 존재하도록 하는 모든 실수 m의 값의 합을 S라 하자. S = {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '29',
    ['17', '23', '29', '31', '35'],
    '{|3m − 4|/√{m² + 1}} = 2에서 5m² − 24m + 12 = 0이므로 두 기울기의 합은 {24/5}예요. 따라서 p + q = 29예요.',
  ),
  (
    '좌표평면 위의 점 A(5, 6)와 직선 l : y = mx + 2(m은 실수)에 대하여, 직선 l 위의 점 P 중 AP = 3을 만족시키는 점 P가 오직 하나 존재하도록 하는 모든 실수 m의 값의 합을 S라 하자. S = {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '7',
    ['5', '7', '9', '11', '13'],
    '{|5m − 4|/√{m² + 1}} = 3에서 16m² − 40m + 7 = 0이므로 두 기울기의 합은 {40/16} = {5/2}예요. 따라서 p + q = 7이에요.',
  ),
  (
    '좌표평면 위의 점 A(4, 5)와 직선 l : y = mx + 1(m은 실수)에 대하여, 직선 l 위의 점 P 중 AP = 3을 만족시키는 점 P가 오직 하나 존재하도록 하는 모든 실수 m의 값의 합을 S라 하자. S = {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '39',
    ['29', '35', '39', '41', '45'],
    '{|4m − 4|/√{m² + 1}} = 3에서 7m² − 32m + 7 = 0이므로 두 기울기의 합은 {32/7}이에요. 따라서 p + q = 39예요.',
  ),
  (
    '좌표평면 위의 점 A(5, 7)와 직선 l : y = mx + 2(m은 실수)에 대하여, 직선 l 위의 점 P 중 AP = 4를 만족시키는 점 P가 오직 하나 존재하도록 하는 모든 실수 m의 값의 합을 S라 하자. S = {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값은?',
    '59',
    ['49', '53', '59', '61', '65'],
    '{|5m − 5|/√{m² + 1}} = 4에서 9m² − 50m + 9 = 0이므로 두 기울기의 합은 {50/9}예요. 따라서 p + q = 59예요.',
  ),
];

const _t308Bank = <_Q>[
  (
    '좌표평면 위의 점 P(1, 3)을 지나는 직선 l이 x축, y축의 양의 부분과 각각 점 A, B에서 만난다. 삼각형 OAB의 넓이가 8이 되도록 하는 두 직선 l의 기울기를 m₁, m₂라 할 때, m₁m₂의 값은?',
    '9',
    ['3', '6', '8', '9', '12'],
    'y = m(x − 1) + 3 (m < 0)의 절편은 A(1 − {3/m}, 0), B(0, 3 − m)이에요. 넓이 {1/2}(1 − {3/m})(3 − m) = 8을 정리하면 m² + 10m + 9 = 0이므로 근과 계수의 관계에서 m₁m₂ = 9예요.',
  ),
  (
    '좌표평면 위의 점 P(1, 2)를 지나는 직선 l이 x축, y축의 양의 부분과 각각 점 A, B에서 만난다. 삼각형 OAB의 넓이가 6이 되도록 하는 두 직선 l의 기울기를 m₁, m₂라 할 때, m₁m₂의 값은?',
    '4',
    ['2', '4', '6', '8', '9'],
    '넓이 식을 정리하면 m² + 8m + 4 = 0(두 음수 실근)이므로 m₁m₂ = 4예요.',
  ),
  (
    '좌표평면 위의 점 P(1, 4)를 지나는 직선 l이 x축, y축의 양의 부분과 각각 점 A, B에서 만난다. 삼각형 OAB의 넓이가 10이 되도록 하는 두 직선 l의 기울기를 m₁, m₂라 할 때, m₁m₂의 값은?',
    '16',
    ['8', '10', '12', '16', '20'],
    'm² + 12m + 16 = 0(두 음수 실근)이므로 m₁m₂ = 16이에요.',
  ),
  (
    '좌표평면 위의 점 P(2, 6)을 지나는 직선 l이 x축, y축의 양의 부분과 각각 점 A, B에서 만난다. 삼각형 OAB의 넓이가 25가 되도록 하는 두 직선 l의 기울기를 m₁, m₂라 할 때, m₁m₂의 값은?',
    '9',
    ['3', '6', '9', '12', '18'],
    '4m² + 26m + 36 = 0이므로 m₁m₂ = {36/4} = 9예요.',
  ),
  (
    '좌표평면 위의 점 P(1, 5)를 지나는 직선 l이 x축, y축의 양의 부분과 각각 점 A, B에서 만난다. 삼각형 OAB의 넓이가 12가 되도록 하는 두 직선 l의 기울기를 m₁, m₂라 할 때, m₁m₂의 값은?',
    '25',
    ['10', '15', '20', '25', '30'],
    'm² + 14m + 25 = 0이므로 m₁m₂ = 25예요.',
  ),
];

// ───────────────────────── Lv 3 심화 Lv1: 03-01, 03-03, 03-06 ─────────────────────────

const _t301Bank = <_Q>[
  (
    '좌표평면 위의 두 점 O(0, 0), A(6, 0)과 원 x² + y² = 81 위를 움직이는 점 P가 있다. 선분 OP를 1 : 2로 내분하는 점을 Q, 선분 AP를 2 : 1로 외분하는 점을 R라 하자. O, Q, R가 삼각형을 이루는 경우에 대하여 삼각형 OQR의 무게중심 G가 그리는 도형을 경계로 하는 원의 내부 넓이를 S라 할 때, {S/π}의 값은?',
    '49',
    ['25', '36', '49', '64', '81'],
    'P(u, v)라 하면 Q({u/3}, {v/3}), R(2u − 6, 2v)이므로 G(x, y)는 x = {7u − 18/9}, y = {7v/9}, 즉 x + 2 = {7/9}u, y = {7/9}v예요. u² + v² = 81에 대입하면 (x + 2)² + y² = 49(x축 위 두 점 제외)이고, 이 원의 내부 넓이는 49π이므로 {S/π} = 49예요.',
  ),
  (
    '좌표평면 위의 두 점 O(0, 0), A(6, 0)과 원 x² + y² = 324 위를 움직이는 점 P가 있다. 선분 OP를 1 : 2로 내분하는 점을 Q, 선분 AP를 2 : 1로 외분하는 점을 R라 하자. O, Q, R가 삼각형을 이루는 경우에 대하여 삼각형 OQR의 무게중심 G가 그리는 도형을 경계로 하는 원의 내부 넓이를 S라 할 때, {S/π}의 값은?',
    '196',
    ['121', '144', '169', '196', '225'],
    'P(u, v)에서 x + 2 = {7/9}u, y = {7/9}v이고 u² + v² = 18²이므로 (x + 2)² + y² = 14²(두 점 제외)이에요. 이 원의 내부 넓이는 196π이므로 {S/π} = 196이에요.',
  ),
  (
    '좌표평면 위의 두 점 O(0, 0), A(6, 0)과 원 x² + y² = 144 위를 움직이는 점 P가 있다. 선분 OP를 1 : 3으로 내분하는 점을 Q, 선분 AP를 2 : 1로 외분하는 점을 R라 하자. O, Q, R가 삼각형을 이루는 경우에 대하여 삼각형 OQR의 무게중심 G가 그리는 도형을 경계로 하는 원의 내부 넓이를 S라 할 때, {S/π}의 값은?',
    '81',
    ['49', '64', '81', '100', '121'],
    'P(u, v)에서 Q({u/4}, {v/4}), R(2u − 6, 2v)이므로 x + 2 = {3/4}u, y = {3/4}v예요. 반지름이 {3/4} × 12 = 9인 원(두 점 제외)이므로 {S/π} = 81이에요.',
  ),
  (
    '좌표평면 위의 두 점 O(0, 0), A(6, 0)과 원 x² + y² = 225 위를 움직이는 점 P가 있다. 선분 OP를 2 : 3으로 내분하는 점을 Q, 선분 AP를 2 : 1로 외분하는 점을 R라 하자. O, Q, R가 삼각형을 이루는 경우에 대하여 삼각형 OQR의 무게중심 G가 그리는 도형을 경계로 하는 원의 내부 넓이를 S라 할 때, {S/π}의 값은?',
    '144',
    ['100', '121', '144', '169', '196'],
    'P(u, v)에서 Q({2u/5}, {2v/5}), R(2u − 6, 2v)이므로 x + 2 = {4/5}u, y = {4/5}v예요. 반지름이 {4/5} × 15 = 12인 원(두 점 제외)이므로 {S/π} = 144예요.',
  ),
  (
    '좌표평면 위의 두 점 O(0, 0), A(6, 0)과 원 x² + y² = 36 위를 움직이는 점 P가 있다. 선분 OP를 1 : 2로 내분하는 점을 Q, 선분 AP를 2 : 1로 외분하는 점을 R라 하자. O, Q, R가 삼각형을 이루는 경우에 대하여 삼각형 OQR의 무게중심 G가 그리는 도형을 경계로 하는 원의 내부 넓이를 S라 할 때, {S/π}의 값은?',
    '{196/9}',
    ['{169/9}', '{196/9}', '{225/9}', '{144/9}', '49'],
    'P(u, v)에서 x + 2 = {7/9}u, y = {7/9}v이고 u² + v² = 6²이므로 (x + 2)² + y² = ({14/3})²(P가 x축 위인 두 점, 특히 P = A(6, 0) 제외)이에요. 이 원의 내부 넓이는 {196/9}π이므로 {S/π} = {196/9}예요.',
  ),
];

const _t303Bank = <_Q>[
  (
    '좌표평면 위의 세 점 A(−2, 4), B(1, −2), C(4, 1)과 직선 l : y = kx + 3이 있다. 직선 l 위를 움직이는 점 P에 대하여 PA² + PB² + PC²의 최솟값을 f(k)라 할 때, f(k)의 최댓값 M과 최솟값 N의 합 M + N의 값은?',
    '87',
    ['72', '81', '87', '93', '102'],
    '무게중심 G(1, 1)에서 GA² + GB² + GC² = 36이고 PA² + PB² + PC² = 3PG² + 36이에요. 직선 l은 정점 Q(0, 3)을 지나므로 G에서 l까지 거리의 제곱은 0부터 GQ² = 5까지 변해요. 따라서 N = 36, M = 36 + 15 = 51이고 M + N = 87이에요.',
  ),
  (
    '좌표평면 위의 세 점 A(−1, 3), B(2, −3), C(5, 0)과 직선 l : y = kx + 2가 있다. 직선 l 위를 움직이는 점 P에 대하여 PA² + PB² + PC²의 최솟값을 f(k)라 할 때, f(k)의 최댓값 M과 최솟값 N의 합 M + N의 값은?',
    '96',
    ['84', '90', '96', '102', '108'],
    'G(2, 0), GA² + GB² + GC² = 36, 정점 Q(0, 2)까지 GQ² = 8이에요. N = 36, M = 36 + 24 = 60이므로 M + N = 96이에요.',
  ),
  (
    '좌표평면 위의 세 점 A(0, 4), B(3, −2), C(3, 1)과 직선 l : y = kx + 5가 있다. 직선 l 위를 움직이는 점 P에 대하여 PA² + PB² + PC²의 최솟값을 f(k)라 할 때, f(k)의 최댓값 M과 최솟값 N의 합 M + N의 값은?',
    '108',
    ['96', '102', '108', '114', '120'],
    'G(2, 1), GA² + GB² + GC² = 24, Q(0, 5)까지 GQ² = 20이에요. N = 24, M = 24 + 60 = 84이므로 M + N = 108이에요.',
  ),
  (
    '좌표평면 위의 세 점 A(−3, 2), B(0, −1), C(6, 2)와 직선 l : y = kx + 4가 있다. 직선 l 위를 움직이는 점 P에 대하여 PA² + PB² + PC²의 최솟값을 f(k)라 할 때, f(k)의 최댓값 M과 최솟값 N의 합 M + N의 값은?',
    '126',
    ['114', '120', '126', '132', '138'],
    'G(1, 1), GA² + GB² + GC² = 48, Q(0, 4)까지 GQ² = 10이에요. N = 48, M = 78이므로 M + N = 126이에요.',
  ),
  (
    '좌표평면 위의 세 점 A(−2, 5), B(1, −1), C(4, −1)과 직선 l : y = kx + 4가 있다. 직선 l 위를 움직이는 점 P에 대하여 PA² + PB² + PC²의 최솟값을 f(k)라 할 때, f(k)의 최댓값 M과 최솟값 N의 합 M + N의 값은?',
    '114',
    ['102', '108', '114', '120', '126'],
    'G(1, 1), GA² + GB² + GC² = 42, Q(0, 4)까지 GQ² = 10이에요. N = 42, M = 72이므로 M + N = 114예요.',
  ),
];

const _t306Bank = <_Q>[
  (
    '좌표평면 위의 두 직선 l₁ : 3x + y − 9 = 0, l₂ : x + 3y − 3 = 0이 이루는 각을 이등분하는 두 직선을 m₁, m₂라 하자. 원 C : (x − 4)² + (y − 4)² = 9 위를 움직이는 점 P와 m₁, m₂ 사이의 거리를 d₁, d₂라 할 때, d₁² + d₂²의 최댓값과 최솟값의 합은?',
    '52',
    ['34', '44', '52', '60', '68'],
    '두 각의 이등분선 m₁, m₂는 교점 I(3, 0)에서 서로 수직이에요! 따라서 피타고라스 정리로 d₁² + d₂² = PI²이에요. 중심 C(4, 4)에서 I까지 CI² = 17, r = 3이므로 (d + r)² + (d − r)² = 2(17 + 9) = 52예요.',
  ),
  (
    '좌표평면 위의 두 직선 l₁ : 3x + y − 7 = 0, l₂ : x + 3y − 5 = 0이 이루는 각을 이등분하는 두 직선을 m₁, m₂라 하자. 원 C : (x − 5)² + (y − 5)² = 4 위를 움직이는 점 P와 m₁, m₂ 사이의 거리를 d₁, d₂라 할 때, d₁² + d₂²의 최댓값과 최솟값의 합은?',
    '58',
    ['46', '52', '58', '64', '70'],
    '교점 I(2, 1), 중심 C(5, 5)에서 CI² = 25, r² = 4이므로 2(25 + 4) = 58이에요.',
  ),
  (
    '좌표평면 위의 두 직선 l₁ : 3x + y − 5 = 0, l₂ : x + 3y − 7 = 0이 이루는 각을 이등분하는 두 직선을 m₁, m₂라 하자. 원 C : (x − 4)² + (y − 6)² = 9 위를 움직이는 점 P와 m₁, m₂ 사이의 거리를 d₁, d₂라 할 때, d₁² + d₂²의 최댓값과 최솟값의 합은?',
    '68',
    ['56', '62', '68', '74', '80'],
    '교점 I(1, 2), 중심 C(4, 6)에서 CI² = 25, r² = 9이므로 2(25 + 9) = 68이에요.',
  ),
  (
    '좌표평면 위의 두 직선 l₁ : 3x + y − 10 = 0, l₂ : x + 3y − 6 = 0이 이루는 각을 이등분하는 두 직선을 m₁, m₂라 하자. 원 C : (x − 6)² + (y − 5)² = 16 위를 움직이는 점 P와 m₁, m₂ 사이의 거리를 d₁, d₂라 할 때, d₁² + d₂²의 최댓값과 최솟값의 합은?',
    '82',
    ['70', '76', '82', '88', '94'],
    '교점 I(3, 1), 중심 C(6, 5)에서 CI² = 25, r² = 16이므로 2(25 + 16) = 82예요.',
  ),
  (
    '좌표평면 위의 두 직선 l₁ : 3x + y − 6 = 0, l₂ : x + 3y − 2 = 0이 이루는 각을 이등분하는 두 직선을 m₁, m₂라 하자. 원 C : (x − 5)² + (y − 4)² = 4 위를 움직이는 점 P와 m₁, m₂ 사이의 거리를 d₁, d₂라 할 때, d₁² + d₂²의 최댓값과 최솟값의 합은?',
    '58',
    ['46', '52', '58', '64', '70'],
    '교점 I(2, 0), 중심 C(5, 4)에서 CI² = 25, r² = 4이므로 2(25 + 4) = 58이에요.',
  ),
];

// ───────────────────────── Lv 4 심화 Lv2: 03-02, 03-04, 03-05 ─────────────────────────


const _t304Bank = <_Q>[
  (
    '좌표평면 위의 두 점 A(−2, 0), B(4, 0)에 대하여 PA = 2PB를 만족시키는 점 P의 자취를 Γ라 하자. Γ 위의 점 P 중 직선 AB 위에 있지 않은 점에 대하여 삼각형 PAB의 넓이가 정수가 되도록 하는 점 P의 개수는?',
    '46',
    ['14', '24', '44', '46', '48'],
    'Γ는 중심 (6, 0), 반지름 4인 아폴로니우스의 원이에요. △PAB = {1/2} × 6 × |y| = 3|y| ≤ 12이므로 가능한 정수 넓이는 1, 2, …, 12예요! 넓이 1~11(|y| < 4)은 각각 4개씩(44개), 최상단·최하단 넓이 12(|y| = 4)는 2개이므로 총 44 + 2 = 46개예요.',
  ),
  (
    '좌표평면 위의 두 점 A(0, 0), B(3, 0)에 대하여 PA = 2PB를 만족시키는 점 P의 자취를 Γ라 하자. Γ 위의 점 P 중 직선 AB 위에 있지 않은 점에 대하여 삼각형 PAB의 넓이가 정수가 되도록 하는 점 P의 개수는?',
    '10',
    ['6', '8', '10', '12', '14'],
    'Γ는 중심 (4, 0), 반지름 2인 원이고 △PAB = {3/2}|y| ≤ 3이에요. 넓이 1, 2는 각 4개씩(8개), 넓이 3(|y| = 2)은 2개이므로 총 10개예요.',
  ),
  (
    '좌표평면 위의 두 점 A(−1, 0), B(2, 0)에 대하여 PA = 2PB를 만족시키는 점 P의 자취를 Γ라 하자. Γ 위의 점 P 중 직선 AB 위에 있지 않은 점에 대하여 삼각형 PAB의 넓이가 정수가 되도록 하는 점 P의 개수는?',
    '10',
    ['6', '8', '10', '12', '14'],
    'AB = 3, 반지름 2, 최대 넓이 3이므로 넓이 1, 2(각 4개) + 넓이 3(2개) = 10개예요.',
  ),
  (
    '좌표평면 위의 두 점 A(−3, 0), B(3, 0)에 대하여 PA = 2PB를 만족시키는 점 P의 자취를 Γ라 하자. Γ 위의 점 P 중 직선 AB 위에 있지 않은 점에 대하여 삼각형 PAB의 넓이가 정수가 되도록 하는 점 P의 개수는?',
    '46',
    ['14', '24', '44', '46', '48'],
    'AB = 6, 반지름 4, 최대 넓이 12이므로 11 × 4 + 2 = 46개예요.',
  ),
  (
    '좌표평면 위의 두 점 A(−1, 0), B(5, 0)에 대하여 PA = 2PB를 만족시키는 점 P의 자취를 Γ라 하자. Γ 위의 점 P 중 직선 AB 위에 있지 않은 점에 대하여 삼각형 PAB의 넓이가 정수가 되도록 하는 점 P의 개수는?',
    '46',
    ['14', '24', '44', '46', '48'],
    'AB = 6, 중심 (7, 0), 반지름 4, 최대 넓이 12이므로 11 × 4 + 2 = 46개예요.',
  ),
];

const _t305Bank = <_Q>[
  (
    '좌표평면 위의 두 점 A(0, 4), B(4, 0)과 실수 a에 대하여 직선 lₐ : (a + 2)x + (a − 1)y − 5a − 1 = 0이 선분 AB와 한 점에서 만나도록 하는 모든 정수 a의 값의 합은?',
    '13',
    ['12', '13', '14', '15', '18'],
    'F(x, y) = (a + 2)x + (a − 1)y − 5a − 1이라 하면 선분 AB와 만날 조건은 F(A)F(B) ≤ 0이에요. F(0, 4) = −a − 5, F(4, 0) = −a + 7이므로 (a + 5)(a − 7) ≤ 0, 즉 −5 ≤ a ≤ 7(수직선 a = 1도 포함!)이고 합은 13이에요.',
  ),
  (
    '좌표평면 위의 두 점 A(0, 4), B(4, 0)과 실수 a에 대하여 직선 lₐ : (a + 1)x + (a − 2)y − 5a − 1 = 0이 선분 AB와 한 점에서 만나도록 하는 모든 정수 a의 값의 합은?',
    '−39',
    ['−42', '−39', '−36', '−33', '39'],
    'F(0, 4) = −a − 9, F(4, 0) = −a + 3이므로 −9 ≤ a ≤ 3이고 합은 −39예요.',
  ),
  (
    '좌표평면 위의 두 점 A(0, 6), B(6, 0)과 실수 a에 대하여 직선 lₐ : (a + 2)x + (a − 1)y − 7a − 1 = 0이 선분 AB와 한 점에서 만나도록 하는 모든 정수 a의 값의 합은?',
    '38',
    ['30', '34', '38', '42', '46'],
    'F(0, 6) = −a − 7, F(6, 0) = −a + 11이므로 −7 ≤ a ≤ 11이고 합은 38이에요.',
  ),
  (
    '좌표평면 위의 두 점 A(0, 4), B(4, 0)과 실수 a에 대하여 직선 lₐ : (a + 3)x + (a − 1)y − 5a − 2 = 0이 선분 AB와 한 점에서 만나도록 하는 모든 정수 a의 값의 합은?',
    '34',
    ['28', '31', '34', '37', '40'],
    'F(0, 4) = −a − 6, F(4, 0) = −a + 10이므로 −6 ≤ a ≤ 10이고 합은 34예요.',
  ),
  (
    '좌표평면 위의 두 점 A(0, 5), B(5, 0)과 실수 a에 대하여 직선 lₐ : (a + 2)x + (a − 1)y − 6a − 1 = 0이 선분 AB와 한 점에서 만나도록 하는 모든 정수 a의 값의 합은?',
    '24',
    ['18', '21', '24', '27', '30'],
    'F(0, 5) = −a − 6, F(5, 0) = −a + 9이므로 −6 ≤ a ≤ 9이고 합은 24예요.',
  ),
];

// ───────────────────────── 단계별 유추 코칭 대본 (8유형) ─────────────────────────

const h1LineCoach07 = ElemCoachingScript(
  typeId: 'h1_line_hd_07',
  problemTitle: '점과 직선 사이 거리와 접선 조건',
  representativeProblem:
      '좌표평면 위의 점 A(3, 4)와 직선 l : y = mx + 2(m은 실수)에 대하여, 직선 l 위의 점 P 중 AP = 2를 만족시키는 점 P가 오직 하나 존재하도록 하는 모든 실수 m의 값의 합을 S라 하자. S = {p/q}(p, q는 서로소인 자연수)일 때, p + q의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 「AP = 2인 점 P가 오직 하나」의 기하적 번역',
      horongPrompt: '점 A(3, 4)에서 거리가 2인 점 전체는 중심 A, 반지름 2인 원이야! 이 원과 직선 l이 오직 한 점에서 만난다는 건 점 A와 직선 l 사이의 거리가 얼마라는 뜻일까?',
      options: [
        ElemCoachingOption(label: 'A', text: '점 A가 직선 l 위에 있어야 한다.', feedback: 'A가 직선 위에 있으면 양옆으로 AP = 2인 점이 2개 생겨 버려! 거리가 정확히 2여야 해.'),
        ElemCoachingOption(label: 'B', text: '점 A와 직선 l 사이의 거리가 정확히 2 (접선 조건!)', feedback: '정확해! 거리가 2보다 작으면 2개, 2보다 크면 0개, 딱 2일 때만 점 P가 오직 하나야.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'AP = 2인 P가 유일 ⇔ dist(A, l) = 2.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 점과 직선 사이 거리 공식 세우기',
      horongPrompt: '직선 mx − y + 2 = 0과 점 A(3, 4) 사이의 거리가 2라는 식을 양변 제곱해 정리하면?',
      options: [
        ElemCoachingOption(label: 'A', text: '(3m − 2)² = 4(m² + 1) ⇒ 5m² − 12m = 0', feedback: '깔끔해! 상수항 4가 양변에서 지워지면서 m = 0과 m = {12/5} 두 개가 바로 보여!'),
        ElemCoachingOption(label: 'B', text: '9m² − 12m + 4 = 4m² + 1 ⇒ 5m² − 12m + 3 = 0', feedback: '4(m² + 1) = 4m² + 4야! 상수항 1에도 4를 곱해야 해.'),
      ],
      correctIndex: 0,
      keyTakeaway: '5m² − 12m = 0 ⇒ m = 0 또는 m = {12/5}.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 수직선 예외 점검하기',
      horongPrompt: 'y = mx + 2(m은 실수)는 기울기 m이 실수로 주어진 식이라 수직선 x = 0은 애초에 대상 밖이야(게다가 A(3, 4)에서 x = 0까지 거리도 3 ≠ 2!). 그럼 m = 0은 포함될까?',
      options: [
        ElemCoachingOption(label: 'A', text: 'm = 0은 수평선 y = 2(실수 m 존재, 거리 = 2)이므로 포함해 m = 0, {12/5} 두 개가 전부다.', feedback: '정확해! 수직선(기울기 없음)과 수평선(m = 0)을 구분하는 습관이 아주 중요해.'),
        ElemCoachingOption(label: 'B', text: 'm = 0은 기울기가 없으므로 제외한다.', feedback: 'm = 0은 수평선 y = 2로 실수 m이 엄연히 존재해! (A(3,4)에서 y = 2까지 거리 = 2)'),
      ],
      correctIndex: 0,
      keyTakeaway: 'S = 0 + {12/5} = {12/5}.',
    ),
    ElemCoachingStep(
      title: 'Step 4. p + q 구하기',
      horongPrompt: 'S = {12/5}에서 서로소인 자연수 p, q의 합 p + q는?',
      options: [
        ElemCoachingOption(label: 'A', text: '12', feedback: '분자와 분모의 합 p + q = 12 + 5 = 17을 물었어!'),
        ElemCoachingOption(label: 'B', text: '12 + 5 = 17', feedback: '정확해! 기하적 번역 하나로 깔끔하게 17이야.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'p + q = 12 + 5 = 17.',
    ),
  ],
  finalSummary: '직선 위에서 AP = r인 점이 유일할 조건은 dist(A, l) = r(접선)이다. 양변 제곱 후 근과 계수의 관계로 합을 구하고 수직선 예외까지 확인하자.',
);

const h1LineCoach08 = ElemCoachingScript(
  typeId: 'h1_line_hd_08',
  problemTitle: '두 양의 축과 만드는 삼각형 넓이와 기울기',
  representativeProblem:
      '좌표평면 위의 점 P(1, 3)을 지나는 직선 l이 x축, y축의 양의 부분과 각각 점 A, B에서 만난다. 삼각형 OAB의 넓이가 8이 되도록 하는 직선 l의 기울기를 각각 m₁, m₂라 할 때, m₁m₂의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 기울기 m의 부호와 두 절편 표현하기',
      horongPrompt: 'P(1, 3)을 지나면서 x축·y축의 양의 부분과 만나려면 기울기 m은 음수(m < 0)야! 직선 y = m(x − 1) + 3의 x절편과 y절편은?',
      options: [
        ElemCoachingOption(label: 'A', text: 'x절편 = 1 + {3/m}, y절편 = 3 + m', feedback: 'y = 0을 넣으면 m(x − 1) = −3 → x = 1 − {3/m}이야! 부호를 조심해.'),
        ElemCoachingOption(label: 'B', text: 'x절편 = 1 − {3/m}, y절편 = 3 − m (둘 다 양수!)', feedback: '정확해! m < 0이므로 −{3/m} > 0, −m > 0이라 두 절편이 자동으로 양수가 돼.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'A(1 − {3/m}, 0), B(0, 3 − m), m < 0.',
    ),
    ElemCoachingStep(
      title: 'Step 2. 넓이 조건을 m의 이차방정식으로 정리하기',
      horongPrompt: '{1/2}(1 − {3/m})(3 − m) = 8을 전개하고 양변에 m을 곱해 정리하면?',
      options: [
        ElemCoachingOption(label: 'A', text: 'm² − 10m + 9 = 0', feedback: '양변에 m을 곱하고 이항하면 m² + 10m + 9 = 0이야! 두 근 모두 m < 0(음수)인지 부호로 바로 검산할 수 있어.'),
        ElemCoachingOption(label: 'B', text: 'm² + 10m + 9 = 0', feedback: '정확해! 6 − m − {9/m} = 16 → −m − {9/m} = 10 → m² + 10m + 9 = 0이야.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'm² + 10m + 9 = 0 (m = −1, −9 모두 음수!).',
    ),
    ElemCoachingStep(
      title: 'Step 3. 두 근이 모두 음수 실근인지 확인하기',
      horongPrompt: 'm² + 10m + 9 = (m + 1)(m + 9) = 0에서 두 근은 m = −1, −9야. 둘 다 조건(양의 두 축 교점)을 만족할까?',
      options: [
        ElemCoachingOption(label: 'A', text: '둘 다 m < 0이므로 모두 합격!', feedback: '완벽해! 참고로 P(1, 3)에서 넓이의 최솟값은 산술·기하평균으로 2 × 1 × 3 = 6이라 8 > 6이면 항상 두 직선이 존재해.'),
        ElemCoachingOption(label: 'B', text: 'm = −9는 너무 가팔라서 양의 x축과 만나지 않는다.', feedback: 'x절편 1 − {3/−9} = {4/3} > 0, y절편 12 > 0으로 양의 두 축과 깔끔히 만나!'),
      ],
      correctIndex: 0,
      keyTakeaway: '두 근 m₁ = −1, m₂ = −9 모두 조건 만족.',
    ),
    ElemCoachingStep(
      title: 'Step 4. m₁m₂ 구하기',
      horongPrompt: '근과 계수의 관계로 m₁m₂의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '9 (일반적으로 P(p, q)이면 항상 {q²/p²}!)', feedback: '대단해! 넓이 값 8과 무관하게 m₁m₂ = {q²/p²} = 9가 항상 성립한다는 멋진 구조까지 보였지!'),
        ElemCoachingOption(label: 'B', text: '−9', feedback: '음수 × 음수 = 양수! (−1) × (−9) = +9야.'),
      ],
      correctIndex: 0,
      keyTakeaway: 'm₁m₂ = 9.',
    ),
  ],
  finalSummary: '제1사분면 점 P(p, q)를 지나는 양절편 직선(m < 0)은 넓이 K > 2pq일 때 서로 다른 두 음수 기울기가 존재하며, p²m² + 2(K − pq)m + q² = 0에서 m₁m₂ = {q²/p²}로 깔끔히 풀린다.',
);

const h1LineCoach01 = ElemCoachingScript(
  typeId: 'h1_line_hd_01',
  problemTitle: '내분·외분점과 무게중심의 자취 원',
  representativeProblem:
      '좌표평면 위의 두 점 O(0, 0), A(6, 0)과 원 x² + y² = 81 위를 움직이는 점 P가 있다. 선분 OP를 1 : 2로 내분하는 점을 Q, 선분 AP를 2 : 1로 외분하는 점을 R라 하자. O, Q, R가 삼각형을 이루는 경우에 대하여 삼각형 OQR의 무게중심 G가 그리는 도형을 경계로 하는 원의 내부 넓이를 S라 할 때, {S/π}의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. Q와 R을 점 P(u, v)의 좌표 성분으로 나타내기',
      horongPrompt: 'P(u, v)라 하자. 선분 OP의 1 : 2 내분점 Q와 선분 AP의 2 : 1 외분점 R의 좌표는?',
      options: [
        ElemCoachingOption(label: 'A', text: 'Q({u/3}, {v/3}), R(2u − 6, 2v)', feedback: '정확해! 외분점 공식 ({2u − 6/2 − 1}, {2v − 0/2 − 1}) = (2u − 6, 2v)로 좌표가 아주 깔끔해.'),
        ElemCoachingOption(label: 'B', text: 'Q({2u/3}, {2v/3}), R(12 − u, −v)', feedback: '순서 주의! OP를 1 : 2 내분하면 O 쪽에 가까워 ({u/3}, {v/3}), AP를 2 : 1 외분하면 (2u − 6, 2v)야.'),
      ],
      correctIndex: 0,
      keyTakeaway: 'Q({u/3}, {v/3}), R(2u − 6, 2v).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 무게중심 G(x, y)를 u, v에 대한 식으로 정리하기',
      horongPrompt: 'O(0, 0), Q({u/3}, {v/3}), R(2u − 6, 2v)의 무게중심 G(x, y)를 구해 u, v로 묶으면?',
      options: [
        ElemCoachingOption(label: 'A', text: 'x = {7u − 18/9}, y = {7v/9} ⇒ x + 2 = {7/9}u, y = {7/9}v', feedback: '완벽해! 이제 u = {9/7}(x + 2), v = {9/7}y를 원의 방정식 u² + v² = 81에 바로 대입할 수 있어!'),
        ElemCoachingOption(label: 'B', text: 'x = {7u − 18/3}, y = {7v/3}', feedback: '무게중심이므로 세 점의 합을 3으로 한 번 더 나누어야 해! ({1/3} + 2) ÷ 3 = {7/9}이야.'),
      ],
      correctIndex: 0,
      keyTakeaway: 'x + 2 = {7/9}u, y = {7/9}v.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 자취의 방정식과 빠지는 점 확인하기',
      horongPrompt: 'u² + v² = 81에 u = {9/7}(x + 2), v = {9/7}y를 대입하면 어떤 원이 나올까? (단, O, Q, R가 삼각형을 이루려면 v ≠ 0!)',
      options: [
        ElemCoachingOption(label: 'A', text: '(x + 2)² + y² = 63² (반지름 63)', feedback: '81은 반지름의 제곱 9²이야! 반지름 9에 {7/9}을 곱해 7을 만든 뒤 제곱하면 49야.'),
        ElemCoachingOption(label: 'B', text: '(x + 2)² + y² = 49에서 y = 0인 두 점 (−9, 0), (5, 0)만 빠진 원 (반지름 7)', feedback: '정확해! 경계에서 두 점만 빠져도 그 도형을 경계로 둘러싼 원의 내부 넓이는 반지름 7인 원의 넓이와 완전히 같아.'),
      ],
      correctIndex: 1,
      keyTakeaway: '자취 경계 원: (x + 2)² + y² = 7² (y = 0 두 점 제외).',
    ),
    ElemCoachingStep(
      title: 'Step 4. {S/π} 구하기',
      horongPrompt: '반지름 7인 원의 내부 넓이 S = 49π이므로 {S/π}의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '7', feedback: '넓이는 πr² = 49π이므로 {S/π} = 49야!'),
        ElemCoachingOption(label: 'B', text: '49', feedback: '완벽해! 좌표 대입으로 중심·반지름·제외 점까지 깔끔하게 정리했어.'),
      ],
      correctIndex: 1,
      keyTakeaway: '{S/π} = 49.',
    ),
  ],
  finalSummary: '원 위 점 P(u, v)의 내분·외분·무게중심 자취는 x − p = ku, y − q = kv 꼴로 정리해 u² + v² = r²에 대입한다. 일직선 제외 점을 확인한 뒤 경계 원의 내부 넓이 π(|k|r)²을 구하자.',
);

const h1LineCoach03 = ElemCoachingScript(
  typeId: 'h1_line_hd_03',
  problemTitle: '거리 제곱의 합과 정점을 지나는 직선',
  representativeProblem:
      '좌표평면 위의 세 점 A(−2, 4), B(1, −2), C(4, 1)과 직선 l : y = kx + 3이 있다. 직선 l 위를 움직이는 점 P에 대하여 PA² + PB² + PC²의 최솟값을 f(k)라 하자. f(k)의 최댓값을 M, 최솟값을 N이라 할 때, M + N의 값을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. PA² + PB² + PC²를 무게중심 G로 묶기',
      horongPrompt: '세 점 A(−2, 4), B(1, −2), C(4, 1)의 무게중심은 G(1, 1)이야. 임의의 점 P에 대해 PA² + PB² + PC²는 어떻게 바뀔까?',
      options: [
        ElemCoachingOption(label: 'A', text: '3PG² + (GA² + GB² + GC²) = 3PG² + 36', feedback: '정확해! 따라서 직선 l 위에서 최솟값 f(k)는 3 × {dist(G, l)}² + 36이야.'),
        ElemCoachingOption(label: 'B', text: 'PG² + 36', feedback: '세 점의 제곱합이므로 PG² 앞에 계수 3이 붙어 3PG² + 36이야!'),
      ],
      correctIndex: 0,
      keyTakeaway: 'f(k) = 3·dist(G, l)² + 36 (G(1, 1), 상수항 36).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 정점 Q(0, 3)을 지나는 직선 l과 G 사이 거리의 범위',
      horongPrompt: '직선 y = kx + 3은 기울기 k에 관계없이 정점 Q(0, 3)을 지나! Q를 지나는 직선 l을 빙글빙글 돌릴 때 dist(G, l)의 최솟값과 최댓값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '기울기 k가 커지면 거리도 무한히 커진다.', feedback: '직선이 정점 Q(0, 3)에 묶여 있으므로 거리는 절대 선분 GQ = √{5}보다 커질 수 없어!'),
        ElemCoachingOption(label: 'B', text: '최솟값 0 (l이 G를 지날 때), 최댓값 GQ = √{5} (l ⊥ GQ일 때)', feedback: '기하 직관의 정석이야! G에서 직선에 내린 수선의 길이는 빗변 GQ를 절대 넘을 수 없고, 수직일 때 딱 GQ가 돼!'),
      ],
      correctIndex: 1,
      keyTakeaway: '0 ≤ dist(G, l)² ≤ GQ² = 1² + 2² = 5.',
    ),
    ElemCoachingStep(
      title: 'Step 3. 최솟값 N과 최댓값 M 구하기',
      horongPrompt: 'f(k) = 3·dist(G, l)² + 36에서 N과 M은 얼마일까? (단, GQ의 기울기가 −2이므로 l ⊥ GQ인 기울기 k = {1/2}은 실수로 존재!)',
      options: [
        ElemCoachingOption(label: 'A', text: 'N = 36, M = 36 + 3 × 5 = 51', feedback: '완벽해! 수직선 예외가 생기지 않고 k = {1/2}에서 최댓값 51이 실제로 달성돼.'),
        ElemCoachingOption(label: 'B', text: 'N = 36, M = 36 + 5 = 41', feedback: 'dist(G, l)² 앞에 3을 곱해야 해! 36 + 15 = 51이야.'),
      ],
      correctIndex: 0,
      keyTakeaway: 'N = 36, M = 51.',
    ),
    ElemCoachingStep(
      title: 'Step 4. M + N 계산',
      horongPrompt: 'M + N = 51 + 36의 값은?',
      options: [
        ElemCoachingOption(label: 'A', text: '72', feedback: '36 + 36만 더하고 3GQ² = 15를 빼먹었어! 51 + 36 = 87이야.'),
        ElemCoachingOption(label: 'B', text: '87', feedback: '정확해! 무게중심 정리 + 정점 회전 거리 최댓값 두 개념이 완벽히 연결됐어.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'M + N = 87.',
    ),
  ],
  finalSummary: 'PA² + PB² + PC² = 3PG² + S₀이고, 정점 Q를 지나는 직선 l과 G 사이 거리는 0 ≤ d ≤ GQ이다. 단 l ⊥ GQ가 수직선(기울기 없음)인지도 꼭 확인하자.',
);

const h1LineCoach06 = ElemCoachingScript(
  typeId: 'h1_line_hd_06',
  problemTitle: '각의 이등분선과 거리 제곱의 합',
  representativeProblem:
      '좌표평면 위의 두 직선 l₁ : 3x + y − 9 = 0, l₂ : x + 3y − 3 = 0이 이루는 각을 이등분하는 두 직선을 m₁, m₂라 하자. 원 C : (x − 4)² + (y − 4)² = 9 위를 움직이는 점 P에 대하여, 점 P와 두 직선 m₁, m₂ 사이의 거리를 각각 d₁, d₂라 할 때, d₁² + d₂²의 최댓값과 최솟값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 두 각의 이등분선 m₁, m₂가 이루는 각!',
      horongPrompt: 'm₁과 m₂의 식을 직접 다 구해서 계산하기 전에 잠깐! 어떤 두 직선의 각의 이등분선 m₁, m₂는 항상 서로 어떤 위치 관계일까?',
      options: [
        ElemCoachingOption(label: 'A', text: '평행하다.', feedback: '두 직선 l₁, l₂가 한 점 I에서 만나므로 각의 이등분선도 모두 교점 I를 지나며 서로 수직이야!'),
        ElemCoachingOption(label: 'B', text: '두 직선의 교점 I에서 서로 수직(m₁ ⊥ m₂)으로 만난다!', feedback: '이게 이 문제를 3줄로 끝내는 황금 열쇠야! m₁, m₂가 수직이면 d₁² + d₂²이 한 번에 단순해져!'),
      ],
      correctIndex: 1,
      keyTakeaway: 'm₁ ⊥ m₂ (교점 I에서 직교).',
    ),
    ElemCoachingStep(
      title: 'Step 2. d₁² + d₂²을 한 선분 길이로 바꾸기',
      horongPrompt: '점 P에서 서로 수직인 두 직선 m₁, m₂에 수선을 내리면 직사각형이 생겨! 따라서 피타고라스 정리에 의해 d₁² + d₂²은 무엇과 같을까?',
      options: [
        ElemCoachingOption(label: 'A', text: '점 P와 교점 I 사이의 거리의 제곱, 즉 PI²!', feedback: '와, 정말 깔끔하지! 각의 이등분선 식을 구할 필요도 없이 교점 I(3, 0)만 구하면 돼!'),
        ElemCoachingOption(label: 'B', text: '2PI²', feedback: '직각삼각형의 빗변이 PI이므로 d₁² + d₂² = PI²이야!'),
      ],
      correctIndex: 0,
      keyTakeaway: 'd₁² + d₂² = PI², 교점 I(3, 0).',
    ),
    ElemCoachingStep(
      title: 'Step 3. 원 위의 점 P에 대한 PI²의 최대·최소 합 공식',
      horongPrompt: '원 C의 중심은 C(4, 4), 반지름 r = 3이야. 중심과 I(3, 0) 사이의 거리를 d라 하면 d² = 1² + 4² = 17이야. PI의 최댓값은 d + r, 최솟값은 d − r이므로 PI²의 최대 + 최소는?',
      options: [
        ElemCoachingOption(label: 'A', text: '(d + r) + (d − r) = 2d = 2√{17}', feedback: '문제는 PI가 아니라 d₁² + d₂² = PI²의 최댓값과 최솟값의 합을 묻고 있어!'),
        ElemCoachingOption(label: 'B', text: '(d + r)² + (d − r)² = 2(d² + r²) = 2(17 + 9) = 52', feedback: '완벽해! 무리수 √{17}이 전개 과정에서 2dr 항이 상쇄되며 깔끔한 정수 52가 돼!'),
      ],
      correctIndex: 1,
      keyTakeaway: '(d + r)² + (d − r)² = 2(d² + r²) = 52.',
    ),
    ElemCoachingStep(
      title: 'Step 4. 일반식 확인',
      horongPrompt: '다른 문제에서 교점 I가 원의 내부에 있어 d < r이 되더라도, PI²의 최댓값과 최솟값의 합 식은 어떻게 될까?',
      options: [
        ElemCoachingOption(label: 'A', text: '제곱의 합이라 (r + d)² + (r − d)² = 2(d² + r²)로 일반식이 똑같다!', feedback: '완벽히 마스터했어! 대표 문제에서도 2(17 + 9) = 52야.'),
        ElemCoachingOption(label: 'B', text: '원 안에 있으면 부호가 바뀌어 2(r² − d²)가 된다.', feedback: '(r − d)² = (d − r)²이므로 제곱의 합은 d와 r의 대소와 무관하게 언제나 2(d² + r²)로 같아!'),
      ],
      correctIndex: 0,
      keyTakeaway: '최댓값 + 최솟값 = 2(d² + r²) (대표 문제 답 = 52).',
    ),
  ],
  finalSummary: '두 직선의 각의 이등분선은 교점 I에서 직교하므로 d₁² + d₂² = PI²이다. 원 위 점 P의 PI² 최대+최소는 항상 2(CI² + r²)로 끝난다.',
);


const h1LineCoach04 = ElemCoachingScript(
  typeId: 'h1_line_hd_04',
  problemTitle: '아폴로니우스의 원과 정수 넓이 점의 개수',
  representativeProblem:
      '좌표평면 위의 두 점 A(−2, 0), B(4, 0)에 대하여 PA = 2PB를 만족시키는 점 P 전체의 집합이 나타내는 도형을 Γ라 하자. Γ 위의 점 P 중 직선 AB 위에 있지 않은 점에 대하여 삼각형 PAB의 넓이가 정수가 되도록 하는 점 P의 개수를 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 아폴로니우스의 원 Γ 구하기',
      horongPrompt: 'PA : PB = 2 : 1인 점 P의 자취 Γ는 AB를 2 : 1로 내분하는 점 (2, 0)과 외분하는 점 (10, 0)을 지름의 양 끝으로 하는 원이야! 중심과 반지름은?',
      options: [
        ElemCoachingOption(label: 'A', text: '중심 (4, 0), 반지름 6', feedback: '지름의 양 끝이 (2, 0)과 (10, 0)이므로 중점은 (6, 0), 반지름은 4야!'),
        ElemCoachingOption(label: 'B', text: '중심 (6, 0), 반지름 4', feedback: '정확해! (x − 6)² + y² = 16이야.'),
      ],
      correctIndex: 1,
      keyTakeaway: 'Γ: (x − 6)² + y² = 16 (반지름 4).',
    ),
    ElemCoachingStep(
      title: 'Step 2. 삼각형 PAB의 넓이를 |y|로 나타내기',
      horongPrompt: '밑변 AB = 6이 x축 위에 있으므로 높이는 |y|야. 넓이와 그 범위는?',
      options: [
        ElemCoachingOption(label: 'A', text: '△PAB = 3|y|, 범위는 0 < 3|y| ≤ 12', feedback: '정확해! 직선 AB 위(y = 0)는 제외되므로 0 < |y| ≤ 4, 즉 0 < 넓이 ≤ 12야.'),
        ElemCoachingOption(label: 'B', text: '△PAB = 6|y|, 범위는 0 < 6|y| ≤ 24', feedback: '삼각형 넓이이므로 {1/2} × 6 × |y| = 3|y|야!'),
      ],
      correctIndex: 0,
      keyTakeaway: '△PAB = 3|y| ∈ (0, 12].',
    ),
    ElemCoachingStep(
      title: 'Step 3. 초고위험 함정! 넓이가 정수일 때 가능한 3|y|의 값',
      horongPrompt: '넓이 3|y|가 정수(자연수)가 되려면 3|y|로 가능한 값은 무엇일까? (|y|가 정수일 필요는 없어!)',
      options: [
        ElemCoachingOption(label: 'A', text: '3|y| ∈ {1, 2, 3, …, 12} (총 12개의 높이 |y| = {1/3}, {2/3}, …, {12/3})', feedback: '최고의 함정을 피했어! |y|가 정수라고 착각해 {3, 6, 9, 12}만 세면 14개로 크게 틀려. 1부터 12까지 모두 가능해!'),
        ElemCoachingOption(label: 'B', text: '|y|가 정수여야 하므로 3|y| ∈ {3, 6, 9, 12}뿐이다.', feedback: '잠깐! |y| = {1/3}이어도 넓이 3|y| = 1은 완벽한 정수야! 문제에는 y가 정수라는 조건이 없어.'),
      ],
      correctIndex: 0,
      keyTakeaway: '가능한 정수 넓이 k = 1, 2, …, 12 (|y| = {k/3}).',
    ),
    ElemCoachingStep(
      title: 'Step 4. 수평선과 원의 교점 개수 세기',
      horongPrompt: 'k = 1, 2, …, 11에서는 |y| < 4이므로 y = +{k/3}, −{k/3} 각각 원과 2점씩 만나 총 4개씩! 그리고 k = 12(|y| = 4)에서는 최상단·최하단 접점 2개뿐이야. 전체 개수는?',
      options: [
        ElemCoachingOption(label: 'A', text: '12 × 4 = 48개', feedback: 'k = 12(|y| = 4)일 때는 원에 접해서 y = 4, y = −4 각각 1개씩 총 2개뿐이야! 46개야.'),
        ElemCoachingOption(label: 'B', text: '11 × 4 + 2 = 46개', feedback: '완벽해! 44 + 2 = 46개로 경계 접점 2개까지 정확히 셌어.'),
      ],
      correctIndex: 1,
      keyTakeaway: '11 × 4 + 2 = 46개.',
    ),
  ],
  finalSummary: '아폴로니우스의 원 위 정수 넓이 점 세기는 ① 0 < S ≤ S_max에서 정수 S를 모두 세고(|y|가 분수여도 OK!) ② 0 < S < S_max는 각 4개씩, S_max 자체가 정수일 때만 최상·최하 접점 2개를 더하자.',
);

const h1LineCoach05 = ElemCoachingScript(
  typeId: 'h1_line_hd_05',
  problemTitle: '정점을 지나는 직선과 선분의 교점 (수직선 예외)',
  representativeProblem:
      '좌표평면 위의 두 점 A(0, 4), B(4, 0)과 실수 a에 대하여 직선 lₐ : (a + 2)x + (a − 1)y − 5a − 1 = 0이 선분 AB와 한 점에서 만나도록 하는 정수 a의 값의 합을 구하시오.',
  steps: [
    ElemCoachingStep(
      title: 'Step 1. 기울기 부등식 대신 더 안전한 판정법 선택하기',
      horongPrompt: 'a = 1일 때 직선 l₁은 3x − 6 = 0, 즉 x = 2(수직선!)가 되어 기울기가 정의되지 않아! 수직선 예외를 놓치지 않고 선분 AB와 만날 조건을 한 방에 쓰는 식은?',
      options: [
        ElemCoachingOption(label: 'A', text: '기울기 −{a + 2/a − 1}이 두 끝점 기울기 사이인지만 본다.', feedback: 'a − 1 = 0(a = 1)에서 분모가 0이 되어 수직선 해를 빼먹거나 부등호 방향이 뒤집혀 실수하기 쉬워!'),
        ElemCoachingOption(label: 'B', text: 'F(x, y) = (a + 2)x + (a − 1)y − 5a − 1에 대해 F(A)·F(B) ≤ 0!', feedback: '최고의 무기야! A와 B가 직선의 서로 반대쪽(또는 직선 위)에 있다는 뜻이라 수직선 a = 1도 자동으로 포함돼!'),
      ],
      correctIndex: 1,
      keyTakeaway: '선분 AB와 교점 존재 ⇔ F(A)·F(B) ≤ 0.',
    ),
    ElemCoachingStep(
      title: 'Step 2. F(0, 4)와 F(4, 0) 계산하기',
      horongPrompt: 'F(x, y) = (a + 2)x + (a − 1)y − 5a − 1에 A(0, 4)와 B(4, 0)을 대입하면?',
      options: [
        ElemCoachingOption(label: 'A', text: 'F(0, 4) = −a − 3, F(4, 0) = −a + 9', feedback: '상수항 −1을 놓쳤어! −4 − 1 = −5, +8 − 1 = +7이야.'),
        ElemCoachingOption(label: 'B', text: 'F(0, 4) = −a − 5, F(4, 0) = −a + 7', feedback: '정확해! (4a − 4 − 5a − 1 = −a − 5, 4a + 8 − 5a − 1 = −a + 7)'),
      ],
      correctIndex: 1,
      keyTakeaway: 'F(A) = −(a + 5), F(B) = −(a − 7).',
    ),
    ElemCoachingStep(
      title: 'Step 3. 부등식 F(A)·F(B) ≤ 0 풀고 a = 1 검산하기',
      horongPrompt: '(a + 5)(a − 7) ≤ 0을 풀면 −5 ≤ a ≤ 7이야. 혹시 a = 1일 때 직선 x = 2가 선분 AB와 만나고 정점 (2, 3)이 선분 AB 위에 있진 않은지 확인하면?',
      options: [
        ElemCoachingOption(label: 'A', text: '정점은 (2, 3)으로 선분 AB(x + y = 4) 밖이고, x = 2는 선분 AB의 중점 (2, 2)에서 딱 한 번 만난다!', feedback: '완벽한 검산이야! −5부터 7까지 13개 정수 모두 선분 AB와 정확히 한 점에서 만나.'),
        ElemCoachingOption(label: 'B', text: 'a = 1은 y 계수가 0이라 제외해야 한다.', feedback: 'x = 2도 멀쩡한 직선이고 선분 AB의 점 (2, 2)를 지나므로 반드시 포함해야 해!'),
      ],
      correctIndex: 0,
      keyTakeaway: '정수 a ∈ {−5, −4, …, 7} (a = 1 포함!).',
    ),
    ElemCoachingStep(
      title: 'Step 4. 정수 a의 합 구하기',
      horongPrompt: '−5부터 7까지의 합(−5..5 상쇄 + 6 + 7)은?',
      options: [
        ElemCoachingOption(label: 'A', text: '6 + 7 = 13', feedback: '깔끔해! F(A)F(B) ≤ 0 하나로 수직선 함정 없이 13을 정확히 얻었어.'),
        ElemCoachingOption(label: 'B', text: '12', feedback: '수직선 a = 1을 빼서 12가 나왔어! x = 2도 (2, 2)에서 만나므로 13이야.'),
      ],
      correctIndex: 0,
      keyTakeaway: '합 = 13.',
    ),
  ],
  finalSummary: '매개변수 직선 F(x, y) = 0과 선분 AB의 교점 문제는 F(A)·F(B) ≤ 0으로 수직선 예외까지 한 번에 잡는다. 단, 「한 점에서 만남」 조건이므로 직선 계수가 모두 0인 퇴화 경우와 F(A) = F(B) = 0(선분 AB 전체 포함)은 반드시 제외하자.',
);

// ───────────────────────── h1_line_advanced.dart 연결용 헬퍼 ─────────────────────────

ElemAdvancedItem h1LineHardGenLv2(Random r, int sub) => sub == 0 ? _pick(r, _t307Bank) : _pick(r, _t308Bank);
ElemAdvancedItem h1LineHardGenLv3(Random r, int sub) => switch (sub) {
  0 => _pick(r, _t301Bank),
  1 => _pick(r, _t303Bank),
  _ => _pick(r, _t306Bank),
};
ElemAdvancedItem h1LineHardGenLv4(Random r, int sub) => switch (sub) {
  0 => throw ArgumentError("held 03-02"),
  1 => _pick(r, _t304Bank),
  _ => _pick(r, _t305Bank),
};
