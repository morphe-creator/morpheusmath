/// 고1 「나머지정리 심화 사다리」 소단원 개념 OX 은행.
///
/// `고1-나머지정리-01` 나머지정리의 뜻과 풀이 선택.
/// 원본 Word 문서: `docs/math/ox/<treeId>_<소단원명>_개념OX.docx`.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';

const Map<String, List<ElemConceptOxItem>> h1RemainderOxBanks = {
  '고1-나머지정리-01': _h1Remainder01Ox,
};

const List<ElemConceptOxItem> _h1Remainder01Ox = [
  ElemConceptOxItem(
    statement: '다항식 P(x)를 일차식 x − a로 나눈 나머지는 몫을 구하지 않아도 P(a)로 구할 수 있다.',
    answer: true,
    reason: 'x = a를 넣으면 나누는 식이 0이 되어 나머지만 남아요.',
    misconceptionTag: 'remainder_by_value',
  ),
  ElemConceptOxItem(
    statement: '다항식 P(x)를 x − a로 나눈 나머지를 구하려면 몫 Q(x)를 먼저 구해야 한다.',
    answer: false,
    reason: '나머지는 P(a)이므로 몫을 구하지 않아도 돼요.',
    misconceptionTag: 'need_quotient',
  ),
  ElemConceptOxItem(
    statement: 'P(x) = (x − a)Q(x) + r에서 x = a를 넣으면 나누는 식 x − a의 값이 0이 된다.',
    answer: true,
    reason: '0이 되는 것은 나누는 식이지, 몫이 0일 필요는 없어요.',
    misconceptionTag: 'divisor_zero',
  ),
  ElemConceptOxItem(
    statement: 'P(x) = (x − a)Q(x) + r에서 x = a를 넣으면 몫 Q(a)가 0이 된다.',
    answer: false,
    reason: '몫이 0이 되는 것이 아니라, 나누는 식이 0이라 곱 전체가 0이 돼요.',
    misconceptionTag: 'quotient_zero_error',
  ),
  ElemConceptOxItem(
    statement: '다항식 P(x)를 2x + 1로 나눈 나머지는 P(−{1/2})이다.',
    answer: true,
    reason: '2x + 1 = 0이면 x = −{1/2}이에요.',
    misconceptionTag: 'remainder_half',
  ),
  ElemConceptOxItem(
    statement: '다항식 P(x)를 2x + 1로 나눈 나머지는 P(−1)이다.',
    answer: false,
    reason: '2x + 1 = 0의 해는 −1이 아니라 −{1/2}이에요.',
    misconceptionTag: 'remainder_half_error',
  ),
  ElemConceptOxItem(
    statement: '나머지만 필요할 때에는 나누는 일차식이 0이 되는 값을 넣는 방법이 편리하다.',
    answer: true,
    reason: '나머지정리로 대입만 하면 나머지를 구할 수 있어요.',
    misconceptionTag: 'choose_substitution',
  ),
  ElemConceptOxItem(
    statement: '낮은 차수의 다항식을 나눌 때 몫까지 필요하면 계수비교나 직접 나누기가 도움이 된다.',
    answer: true,
    reason: '계수비교는 몫과 나머지를 함께 구할 수 있어요.',
    misconceptionTag: 'coeff_compare_quotient',
  ),
  ElemConceptOxItem(
    statement: '나머지만 필요한 경우에도 몫의 모든 계수를 구해야 나머지를 알 수 있다.',
    answer: false,
    reason: '나머지는 나누는 식이 0이 되는 값을 넣어 바로 구할 수 있어요.',
    misconceptionTag: 'quotient_for_remainder',
  ),
  ElemConceptOxItem(
    statement: '다항식을 이차식으로 나눈 나머지는 일차 이하이므로 ax + b로 놓을 수 있다.',
    answer: true,
    reason: '나머지 일차식의 계수 두 개를 정해야 해요.',
    misconceptionTag: 'quadratic_remainder',
  ),
  ElemConceptOxItem(
    statement: '다항식을 이차식으로 나눈 나머지는 한 값만 대입하면 정해진다.',
    answer: false,
    reason: '일차 이하의 나머지는 일반적으로 조건이 두 개 필요해요.',
    misconceptionTag: 'one_value_remainder',
  ),
  ElemConceptOxItem(
    statement: '이차식 (x − 1)(x + 1)로 나눈 나머지를 ax + b라 하면 x = 1과 x = −1을 넣어 두 조건을 얻는다.',
    answer: true,
    reason: '나누는 식이 0이 되는 두 값에서 나머지의 값을 알 수 있어요.',
    misconceptionTag: 'two_values',
  ),
  ElemConceptOxItem(
    statement: '이차식으로 나눈 나머지 R(x)에 대하여 R(1) = 4이면 나머지 R(x)는 4이다.',
    answer: false,
    reason: 'R(1)이 4라는 것은 한 점의 값일 뿐이고, R(x) 전체가 4라는 뜻은 아니에요.',
    misconceptionTag: 'value_not_remainder',
  ),
  ElemConceptOxItem(
    statement: 'x² + 1처럼 실근이 없는 이차식으로 나눌 때에는 실수 대입만으로 나누는 식을 0으로 만들 수 없다.',
    answer: true,
    reason: '실근이 없으면 실수 대입으로 나누는 식을 0으로 만들 수 없어요.',
    misconceptionTag: 'no_real_root_divisor',
  ),
  ElemConceptOxItem(
    statement: 'x² + 1로 나눈 나머지도 x = 1을 한 번 넣는 것만으로 정해진다.',
    answer: false,
    reason: 'x² + 1은 x = 1에서 0이 되지 않고, 나머지를 정하려면 다른 방법이 필요해요.',
    misconceptionTag: 'x2_plus_1_one_value',
  ),
  ElemConceptOxItem(
    statement: '실근이 없는 이차식으로 나눈 나머지는 식을 묶거나 계수를 비교하거나 직접 나누어 구할 수 있다.',
    answer: true,
    reason: '대입이 막히면 나눗셈의 관계식으로 돌아가요.',
    misconceptionTag: 'other_methods',
  ),
  ElemConceptOxItem(
    statement: 'P(x)를 x + 2로 나눈 나머지를 구할 때 넣는 값은 2이다.',
    answer: false,
    reason: 'x + 2 = 0이 되는 값은 −2예요.',
    misconceptionTag: 'insert_sign',
  ),
  ElemConceptOxItem(
    statement: 'P(x)를 x + 2로 나눈 나머지를 구할 때 넣는 값은 −2이다.',
    answer: true,
    reason: '나누는 식이 0이 되는 값을 넣어요.',
    misconceptionTag: 'insert_minus_two',
  ),
  ElemConceptOxItem(
    statement: '나머지정리로 나머지를 구할 때에는 먼저 나누는 식이 0이 되는 값을 확인한다.',
    answer: true,
    reason: '넣는 값은 나누어지는 식이 아니라 나누는 식이 정해요.',
    misconceptionTag: 'check_divisor_first',
  ),
  ElemConceptOxItem(
    statement: '나머지정리로 나머지를 구할 때에는 나누어지는 식이 0이 되는 값을 넣는다.',
    answer: false,
    reason: '넣는 값은 나누는 식이 0이 되는 값이에요.',
    misconceptionTag: 'check_dividend',
  ),
  ElemConceptOxItem(
    statement: '차수가 높은 다항식을 일차식으로 나눈 나머지도 나머지정리로 구할 수 있다.',
    answer: true,
    reason: '차수가 높아도 일차식으로 나눈 나머지는 한 번의 대입으로 구할 수 있어요.',
    misconceptionTag: 'high_degree_linear',
  ),
  ElemConceptOxItem(
    statement: '차수가 높은 다항식을 일차식으로 나눈 나머지는 상수일 수 없다.',
    answer: false,
    reason: '일차식으로 나눈 나머지는 상수예요.',
    misconceptionTag: 'high_degree_remainder',
  ),
  ElemConceptOxItem(
    statement: 'P(x) = (x − 2)Q(x) + r이면 나머지 r은 몫에 2를 넣은 Q(2)와 같다.',
    answer: false,
    reason: 'x = 2를 넣으면 나머지는 P(2)이고, Q(2)와 같을 필요는 없어요.',
    misconceptionTag: 'r_equals_p2',
  ),
  ElemConceptOxItem(
    statement: 'P(x) = (x − 2)Q(x) + r이면 r = Q(2)이다.',
    answer: false,
    reason: '나머지는 몫의 값이 아니라 P(2)예요.',
    misconceptionTag: 'r_equals_q2',
  ),
];
