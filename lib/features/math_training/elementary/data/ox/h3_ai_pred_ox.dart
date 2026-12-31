/// 고3 「인공지능 수학」 「AI예측」 소단원 개념 OX 은행.
///
/// `고3-AI예측-01` 최소제곱 추세선, `고3-AI예측-02` 조건부확률과 베이즈 분류,
/// `고3-AI예측-03` 의사결정트리와 정보 이득.
/// 원본 Word 문서: `docs/math/ox/<treeId>_<소단원명>_개념OX.docx`.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';

const Map<String, List<ElemConceptOxItem>> h3AiPredOxBanks = {
  '고3-AI예측-01': _h3AiPred01Ox,
  '고3-AI예측-02': _h3AiPred02Ox,
  '고3-AI예측-03': _h3AiPred03Ox,
};

const List<ElemConceptOxItem> _h3AiPred01Ox = [
  ElemConceptOxItem(
    statement: '잔차는 실제값에서 예측값을 뺀 y − ŷ이다.',
    answer: true,
    reason: '실제값이 예측값보다 크면 잔차는 양수예요.',
    misconceptionTag: 'residual',
  ),
  ElemConceptOxItem(
    statement: '잔차는 예측값에서 실제값을 뺀 ŷ − y이다.',
    answer: false,
    reason: '잔차는 실제값 − 예측값이에요.',
    misconceptionTag: 'residual_order',
  ),
  ElemConceptOxItem(
    statement: '잔차를 그냥 더한 값이 0이면 그 직선은 자료에 잘 맞는 직선이다.',
    answer: false,
    reason: '양수 잔차와 음수 잔차가 서로 지워져, 잘 맞지 않는 직선도 잔차의 합이 0이 될 수 있어요.',
    misconceptionTag: 'residual_sum',
  ),
  ElemConceptOxItem(
    statement: '오차제곱합은 각 잔차를 제곱해 모두 더한 ∑(y − ŷ)²이다.',
    answer: true,
    reason: '제곱하면 부호가 사라져 잔차가 서로 지워지지 않아요.',
    misconceptionTag: 'sse',
  ),
  ElemConceptOxItem(
    statement: '오차제곱합이 가장 작은 직선을 최소제곱 추세선이라고 한다.',
    answer: true,
    reason: '점들과 직선의 세로 거리의 제곱합이 가장 작은 직선이에요.',
    misconceptionTag: 'least_squares',
  ),
  ElemConceptOxItem(
    statement: '최소제곱 추세선은 모든 자료의 점을 지난다.',
    answer: false,
    reason: '오차제곱합이 가장 작을 뿐이고, 모든 점을 지난다는 보장은 없어요.',
    misconceptionTag: 'passes_all',
  ),
  ElemConceptOxItem(
    statement: '절편을 포함한 최소제곱 추세선은 평균점 (x̄, ȳ)를 지난다.',
    answer: true,
    reason: '자료의 x 평균과 y 평균으로 이루어진 점을 지나요.',
    misconceptionTag: 'mean_point',
  ),
  ElemConceptOxItem(
    statement: '최소제곱 추세선의 기울기 a = {∑(x − x̄)(y − ȳ)/∑(x − x̄)²}이다.',
    answer: true,
    reason: '분자는 x 편차와 y 편차의 곱의 합, 분모는 x 편차제곱의 합이에요.',
    misconceptionTag: 'slope_formula',
  ),
  ElemConceptOxItem(
    statement: '최소제곱 추세선의 기울기의 분모는 자료의 개수이다.',
    answer: false,
    reason: '분모는 자료의 개수가 아니라 x 편차제곱의 합이에요.',
    misconceptionTag: 'denominator_error',
  ),
  ElemConceptOxItem(
    statement: '모든 자료의 x값이 같으면 최소제곱 추세선의 기울기를 이 공식으로 구할 수 있다.',
    answer: false,
    reason: 'x가 모두 같으면 x 편차가 모두 0이라 분모가 0이 되어 기울기를 정할 수 없어요.',
    misconceptionTag: 'same_x',
  ),
  ElemConceptOxItem(
    statement: '추세선이 정해지면 새로운 x에 대한 예측값은 a × (새 x) + b이다.',
    answer: true,
    reason: '직선의 식에 새 x를 넣어 예측해요.',
    misconceptionTag: 'prediction',
  ),
  ElemConceptOxItem(
    statement: '평균점을 이용하면 예측값을 ȳ + a(x − x̄)로도 구할 수 있다.',
    answer: true,
    reason: '추세선이 평균점을 지나므로 평균점에서 기울기만큼 이동해 구해요.',
    misconceptionTag: 'prediction_mean',
  ),
  ElemConceptOxItem(
    statement: '자료의 x 범위가 1부터 5까지일 때, x = 100에서의 예측도 자료 범위 안의 예측만큼 믿을 수 있다.',
    answer: false,
    reason: '자료 범위를 크게 벗어난 곳에서는 경향이 계속된다는 보장이 없어 예측을 믿기 어려워요.',
    misconceptionTag: 'extrapolation',
  ),
  ElemConceptOxItem(
    statement: '추세선의 기울기 a > 0이면 두 자료 사이에 양의 상관이 있다고 본다.',
    answer: true,
    reason: 'x가 커질 때 y도 대체로 커지는 경향이에요.',
    misconceptionTag: 'positive_slope',
  ),
  ElemConceptOxItem(
    statement: '추세선의 기울기 a < 0이면 두 자료 사이에 양의 상관이 있다고 본다.',
    answer: false,
    reason: '기울기가 음수이면 x가 커질 때 y는 대체로 작아지는 음의 상관이에요.',
    misconceptionTag: 'negative_slope',
  ),
  ElemConceptOxItem(
    statement: '추세선의 기울기가 양수이면 모든 자료가 그 경향을 따른다.',
    answer: false,
    reason: '추세는 대체로의 이야기이고, 경향에서 벗어난 자료가 있을 수 있어요.',
    misconceptionTag: 'trend_all',
  ),
  ElemConceptOxItem(
    statement: '잔차가 양수이면 실제값이 예측값보다 작다.',
    answer: false,
    reason: 'y − ŷ > 0이면 y > ŷ이므로 실제값이 예측값보다 커요.',
    misconceptionTag: 'positive_residual_error',
  ),
  ElemConceptOxItem(
    statement: '잔차를 제곱하는 이유는 큰 잔차에 더 큰 비중을 주기 위해서이기도 하다.',
    answer: true,
    reason: '제곱하면 잔차가 2배일 때 4배가 되어, 크게 벗어난 점이 오차제곱합에 더 크게 반영돼요.',
    misconceptionTag: 'square_reason',
  ),
  ElemConceptOxItem(
    statement: '자료의 x값의 평균이 2, y값의 평균이 5이면 평균점은 (2, 5)이다.',
    answer: true,
    reason: '평균점은 각 변수의 평균을 좌표로 한 점이에요.',
    misconceptionTag: 'mean_point_example',
  ),
  ElemConceptOxItem(
    statement: '오차제곱합은 음수가 될 수 있다.',
    answer: false,
    reason: '제곱한 값을 더한 것이므로 0 이상이에요.',
    misconceptionTag: 'sse_negative',
  ),
  ElemConceptOxItem(
    statement: '최소제곱 추세선은 예측에 쓸 수 있지만, 두 자료 사이에 원인과 결과가 있다는 것을 뜻하지는 않는다.',
    answer: true,
    reason: '함께 변하는 경향을 보여 줄 뿐, 한쪽이 다른 쪽의 원인이라는 뜻은 아니에요.',
    misconceptionTag: 'correlation_causation',
  ),
  ElemConceptOxItem(
    statement: '추세선의 기울기가 0이면 x가 변할 때 예측값도 같은 비율로 변한다.',
    answer: false,
    reason: '기울기가 0이면 가로 직선이므로 예측값은 일정해요.',
    misconceptionTag: 'zero_slope_error',
  ),
  ElemConceptOxItem(
    statement: '잔차에 음수가 섞여 있으면, 잔차의 절댓값을 모두 더한 값은 잔차를 그냥 더한 값과 같다.',
    answer: false,
    reason: '음수 잔차는 절댓값을 씌울 때 부호가 바뀌므로 두 값은 달라요.',
    misconceptionTag: 'absolute_residual',
  ),
  ElemConceptOxItem(
    statement: '최소제곱 추세선을 구할 때 잔차를 제곱하면 양수 잔차와 음수 잔차가 서로 지워지지 않는다.',
    answer: true,
    reason: '제곱한 값은 0 이상이므로 서로 상쇄되지 않아요.',
    misconceptionTag: 'no_cancellation',
  ),
];

const List<ElemConceptOxItem> _h3AiPred02Ox = [
  ElemConceptOxItem(
    statement: '조건부확률 P(A | B)는 사건 B가 일어났을 때 사건 A가 일어날 확률이다.',
    answer: true,
    reason: '| 뒤의 B가 조건을 좁힌 범위예요.',
    misconceptionTag: 'conditional',
  ),
  ElemConceptOxItem(
    statement: 'P(A | B) = {P(A ∩ B)/P(B)}이다. (P(B) > 0)',
    answer: true,
    reason: 'B인 것들 가운데 A인 것의 비율이에요.',
    misconceptionTag: 'conditional_formula',
  ),
  ElemConceptOxItem(
    statement: 'P(스팸 | 「무료」)와 P(「무료」 | 스팸)은 같은 두 사건을 다루므로 같은 확률이다.',
    answer: false,
    reason: '두 확률은 분모가 달라요. 앞은 「무료」가 든 메일 중 스팸의 비율, 뒤는 스팸 중 「무료」가 든 비율이에요.',
    misconceptionTag: 'condition_swap',
  ),
  ElemConceptOxItem(
    statement: '베이즈 정리에 따르면 P(스팸 | W) = {P(W | 스팸)P(스팸)/P(W)}이다.',
    answer: true,
    reason: '단어 W가 나왔을 때 스팸일 확률을, 스팸일 때 그 단어가 나올 확률로 구해요.',
    misconceptionTag: 'bayes',
  ),
  ElemConceptOxItem(
    statement: '사전확률 P(스팸)이 아주 작으면, 어떤 단어가 스팸에 자주 나와도 P(스팸 | 단어)는 생각보다 작을 수 있다.',
    answer: true,
    reason: '원래 스팸이 드물면 단어 하나만으로는 스팸일 확률이 크게 오르지 않을 수 있어요.',
    misconceptionTag: 'prior',
  ),
  ElemConceptOxItem(
    statement: '스팸 점수는 P(스팸) × P(단어₁ | 스팸) × P(단어₂ | 스팸) × …로 계산할 수 있다.',
    answer: true,
    reason: '단어들이 서로 영향을 주지 않는다고 보고 확률을 곱해요.',
    misconceptionTag: 'spam_score',
  ),
  ElemConceptOxItem(
    statement: '스팸 점수와 정상 메일 점수를 비교할 때, 분모 P(단어들)이 두 점수에서 같으므로 분자끼리만 비교해도 분류할 수 있다.',
    answer: true,
    reason: '같은 분모로 나누므로 분자가 큰 쪽이 확률도 커요.',
    misconceptionTag: 'same_denominator',
  ),
  ElemConceptOxItem(
    statement: '스팸 점수와 정상 메일 점수를 비교하려면 두 점수에 공통으로 들어 있는 분모 P(단어들)을 따로 구해야 한다.',
    answer: false,
    reason: '분모가 같아서 지워지므로 분자끼리만 비교해도 돼요.',
    misconceptionTag: 'denominator_needed',
  ),
  ElemConceptOxItem(
    statement: '두 단어를 함께 보았을 때 스팸 점수가 0.1, 정상 메일 점수가 0.012이면, 스팸일 확률은 {25/28}이다.',
    answer: true,
    reason: '{0.1/0.1 + 0.012} = {0.1/0.112} = {25/28}이에요.',
    misconceptionTag: 'two_words',
  ),
  ElemConceptOxItem(
    statement: '두 단어를 함께 보았을 때 스팸 점수가 0.1, 정상 메일 점수가 0.012이면, 스팸일 확률은 0.1이다.',
    answer: false,
    reason: '0.1은 스팸 점수이고, 확률은 두 점수의 합으로 나눈 {25/28}이에요.',
    misconceptionTag: 'score_not_probability',
  ),
  ElemConceptOxItem(
    statement: '새 단어까지 반영해 스팸 점수가 0.01, 정상 메일 점수가 0.0096이 되면, 스팸일 확률은 약 51.0%이다.',
    answer: true,
    reason: '{0.01/0.01 + 0.0096} = {25/49} ≈ 0.510이에요.',
    misconceptionTag: 'new_word',
  ),
  ElemConceptOxItem(
    statement: '훈련 자료에서 한 번도 보지 못한 단어는 훈련 자료에 없으므로 새 메일에도 나올 수 없다.',
    answer: false,
    reason: '훈련 자료에 없던 단어도 새 메일에 나올 수 있어요.',
    misconceptionTag: 'unseen_word',
  ),
  ElemConceptOxItem(
    statement: '단어의 관측 횟수를 세는 모형에서 보지 못한 단어의 확률이 0이 되는 것을 막기 위해, 각 단어에 작은 횟수를 더하는 방법을 쓸 수 있다.',
    answer: true,
    reason: '작은 횟수를 더하면 보지 못한 단어도 확률이 0이 되지 않아요.',
    misconceptionTag: 'smoothing',
  ),
  ElemConceptOxItem(
    statement: '어떤 단어의 확률이 0이면, 그 단어가 들어간 곱셈 결과도 0이 되어 다른 단어의 정보가 사라진다.',
    answer: true,
    reason: '0을 곱하면 전체가 0이 되므로 작은 횟수를 더해 이를 막아요.',
    misconceptionTag: 'zero_product',
  ),
  ElemConceptOxItem(
    statement: 'P(양성 | 환자) = 0.9를 「양성 판정을 받으면 90%가 환자」라고 읽어도 된다.',
    answer: false,
    reason: '조건과 결과가 바뀌었어요. 양성 판정 가운데 환자의 비율은 환자가 아닌 사람의 수에도 달려 있어요.',
    misconceptionTag: 'positive_reading',
  ),
  ElemConceptOxItem(
    statement: '환자 100명 중 90명이 양성이고, 환자가 아닌 9900명 중 495명이 양성이면, 양성인 사람 중 환자의 비율은 {90/585}이다.',
    answer: true,
    reason: '양성은 90 + 495 = 585명이고, 그중 환자는 90명이에요.',
    misconceptionTag: 'count_example',
  ),
  ElemConceptOxItem(
    statement: '환자 100명 중 90명이 양성이고, 환자가 아닌 9900명 중 495명이 양성이면, 양성인 사람 중 환자의 비율은 90%이다.',
    answer: false,
    reason: '90%는 환자 중 양성의 비율이에요. 양성 중 환자의 비율은 {90/585}로 훨씬 작아요.',
    misconceptionTag: 'count_example_error',
  ),
  ElemConceptOxItem(
    statement: '확률을 사람 수로 바꾸어 세면 비율을 잃게 되므로 조건부확률을 구할 수 없다.',
    answer: false,
    reason: '전체 인원을 정해 놓고 조건에 맞는 사람 수를 세면 비율로 쉽게 구할 수 있어요.',
    misconceptionTag: 'count_method_error',
  ),
  ElemConceptOxItem(
    statement: '관찰한 횟수로 확률을 예상할 때는 그 일이 일어난 횟수를 전체 관찰 횟수에 곱한다.',
    answer: false,
    reason: '일어난 횟수를 전체 관찰 횟수로 나눈 상대도수를 써요.',
    misconceptionTag: 'relative_frequency_error',
  ),
  ElemConceptOxItem(
    statement: '조건부확률에서는 | 앞에 오는 사건이 분모가 되어 확률을 구하는 범위이다.',
    answer: false,
    reason: '| 뒤의 조건이 분모가 되는 범위를 정해요.',
    misconceptionTag: 'condition_scope_error',
  ),
  ElemConceptOxItem(
    statement: '스팸일 확률이 50%보다 작으면, 곧 정상 메일일 확률보다 작으면 그 메일을 스팸으로 분류하는 방법을 쓴다.',
    answer: false,
    reason: '스팸일 확률이 50%보다 크면 스팸으로 분류해요.',
    misconceptionTag: 'classification_error',
  ),
  ElemConceptOxItem(
    statement: '메일에 단어가 많이 들어갈수록 곱하는 확률이 늘어나 스팸 점수는 커진다.',
    answer: false,
    reason: '1보다 작은 확률을 곱하므로, 단어가 늘면 점수는 오히려 작아질 수 있어요. 비교는 두 점수의 비로 해요.',
    misconceptionTag: 'more_words',
  ),
  ElemConceptOxItem(
    statement: 'P(A | B)와 P(B | A)가 같아지는 경우는 P(A) = P(B)일 때이다. (두 확률이 0이 아닐 때)',
    answer: true,
    reason: '두 조건부확률의 분자는 같고 분모가 P(B), P(A)이므로, 분모가 같으면 두 값도 같아요.',
    misconceptionTag: 'equal_conditionals',
  ),
  ElemConceptOxItem(
    statement: '베이즈 분류는 관찰한 단어의 정보를 반영하지 않고, 처음의 사전확률만으로 메일을 분류하는 방법이다.',
    answer: false,
    reason: '처음의 사전확률에 관찰한 단어의 정보를 반영해 확률을 새로 구해요.',
    misconceptionTag: 'bayes_idea_error',
  ),
];

const List<ElemConceptOxItem> _h3AiPred03Ox = [
  ElemConceptOxItem(
    statement: '의사결정트리는 질문을 따라 자료를 나누어 가며 분류나 예측을 하는 방법이다.',
    answer: true,
    reason: '뿌리 마디에서 질문을 시작해 잎 마디에서 결정을 내려요.',
    misconceptionTag: 'tree_def',
  ),
  ElemConceptOxItem(
    statement: '의사결정트리에서 더 이상 나누지 않고 결정을 내리는 마디를 뿌리 마디라고 한다.',
    answer: false,
    reason: '결정을 내리는 마디는 잎 마디이고, 뿌리 마디는 전체 자료에서 시작하는 마디예요.',
    misconceptionTag: 'leaf_root_error',
  ),
  ElemConceptOxItem(
    statement: '같은 자료라도 어떤 질문을 먼저 하느냐에 따라 나무의 모양과 깊이가 달라질 수 있다.',
    answer: true,
    reason: '먼저 하는 질문에 따라 나뉘는 방식이 달라져요.',
    misconceptionTag: 'question_order',
  ),
  ElemConceptOxItem(
    statement: '지니 불순도는 1 − (p₁² + p₂² + …)이다.',
    answer: true,
    reason: '한 마디 안에 여러 범주가 섞인 정도를 나타내요.',
    misconceptionTag: 'gini',
  ),
  ElemConceptOxItem(
    statement: '한 마디의 자료가 모두 같은 범주이면 지니 불순도는 1이다.',
    answer: false,
    reason: '한 범주의 비율이 1이면 1 − 1² = 0이므로 지니 불순도는 0이에요.',
    misconceptionTag: 'pure_gini',
  ),
  ElemConceptOxItem(
    statement: '한 마디의 자료가 모두 같은 범주이면 지니 불순도는 0이다.',
    answer: true,
    reason: '섞인 것이 없으므로 불순도는 0이에요.',
    misconceptionTag: 'pure_zero',
  ),
  ElemConceptOxItem(
    statement: '두 범주가 있을 때 지니 불순도의 최댓값은 1이다.',
    answer: false,
    reason: '두 범주가 반반일 때 1 − ({1/4} + {1/4}) = {1/2}로 가장 커요.',
    misconceptionTag: 'gini_max',
  ),
  ElemConceptOxItem(
    statement: '두 범주가 반반씩 섞여 있으면 지니 불순도는 {1/2}이다.',
    answer: true,
    reason: '1 − ({1/4} + {1/4}) = {1/2}이에요.',
    misconceptionTag: 'gini_half',
  ),
  ElemConceptOxItem(
    statement: '나눈 뒤의 불순도는 각 마디의 불순도에 그 마디의 자료 수 비율을 곱해 더한 가중 평균이다.',
    answer: true,
    reason: '가중 불순도 = ∑ {마디 자료 수/전체 자료 수} × 마디 불순도예요.',
    misconceptionTag: 'weighted_impurity',
  ),
  ElemConceptOxItem(
    statement: '나눈 뒤의 불순도는 마디의 자료 수가 달라도 각 마디의 불순도를 그냥 평균하면 된다.',
    answer: false,
    reason: '자료 수가 다르면 자료 수 비율을 곱한 가중 평균을 써야 해요.',
    misconceptionTag: 'plain_average',
  ),
  ElemConceptOxItem(
    statement: '정보 이득은 나누기 전 불순도에서 나눈 뒤의 가중 불순도를 뺀 값이다.',
    answer: true,
    reason: '나누어서 불순도가 얼마나 줄었는지를 나타내요.',
    misconceptionTag: 'information_gain',
  ),
  ElemConceptOxItem(
    statement: '정보 이득이 작은 질문일수록 자료를 더 잘 나누는 질문이다.',
    answer: false,
    reason: '정보 이득은 불순도가 줄어든 정도이므로, 이득이 큰 질문이 자료를 더 잘 나누어요.',
    misconceptionTag: 'gain_choice_error',
  ),
  ElemConceptOxItem(
    statement: '정보 이득은 0보다 작아질 수 있다.',
    answer: false,
    reason: '나누어도 불순도가 커지지는 않으므로 정보 이득은 0 이상이에요.',
    misconceptionTag: 'gain_negative',
  ),
  ElemConceptOxItem(
    statement: '자료를 나누었는데 각 마디의 범주 비율이 나누기 전과 같으면 정보 이득은 0이다.',
    answer: true,
    reason: '불순도가 줄지 않았으므로 이득이 없어요.',
    misconceptionTag: 'gain_zero',
  ),
  ElemConceptOxItem(
    statement: '엔트로피는 ∑ pᵢ log₂ {1/pᵢ}로 나타내며, 자료가 섞인 정도를 재는 또 다른 방법이다.',
    answer: true,
    reason: '지니 불순도처럼 섞인 정도가 클수록 값이 커져요.',
    misconceptionTag: 'entropy',
  ),
  ElemConceptOxItem(
    statement: '한 마디의 자료가 모두 같은 범주이면 엔트로피는 가장 크다.',
    answer: false,
    reason: '섞인 것이 없으면 엔트로피는 0으로 가장 작아요.',
    misconceptionTag: 'entropy_pure',
  ),
  ElemConceptOxItem(
    statement: '의사결정트리를 깊게 만들수록 학습 자료에 대한 정확도는 오르지만, 새 자료에 대한 정확도는 오히려 떨어질 수 있다.',
    answer: true,
    reason: '학습 자료에만 지나치게 맞추는 과적합이 생길 수 있어요.',
    misconceptionTag: 'overfitting',
  ),
  ElemConceptOxItem(
    statement: '의사결정트리는 깊을수록 새 자료에 대해서도 정확해진다.',
    answer: false,
    reason: '너무 깊으면 학습 자료의 우연한 특징까지 외워 새 자료에서는 정확도가 떨어질 수 있어요.',
    misconceptionTag: 'deeper_better',
  ),
  ElemConceptOxItem(
    statement: '학습 자료에는 잘 맞지만 새 자료에는 잘 맞지 않는 상태를 과적합이라고 한다.',
    answer: true,
    reason: '학습 자료를 지나치게 외운 상태예요.',
    misconceptionTag: 'overfitting_def',
  ),
  ElemConceptOxItem(
    statement: '과적합을 줄이려면 나무의 깊이를 제한하지 않고 가능한 한 깊게 만든다.',
    answer: false,
    reason: '깊이를 제한하면 학습 자료의 우연한 특징까지 나누지 않아 과적합을 줄일 수 있어요.',
    misconceptionTag: 'limit_depth_error',
  ),
  ElemConceptOxItem(
    statement: '두 범주의 비율이 {3/4}, {1/4}이면 지니 불순도는 {3/8}이다.',
    answer: true,
    reason: '1 − ({9/16} + {1/16}) = 1 − {10/16} = {6/16} = {3/8}이에요.',
    misconceptionTag: 'gini_example',
  ),
  ElemConceptOxItem(
    statement: '두 범주의 비율이 {3/4}, {1/4}이면 지니 불순도는 {1/2}이다.',
    answer: false,
    reason: '{1/2}은 반반일 때의 값이고, {3/4}와 {1/4}이면 {3/8}이에요.',
    misconceptionTag: 'gini_example_error',
  ),
  ElemConceptOxItem(
    statement: '의사결정트리의 뿌리 마디에는 자료가 하나도 들어 있지 않다.',
    answer: false,
    reason: '뿌리 마디에는 전체 자료가 들어 있고, 여기서 첫 질문으로 나누기 시작해요.',
    misconceptionTag: 'root_error',
  ),
  ElemConceptOxItem(
    statement: '정보 이득을 계산할 때 나누기 전의 불순도는 질문마다 달라진다.',
    answer: false,
    reason: '나누기 전의 불순도는 같은 마디에서 출발하므로 질문과 관계없이 같고, 나눈 뒤의 가중 불순도가 질문에 따라 달라져요.',
    misconceptionTag: 'before_impurity',
  ),
];
