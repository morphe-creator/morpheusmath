/// 고2 응용·심화 유형 끝 OX (유형별 2~4문항).
///
/// 키: 대단원 id → 레벨 번호 → 유형 목록에서의 순번(0부터).
/// h2-limit Lv2의 2번째 유형(곱함수의 연속과 극한 조건)은 카탈로그에 이미 OX가 있어 여기서는 비워 둔다.
library;

import '../../domain/elem_concept_ox.dart';

const Map<String, Map<int, Map<int, List<ElemConceptOxItem>>>> advTypeOxH2 = {
  'h2-limit': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '구간별로 정의된 함수는 이어지는 점에서 좌극한, 우극한, 함숫값을 따로 구해 비교한다.',
          answer: true,
          reason: '좌극한과 우극한이 같으면 극한값이 있고, 그 값이 함숫값과 같으면 연속이에요.',
          misconceptionTag: 'h2_limit_ox_three_values',
        ),
        ElemConceptOxItem(
          statement: 'x = a에서의 극한값이 존재하면 그 함수는 x = a에서 연속이다.',
          answer: false,
          reason: '극한값이 있어도 그 값이 함숫값과 다르면 연속이 아니에요.',
          misconceptionTag: 'h2_limit_ox_limit_not_continuous',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '근호가 들어 있는 {0/0} 꼴의 극한은 분모나 분자를 유리화한 뒤 약분해서 구할 수 있다.',
          answer: true,
          reason: '유리화하면 분모와 분자의 공통인수가 드러나 약분할 수 있어요. 치환으로도 같은 결과를 얻어요.',
          misconceptionTag: 'h2_limit_ox_rationalize',
        ),
        ElemConceptOxItem(
          statement: '약분한 뒤 남은 식에 극한을 취할 때는, 분모에 남은 근호 옆의 상수를 빼고 계산해도 된다.',
          answer: false,
          reason: '약분 뒤 분모에 남은 식 전체에 값을 넣어요. 상수를 빠뜨리면 극한값이 달라져요.',
          misconceptionTag: 'h2_limit_ox_remaining_constant',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: 'x = a에서 좌극한과 우극한의 크기가 같고 부호가 반대인 함수 f(x)에 대하여, {f(x)}²은 x = a에서 연속이다.',
          answer: true,
          reason: '제곱하면 양쪽 값이 같아지므로 좌극한과 우극한이 같아지고, 함숫값과도 같아져요.',
          misconceptionTag: 'h2_limit_ox_square_continuous',
        ),
        ElemConceptOxItem(
          statement: 'x = a에서 불연속인 함수에 연속인 함수를 더하면, 그 합은 x = a에서 연속이 된다.',
          answer: false,
          reason: '연속인 함수를 더해도 끊긴 정도는 그대로 남아요. 끊긴 함수끼리 더할 때 이어질 수는 있어요.',
          misconceptionTag: 'h2_limit_ox_add_continuous',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '세 구간으로 정의된 함수가 연속일 조건은, 두 이음점에서 각각 좌극한과 우극한이 같다는 것이다.',
          answer: true,
          reason: '각 구간 안에서는 연속이므로, 이어지는 두 점에서만 조건을 확인하면 돼요.',
          misconceptionTag: 'h2_limit_ox_two_joints',
        ),
        ElemConceptOxItem(
          statement: '이음점의 함숫값은 등호가 붙지 않은 쪽의 식으로 구한다.',
          answer: false,
          reason: '이음점의 함숫값은 등호가 붙은 쪽(≤, ≥)의 식으로 구해요.',
          misconceptionTag: 'h2_limit_ox_joint_value_side',
        ),
        ElemConceptOxItem(
          statement: '두 이음점 중 미지수가 하나만 들어 있는 이음점부터 조건을 쓰면 계산이 편하다.',
          answer: true,
          reason: '미지수가 하나인 이음점에서 그 값을 먼저 정하고, 다음 이음점에 넣으면 돼요.',
          misconceptionTag: 'h2_limit_ox_one_unknown_first',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'x < 0일 때 √{x²} = −x이다.',
          answer: true,
          reason: '√{x²} = |x|이고, x가 음수이면 |x| = −x예요.',
          misconceptionTag: 'h2_limit_ox_sqrt_square',
        ),
        ElemConceptOxItem(
          statement: 'x → −∞일 때도 √{x²} = x로 두고 계산하면 된다.',
          answer: false,
          reason: 'x → −∞이면 x가 음수이므로 √{x²} = −x예요. x = −t로 바꾸어 계산해도 돼요.',
          misconceptionTag: 'h2_limit_ox_negative_infinity',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '닫힌구간에서 연속인 함수 f(x)에 대하여, 이웃한 두 점에서의 함숫값의 부호가 다르면 그 사이에 f(x) = 0인 점이 적어도 하나 있다.',
          answer: true,
          reason: '사잇값 정리예요. 연속인 그래프가 양수에서 음수로 가려면 x축을 적어도 한 번 지나야 해요.',
          misconceptionTag: 'h2_limit_ox_intermediate_value',
        ),
        ElemConceptOxItem(
          statement: 'f(x) = x의 실근의 개수는 f(x)의 함숫값 표에서 부호가 바뀌는 횟수로 바로 셀 수 있다.',
          answer: false,
          reason: 'g(x) = f(x) − x를 새로 만들어 g(x)의 부호가 바뀌는 횟수를 세요.',
          misconceptionTag: 'h2_limit_ox_shift_equation',
        ),
        ElemConceptOxItem(
          statement: '사잇값 정리로 「적어도 2개」가 보장되면, 실근은 2개이다.',
          answer: false,
          reason: '「적어도」는 보장되는 최소 개수예요. 그보다 많은 실근이 있을 수도 있어요.',
          misconceptionTag: 'h2_limit_ox_at_least',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '다항함수 f(x)에 대하여 lim_{x→a} {f(x)/(x − a)}가 존재하면 f(a) = 0이다.',
          answer: true,
          reason: '분모가 0으로 가는데 극한값이 있으려면 분자도 0으로 가야 해요. 다항함수는 연속이므로 f(a) = 0이에요.',
          misconceptionTag: 'h2_limit_ox_numerator_zero',
        ),
        ElemConceptOxItem(
          statement: 'lim_{x→∞} {f(x) − x³/x²} = 2이면 f(x)의 최고차항은 2x³이다.',
          answer: false,
          reason: '분모가 x²이고 극한값이 2이므로 f(x) − x³의 최고차항이 2x²이에요. f(x)의 최고차항은 x³이에요.',
          misconceptionTag: 'h2_limit_ox_leading_term',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'lim_{x→a} {f(x)/(x − a)} = L이고 f(x)가 다항함수이면, f(x)는 x − a를 인수로 갖는다.',
          answer: true,
          reason: '분모가 0으로 가는데 극한값이 유한하므로 분자도 0으로 가고, f(a) = 0이에요.',
          misconceptionTag: 'h2_limit_ox_factor',
        ),
        ElemConceptOxItem(
          statement: '분모가 0으로 갈 때 극한값이 유한하면, 분자의 극한값은 0이 아니어도 된다.',
          answer: false,
          reason: '분자가 0이 아닌 값으로 가면 분수식의 값은 한없이 커지거나 작아져 극한값이 없어요.',
          misconceptionTag: 'h2_limit_ox_numerator_nonzero',
        ),
      ],
    },
  },
  'h2-diff': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '삼차함수 f(x)의 최고차항의 계수가 양수이고 f′(x) = 0이 서로 다른 두 실근을 가지면, 두 근 사이에서 f(x)는 감소한다.',
          answer: true,
          reason: '두 근 사이에서 f′(x) < 0이므로 감소하고, 왼쪽 근에서 극대, 오른쪽 근에서 극소예요.',
          misconceptionTag: 'h2_diff_ox_cubic_decrease',
        ),
        ElemConceptOxItem(
          statement: 'f′(a) = 0이면 x = a에서 f(x)는 극값을 갖는다.',
          answer: false,
          reason: 'f′(x) = 0이어도 그 앞뒤에서 f′(x)의 부호가 바뀌지 않으면 극값이 아니에요.',
          misconceptionTag: 'h2_diff_ox_derivative_zero',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '곡선 밖의 점에서 그은 접선은 접점을 (t, f(t))로 놓고, 접선이 그 점을 지난다는 조건으로 t의 방정식을 세울 수 있다.',
          answer: true,
          reason: '접점에서의 접선의 방정식을 세운 뒤 밖의 점의 좌표를 넣으면 t에 대한 방정식이 돼요.',
          misconceptionTag: 'h2_diff_ox_tangent_point',
        ),
        ElemConceptOxItem(
          statement: '곡선 밖의 점 (x₀, y₀)에서 그은 접선의 접점은 그 점 자신이다.',
          answer: false,
          reason: '밖의 점은 곡선 위에 있지 않으므로 접점이 아니에요. 접점은 곡선 위의 다른 점이에요.',
          misconceptionTag: 'h2_diff_ox_external_point',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '두 함수의 곱 f(x)g(x)의 도함수는 f′(x)g(x) + f(x)g′(x)이다.',
          answer: true,
          reason: '곱의 미분법은 「앞의 미분 × 뒤 + 앞 × 뒤의 미분」이에요.',
          misconceptionTag: 'h2_diff_ox_product_rule',
        ),
        ElemConceptOxItem(
          statement: '두 함수의 곱 f(x)g(x)의 도함수는 f′(x)g′(x)이다.',
          answer: false,
          reason: '각각 미분해서 곱하는 것이 아니에요. 전개한 뒤 미분한 결과와 비교하면 달라요.',
          misconceptionTag: 'h2_diff_ox_product_wrong',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: 'y = f′(x)의 그래프가 x축을 뚫고 지나가는 점에서 f(x)는 극값을 갖는다.',
          answer: true,
          reason: 'x축을 뚫고 지나가면 f′(x)의 부호가 바뀌므로 f(x)의 증가·감소가 바뀌어요.',
          misconceptionTag: 'h2_diff_ox_sign_change',
        ),
        ElemConceptOxItem(
          statement: 'y = f′(x)의 그래프가 x축에 닿기만 하고 부호가 바뀌지 않는 점에서도 f(x)는 극값을 갖는다.',
          answer: false,
          reason: '부호가 바뀌지 않으면 증가하거나 감소하는 상태가 그대로이므로 극값이 아니에요.',
          misconceptionTag: 'h2_diff_ox_touch_axis',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '한 점에서 곡선에 그은 접선의 개수는, 접점을 (t, f(t))로 놓았을 때 생기는 t의 방정식의 서로 다른 실근의 개수와 같다.',
          answer: true,
          reason: '접선 하나는 접점 하나에 대응하므로, 접점의 개수를 세면 접선의 개수가 돼요.',
          misconceptionTag: 'h2_diff_ox_tangent_count',
        ),
        ElemConceptOxItem(
          statement: '접선의 개수를 셀 때, 접점의 t가 아니라 접선의 y절편을 극댓값·극솟값과 비교한다.',
          answer: false,
          reason: '접점 t에 대한 방정식의 실근 개수를 봐요. 그 방정식의 극댓값과 극솟값 사이에 조건이 놓이는지를 확인해요.',
          misconceptionTag: 'h2_diff_ox_tangent_compare',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '닫힌구간에서 연속인 함수의 최댓값은 극댓값과 구간의 양 끝에서의 함숫값 중에서 고른다.',
          answer: true,
          reason: '극댓값이 구간의 끝값보다 작을 수 있으므로 끝값도 함께 비교해요.',
          misconceptionTag: 'h2_diff_ox_closed_max',
        ),
        ElemConceptOxItem(
          statement: '닫힌구간에서의 최댓값은 그 구간 안의 극댓값과 같다.',
          answer: false,
          reason: '구간의 끝에서의 함숫값이 극댓값보다 클 수 있어요.',
          misconceptionTag: 'h2_diff_ox_endpoint_larger',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '방정식 f(x) = k의 서로 다른 실근의 개수는 곡선 y = f(x)와 직선 y = k의 교점의 개수와 같다.',
          answer: true,
          reason: '실근은 두 그래프가 만나는 점의 x좌표이므로 교점의 개수를 세면 돼요.',
          misconceptionTag: 'h2_diff_ox_horizontal_line',
        ),
        ElemConceptOxItem(
          statement: '삼차방정식 f(x) = k가 서로 다른 두 실근을 갖는 k는 극대가 되는 x의 값과 극소가 되는 x의 값이다.',
          answer: false,
          reason: '가로 직선 y = k와 비교하는 값은 극댓값과 극솟값, 곧 극점의 y좌표예요.',
          misconceptionTag: 'h2_diff_ox_extreme_x',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '최고차항의 계수가 양수이고 극솟값이 두 개인 W 모양의 사차함수에서, f(x) = k가 서로 다른 네 실근을 가지려면 k가 두 극솟값 중 큰 값보다 크고 극댓값보다 작아야 한다.',
          answer: true,
          reason: '두 골짜기 중 높은 쪽보다 위에 있어야 양쪽 골짜기를 모두 지나고, 가운데 봉우리보다 아래에 있어야 네 번 만나요.',
          misconceptionTag: 'h2_diff_ox_w_four_roots',
        ),
        ElemConceptOxItem(
          statement: 'W 모양의 사차함수에서 f(x) = k가 서로 다른 네 실근을 갖는 조건의 아래쪽 경계는 두 극솟값 중 작은 값이다.',
          answer: false,
          reason: '작은 극솟값을 경계로 잡으면, 한쪽 골짜기만 지나는 구간이 포함되어 실근이 두 개가 돼요.',
          misconceptionTag: 'h2_diff_ox_w_smaller_min',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '모든 실수 x에 대하여 f(x) ≥ 0이 성립할 조건은 f(x)의 최솟값이 0 이상인 것이다.',
          answer: true,
          reason: '가장 작은 값이 0 이상이면 나머지 값도 모두 0 이상이에요.',
          misconceptionTag: 'h2_diff_ox_minimum_nonnegative',
        ),
        ElemConceptOxItem(
          statement: '어떤 한 x에서 f(x) ≥ 0이면, 모든 실수 x에서 f(x) ≥ 0이다.',
          answer: false,
          reason: '한 점에서의 값만으로는 다른 점에서 음수가 되는지 알 수 없어요. 최솟값을 확인해요.',
          misconceptionTag: 'h2_diff_ox_one_point',
        ),
      ],
    },
  },
  'h2-integ': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '구간 [−a, a]에서 홀함수의 정적분은 0이고, 우함수의 정적분은 [0, a]에서의 정적분의 2배이다.',
          answer: true,
          reason: '원점에 대하여 대칭인 홀수 차 항은 양쪽이 상쇄되고, y축에 대하여 대칭인 짝수 차 항은 두 배가 돼요.',
          misconceptionTag: 'h2_integ_ox_symmetry',
        ),
        ElemConceptOxItem(
          statement: '상수항은 홀수 차 항으로 보아 구간 [−a, a]에서의 정적분이 0이다.',
          answer: false,
          reason: '상수항은 0차, 곧 짝수 차 항이므로 구간 [−a, a]에서 2배가 되어 남아요.',
          misconceptionTag: 'h2_integ_ox_constant_odd',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: 'g(x) = ∫_{a}{x} f(t) dt이면 g′(x) = f(x)이다.',
          answer: true,
          reason: '정적분으로 정의된 함수를 미분하면 위끝에 넣은 피적분함수가 나와요.',
          misconceptionTag: 'h2_integ_ox_fundamental',
        ),
        ElemConceptOxItem(
          statement: 'g(x) = ∫_{a}{x} f(t) dt의 극값은 f(x)의 극값과 같은 x에서 나타난다.',
          answer: false,
          reason: 'g(x)의 극값은 g′(x) = f(x)의 부호가 바뀌는 곳에서 나타나요. f(x)의 극값과는 다른 곳이에요.',
          misconceptionTag: 'h2_integ_ox_extremum_location',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '구간 [−a, a]에서의 정적분을 대칭성으로 계산할 때, 짝수 차 항은 2배로 남기고 홀수 차 항은 0으로 둔다.',
          answer: true,
          reason: '대칭을 거꾸로 적용해 홀수 차 항을 2배로 두면 틀려요.',
          misconceptionTag: 'h2_integ_ox_even_double',
        ),
        ElemConceptOxItem(
          statement: '구간 [−a, a]에서 홀수 차 항의 정적분은 [0, a]에서의 정적분의 2배이다.',
          answer: false,
          reason: '홀수 차 항은 원점에 대하여 대칭이라 양쪽이 상쇄되어 0이에요.',
          misconceptionTag: 'h2_integ_ox_odd_double',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: 'g(x) = ∫_{0}{x} f(t) dt이면 g(0) = 0이고, f(x)의 부호는 g(x)의 증가·감소를 알려 준다.',
          answer: true,
          reason: 'g′(x) = f(x)이므로 f(x) > 0인 곳에서 g(x)는 증가해요.',
          misconceptionTag: 'h2_integ_ox_sign_table',
        ),
        ElemConceptOxItem(
          statement: 'f(x)의 값이 클수록 g(x) = ∫_{0}{x} f(t) dt의 값도 크다.',
          answer: false,
          reason: 'f(x)는 g(x)의 기울기예요. f(x)의 값이 크다고 g(x)의 값이 큰 것은 아니에요.',
          misconceptionTag: 'h2_integ_ox_value_vs_slope',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '곡선과 x축 사이의 두 부분의 넓이가 같으면, 두 부분을 합친 구간의 정적분은 0이다.',
          answer: true,
          reason: 'x축 위쪽 넓이와 아래쪽 넓이가 같으면 부호가 반대인 정적분의 합이 0이 돼요.',
          misconceptionTag: 'h2_integ_ox_equal_area_zero',
        ),
        ElemConceptOxItem(
          statement: '정적분의 값이 0이면 그 구간에서 곡선과 x축 사이의 넓이도 0이다.',
          answer: false,
          reason: '위쪽 넓이와 아래쪽 넓이가 같아 상쇄되면 정적분은 0이지만, 넓이는 절댓값을 더하므로 0이 아니에요.',
          misconceptionTag: 'h2_integ_ox_integral_zero_area',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'α < β일 때 ∫_{α}{β} (x − α)(x − β) dx = −{(β − α)³/6}이다.',
          answer: true,
          reason: '포물선과 x축 사이의 넓이 공식이고, 그 구간에서 함숫값이 0 이하이므로 부호는 음수예요.',
          misconceptionTag: 'h2_integ_ox_parabola_formula',
        ),
        ElemConceptOxItem(
          statement: '∫_{α}{β} (x − α)(x − β) dx = −{(β − α)³/3}이다.',
          answer: false,
          reason: '나누는 수는 3이 아니라 6이에요. 직접 적분해 보면 {(β − α)³/6}이 나와요.',
          misconceptionTag: 'h2_integ_ox_divide_three',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: 'g(x) = ∫_{a}{x} f(t) dt이면 g(a) = 0이다.',
          answer: true,
          reason: '위끝과 아래끝이 같으면 정적분의 값은 0이에요. 이 조건으로 적분상수를 정해요.',
          misconceptionTag: 'h2_integ_ox_lower_limit_zero',
        ),
        ElemConceptOxItem(
          statement: 'g′(x) = f(x)만 알면 g(x)의 식이 하나로 정해진다.',
          answer: false,
          reason: '적분상수가 남아 있으므로, g(a) = 0과 같은 조건을 함께 써야 g(x)가 정해져요.',
          misconceptionTag: 'h2_integ_ox_constant_needed',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '포물선 y = ax² + …과 직선이 두 점 x = α, x = β에서 만날 때, 둘러싸인 넓이는 {|a|/6}(β − α)³이다.',
          answer: true,
          reason: '두 식의 차는 a(x − α)(x − β) 꼴이므로 넓이 공식을 쓸 수 있어요.',
          misconceptionTag: 'h2_integ_ox_area_formula',
        ),
        ElemConceptOxItem(
          statement: '넓이의 최솟값을 구할 때 (β − α)²의 최솟값을 그대로 세제곱하면 된다.',
          answer: false,
          reason: '먼저 제곱근을 취해 β − α를 구한 뒤 세제곱해야 해요.',
          misconceptionTag: 'h2_integ_ox_square_cube',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '구간 [a, b]의 한가운데를 원점으로 평행이동하면 구간이 [−c, c]가 되어 대칭성을 쓸 수 있다.',
          answer: true,
          reason: '중점을 원점으로 옮기면 홀수 차 항은 0, 짝수 차 항과 상수항은 2배가 되어 계산이 줄어요.',
          misconceptionTag: 'h2_integ_ox_midpoint_shift',
        ),
        ElemConceptOxItem(
          statement: '평행이동한 뒤 상수항은 홀수 차 항처럼 0이 된다.',
          answer: false,
          reason: '상수항은 짝수 차 항이므로 0이 되지 않고 2배로 남아요.',
          misconceptionTag: 'h2_integ_ox_constant_survives',
        ),
      ],
    },
  },
  'h2-absfn': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: 'g(a) = 0이고 g′(a) ≠ 0이면, |g(x)|는 x = a에서 미분가능하지 않다.',
          answer: true,
          reason: '그 점에서 우미분계수는 |g′(a)|, 좌미분계수는 −|g′(a)|로 서로 달라 그래프가 꺾여요.',
          misconceptionTag: 'h2_absfn_ox_corner',
        ),
        ElemConceptOxItem(
          statement: '|g(x)|는 g(x) = 0인 모든 점에서 미분가능하지 않다.',
          answer: false,
          reason: 'g(a) = 0이어도 g′(a) = 0이면 양쪽 미분계수가 모두 0이 되어 미분가능할 수 있어요.',
          misconceptionTag: 'h2_absfn_ox_zero_slope',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '|x − a|(x − b)가 x = a에서 미분가능하려면 b = a이어야 한다.',
          answer: true,
          reason: 'x = a에서 꺾이는 절댓값에 곱해진 (x − b)가 0이 되면 양쪽 기울기가 모두 0이 되어 매끄러워져요.',
          misconceptionTag: 'h2_absfn_ox_smooth_factor',
        ),
        ElemConceptOxItem(
          statement: '|x − a|(x − b)는 b의 값에 관계없이 x = a에서 미분가능하다.',
          answer: false,
          reason: 'b ≠ a이면 x = a에서 좌미분계수와 우미분계수가 달라 미분가능하지 않아요.',
          misconceptionTag: 'h2_absfn_ox_any_b',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '∫_{a}{b} |f(x)| dx ≥ |∫_{a}{b} f(x) dx|이다.',
          answer: true,
          reason: '절댓값을 씌운 적분은 넓이를 더하고, 절댓값을 밖에 둔 적분은 위아래가 상쇄될 수 있어요.',
          misconceptionTag: 'h2_absfn_ox_abs_integral',
        ),
        ElemConceptOxItem(
          statement: '∫_{a}{b} |f(x)| dx = |∫_{a}{b} f(x) dx|는 f(x)의 부호와 관계없이 성립한다.',
          answer: false,
          reason: '구간 안에서 f(x)의 부호가 바뀌면 오른쪽은 상쇄되어 왼쪽보다 작아져요. 부호가 바뀌지 않을 때만 같아요.',
          misconceptionTag: 'h2_absfn_ox_abs_outside',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: 'f(x)가 x = a에서 부호를 바꾸고 k ≠ a이면, (x − k)|f(x)|는 x = a에서 미분가능하지 않다.',
          answer: true,
          reason: '부호가 바뀌는 홑근에서는 절댓값이 꺾이고, 곱해진 (x − k)가 0이 아니면 그 꺾임이 남아요.',
          misconceptionTag: 'h2_absfn_ox_simple_root',
        ),
        ElemConceptOxItem(
          statement: 'f(x)가 x = a에서 중근을 가지면 |f(x)|는 x = a에서 꺾인다.',
          answer: false,
          reason: '중근에서는 f(x)의 부호가 바뀌지 않으므로 |f(x)|도 꺾이지 않아요.',
          misconceptionTag: 'h2_absfn_ox_double_root_smooth',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '(x − k)|f(x)|가 미분가능하지 않은 점의 개수는, k가 f(x)의 부호를 바꾸는 근과 같을 때 줄어든다.',
          answer: true,
          reason: 'k가 그 근과 같으면 곱해진 (x − k)가 0이 되어 그 점의 꺾임이 사라져요.',
          misconceptionTag: 'h2_absfn_ox_count_drop',
        ),
        ElemConceptOxItem(
          statement: 'f′(x) = 0이 되는 점에서는 |f(x)|가 꺾인다.',
          answer: false,
          reason: '꺾이는지는 부호가 바뀌는지로 판단해요. f′(x) = 0이라고 꺾이는 것은 아니에요.',
          misconceptionTag: 'h2_absfn_ox_derivative_zero',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'f(x)의 중근에서는 |f(x)|의 부호가 바뀌지 않으므로, 그 점에서 미분가능할 수 있다.',
          answer: true,
          reason: '중근 앞뒤에서 부호가 같으면 절댓값을 씌워도 그래프가 매끄럽게 이어져요.',
          misconceptionTag: 'h2_absfn_ox_multiple_root',
        ),
        ElemConceptOxItem(
          statement: '「중근인 점에서 x − k = 0」이면 그 점에서 꺾인다고 판단한다.',
          answer: false,
          reason: '중근은 부호가 그대로라 꺾이지 않아요. 꺾이는 곳은 부호가 바뀌는 홑근이에요.',
          misconceptionTag: 'h2_absfn_ox_double_root_k',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '0 ≤ t ≤ a일 때 ∫_{0}{a} |x − t| dx = {t²/2} + {(a − t)²/2}이다.',
          answer: true,
          reason: 'x = t의 왼쪽과 오른쪽이 각각 삼각형 넓이 {t²/2}, {(a − t)²/2}가 돼요.',
          misconceptionTag: 'h2_absfn_ox_two_triangles',
        ),
        ElemConceptOxItem(
          statement: '∫_{0}{a} |x − t| dx는 t에 관계없이 일정한 값이다.',
          answer: false,
          reason: 't의 위치에 따라 두 삼각형의 넓이가 달라져요. 예를 들어 t가 구간의 가운데일 때 가장 작아요.',
          misconceptionTag: 'h2_absfn_ox_depends_t',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '∫_{a}{b} |f′(x)| dx는 그 구간에서 y = f(x)의 그래프가 오르내린 세로 거리의 합이다.',
          answer: true,
          reason: '증가하는 구간의 높이와 감소하는 구간의 높이를 모두 더한 값이에요.',
          misconceptionTag: 'h2_absfn_ox_total_variation',
        ),
        ElemConceptOxItem(
          statement: '∫_{a}{b} |f′(x)| dx = |f(b) − f(a)|이다.',
          answer: false,
          reason: '중간에 증가와 감소가 바뀌면 오르내린 높이가 모두 더해지므로 |f(b) − f(a)|보다 클 수 있어요.',
          misconceptionTag: 'h2_absfn_ox_endpoint_difference',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '구간 [−a, a]에서 |x|는 y축에 대하여 대칭이므로, 그 정적분은 [0, a]에서의 정적분의 2배이다.',
          answer: true,
          reason: '|−x| = |x|이므로 |x|는 우함수예요.',
          misconceptionTag: 'h2_absfn_ox_abs_even',
        ),
        ElemConceptOxItem(
          statement: '구간 [−a, a]에서 |x|의 정적분은 원점에 대하여 대칭이므로 0이다.',
          answer: false,
          reason: '|x|는 원점 대칭이 아니라 y축 대칭이에요. 정적분은 0이 아니에요.',
          misconceptionTag: 'h2_absfn_ox_abs_odd_wrong',
        ),
      ],
    },
    5: {
      0: [
        ElemConceptOxItem(
          statement: 'f(x) = (x − α)²(x − β)이고 α ≠ β일 때, (x − k)|f(x)|가 모든 실수에서 미분가능하면 k = β이다.',
          answer: true,
          reason: '부호가 바뀌는 곳은 홑근 x = β뿐이므로, 그 점의 꺾임을 없애려면 k = β이어야 해요. 중근 x = α에서는 원래 꺾이지 않아요.',
          misconceptionTag: 'h2_absfn_ox_k_equals_simple',
        ),
        ElemConceptOxItem(
          statement: 'f(x) = (x − α)²(x − β)일 때, (x − k)|f(x)|가 모든 실수에서 미분가능하려면 k = α이다.',
          answer: false,
          reason: '중근 x = α에서는 부호가 바뀌지 않아 꺾이지 않아요. 꺾임을 없애야 하는 곳은 홑근 x = β예요.',
          misconceptionTag: 'h2_absfn_ox_k_equals_double',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '삼차함수가 x = α에서 접하고 x = β에서 x축과 만날 때, 그 사이 넓이는 {|a|/12}(β − α)⁴이다.',
          answer: true,
          reason: '중근이 있는 삼차함수와 x축 사이의 넓이 공식이에요.',
          misconceptionTag: 'h2_absfn_ox_double_root_area',
        ),
        ElemConceptOxItem(
          statement: '중근이 있는 삼차함수와 x축 사이의 넓이도, 서로 다른 두 근을 갖는 이차함수처럼 {|a|/6}(β − α)³으로 구한다.',
          answer: false,
          reason: '중근이 있으면 공식이 달라요. 이차함수의 공식 {|a|/6}(β − α)³을 쓰면 값이 달라져요.',
          misconceptionTag: 'h2_absfn_ox_wrong_formula',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '넓이 공식이 헷갈리면, 평행이동으로 한쪽 끝을 0으로 옮겨 직접 적분해 검산할 수 있다.',
          answer: true,
          reason: '평행이동해도 넓이는 변하지 않으므로, 계산이 쉬운 위치에서 확인하면 돼요.',
          misconceptionTag: 'h2_absfn_ox_shift_check',
        ),
        ElemConceptOxItem(
          statement: '그래프를 평행이동하면 곡선과 x축 사이의 넓이도 함께 변한다.',
          answer: false,
          reason: '평행이동은 모양과 크기를 바꾸지 않으므로 넓이도 그대로예요.',
          misconceptionTag: 'h2_absfn_ox_shift_area',
        ),
      ],
    },
  },
};
