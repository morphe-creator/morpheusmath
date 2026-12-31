/// 고3 「인공지능 수학」 「AI자료」 소단원 개념 OX 은행.
///
/// `고3-AI자료-01` 텍스트 빈도 벡터, `고3-AI자료-02` 이미지 픽셀 행렬,
/// `고3-AI자료-03` 내적과 코사인 유사도.
/// 원본 Word 문서: `docs/math/ox/<treeId>_<소단원명>_개념OX.docx`.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';

const Map<String, List<ElemConceptOxItem>> h3AiDataOxBanks = {
  '고3-AI자료-01': _h3AiData01Ox,
  '고3-AI자료-02': _h3AiData02Ox,
  '고3-AI자료-03': _h3AiData03Ox,
};

const List<ElemConceptOxItem> _h3AiData01Ox = [
  ElemConceptOxItem(
    statement: '텍스트의 빈도 벡터는 정해 둔 단어 목록의 순서대로 각 단어가 글에 나온 횟수를 적은 벡터이다.',
    answer: true,
    reason: '단어마다 몇 번 나왔는지를 정해진 순서로 적어요.',
    misconceptionTag: 'frequency_vector',
  ),
  ElemConceptOxItem(
    statement: '빈도 벡터의 차원은 단어 목록의 길이가 아니라 그 글에 나온 단어의 총 개수이다.',
    answer: false,
    reason: '빈도 벡터의 차원은 단어 목록의 길이와 같아요.',
    misconceptionTag: 'dimension_error',
  ),
  ElemConceptOxItem(
    statement: '단어 목록이 (사과, 바나나, 포도)일 때, 「사과 바나나 사과」의 빈도 벡터는 (2, 1, 0)이다.',
    answer: true,
    reason: '사과 2번, 바나나 1번, 포도 0번이에요.',
    misconceptionTag: 'frequency_example',
  ),
  ElemConceptOxItem(
    statement: '빈도 벡터는 단어가 나온 개수는 기억하지만 단어의 순서는 버린다.',
    answer: true,
    reason: '횟수만 세므로 어떤 순서로 나왔는지는 남지 않아요.',
    misconceptionTag: 'order_lost',
  ),
  ElemConceptOxItem(
    statement: '두 글의 빈도 벡터가 같으면 단어의 순서도 같으므로 두 글의 뜻도 같다.',
    answer: false,
    reason: '순서 정보가 빠져 있으므로, 빈도 벡터가 같아도 뜻이 다를 수 있어요.',
    misconceptionTag: 'same_frequency_meaning',
  ),
  ElemConceptOxItem(
    statement: '「개가 고양이를 쫓는다」와 「고양이가 개를 쫓는다」는 단어의 순서가 다르므로 빈도 벡터도 다르다.',
    answer: false,
    reason: '같은 단어가 같은 횟수만큼 나오므로 순서가 달라도 빈도 벡터는 같아요.',
    misconceptionTag: 'order_example_error',
  ),
  ElemConceptOxItem(
    statement: '단어 비율은 그 단어가 나온 횟수를 글 전체의 단어 수로 나눈 값이다.',
    answer: true,
    reason: '글의 길이가 다를 때 횟수 대신 비율로 비교할 수 있어요.',
    misconceptionTag: 'term_ratio',
  ),
  ElemConceptOxItem(
    statement: '문서 빈도 DF는 그 단어가 한 번이라도 나온 문서의 수이다.',
    answer: true,
    reason: '한 문서 안에서 여러 번 나와도 그 문서는 한 번만 세요.',
    misconceptionTag: 'document_frequency',
  ),
  ElemConceptOxItem(
    statement: '문서 빈도 DF는 모든 문서에서 그 단어가 나온 횟수를 모두 더한 값이다.',
    answer: false,
    reason: 'DF는 횟수의 합이 아니라, 그 단어가 한 번이라도 나온 문서의 수예요.',
    misconceptionTag: 'df_error',
  ),
  ElemConceptOxItem(
    statement: '여러 문서에 두루 나오는 흔한 단어는 문서를 구별하는 데 도움이 적고, 몇몇 문서에만 나오는 단어는 그 문서의 특징을 잘 나타낸다.',
    answer: true,
    reason: '문서 빈도가 큰 단어보다 특정 문서에만 나오는 단어가 구별에 쓸모 있어요.',
    misconceptionTag: 'common_words',
  ),
  ElemConceptOxItem(
    statement: '자카드 유사도는 두 글에 공통으로 나온 단어의 수를, 두 글에 나온 서로 다른 단어의 수로 나눈 값이다.',
    answer: true,
    reason: '공통 단어가 많을수록 1에 가까워져요.',
    misconceptionTag: 'jaccard',
  ),
  ElemConceptOxItem(
    statement: '자카드 유사도의 분모는 두 글의 서로 다른 단어 수를 그냥 더한 값이다.',
    answer: false,
    reason: '그냥 더하면 공통 단어를 두 번 세게 되므로, 합집합의 단어 수를 써요.',
    misconceptionTag: 'jaccard_denominator',
  ),
  ElemConceptOxItem(
    statement: '한 글의 단어 집합이 {사과, 바나나, 포도}, 다른 글의 단어 집합이 {바나나, 포도, 딸기}이면 자카드 유사도는 {1/2}이다.',
    answer: true,
    reason: '공통 단어는 2개, 서로 다른 단어는 4개이므로 {2/4} = {1/2}이에요.',
    misconceptionTag: 'jaccard_example',
  ),
  ElemConceptOxItem(
    statement: '한 글의 단어 집합이 {사과, 바나나, 포도}, 다른 글의 단어 집합이 {바나나, 포도, 딸기}이면 자카드 유사도는 {1/3}이다.',
    answer: false,
    reason: '분모를 3 + 3 = 6으로 하면 공통 단어를 두 번 세요. 서로 다른 단어는 4개이므로 {2/4} = {1/2}이에요.',
    misconceptionTag: 'jaccard_example_error',
  ),
  ElemConceptOxItem(
    statement: '두 글의 단어 집합이 같으면 공통 단어가 없는 것과 같아서 자카드 유사도는 0이다.',
    answer: false,
    reason: '공통 단어 수와 전체 단어 수가 같아지므로 1이에요.',
    misconceptionTag: 'jaccard_one_error',
  ),
  ElemConceptOxItem(
    statement: '두 글에 공통으로 나온 단어가 없으면 두 글이 완전히 같다는 뜻이므로 자카드 유사도는 1이다.',
    answer: false,
    reason: '공통 단어가 없으면 분자가 0이므로 자카드 유사도는 0이에요.',
    misconceptionTag: 'jaccard_zero',
  ),
  ElemConceptOxItem(
    statement: '자카드 유사도는 분모보다 분자가 클 수 있으므로 1보다 클 수 있다.',
    answer: false,
    reason: '공통 단어 수는 전체 단어 수를 넘지 않으므로 1 이하예요.',
    misconceptionTag: 'jaccard_range_error',
  ),
  ElemConceptOxItem(
    statement: '두 글을 이어 붙인 글의 빈도 벡터는 두 글의 빈도 벡터를 더한 것이다.',
    answer: true,
    reason: '이어 붙이면 각 단어의 횟수가 두 글의 횟수의 합이 돼요.',
    misconceptionTag: 'concat_sum',
  ),
  ElemConceptOxItem(
    statement: '두 글을 이어 붙인 글의 빈도 벡터는 두 글의 빈도 벡터의 각 성분 가운데 큰 값을 고른 것이다.',
    answer: false,
    reason: '큰 값을 고르는 것이 아니라 성분끼리 더해요.',
    misconceptionTag: 'concat_error',
  ),
  ElemConceptOxItem(
    statement: '빈도 벡터 (2, 1, 0)과 (0, 1, 3)인 두 글을 이어 붙이면 빈도 벡터는 (2, 2, 3)이다.',
    answer: true,
    reason: '성분끼리 더하면 (2 + 0, 1 + 1, 0 + 3) = (2, 2, 3)이에요.',
    misconceptionTag: 'concat_example',
  ),
  ElemConceptOxItem(
    statement: '단어 목록에 없는 단어도 빈도 벡터에 새로운 성분으로 추가된다.',
    answer: false,
    reason: '빈도 벡터는 정해 둔 단어 목록의 단어만 세요.',
    misconceptionTag: 'vocabulary_error',
  ),
  ElemConceptOxItem(
    statement: '글이 길어지면 같은 단어라도 나온 횟수가 늘어날 수 있으므로, 길이가 다른 글을 비교할 때는 단어 비율을 쓸 수 있다.',
    answer: true,
    reason: '전체 단어 수로 나누면 글의 길이 차이를 줄일 수 있어요.',
    misconceptionTag: 'length_effect',
  ),
  ElemConceptOxItem(
    statement: '빈도 벡터의 성분은 단어가 빠진 경우를 나타내기 위해 음수가 될 수 있다.',
    answer: false,
    reason: '성분은 단어가 나온 횟수이므로 0 이상이에요.',
    misconceptionTag: 'negative_frequency',
  ),
  ElemConceptOxItem(
    statement: '자카드 유사도는 단어가 나온 횟수가 아니라, 그 단어가 나왔는지 여부만 이용한다.',
    answer: true,
    reason: '단어의 집합으로 비교하므로 같은 단어가 여러 번 나와도 한 번으로 세요.',
    misconceptionTag: 'jaccard_set',
  ),
];

const List<ElemConceptOxItem> _h3AiData02Ox = [
  ElemConceptOxItem(
    statement: '흑백 이미지는 각 픽셀의 밝기를 수로 적은 표, 곧 행렬로 나타낼 수 있다.',
    answer: true,
    reason: '그림의 한 칸이 행렬의 한 성분이에요.',
    misconceptionTag: 'pixel_matrix',
  ),
  ElemConceptOxItem(
    statement: '세로 m픽셀, 가로 n픽셀인 이미지는 m × n 행렬로 나타낸다.',
    answer: true,
    reason: '행렬은 행의 수와 열의 수로 크기를 말하고, 행은 세로 방향이에요.',
    misconceptionTag: 'matrix_size',
  ),
  ElemConceptOxItem(
    statement: '행렬의 크기는 화면 해상도처럼 「가로 × 세로」 순서로 말한다.',
    answer: false,
    reason: '행렬은 「행 × 열」, 곧 세로부터 말해요.',
    misconceptionTag: 'size_order',
  ),
  ElemConceptOxItem(
    statement: '흑백 이미지에서 픽셀 값은 보통 0부터 255까지의 정수로 나타내며, 0은 검정, 255는 흰색이다.',
    answer: true,
    reason: '값이 클수록 밝은 픽셀이에요.',
    misconceptionTag: 'pixel_range',
  ),
  ElemConceptOxItem(
    statement: '흑백 이미지를 반전하면 각 픽셀 값 a는 255 − a로 바뀐다.',
    answer: true,
    reason: '검정은 흰색으로, 흰색은 검정으로 바뀌어요.',
    misconceptionTag: 'inversion',
  ),
  ElemConceptOxItem(
    statement: '흑백 이미지를 반전하면 각 픽셀 값 a는 255 + a로 바뀐다.',
    answer: false,
    reason: '더하면 값이 255를 넘어요. 반전은 255 − a예요.',
    misconceptionTag: 'inversion_error',
  ),
  ElemConceptOxItem(
    statement: '픽셀 값 0을 반전하면 0이 된다.',
    answer: false,
    reason: '255 − 0 = 255이므로 검정이 흰색이 돼요.',
    misconceptionTag: 'inversion_example_error',
  ),
  ElemConceptOxItem(
    statement: '이미지를 밝게 할 때 각 픽셀 값에 k를 더하고, 255를 넘는 칸은 255로 자른다.',
    answer: true,
    reason: '화면은 255보다 밝게 그릴 수 없어요.',
    misconceptionTag: 'brightness',
  ),
  ElemConceptOxItem(
    statement: '이미지를 밝게 할 때 픽셀 값이 255를 넘으면, 넘은 만큼 0부터 다시 센다.',
    answer: false,
    reason: '255를 넘는 칸은 255로 잘라요.',
    misconceptionTag: 'overflow_error',
  ),
  ElemConceptOxItem(
    statement: '픽셀 값 250에 20을 더해 밝게 하면 그 칸의 값은 270이 된다.',
    answer: false,
    reason: '270은 255를 넘으므로 255로 잘라요.',
    misconceptionTag: 'brightness_example',
  ),
  ElemConceptOxItem(
    statement: '두 그림이 얼마나 다른지는 같은 위치에서 값이 다른 칸의 개수로 잴 수 있고, 이 수를 해밍 거리라고 한다.',
    answer: true,
    reason: '다른 칸이 적을수록 두 그림이 비슷해요.',
    misconceptionTag: 'hamming',
  ),
  ElemConceptOxItem(
    statement: '해밍 거리가 0이면 두 그림은 서로 다르다.',
    answer: false,
    reason: '값이 다른 칸이 하나도 없다는 뜻이므로 두 그림은 같아요.',
    misconceptionTag: 'hamming_zero',
  ),
  ElemConceptOxItem(
    statement: '필터를 이미지의 일부에 겹쳐 같은 자리끼리 곱해 더한 값이 합성곱의 한 칸이다.',
    answer: true,
    reason: '겹친 칸과 필터의 내적이 합성곱의 한 칸이 돼요.',
    misconceptionTag: 'convolution',
  ),
  ElemConceptOxItem(
    statement: '필터를 겹치는 자리를 한 칸 밀리게 잡아도 합성곱의 값은 달라지지 않는다.',
    answer: false,
    reason: '겹치는 자리가 밀리면 전혀 다른 값이 나올 수 있으므로 왼쪽 위 칸부터 맞춰요.',
    misconceptionTag: 'filter_shift',
  ),
  ElemConceptOxItem(
    statement: '최대 풀링은 2 × 2 영역에서 가장 큰 값을 고르는 것이다.',
    answer: true,
    reason: '영역의 대표값으로 최댓값을 남겨요.',
    misconceptionTag: 'max_pooling',
  ),
  ElemConceptOxItem(
    statement: '평균 풀링은 2 × 2 영역의 네 값을 더해 2로 나눈 것이다.',
    answer: false,
    reason: '네 값을 더했으므로 4로 나누어요.',
    misconceptionTag: 'average_pooling_error',
  ),
  ElemConceptOxItem(
    statement: '평균 풀링은 2 × 2 영역의 네 값을 더해 4로 나눈 것이다.',
    answer: true,
    reason: '네 값의 평균이에요.',
    misconceptionTag: 'average_pooling',
  ),
  ElemConceptOxItem(
    statement: '2 × 2 영역의 값이 1, 3, 5, 7이면 최대 풀링의 결과는 7이다.',
    answer: true,
    reason: '네 값 가운데 가장 큰 값은 7이에요.',
    misconceptionTag: 'max_example',
  ),
  ElemConceptOxItem(
    statement: '2 × 2 영역의 값이 1, 3, 5, 7이면 평균 풀링의 결과는 4이다.',
    answer: true,
    reason: '(1 + 3 + 5 + 7) ÷ 4 = 4예요.',
    misconceptionTag: 'average_example',
  ),
  ElemConceptOxItem(
    statement: '2 × 2 영역의 값이 1, 3, 5, 7이면 평균 풀링의 결과는 8이다.',
    answer: false,
    reason: '16을 2로 나눈 값이에요. 4로 나누면 4예요.',
    misconceptionTag: 'average_example_error',
  ),
  ElemConceptOxItem(
    statement: '풀링을 하면 이미지의 크기가 커진다.',
    answer: false,
    reason: '2 × 2 영역을 값 하나로 줄이므로 가로와 세로가 절반이 돼요.',
    misconceptionTag: 'pooling_size_error',
  ),
  ElemConceptOxItem(
    statement: '행렬의 성분은 행과 열을 구별하지 않고 위치와 관계없이 크기순으로 나타낸다.',
    answer: false,
    reason: '픽셀의 위치는 몇 번째 행, 몇 번째 열인지로 정해요.',
    misconceptionTag: 'matrix_position_error',
  ),
  ElemConceptOxItem(
    statement: '이미지를 반전한 뒤 다시 반전하면 모든 픽셀이 흰색이 된다.',
    answer: false,
    reason: '255 − (255 − a) = a이므로 원래 이미지로 돌아와요.',
    misconceptionTag: 'double_inversion_error',
  ),
  ElemConceptOxItem(
    statement: '컬러 이미지는 빨강, 초록, 파랑의 세 가지 밝기를 한 픽셀에 담을 수 있다.',
    answer: true,
    reason: '색마다 밝기를 따로 적으면 한 픽셀이 세 개의 수로 나타내져요.',
    misconceptionTag: 'color_channels',
  ),
];

const List<ElemConceptOxItem> _h3AiData03Ox = [
  ElemConceptOxItem(
    statement: '두 벡터 a = (a₁, a₂, …), b = (b₁, b₂, …)의 내적은 a₁b₁ + a₂b₂ + …이다.',
    answer: true,
    reason: '같은 자리의 성분끼리 곱해 모두 더해요.',
    misconceptionTag: 'dot_def',
  ),
  ElemConceptOxItem(
    statement: '빈도 벡터 두 개의 내적의 결과는 새로운 빈도 벡터이다.',
    answer: false,
    reason: '내적의 결과는 벡터가 아니라 수 하나예요.',
    misconceptionTag: 'dot_scalar_doc',
  ),
  ElemConceptOxItem(
    statement: 'a = (1, 2, 3), b = (4, 0, 1)이면 a · b = 7이다.',
    answer: true,
    reason: '1 × 4 + 2 × 0 + 3 × 1 = 7이에요.',
    misconceptionTag: 'dot_example',
  ),
  ElemConceptOxItem(
    statement: '코사인 유사도는 두 벡터가 이루는 각의 코사인 값이며, {a · b/|a||b|}로 구한다.',
    answer: true,
    reason: '크기로 나누어 방향만 비교하는 값이에요.',
    misconceptionTag: 'cosine_def',
  ),
  ElemConceptOxItem(
    statement: '내적이 클수록 두 벡터의 방향이 비슷하다고 볼 수 있으므로, 문서의 길이는 생각하지 않아도 된다.',
    answer: false,
    reason: '긴 벡터일수록 내적이 커지므로, 크기로 나눈 코사인 유사도로 방향만 비교해요.',
    misconceptionTag: 'dot_length',
  ),
  ElemConceptOxItem(
    statement: '벡터 a를 양수 2배로 바꾸어도 코사인 유사도는 변하지 않는다.',
    answer: true,
    reason: '분자와 분모가 모두 2배가 되어 약분되므로 cos(2a, b) = cos(a, b)예요.',
    misconceptionTag: 'positive_scale',
  ),
  ElemConceptOxItem(
    statement: '벡터 a를 음수배로 바꾸어도 코사인 유사도의 부호는 변하지 않는다.',
    answer: false,
    reason: '음수배하면 방향이 반대가 되어 코사인 유사도의 부호가 바뀌어요.',
    misconceptionTag: 'negative_scale',
  ),
  ElemConceptOxItem(
    statement: '두 벡터가 서로 수직이면 코사인 유사도는 0이다.',
    answer: true,
    reason: '수직이면 내적이 0이므로 코사인 유사도도 0이에요.',
    misconceptionTag: 'perpendicular_cosine',
  ),
  ElemConceptOxItem(
    statement: '코사인 유사도가 0이면 두 벡터는 서로 수직이다.',
    answer: true,
    reason: '코사인 유사도가 0이면 내적이 0이고, 내적이 0이면 수직이에요.',
    misconceptionTag: 'cosine_zero',
  ),
  ElemConceptOxItem(
    statement: '코사인 유사도는 벡터의 크기에 따라 −1보다 작거나 1보다 클 수 있다.',
    answer: false,
    reason: '코사인 값은 −1과 1 사이예요.',
    misconceptionTag: 'cosine_range_error',
  ),
  ElemConceptOxItem(
    statement: '두 벡터의 방향이 같으면 코사인 유사도는 0이다.',
    answer: false,
    reason: '이루는 각이 0이고 cos 0 = 1이에요.',
    misconceptionTag: 'same_direction_error',
  ),
  ElemConceptOxItem(
    statement: '두 벡터의 방향이 반대이면 코사인 유사도는 1이다.',
    answer: false,
    reason: '이루는 각이 π이고 cos π = −1이에요.',
    misconceptionTag: 'opposite_direction',
  ),
  ElemConceptOxItem(
    statement: '빈도 벡터는 성분이 모두 0 이상이므로, 두 빈도 벡터의 코사인 유사도는 음수가 될 수 없다.',
    answer: true,
    reason: '내적이 0 이상이므로 코사인 유사도도 0 이상이고, 가장 작아도 0이에요.',
    misconceptionTag: 'frequency_nonnegative',
  ),
  ElemConceptOxItem(
    statement: '빈도 벡터끼리의 코사인 유사도는 −1까지 작아질 수 있다.',
    answer: false,
    reason: '성분이 모두 0 이상이라 내적이 음수가 되지 않으므로, 가장 작아도 0이에요.',
    misconceptionTag: 'frequency_negative_error',
  ),
  ElemConceptOxItem(
    statement: '검색에서는 질문과 코사인 유사도가 가장 작은 문서를 가장 비슷한 문서로 고른다.',
    answer: false,
    reason: '코사인 유사도가 클수록 방향이 비슷하므로, 가장 큰 문서를 골라요.',
    misconceptionTag: 'search_error',
  ),
  ElemConceptOxItem(
    statement: '내적이 가장 큰 문서와 코사인 유사도가 가장 큰 문서는 같다.',
    answer: false,
    reason: '길이가 긴 문서가 내적에서 유리하므로, 두 기준이 고르는 문서가 다를 수 있어요.',
    misconceptionTag: 'dot_vs_cosine',
  ),
  ElemConceptOxItem(
    statement: 'a = (1, 0), b = (1, 1)의 코사인 유사도는 {1/√{2}}이다.',
    answer: true,
    reason: '내적은 1, 크기는 1과 √{2}이므로 {1/√{2}}이에요.',
    misconceptionTag: 'cosine_example',
  ),
  ElemConceptOxItem(
    statement: 'a = (1, 0), b = (0, 1)의 코사인 유사도는 1이다.',
    answer: false,
    reason: '내적이 0이므로 코사인 유사도는 0이고, 두 벡터는 수직이에요.',
    misconceptionTag: 'cosine_example_error',
  ),
  ElemConceptOxItem(
    statement: '코사인 유사도는 두 벡터의 크기보다 방향이 얼마나 비슷한지를 나타낸다.',
    answer: true,
    reason: '크기로 나누었기 때문에 크기의 영향이 사라져요.',
    misconceptionTag: 'direction_only',
  ),
  ElemConceptOxItem(
    statement: '두 벡터의 내적은 a · b = |a||b|cos θ로도 나타낼 수 있다.',
    answer: true,
    reason: '성분으로 구한 내적과 각으로 구한 내적은 같아요.',
    misconceptionTag: 'dot_angle',
  ),
  ElemConceptOxItem(
    statement: '문서가 길어져 빈도 벡터의 모든 성분이 2배가 되면, 그 문서와 질문의 코사인 유사도는 2배가 된다.',
    answer: false,
    reason: '양수배해도 코사인 유사도는 변하지 않아요.',
    misconceptionTag: 'scale_double',
  ),
  ElemConceptOxItem(
    statement: '영벡터는 크기가 0이므로 코사인 유사도를 구할 때 분모가 0이 되어 코사인 유사도를 정할 수 없다.',
    answer: true,
    reason: '분모에 |a||b|가 있으므로 영벡터와는 코사인 유사도를 정의하지 않아요.',
    misconceptionTag: 'zero_vector',
  ),
  ElemConceptOxItem(
    statement: 'a = (2, 0), b = (5, 0)의 코사인 유사도는 1이다.',
    answer: true,
    reason: '두 벡터는 방향이 같고 크기만 다르므로 코사인 유사도는 1이에요.',
    misconceptionTag: 'same_direction_example',
  ),
  ElemConceptOxItem(
    statement: 'a = (2, 0), b = (5, 0)의 내적은 코사인 유사도와 같은 1이다.',
    answer: false,
    reason: '내적은 2 × 5 = 10이고, 코사인 유사도는 1이에요.',
    misconceptionTag: 'dot_vs_cosine_example',
  ),
];
