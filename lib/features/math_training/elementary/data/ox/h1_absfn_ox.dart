/// 고1 「절댓값 함수」 추가학습 소단원 개념 OX 은행.
///
/// `고1-절댓값-01` 절댓값의 뜻과 꺾이는 점, `고1-절댓값-02` 전체 절댓값 y = |f(x)|,
/// `고1-절댓값-03` 부분 절댓값 y = f(|x|) · |y| = f(x).
/// 원본 Word 문서: `docs/math/ox/<treeId>_<소단원명>_개념OX.docx`.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';

const Map<String, List<ElemConceptOxItem>> h1AbsFnOxBanks = {
  '고1-절댓값-01': _h1AbsFn01Ox,
  '고1-절댓값-02': _h1AbsFn02Ox,
  '고1-절댓값-03': _h1AbsFn03Ox,
};

const List<ElemConceptOxItem> _h1AbsFn01Ox = [
  ElemConceptOxItem(
    statement: '실수 x의 절댓값 |x|는 수직선에서 x를 나타내는 점과 원점 사이의 거리이다.',
    answer: true,
    reason: '절댓값은 원점으로부터의 거리예요.',
    misconceptionTag: 'abs_distance',
  ),
  ElemConceptOxItem(
    statement: '실수 x의 절댓값 |x|는 음수가 될 수 있다.',
    answer: false,
    reason: '거리는 음수가 아니므로 절댓값은 0 이상이에요.',
    misconceptionTag: 'abs_negative',
  ),
  ElemConceptOxItem(
    statement: '|x|는 x ≥ 0이면 x이고, x < 0이면 −x이다.',
    answer: true,
    reason: '음수이면 부호를 바꾸어 양수로 만들어요.',
    misconceptionTag: 'abs_piecewise',
  ),
  ElemConceptOxItem(
    statement: '|x|는 x < 0이면 x이다.',
    answer: false,
    reason: 'x < 0이면 |x| = −x예요.',
    misconceptionTag: 'abs_piecewise_error',
  ),
  ElemConceptOxItem(
    statement: '|x − a|는 수직선에서 x와 a 사이의 거리이다.',
    answer: true,
    reason: '두 수를 나타내는 점 사이의 거리예요.',
    misconceptionTag: 'abs_diff_distance',
  ),
  ElemConceptOxItem(
    statement: '|x − a|는 수직선에서 x와 −a 사이의 거리이다.',
    answer: false,
    reason: 'x와 a 사이의 거리예요.',
    misconceptionTag: 'abs_diff_error',
  ),
  ElemConceptOxItem(
    statement: 'y = |x − 3|은 x < 3일 때 y = −x + 3이다.',
    answer: true,
    reason: 'x − 3 < 0이면 절댓값을 벗기며 부호가 바뀌어요.',
    misconceptionTag: 'remove_abs',
  ),
  ElemConceptOxItem(
    statement: 'y = |x − 3|은 x < 3일 때 y = x − 3이다.',
    answer: false,
    reason: 'x < 3이면 |x − 3| = −(x − 3) = −x + 3이에요.',
    misconceptionTag: 'remove_abs_error',
  ),
  ElemConceptOxItem(
    statement: 'y = |x|의 그래프는 원점에서 꺾이는 V자 모양이다.',
    answer: true,
    reason: '원점에서 좌우의 기울기가 달라져요.',
    misconceptionTag: 'v_shape',
  ),
  ElemConceptOxItem(
    statement: 'y = |x|의 그래프는 직선이다.',
    answer: false,
    reason: '원점에서 꺾이는 V자 모양이에요.',
    misconceptionTag: 'v_not_line',
  ),
  ElemConceptOxItem(
    statement: 'y = |x + 1| − 3의 그래프가 꺾이는 점은 (−1, −3)이다.',
    answer: true,
    reason: 'x + 1 = 0인 x = −1에서 꺾이고, 그때 y = −3이에요.',
    misconceptionTag: 'corner_point',
  ),
  ElemConceptOxItem(
    statement: 'y = |x + 1| − 3의 그래프가 꺾이는 점은 (1, −3)이다.',
    answer: false,
    reason: '꺾이는 점의 x좌표는 −1이에요.',
    misconceptionTag: 'corner_point_error',
  ),
  ElemConceptOxItem(
    statement: '|x − 3| + |x + 2|의 최솟값은 5이다.',
    answer: true,
    reason: '두 점 3과 −2 사이의 거리가 5이고, 그 사이에서 최솟값을 가져요.',
    misconceptionTag: 'sum_abs_min',
  ),
  ElemConceptOxItem(
    statement: '|x − 3| + |x + 2|의 최솟값은 1이다.',
    answer: false,
    reason: '3 − (−2) = 5이므로 최솟값은 5예요.',
    misconceptionTag: 'sum_abs_min_error',
  ),
  ElemConceptOxItem(
    statement: '|x − a| + |x − b|의 최솟값은 |a − b|이다.',
    answer: true,
    reason: '두 기준점 사이의 구간에서 거리의 합이 일정하고 최소예요.',
    misconceptionTag: 'sum_abs_formula',
  ),
  ElemConceptOxItem(
    statement: '|x − a| + |x − b|의 최솟값은 |a + b|이다.',
    answer: false,
    reason: '최솟값은 두 점 사이의 거리 |a − b|예요.',
    misconceptionTag: 'sum_abs_formula_error',
  ),
  ElemConceptOxItem(
    statement: '절댓값을 포함한 식은 절댓값 안이 0이 되는 값을 기준으로 구간을 나누어 벗긴다.',
    answer: true,
    reason: '구간마다 식이 달라져요.',
    misconceptionTag: 'split_intervals',
  ),
  ElemConceptOxItem(
    statement: '절댓값을 포함한 식은 구간을 나누지 않고 절댓값 기호만 지우면 된다.',
    answer: false,
    reason: '안쪽 식의 부호에 따라 벗긴 식이 달라져요.',
    misconceptionTag: 'drop_abs',
  ),
  ElemConceptOxItem(
    statement: '|x| = 3의 해는 x = 3 또는 x = −3이다.',
    answer: true,
    reason: '원점에서 거리가 3인 점은 두 개예요.',
    misconceptionTag: 'abs_equation',
  ),
  ElemConceptOxItem(
    statement: '|x| = 3의 해는 x = 3뿐이다.',
    answer: false,
    reason: 'x = −3도 해예요.',
    misconceptionTag: 'abs_equation_one',
  ),
  ElemConceptOxItem(
    statement: '|x| = −2는 해가 없다.',
    answer: true,
    reason: '절댓값은 음수가 될 수 없어요.',
    misconceptionTag: 'abs_negative_eq',
  ),
  ElemConceptOxItem(
    statement: '|x| = −2의 해는 x = −2이다.',
    answer: false,
    reason: '절댓값은 −2가 될 수 없어 해가 없어요.',
    misconceptionTag: 'abs_negative_eq_error',
  ),
  ElemConceptOxItem(
    statement: 'y = |x − 1|의 그래프는 x = 1에서 꺾인다.',
    answer: true,
    reason: '절댓값 안이 0이 되는 곳에서 꺾여요.',
    misconceptionTag: 'corner_x1',
  ),
  ElemConceptOxItem(
    statement: 'y = |x − 1|의 그래프는 x = −1에서 꺾인다.',
    answer: false,
    reason: 'x − 1 = 0인 x = 1에서 꺾여요.',
    misconceptionTag: 'corner_x1_error',
  ),
];

const List<ElemConceptOxItem> _h1AbsFn02Ox = [
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 그래프는 y = f(x)의 그래프 중 x축 아래쪽 부분을 x축에 대하여 접어 올린 것이다.',
    answer: true,
    reason: '음수인 함숫값의 부호가 바뀌어 위로 올라가요.',
    misconceptionTag: 'fold_up',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 그래프는 y = f(x)의 그래프 중 x축 위쪽 부분을 x축 아래로 접은 것이다.',
    answer: false,
    reason: '아래쪽 부분을 위로 접어 올려요.',
    misconceptionTag: 'fold_down_error',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 그래프는 x축 아래쪽으로 내려가지 않는다.',
    answer: true,
    reason: '절댓값은 0 이상이에요.',
    misconceptionTag: 'above_axis',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 그래프는 x축 아래쪽에도 그려진다.',
    answer: false,
    reason: '함숫값이 0 이상이라 x축 아래로 내려가지 않아요.',
    misconceptionTag: 'below_axis_error',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|와 y = f(x)의 x절편은 같다.',
    answer: true,
    reason: 'f(x) = 0이면 |f(x)| = 0이에요.',
    misconceptionTag: 'same_x_intercept',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 x절편은 y = f(x)의 x절편과 다르다.',
    answer: false,
    reason: 'x절편은 같아요.',
    misconceptionTag: 'x_intercept_diff',
  ),
  ElemConceptOxItem(
    statement: '|f(x)| = k에서 k < 0이면 해가 없다.',
    answer: true,
    reason: '절댓값은 음수가 될 수 없어요.',
    misconceptionTag: 'k_negative_none',
  ),
  ElemConceptOxItem(
    statement: '|f(x)| = k에서 k < 0이면 해가 두 개이다.',
    answer: false,
    reason: 'k < 0이면 해가 없어요.',
    misconceptionTag: 'k_negative_two',
  ),
  ElemConceptOxItem(
    statement: '|f(x)| = 0이면 f(x) = 1이다.',
    answer: false,
    reason: '절댓값이 0인 수는 0뿐이므로 f(x) = 0이에요.',
    misconceptionTag: 'abs_zero',
  ),
  ElemConceptOxItem(
    statement: '|f(x)| = k에서 k > 0이면 f(x) = k 또는 f(x) = −k이다.',
    answer: true,
    reason: '절댓값을 벗기면 두 방정식이 돼요.',
    misconceptionTag: 'two_equations',
  ),
  ElemConceptOxItem(
    statement: '|f(x)| = k에서 k > 0이면 f(x) = k뿐이다.',
    answer: false,
    reason: 'f(x) = −k도 해가 될 수 있어요.',
    misconceptionTag: 'one_equation',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 그래프와 직선 y = k의 교점의 개수는 |f(x)| = k의 실근의 개수이다.',
    answer: true,
    reason: '교점의 x좌표가 방정식의 실근이에요.',
    misconceptionTag: 'intersection_roots',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 최솟값은 y = f(x)의 최솟값에 절댓값을 씌운 값과 같다.',
    answer: false,
    reason: 'f의 최솟값이 음수이면 접어 올린 그래프의 최솟값은 0일 수 있어요.',
    misconceptionTag: 'min_abs_error',
  ),
  ElemConceptOxItem(
    statement: 'y = f(x)의 최솟값이 음수이고 x절편이 있으면 y = |f(x)|의 최솟값은 0이다.',
    answer: true,
    reason: 'x축 아래로 내려간 부분이 접혀 올라와 x축에 닿아요.',
    misconceptionTag: 'min_zero',
  ),
  ElemConceptOxItem(
    statement: 'y = |x² − 1|의 그래프는 y = x² − 1의 그래프 중 x축 아래 부분을 접어 올린 것이다.',
    answer: true,
    reason: '전체 절댓값의 그래프를 그리는 방법이에요.',
    misconceptionTag: 'quadratic_fold',
  ),
  ElemConceptOxItem(
    statement: 'y = |x² − 1|의 최솟값은 1이다.',
    answer: false,
    reason: 'x = ±1에서 0이 되므로 최솟값은 0이에요.',
    misconceptionTag: 'quadratic_min_error',
  ),
  ElemConceptOxItem(
    statement: 'y = |x² − 1|의 최솟값은 0이다.',
    answer: true,
    reason: 'x = 1 또는 x = −1에서 함숫값이 0이에요.',
    misconceptionTag: 'quadratic_min',
  ),
  ElemConceptOxItem(
    statement: '구간에서 y = |f(x)|의 최댓값은 접어 올린 뒤의 그래프 중 가장 큰 함숫값이다.',
    answer: true,
    reason: '접힌 부분의 높이도 비교해요.',
    misconceptionTag: 'max_after_fold',
  ),
  ElemConceptOxItem(
    statement: '구간에서 y = |f(x)|의 최댓값은 접기 전 y = f(x)의 최댓값과 같다.',
    answer: false,
    reason: '아래로 내려간 부분이 위로 접히면 최댓값이 달라질 수 있어요.',
    misconceptionTag: 'max_before_fold',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 그래프는 x축 위쪽에서는 y = f(x)의 그래프와 같다.',
    answer: true,
    reason: 'f(x) ≥ 0이면 |f(x)| = f(x)예요.',
    misconceptionTag: 'same_above',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 그래프는 x축 위쪽에서도 y = f(x)의 그래프와 다르다.',
    answer: false,
    reason: '위쪽에서는 그대로예요.',
    misconceptionTag: 'different_above',
  ),
  ElemConceptOxItem(
    statement: '|f(x)| ≥ 0은 f(x)가 실숫값을 가지면 성립한다.',
    answer: true,
    reason: '절댓값은 0 이상이에요.',
    misconceptionTag: 'abs_nonneg',
  ),
  ElemConceptOxItem(
    statement: '|f(x)| < 0을 만족하는 실수 x가 있다.',
    answer: false,
    reason: '절댓값은 0보다 작을 수 없어요.',
    misconceptionTag: 'abs_less_zero',
  ),
  ElemConceptOxItem(
    statement: 'y = |f(x)|의 그래프를 그릴 때 접는 기준은 y축이다.',
    answer: false,
    reason: 'x축 아래쪽 부분을 x축에 대하여 접어 올려요.',
    misconceptionTag: 'fold_axis',
  ),
];

const List<ElemConceptOxItem> _h1AbsFn03Ox = [
  ElemConceptOxItem(
    statement: 'y = f(|x|)의 그래프는 y축에 대하여 대칭이다.',
    answer: true,
    reason: 'f(|−x|) = f(|x|)이므로 y축 대칭이에요.',
    misconceptionTag: 'even_abs_x',
  ),
  ElemConceptOxItem(
    statement: 'y = f(|x|)의 그래프는 y축이 아니라 x축에 대하여 대칭이다.',
    answer: false,
    reason: 'y축에 대하여 대칭이에요.',
    misconceptionTag: 'even_abs_x_error',
  ),
  ElemConceptOxItem(
    statement: 'y = f(|x|)의 그래프는 x ≥ 0인 부분의 y = f(x) 그래프를 y축에 대하여 대칭으로 그린 것이다.',
    answer: true,
    reason: '오른쪽 그래프를 왼쪽에 비춰요.',
    misconceptionTag: 'right_mirror',
  ),
  ElemConceptOxItem(
    statement: 'y = f(|x|)의 그래프는 x ≤ 0인 부분의 y = f(x) 그래프만 남긴 것이다.',
    answer: false,
    reason: 'x ≥ 0인 부분을 기준으로 y축 대칭을 해요.',
    misconceptionTag: 'left_only',
  ),
  ElemConceptOxItem(
    statement: '|y| = f(x)의 그래프는 x축에 대하여 대칭이다.',
    answer: true,
    reason: 'y 대신 −y를 넣어도 식이 같아요.',
    misconceptionTag: 'abs_y_symmetry',
  ),
  ElemConceptOxItem(
    statement: '|y| = f(x)의 그래프는 x축이 아니라 y축에 대하여 대칭이다.',
    answer: false,
    reason: 'x축에 대하여 대칭이에요.',
    misconceptionTag: 'abs_y_symmetry_error',
  ),
  ElemConceptOxItem(
    statement: '|y| = f(x)에서 f(x) < 0인 부분에는 그래프가 없다.',
    answer: true,
    reason: '절댓값은 음수가 될 수 없어요.',
    misconceptionTag: 'abs_y_negative',
  ),
  ElemConceptOxItem(
    statement: '|y| = f(x)에서 f(x) < 0인 부분에도 그래프가 있다.',
    answer: false,
    reason: '|y|는 음수가 될 수 없어요.',
    misconceptionTag: 'abs_y_negative_error',
  ),
  ElemConceptOxItem(
    statement: '|y| = f(x)는 f(x) ≥ 0일 때 y = f(x)와 y = −f(x)를 함께 그린 것이다.',
    answer: true,
    reason: '위아래 대칭인 두 부분이에요.',
    misconceptionTag: 'abs_y_two',
  ),
  ElemConceptOxItem(
    statement: '|y| = f(x)는 한 x에 y가 두 개 대응해도 함수이다.',
    answer: false,
    reason: '한 x에 y가 두 개 대응할 수 있어 함수가 아니에요.',
    misconceptionTag: 'abs_y_not_function',
  ),
  ElemConceptOxItem(
    statement: '|y| = |f(x)|의 그래프는 x축에 대하여 대칭이다.',
    answer: true,
    reason: 'y의 부호를 바꾸어도 같아요.',
    misconceptionTag: 'abs_abs_symmetry',
  ),
  ElemConceptOxItem(
    statement: '|y| = |f(x)|의 그래프는 y = |f(x)|와 y = −|f(x)|를 함께 그린 것이다.',
    answer: true,
    reason: '위쪽 절댓값 그래프와 그것을 x축 대칭한 그래프예요.',
    misconceptionTag: 'abs_abs_two',
  ),
  ElemConceptOxItem(
    statement: '|x| + |y| = k (k > 0)의 그래프는 마름모이다.',
    answer: true,
    reason: '좌표축과 만나는 네 점을 이은 마름모예요.',
    misconceptionTag: 'diamond',
  ),
  ElemConceptOxItem(
    statement: '|x| + |y| = k (k > 0)의 그래프는 원이다.',
    answer: false,
    reason: '원이 아니라 마름모예요.',
    misconceptionTag: 'diamond_circle',
  ),
  ElemConceptOxItem(
    statement: '|x| + |y| = 3의 그래프가 좌표축과 만나는 점은 (3, 0), (−3, 0), (0, 3), (0, −3)이다.',
    answer: true,
    reason: '한 좌표가 0이면 다른 좌표의 절댓값이 3이에요.',
    misconceptionTag: 'diamond_intercepts',
  ),
  ElemConceptOxItem(
    statement: '|x| + |y| = 3의 그래프가 좌표축과 만나는 점은 (3, 3)이다.',
    answer: false,
    reason: '(3, 3)은 |x| + |y| = 6이라 그래프 위에 있지 않아요.',
    misconceptionTag: 'diamond_intercepts_error',
  ),
  ElemConceptOxItem(
    statement: 'y = f(|x|)에서 x ≥ 0이면 y = f(x)이다.',
    answer: true,
    reason: 'x ≥ 0이면 |x| = x예요.',
    misconceptionTag: 'abs_x_positive',
  ),
  ElemConceptOxItem(
    statement: 'y = f(|x|)에서 x < 0이어도 |x| = x이므로 y = f(x)이다.',
    answer: false,
    reason: 'x < 0이면 |x| = −x이므로 y = f(−x)예요.',
    misconceptionTag: 'abs_x_negative',
  ),
  ElemConceptOxItem(
    statement: 'f(|x|) = 0의 실근은 f(x) = 0의 음이 아닌 실근과 그 부호를 바꾼 값을 함께 생각하여 센다.',
    answer: true,
    reason: '오른쪽 근과 왼쪽 대칭 근을 세요. 0은 한 번만 세요.',
    misconceptionTag: 'roots_symmetric',
  ),
  ElemConceptOxItem(
    statement: 'f(|x|) = 0의 실근의 개수는 f(x) = 0의 실근의 개수와 같다.',
    answer: false,
    reason: 'y축 대칭으로 근이 늘어날 수 있어요.',
    misconceptionTag: 'roots_same_count',
  ),
  ElemConceptOxItem(
    statement: 'y = f(|x|)와 y = |f(x)|는 같은 그래프이다.',
    answer: false,
    reason: '앞은 y축 대칭, 뒤는 x축 아래를 접어 올린 그래프예요.',
    misconceptionTag: 'two_abs_same',
  ),
  ElemConceptOxItem(
    statement: 'y = |x|의 그래프는 y축이 아니라 x축에 대하여 대칭이다.',
    answer: false,
    reason: '|−x| = |x|이므로 y축에 대하여 대칭이에요.',
    misconceptionTag: 'abs_graph_even',
  ),
  ElemConceptOxItem(
    statement: '|y| = |x|의 그래프는 두 직선 y = x, y = −x이다.',
    answer: true,
    reason: '절댓값이 같으면 y = x 또는 y = −x예요.',
    misconceptionTag: 'abs_y_abs_x',
  ),
  ElemConceptOxItem(
    statement: '|y| = |x|의 그래프는 직선 y = −x는 빼고 직선 y = x 하나이다.',
    answer: false,
    reason: 'y = −x도 포함해요.',
    misconceptionTag: 'abs_y_abs_x_error',
  ),
];
