/// 고1 「공통수학1」 4단원 「행렬」 소단원 개념 OX 은행.
///
/// `고1-행렬-01` 행렬의 뜻과 연산, `고1-행렬-02` 행렬의 곱셈과 성질.
/// 원본 Word 문서: `docs/math/ox/<treeId>_<소단원명>_개념OX.docx`.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';

const Map<String, List<ElemConceptOxItem>> h1MatrixOxBanks = {
  '고1-행렬-01': _h1Matrix01Ox,
  '고1-행렬-02': _h1Matrix02Ox,
};

const List<ElemConceptOxItem> _h1Matrix01Ox = [
  ElemConceptOxItem(
    statement: '수 또는 문자를 직사각형 모양으로 배열한 것을 행렬이라고 한다.',
    answer: true,
    reason: '가로줄을 행, 세로줄을 열이라고 해요.',
    misconceptionTag: 'matrix_def',
  ),
  ElemConceptOxItem(
    statement: '행렬에서 가로줄을 열, 세로줄을 행이라고 한다.',
    answer: false,
    reason: '가로줄이 행이고 세로줄이 열이에요.',
    misconceptionTag: 'row_col_swap',
  ),
  ElemConceptOxItem(
    statement: 'm개의 행과 n개의 열로 이루어진 행렬을 m × n 행렬이라고 한다.',
    answer: true,
    reason: '행의 수를 먼저, 열의 수를 나중에 써요.',
    misconceptionTag: 'size_def',
  ),
  ElemConceptOxItem(
    statement: 'm × n 행렬은 n개의 행과 m개의 열로 이루어진 행렬이다.',
    answer: false,
    reason: '앞의 수가 행의 수, 뒤의 수가 열의 수예요.',
    misconceptionTag: 'size_swap',
  ),
  ElemConceptOxItem(
    statement: '행렬을 이루는 각 수 또는 문자를 그 행렬의 성분이라고 한다.',
    answer: true,
    reason: '성분은 행렬 안의 각 칸의 값이에요.',
    misconceptionTag: 'entry_def',
  ),
  ElemConceptOxItem(
    statement: '행렬의 제i행과 제j열이 만나는 자리의 성분을 (i, j) 성분이라고 한다.',
    answer: true,
    reason: '행 번호를 먼저 써요.',
    misconceptionTag: 'ij_entry',
  ),
  ElemConceptOxItem(
    statement: '행렬의 (i, j) 성분은 제i열과 제j행이 만나는 자리의 성분이다.',
    answer: false,
    reason: '(i, j)에서 앞은 행, 뒤는 열이에요.',
    misconceptionTag: 'ij_swap',
  ),
  ElemConceptOxItem(
    statement: '행의 개수와 열의 개수가 같은 행렬을 정사각행렬이라고 한다.',
    answer: true,
    reason: '2 × 2, 3 × 3처럼 정사각형 모양이에요.',
    misconceptionTag: 'square_matrix',
  ),
  ElemConceptOxItem(
    statement: '행의 개수와 열의 개수가 다른 행렬을 정사각행렬이라고 한다.',
    answer: false,
    reason: '행과 열의 개수가 같을 때 정사각행렬이에요.',
    misconceptionTag: 'square_error',
  ),
  ElemConceptOxItem(
    statement: '두 행렬이 서로 같으려면 크기가 같고 대응하는 성분이 각각 같아야 한다.',
    answer: true,
    reason: '크기가 다르면 같은 행렬이 아니에요.',
    misconceptionTag: 'matrix_equal',
  ),
  ElemConceptOxItem(
    statement: '두 행렬은 성분의 합이 같으면 같은 행렬이다.',
    answer: false,
    reason: '대응하는 성분이 각각 같아야 같아요.',
    misconceptionTag: 'equal_sum_error',
  ),
  ElemConceptOxItem(
    statement: '크기가 같은 두 행렬의 덧셈은 대응하는 성분끼리 더한다.',
    answer: true,
    reason: '같은 자리의 성분끼리 더해요.',
    misconceptionTag: 'matrix_add',
  ),
  ElemConceptOxItem(
    statement: '크기가 다른 두 행렬도 대응하는 성분이 있으면 더할 수 있다.',
    answer: false,
    reason: '행렬의 덧셈은 크기가 같은 두 행렬에서만 정의해요.',
    misconceptionTag: 'add_diff_size',
  ),
  ElemConceptOxItem(
    statement: '행렬의 덧셈에서는 교환법칙 A + B = B + A가 성립한다.',
    answer: true,
    reason: '성분끼리의 덧셈이 교환되므로 행렬의 덧셈도 교환돼요.',
    misconceptionTag: 'add_commutative',
  ),
  ElemConceptOxItem(
    statement: '행렬의 뺄셈에서는 교환법칙 A − B = B − A가 성립한다.',
    answer: false,
    reason: 'A − B와 B − A는 서로 부호가 반대예요.',
    misconceptionTag: 'sub_commutative',
  ),
  ElemConceptOxItem(
    statement: '행렬 A의 각 성분에 실수 k를 곱한 행렬을 kA라고 한다.',
    answer: true,
    reason: '실수배는 모든 성분에 같은 수를 곱해요.',
    misconceptionTag: 'scalar_mult',
  ),
  ElemConceptOxItem(
    statement: '행렬의 실수배 kA는 첫째 행에만 k를 곱한 행렬이다.',
    answer: false,
    reason: '모든 성분에 k를 곱해요.',
    misconceptionTag: 'scalar_one_row',
  ),
  ElemConceptOxItem(
    statement: '모든 성분이 0인 행렬을 영행렬이라고 한다.',
    answer: true,
    reason: '영행렬은 수의 0과 비슷한 역할을 해요.',
    misconceptionTag: 'zero_matrix',
  ),
  ElemConceptOxItem(
    statement: '영행렬은 성분이 하나도 없는 행렬이다.',
    answer: false,
    reason: '성분은 있고, 그 값이 모두 0이에요.',
    misconceptionTag: 'zero_matrix_error',
  ),
  ElemConceptOxItem(
    statement: 'A + (−A)는 단위행렬이다.',
    answer: false,
    reason: '각 성분과 그 부호를 바꾼 성분을 더하면 0이므로 영행렬이에요.',
    misconceptionTag: 'additive_inverse',
  ),
  ElemConceptOxItem(
    statement: '행렬의 덧셈에서는 결합법칙 (A + B) + C = A + (B + C)가 성립한다.',
    answer: true,
    reason: '성분마다 결합법칙이 성립해요.',
    misconceptionTag: 'add_associative',
  ),
  ElemConceptOxItem(
    statement: '2 × 3 행렬의 성분의 개수는 5개이다.',
    answer: false,
    reason: '2 × 3 = 6개의 성분이 있어요.',
    misconceptionTag: 'entry_count',
  ),
  ElemConceptOxItem(
    statement: '2 × 3 행렬의 성분의 개수는 행의 수와 열의 수를 더한 5개이다.',
    answer: false,
    reason: '성분의 개수는 2 × 3 = 6개예요.',
    misconceptionTag: 'entry_count_true',
  ),
  ElemConceptOxItem(
    statement: '행렬 A와 크기가 같은 영행렬 O에 대하여 A + O = A이다.',
    answer: true,
    reason: '0을 더해도 성분이 그대로예요.',
    misconceptionTag: 'add_zero',
  ),
];

const List<ElemConceptOxItem> _h1Matrix02Ox = [
  ElemConceptOxItem(
    statement: '두 행렬 A, B의 곱 AB는 A의 열의 개수와 B의 행의 개수가 같을 때 정의된다.',
    answer: true,
    reason: '앞 행렬의 열 수와 뒤 행렬의 행 수가 같아야 곱할 수 있어요.',
    misconceptionTag: 'mult_defined',
  ),
  ElemConceptOxItem(
    statement: '두 행렬은 크기에 관계없이 곱할 수 있다.',
    answer: false,
    reason: '앞 행렬의 열의 개수와 뒤 행렬의 행의 개수가 같아야 곱할 수 있어요.',
    misconceptionTag: 'mult_any_size',
  ),
  ElemConceptOxItem(
    statement: 'm × n 행렬과 n × p 행렬의 곱은 m × p 행렬이다.',
    answer: true,
    reason: '결과의 행은 앞 행렬의 행, 열은 뒤 행렬의 열을 따라요.',
    misconceptionTag: 'product_size',
  ),
  ElemConceptOxItem(
    statement: 'm × n 행렬과 n × p 행렬의 곱은 n × n 행렬이다.',
    answer: false,
    reason: '곱의 크기는 m × p예요.',
    misconceptionTag: 'product_size_error',
  ),
  ElemConceptOxItem(
    statement: '행렬의 곱셈에서 교환법칙 AB = BA는 일반적으로 성립하지 않는다.',
    answer: true,
    reason: 'AB와 BA가 다른 예가 있어요.',
    misconceptionTag: 'mult_not_commutative',
  ),
  ElemConceptOxItem(
    statement: '행렬의 곱셈에서도 수의 곱셈처럼 교환법칙 AB = BA가 성립한다.',
    answer: false,
    reason: '행렬의 곱셈은 일반적으로 교환되지 않아요.',
    misconceptionTag: 'mult_commutative_error',
  ),
  ElemConceptOxItem(
    statement: '행렬의 곱셈에서는 결합법칙 (AB)C = A(BC)가 성립한다.',
    answer: true,
    reason: '곱하는 순서를 바꾸지 않으면 묶는 순서는 바꿀 수 있어요.',
    misconceptionTag: 'mult_associative',
  ),
  ElemConceptOxItem(
    statement: '행렬의 곱셈에서는 결합법칙이 성립하지 않는다.',
    answer: false,
    reason: '교환법칙은 일반적으로 성립하지 않지만 결합법칙은 성립해요.',
    misconceptionTag: 'mult_associative_error',
  ),
  ElemConceptOxItem(
    statement: '행렬의 곱셈에서는 분배법칙 A(B + C) = AB + AC가 성립한다.',
    answer: true,
    reason: '왼쪽에서 곱하는 분배법칙이에요.',
    misconceptionTag: 'left_distributive',
  ),
  ElemConceptOxItem(
    statement: '행렬의 곱셈에서는 분배법칙 (A + B)C = AC + BC가 성립하지 않는다.',
    answer: false,
    reason: '오른쪽에서 곱하는 분배법칙도 성립해요.',
    misconceptionTag: 'right_distributive',
  ),
  ElemConceptOxItem(
    statement: '단위행렬 E는 대각선 성분이 모두 1이고 나머지 성분이 0인 정사각행렬이다.',
    answer: true,
    reason: '수의 1처럼 곱해도 그대로인 행렬이에요.',
    misconceptionTag: 'identity_def',
  ),
  ElemConceptOxItem(
    statement: '단위행렬 E는 모든 성분이 1인 정사각행렬이다.',
    answer: false,
    reason: '대각선만 1이고 나머지는 0이에요.',
    misconceptionTag: 'identity_all_one',
  ),
  ElemConceptOxItem(
    statement: '정사각행렬 A에 대하여 AE = EA = A이다.',
    answer: true,
    reason: '단위행렬을 곱하면 원래 행렬이 그대로예요.',
    misconceptionTag: 'identity_mult',
  ),
  ElemConceptOxItem(
    statement: '정사각행렬 A에 대하여 AE = E이다.',
    answer: false,
    reason: 'AE = A이고, E가 되는 것이 아니에요.',
    misconceptionTag: 'identity_mult_error',
  ),
  ElemConceptOxItem(
    statement: 'AB = O이어도 A = O 또는 B = O라고 할 수는 없다.',
    answer: true,
    reason: '영행렬이 아닌 두 행렬의 곱이 영행렬이 될 수 있어요.',
    misconceptionTag: 'zero_product',
  ),
  ElemConceptOxItem(
    statement: 'AB = O이면 A = O 또는 B = O이다.',
    answer: false,
    reason: '수의 곱셈과 달리, 행렬에서는 둘 다 영행렬이 아니어도 곱이 영행렬일 수 있어요.',
    misconceptionTag: 'zero_product_error',
  ),
  ElemConceptOxItem(
    statement: '행렬의 곱 AB의 (i, j) 성분은 A의 제i행과 B의 제j열의 대응하는 성분을 곱하여 더한 값이다.',
    answer: true,
    reason: '행과 열을 짝지어 곱한 뒤 더해요.',
    misconceptionTag: 'product_entry',
  ),
  ElemConceptOxItem(
    statement: '행렬의 곱 AB의 (i, j) 성분은 A의 제i행과 B의 제j열의 대응하는 성분을 더한 값이다.',
    answer: false,
    reason: '더하기만 하지 않고, 대응하는 성분끼리 곱한 값을 더해요.',
    misconceptionTag: 'product_entry_sum',
  ),
  ElemConceptOxItem(
    statement: '(A + B)² = A² + 2AB + B²은 행렬에서도 성립한다.',
    answer: false,
    reason: 'AB = BA가 일반적으로 성립하지 않으므로 (A + B)² = A² + AB + BA + B²이에요.',
    misconceptionTag: 'square_expand_matrix',
  ),
  ElemConceptOxItem(
    statement: 'A와 E가 같은 크기의 정사각행렬이면 (A + E)² = A² + 2A + E이다.',
    answer: true,
    reason: 'AE = EA = A이므로 가운데 항이 2A가 돼요.',
    misconceptionTag: 'square_with_identity',
  ),
  ElemConceptOxItem(
    statement: 'AB가 정의되어도 BA는 정의되지 않을 수 있다.',
    answer: true,
    reason: '크기가 맞지 않으면 순서를 바꾼 곱은 정의되지 않아요.',
    misconceptionTag: 'one_sided_product',
  ),
  ElemConceptOxItem(
    statement: 'AB가 정의되면 BA도 정의된다.',
    answer: false,
    reason: 'AB가 정의되어도 크기가 맞지 않아 BA는 정의되지 않을 수 있어요.',
    misconceptionTag: 'both_products',
  ),
  ElemConceptOxItem(
    statement: 'k(AB) = (kA)B = A(kB)이다.',
    answer: true,
    reason: '실수배는 곱의 앞이나 뒤 어디에 곱해도 같아요.',
    misconceptionTag: 'scalar_product',
  ),
  ElemConceptOxItem(
    statement: '행렬의 곱셈에서 AB = BA이면 A와 B는 영행렬이다.',
    answer: false,
    reason: '단위행렬처럼 교환되는 행렬도 있어요.',
    misconceptionTag: 'commute_implies_zero',
  ),
];
