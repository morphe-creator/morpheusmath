/// 고3 응용·심화 유형 끝 OX (유형별 2~4문항).
///
/// 키: 대단원 id → 레벨 번호 → 유형 목록에서의 순번(0부터).
/// h3-comb Lv2·Lv3의 4번째 유형(02권 고난도 추가 유형)은 넣지 않는다.
library;

import '../../domain/elem_concept_ox.dart';

const Map<String, Map<int, Map<int, List<ElemConceptOxItem>>>> advTypeOxH3 = {
  'h3-prob': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: 'P(A ∩ B) = P(A) + P(B) − P(A ∪ B)이다.',
          answer: true,
          reason: '덧셈정리 P(A ∪ B) = P(A) + P(B) − P(A ∩ B)를 옮긴 식이에요.',
          misconceptionTag: 'h3_prob_ox_addition',
        ),
        ElemConceptOxItem(
          statement: 'P(A ∪ B) = P(A) + P(B)이다.',
          answer: false,
          reason: '두 사건이 함께 일어나는 부분이 두 번 더해지므로 P(A ∩ B)를 빼야 해요. 배반일 때만 그대로 더해요.',
          misconceptionTag: 'h3_prob_ox_addition_missing',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '조건부확률 P(B|A)는 사건 A가 일어났다는 조건 아래에서 사건 B가 일어날 확률이다.',
          answer: true,
          reason: '조건이 되는 사건 A로 표본공간을 줄여, P(B|A) = {P(A ∩ B)/P(A)}로 구해요.',
          misconceptionTag: 'h3_prob_ox_conditional_meaning',
        ),
        ElemConceptOxItem(
          statement: '「A인 사람 중 B일 확률」을 구할 때, 분모는 전체 사람 수로 둔다.',
          answer: false,
          reason: '조건이 A이므로 분모는 A에 해당하는 사람 수예요. 전체로 나누면 조건이 없는 확률이 돼요.',
          misconceptionTag: 'h3_prob_ox_conditional_denominator',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '「적어도 한 개」의 확률은 1에서 「하나도 없을 확률」을 빼서 구할 수 있다.',
          answer: true,
          reason: '「적어도 하나」의 여사건은 「하나도 없음」이라서, 여사건으로 구하면 경우가 줄어요.',
          misconceptionTag: 'h3_prob_ox_at_least_complement',
        ),
        ElemConceptOxItem(
          statement: '「흰 공을 적어도 하나 뽑는 경우」를 「흰 공 1개를 먼저 고르고 나머지는 아무거나 고르는 경우」로 세면 겹치지 않는다.',
          answer: false,
          reason: '흰 공이 두 개 뽑히는 경우는 먼저 고른 흰 공을 어느 것으로 보느냐에 따라 두 번 세어져요.',
          misconceptionTag: 'h3_prob_ox_overlap_count',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: 'P(A) > 0, P(B) > 0인 두 사건 A, B가 배반사건이면 A와 B는 서로 종속이다.',
          answer: true,
          reason: '배반이면 P(A ∩ B) = 0인데 P(A)P(B) > 0이므로 독립의 등식이 성립하지 않아요.',
          misconceptionTag: 'h3_prob_ox_exclusive_dependent',
        ),
        ElemConceptOxItem(
          statement: '두 사건이 배반사건이면 두 사건은 서로 독립이다.',
          answer: false,
          reason: '배반은 함께 일어나지 않는다는 뜻이고, 독립은 P(A ∩ B) = P(A)P(B)라는 뜻이에요. 서로 다른 개념이에요.',
          misconceptionTag: 'h3_prob_ox_exclusive_independent',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '결과를 보고 원인을 거꾸로 구하는 확률은, 원하는 원인이 만드는 확률을 관찰된 결과가 나올 전체 확률로 나눈 값이다.',
          answer: true,
          reason: '분모에는 관찰된 결과를 만드는 모든 원인을 빠짐없이 더해요.',
          misconceptionTag: 'h3_prob_ox_bayes_denominator',
        ),
        ElemConceptOxItem(
          statement: '결과를 보고 원인을 거꾸로 구하는 확률은, 원인이 주어졌을 때 결과가 나올 확률과 같다.',
          answer: false,
          reason: '조건과 결론이 서로 바뀐 확률이라 일반적으로 값이 달라요.',
          misconceptionTag: 'h3_prob_ox_bayes_reverse',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '꺼낸 것을 다시 넣지 않는 제비뽑기에서, 두 번째에 특정 제비를 뽑을 확률은 첫 번째에 그 제비를 뽑을 확률과 같다.',
          answer: true,
          reason: '첫 번째 결과를 모르면 두 경우를 나누어 더했을 때 첫 번째와 같은 확률이 나와요.',
          misconceptionTag: 'h3_prob_ox_lottery_fair',
        ),
        ElemConceptOxItem(
          statement: '두 번째에 흰 공을 꺼낼 확률은, 첫 번째에 흰 공을 꺼냈을 때 두 번째에 흰 공을 꺼낼 확률과 같다.',
          answer: false,
          reason: '뒤의 확률은 첫 번째 결과가 정해진 조건부확률이에요. 두 번째에 흰 공을 꺼낼 확률은 첫 번째의 두 경우를 모두 더해야 해요.',
          misconceptionTag: 'h3_prob_ox_second_conditional',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '한 번의 시행에서 사건 A가 일어날 확률이 p일 때, n번의 독립시행에서 A가 r번 일어날 확률은 ₙCᵣ pʳ(1 − p)ⁿ⁻ʳ이다.',
          answer: true,
          reason: 'A가 일어날 자리를 고르는 ₙCᵣ, 일어날 확률 pʳ, 일어나지 않을 확률 (1 − p)ⁿ⁻ʳ을 곱해요.',
          misconceptionTag: 'h3_prob_ox_binomial',
        ),
        ElemConceptOxItem(
          statement: '독립시행의 확률에서 ₙCᵣ은 순서가 정해져 있으므로 곱하지 않아도 된다.',
          answer: false,
          reason: 'A가 일어나는 순서가 정해져 있지 않으면, 같은 횟수가 나오는 서로 다른 순서가 ₙCᵣ가지 있어요.',
          misconceptionTag: 'h3_prob_ox_missing_combination',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '먼저 k번 이긴 쪽이 우승하는 경기에서 m번째 경기에 우승하려면, 마지막 m번째 경기를 이겨야 한다.',
          answer: true,
          reason: '마지막 경기에서 이겨야 그 경기에서 k번째 승리가 되어 우승이 정해져요. 앞의 m − 1경기에서는 k − 1번 이겨야 해요.',
          misconceptionTag: 'h3_prob_ox_last_win',
        ),
        ElemConceptOxItem(
          statement: 'm번째 경기에 우승할 확률은, m번의 경기에서 k번 이길 독립시행의 확률과 같다.',
          answer: false,
          reason: '그렇게 세면 마지막 경기 전에 이미 k번 이겨 우승이 끝난 경우까지 들어가요.',
          misconceptionTag: 'h3_prob_ox_early_win',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '수직선 위의 이동 문제는 양의 방향으로 움직인 횟수를 x로 두고, 최종 위치를 x의 식으로 나타내 조건을 만족하는 x를 먼저 구한다.',
          answer: true,
          reason: 'x가 정해지면 그 횟수가 나올 독립시행의 확률을 계산해요.',
          misconceptionTag: 'h3_prob_ox_line_move',
        ),
        ElemConceptOxItem(
          statement: '위치의 식에서 구한 x는 정수가 아니어도 독립시행의 확률에 넣을 수 있다.',
          answer: false,
          reason: 'x는 움직인 횟수이므로 0 이상 n 이하의 정수여야 해요. 정수가 아니면 그 위치에는 도달할 수 없어요.',
          misconceptionTag: 'h3_prob_ox_x_integer',
        ),
      ],
    },
    5: {
      0: [
        ElemConceptOxItem(
          statement: '두 단계 시행의 조건부확률에서 분모는 관찰된 결과를 만드는 모든 경우의 확률의 합이다.',
          answer: true,
          reason: '첫 단계의 결과별로 나누어, 관찰된 결과로 이어지는 가지를 모두 더해요.',
          misconceptionTag: 'h3_prob_ox_partition',
        ),
        ElemConceptOxItem(
          statement: '두 단계 시행의 조건부확률은 관찰된 결과를 만드는 원인 중 하나만 골라 분모로 둔다.',
          answer: false,
          reason: '원인 하나만 보면 다른 원인에서 같은 결과가 나오는 경우가 빠져 분모가 작아져요.',
          misconceptionTag: 'h3_prob_ox_single_cause',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '두 사건의 독립은 P(A ∩ B) = P(A)P(B)가 성립하는지로 판정한다.',
          answer: true,
          reason: '독립은 확률의 등식으로 확인하고, 배반은 A ∩ B = ∅인지로 확인해요.',
          misconceptionTag: 'h3_prob_ox_independence_test',
        ),
        ElemConceptOxItem(
          statement: '두 사건에 공통인 원소가 없으면 두 사건은 서로 독립이다.',
          answer: false,
          reason: '공통인 원소가 없는 것은 배반이에요. 확률이 0이 아닌 두 배반사건은 독립이 아니에요.',
          misconceptionTag: 'h3_prob_ox_disjoint_independent',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '좌표평면에서 세 방향으로 움직이는 경우의 순서는 같은 것이 있는 순열로 셀 수 있다.',
          answer: true,
          reason: '각 방향으로 움직인 횟수를 정한 뒤, 같은 방향의 이동을 같은 것으로 보아 순서를 배열해요.',
          misconceptionTag: 'h3_prob_ox_three_directions',
        ),
        ElemConceptOxItem(
          statement: '세 방향 이동의 확률은 각 방향의 이동 횟수를 정한 뒤, 순서의 가짓수를 곱하지 않고 각 확률의 거듭제곱만 곱하면 된다.',
          answer: false,
          reason: '같은 횟수라도 순서가 다르면 다른 경로이므로, 순서의 가짓수를 함께 곱해야 해요.',
          misconceptionTag: 'h3_prob_ox_missing_orders',
        ),
      ],
      3: [
        ElemConceptOxItem(
          statement: '검사에서 양성이 나온 사람이 실제로 질병에 걸렸을 확률의 분모는, 양성으로 나온 모든 경우의 확률이다.',
          answer: true,
          reason: '질병에 걸리고 양성인 경우와, 걸리지 않았는데 양성인 경우를 모두 분모에 넣어요.',
          misconceptionTag: 'h3_prob_ox_positive_denominator',
        ),
        ElemConceptOxItem(
          statement: '검사에서 양성이 나왔을 때 실제로 질병에 걸렸을 확률은, 질병에 걸린 사람이 양성일 확률과 같다.',
          answer: false,
          reason: '조건이 서로 다른 확률이에요. 앞의 확률은 양성인 사람 전체를 기준으로 해요.',
          misconceptionTag: 'h3_prob_ox_sensitivity_swap',
        ),
      ],
    },
  },
  'h3-comb': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '경우의 수를 셀 때는 순서를 구별하는지, 중복을 허락하는지를 먼저 확인한다.',
          answer: true,
          reason: '두 가지에 따라 순열, 조합, 중복순열, 중복조합 중 무엇을 쓸지가 정해져요.',
          misconceptionTag: 'h3_comb_ox_order_repeat',
        ),
        ElemConceptOxItem(
          statement: '서로 다른 것에서 중복을 허락하여 순서를 생각하여 나열하는 경우의 수는 조합으로 센다.',
          answer: false,
          reason: '순서를 구별하고 중복을 허락하면 중복순열이에요. 조합은 순서를 구별하지 않을 때 써요.',
          misconceptionTag: 'h3_comb_ox_permutation_combination',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '이웃해야 하는 것들은 한 묶음으로 보고 세고, 묶음 안에서의 순서를 따로 곱한다.',
          answer: true,
          reason: '묶음을 하나로 보아 배열한 뒤, 묶음 안에서 자리를 바꾸는 경우를 곱해요.',
          misconceptionTag: 'h3_comb_ox_bundle',
        ),
        ElemConceptOxItem(
          statement: '원탁에 k명이 앉아 있을 때, 그 사이에 다른 사람을 넣을 수 있는 틈은 k + 1개이다.',
          answer: false,
          reason: '원탁에서는 틈이 사람 수와 같은 k개예요. 일렬로 설 때는 양 끝이 더해져 k + 1개예요.',
          misconceptionTag: 'h3_comb_ox_circle_gaps',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '서로 다른 편지를 서로 다른 우체통에 하나씩 넣는 경우의 수에서, 중복순열의 지수는 편지를 넣는 쪽의 개수이다.',
          answer: true,
          reason: '편지마다 우체통을 고르므로, 고르는 쪽인 편지의 개수가 지수이고 고를 대상인 우체통의 개수가 밑이에요.',
          misconceptionTag: 'h3_comb_ox_exponent_side',
        ),
        ElemConceptOxItem(
          statement: '서로 다른 편지를 우체통에 넣는 경우의 수는, 편지를 같은 것으로 보아 중복조합으로 센다.',
          answer: false,
          reason: '편지가 서로 다르면 어느 편지가 어느 우체통에 들어가는지를 구별해야 하므로 중복조합으로 세지 않아요.',
          misconceptionTag: 'h3_comb_ox_letters_same',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '서로 다른 n개에서 중복을 허락하여 순서를 생각하지 않고 r개를 택하는 중복조합의 수는 ₙ₊ᵣ₋₁Cᵣ이다.',
          answer: true,
          reason: '○ r개와 칸막이 n − 1개를 나열하는 경우의 수와 같아요.',
          misconceptionTag: 'h3_comb_ox_multicombination',
        ),
        ElemConceptOxItem(
          statement: '중복조합 ₙHᵣ에서 순서를 구별한다.',
          answer: false,
          reason: '중복조합은 순서를 생각하지 않고 택하는 경우의 수예요.',
          misconceptionTag: 'h3_comb_ox_multicombination_order',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '음이 아닌 정수해의 개수를 구할 때 x ≥ a 꼴의 조건이 있으면, x에 a를 먼저 주고 남은 수를 나누는 것으로 바꿀 수 있다.',
          answer: true,
          reason: 'x = x′ + a로 놓으면 x′ ≥ 0이 되어 하한 조건이 없어져요.',
          misconceptionTag: 'h3_comb_ox_lower_bound',
        ),
        ElemConceptOxItem(
          statement: 'x ≥ 2인 조건을 처리할 때, x에 2를 먼저 주고 남은 수를 나누면 해의 개수가 달라진다.',
          answer: false,
          reason: '먼저 주는 방법은 조건을 같은 뜻으로 바꾸는 것이므로 해의 개수는 달라지지 않아요.',
          misconceptionTag: 'h3_comb_ox_lower_bound_change',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '양의 정수해, 곧 각 문자가 1 이상인 정수해는 각 문자에 1을 먼저 준 뒤 음이 아닌 정수해로 바꾸어 셀 수 있다.',
          answer: true,
          reason: 'x = x′ + 1로 놓으면 x′ ≥ 0이 돼요.',
          misconceptionTag: 'h3_comb_ox_positive_solution',
        ),
        ElemConceptOxItem(
          statement: '양의 정수해를 셀 때, 각 문자가 0이 되는 경우도 포함한다.',
          answer: false,
          reason: '양의 정수는 1 이상이므로 0인 경우는 빼요.',
          misconceptionTag: 'h3_comb_ox_zero_included',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '이항정리에서 (a + b)ⁿ의 일반항은 ₙCᵣ aⁿ⁻ʳ bʳ이다.',
          answer: true,
          reason: '일반항을 상수 부분과 문자의 거듭제곱으로 나누어 한 줄로 쓰면 특정 항의 계수를 찾기 쉬워요.',
          misconceptionTag: 'h3_comb_ox_general_term',
        ),
        ElemConceptOxItem(
          statement: '(a + b)ⁿ의 전개식에서 각 항의 계수는 이항계수와 관계없이 1이다.',
          answer: false,
          reason: '각 항에는 이항계수 ₙCᵣ이 곱해져요.',
          misconceptionTag: 'h3_comb_ox_coefficient_one',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '두 식의 곱의 전개식에서 xᵏ의 계수는, 두 식에서 각각 고른 항의 지수의 합이 k가 되는 짝을 모두 찾아 더한다.',
          answer: true,
          reason: '한쪽의 지수를 0, 1, 2, …로 늘리며 짝을 빠짐없이 찾아요.',
          misconceptionTag: 'h3_comb_ox_pair_exponents',
        ),
        ElemConceptOxItem(
          statement: '두 식의 곱에서 xᵏ의 계수는 각 식의 xᵏ의 계수를 곱한 값이다.',
          answer: false,
          reason: '지수의 합이 k인 여러 짝이 있을 수 있으므로, 그 짝들의 계수의 곱을 모두 더해요.',
          misconceptionTag: 'h3_comb_ox_product_coefficients',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '(x + {a/x})ⁿ의 전개식에서 상수항을 찾을 때는, 분모의 x가 지수를 얼마나 낮추는지 함께 센다.',
          answer: true,
          reason: '{a/x}는 x의 지수를 낮추므로, 전체 지수가 0이 되는 항을 찾아요.',
          misconceptionTag: 'h3_comb_ox_constant_term',
        ),
        ElemConceptOxItem(
          statement: '(x + {a/x})ⁿ의 상수항을 구할 때, a의 거듭제곱은 계수에 영향을 주지 않는다.',
          answer: false,
          reason: '{a/x}를 몇 번 곱하는지에 따라 a의 거듭제곱이 계수에 곱해져요.',
          misconceptionTag: 'h3_comb_ox_constant_power',
        ),
      ],
    },
    5: {
      0: [
        ElemConceptOxItem(
          statement: '정의역과 공역이 같은 함수의 개수를 조건에 따라 셀 때, 정해진 함숫값을 경계로 나누어 양쪽을 각각 셀 수 있다.',
          answer: true,
          reason: '경계보다 작은 쪽과 큰 쪽에서 함숫값을 고르는 방법을 각각 세어 곱해요.',
          misconceptionTag: 'h3_comb_ox_function_split',
        ),
        ElemConceptOxItem(
          statement: 'X에서 X로의 함수의 개수를 셀 때, 일대일함수라는 조건이 없어도 함숫값은 서로 달라야 한다.',
          answer: false,
          reason: '일대일 조건이 없으면 서로 다른 원소의 함숫값이 같아도 돼요.',
          misconceptionTag: 'h3_comb_ox_function_injective',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '「각 문자가 어떤 값 이하」인 정수해의 개수는, 전체에서 「그 값을 넘는」 경우를 빼서 구할 수 있다.',
          answer: true,
          reason: '여사건으로 세고, 두 문자가 동시에 넘는 경우는 두 번 빠지므로 다시 더해요.',
          misconceptionTag: 'h3_comb_ox_upper_complement',
        ),
        ElemConceptOxItem(
          statement: '두 문자가 각각 상한을 넘을 수 있을 때, 전체에서 각 문자가 상한을 넘는 경우를 빼면 동시에 넘는 경우를 다시 더하지 않아도 된다.',
          answer: false,
          reason: '동시에 넘는 경우는 두 번 빠지므로 한 번 다시 더해야 해요.',
          misconceptionTag: 'h3_comb_ox_inclusion_exclusion',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '반드시 지나야 하는 점이 있는 최단 경로의 수는, 그 점에서 길을 잘라 앞뒤 구간의 경로의 수를 곱해서 구한다.',
          answer: true,
          reason: '반드시 지나는 점을 기준으로 경로를 두 부분으로 나누면 각각 셀 수 있어요.',
          misconceptionTag: 'h3_comb_ox_path_split',
        ),
        ElemConceptOxItem(
          statement: '막힌 도로가 있는 최단 경로에서는, 막힌 도로와 관계없는 구간에서도 막힌 경로를 뺀다.',
          answer: false,
          reason: '막힌 도로가 들어 있는 구간에서만 그 도로를 지나는 경로를 빼요.',
          misconceptionTag: 'h3_comb_ox_blocked_segment',
        ),
      ],
      3: [
        ElemConceptOxItem(
          statement: '같은 경우의 수를 두 가지 방법으로 세어 결과가 같으면, 풀이가 맞는지 확인하는 데 도움이 된다.',
          answer: true,
          reason: '서로 다른 방법으로 같은 답이 나오면 빠뜨리거나 겹쳐 센 곳이 없는지 확인할 수 있어요.',
          misconceptionTag: 'h3_comb_ox_two_methods',
        ),
        ElemConceptOxItem(
          statement: '순서를 생각하지 않고 중복을 허락하여 고르는 경우의 수를 중복순열로 세어도 된다.',
          answer: false,
          reason: '중복순열은 순서를 구별하므로, 순서를 생각하지 않는 경우에는 중복조합으로 세요.',
          misconceptionTag: 'h3_comb_ox_wrong_tool',
        ),
      ],
      4: [
        ElemConceptOxItem(
          statement: '원소가 n개인 집합 X에서 X로의 함수의 개수는 nⁿ이다.',
          answer: true,
          reason: '각 원소마다 함숫값을 n가지 중에서 고를 수 있어요.',
          misconceptionTag: 'h3_comb_ox_function_count',
        ),
        ElemConceptOxItem(
          statement: '원소가 n개인 집합 X에서 X로의 일대일함수의 개수는 nⁿ이다.',
          answer: false,
          reason: '일대일함수는 함숫값이 서로 달라야 하므로 n!개예요.',
          misconceptionTag: 'h3_comb_ox_injective_count',
        ),
      ],
    },
  },
  'h3-stat': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: 'V(aX + b) = a²V(X)이다.',
          answer: true,
          reason: '상수 b를 더해도 흩어진 정도는 변하지 않고, a배 하면 분산은 a²배가 돼요.',
          misconceptionTag: 'h3_stat_ox_variance_scale',
        ),
        ElemConceptOxItem(
          statement: 'σ(aX + b) = aσ(X)이다.',
          answer: false,
          reason: '표준편차는 |a|배가 돼요. a가 음수이면 부호가 달라져요.',
          misconceptionTag: 'h3_stat_ox_sd_sign',
        ),
        ElemConceptOxItem(
          statement: 'E(X²) = V(X) + {E(X)}²이다.',
          answer: true,
          reason: 'V(X) = E(X²) − {E(X)}²을 옮긴 식이에요.',
          misconceptionTag: 'h3_stat_ox_second_moment',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '확률분포에서 모르는 확률이 두 개이면, 확률의 합이 1이라는 식과 기댓값 조건의 식을 연립할 수 있다.',
          answer: true,
          reason: '미지수가 두 개이면 서로 다른 식 두 개가 필요해요.',
          misconceptionTag: 'h3_stat_ox_two_equations',
        ),
        ElemConceptOxItem(
          statement: '확률분포에서 각 확률은 음수일 수도 있다.',
          answer: false,
          reason: '확률은 0 이상 1 이하이고, 모두 더하면 1이에요.',
          misconceptionTag: 'h3_stat_ox_negative_probability',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'E(aX + b) = aE(X) + b이다.',
          answer: true,
          reason: '평균은 a배 한 뒤 b를 더해요.',
          misconceptionTag: 'h3_stat_ox_mean_linear',
        ),
        ElemConceptOxItem(
          statement: 'V(aX + b) = a²V(X) + b이다.',
          answer: false,
          reason: '상수 b를 더해도 분산은 변하지 않으므로 V(aX + b) = a²V(X)예요.',
          misconceptionTag: 'h3_stat_ox_variance_plus_b',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '확률변수 X가 정규분포 N(m, σ²)을 따르면 Z = {(X − m)/σ}은 표준정규분포 N(0, 1)을 따른다.',
          answer: true,
          reason: '표준화하면 평균이 다른 정규분포의 확률을 표준정규분포표로 구할 수 있어요.',
          misconceptionTag: 'h3_stat_ox_standardize',
        ),
        ElemConceptOxItem(
          statement: '정규분포 N(m, σ²)의 그래프는 직선 x = 0에 대하여 대칭이다.',
          answer: false,
          reason: '정규분포의 그래프는 평균인 직선 x = m에 대하여 대칭이에요.',
          misconceptionTag: 'h3_stat_ox_symmetry_axis',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '정규분포에서 확률 조건이 두 개 주어지면, x = m + zσ 꼴의 식을 두 개 세워 m과 σ를 구할 수 있다.',
          answer: true,
          reason: '각 확률에 대응하는 z를 표에서 찾아 식을 세우고 연립해요.',
          misconceptionTag: 'h3_stat_ox_two_conditions',
        ),
        ElemConceptOxItem(
          statement: '표준정규분포에서 어떤 값 이하의 누적 확률이 0.5보다 작으면, 그 값에 대응하는 z는 양수이다.',
          answer: false,
          reason: '평균 0보다 왼쪽이면 누적 확률이 0.5보다 작으므로 z는 음수예요.',
          misconceptionTag: 'h3_stat_ox_negative_z',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '정규분포에서 P(X ≥ m + σ) = P(Z ≥ 1)이다.',
          answer: true,
          reason: '평균에서 표준편차만큼 떨어진 값이므로 표준화하면 z = 1이에요.',
          misconceptionTag: 'h3_stat_ox_tail',
        ),
        ElemConceptOxItem(
          statement: '정규분포에서 평균보다 큰 값 이상일 확률은 그 값 자체만으로 정해지고, 표준편차와는 관계없다.',
          answer: false,
          reason: '평균에서 표준편차의 몇 배만큼 떨어졌는지가 확률을 정해요.',
          misconceptionTag: 'h3_stat_ox_tail_value',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '모평균이 m, 모표준편차가 σ인 모집단에서 크기 n인 표본을 임의추출할 때, 표본평균의 표준편차는 {σ/√{n}}이다.',
          answer: true,
          reason: '표본평균의 분산은 {σ²/n}이므로 표준편차는 {σ/√{n}}이에요.',
          misconceptionTag: 'h3_stat_ox_sample_mean_sd',
        ),
        ElemConceptOxItem(
          statement: '표본의 크기 n이 커지면 표본평균의 표준편차도 커진다.',
          answer: false,
          reason: '표본이 커질수록 표본평균은 모평균 가까이에 모여 표준편차가 작아져요.',
          misconceptionTag: 'h3_stat_ox_sample_size_sd',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '모표준편차가 σ일 때, 모평균에 대한 신뢰구간의 길이는 신뢰도가 같을 때 표본의 크기가 커지면 짧아진다.',
          answer: true,
          reason: '신뢰구간의 길이는 2k{σ/√{n}}이므로 n이 커지면 짧아져요.',
          misconceptionTag: 'h3_stat_ox_interval_length',
        ),
        ElemConceptOxItem(
          statement: '같은 표본에서 신뢰도를 95%에서 99%로 높이면 신뢰구간의 길이는 짧아진다.',
          answer: false,
          reason: '신뢰도를 높이면 k가 1.96에서 2.58로 커져 신뢰구간이 길어져요.',
          misconceptionTag: 'h3_stat_ox_confidence_length',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '표본의 크기를 4배로 하면, 같은 신뢰도에서 신뢰구간의 길이는 {1/2}배가 된다.',
          answer: true,
          reason: '길이는 √{n}에 반비례하므로, n이 4배이면 √{n}은 2배가 되어 길이는 절반이 돼요.',
          misconceptionTag: 'h3_stat_ox_length_ratio',
        ),
        ElemConceptOxItem(
          statement: '표본의 크기를 4배로 하면 신뢰구간의 길이는 {1/4}배가 된다.',
          answer: false,
          reason: '길이는 n이 아니라 √{n}에 반비례하므로 {1/2}배가 돼요.',
          misconceptionTag: 'h3_stat_ox_length_quarter',
        ),
      ],
    },
    5: {
      0: [
        ElemConceptOxItem(
          statement: '정규분포의 확률밀도함수 f(x)에 대하여 f(a) = f(b)이고 a ≠ b이면, 평균 m = {(a + b)/2}이다.',
          answer: true,
          reason: '그래프가 직선 x = m에 대하여 대칭이므로, 함숫값이 같은 두 점은 평균에서 같은 거리만큼 떨어져 있어요.',
          misconceptionTag: 'h3_stat_ox_symmetry_mean',
        ),
        ElemConceptOxItem(
          statement: '정규분포의 확률밀도함수 f(x)에 대하여 f(a) = f(b)이면 a = b이다.',
          answer: false,
          reason: '평균을 중심으로 대칭인 반대쪽 점에서도 함숫값이 같을 수 있어요.',
          misconceptionTag: 'h3_stat_ox_same_density',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '서로 다른 두 정규분포의 확률을 비교할 때는, 각각 표준화한 z의 값으로 비교한다.',
          answer: true,
          reason: '평균과 표준편차가 다르면 원래 값의 크기만으로는 확률을 비교할 수 없어요.',
          misconceptionTag: 'h3_stat_ox_compare_z',
        ),
        ElemConceptOxItem(
          statement: '두 정규분포에서 기준값 이상일 확률은, 기준값이 더 큰 쪽이 더 크다.',
          answer: false,
          reason: '기준값이 커도 평균에서 표준편차 몇 개만큼 떨어졌는지에 따라 확률이 더 클 수도 있어요.',
          misconceptionTag: 'h3_stat_ox_compare_value',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '신뢰구간의 길이가 L 이하가 되게 하는 표본의 크기는 2k{σ/√{n}} ≤ L을 풀어 구한다.',
          answer: true,
          reason: '√{n}에 대하여 푼 뒤 제곱하고, 부등호 방향을 확인해 최소의 자연수를 골라요.',
          misconceptionTag: 'h3_stat_ox_min_sample',
        ),
        ElemConceptOxItem(
          statement: '신뢰구간의 길이 조건에서 구한 n이 정수가 아니면, 조건을 만족하는 가장 작은 자연수는 그 값을 버린 정수이다.',
          answer: false,
          reason: '버린 값은 조건을 만족하지 못할 수 있으므로, 조건을 만족하는 쪽으로 올려야 해요.',
          misconceptionTag: 'h3_stat_ox_round_down',
        ),
      ],
      3: [
        ElemConceptOxItem(
          statement: '신뢰구간의 길이가 L 이하라는 조건은, 신뢰구간의 반 길이가 {L/2} 이하라는 조건과 같다.',
          answer: true,
          reason: '양쪽을 2로 나누면 같은 부등식이 돼요.',
          misconceptionTag: 'h3_stat_ox_half_length',
        ),
        ElemConceptOxItem(
          statement: '표본의 크기를 구할 때, 신뢰구간의 반 길이를 전체 길이 L과 비교해도 같은 결과가 나온다.',
          answer: false,
          reason: '반 길이는 {L/2}와 비교해야 해요. 전체 길이 L과 비교하면 조건이 달라져요.',
          misconceptionTag: 'h3_stat_ox_half_vs_full',
        ),
      ],
      4: [
        ElemConceptOxItem(
          statement: '정규분포를 따르는 확률변수의 그래프는 평균을 중심으로 좌우 대칭이다.',
          answer: true,
          reason: '대칭성을 이용하면 평균의 양쪽에서 같은 거리만큼 떨어진 구간의 확률이 같아요.',
          misconceptionTag: 'h3_stat_ox_two_normal_symmetry',
        ),
        ElemConceptOxItem(
          statement: '평균이 서로 다른 두 정규분포에서는, 표준편차가 같아도 같은 z에 대응하는 확률이 서로 다르다.',
          answer: false,
          reason: '표준화한 z가 같으면 평균과 관계없이 표준정규분포의 같은 확률이 돼요.',
          misconceptionTag: 'h3_stat_ox_same_z',
        ),
      ],
    },
  },
  'h3-vec': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '두 벡터의 합과 실수배는 대응하는 성분끼리 계산한다.',
          answer: true,
          reason: '성분이 주어지면 합·차·실수배는 성분별로 계산하고, 크기는 성분의 제곱의 합의 제곱근으로 구해요.',
          misconceptionTag: 'h3_vec_ox_components',
        ),
        ElemConceptOxItem(
          statement: '두 점 A, B에 대하여 벡터 AB⃗는 (A의 위치벡터) − (B의 위치벡터)이다.',
          answer: false,
          reason: 'AB⃗는 시점이 A, 종점이 B이므로 (B의 위치벡터) − (A의 위치벡터)예요.',
          misconceptionTag: 'h3_vec_ox_direction',
        ),
        ElemConceptOxItem(
          statement: '영벡터가 아닌 두 벡터가 평행하면, 한 벡터는 다른 벡터의 실수배이다.',
          answer: true,
          reason: '평행한 두 벡터는 방향이 같거나 반대이고, 크기의 비율만큼 실수배 관계예요.',
          misconceptionTag: 'h3_vec_ox_parallel',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '평행사변형 ABCD에서 AC⃗ = AB⃗ + AD⃗이다.',
          answer: true,
          reason: '평행사변형의 대각선 AC는 이웃한 두 변의 벡터를 더한 것과 같아요.',
          misconceptionTag: 'h3_vec_ox_diagonal_sum',
        ),
        ElemConceptOxItem(
          statement: '평행사변형 ABCD에서 BD⃗ = AB⃗ + AD⃗이다.',
          answer: false,
          reason: 'BD⃗ = AD⃗ − AB⃗예요. 두 변의 합은 다른 대각선 AC⃗예요.',
          misconceptionTag: 'h3_vec_ox_diagonal_diff',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '|a⃗ + b⃗|² = |a⃗|² + 2a⃗ · b⃗ + |b⃗|²이다.',
          answer: true,
          reason: '벡터의 크기의 제곱은 자기 자신과의 내적이므로, 전개하면 내적 항이 나와요.',
          misconceptionTag: 'h3_vec_ox_magnitude_square',
        ),
        ElemConceptOxItem(
          statement: '|a⃗ + b⃗| = |a⃗| + |b⃗|이다.',
          answer: false,
          reason: '두 벡터의 방향이 같지 않으면 합의 크기는 크기의 합보다 작아요.',
          misconceptionTag: 'h3_vec_ox_magnitude_sum',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '|a⃗|, |b⃗|, a⃗ · b⃗를 알면 |a⃗ + b⃗|를 구할 수 있다.',
          answer: true,
          reason: '|a⃗ + b⃗|² = |a⃗|² + 2a⃗ · b⃗ + |b⃗|²에 대입하면 돼요.',
          misconceptionTag: 'h3_vec_ox_dot_magnitude',
        ),
        ElemConceptOxItem(
          statement: '영벡터가 아닌 두 벡터의 내적이 0이면 두 벡터는 서로 평행하다.',
          answer: false,
          reason: '내적이 0이면 두 벡터는 서로 수직이에요. 평행하면 내적의 절댓값이 두 크기의 곱과 같아요.',
          misconceptionTag: 'h3_vec_ox_dot_zero',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '두 벡터 AB⃗와 BC⃗가 이루는 각은 삼각형의 내각 ∠ABC가 아니라 그 보각이다.',
          answer: true,
          reason: '벡터가 이루는 각은 두 벡터의 시점을 한 점에 맞추어 재요. AB⃗의 시점을 B로 옮기면 ∠ABC의 보각이 돼요.',
          misconceptionTag: 'h3_vec_ox_angle_supplement',
        ),
        ElemConceptOxItem(
          statement: '두 벡터 AB⃗와 BC⃗가 이루는 각은 ∠ABC와 같다.',
          answer: false,
          reason: 'AB⃗는 B에서 나가는 방향이 아니라 B로 들어오는 방향이므로, 이루는 각은 ∠ABC의 보각이에요.',
          misconceptionTag: 'h3_vec_ox_angle_interior',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '서로 수직인 두 벡터로 다른 벡터를 분해하면, 내적을 계산할 때 수직인 벡터끼리의 내적 항은 0이 된다.',
          answer: true,
          reason: '수직인 두 벡터의 내적은 0이므로 계산이 줄어요.',
          misconceptionTag: 'h3_vec_ox_decompose',
        ),
        ElemConceptOxItem(
          statement: '벡터의 내적은 성분을 쓰지 않고는 구할 수 없다.',
          answer: false,
          reason: '두 벡터의 크기와 이루는 각을 알면 |a⃗||b⃗|cos θ로 구할 수 있어요.',
          misconceptionTag: 'h3_vec_ox_dot_without_components',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '직선 ax + by + c = 0의 법선벡터는 (a, b)이다.',
          answer: true,
          reason: '방향벡터는 (b, −a)로 잡을 수 있고, 법선벡터와 방향벡터의 내적은 0이에요.',
          misconceptionTag: 'h3_vec_ox_normal',
        ),
        ElemConceptOxItem(
          statement: '직선 ax + by + c = 0의 방향벡터는 (a, b)이다.',
          answer: false,
          reason: '(a, b)는 직선에 수직인 법선벡터예요. 방향벡터는 (b, −a)처럼 잡을 수 있어요.',
          misconceptionTag: 'h3_vec_ox_direction_vector',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '선분 AB의 중점을 M이라 하면 PA⃗ + PB⃗ = 2PM⃗이다.',
          answer: true,
          reason: '중점의 위치벡터는 두 끝점의 위치벡터의 평균이므로, 시점을 P로 두면 이 관계가 나와요.',
          misconceptionTag: 'h3_vec_ox_midpoint_sum',
        ),
        ElemConceptOxItem(
          statement: 'PA⃗ · PB⃗ = 0을 만족하는 점 P의 자취는 선분 AB를 지름으로 하는 원이다.',
          answer: true,
          reason: 'P가 A나 B이면 영벡터와의 내적이 0이고, 그 밖의 점에서는 ∠APB = 90°이므로 지름에 대한 원주각이 직각인 점의 자취, 곧 선분 AB를 지름으로 하는 원이 돼요.',
          misconceptionTag: 'h3_vec_ox_diameter_circle',
        ),
        ElemConceptOxItem(
          statement: 'PA⃗ + PB⃗ = 0을 만족하는 점 P의 자취는 선분 AB를 지름으로 하는 원이다.',
          answer: false,
          reason: 'PA⃗ + PB⃗ = 2PM⃗ = 0이면 P는 선분 AB의 중점 하나예요. 원이 되는 것은 내적 조건 PA⃗ · PB⃗ = 0일 때예요.',
          misconceptionTag: 'h3_vec_ox_sum_zero',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '두 직선이 이루는 각은 두 직선의 법선벡터끼리의 각이나 방향벡터끼리의 각으로 구할 수 있다.',
          answer: true,
          reason: '둘 다 법선벡터이거나 둘 다 방향벡터이면, 그 두 벡터가 이루는 각이 두 직선이 이루는 각과 같아요.',
          misconceptionTag: 'h3_vec_ox_line_angle',
        ),
        ElemConceptOxItem(
          statement: '두 직선이 이루는 각은 한 직선의 법선벡터와 다른 직선의 방향벡터가 이루는 각과 같다.',
          answer: false,
          reason: '법선벡터와 방향벡터를 섞으면 두 직선이 이루는 각의 여각이 나와요.',
          misconceptionTag: 'h3_vec_ox_mixed_vectors',
        ),
      ],
    },
  },
  'h3-space': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '공간에서 한 평면 위에 있지 않은 서로 다른 두 직선은 꼬인 위치에 있다.',
          answer: true,
          reason: '한 평면 위에 있으면 평행하거나 만나고, 한 평면 위에 없으면 꼬인 위치예요.',
          misconceptionTag: 'h3_space_ox_skew',
        ),
        ElemConceptOxItem(
          statement: '공간에서 만나지 않는 서로 다른 두 직선은 평행하다.',
          answer: false,
          reason: '만나지 않으면서 평행하지도 않은 꼬인 위치의 두 직선이 있어요.',
          misconceptionTag: 'h3_space_ox_not_parallel',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '(a + b + c)² = a² + b² + c² + 2(ab + bc + ca)이다.',
          answer: true,
          reason: '세 수의 합의 제곱을 전개하면 제곱의 합과 두 배의 쌍곱의 합이 나와요. 직육면체의 대각선과 겉넓이를 연결할 때 써요.',
          misconceptionTag: 'h3_space_ox_square_expansion',
        ),
        ElemConceptOxItem(
          statement: '직육면체의 대각선의 길이는 세 모서리의 길이의 합이다.',
          answer: false,
          reason: '대각선의 길이는 세 모서리 길이의 제곱의 합의 제곱근이에요.',
          misconceptionTag: 'h3_space_ox_diagonal_sum',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '가로, 세로, 높이가 각각 a, b, c인 직육면체의 대각선의 길이는 √{a² + b² + c²}이다.',
          answer: true,
          reason: '밑면의 대각선에 피타고라스 정리를 한 번 쓰고, 높이와 함께 다시 쓰면 나와요.',
          misconceptionTag: 'h3_space_ox_cuboid_diagonal',
        ),
        ElemConceptOxItem(
          statement: '직육면체의 대각선의 길이는 √{a² + b²} + c이다.',
          answer: false,
          reason: '높이는 제곱해서 더한 뒤 제곱근을 취해요. 제곱근 밖에서 더하지 않아요.',
          misconceptionTag: 'h3_space_ox_height_outside',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '평면 α 밖의 점 P에서 α에 내린 수선의 발을 O, O에서 α 위의 직선 l에 내린 수선의 발을 H라 하면, PH ⊥ l이다.',
          answer: true,
          reason: '삼수선의 정리예요. 세 수선 관계 중 두 가지가 성립하면 나머지 하나도 성립해요.',
          misconceptionTag: 'h3_space_ox_three_perpendiculars',
        ),
        ElemConceptOxItem(
          statement: '삼수선의 정리에서 점 H는 직선 l 위에 있지 않아도 된다.',
          answer: false,
          reason: 'H는 O에서 직선 l에 내린 수선의 발이므로 직선 l 위에 있어요.',
          misconceptionTag: 'h3_space_ox_foot_on_line',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '한 점 O에서 나가는 세 모서리 OA, OB, OC가 서로 수직이면, 삼각형 ABC의 넓이의 제곱은 나머지 세 면의 넓이의 제곱의 합과 같다.',
          answer: true,
          reason: '공간에서의 피타고라스 정리와 같은 관계예요.',
          misconceptionTag: 'h3_space_ox_area_square_sum',
        ),
        ElemConceptOxItem(
          statement: '한 점 O에서 나가는 세 모서리가 서로 수직이면, 삼각형 ABC의 넓이는 나머지 세 면의 넓이의 합과 같다.',
          answer: false,
          reason: '넓이가 아니라 넓이의 제곱끼리 더하는 관계예요.',
          misconceptionTag: 'h3_space_ox_area_sum',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '두 평면이 이루는 각은, 교선 위의 한 점에서 두 평면 안에 각각 교선에 수직인 직선을 그어 그 두 직선이 이루는 각으로 잰다.',
          answer: true,
          reason: '이면각은 교선에 수직인 평면으로 잘랐을 때 생기는 두 직선 사이의 각이에요.',
          misconceptionTag: 'h3_space_ox_dihedral',
        ),
        ElemConceptOxItem(
          statement: '평면 위의 도형을 다른 평면에 정사영한 넓이를 원래 넓이로 나눈 값은, 두 평면이 이루는 각 θ에 대하여 sin θ이다.',
          answer: false,
          reason: '정사영한 넓이는 원래 넓이에 cos θ를 곱한 값이에요.',
          misconceptionTag: 'h3_space_ox_projection_cos',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: 'x² + y² + z² + Ax + By + Cz + D = 0이 구를 나타내면, 중심은 (−{A/2}, −{B/2}, −{C/2})이다.',
          answer: true,
          reason: '완전제곱식으로 고치면 중심의 좌표는 각 일차항 계수의 절반에 음의 부호를 붙인 값이에요.',
          misconceptionTag: 'h3_space_ox_sphere_center',
        ),
        ElemConceptOxItem(
          statement: '구가 평면에 접할 조건은 구의 중심과 평면 사이의 거리가 반지름보다 큰 것이다.',
          answer: false,
          reason: '접할 때는 중심과 평면 사이의 거리가 반지름과 같아요. 거리가 반지름보다 크면 만나지 않아요.',
          misconceptionTag: 'h3_space_ox_sphere_tangent',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '세 좌표평면에 모두 접하고 제1팔분공간에 중심이 있는 구는, 중심을 (t, t, t), 반지름을 t로 놓을 수 있다.',
          answer: true,
          reason: '각 좌표평면까지의 거리가 반지름과 같아야 하므로, 중심의 세 좌표의 절댓값이 반지름과 같아요.',
          misconceptionTag: 'h3_space_ox_three_planes',
        ),
        ElemConceptOxItem(
          statement: '세 좌표평면에 접하는 구의 중심은 어느 팔분공간에 있어도 좌표가 모두 양수이다.',
          answer: false,
          reason: '중심의 좌표의 부호는 중심이 있는 팔분공간에 따라 달라지고, 절댓값이 반지름과 같아요.',
          misconceptionTag: 'h3_space_ox_octant_sign',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '반지름이 r인 구를 중심에서 거리 d (d < r)인 평면으로 자른 단면인 원의 반지름은 √{r² − d²}이다.',
          answer: true,
          reason: '구의 중심, 단면의 중심, 단면의 둘레 위의 점이 직각삼각형을 이루므로 피타고라스 정리를 써요.',
          misconceptionTag: 'h3_space_ox_section_radius',
        ),
        ElemConceptOxItem(
          statement: '구의 단면인 원의 반지름은 구의 중심에서 평면까지의 거리 d와 같다.',
          answer: false,
          reason: '단면의 반지름은 √{r² − d²}이고, d가 커질수록 작아져요.',
          misconceptionTag: 'h3_space_ox_section_d',
        ),
      ],
    },
  },
  'h3-integ2': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '구한 부정적분의 결과가 맞는지는, 그 결과를 미분해서 적분 안의 식이 나오는지로 확인할 수 있다.',
          answer: true,
          reason: '적분은 미분의 역과정이므로, 미분해서 원래 식이 나오면 맞아요.',
          misconceptionTag: 'h3_integ2_ox_check_derivative',
        ),
        ElemConceptOxItem(
          statement: '부정적분의 결과에는 적분상수를 붙이지 않아도 된다.',
          answer: false,
          reason: '상수함수의 도함수는 0이므로, 부정적분에는 임의의 상수 C를 더해요.',
          misconceptionTag: 'h3_integ2_ox_constant',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '위끝과 아래끝이 모두 상수인 정적분의 값은 상수이다.',
          answer: true,
          reason: '적분 변수와 관계없는 값이므로 하나의 상수로 놓고 조건을 이용해 구할 수 있어요.',
          misconceptionTag: 'h3_integ2_ox_definite_constant',
        ),
        ElemConceptOxItem(
          statement: '∫_{0}{1} f(t) dt는 t에 따라 값이 변하는 함수이다.',
          answer: false,
          reason: 't는 적분 변수이고 위끝과 아래끝이 상수이므로, 정적분의 값은 하나의 상수예요.',
          misconceptionTag: 'h3_integ2_ox_variable',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '∫ x eˣ dx는 부분적분으로 구할 수 있다.',
          answer: true,
          reason: '다항식과 지수함수의 곱이므로, 다항식을 미분하고 지수함수를 적분하는 부분적분이 알맞아요.',
          misconceptionTag: 'h3_integ2_ox_integration_by_parts',
        ),
        ElemConceptOxItem(
          statement: '두 함수의 곱의 적분은 각 함수의 적분의 곱과 같다.',
          answer: false,
          reason: '곱의 적분은 각각의 적분을 곱해서 구하지 않아요. 부분적분이나 치환을 써요.',
          misconceptionTag: 'h3_integ2_ox_product_integral',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '적분 안의 식에 어떤 식과 그 식의 도함수가 함께 있으면 치환적분을 생각하기 좋다.',
          answer: true,
          reason: '안쪽 식의 도함수가 곁에 있으면 안쪽 식을 새로운 변수로 놓아 적분할 수 있어요.',
          misconceptionTag: 'h3_integ2_ox_substitution',
        ),
        ElemConceptOxItem(
          statement: '서로 다른 종류의 함수의 곱의 적분에는 부분적분을 쓰지 않는다.',
          answer: false,
          reason: '다항식과 지수함수, 다항식과 로그함수처럼 다른 종류의 함수의 곱은 부분적분으로 구하는 경우가 많아요.',
          misconceptionTag: 'h3_integ2_ox_parts_choice',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: 'F(x) = ∫_{a}{x} f(t) dt이면 F′(x) = f(x)이다.',
          answer: true,
          reason: '정적분으로 정의된 함수의 도함수는 위끝에 넣은 피적분함수예요. 이것으로 증가·감소와 극값을 찾아요.',
          misconceptionTag: 'h3_integ2_ox_derivative',
        ),
        ElemConceptOxItem(
          statement: 'F(x) = ∫_{a}{x} f(t) dt이면 F(a) = f(a)이다.',
          answer: false,
          reason: '위끝과 아래끝이 같으면 F(a) = 0이에요.',
          misconceptionTag: 'h3_integ2_ox_lower_value',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '구분구적법은 도형을 잘게 나눈 넓이의 합의 극한으로 넓이를 구하는 방법이다.',
          answer: true,
          reason: '나누는 개수를 한없이 늘리면 그 합이 정적분의 값에 가까워져요.',
          misconceptionTag: 'h3_integ2_ox_riemann',
        ),
        ElemConceptOxItem(
          statement: '구분구적법으로 구한 극한은 정적분으로 나타낼 수 없다.',
          answer: false,
          reason: '구분구적법의 극한은 정적분의 정의와 같아서 정적분으로 나타낼 수 있어요.',
          misconceptionTag: 'h3_integ2_ox_riemann_integral',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '곡선 y = f(x)와 x축 사이의 넓이는 ∫ |f(x)| dx로 구한다.',
          answer: true,
          reason: '넓이는 음수가 아니므로, x축 아래쪽 부분도 양수로 더해요.',
          misconceptionTag: 'h3_integ2_ox_area_abs',
        ),
        ElemConceptOxItem(
          statement: '수직선 위를 움직이는 점의 움직인 거리는 속도의 정적분 ∫ v(t) dt와 같다.',
          answer: false,
          reason: '속도의 정적분은 위치의 변화량이에요. 움직인 거리는 속도의 절댓값을 적분한 ∫ |v(t)| dt예요.',
          misconceptionTag: 'h3_integ2_ox_distance',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '곡선과 접선 사이의 넓이는, 접선과 직선으로 둘러싸인 도형의 넓이에서 곡선 아래의 넓이를 빼서 구할 수 있다.',
          answer: true,
          reason: '삼각형이나 사다리꼴의 넓이를 먼저 구하고, 곡선과 축 사이의 넓이를 빼면 돼요.',
          misconceptionTag: 'h3_integ2_ox_tangent_area',
        ),
        ElemConceptOxItem(
          statement: '곡선과 접선 사이의 넓이는 곡선의 정적분 값과 같다.',
          answer: false,
          reason: '곡선의 정적분은 곡선과 축 사이의 넓이에 해당하므로, 접선과의 사이 넓이와는 달라요.',
          misconceptionTag: 'h3_integ2_ox_curve_integral',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '점이 움직인 거리는 속도의 절댓값을 적분해서 구한다.',
          answer: true,
          reason: '방향이 바뀌어도 움직인 거리는 더해지므로 절댓값을 적분해요.',
          misconceptionTag: 'h3_integ2_ox_distance_abs',
        ),
        ElemConceptOxItem(
          statement: '속도의 부호가 도중에 바뀌어도, 속도의 정적분은 움직인 거리와 같다.',
          answer: false,
          reason: '속도의 부호가 바뀌면 위치의 변화량에서 되돌아온 만큼 상쇄되므로, 움직인 거리와 달라져요.',
          misconceptionTag: 'h3_integ2_ox_velocity_sign',
        ),
      ],
    },
  },
  'h3-conic': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '타원에서 두 초점 사이의 거리를 정하는 c는, 분모가 큰 쪽의 값을 a²이라 할 때 c² = a² − b²을 만족한다.',
          answer: true,
          reason: '타원은 큰 분모가 a²이고, 초점과 장축은 큰 분모 쪽 축 위에 있어요.',
          misconceptionTag: 'h3_conic_ox_ellipse_c',
        ),
        ElemConceptOxItem(
          statement: '타원 {x²/a²} + {y²/b²} = 1에서 a² < b²이면, 초점은 x축 위에 있다.',
          answer: false,
          reason: '초점은 분모가 큰 쪽의 축 위에 있으므로, b²이 더 크면 y축 위에 있어요.',
          misconceptionTag: 'h3_conic_ox_focus_axis',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '초점을 함께 쓰는 두 곡선에서는, 한 곡선에서 초점의 좌표를 구해 다른 곡선의 상수를 정할 수 있다.',
          answer: true,
          reason: '초점이 같다는 조건으로 두 곡선의 식을 연결해요.',
          misconceptionTag: 'h3_conic_ox_shared_focus',
        ),
        ElemConceptOxItem(
          statement: '포물선 위의 점에서 초점까지의 거리는 그 점에서 준선까지의 거리와 다르다.',
          answer: false,
          reason: '포물선의 정의에 따라 두 거리는 같아요.',
          misconceptionTag: 'h3_conic_ox_parabola_definition',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '포물선 위의 점에서 초점까지의 거리는 그 점에서 준선까지의 거리와 같다.',
          answer: true,
          reason: '포물선의 정의예요. 초점까지의 거리를 준선까지의 거리로 바꾸어 계산할 수 있어요.',
          misconceptionTag: 'h3_conic_ox_focus_directrix',
        ),
        ElemConceptOxItem(
          statement: '포물선 위의 점에서 초점까지의 거리는, 그 점에서 꼭짓점까지의 거리와 같다.',
          answer: false,
          reason: '정의에서 비교하는 대상은 꼭짓점이 아니라 준선이에요.',
          misconceptionTag: 'h3_conic_ox_vertex_distance',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '쌍곡선 위의 점에서 두 초점까지의 거리의 차는 일정하다.',
          answer: true,
          reason: '쌍곡선의 정의이고, 그 일정한 값은 주축의 길이 2a예요.',
          misconceptionTag: 'h3_conic_ox_hyperbola_difference',
        ),
        ElemConceptOxItem(
          statement: '쌍곡선에서 c² = a² − b²이다.',
          answer: false,
          reason: '쌍곡선에서는 c² = a² + b²이에요. c² = a² − b²은 타원의 관계예요.',
          misconceptionTag: 'h3_conic_ox_hyperbola_c',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '타원 위의 점 P와 두 초점을 이은 두 선분이 서로 수직이면, 두 거리의 제곱의 합은 두 초점 사이 거리의 제곱과 같다.',
          answer: true,
          reason: '직각삼각형이 되므로 피타고라스 정리를 쓰고, 두 거리의 합은 2a라는 정의와 함께 풀어요.',
          misconceptionTag: 'h3_conic_ox_right_angle',
        ),
        ElemConceptOxItem(
          statement: '타원 위의 점에서 두 초점까지의 거리의 차는 일정하다.',
          answer: false,
          reason: '타원은 두 초점까지의 거리의 합이 일정해요. 거리의 차가 일정한 것은 쌍곡선이에요.',
          misconceptionTag: 'h3_conic_ox_ellipse_sum',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '타원 위의 점과 두 초점이 이루는 삼각형에서, 그 점에서의 각이 직각이면 삼각형의 넓이를 두 거리의 곱의 절반으로 구할 수 있다.',
          answer: true,
          reason: '직각을 낀 두 변이 두 초점을 향한 선분이므로, 그 곱의 절반이 넓이예요.',
          misconceptionTag: 'h3_conic_ox_triangle_area',
        ),
        ElemConceptOxItem(
          statement: '쌍곡선에서는 두 초점까지의 거리의 합이 일정하므로, 직각 조건과 함께 쓸 수 없다.',
          answer: false,
          reason: '쌍곡선에서 일정한 것은 거리의 차예요. 거리의 차와 직각 조건을 함께 쓸 수 있어요.',
          misconceptionTag: 'h3_conic_ox_hyperbola_sum_wrong',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '곡선 위의 점에서의 접선의 방정식은, 곡선의 식에서 x²을 x₁x로, y²을 y₁y로 바꾸어 구할 수 있다.',
          answer: true,
          reason: '접점이 곡선 위에 있을 때 쓰는 방법이에요.',
          misconceptionTag: 'h3_conic_ox_tangent_on_curve',
        ),
        ElemConceptOxItem(
          statement: '곡선 밖의 점에서 그은 접선도, 그 밖의 점의 좌표를 접점 공식에 그대로 넣어 구한다.',
          answer: false,
          reason: '접점 공식은 점이 곡선 위에 있을 때 접선이 돼요. 밖의 점이면 기울기 m인 직선을 세워 그 점을 지나는 조건을 써요.',
          misconceptionTag: 'h3_conic_ox_external_point',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '곡선 밖의 점에서 그은 접선은, 그 점을 지나고 곡선과 한 점에서 만나는 직선 중 y축에 평행한 것이 있는지 따로 확인한다.',
          answer: true,
          reason: 'y축에 평행한 직선은 기울기 m으로 나타낼 수 없어서, 기울기로 놓으면 놓칠 수 있어요.',
          misconceptionTag: 'h3_conic_ox_vertical_line',
        ),
        ElemConceptOxItem(
          statement: '곡선 밖의 점에서 곡선에 그은 접선은 하나뿐이다.',
          answer: false,
          reason: '곡선 밖의 점에서는 접선을 두 개 그을 수 있어요.',
          misconceptionTag: 'h3_conic_ox_two_tangents',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '타원 {x²/a²} + {y²/b²} = 1에 접하고 기울기가 m인 접선은 y = mx ± √{a²m² + b²}이다.',
          answer: true,
          reason: '기울기가 주어진 접선의 공식이에요. 공식이 헷갈리면 직선을 대입한 이차방정식의 판별식이 0인 조건으로 확인할 수 있어요.',
          misconceptionTag: 'h3_conic_ox_slope_tangent',
        ),
        ElemConceptOxItem(
          statement: '직선이 이차곡선에 접할 조건은, 직선을 대입한 방정식의 판별식이 0보다 큰 것이다.',
          answer: false,
          reason: '한 점에서 접하려면 중근을 가져야 하므로 판별식이 0이에요.',
          misconceptionTag: 'h3_conic_ox_discriminant',
        ),
      ],
    },
  },
  'h3-seqlim': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '두 수열이 각각 수렴할 때, 두 수열의 합의 극한은 각 극한의 합과 같다.',
          answer: true,
          reason: '극한의 성질은 각 수열이 수렴할 때 합·차·곱·몫에 쓸 수 있어요.',
          misconceptionTag: 'h3_seqlim_ox_limit_laws',
        ),
        ElemConceptOxItem(
          statement: '수열 {aₙ + bₙ}이 수렴하면 수열 {aₙ}과 {bₙ}도 각각 수렴한다.',
          answer: false,
          reason: 'aₙ = n, bₙ = −n이면 합은 0으로 수렴하지만 각각은 수렴하지 않아요.',
          misconceptionTag: 'h3_seqlim_ox_sum_converse',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: 'lim {aₙ/n}의 값이 주어진 식은, 분자와 분모를 n으로 나누어 aₙ/n의 식으로 바꾸면 극한을 구할 수 있다.',
          answer: true,
          reason: 'aₙ/n을 하나의 덩어리로 보면 주어진 극한값을 대입할 수 있어요.',
          misconceptionTag: 'h3_seqlim_ox_divide_n',
        ),
        ElemConceptOxItem(
          statement: 'lim {aₙ/n} = 2이면 aₙ = 2n이다.',
          answer: false,
          reason: 'aₙ/n이 2에 가까워진다는 뜻이지, aₙ이 정확히 2n이라는 뜻은 아니에요.',
          misconceptionTag: 'h3_seqlim_ox_exact_multiple',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '근호가 들어 있는 두 식의 차의 극한은, 유리화를 이용해 구할 수 있다.',
          answer: true,
          reason: '합의 꼴을 곱하고 나누면 근호의 차가 없어져 극한을 구할 수 있어요.',
          misconceptionTag: 'h3_seqlim_ox_rationalize',
        ),
        ElemConceptOxItem(
          statement: '√{n² + an}과 n은 둘 다 한없이 커지므로, 그 차의 극한은 0이다.',
          answer: false,
          reason: '한없이 커지는 두 양의 차는 0이 아닐 수 있어요. 예를 들어 lim (√{n² + an} − n) = {a/2}예요.',
          misconceptionTag: 'h3_seqlim_ox_infinity_difference',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '등비수열 {rⁿ}이 수렴하려면 −1 < r ≤ 1이어야 한다.',
          answer: true,
          reason: 'r = 1이면 1로 수렴하고, r = −1이면 진동해요. 급수 ∑ rⁿ은 −1 < r < 1에서 수렴해요.',
          misconceptionTag: 'h3_seqlim_ox_geometric_sequence',
        ),
        ElemConceptOxItem(
          statement: '등비급수 ∑ rⁿ이 수렴하는 r의 범위는 등비수열 {rⁿ}이 수렴하는 r의 범위와 같다.',
          answer: false,
          reason: 'r = 1이면 수열은 수렴하지만 급수는 발산해요. 급수는 −1 < r < 1에서 수렴해요.',
          misconceptionTag: 'h3_seqlim_ox_geometric_series',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '|x| < 1이면 lim x^{2n} = 0이다.',
          answer: true,
          reason: '절댓값이 1보다 작은 수를 거듭 곱하면 0에 가까워져요.',
          misconceptionTag: 'h3_seqlim_ox_power_limit',
        ),
        ElemConceptOxItem(
          statement: 'x = −1이면 lim x^{2n} = −1이다.',
          answer: false,
          reason: '지수가 2n으로 짝수이므로 (−1)^{2n} = 1이에요.',
          misconceptionTag: 'h3_seqlim_ox_negative_one',
        ),
        ElemConceptOxItem(
          statement: 'x^{2n}이 들어 있는 극한은 |x| < 1, |x| > 1, x = ±1로 나누어 구한다.',
          answer: true,
          reason: '구간에 따라 x^{2n}의 극한이 달라지므로 경우를 나누어요.',
          misconceptionTag: 'h3_seqlim_ox_cases',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '부분분수로 나누어 이웃한 항이 지워지는 급수는, 남은 항을 보고 부분합을 구한 뒤 극한을 취한다.',
          answer: true,
          reason: '중간 항이 지워지고 앞뒤의 몇 항만 남는 것을 이용해요.',
          misconceptionTag: 'h3_seqlim_ox_telescoping',
        ),
        ElemConceptOxItem(
          statement: '급수의 합은 부분합을 구하지 않고 일반항의 극한만으로 정해진다.',
          answer: false,
          reason: '급수의 합은 부분합의 극한이에요. 일반항이 0으로 가도 급수가 수렴하지 않을 수 있어요.',
          misconceptionTag: 'h3_seqlim_ox_partial_sum',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: 'x^{2n}이 들어 있는 극한으로 정의된 함수는 |x| < 1, |x| > 1, x = 1, x = −1로 나누어 식을 먼저 구한다.',
          answer: true,
          reason: '식을 완성한 뒤 경계에서 좌극한, 우극한, 함숫값을 비교해 연속성을 판단해요.',
          misconceptionTag: 'h3_seqlim_ox_limit_function',
        ),
        ElemConceptOxItem(
          statement: 'x = 1에서의 함숫값은 |x| > 1일 때의 식에 x = 1을 넣어 구한다.',
          answer: false,
          reason: '경계의 함숫값은 원래 극한식에 x = 1을 직접 넣어 구해요.',
          misconceptionTag: 'h3_seqlim_ox_boundary_value',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '닮은 도형이 무한히 반복될 때, 넓이의 비는 닮음비의 제곱이다.',
          answer: true,
          reason: '넓이의 합을 등비급수로 구할 때 공비는 닮음비가 아니라 닮음비의 제곱이에요.',
          misconceptionTag: 'h3_seqlim_ox_area_ratio',
        ),
        ElemConceptOxItem(
          statement: '닮은 도형의 넓이의 합을 구할 때, 공비에 닮음비를 그대로 넣는다.',
          answer: false,
          reason: '닮음비를 그대로 넣으면 길이의 비를 쓰게 돼요. 넓이의 비는 닮음비의 제곱이에요.',
          misconceptionTag: 'h3_seqlim_ox_similarity_ratio',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '공이 높이 h에서 떨어져 일정한 비율로 튀어 오를 때, 처음 떨어지는 거리 h는 한 번만 움직이고, 그 뒤의 높이는 올라갈 때와 내려올 때 두 번씩 움직인다.',
          answer: true,
          reason: '그래서 전체 이동 거리는 처음 높이와 이후 높이의 합의 2배를 더해 구해요.',
          misconceptionTag: 'h3_seqlim_ox_bouncing',
        ),
        ElemConceptOxItem(
          statement: '공이 움직인 전체 거리는 처음 높이를 포함해 모든 높이를 2배 해서 더한다.',
          answer: false,
          reason: '처음 떨어지는 거리는 한 번뿐이므로 2배 하지 않아요.',
          misconceptionTag: 'h3_seqlim_ox_first_drop',
        ),
      ],
    },
  },
  'h3-diff2': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: 'lim_{t→0} {sin t/t} = 1이다. 단, t는 라디안이다.',
          answer: true,
          reason: '삼각함수의 극한의 기본 성질이에요. {eᵗ − 1/t}과 {ln(1 + t)/t}도 t → 0일 때 1이에요.',
          misconceptionTag: 'h3_diff2_ox_basic_limit',
        ),
        ElemConceptOxItem(
          statement: 'lim_{x→0} {sin ax/bx} = 1이다. 단, b ≠ 0이다.',
          answer: false,
          reason: '분자의 각과 분모를 맞추면 극한값은 {a/b}예요.',
          misconceptionTag: 'h3_diff2_ox_coefficient_ratio',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '분수식의 극한값이 존재하고 분모가 0으로 가면, 분자도 0으로 간다.',
          answer: true,
          reason: '분자가 0이 아닌 값으로 가면 분수식의 절댓값이 한없이 커져 극한값이 없어요.',
          misconceptionTag: 'h3_diff2_ox_numerator_zero',
        ),
        ElemConceptOxItem(
          statement: '분모가 0으로 가면 극한값은 존재하지 않는다.',
          answer: false,
          reason: '분자도 함께 0으로 가면 약분되어 극한값이 존재할 수 있어요.',
          misconceptionTag: 'h3_diff2_ox_denominator_zero',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'lim_{x→0} {sin ax/x} = a이다.',
          answer: true,
          reason: '{sin ax/ax} × a로 고치면 앞의 극한이 1이므로 극한값은 a예요.',
          misconceptionTag: 'h3_diff2_ox_sin_ax',
        ),
        ElemConceptOxItem(
          statement: 'lim_{x→0} {sin ax/x} = 1이다.',
          answer: false,
          reason: 'sin 안의 ax와 분모 x가 다르므로 극한값은 a예요.',
          misconceptionTag: 'h3_diff2_ox_sin_one',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: 'eˣ > 0이므로, (일차식) × eˣ 꼴의 도함수의 부호는 그 일차식의 부호와 같다.',
          answer: true,
          reason: 'eˣ은 모든 실수에서 양수이므로 곱의 부호는 일차식이 정해요.',
          misconceptionTag: 'h3_diff2_ox_exp_sign',
        ),
        ElemConceptOxItem(
          statement: 'eˣ은 x의 값에 따라 음수가 될 수 있다.',
          answer: false,
          reason: 'eˣ은 모든 실수 x에서 양수예요.',
          misconceptionTag: 'h3_diff2_ox_exp_positive',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '함수 f(x)의 역함수를 g(x)라 하고 f(t) = c이면, f′(t) ≠ 0일 때 g′(c) = {1/f′(t)}이다.',
          answer: true,
          reason: '역함수의 미분계수는 원래 함수의 미분계수의 역수예요. 먼저 f(t) = c인 t를 찾아요.',
          misconceptionTag: 'h3_diff2_ox_inverse_derivative',
        ),
        ElemConceptOxItem(
          statement: '역함수의 미분계수 g′(c)는 f′(c)의 역수이다.',
          answer: false,
          reason: 'f(t) = c인 t에서의 미분계수 f′(t)의 역수예요. c를 그대로 넣지 않아요.',
          misconceptionTag: 'h3_diff2_ox_inverse_input',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '곡선 밖의 점에서 그은 접선은 접점을 미지수로 놓고, 접선이 그 밖의 점을 지난다는 조건으로 구할 수 있다.',
          answer: true,
          reason: '접점에서의 접선의 방정식에 밖의 점의 좌표를 넣으면 접점에 대한 방정식이 돼요.',
          misconceptionTag: 'h3_diff2_ox_external_tangent',
        ),
        ElemConceptOxItem(
          statement: '곡선 밖의 점에서 그은 접선의 기울기는, 그 밖의 점에서의 미분계수와 같다.',
          answer: false,
          reason: '밖의 점은 곡선 위에 있지 않으므로 그 점에서의 미분계수는 접선의 기울기가 아니에요.',
          misconceptionTag: 'h3_diff2_ox_external_slope',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: 'f(x) = {ln x/x}는 x = e에서 최댓값 {1/e}을 갖는다.',
          answer: true,
          reason: 'f′(x) = {1 − ln x/x²}이므로 x = e에서 극대이고, 그 값이 최댓값이에요.',
          misconceptionTag: 'h3_diff2_ox_ln_over_x',
        ),
        ElemConceptOxItem(
          statement: 'x → ∞일 때 {ln x/x}는 한없이 커진다.',
          answer: false,
          reason: 'ln x도 커지지만 x가 더 빨리 커지므로 {ln x/x}는 0에 가까워져요.',
          misconceptionTag: 'h3_diff2_ox_ln_infinity',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '좌표평면 위를 움직이는 점의 속력은 √{({dx/dt})² + ({dy/dt})²}이다.',
          answer: true,
          reason: '각 방향의 속도 성분의 제곱을 더해 제곱근을 취해요.',
          misconceptionTag: 'h3_diff2_ox_speed',
        ),
        ElemConceptOxItem(
          statement: '좌표평면 위를 움직이는 점의 속력은 {dx/dt} + {dy/dt}이다.',
          answer: false,
          reason: '속도 성분을 그냥 더하면 방향에 따라 상쇄될 수 있어요. 속력은 제곱의 합의 제곱근이에요.',
          misconceptionTag: 'h3_diff2_ox_speed_sum',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'a sin x + b cos x의 최댓값은 √{a² + b²}이다.',
          answer: true,
          reason: '합성하면 √{a² + b²} sin(x + α) 꼴이 되고, sin의 최댓값이 1이므로 최댓값은 √{a² + b²}이에요.',
          misconceptionTag: 'h3_diff2_ox_trig_max',
        ),
        ElemConceptOxItem(
          statement: 'a sin x + b cos x의 최댓값은 |a| + |b|이다.',
          answer: false,
          reason: 'sin x와 cos x가 동시에 각각의 최댓값을 가질 수는 없어요. 최댓값은 √{a² + b²}이에요.',
          misconceptionTag: 'h3_diff2_ox_trig_sum',
        ),
      ],
    },
  },
};
