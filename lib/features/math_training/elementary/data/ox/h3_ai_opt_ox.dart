/// 고3 「인공지능 수학」 「AI최적」 소단원 개념 OX 은행.
///
/// `고3-AI최적-01` 손실함수와 평균제곱오차, `고3-AI최적-02` 경사하강법과 학습률,
/// `고3-AI최적-03` 지역 최솟값 주의.
/// 원본 Word 문서: `docs/math/ox/<treeId>_<소단원명>_개념OX.docx`.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';

const Map<String, List<ElemConceptOxItem>> h3AiOptOxBanks = {
  '고3-AI최적-01': _h3AiOpt01Ox,
  '고3-AI최적-02': _h3AiOpt02Ox,
  '고3-AI최적-03': _h3AiOpt03Ox,
};

const List<ElemConceptOxItem> _h3AiOpt01Ox = [
  ElemConceptOxItem(
    statement: '손실함수는 예측이 실제값과 얼마나 다른지를 수 하나로 나타낸 함수이다.',
    answer: true,
    reason: '손실이 작을수록 예측이 실제값에 가까워요.',
    misconceptionTag: 'loss_def',
  ),
  ElemConceptOxItem(
    statement: '오차의 합이 0이면 모든 예측이 실제값과 같다.',
    answer: false,
    reason: '양수 오차와 음수 오차가 서로 지워져 합이 0이 될 수 있어요.',
    misconceptionTag: 'error_sum',
  ),
  ElemConceptOxItem(
    statement: '오차를 제곱해 더하면 양수 오차와 음수 오차가 서로 지워지지 않는다.',
    answer: true,
    reason: '제곱한 값은 0 이상이에요.',
    misconceptionTag: 'squared_error',
  ),
  ElemConceptOxItem(
    statement: '평균제곱오차 MSE = {1/n}∑(yᵢ − ŷᵢ)²이다.',
    answer: true,
    reason: '오차를 제곱해 더한 뒤 자료의 개수로 나누어요.',
    misconceptionTag: 'mse',
  ),
  ElemConceptOxItem(
    statement: '평균제곱오차 MSE는 오차를 제곱하지 않고 더한 뒤 자료의 개수로 나눈 값이다.',
    answer: false,
    reason: '제곱하지 않고 더하면 오차가 서로 지워질 수 있어요. MSE는 오차를 제곱해 더해요.',
    misconceptionTag: 'mse_no_square',
  ),
  ElemConceptOxItem(
    statement: '오차가 2인 자료는 MSE에 4만큼 들어간다.',
    answer: true,
    reason: '오차를 제곱하므로 2² = 4가 더해져요.',
    misconceptionTag: 'squared_contribution',
  ),
  ElemConceptOxItem(
    statement: 'MSE는 오차를 제곱한 단위이므로, 실제 오차의 크기와 느낌이 다를 수 있다.',
    answer: true,
    reason: '오차 2가 4로 들어가므로 원래 단위와 달라요.',
    misconceptionTag: 'mse_unit',
  ),
  ElemConceptOxItem(
    statement: '오차 1, 0, 2, 1의 오차제곱합은 6이다.',
    answer: true,
    reason: '1 + 0 + 4 + 1 = 6이에요.',
    misconceptionTag: 'sse_example',
  ),
  ElemConceptOxItem(
    statement: '오차 1, 0, 2, 1의 오차제곱합은 4이다.',
    answer: false,
    reason: '오차를 그냥 더한 4가 아니라, 제곱해 더한 1 + 0 + 4 + 1 = 6이에요.',
    misconceptionTag: 'sse_example_error',
  ),
  ElemConceptOxItem(
    statement: '모든 자료를 하나의 상수 c로 예측할 때, 평균제곱오차를 가장 작게 하는 c는 자료의 평균이다.',
    answer: true,
    reason: '2, 4, 9에서 L(c) = (c − 5)² + {26/3}이므로 c = 5, 곧 평균에서 최소예요.',
    misconceptionTag: 'constant_mean',
  ),
  ElemConceptOxItem(
    statement: '모든 자료를 하나의 상수 c로 예측할 때, 오차의 절댓값의 평균을 가장 작게 하는 c는 자료의 평균이다.',
    answer: false,
    reason: '오차의 절댓값의 평균(MAE)을 가장 작게 하는 값은 평균이 아니라 중앙값이에요.',
    misconceptionTag: 'mae_median',
  ),
  ElemConceptOxItem(
    statement: '손실을 무엇으로 정하느냐에 따라 가장 좋은 예측값이 달라질 수 있다.',
    answer: true,
    reason: '제곱오차는 평균, 절댓값 오차는 중앙값에서 가장 작아져요.',
    misconceptionTag: 'loss_choice',
  ),
  ElemConceptOxItem(
    statement: '자료 2, 4, 9의 평균은 4이다.',
    answer: false,
    reason: '4는 중앙값이고, 평균은 (2 + 4 + 9) ÷ 3 = 5예요.',
    misconceptionTag: 'mean_example_error',
  ),
  ElemConceptOxItem(
    statement: '자료 2, 4, 9의 중앙값은 5이다.',
    answer: false,
    reason: '크기순으로 놓으면 가운데 값은 4이고, 5는 평균이에요.',
    misconceptionTag: 'median_example',
  ),
  ElemConceptOxItem(
    statement: '원점을 지나는 직선 ŷ = wx로 예측할 때, 손실 L(w)를 가장 작게 하는 w가 가장 좋은 기울기이다.',
    answer: true,
    reason: '손실이 가장 작은 모수를 찾는 것이 학습이에요.',
    misconceptionTag: 'best_slope',
  ),
  ElemConceptOxItem(
    statement: '각 자료에서 {y/x}를 구해 평균한 값이 손실을 가장 작게 하는 w이다.',
    answer: false,
    reason: '제곱오차를 가장 작게 하는 w는 각 점의 기울기의 평균과 다를 수 있어요.',
    misconceptionTag: 'slope_average',
  ),
  ElemConceptOxItem(
    statement: '학습은 손실함수의 값을 가장 작게 하는 모수를 찾는 과정이다.',
    answer: true,
    reason: '손실함수 L(모수)의 최솟값을 찾아요.',
    misconceptionTag: 'learning_def',
  ),
  ElemConceptOxItem(
    statement: '학습 자료의 손실을 0으로 만들면 새 자료에서도 예측이 정확하다.',
    answer: false,
    reason: '학습 자료에만 맞춘 경우 새 자료에서는 오히려 틀릴 수 있으므로, 손실은 새 자료로도 확인해요.',
    misconceptionTag: 'train_zero',
  ),
  ElemConceptOxItem(
    statement: '손실함수의 값이 작을수록 예측이 실제값에 가깝다고 본다.',
    answer: true,
    reason: '손실은 틀린 정도를 나타내므로 작을수록 좋아요.',
    misconceptionTag: 'loss_small',
  ),
  ElemConceptOxItem(
    statement: 'MSE에서 자료의 개수 n으로 나누는 것은 자료의 개수가 다른 경우에도 손실을 비교할 수 있게 한다.',
    answer: true,
    reason: '합만 보면 자료가 많을수록 커지므로 평균을 내요.',
    misconceptionTag: 'divide_n',
  ),
  ElemConceptOxItem(
    statement: '오차가 모두 0이면 MSE는 1이다.',
    answer: false,
    reason: '제곱한 오차가 모두 0이므로 MSE도 0이에요.',
    misconceptionTag: 'mse_zero_error2',
  ),
  ElemConceptOxItem(
    statement: 'MSE가 0이면 적어도 하나의 예측은 실제값과 다르다.',
    answer: false,
    reason: '제곱한 오차의 평균이 0이면 모든 오차가 0이에요.',
    misconceptionTag: 'mse_zero_error',
  ),
  ElemConceptOxItem(
    statement: '오차의 절댓값의 평균을 MSE라고 한다.',
    answer: false,
    reason: '오차의 절댓값의 평균은 MAE이고, MSE는 오차를 제곱해 평균한 값이에요.',
    misconceptionTag: 'mae_name_error',
  ),
  ElemConceptOxItem(
    statement: '손실함수는 예측이 틀릴수록 작은 값을 가진다.',
    answer: false,
    reason: '손실은 틀린 정도이므로 예측이 틀릴수록 커져요.',
    misconceptionTag: 'loss_direction',
  ),
];

const List<ElemConceptOxItem> _h3AiOpt02Ox = [
  ElemConceptOxItem(
    statement: '경사하강법은 손실함수의 기울기의 반대 방향으로 모수를 조금씩 옮겨 손실을 줄이는 방법이다.',
    answer: true,
    reason: '내리막 방향으로 가면 손실이 줄어요.',
    misconceptionTag: 'gradient_descent',
  ),
  ElemConceptOxItem(
    statement: '경사하강법의 갱신 규칙은 w ← w − η × L′(w)이다.',
    answer: true,
    reason: '기울기의 반대 방향으로 학습률만큼 옮겨요.',
    misconceptionTag: 'update_rule',
  ),
  ElemConceptOxItem(
    statement: '경사하강법의 갱신 규칙은 w ← w + η × L′(w)이다.',
    answer: false,
    reason: '더하면 오르막으로 가서 손실이 커져요. 기울기를 빼야 해요.',
    misconceptionTag: 'sign_error',
  ),
  ElemConceptOxItem(
    statement: 'L(w) = (w − 3)² + 1이면 L′(w) = 2(w − 3)이다.',
    answer: true,
    reason: '합성함수의 미분으로 2(w − 3)이에요.',
    misconceptionTag: 'derivative_example',
  ),
  ElemConceptOxItem(
    statement: 'L(w) = (w − 3)² + 1의 최솟값은 w = 3에서 1이다.',
    answer: true,
    reason: '(w − 3)² ≥ 0이므로 w = 3일 때 최솟값 1이에요.',
    misconceptionTag: 'minimum_example',
  ),
  ElemConceptOxItem(
    statement: 'L′(w) > 0인 곳에서는 w를 키우는 방향으로 옮기면 손실이 줄어든다.',
    answer: false,
    reason: '기울기가 양수이면 w를 줄이는 쪽이 내리막이에요.',
    misconceptionTag: 'positive_slope_direction',
  ),
  ElemConceptOxItem(
    statement: '학습률 η는 한 번에 옮기는 폭과 관계없이 출발점만 정하는 값이다.',
    answer: false,
    reason: 'η가 크면 한 걸음이 크고, 작으면 작아요.',
    misconceptionTag: 'learning_rate_error',
  ),
  ElemConceptOxItem(
    statement: 'L(w) = (w − 3)² + 1에서 w = 4이고 η = 0.25이면, 한 번 갱신한 w는 3.5이다.',
    answer: true,
    reason: '기울기는 2(4 − 3) = 2이고, 4 − 0.25 × 2 = 3.5예요.',
    misconceptionTag: 'step_example',
  ),
  ElemConceptOxItem(
    statement: 'L(w) = (w − 3)² + 1에서 w = 4이고 η = 0.25이면, 한 번 갱신한 w는 4.5이다.',
    answer: false,
    reason: '기울기를 더하면 4.5가 되지만, 빼야 하므로 3.5예요.',
    misconceptionTag: 'step_example_error',
  ),
  ElemConceptOxItem(
    statement: 'L(w) = (w − 3)² + 1에서 경사하강법을 하면 w − 3은 한 번마다 (1 − 2η)배가 된다.',
    answer: true,
    reason: 'w − η × 2(w − 3) − 3 = (1 − 2η)(w − 3)이에요.',
    misconceptionTag: 'contraction',
  ),
  ElemConceptOxItem(
    statement: 'L(w) = (w − 3)² + 1에서 꼭짓점이 아닌 곳에서 출발하면, 0 < η < 1일 때 w는 꼭짓점 3으로 수렴한다.',
    answer: true,
    reason: '|1 − 2η| < 1이므로 꼭짓점까지의 거리가 매번 줄어들어요.',
    misconceptionTag: 'convergence',
  ),
  ElemConceptOxItem(
    statement: 'L(w) = (w − 3)² + 1에서 η = 1이면 w는 꼭짓점을 사이에 두고 같은 폭으로 왕복한다.',
    answer: true,
    reason: '1 − 2η = −1이므로 꼭짓점 반대편 같은 거리로 옮겨 가요.',
    misconceptionTag: 'oscillate',
  ),
  ElemConceptOxItem(
    statement: 'L(w) = (w − 3)² + 1에서 η > 1이면 w는 꼭짓점으로 더 빨리 수렴한다.',
    answer: false,
    reason: '|1 − 2η| > 1이므로 왕복하면서 꼭짓점에서 점점 멀어져요.',
    misconceptionTag: 'diverge',
  ),
  ElemConceptOxItem(
    statement: '학습률이 너무 작으면 수렴하더라도 꼭짓점에 가까워지는 속도가 아주 느리다.',
    answer: true,
    reason: '1 − 2η가 1에 가까워 오차가 거의 줄지 않아요.',
    misconceptionTag: 'slow_rate',
  ),
  ElemConceptOxItem(
    statement: '학습률이 작을수록 한 걸음이 정확해지므로 학습은 빨라진다.',
    answer: false,
    reason: '학습률이 너무 작으면 한 걸음이 작아 수렴이 느려요.',
    misconceptionTag: 'small_rate_fast',
  ),
  ElemConceptOxItem(
    statement: '변수가 w, b 두 개이면 w와 b를 각각 그쪽 기울기를 이용해 갱신한다.',
    answer: true,
    reason: 'w ← w − η × (w 쪽 기울기), b ← b − η × (b 쪽 기울기)예요.',
    misconceptionTag: 'two_variables',
  ),
  ElemConceptOxItem(
    statement: '변수가 둘이면 w를 먼저 고친 뒤, 고친 w로 b의 기울기를 구해 b를 고친다.',
    answer: false,
    reason: '같은 시점의 값으로 두 기울기를 구해 동시에 고쳐요.',
    misconceptionTag: 'sequential_update',
  ),
  ElemConceptOxItem(
    statement: '기울기가 0인 곳에 도착해도 경사하강법은 모수를 계속 옮긴다.',
    answer: false,
    reason: '빼는 값이 η × 0 = 0이므로 그대로 머물러요.',
    misconceptionTag: 'zero_gradient_error',
  ),
  ElemConceptOxItem(
    statement: '손실함수가 아래로 볼록한 포물선이면, 경사하강법은 학습률이 알맞을 때 최솟값 쪽으로 가까워진다.',
    answer: true,
    reason: '꼭짓점 양쪽에서 내리막 방향이 꼭짓점을 향해요.',
    misconceptionTag: 'convex_loss',
  ),
  ElemConceptOxItem(
    statement: '경사하강법에서 학습률은 처음에 정하면 학습하는 동안 바꿀 수 없다.',
    answer: false,
    reason: '학습률을 학습 도중에 줄여 가며 조절하기도 해요.',
    misconceptionTag: 'rate_change',
  ),
  ElemConceptOxItem(
    statement: 'L′(w) < 0이면 갱신 규칙에서 기울기를 빼므로 w는 작아진다.',
    answer: false,
    reason: '음수를 빼면 더하는 것이 되므로 w가 커지고, 이쪽이 내리막이에요.',
    misconceptionTag: 'negative_gradient_error',
  ),
  ElemConceptOxItem(
    statement: '한 번의 갱신으로 손실이 줄었다면, 학습률이 알맞게 골라졌다고 볼 수 있다.',
    answer: true,
    reason: '학습률이 너무 크면 한 번에 꼭짓점을 지나쳐 손실이 커질 수 있어요.',
    misconceptionTag: 'one_step_check',
  ),
  ElemConceptOxItem(
    statement: '경사하강법은 손실함수의 식을 몰라도 기울기를 이용하지 않고 모수를 무작위로 바꾸는 방법이다.',
    answer: false,
    reason: '손실함수의 기울기를 계산해 그 반대 방향으로 모수를 옮기는 방법이에요.',
    misconceptionTag: 'random_error',
  ),
  ElemConceptOxItem(
    statement: '학습률이 0이면 모수는 한 번에 최솟값으로 옮겨진다.',
    answer: false,
    reason: 'η × L′(w) = 0이므로 w가 그대로예요.',
    misconceptionTag: 'zero_rate_error',
  ),
];

const List<ElemConceptOxItem> _h3AiOpt03Ox = [
  ElemConceptOxItem(
    statement: '손실함수에 골짜기가 여러 개 있으면 극솟값도 여러 개일 수 있다.',
    answer: true,
    reason: '주변보다 낮은 골짜기마다 극솟값이 생겨요.',
    misconceptionTag: 'multiple_minima',
  ),
  ElemConceptOxItem(
    statement: '손실함수 f에 대하여 f′(w) = 0인 점은 기울기가 0이므로 모두 극소점이다.',
    answer: false,
    reason: '극대점이거나 극값이 아닌 점일 수도 있으므로, f′의 부호가 어떻게 바뀌는지 확인해야 해요.',
    misconceptionTag: 'critical_point',
  ),
  ElemConceptOxItem(
    statement: 'f′의 부호가 −에서 +로 바뀌는 점은 극소점이다.',
    answer: true,
    reason: '감소하다가 증가로 바뀌는 곳이 극소예요.',
    misconceptionTag: 'local_min',
  ),
  ElemConceptOxItem(
    statement: '손실함수 f에 대하여 f′의 부호가 +에서 −로 바뀌는 점은 극소점이다.',
    answer: false,
    reason: '증가하다가 감소로 바뀌는 곳은 극대점이에요.',
    misconceptionTag: 'local_max_error',
  ),
  ElemConceptOxItem(
    statement: '경사하강법에서 출발점에 따라 도착하는 극솟값이 달라질 수 있다.',
    answer: true,
    reason: '가까운 골짜기로 내려가므로 출발점이 도착점을 정해요.',
    misconceptionTag: 'starting_point',
  ),
  ElemConceptOxItem(
    statement: '학습률을 충분히 작게 잡으면, 출발점이 달라도 경사하강법은 같은 극솟값에 도착한다.',
    answer: false,
    reason: '학습률이 작아도 출발점에 따라 서로 다른 골짜기로 내려갈 수 있어요.',
    misconceptionTag: 'small_rate_same',
  ),
  ElemConceptOxItem(
    statement: '극대점에서 정확히 출발하면 기울기가 0이므로 경사하강법은 움직이지 않는다.',
    answer: true,
    reason: '옮기는 양이 0이라 극대점에 그대로 머물러요.',
    misconceptionTag: 'start_at_max',
  ),
  ElemConceptOxItem(
    statement: '전역 최솟값은 극솟값 가운데 가장 작은 값이다. (양 끝에서 함숫값이 커지는 경우)',
    answer: true,
    reason: '여러 골짜기 가운데 가장 깊은 곳의 값이에요.',
    misconceptionTag: 'global_min',
  ),
  ElemConceptOxItem(
    statement: '경사하강법이 멈추면 전역 최솟값을 찾은 것이다. 멈춘 곳은 기울기가 0인 가장 낮은 곳이기 때문이다.',
    answer: false,
    reason: '지역 극솟값에서 멈출 수 있으므로, 극솟값들을 견주어 확인해야 해요.',
    misconceptionTag: 'stopped_global',
  ),
  ElemConceptOxItem(
    statement: '지역 최솟값은 그 주변에서만 가장 작은 값이고, 전체에서 가장 작은 값이 아닐 수 있다.',
    answer: true,
    reason: '다른 골짜기가 더 깊을 수 있어요.',
    misconceptionTag: 'local_min_def',
  ),
  ElemConceptOxItem(
    statement: 'f′(w) = 0이지만 그 좌우에서 f′의 부호가 바뀌지 않으면, 그 점은 극값이 아니다.',
    answer: true,
    reason: '한쪽에서는 계속 감소하거나 계속 증가하므로 극값이 아니에요.',
    misconceptionTag: 'not_extremum',
  ),
  ElemConceptOxItem(
    statement: '경사하강법은 기울기가 거의 0인 평평한 곳에서 아주 느려지거나 멈춘 것처럼 보일 수 있다.',
    answer: true,
    reason: '한 걸음이 기울기에 비례하므로 평평하면 거의 움직이지 않아요.',
    misconceptionTag: 'flat_region',
  ),
  ElemConceptOxItem(
    statement: '여러 출발점에서 경사하강법을 해 보고 얻은 극솟값들을 비교하면 전역 최솟값을 찾는 데 도움이 된다.',
    answer: true,
    reason: '여러 골짜기를 찾아 그중 가장 작은 값을 골라요.',
    misconceptionTag: 'multiple_starts',
  ),
  ElemConceptOxItem(
    statement: '출발점을 하나만 골라 경사하강법을 하면 전역 최솟값을 찾을 수 있다.',
    answer: false,
    reason: '그 출발점이 다른 골짜기로 이어지면 지역 최솟값에 멈출 수 있어요.',
    misconceptionTag: 'single_start',
  ),
  ElemConceptOxItem(
    statement: '실제 인공지능의 손실함수는 골짜기가 매우 많을 수 있어, 출발점과 학습률을 바꾸어 여러 번 학습해 보기도 한다.',
    answer: true,
    reason: '한 번의 학습으로 가장 좋은 곳을 찾는다는 보장이 없어요.',
    misconceptionTag: 'many_valleys',
  ),
  ElemConceptOxItem(
    statement: '극솟값이 하나뿐인 손실함수에서도 경사하강법이 도착한 극솟값은 전역 최솟값이 아닐 수 있다.',
    answer: false,
    reason: '비교할 다른 극솟값이 없으므로 그 값이 가장 작아요.',
    misconceptionTag: 'single_minimum_error',
  ),
  ElemConceptOxItem(
    statement: '아래로 볼록한 이차함수 모양의 손실은 그래프가 두 번 꺾이므로 극솟값이 두 개이다.',
    answer: false,
    reason: '포물선은 꼭짓점 하나에서만 극솟값을 가져요.',
    misconceptionTag: 'quadratic_min_error',
  ),
  ElemConceptOxItem(
    statement: '사차함수 모양의 손실은 차수가 짝수이므로 극솟값을 가질 수 없다.',
    answer: false,
    reason: '양 끝이 위로 올라가는 사차함수는 골짜기가 두 개일 수 있어요.',
    misconceptionTag: 'quartic_minima_error',
  ),
  ElemConceptOxItem(
    statement: '경사하강법은 손실함수의 기울기 방향으로 모수를 옮기므로 손실이 커지는 방향으로 움직인다.',
    answer: false,
    reason: '기울기의 반대 방향, 곧 손실이 줄어드는 방향으로 옮겨요.',
    misconceptionTag: 'ascent_error',
  ),
  ElemConceptOxItem(
    statement: '출발점이 어떤 골짜기의 비탈에 있으면, 경사하강법은 그 골짜기의 바닥 쪽으로 내려가기 쉽다.',
    answer: true,
    reason: '내리막 방향이 그 골짜기의 바닥을 향하기 때문이에요.',
    misconceptionTag: 'valley_slope',
  ),
  ElemConceptOxItem(
    statement: '극댓값은 그 주변에서 가장 큰 값이지만, 전체에서 가장 작은 전역 최솟값이 될 수도 있다.',
    answer: false,
    reason: '극댓값은 주변보다 큰 값이므로 가장 작은 값이 될 수 없어요.',
    misconceptionTag: 'max_as_min',
  ),
  ElemConceptOxItem(
    statement: '학습률이 너무 크면 골짜기를 지나쳐 다른 곳으로 튈 수 있다.',
    answer: true,
    reason: '한 걸음이 너무 크면 바닥을 넘어 반대편으로 가요.',
    misconceptionTag: 'overshoot',
  ),
  ElemConceptOxItem(
    statement: 'f′(w) = 0인 점에서 경사하강법을 시작하면 모수는 기울기의 반대 방향으로 크게 움직인다.',
    answer: false,
    reason: '기울기가 0이면 옮기는 양도 0이에요.',
    misconceptionTag: 'stationary_start_error',
  ),
  ElemConceptOxItem(
    statement: '지역 최솟값과 전역 최솟값은 둘 다 가장 작은 값을 뜻하므로 같은 뜻이다.',
    answer: false,
    reason: '지역 최솟값은 주변에서만 가장 작은 값이고, 전역 최솟값은 전체에서 가장 작은 값이에요.',
    misconceptionTag: 'local_global_same',
  ),
];
