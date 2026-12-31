/// 고3 「인공지능 수학」 「AI기초」 소단원 개념 OX 은행.
///
/// `고3-AI기초-01` 데이터를 수로 나타내기, `고3-AI기초-02` 가중합으로 판단하기.
/// 원본 Word 문서: `docs/math/ox/<treeId>_<소단원명>_개념OX.docx`.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';

const Map<String, List<ElemConceptOxItem>> h3AiIntroOxBanks = {
  '고3-AI기초-01': _h3AiIntro01Ox,
  '고3-AI기초-02': _h3AiIntro02Ox,
};

const List<ElemConceptOxItem> _h3AiIntro01Ox = [
  ElemConceptOxItem(
    statement: '데이터를 컴퓨터가 다루려면 특징을 골라 수로 나타내야 하고, 이렇게 늘어놓은 수를 벡터로 볼 수 있다.',
    answer: true,
    reason: '무게, 크기 같은 특징을 정해진 순서로 적으면 하나의 벡터가 돼요.',
    misconceptionTag: 'feature_vector',
  ),
  ElemConceptOxItem(
    statement: '특징을 벡터로 적을 때 특징의 순서를 바꾸어도 컴퓨터는 같은 데이터로 읽는다.',
    answer: false,
    reason: '순서가 정해져 있으므로, 순서를 섞으면 다른 특징의 값으로 읽어요.',
    misconceptionTag: 'order_matters',
  ),
  ElemConceptOxItem(
    statement: '무게, 지름, 당도를 이 순서로 적을 때, 사과를 (300, 13, 9)로 적었다면 300은 무게를 뜻한다.',
    answer: true,
    reason: '첫째 성분이 무게이므로 300 g을 뜻해요.',
    misconceptionTag: 'feature_order',
  ),
  ElemConceptOxItem(
    statement: '무게, 지름, 당도를 이 순서로 적기로 했을 때, (13, 300, 9)는 (300, 13, 9)와 같은 과일을 나타낸다.',
    answer: false,
    reason: '첫째 성분이 13이면 무게가 13 g인 과일로 읽으므로 같은 데이터가 아니에요.',
    misconceptionTag: 'order_swap',
  ),
  ElemConceptOxItem(
    statement: '범주를 나타내는 원-핫 벡터는 해당하는 범주의 자리만 1이고 나머지는 모두 0인 벡터이다.',
    answer: true,
    reason: '빨강, 초록, 노랑이면 빨강은 (1, 0, 0)으로 나타내요.',
    misconceptionTag: 'one_hot',
  ),
  ElemConceptOxItem(
    statement: '원-핫 벡터에서는 범주마다 1을 하나씩 두므로 1의 개수는 범주의 개수와 같다.',
    answer: false,
    reason: '원-핫 벡터에서 1은 하나뿐이고, 범주가 4개이면 4차원 벡터에 1이 하나 있어요.',
    misconceptionTag: 'one_hot_count',
  ),
  ElemConceptOxItem(
    statement: '범주가 빨강, 초록, 노랑의 세 가지일 때, 초록을 원-핫 벡터로 나타내면 (0, 1, 0)이다.',
    answer: true,
    reason: '둘째 자리가 초록이므로 둘째 성분만 1이에요.',
    misconceptionTag: 'one_hot_example',
  ),
  ElemConceptOxItem(
    statement: '범주를 1, 2, 3처럼 하나의 수로 나타내면, 3이 1보다 크므로 노랑이 빨강보다 크다는 뜻이 된다.',
    answer: false,
    reason: '범주에 붙인 수는 이름표일 뿐이라 크기 비교에 뜻이 없어요. 그래서 원-핫 벡터를 써요.',
    misconceptionTag: 'category_number',
  ),
  ElemConceptOxItem(
    statement: '두 데이터 (x₁, y₁), (x₂, y₂) 사이의 거리의 제곱은 (x₁ − x₂)² + (y₁ − y₂)²이다.',
    answer: true,
    reason: '좌표평면에서 두 점 사이의 거리 공식을 제곱한 것이에요.',
    misconceptionTag: 'distance_squared',
  ),
  ElemConceptOxItem(
    statement: '두 데이터가 가까운 순서만 알고 싶을 때는 거리 대신 거리의 제곱끼리 비교해도 순서가 같다.',
    answer: true,
    reason: '거리는 0 이상이고 제곱은 순서를 바꾸지 않으므로, 근호를 풀지 않아도 돼요.',
    misconceptionTag: 'compare_squared',
  ),
  ElemConceptOxItem(
    statement: '두 데이터 사이의 거리가 가까울수록 거리의 제곱은 커진다.',
    answer: false,
    reason: '거리가 가까울수록 거리의 제곱도 작아져요.',
    misconceptionTag: 'squared_order_error',
  ),
  ElemConceptOxItem(
    statement: '(0, 0)과 (3, 4) 사이의 거리의 제곱은 거리와 같은 5이다.',
    answer: false,
    reason: '거리의 제곱은 3² + 4² = 25이고, 5는 거리예요.',
    misconceptionTag: 'squared_example_error',
  ),
  ElemConceptOxItem(
    statement: '특징마다 단위가 다르면, 값이 큰 특징이 거리를 거의 결정하게 되어 다른 특징의 차이가 묻힐 수 있다.',
    answer: true,
    reason: '무게처럼 수백 단위인 특징과 당도처럼 한 자리인 특징을 그대로 비교하면 무게 차이가 거리를 좌우해요.',
    misconceptionTag: 'unit_problem',
  ),
  ElemConceptOxItem(
    statement: '정규화한 값은 {x − 최솟값/최댓값 − 최솟값}으로 구하며, 이 값은 0 이상 1 이하이다.',
    answer: true,
    reason: '최솟값은 0, 최댓값은 1이 되도록 범위를 맞추는 방법이에요.',
    misconceptionTag: 'normalization',
  ),
  ElemConceptOxItem(
    statement: '정규화한 값은 분자에서 최댓값을 빼는 {x − 최댓값/최댓값 − 최솟값}으로 구한다.',
    answer: false,
    reason: '분자에서는 최솟값을 빼서, 최솟값일 때 0이 되게 해요.',
    misconceptionTag: 'normalization_error',
  ),
  ElemConceptOxItem(
    statement: '어떤 특징의 최솟값이 0이면, 그 특징의 값을 최댓값으로 나누는 것만으로 정규화한 값과 같아진다.',
    answer: true,
    reason: '최솟값이 0이면 분자에서 빼는 값이 0이고, 분모는 최댓값이 돼요.',
    misconceptionTag: 'min_zero',
  ),
  ElemConceptOxItem(
    statement: '정규화는 특징마다 값의 범위를 비슷하게 맞추어, 단위가 다른 특징을 함께 비교할 수 있게 한다.',
    answer: true,
    reason: '모든 특징을 0과 1 사이로 맞추면 한 특징이 거리를 독점하지 않아요.',
    misconceptionTag: 'normalization_purpose',
  ),
  ElemConceptOxItem(
    statement: '가장 가까운 이웃 분류는 새 데이터와 가장 가까운 기존 데이터의 분류를 새 데이터의 분류로 정하는 방법이다.',
    answer: true,
    reason: '가까운 이웃이 어느 쪽인지 보고 새 데이터를 분류해요.',
    misconceptionTag: 'nearest_neighbor',
  ),
  ElemConceptOxItem(
    statement: '가장 가까운 이웃을 찾을 때, 거리를 재기 전에 특징의 단위를 맞추지 않아도 이웃은 달라지지 않는다.',
    answer: false,
    reason: '단위를 맞추지 않으면 값이 큰 특징이 거리를 좌우해 이웃이 엉뚱하게 바뀔 수 있어요.',
    misconceptionTag: 'unit_neighbor',
  ),
  ElemConceptOxItem(
    statement: '새 데이터 (4, 5)와 기존 데이터 (2, 3) 사이의 거리의 제곱은 8이다.',
    answer: true,
    reason: '(4 − 2)² + (5 − 3)² = 4 + 4 = 8이에요.',
    misconceptionTag: 'neighbor_example',
  ),
  ElemConceptOxItem(
    statement: '새 데이터 (4, 5)와 기존 데이터 (2, 3) 사이의 거리의 제곱은 4이다.',
    answer: false,
    reason: '가로 차의 제곱 4와 세로 차의 제곱 4를 더해 8이에요.',
    misconceptionTag: 'neighbor_example_error',
  ),
  ElemConceptOxItem(
    statement: '가장 가까운 이웃 분류에서는 이웃을 여러 개 뽑아 다수결로 분류할 수 없다.',
    answer: false,
    reason: '이웃 하나만 보면 우연에 흔들릴 수 있어, 여러 이웃의 다수결을 쓰기도 해요.',
    misconceptionTag: 'knn_error',
  ),
  ElemConceptOxItem(
    statement: '벡터의 차원은 벡터에 들어 있는 성분의 개수가 아니라 성분 가운데 가장 큰 값이다.',
    answer: false,
    reason: '벡터의 차원은 벡터에 들어 있는 성분의 개수예요.',
    misconceptionTag: 'dimension_error',
  ),
  ElemConceptOxItem(
    statement: '원-핫 벡터 (0, 0, 1)은 세 범주 가운데 첫째 범주를 나타낸다.',
    answer: false,
    reason: '1이 있는 자리가 셋째이므로 셋째 범주를 나타내요.',
    misconceptionTag: 'one_hot_position',
  ),
];

const List<ElemConceptOxItem> _h3AiIntro02Ox = [
  ElemConceptOxItem(
    statement: '입력 x₁, x₂에 가중치 w₁, w₂를 곱해 더하고 편향 b를 더한 z = w₁x₁ + w₂x₂ + b를 가중합이라고 한다.',
    answer: true,
    reason: '특징마다 중요도를 가중치로 곱해 더한 값이에요.',
    misconceptionTag: 'weighted_sum',
  ),
  ElemConceptOxItem(
    statement: '가중합 z를 구할 때 편향 b는 결과에 영향이 없으므로 더하지 않아도 된다.',
    answer: false,
    reason: '편향 b는 판단 기준을 옮기는 값이라 z의 부호를 바꿀 수 있어요.',
    misconceptionTag: 'bias_missing',
  ),
  ElemConceptOxItem(
    statement: '퍼셉트론은 z ≥ 0이면 1, z < 0이면 0을 출력한다.',
    answer: true,
    reason: '가중합의 부호로 두 가지 가운데 하나를 결정해요.',
    misconceptionTag: 'output_rule',
  ),
  ElemConceptOxItem(
    statement: '퍼셉트론의 출력은 z의 크기에 따라 달라지므로, z = 100이면 z = 1일 때보다 더 큰 값을 출력한다.',
    answer: false,
    reason: '출력은 z의 크기가 아니라 부호만 보므로, z = 100이든 z = 1이든 출력은 1이에요.',
    misconceptionTag: 'output_magnitude',
  ),
  ElemConceptOxItem(
    statement: 'z = 0이면 퍼셉트론의 출력은 정해지지 않는다.',
    answer: false,
    reason: 'z ≥ 0에 z = 0도 들어가므로 출력은 1이에요.',
    misconceptionTag: 'zero_output_undefined',
  ),
  ElemConceptOxItem(
    statement: 'z = 0이면 퍼셉트론의 출력은 0이다.',
    answer: false,
    reason: '경계 위의 점은 z = 0이고, 이때 출력은 1이에요.',
    misconceptionTag: 'zero_output_error',
  ),
  ElemConceptOxItem(
    statement: 'w₁ = w₂ = 1, b = −1.5인 퍼셉트론은 입력이 (1, 1)일 때만 1을 출력하므로 AND 게이트가 된다.',
    answer: true,
    reason: '(1, 1)이면 z = 0.5 ≥ 0이고, 나머지는 z < 0이에요.',
    misconceptionTag: 'and_gate',
  ),
  ElemConceptOxItem(
    statement: 'w₁ = w₂ = 1, b = −0.5인 퍼셉트론은 입력이 둘 다 0일 때만 0을 출력하므로 OR 게이트가 된다.',
    answer: true,
    reason: '(0, 0)이면 z = −0.5 < 0이고, 하나라도 1이면 z ≥ 0이에요.',
    misconceptionTag: 'or_gate',
  ),
  ElemConceptOxItem(
    statement: 'w₁ = w₂ = 1, b = −0.5인 퍼셉트론은 AND 게이트이다.',
    answer: false,
    reason: 'b = −0.5이면 입력 하나만 1이어도 z = 0.5 ≥ 0이라 1을 출력하므로 OR 게이트예요.',
    misconceptionTag: 'or_as_and',
  ),
  ElemConceptOxItem(
    statement: '퍼셉트론 하나로 XOR, 곧 두 입력이 서로 다를 때만 1이 되는 규칙을 만들 수 있다.',
    answer: false,
    reason: 'XOR는 직선 하나로 두 경우를 나눌 수 없어서 퍼셉트론 하나로는 만들 수 없어요.',
    misconceptionTag: 'xor',
  ),
  ElemConceptOxItem(
    statement: '두 입력 x₁, x₂에 대한 퍼셉트론의 판단 경계는 직선이다.',
    answer: true,
    reason: 'w₁x₁ + w₂x₂ + b = 0이 경계이고, 이것은 직선의 방정식이에요.',
    misconceptionTag: 'decision_boundary',
  ),
  ElemConceptOxItem(
    statement: '판단 경계 직선의 한쪽은 출력이 1, 다른 쪽은 출력이 0인 영역이다.',
    answer: true,
    reason: '경계의 한쪽에서는 z ≥ 0, 다른 쪽에서는 z < 0이에요.',
    misconceptionTag: 'boundary_sides',
  ),
  ElemConceptOxItem(
    statement: '판단 경계 직선 위의 점은 어느 쪽에도 속하지 않으므로 출력이 정해지지 않는다.',
    answer: false,
    reason: '경계 위의 점은 z = 0이므로 출력이 1로 정해져요.',
    misconceptionTag: 'boundary_output',
  ),
  ElemConceptOxItem(
    statement: '가중치는 각 입력이 판단에 얼마나 영향을 주는지를 나타내지 않는다.',
    answer: false,
    reason: '가중치의 절댓값이 클수록 그 입력의 변화가 z를 크게 바꾸어요.',
    misconceptionTag: 'weight_meaning_error',
  ),
  ElemConceptOxItem(
    statement: '편향 b를 바꾸면 판단 경계 직선의 위치가 바뀔 수 있다.',
    answer: true,
    reason: '편향은 경계가 원점에서 얼마나 떨어져 있는지에 영향을 줘요.',
    misconceptionTag: 'bias_boundary',
  ),
  ElemConceptOxItem(
    statement: '퍼셉트론의 학습 규칙은 w ← w + η(정답 − 출력)x, b ← b + η(정답 − 출력)이다.',
    answer: true,
    reason: '틀린 만큼 가중치와 편향을 고쳐요.',
    misconceptionTag: 'learning_rule',
  ),
  ElemConceptOxItem(
    statement: '출력이 정답과 같으면 학습 규칙에 따라 가중치가 바뀐다.',
    answer: false,
    reason: '정답 − 출력 = 0이므로 가중치와 편향은 그대로예요.',
    misconceptionTag: 'correct_no_change',
  ),
  ElemConceptOxItem(
    statement: '출력이 1인데 정답이 0이면, 학습 규칙에서 정답 − 출력 = −1이므로 가중치에서 입력을 빼는 방향으로 고친다.',
    answer: true,
    reason: '잘못 1을 출력했으므로 가중합이 작아지는 쪽으로 고쳐요.',
    misconceptionTag: 'wrong_direction',
  ),
  ElemConceptOxItem(
    statement: '출력이 1인데 정답이 0이면, 가중치에 입력을 더하는 방향으로 고친다.',
    answer: false,
    reason: '정답 − 출력 = −1이므로 입력을 더하는 것이 아니라 빼요.',
    misconceptionTag: 'wrong_direction_error',
  ),
  ElemConceptOxItem(
    statement: '학습률 η는 한 번에 가중치를 얼마나 고칠지와는 관계가 없다.',
    answer: false,
    reason: 'η가 크면 한 번에 많이 고치고, 작으면 조금씩 고쳐요.',
    misconceptionTag: 'learning_rate_error',
  ),
  ElemConceptOxItem(
    statement: '입력이 0인 가중치는 그 입력에 대하여 학습 규칙으로 고쳐도 값이 바뀌지 않는다.',
    answer: true,
    reason: 'η(정답 − 출력)x에서 x = 0이면 더해지는 값이 0이에요.',
    misconceptionTag: 'zero_input',
  ),
  ElemConceptOxItem(
    statement: 'AND 게이트에서 입력 (1, 0)의 출력은 1이다.',
    answer: false,
    reason: 'AND는 두 입력이 모두 1일 때만 1이고, (1, 0)이면 z = −0.5 < 0이라 출력은 0이에요.',
    misconceptionTag: 'and_example',
  ),
  ElemConceptOxItem(
    statement: 'OR 게이트에서 입력 (1, 0)의 출력은 1이다.',
    answer: true,
    reason: 'OR는 하나라도 1이면 1이고, z = 1 − 0.5 = 0.5 ≥ 0이에요.',
    misconceptionTag: 'or_example',
  ),
  ElemConceptOxItem(
    statement: '퍼셉트론은 여러 입력을 받아 하나의 출력을 내는 단순한 판단 장치이다.',
    answer: true,
    reason: '가중합을 구하고 부호로 0 또는 1을 출력해요.',
    misconceptionTag: 'perceptron_def',
  ),
];
