/// 고1 응용·심화 유형 끝 OX (유형별 2~4문항).
///
/// 키: 대단원 id → 레벨 번호 → 유형 목록에서의 순번(0부터).
/// 고난도 300제 02~05권 추가 유형(hard_addon 슬롯)은 넣지 않는다.
/// [ElemAdvancedStudyCatalog.plans]가 돌려준 계획에 [attachHighSchoolAdvTypeOx]로 붙인다.
library;

import '../../domain/elem_advanced.dart';
import '../../domain/elem_advanced_study.dart';
import '../../domain/elem_concept_ox.dart';
import 'adv_type_ox_h2.dart';
import 'adv_type_ox_h3.dart';

const Map<String, Map<int, Map<int, List<ElemConceptOxItem>>>> advTypeOxH1 = {
  'h1-set': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '〈보기〉의 ㄱ·ㄴ·ㄷ은 하나씩 참·거짓을 판단한 뒤, 마지막에 참인 것의 조합을 고른다.',
          answer: true,
          reason: '보기 번호부터 보면 헷갈리기 쉬워요. ㄱ, ㄴ, ㄷ 옆에 참·거짓을 먼저 적고 조합을 골라요.',
          misconceptionTag: 'h1_set_ox_each_statement',
        ),
        ElemConceptOxItem(
          statement: '조건제시법으로 주어진 집합은 원소나열법으로 바꾸지 않고는 교집합이나 합집합을 구할 수 없다.',
          answer: false,
          reason: '원소나열법으로 바꾸면 편하지만, 조건의 관계를 이용해도 교집합·합집합을 구할 수 있어요.',
          misconceptionTag: 'h1_set_ox_roster_required',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '{1, 2, 3, 4, 5}의 부분집합 중 1은 반드시 포함하고 2는 반드시 포함하지 않는 것은, 남은 원소 3개로 2³개를 센다.',
          answer: true,
          reason: '1과 2는 이미 정해졌으므로 넣을지 말지 정할 원소는 3, 4, 5의 3개예요.',
          misconceptionTag: 'h1_set_ox_fixed_elements',
        ),
        ElemConceptOxItem(
          statement: '「반드시 제외하는 원소」가 있어도 부분집합의 개수는 전체 원소의 개수로 2ⁿ을 계산한다.',
          answer: false,
          reason: '반드시 포함하는 원소와 반드시 제외하는 원소는 모두 빼고, 남은 원소의 개수로 2ⁿ을 계산해요.',
          misconceptionTag: 'h1_set_ox_exclude_counted',
        ),
        ElemConceptOxItem(
          statement: '「특정 원소를 적어도 하나 포함하는 부분집합」은 전체 부분집합에서 그 원소를 하나도 포함하지 않는 부분집합을 빼서 셀 수 있다.',
          answer: true,
          reason: '「적어도 하나」의 반대는 「하나도 없음」이라서, 여사건으로 세면 경우가 줄어요.',
          misconceptionTag: 'h1_set_ox_at_least_complement',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '「1 또는 2를 원소로 갖는 부분집합」의 개수를 셀 때, 1을 갖는 것의 개수와 2를 갖는 것의 개수를 그냥 더하면 둘 다 갖는 것이 두 번 세어진다.',
          answer: true,
          reason: '두 조건을 모두 만족하는 부분집합이 양쪽에 들어가므로, 겹친 만큼 한 번 빼야 해요.',
          misconceptionTag: 'h1_set_ox_double_count',
        ),
        ElemConceptOxItem(
          statement: '「1 또는 2를 원소로 갖는 부분집합」의 개수는 전체 부분집합에서 1과 2를 모두 갖지 않는 부분집합을 빼서 구할 수 없다.',
          answer: false,
          reason: '「1 또는 2를 가짐」의 반대는 「1과 2를 모두 갖지 않음」이므로, 전체에서 빼는 풀이가 맞아요.',
          misconceptionTag: 'h1_set_ox_or_complement',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '「A − B = ∅이면 A = B이다」는 A = {1}, B = {1, 2}를 넣어 보면 거짓임을 알 수 있다.',
          answer: true,
          reason: 'A − B = ∅이지만 A ≠ B이므로 반례가 돼요. A − B = ∅은 A ⊂ B와 같은 말이에요.',
          misconceptionTag: 'h1_set_ox_counterexample',
        ),
        ElemConceptOxItem(
          statement: '어떤 집합의 법칙이 성립하지 않음을 보이려면, 가능한 집합을 모두 확인해야 한다.',
          answer: false,
          reason: '성립하지 않음은 반례 하나만 찾으면 충분해요. 반례는 원소 한두 개짜리 작은 집합으로 만들면 빨라요.',
          misconceptionTag: 'h1_set_ox_all_cases',
        ),
        ElemConceptOxItem(
          statement: 'A ⊂ B이면 여집합을 취한 Bᶜ ⊂ Aᶜ가 성립한다.',
          answer: true,
          reason: '여집합을 취하면 포함 관계의 방향이 뒤집혀요.',
          misconceptionTag: 'h1_set_ox_complement_reverse',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: 'n(A ∩ B)의 최댓값은 n(A)와 n(B) 중 작은 쪽이다.',
          answer: true,
          reason: '교집합은 두 집합 어느 쪽보다 클 수 없고, 작은 집합이 큰 집합 안에 들어가면 그 크기가 돼요.',
          misconceptionTag: 'h1_set_ox_intersection_max',
        ),
        ElemConceptOxItem(
          statement: 'n(A ∩ B)의 최솟값은 n(A) + n(B) − n(U)가 음수이면 그 음수로 둔다.',
          answer: false,
          reason: '원소의 개수는 음수가 될 수 없어요. n(A) + n(B) − n(U)가 음수이면 최솟값은 0이에요.',
          misconceptionTag: 'h1_set_ox_intersection_min_negative',
        ),
        ElemConceptOxItem(
          statement: 'n(A ∩ B)가 최소가 되는 것은 A ∪ B가 전체집합 U를 가득 채울 때이다.',
          answer: true,
          reason: 'n(A ∩ B) = n(A) + n(B) − n(A ∪ B)이므로, 합집합이 클수록 교집합은 작아져요.',
          misconceptionTag: 'h1_set_ox_union_full',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '세 집합의 벤 다이어그램은 셋이 모두 겹친 가운데 칸부터 바깥쪽으로 채우면 편하다.',
          answer: true,
          reason: '가운데 칸을 먼저 정해야 둘만 겹친 칸, 하나에만 속한 칸을 차례로 채울 수 있어요.',
          misconceptionTag: 'h1_set_ox_center_first',
        ),
        ElemConceptOxItem(
          statement: 'n(A ∪ B ∪ C) = n(A) + n(B) + n(C) − n(A ∩ B) − n(B ∩ C) − n(C ∩ A)이다.',
          answer: false,
          reason: '셋이 모두 겹친 부분이 빠지므로 n(A ∩ B ∩ C)를 다시 더해야 해요.',
          misconceptionTag: 'h1_set_ox_triple_inclusion',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '자연수 k의 배수의 집합을 Aₖ라 할 때, A₆ ⊂ A₂이다.',
          answer: true,
          reason: '6의 배수는 모두 2의 배수이므로 A₆의 원소는 A₂ 안에 들어가요.',
          misconceptionTag: 'h1_set_ox_multiple_inclusion',
        ),
        ElemConceptOxItem(
          statement: 'A₄ ∩ A₆ = A₂₄이다.',
          answer: false,
          reason: '교집합은 4와 6의 공배수의 집합이고, 최소공배수는 12이므로 A₁₂예요. 24로 두면 12, 36을 놓쳐요.',
          misconceptionTag: 'h1_set_ox_lcm_product',
        ),
        ElemConceptOxItem(
          statement: 'A₂ ∪ A₃ = A₁이다.',
          answer: false,
          reason: '1이나 5는 2의 배수도 3의 배수도 아니지만 A₁에는 들어 있어요.',
          misconceptionTag: 'h1_set_ox_union_multiples',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '홀수와 짝수를 각각 적어도 하나씩 갖는 부분집합은, 홀수 쪽 경우의 수와 짝수 쪽 경우의 수를 곱해서 셀 수 있다.',
          answer: true,
          reason: '홀수에서 고르는 것과 짝수에서 고르는 것은 서로 영향을 주지 않으므로 각각 세어 곱해요.',
          misconceptionTag: 'h1_set_ox_each_at_least_product',
        ),
        ElemConceptOxItem(
          statement: '전체에서 「홀수가 없는 것」과 「짝수가 없는 것」을 뺄 때, 공집합은 한 번만 빠지므로 다시 더하지 않는다.',
          answer: false,
          reason: '공집합은 두 경우 모두에 들어 있어 두 번 빠지므로, 한 번 다시 더해야 해요.',
          misconceptionTag: 'h1_set_ox_empty_twice',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'Aᶜ ∩ Bᶜ = (A ∪ B)ᶜ이다.',
          answer: true,
          reason: '드모르간 법칙에 따라 여집합끼리의 교집합은 합집합의 여집합이에요.',
          misconceptionTag: 'h1_set_ox_demorgan',
        ),
        ElemConceptOxItem(
          statement: 'Aᶜ ∪ Bᶜ = (A ∪ B)ᶜ이다.',
          answer: false,
          reason: '여집합끼리의 합집합은 교집합의 여집합, 곧 (A ∩ B)ᶜ예요.',
          misconceptionTag: 'h1_set_ox_demorgan_swap',
        ),
      ],
    },
  },
  'h1-prop': {
    3: {
      0: [
        ElemConceptOxItem(
          statement: 'p → q가 참이면 그 역 q → p도 참이다.',
          answer: false,
          reason: 'P = {1}, Q = {1, 2}이면 P ⊂ Q이지만 Q ⊄ P이므로 역은 거짓이에요.',
          misconceptionTag: 'h1_prop_ox_converse',
        ),
        ElemConceptOxItem(
          statement: '명제의 역과 대우는 서로 참·거짓이 같다.',
          answer: false,
          reason: '원래 명제와 참·거짓이 같은 것은 대우이고, 역과 참·거짓이 같은 것은 이예요. 예를 들어 「x = 2이면 x² = 4이다」의 역은 거짓, 대우는 참이에요.',
          misconceptionTag: 'h1_prop_ox_converse_contrapositive',
        ),
        ElemConceptOxItem(
          statement: 'P ∪ Q = P이면 Q ⊂ P이다.',
          answer: true,
          reason: '합집합이 P와 같다는 것은 Q의 원소가 모두 P에 들어 있다는 뜻이에요. P ∩ Q = P일 때는 P ⊂ Q예요.',
          misconceptionTag: 'h1_prop_ox_union_inclusion',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: 'x > 0일 때 x + {1/x} ≥ 2와 x + {4/x} ≥ 4를 곱하면 (x + {1/x})(x + {4/x})의 최솟값은 8이다.',
          answer: false,
          reason: '앞은 x = 1, 뒤는 x = 2에서 등호가 되어 동시에 등호가 될 수 없어요. 전개하면 최솟값은 9예요.',
          misconceptionTag: 'h1_prop_ox_equality_together',
        ),
        ElemConceptOxItem(
          statement: '산술·기하평균으로 구한 값이 최솟값이 되려면, 등호가 실제로 성립하는 값이 있어야 한다.',
          answer: true,
          reason: '등호가 성립하는 경우가 없으면 그 값보다 큰 값만 가지므로 최솟값이라고 할 수 없어요.',
          misconceptionTag: 'h1_prop_ox_equality_exists',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '「어떤 실수 x에 대하여 f(x) < 0」의 부정은 「모든 실수 x에 대하여 f(x) ≥ 0」이다.',
          answer: true,
          reason: '「어떤」의 부정은 「모든」이고, < 0의 부정은 ≥ 0이에요.',
          misconceptionTag: 'h1_prop_ox_negation_some',
        ),
        ElemConceptOxItem(
          statement: '「어떤 실수 x에 대하여 f(x) < 0」의 부정은 「모든 실수 x에 대하여 f(x) < 0」이다.',
          answer: false,
          reason: '부등호의 방향과 등호까지 함께 바꿔야 하므로, 부정은 「모든 실수 x에 대하여 f(x) ≥ 0」이에요.',
          misconceptionTag: 'h1_prop_ox_negation_inequality',
        ),
      ],
    },
  },
  'h1-line': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '삼각형의 무게중심의 좌표는 세 꼭짓점의 x좌표의 평균과 y좌표의 평균이다.',
          answer: true,
          reason: '무게중심은 세 꼭짓점 좌표의 평균으로 구해요.',
          misconceptionTag: 'h1_line_ox_centroid_average',
        ),
        ElemConceptOxItem(
          statement: '세 변의 길이만으로는 삼각형이 직각삼각형인지 판단할 수 없다.',
          answer: false,
          reason: '가장 긴 변을 c라 할 때 a² + b² = c²이면 직각삼각형이라는 피타고라스 정리의 역을 쓸 수 있어요.',
          misconceptionTag: 'h1_line_ox_right_triangle',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '정점을 지나는 직선이 선분과 만날 때, 기울기의 경계는 정점과 선분의 양 끝점을 잇는 직선의 기울기이다.',
          answer: true,
          reason: '직선이 선분의 끝점을 지날 때가 만나는 범위의 경계예요.',
          misconceptionTag: 'h1_line_ox_slope_boundary',
        ),
        ElemConceptOxItem(
          statement: '정점을 지나는 직선이 선분과 만날 때, 기울기의 범위는 선분의 위치와 관계없이 한 구간으로 이어진다.',
          answer: false,
          reason: '선분이 정점을 지나는 세로 방향 쪽에 걸치면 기울기가 한없이 커지는 순간이 생겨 범위가 두 조각으로 나뉠 수 있어요.',
          misconceptionTag: 'h1_line_ox_slope_split',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '삼각형 ABC에서 M이 변 BC의 중점이면 AB² + AC² = 2(AM² + BM²)이다.',
          answer: true,
          reason: '중선 정리예요. 중선의 길이를 구할 때 좌표를 쓰지 않고도 쓸 수 있어요.',
          misconceptionTag: 'h1_line_ox_median_theorem',
        ),
        ElemConceptOxItem(
          statement: '중선의 길이는 좌표를 써서 중점까지의 거리를 구하는 방법으로는 구할 수 없다.',
          answer: false,
          reason: '중점의 좌표를 구한 뒤 거리 공식으로 중선의 길이를 구할 수 있어요. 중선 정리와 같은 답이 나와요.',
          misconceptionTag: 'h1_line_ox_median_coordinate',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '(x − p)k + (y − q) = 0 꼴로 정리되는 직선은 k의 값에 관계없이 점 (p, q)를 지난다.',
          answer: true,
          reason: 'x = p, y = q를 넣으면 k에 관계없이 0 = 0이 되어 성립해요.',
          misconceptionTag: 'h1_line_ox_fixed_point',
        ),
        ElemConceptOxItem(
          statement: 'k가 들어 있는 직선의 방정식은 k로 묶지 않아도 k의 값에 관계없이 지나는 점을 바로 읽을 수 있다.',
          answer: false,
          reason: 'k로 묶어 (x − p)k + (y − q) = 0 꼴로 정리해야 고정된 점 (p, q)가 드러나요.',
          misconceptionTag: 'h1_line_ox_group_k',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '두 직선 l₁ = 0, l₂ = 0의 교점을 지나는 직선은 l₁ + kl₂ = 0 꼴로 나타낼 수 있다.',
          answer: true,
          reason: '교점의 좌표를 넣으면 l₁과 l₂가 모두 0이므로 k에 관계없이 성립해요.',
          misconceptionTag: 'h1_line_ox_pencil',
        ),
        ElemConceptOxItem(
          statement: 'l₁ + kl₂ = 0 꼴로는 직선 l₂ = 0 자신도 나타낼 수 있다.',
          answer: false,
          reason: 'k에 어떤 값을 넣어도 l₂ = 0은 나오지 않아요. 답이 l₂ 자신일 수 있는지 따로 확인해요.',
          misconceptionTag: 'h1_line_ox_pencil_l2',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '두 직선이 수직이면 두 기울기의 곱은 −1이다. 단, 두 직선 모두 기울기가 있을 때이다.',
          answer: true,
          reason: '기울기가 있는 두 직선의 수직 조건이에요. 한 직선이 y축에 평행하면 다른 직선은 x축에 평행해요.',
          misconceptionTag: 'h1_line_ox_perpendicular_slope',
        ),
        ElemConceptOxItem(
          statement: '문자 계수가 있는 두 직선의 수직 조건은 기울기를 쓰지 않고는 세울 수 없다.',
          answer: false,
          reason: 'ax + by + c = 0, a′x + b′y + c′ = 0이면 aa′ + bb′ = 0으로 기울기 없이도 수직 조건을 세울 수 있어요.',
          misconceptionTag: 'h1_line_ox_general_perpendicular',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '점 (x₁, y₁)과 직선 ax + by + c = 0 사이의 거리는 {|ax₁ + by₁ + c|/√{a² + b²}}이다.',
          answer: true,
          reason: '점과 직선 사이의 거리 공식이에요. 직선의 방정식은 한쪽을 0으로 정리한 뒤 대입해요.',
          misconceptionTag: 'h1_line_ox_point_line_distance',
        ),
        ElemConceptOxItem(
          statement: '점과 직선 사이의 거리 공식에서 분모는 √{a² + b²} 대신 a² + b²이다.',
          answer: false,
          reason: '분모는 √{a² + b²}이에요. 제곱을 그대로 두면 거리의 단위가 맞지 않아요.',
          misconceptionTag: 'h1_line_ox_distance_denominator',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '직선 위의 한 점을 거쳐 같은 쪽의 두 점을 잇는 최단 거리는, 한 점을 그 직선에 대하여 대칭이동해 곧게 펴서 구한다.',
          answer: true,
          reason: '대칭이동하면 꺾인 길이 곧은 선분이 되어, 두 점 사이의 거리가 최단 거리가 돼요.',
          misconceptionTag: 'h1_line_ox_reflection_shortest',
        ),
        ElemConceptOxItem(
          statement: '두 점이 직선의 반대쪽에 있을 때도, 한 점을 대칭이동해야 최단 거리를 구할 수 있다.',
          answer: false,
          reason: '반대쪽에 있으면 두 점을 잇는 선분이 직선과 만나므로, 그 선분의 길이가 바로 최단 거리예요.',
          misconceptionTag: 'h1_line_ox_opposite_side',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '두 직선에서 같은 거리에 있는 점의 자취는 두 직선이 이루는 각의 이등분선이다.',
          answer: true,
          reason: '거리 공식을 쓰면 절댓값이 든 방정식이 되고, 절댓값을 풀면 이등분선 두 개가 나와요.',
          misconceptionTag: 'h1_line_ox_bisector',
        ),
        ElemConceptOxItem(
          statement: '두 직선에서 같은 거리에 있는 점의 자취는 직선 하나뿐이다.',
          answer: false,
          reason: '절댓값 방정식은 두 경우로 나뉘므로, 서로 수직인 이등분선 두 개가 나와요.',
          misconceptionTag: 'h1_line_ox_bisector_two',
        ),
      ],
    },
  },
  'h1-circle': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: 'x² + y² + Ax + By + C = 0은 완전제곱식으로 고치면 중심 (−{A/2}, −{B/2})를 읽을 수 있다.',
          answer: true,
          reason: '(x + {A/2})² + (y + {B/2})² = {A² + B² − 4C/4}이므로 중심의 부호는 A, B와 반대예요.',
          misconceptionTag: 'h1_circle_ox_general_center',
        ),
        ElemConceptOxItem(
          statement: 'x² + y² + Ax + By + C = 0이 나타내는 원의 반지름은 {A² + B² − 4C/4}이다.',
          answer: false,
          reason: '오른쪽 값은 반지름의 제곱이에요. 반지름은 그 값의 양의 제곱근이에요.',
          misconceptionTag: 'h1_circle_ox_radius_squared',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '원 밖의 한 점에서 원 위의 점까지의 거리의 최댓값과 최솟값은, 그 점과 중심 사이의 거리를 d라 할 때 d + r와 d − r이다.',
          answer: true,
          reason: '중심을 지나는 직선 위에서 원과 만나는 두 점이 가장 먼 점과 가장 가까운 점이에요.',
          misconceptionTag: 'h1_circle_ox_distance_pm_r',
        ),
        ElemConceptOxItem(
          statement: '한 점에서 원 위의 점까지의 거리의 최솟값은, 그 점이 원 안에 있어도 d − r이다.',
          answer: false,
          reason: '점이 원 안에 있으면 중심까지의 거리보다 반지름이 커서, 최솟값은 r − d로 써요.',
          misconceptionTag: 'h1_circle_ox_inside_min',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '원의 중심에서 현까지의 거리를 d라 하면 현의 길이는 2√{r² − d²}이다.',
          answer: true,
          reason: '중심에서 현에 내린 수선은 현을 이등분하므로, 반쪽 길이 √{r² − d²}의 2배예요.',
          misconceptionTag: 'h1_circle_ox_chord_length',
        ),
        ElemConceptOxItem(
          statement: '현의 길이를 구할 때 √{r² − d²}은 현 전체의 길이이다.',
          answer: false,
          reason: '√{r² − d²}은 현의 반쪽 길이이므로 2를 곱해야 현의 길이예요.',
          misconceptionTag: 'h1_circle_ox_half_chord',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '원의 중심과 직선 사이의 거리 d가 반지름 r와 같으면 원과 직선은 한 점에서 만난다.',
          answer: true,
          reason: 'd = r이면 접하고, d < r이면 두 점에서 만나며, d > r이면 만나지 않아요.',
          misconceptionTag: 'h1_circle_ox_tangent_distance',
        ),
        ElemConceptOxItem(
          statement: 'd > r이면 원과 직선은 한 점에서 만난다.',
          answer: false,
          reason: '중심에서 직선까지의 거리가 반지름보다 크면 직선은 원에 닿지 않아요.',
          misconceptionTag: 'h1_circle_ox_no_intersection',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '원 밖의 점에서 그은 접선을 y = m(x − x₀) + y₀로 놓을 때, y축에 평행한 접선은 놓칠 수 있다.',
          answer: true,
          reason: 'y축에 평행한 직선은 기울기가 없으므로 m으로 나타낼 수 없어요. 따로 확인해요.',
          misconceptionTag: 'h1_circle_ox_vertical_tangent',
        ),
        ElemConceptOxItem(
          statement: '원 밖의 점에서 그은 두 접선이 서로 수직이면, 그 점과 중심 사이의 거리는 반지름과 같다.',
          answer: false,
          reason: '두 접선과 두 반지름이 정사각형을 이루므로, 중심까지의 거리는 √{2} × r예요.',
          misconceptionTag: 'h1_circle_ox_perpendicular_tangents',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '직선이 원에 접할 조건은, 직선을 원의 방정식에 대입한 이차방정식의 판별식이 0인 것과 같다.',
          answer: true,
          reason: '한 점에서 만나려면 교점의 x좌표가 중근이어야 하므로 판별식이 0이에요. d = r와도 같아요.',
          misconceptionTag: 'h1_circle_ox_discriminant_zero',
        ),
        ElemConceptOxItem(
          statement: '직선이 원에 접할 조건은 판별식이 0보다 큰 것이다.',
          answer: false,
          reason: '판별식이 0보다 크면 서로 다른 두 점에서 만나요. 접할 때는 판별식이 0이에요.',
          misconceptionTag: 'h1_circle_ox_discriminant_positive',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '두 원의 방정식을 일반형으로 맞춘 뒤 변끼리 빼면, 두 원의 공통현을 품은 직선의 방정식이 나온다.',
          answer: true,
          reason: '두 교점은 두 방정식을 모두 만족하므로, 뺀 식도 만족해요. 뺀 식은 일차식이에요.',
          misconceptionTag: 'h1_circle_ox_common_chord_subtract',
        ),
        ElemConceptOxItem(
          statement: '공통현의 길이는 중심에서 공통현까지의 거리를 d라 할 때 √{r² − d²}이다.',
          answer: false,
          reason: '√{r² − d²}은 공통현의 반쪽 길이이므로 2√{r² − d²}이 공통현의 길이예요.',
          misconceptionTag: 'h1_circle_ox_common_chord_half',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '원 위의 점 (x, y)에 대하여 ax + by의 최대·최소는 직선 ax + by = k가 원과 만나는 k의 범위에서 구한다.',
          answer: true,
          reason: '직선이 원과 만나는 경계, 곧 접할 때의 k가 최대·최소예요.',
          misconceptionTag: 'h1_circle_ox_linear_extreme',
        ),
        ElemConceptOxItem(
          statement: '원 위의 점 P와 원 밖의 두 점 A, B로 만든 삼각형 ABP의 넓이가 최대인 것은, 직선 AB에 수직인 접선에서이다.',
          answer: false,
          reason: '밑변 AB가 고정이면 높이가 가장 클 때 넓이가 최대이고, 그 높이는 직선 AB와 평행한 접선에서 나와요.',
          misconceptionTag: 'h1_circle_ox_area_parallel_tangent',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '원 x² + y² = r² 밖의 점 (x₀, y₀)를 x₁x + y₁y = r²에 넣으면, 그 점에서 그은 접선의 방정식이 나온다.',
          answer: false,
          reason: 'x₁x + y₁y = r²은 접점이 원 위에 있을 때의 접선이에요. 원 밖의 점을 넣으면 두 접점을 잇는 직선이 나와요.',
          misconceptionTag: 'h1_circle_ox_external_point_formula',
        ),
        ElemConceptOxItem(
          statement: '원 밖의 점에서 그은 두 접선의 기울기는 부호가 반대일 수 있으므로, 기울기의 곱을 구할 때 부호를 확인한다.',
          answer: true,
          reason: 'm²의 값만 보고 곱을 양수로 두면 틀릴 수 있어요. 두 기울기가 서로 다른 부호이면 곱은 음수예요.',
          misconceptionTag: 'h1_circle_ox_slope_product_sign',
        ),
      ],
    },
  },
  'h1-movement': {
    3: {
      0: [
        ElemConceptOxItem(
          statement: '평행이동과 대칭이동은 순서를 바꾸어도 결과가 같다.',
          answer: false,
          reason: '순서를 바꾸면 대칭축에 수직인 방향의 이동량 부호가 달라질 수 있어요.',
          misconceptionTag: 'h1_mov_ox_order',
        ),
        ElemConceptOxItem(
          statement: '이동한 도착점에서 출발점을 거꾸로 찾을 때는 마지막 이동부터 반대로 되돌린다.',
          answer: true,
          reason: '마지막 대칭을 먼저 되돌린 뒤 이동량을 빼면 출발점을 찾을 수 있어요.',
          misconceptionTag: 'h1_mov_ox_reverse',
        ),
        ElemConceptOxItem(
          statement: '도형의 방정식을 x축 방향으로 a만큼 평행이동하면 x 대신 x − a를 넣는다.',
          answer: true,
          reason: '점은 (x, y) → (x + a, y)로 더하지만, 도형의 식에서는 새 좌표에서 이동량을 빼서 넣어요.',
          misconceptionTag: 'h1_mov_ox_equation_shift',
        ),
      ],
    },
    5: {
      0: [
        ElemConceptOxItem(
          statement: '두 방법의 대칭축이 서로 다를 때, 두 번째 방법의 평행이동 벡터는 첫 방법의 도착점에서 두 번째 방법의 중간점을 빼서 구한다.',
          answer: true,
          reason: '중간점은 두 번째 방법에서 먼저 대칭한 점이에요. 도착점 − 중간점이 필요한 이동 벡터예요.',
          misconceptionTag: 'h1_mov_ox_target_minus_mid',
        ),
        ElemConceptOxItem(
          statement: '두 방법의 대칭축이 서로 달라도, 이동 벡터의 두 성분을 서로 바꾸기만 하면 같은 도착점에 이른다.',
          answer: false,
          reason: '대칭축이 다르면 출발점 좌표의 영향이 달라져요. 도착점과 중간점을 좌표로 적어 차를 구해야 해요.',
          misconceptionTag: 'h1_mov_ox_swap_components',
        ),
      ],
    },
  },
  'h1-polynomial': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: 'P(x)를 x − 1로 나눈 몫을 Q(x)라 하면 P(1) = Q(1)이다.',
          answer: false,
          reason: 'P(x) = (x − 1)Q(x) + P(1)이므로 P(1)은 나머지의 값이에요. Q(1)과는 일반적으로 달라요.',
          misconceptionTag: 'h1_poly_ox_quotient_value',
        ),
        ElemConceptOxItem(
          statement: '일차식으로 나눈 두 몫의 차가 주어지면, P(x)를 계수에 문자를 둔 식으로 놓고 두 몫을 나타내 빼는 방법이 있다.',
          answer: true,
          reason: '두 몫을 따로 문자로 놓으면 미지수가 늘어나요. P(x) 하나로 잡으면 두 몫이 함께 묶여요.',
          misconceptionTag: 'h1_poly_ox_quotient_difference',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '두 다항식 f(x), g(x)의 공통인수는 두 식의 차 f(x) − g(x)도 나눈다.',
          answer: true,
          reason: '공통인수로 각각 나누어떨어지면 그 차도 나누어떨어져요. 차를 구하면 미지수가 사라지는 경우가 많아요.',
          misconceptionTag: 'h1_poly_ox_common_factor_difference',
        ),
        ElemConceptOxItem(
          statement: '두 다항식의 공통인수는 두 식의 합은 나누지만, 두 식의 차는 나누지 않는다.',
          answer: false,
          reason: '공통인수는 두 식의 합과 차를 모두 나눠요.',
          misconceptionTag: 'h1_poly_ox_common_factor_sum',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '모든 실수 x에 대하여 P(a − x) = P(x + b)이면, y = P(x)의 그래프는 직선 x = {a + b/2}에 대하여 대칭이다.',
          answer: true,
          reason: '두 입력 a − x와 x + b의 평균은 x에 관계없이 {a + b/2}이므로 그 직선이 대칭축이에요.',
          misconceptionTag: 'h1_poly_ox_symmetry_axis',
        ),
        ElemConceptOxItem(
          statement: '모든 실수 x에 대하여 P(3 − x) = P(x + 1)이면, y = P(x)의 그래프는 직선 x = 3에 대하여 대칭이다.',
          answer: false,
          reason: '3 − x와 x + 1의 평균은 {4/2} = 2이므로 대칭축은 x = 2예요.',
          misconceptionTag: 'h1_poly_ox_symmetry_endpoint',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: 'P(x)를 x² + x + 1로 나눈 나머지와 x² − x + 1로 나눈 나머지를 알면, x⁴ + x² + 1로 나눈 나머지의 조건을 얻을 수 있다.',
          answer: true,
          reason: 'x⁴ + x² + 1 = (x² + x + 1)(x² − x + 1)이므로, 큰 제수로 나눈 나머지는 두 이차식으로 나눈 나머지를 함께 만족해요.',
          misconceptionTag: 'h1_poly_ox_quartic_divisor',
        ),
        ElemConceptOxItem(
          statement: 'P(x)를 사차식으로 나눈 나머지는 일차식이다.',
          answer: false,
          reason: '나머지는 나누는 식보다 차수가 낮으므로, 사차식으로 나눈 나머지는 삼차 이하의 식이에요.',
          misconceptionTag: 'h1_poly_ox_remainder_degree',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'P(x) − 1이 (x − 1)²으로 나누어떨어지면, P(1) = 1이고 x = 1에서 P(x) − 1의 그래프는 x축에 접한다.',
          answer: true,
          reason: '(x − 1)²을 인수로 가지므로 x = 1은 중근이고, 그 점에서 함숫값이 0이며 접해요.',
          misconceptionTag: 'h1_poly_ox_double_root',
        ),
        ElemConceptOxItem(
          statement: 'P(x) − 1이 (x − 1)²으로 나누어떨어지면 P(1) = 0이다.',
          answer: false,
          reason: 'x = 1을 넣으면 P(1) − 1 = 0이므로 P(1) = 1이에요.',
          misconceptionTag: 'h1_poly_ox_double_root_value',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: '최고차항의 계수가 1이고 상수항이 16인 사차다항식의 네 근이 모두 정수이면, 네 근의 곱의 절댓값은 16이다.',
          answer: true,
          reason: '근과 계수의 관계에서 네 근의 곱은 상수항과 같거나 부호만 달라요. 그래서 정수근은 16의 약수 중에서 찾아요.',
          misconceptionTag: 'h1_poly_ox_integer_roots_product',
        ),
        ElemConceptOxItem(
          statement: '정수근을 찾을 때, 절댓값이 같고 부호가 반대인 두 근은 서로 다른 근이 아니므로 함께 쓸 수 없다.',
          answer: false,
          reason: '2와 −2처럼 부호가 반대이면 서로 다른 정수근이에요. 조건이 「서로 다른」이어도 함께 쓸 수 있어요.',
          misconceptionTag: 'h1_poly_ox_opposite_roots',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: 'x + y + z = e₁일 때 y + z = e₁ − x이다.',
          answer: true,
          reason: '세 수의 합에서 x를 빼면 나머지 두 수의 합이에요. 분모 y + z를 바꿀 때 써요.',
          misconceptionTag: 'h1_poly_ox_symmetric_replace',
        ),
        ElemConceptOxItem(
          statement: 'x² + y² + z² = (x + y + z)² − 2(xy + yz + zx)이다.',
          answer: true,
          reason: '(x + y + z)²을 전개하면 제곱의 합과 두 배의 쌍곱의 합이 나와요.',
          misconceptionTag: 'h1_poly_ox_square_sum',
        ),
        ElemConceptOxItem(
          statement: 'x² + y² + z² = (x + y + z)² − (xy + yz + zx)이다.',
          answer: false,
          reason: '쌍곱의 합은 전개에서 두 번 나오므로 2(xy + yz + zx)를 빼야 해요.',
          misconceptionTag: 'h1_poly_ox_square_sum_factor',
        ),
      ],
    },
  },
  'h1-equation': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: '이차방정식의 두 근 α, β의 부호가 서로 다르면 αβ < 0이다.',
          answer: true,
          reason: '부호가 다른 두 수의 곱은 음수예요. 한 근이 0이면 곱이 0이므로 경계는 빼요.',
          misconceptionTag: 'h1_eq_ox_opposite_sign',
        ),
        ElemConceptOxItem(
          statement: '두 근의 곱이 0이면 두 근의 부호가 서로 다르다.',
          answer: false,
          reason: '곱이 0이면 적어도 한 근이 0이에요. 0은 양수도 음수도 아니므로 부호가 다르다고 하지 않아요.',
          misconceptionTag: 'h1_eq_ox_zero_boundary',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '복소수 w가 음의 실수이면 w의 허수부는 0이고 실수부는 0보다 작다.',
          answer: true,
          reason: '음의 실수는 실수이므로 허수부가 0이고, 음수이므로 실수부는 음수예요.',
          misconceptionTag: 'h1_eq_ox_negative_real',
        ),
        ElemConceptOxItem(
          statement: '복소수 z와 그 켤레복소수 z̄에 대하여 z·z̄는 음이 아닌 실수이다.',
          answer: true,
          reason: 'z = a + bi이면 z·z̄ = a² + b²이므로 0 이상의 실수예요.',
          misconceptionTag: 'h1_eq_ox_conjugate_product',
        ),
        ElemConceptOxItem(
          statement: '복소수 w의 허수부가 0이면 w는 음의 실수이다.',
          answer: false,
          reason: '허수부가 0이면 실수이지만, 양의 실수이거나 0일 수도 있어요. 실수부가 음수인지 따로 확인해요.',
          misconceptionTag: 'h1_eq_ox_imag_zero',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '이차방정식의 두 실근이 L < α < M < β < R를 만족하고 최고차항의 계수가 양수이면, f(M) < 0이다.',
          answer: true,
          reason: '두 근 사이에서 이차함수의 값은 음수이므로, 두 근 사이에 있는 M에서 f(M) < 0이에요.',
          misconceptionTag: 'h1_eq_ox_root_separation_middle',
        ),
        ElemConceptOxItem(
          statement: '부등호에 등호가 없는 근의 분리에서는 경계의 함숫값이 0이 되는 경우도 조건에 포함한다.',
          answer: false,
          reason: '경계에서 함숫값이 0이면 근이 경계와 같아져 등호 없는 조건을 만족하지 않아요. 그 경계는 빼요.',
          misconceptionTag: 'h1_eq_ox_open_boundary',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '원점 O와 두 교점 P(α, y₁), Q(β, y₂)에 대하여 OP ⊥ OQ이면 αβ + y₁y₂ = 0이다.',
          answer: true,
          reason: '두 벡터의 내적이 0이라는 조건이에요. 기울기의 곱으로 쓰면 y축 위에 있는 교점을 놓칠 수 있어요.',
          misconceptionTag: 'h1_eq_ox_perpendicular_dot',
        ),
        ElemConceptOxItem(
          statement: '직선과 포물선이 서로 다른 두 점에서 만난다는 조건은 마지막에 확인하지 않아도 된다.',
          answer: false,
          reason: '수직 조건을 만족해도 두 점에서 만나지 않으면 교점이 정해지지 않아요. 판별식이 양수인지 확인해요.',
          misconceptionTag: 'h1_eq_ox_two_intersections',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: 'y = |x² − 2|x| − 3|의 그래프는 y축에 대하여 대칭이다.',
          answer: true,
          reason: 'x 대신 −x를 넣어도 |x|가 같아 식의 값이 변하지 않아요.',
          misconceptionTag: 'h1_eq_ox_even_graph',
        ),
        ElemConceptOxItem(
          statement: '|x² − 2|x| − 3| = k의 서로 다른 실근의 개수는 k의 값에 관계없이 4개이다.',
          answer: false,
          reason: 'k의 값에 따라 교점의 개수가 달라져요. x ≥ 0인 쪽을 접어 올린 뒤 좌우로 대칭 복사하면, 가로 직선 y = k와의 교점 수를 셀 수 있어요.',
          misconceptionTag: 'h1_eq_ox_abs_count',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: 'x ≠ 0일 때 t = x + {1/x}로 놓으면 t의 값은 −2와 2 사이에만 있다.',
          answer: false,
          reason: 'x > 0이면 t ≥ 2, x < 0이면 t ≤ −2예요. |t| < 2인 t에 대응하는 실수 x는 없어요.',
          misconceptionTag: 'h1_eq_ox_reciprocal_range',
        ),
        ElemConceptOxItem(
          statement: 't = x + {1/x} = 2이면 이에 대응하는 실수 x는 x = 1 하나이다.',
          answer: true,
          reason: 'x + {1/x} = 2는 (x − 1)² = 0이므로 x = 1이에요. t = −2이면 x = −1이에요.',
          misconceptionTag: 'h1_eq_ox_reciprocal_boundary',
        ),
      ],
    },
    5: {
      0: [
        ElemConceptOxItem(
          statement: 'x² + y² = R이고 s = x + y이면, 실수 x, y가 존재하려면 |s| ≤ √{2R}이어야 한다.',
          answer: true,
          reason: '(x + y)² + (x − y)² = 2(x² + y²)이므로 s² ≤ 2R이에요.',
          misconceptionTag: 'h1_eq_ox_symmetric_system',
        ),
        ElemConceptOxItem(
          statement: 's = x + y의 값 하나에 대응하는 실수해 (x, y)는 s의 값과 관계없이 하나뿐이다.',
          answer: false,
          reason: '|s| < √{2R}이면 x와 y를 바꾼 두 쌍이 대응하고, 경계에서는 한 쌍이에요.',
          misconceptionTag: 'h1_eq_ox_symmetric_pairs',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '두 이차방정식의 근이 모두 0이 아닌 정수이면, 근과 계수의 관계로 계수를 정수근의 곱과 합으로 나타낼 수 있다.',
          answer: true,
          reason: 'x² + ax + b = 0의 두 근의 곱은 b, 합은 −a예요. 정수근의 약수 관계로 경우를 좁혀요.',
          misconceptionTag: 'h1_eq_ox_integer_roots',
        ),
        ElemConceptOxItem(
          statement: '「네 근이 서로 다르다」는 조건은 두 방정식 각각의 두 근에만 적용되고, 서로 다른 방정식의 근끼리는 같아도 된다.',
          answer: false,
          reason: '네 근 전체가 서로 달라야 하므로, 서로 다른 방정식에서 나온 근끼리도 같으면 안 돼요.',
          misconceptionTag: 'h1_eq_ox_four_distinct',
        ),
      ],
    },
  },
  'h1-fn': {
    2: {
      0: [
        ElemConceptOxItem(
          statement: 'f(a) = b이면 f⁻¹(b) = a이다.',
          answer: true,
          reason: '역함수는 대응을 거꾸로 한 함수이므로, f⁻¹(b)는 방정식 f(x) = b의 해예요.',
          misconceptionTag: 'h1_fn_ox_inverse_value',
        ),
        ElemConceptOxItem(
          statement: '(g∘f)⁻¹ = g⁻¹∘f⁻¹이다.',
          answer: false,
          reason: '합성의 역함수는 순서가 바뀌어 (g∘f)⁻¹ = f⁻¹∘g⁻¹이에요.',
          misconceptionTag: 'h1_fn_ox_inverse_composition',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '구간마다 식이 다른 함수가 일대일대응이 되려면, 두 조각이 둘 다 증가하거나 둘 다 감소하고 경계에서 그래프가 이어져야 한다.',
          answer: true,
          reason: '경계에서 끊기면 치역에 빈 곳이 생기고, 겹치면 같은 함숫값이 두 번 나와요.',
          misconceptionTag: 'h1_fn_ox_piecewise_bijection',
        ),
        ElemConceptOxItem(
          statement: '두 조각의 기울기의 부호가 서로 달라도, 경계에서 이어져 있으면 일대일대응이 된다.',
          answer: false,
          reason: '기울기의 부호가 다르면 경계에서 꺾여 되돌아오므로, 같은 함숫값이 두 번 나올 수 있어요.',
          misconceptionTag: 'h1_fn_ox_opposite_slope',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'f⁻¹∘f⁻¹ = (f∘f)⁻¹이다.',
          answer: true,
          reason: '역함수를 여러 번 합성하면 합성한 함수의 역함수 하나로 바꿀 수 있어요.',
          misconceptionTag: 'h1_fn_ox_double_inverse',
        ),
        ElemConceptOxItem(
          statement: 'f⁻¹(x)는 {1/f(x)}와 같은 뜻이다.',
          answer: false,
          reason: 'f⁻¹는 역수를 뜻하지 않고, 대응을 거꾸로 한 역함수를 뜻해요.',
          misconceptionTag: 'h1_fn_ox_inverse_reciprocal',
        ),
      ],
    },
    3: {
      0: [
        ElemConceptOxItem(
          statement: '유리함수 y = {ax + b/cx + d}는 y = {k/x − p} + q 꼴로 고치면 점근선이 x = p, y = q임을 알 수 있다.',
          answer: true,
          reason: '표준형으로 고치면 점근선, 대칭, 증가·감소를 함께 읽을 수 있어요.',
          misconceptionTag: 'h1_fn_ox_rational_standard',
        ),
        ElemConceptOxItem(
          statement: '유리함수의 역함수는 원래 함수와 점근선이 같다.',
          answer: false,
          reason: '역함수의 그래프는 직선 y = x에 대하여 대칭이므로, 점근선의 x와 y가 서로 바뀌어요.',
          misconceptionTag: 'h1_fn_ox_inverse_asymptote',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '감소함수 y = f(x)와 그 역함수의 그래프의 교점은 직선 y = x 위에 있지 않은 점에서도 생길 수 있다.',
          answer: true,
          reason: 'f(s) = t, f(t) = s이고 s ≠ t이면 점 (s, t)와 (t, s)가 두 그래프에 함께 있을 수 있어요.',
          misconceptionTag: 'h1_fn_ox_decreasing_intersection',
        ),
        ElemConceptOxItem(
          statement: '함수와 그 역함수의 그래프의 교점은 증가함수이든 감소함수이든 f(x) = x의 해만으로 모두 찾을 수 있다.',
          answer: false,
          reason: '증가함수이면 교점이 직선 y = x 위에 있지만, 감소함수이면 y = x 밖의 교점이 더 있을 수 있어요.',
          misconceptionTag: 'h1_fn_ox_only_y_equals_x',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: '직선과 유리함수의 그래프가 한 점에서만 만날 조건은, 두 식을 연립해 얻은 이차방정식의 판별식이 0인 것이다.',
          answer: true,
          reason: '한 점에서 만나려면 중근을 가져야 해요. 분모가 0이 되는 값이 근이 아닌지도 확인해요.',
          misconceptionTag: 'h1_fn_ox_tangent_discriminant',
        ),
        ElemConceptOxItem(
          statement: '직선과 유리함수의 그래프가 한 점에서만 만날 조건은 판별식이 0보다 큰 것이다.',
          answer: false,
          reason: '판별식이 0보다 크면 서로 다른 두 점에서 만나요.',
          misconceptionTag: 'h1_fn_ox_discriminant_positive',
        ),
      ],
    },
    4: {
      0: [
        ElemConceptOxItem(
          statement: 'f(x) = √{x − p} + q의 역함수의 정의역은 f의 치역인 x ≥ q이다.',
          answer: true,
          reason: '역함수의 정의역은 원래 함수의 치역이에요. 무리함수의 역함수는 식과 정의역을 함께 써요.',
          misconceptionTag: 'h1_fn_ox_inverse_domain',
        ),
        ElemConceptOxItem(
          statement: '(g∘f)(x) = x는 f의 정의역과 관계없이 모든 실수 x에서 성립한다.',
          answer: false,
          reason: 'g가 f의 역함수이면 (g∘f)(x) = x는 f의 정의역에서만 성립해요.',
          misconceptionTag: 'h1_fn_ox_inverse_identity',
        ),
      ],
      1: [
        ElemConceptOxItem(
          statement: '무리함수와 직선의 교점의 개수는, 양변을 제곱해 얻은 방정식의 판별식만으로는 정해지지 않을 수 있다.',
          answer: true,
          reason: '제곱하면 아래쪽 반쪽까지 함께 들어올 수 있어요. 고정점, 시작점을 지날 때, 접할 때를 그래프로 확인해요.',
          misconceptionTag: 'h1_fn_ox_square_discriminant',
        ),
        ElemConceptOxItem(
          statement: '무리함수 y = 2√{x}와 직선 y = m(x + 1)은 m이 음수이면 서로 다른 두 점에서 만난다.',
          answer: false,
          reason: '직선은 m에 관계없이 점 (−1, 0)을 지나고, m < 0이면 x ≥ 0인 쪽의 곡선과 만나지 않아요.',
          misconceptionTag: 'h1_fn_ox_negative_slope',
        ),
      ],
      2: [
        ElemConceptOxItem(
          statement: 'f∘f가 항등함수이면, 각 원소는 자기 자신으로 가거나 다른 한 원소와 서로 맞바꾸는 짝을 이룬다.',
          answer: true,
          reason: '화살표를 두 번 따라가면 자기 자신으로 돌아와야 하므로, 세 원소 이상이 도는 경우는 없어요.',
          misconceptionTag: 'h1_fn_ox_involution',
        ),
        ElemConceptOxItem(
          statement: '네 원소를 두 개씩 두 조로 나누는 경우의 수는 ₄C₂ × ₂C₂이다.',
          answer: false,
          reason: '두 조의 순서를 구별하지 않으므로 2!로 나누어 {₄C₂ × ₂C₂/2!} = 3이에요.',
          misconceptionTag: 'h1_fn_ox_pair_double_count',
        ),
      ],
    },
  },
};

/// 고등 응용·심화 유형 계획에 유형 끝 OX를 붙인다.
///
/// 계획에 이미 OX가 있으면(예: h2-limit Lv2 「곱함수의 연속과 극한 조건」) 그대로 둔다.
/// 계획의 순번·슬롯·설명·코칭은 바꾸지 않는다.
List<ElemAdvancedTypePlan>? attachHighSchoolAdvTypeOx(
  String unitId,
  ElemAdvancedStep step,
  List<ElemAdvancedTypePlan>? plans,
) {
  if (plans == null) return null;
  final byType =
      (advTypeOxH1[unitId] ?? advTypeOxH2[unitId] ?? advTypeOxH3[unitId])?[step
          .level
          .number];
  if (byType == null) return plans;
  return [
    for (final (index, plan) in plans.indexed)
      if (plan.ox.isNotEmpty || byType[index] == null)
        plan
      else
        ElemAdvancedTypePlan(
          plan.slots,
          plan.guide,
          coaching: plan.coaching,
          ox: byType[index]!,
        ),
  ];
}
