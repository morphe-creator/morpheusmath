/// 고1 「공통수학1」 3단원 「경우의 수」 소단원 개념 OX 은행.
///
/// `고1-경우-01` 합의 법칙과 곱의 법칙, `고1-경우-02` 순열, `고1-경우-03` 조합.
/// 원본 Word 문서: `docs/math/ox/<treeId>_<소단원명>_개념OX.docx`.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';

const Map<String, List<ElemConceptOxItem>> h1CountOxBanks = {
  '고1-경우-01': _h1Count01Ox,
  '고1-경우-02': _h1Count02Ox,
  '고1-경우-03': _h1Count03Ox,
};

const List<ElemConceptOxItem> _h1Count01Ox = [
  ElemConceptOxItem(
    statement: '두 사건 A, B가 동시에 일어나지 않을 때, A 또는 B가 일어나는 경우의 수는 각각의 경우의 수를 더한다.',
    answer: true,
    reason: '합의 법칙이에요.',
    misconceptionTag: 'sum_rule',
  ),
  ElemConceptOxItem(
    statement: '두 사건이 동시에 일어날 수 있어도, A 또는 B가 일어나는 경우의 수는 각각의 경우의 수를 그대로 더하면 된다.',
    answer: false,
    reason: '동시에 일어나는 경우가 있으면 겹친 경우를 한 번 빼야 해요.',
    misconceptionTag: 'sum_rule_overlap',
  ),
  ElemConceptOxItem(
    statement: '사건 A가 일어나는 경우의 수가 m, 그 각각에 대하여 사건 B가 일어나는 경우의 수가 n이면, A와 B가 잇달아 일어나는 경우의 수는 mn이다.',
    answer: true,
    reason: '곱의 법칙이에요.',
    misconceptionTag: 'product_rule',
  ),
  ElemConceptOxItem(
    statement: '사건 A와 사건 B가 잇달아 일어나는 경우의 수는 각각의 경우의 수를 더한 값이다.',
    answer: false,
    reason: '잇달아 일어나는 경우는 곱의 법칙으로 곱해요.',
    misconceptionTag: 'product_as_sum',
  ),
  ElemConceptOxItem(
    statement: '합의 법칙은 ‘또는’으로 나뉘는 경우에, 곱의 법칙은 ‘그리고’로 이어지는 경우에 쓴다.',
    answer: true,
    reason: '또는이면 더하고, 연달아 일어나면 곱해요.',
    misconceptionTag: 'or_and',
  ),
  ElemConceptOxItem(
    statement: '합의 법칙은 ‘그리고’로 이어지는 경우에 쓰고, 곱의 법칙은 ‘또는’으로 나뉘는 경우에 쓴다.',
    answer: false,
    reason: '또는이면 합의 법칙, 그리고이면 곱의 법칙이에요.',
    misconceptionTag: 'or_and_swap',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 두 주사위를 던질 때 나오는 눈의 경우의 수는 6 × 6 = 36이다.',
    answer: true,
    reason: '각 주사위가 6가지이고 곱의 법칙을 써요.',
    misconceptionTag: 'dice_product',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 두 주사위를 던질 때 나오는 눈의 경우의 수는 6 + 6 = 12이다.',
    answer: false,
    reason: '두 주사위는 잇달아 정해지므로 6 × 6 = 36이에요.',
    misconceptionTag: 'dice_sum_error',
  ),
  ElemConceptOxItem(
    statement: '한 개의 주사위를 던져 1 또는 2가 나오는 경우의 수는 2이다.',
    answer: true,
    reason: '1이 나오는 경우와 2가 나오는 경우는 동시에 일어나지 않아요.',
    misconceptionTag: 'dice_or',
  ),
  ElemConceptOxItem(
    statement: '동전 한 개와 주사위 한 개를 던질 때 나오는 경우의 수는 2 + 6 = 8이다.',
    answer: false,
    reason: '동전과 주사위는 함께 정해지므로 2 × 6 = 12예요.',
    misconceptionTag: 'coin_dice_sum',
  ),
  ElemConceptOxItem(
    statement: '경우의 수를 셀 때에는 빠뜨리거나 겹쳐 세지 않도록 기준을 정해 나누어 센다.',
    answer: true,
    reason: '기준이 분명해야 중복과 누락을 막을 수 있어요.',
    misconceptionTag: 'count_carefully',
  ),
  ElemConceptOxItem(
    statement: '경우의 수를 셀 때 같은 경우를 두 번 세어도 전체 경우의 수는 달라지지 않는다.',
    answer: false,
    reason: '겹쳐 세면 실제보다 크게 나와요.',
    misconceptionTag: 'double_count',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 상의 3벌과 하의 2벌이 있으면 한 벌씩 골라 입는 경우의 수는 6이다.',
    answer: true,
    reason: '3 × 2 = 6이에요.',
    misconceptionTag: 'clothes_product',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 상의 3벌과 하의 2벌이 있으면 한 벌씩 골라 입는 경우의 수는 5이다.',
    answer: false,
    reason: '더하면 5이지만, 짝을 이루므로 3 × 2 = 6이에요.',
    misconceptionTag: 'clothes_sum_error',
  ),
  ElemConceptOxItem(
    statement: '수형도나 표를 이용하면 경우를 빠뜨리지 않고 셀 수 있다.',
    answer: true,
    reason: '경우를 가지처럼 나누어 적으면 정리가 돼요.',
    misconceptionTag: 'tree_table',
  ),
  ElemConceptOxItem(
    statement: '곱의 법칙은 두 사건이 동시에 일어나지 않을 때에만 쓸 수 있다.',
    answer: false,
    reason: '곱의 법칙은 한 사건이 일어난 뒤 다른 사건이 이어질 때 써요.',
    misconceptionTag: 'product_exclusive',
  ),
  ElemConceptOxItem(
    statement: '1부터 10까지의 자연수 중 2의 배수 또는 5의 배수의 개수를 셀 때, 10은 두 배수에 모두 들어간다.',
    answer: true,
    reason: '10은 2의 배수이면서 5의 배수예요.',
    misconceptionTag: 'overlap_multiple',
  ),
  ElemConceptOxItem(
    statement: '1부터 10까지의 자연수 중 2의 배수는 5개, 5의 배수는 2개이므로 2의 배수 또는 5의 배수는 7개이다.',
    answer: false,
    reason: '10을 두 번 세었으므로 7 − 1 = 6개예요.',
    misconceptionTag: 'overlap_not_subtracted',
  ),
  ElemConceptOxItem(
    statement: '도로가 여러 갈래로 나뉘어 있고 한 길만 고를 수 있으면 경우의 수는 각 길의 경우의 수를 더한다.',
    answer: true,
    reason: '하나를 고르는 상황이므로 합의 법칙이에요.',
    misconceptionTag: 'choose_one_path',
  ),
  ElemConceptOxItem(
    statement: 'A 도시에서 B 도시를 거쳐 C 도시로 가는 경우의 수는 A에서 B로 가는 경우와 B에서 C로 가는 경우를 더한다.',
    answer: false,
    reason: '거쳐 가는 경우는 곱의 법칙으로 곱해요.',
    misconceptionTag: 'via_path_sum',
  ),
  ElemConceptOxItem(
    statement: '합의 법칙을 쓰려면 나누어 센 경우들이 서로 겹치지 않아야 한다.',
    answer: true,
    reason: '겹치면 겹친 만큼 빼 주어야 해요.',
    misconceptionTag: 'disjoint_for_sum',
  ),
  ElemConceptOxItem(
    statement: '세 사건을 잇달아 할 때에는 곱의 법칙을 쓸 수 없다.',
    answer: false,
    reason: '세 사건이 이어지면 세 경우의 수를 곱해요.',
    misconceptionTag: 'product_three',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 책 4권 중 한 권을 고르는 경우의 수는 4이다.',
    answer: true,
    reason: '한 권을 고르는 경우는 책의 수와 같아요.',
    misconceptionTag: 'choose_one_book',
  ),
  ElemConceptOxItem(
    statement: '사건 A가 일어나는 경우가 3가지, 사건 B가 일어나는 경우가 4가지이면, 두 사건이 잇달아 일어나는 경우는 7가지이다.',
    answer: false,
    reason: '잇달아 일어나면 3 × 4 = 12가지예요.',
    misconceptionTag: 'three_four_sum',
  ),
];

const List<ElemConceptOxItem> _h1Count02Ox = [
  ElemConceptOxItem(
    statement: '서로 다른 n개에서 r개를 택하여 일렬로 나열하는 것을 순열이라고 하고, 그 수를 ₙPᵣ로 나타낸다.',
    answer: true,
    reason: '순열은 순서를 생각하여 나열하는 경우예요.',
    misconceptionTag: 'perm_def',
  ),
  ElemConceptOxItem(
    statement: '순열은 순서를 생각하지 않고 택하기만 하는 경우의 수이다.',
    answer: false,
    reason: '순서를 생각하지 않고 택하는 것은 조합이에요.',
    misconceptionTag: 'perm_vs_comb',
  ),
  ElemConceptOxItem(
    statement: 'ₙPᵣ = n(n − 1)(n − 2)⋯(n − r + 1)이다. (1 ≤ r ≤ n)',
    answer: true,
    reason: '첫 자리에 n가지, 다음 자리에 n − 1가지씩 곱해요.',
    misconceptionTag: 'perm_formula',
  ),
  ElemConceptOxItem(
    statement: 'ₙPᵣ = n(n − 1)(n − 2)⋯(n − r)이다.',
    answer: false,
    reason: '곱하는 수의 마지막은 n − r이 아니라 n − r + 1이에요.',
    misconceptionTag: 'perm_last_factor',
  ),
  ElemConceptOxItem(
    statement: 'ₙPᵣ = {n!}/{(n − r)!}이다. (0 ≤ r ≤ n)',
    answer: true,
    reason: '팩토리얼로 나타낸 순열의 공식이에요.',
    misconceptionTag: 'perm_factorial',
  ),
  ElemConceptOxItem(
    statement: 'ₙPᵣ = {n!}/{r!}이다.',
    answer: false,
    reason: '분모는 r!이 아니라 (n − r)!이에요.',
    misconceptionTag: 'perm_factorial_error',
  ),
  ElemConceptOxItem(
    statement: '0! = 1로 정한다.',
    answer: true,
    reason: 'ₙP₀ = 1이 되도록 0! = 1로 정해요.',
    misconceptionTag: 'zero_factorial',
  ),
  ElemConceptOxItem(
    statement: '0! = 0이다.',
    answer: false,
    reason: '0!은 0이 아니라 1이에요.',
    misconceptionTag: 'zero_factorial_error',
  ),
  ElemConceptOxItem(
    statement: 'ₙPₙ = n!이다.',
    answer: true,
    reason: 'n개를 모두 나열하는 경우의 수예요.',
    misconceptionTag: 'perm_all',
  ),
  ElemConceptOxItem(
    statement: 'ₙP₀ = 0이다.',
    answer: false,
    reason: '하나도 택하지 않는 방법은 1가지이므로 ₙP₀ = 1이에요.',
    misconceptionTag: 'perm_zero',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 5명 중 3명을 뽑아 일렬로 세우는 경우의 수는 ₅P₃ = 60이다.',
    answer: true,
    reason: '5 × 4 × 3 = 60이에요.',
    misconceptionTag: 'perm_example',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 5명 중 3명을 뽑아 일렬로 세우는 경우의 수는 5 × 4 × 3 × 2 = 120이다.',
    answer: false,
    reason: '3명을 세우므로 5 × 4 × 3 = 60이에요.',
    misconceptionTag: 'perm_example_error',
  ),
  ElemConceptOxItem(
    statement: '순열에서는 같은 것을 뽑아도 나열한 순서가 다르면 다른 경우로 센다.',
    answer: true,
    reason: 'AB와 BA는 순서가 달라 다른 나열이에요.',
    misconceptionTag: 'order_matters',
  ),
  ElemConceptOxItem(
    statement: '순열에서는 나열한 순서가 달라도 뽑은 것이 같으면 같은 경우로 센다.',
    answer: false,
    reason: '순열은 순서가 다르면 다른 경우예요.',
    misconceptionTag: 'order_ignored',
  ),
  ElemConceptOxItem(
    statement: 'n! = n × (n − 1) × ⋯ × 2 × 1이다.',
    answer: true,
    reason: '1부터 n까지의 자연수를 모두 곱한 값이에요.',
    misconceptionTag: 'factorial_def',
  ),
  ElemConceptOxItem(
    statement: 'n! = n + (n − 1)!이다.',
    answer: false,
    reason: '팩토리얼은 더하는 것이 아니라 바로 앞 팩토리얼에 n을 곱한 값이에요.',
    misconceptionTag: 'factorial_recursive',
  ),
  ElemConceptOxItem(
    statement: 'n! = n × (n − 1)이다.',
    answer: false,
    reason: 'n!은 n부터 1까지 모두 곱해요.',
    misconceptionTag: 'factorial_short',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 n개를 일렬로 나열하는 경우의 수는 n!이다.',
    answer: true,
    reason: 'ₙPₙ = n!이에요.',
    misconceptionTag: 'arrange_all',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 4개를 일렬로 나열하는 경우의 수는 4 × 3 = 12이다.',
    answer: false,
    reason: '4! = 4 × 3 × 2 × 1 = 24예요.',
    misconceptionTag: 'arrange_four',
  ),
  ElemConceptOxItem(
    statement: '특정한 몇 개를 이웃하게 나열할 때에는 그 몇 개를 한 묶음으로 보고 나열한 뒤, 묶음 안의 순서를 곱한다.',
    answer: true,
    reason: '이웃하는 것을 하나로 묶어 세요.',
    misconceptionTag: 'adjacent_bundle',
  ),
  ElemConceptOxItem(
    statement: '특정한 몇 개를 이웃하게 나열할 때에는 묶음 안의 순서는 생각하지 않는다.',
    answer: false,
    reason: '묶음 안에서도 자리를 바꿀 수 있으므로 그 순열을 곱해요.',
    misconceptionTag: 'adjacent_inner',
  ),
  ElemConceptOxItem(
    statement: 'ₙP₁ = n이다.',
    answer: true,
    reason: 'n개 중 1개를 택해 나열하는 경우는 n가지예요.',
    misconceptionTag: 'perm_one',
  ),
  ElemConceptOxItem(
    statement: 'ₙPᵣ에서 r은 n보다 클 수 있다.',
    answer: false,
    reason: '서로 다른 n개에서 n개보다 많이 택할 수는 없어요.',
    misconceptionTag: 'r_le_n',
  ),
  ElemConceptOxItem(
    statement: '자리를 정해 가며 곱하는 방법은 순열의 공식과 같은 경우의 수를 준다.',
    answer: true,
    reason: '각 자리에 올 수 있는 수를 곱하면 순열과 같아요.',
    misconceptionTag: 'slot_product',
  ),
];

const List<ElemConceptOxItem> _h1Count03Ox = [
  ElemConceptOxItem(
    statement: '서로 다른 n개에서 순서를 생각하지 않고 r개를 택하는 것을 조합이라고 하고, 그 수를 ₙCᵣ로 나타낸다.',
    answer: true,
    reason: '조합은 순서와 관계없이 뽑기만 하는 경우예요.',
    misconceptionTag: 'comb_def',
  ),
  ElemConceptOxItem(
    statement: '조합은 택한 것을 일렬로 나열하는 경우까지 구별하여 센다.',
    answer: false,
    reason: '조합은 순서를 생각하지 않아요. 순서까지 구별하면 순열이에요.',
    misconceptionTag: 'comb_order',
  ),
  ElemConceptOxItem(
    statement: 'ₙCᵣ = {ₙPᵣ}/{r!}이다.',
    answer: true,
    reason: '순열에서 같은 구성의 나열 r!가지를 한 가지로 봐요.',
    misconceptionTag: 'comb_formula',
  ),
  ElemConceptOxItem(
    statement: 'ₙCᵣ = ₙPᵣ × r!이다.',
    answer: false,
    reason: '나누는 것이 r!이에요. 곱하면 순열보다 커져요.',
    misconceptionTag: 'comb_multiply',
  ),
  ElemConceptOxItem(
    statement: 'ₙCᵣ = {n!}/{r!(n − r)!}이다.',
    answer: true,
    reason: '조합의 팩토리얼 공식이에요.',
    misconceptionTag: 'comb_factorial',
  ),
  ElemConceptOxItem(
    statement: 'ₙCᵣ = {n!}/{(n − r)!}이다.',
    answer: false,
    reason: '분모에 r!도 곱해야 해요.',
    misconceptionTag: 'comb_missing_r',
  ),
  ElemConceptOxItem(
    statement: 'ₙCᵣ = ₙCₙ₋ᵣ이다.',
    answer: true,
    reason: 'r개를 택하는 것은 남길 n − r개를 고르는 것과 같아요.',
    misconceptionTag: 'comb_symmetry',
  ),
  ElemConceptOxItem(
    statement: 'ₙCᵣ = ₙCₙ₊ᵣ이다.',
    answer: false,
    reason: '같은 값은 ₙCₙ₋ᵣ이에요.',
    misconceptionTag: 'comb_symmetry_error',
  ),
  ElemConceptOxItem(
    statement: 'ₙC₀ = 1이다.',
    answer: true,
    reason: '하나도 택하지 않는 방법은 1가지예요.',
    misconceptionTag: 'comb_zero',
  ),
  ElemConceptOxItem(
    statement: 'ₙC₀ = 0이다.',
    answer: false,
    reason: 'ₙC₀ = 1이에요.',
    misconceptionTag: 'comb_zero_error',
  ),
  ElemConceptOxItem(
    statement: 'ₙCₙ = 1이다.',
    answer: true,
    reason: 'n개를 모두 택하는 방법은 1가지예요.',
    misconceptionTag: 'comb_all',
  ),
  ElemConceptOxItem(
    statement: 'ₙC₁ = 1이다.',
    answer: false,
    reason: 'n개 중 1개를 택하는 방법은 n가지이므로 ₙC₁ = n이에요.',
    misconceptionTag: 'comb_one',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 5개에서 2개를 택하는 조합의 수는 ₁₀이다.',
    answer: true,
    reason: '₅C₂ = {5 × 4}/{2 × 1} = 10이에요.',
    misconceptionTag: 'comb_example',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 5개에서 2개를 택하는 조합의 수는 20이다.',
    answer: false,
    reason: '20은 순열 ₅P₂이고, 조합은 순서를 나누어 10이에요.',
    misconceptionTag: 'comb_example_perm',
  ),
  ElemConceptOxItem(
    statement: '조합에서는 뽑은 순서가 달라도 뽑힌 것이 같으면 같은 경우로 센다.',
    answer: true,
    reason: '조합은 구성만 봐요.',
    misconceptionTag: 'comb_same_set',
  ),
  ElemConceptOxItem(
    statement: '조합에서는 뽑은 순서가 다르면 뽑힌 것이 같아도 다른 경우로 센다.',
    answer: false,
    reason: '순서를 구별하면 순열이에요.',
    misconceptionTag: 'comb_order_error',
  ),
  ElemConceptOxItem(
    statement: '순서를 생각하지 않는 대표 뽑기, 조 편성은 조합으로 센다.',
    answer: true,
    reason: '누가 뽑혔는지만 중요하면 조합이에요.',
    misconceptionTag: 'comb_situations',
  ),
  ElemConceptOxItem(
    statement: '일렬로 세우거나 자리를 정하는 경우는 조합으로 센다.',
    answer: false,
    reason: '순서가 중요하면 순열로 세요.',
    misconceptionTag: 'arrange_is_perm',
  ),
  ElemConceptOxItem(
    statement: 'ₙCᵣ + ₙCᵣ₊₁ = ₙ₊₁Cᵣ₊₁이다.',
    answer: true,
    reason: '파스칼의 관계예요. 특정한 하나를 포함하는지로 나누어 생각해요.',
    misconceptionTag: 'pascal',
  ),
  ElemConceptOxItem(
    statement: 'ₙCᵣ + ₙCᵣ₊₁ = ₙCᵣ₊₁이다.',
    answer: false,
    reason: '왼쪽 조합의 아래 수는 n이 아니라 n + 1이에요.',
    misconceptionTag: 'pascal_error',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 6명 중 3명을 대표로 뽑는 경우의 수는 ₆C₃ = 20이다.',
    answer: true,
    reason: '{6 × 5 × 4}/{3 × 2 × 1} = 20이에요.',
    misconceptionTag: 'choose_rep',
  ),
  ElemConceptOxItem(
    statement: '서로 다른 6명 중 3명을 대표로 뽑는 경우의 수는 ₆P₃ = 120이다.',
    answer: false,
    reason: '대표는 순서를 생각하지 않으므로 조합 20이에요.',
    misconceptionTag: 'choose_rep_perm',
  ),
  ElemConceptOxItem(
    statement: '조합의 수 ₙCᵣ는 자연수이다.',
    answer: true,
    reason: '경우의 수이므로 자연수예요. 0개를 택하면 1이에요.',
    misconceptionTag: 'comb_natural',
  ),
  ElemConceptOxItem(
    statement: 'ₙPᵣ = ₙCᵣ이다.',
    answer: false,
    reason: '순열은 조합에 r!을 곱한 값이라, r ≥ 2이면 서로 달라요.',
    misconceptionTag: 'perm_equals_comb',
  ),
];
