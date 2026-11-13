import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 중등 이차함수 연산에서 집중할 수 있는 문제 유형.
///
/// 유형이 실제 생성 문제와 어긋나지 않도록 문제 문장을 기준으로
/// 분류한다. 선택하지 않은 레벨은 이 목록에 넣지 않아 불필요한 팝업을
/// 띄우지 않는다.
class QuadraticProblemType {
  const QuadraticProblemType(this.id, this.labelKo);

  final String id;
  final String labelKo;
}

const _types = <String, List<QuadraticProblemType>>{
  // 중등 절댓값(M-ABS-01): 개념연산문제 3가지 큰 유형. 전체 선택이면 전체 시험.
  'M-ABS-01': [
    QuadraticProblemType('abs_understand', '절댓값의 이해'),
    QuadraticProblemType('abs_expr', '절댓값이 든 식의 계산'),
    QuadraticProblemType('abs_find', '절댓값으로 수 찾기'),
  ],
  // 고등 무리식의 뜻(H-FN-12): 개념연산문제 3가지 큰 유형. 전체 선택이면 전체 시험.
  'H-FN-12': [
    QuadraticProblemType('rad_identify', '무리식 알아보기'),
    QuadraticProblemType('rad_domain', '실수가 되는 x의 범위'),
    QuadraticProblemType('rad_value', '값 구하기와 근호 벗기기'),
  ],
  'M-FN-12': [
    QuadraticProblemType('is_quadratic', '이차함수인 식'),
    QuadraticProblemType('not_quadratic', '이차함수가 아닌 식'),
  ],
  'M-FN-13': [
    QuadraticProblemType('direction', '볼록 방향'),
    QuadraticProblemType('width', '폭 비교'),
    QuadraticProblemType('vertex', '꼭짓점·축'),
    QuadraticProblemType('graph_compare', '그래프 비교'),
  ],
  'M-FN-14': [
    QuadraticProblemType('point', '점 대입으로 a 구하기'),
    QuadraticProblemType('fraction', '분수 계수'),
    QuadraticProblemType('origin', '원점 정보'),
    QuadraticProblemType('symmetry', '대칭점'),
  ],
  'M-FN-16': [
    QuadraticProblemType('vertex', '꼭짓점·y절편'),
    QuadraticProblemType('move', '상하 평행이동'),
    QuadraticProblemType('symmetry', '대칭이동'),
    QuadraticProblemType('value', '함숫값 대입'),
  ],
  'M-FN-17': [
    QuadraticProblemType('vertex', '축·꼭짓점'),
    QuadraticProblemType('move', '좌우 평행이동'),
    QuadraticProblemType('overlap', '그래프 겹치기'),
    QuadraticProblemType('symmetry', '대칭축'),
    QuadraticProblemType('value', '함숫값 대입'),
  ],
  'M-FN-18': [
    QuadraticProblemType('vertex', '꼭짓점·축'),
    QuadraticProblemType('max_min', '최대·최솟값'),
    QuadraticProblemType('point', '점 대입으로 a 구하기'),
  ],
  'M-FN-19': [
    QuadraticProblemType('axis', '대칭축'),
    QuadraticProblemType('coefficient', '계수 구하기'),
    QuadraticProblemType('compare', '축 비교'),
  ],
  'M-FN-21': [
    QuadraticProblemType('intercept', 'x절편'),
    QuadraticProblemType('point', 'x축과 만나는 점'),
    QuadraticProblemType('equation', '이차방정식 만들기'),
  ],
  'M-FN-22': [
    QuadraticProblemType('count', '교점의 개수'),
    QuadraticProblemType('position', '직선과의 위치 관계'),
    QuadraticProblemType('discriminant', '판별식 계산'),
    QuadraticProblemType('tangent', '접하는 경우'),
    QuadraticProblemType('roots', '실근의 개수'),
    QuadraticProblemType('vertex', '꼭짓점과 판별식'),
  ],
  'M-FN-28': [
    QuadraticProblemType('rectangle', '직사각형 넓이'),
    QuadraticProblemType('projectile', '높이·거리'),
    QuadraticProblemType('revenue', '수익'),
    QuadraticProblemType('fence', '울타리'),
    QuadraticProblemType('product', '합과 곱'),
  ],
  'M-FN-27': [
    QuadraticProblemType('vertex_form', '꼭짓점형으로 식 구하기'),
    QuadraticProblemType('standard_form', '기본형으로 식 구하기'),
  ],
  'M-FN-43': [
    QuadraticProblemType('inc_dec', '증가·감소'),
    QuadraticProblemType('range', '함숫값의 범위'),
    QuadraticProblemType('distance', '축에서의 거리'),
  ],
  'M-FN-44': [
    QuadraticProblemType('symmetry', '대칭점·대칭축'),
    QuadraticProblemType('intercept', 'x절편 대칭'),
    QuadraticProblemType('value', '같은 함숫값'),
  ],
  'M-FN-45': [
    QuadraticProblemType('horizontal', '수평선과의 교점'),
    QuadraticProblemType('line', '직선과의 교점'),
  ],
  'M-FN-46': [
    QuadraticProblemType('point', '점 조건'),
    QuadraticProblemType('axis', '축 조건'),
    QuadraticProblemType('tangent', '접선 조건'),
    QuadraticProblemType('range', '두 교점 조건'),
    QuadraticProblemType('min', '최솟값 조건'),
  ],
  // ── 명제 H-PROP-01~09 (exampleTypes ↔ 생성기) ──
  'H-PROP-01': [
    QuadraticProblemType('classify', '명제 판별하기'),
    QuadraticProblemType('true_false', '참인 명제 찾기'),
    QuadraticProblemType('real_life', '실생활 명제'),
    QuadraticProblemType('count_prop', '명제의 개수'),
    QuadraticProblemType('count_true', '참인 명제의 개수'),
  ],
  'H-PROP-02': [
    QuadraticProblemType('line', '수직선으로 읽기'),
    QuadraticProblemType('set_expr', '집합 기호로 표현'),
    QuadraticProblemType('solve_truth', '방정식의 진리집합'),
    QuadraticProblemType('truth_roster', '조건 나열하기'),
    QuadraticProblemType('combine', '두 조건의 합성'),
  ],
  'H-PROP-03': [
    QuadraticProblemType('all_some', '모든·어떤 판별'),
    QuadraticProblemType('counterex', '반례 찾기'),
    QuadraticProblemType('example', '예로 보이기'),
    QuadraticProblemType('bound_k', '범위 찾기'),
    QuadraticProblemType('counterex_count', '반례의 개수'),
  ],
  'H-PROP-04': [
    QuadraticProblemType('negate', '조건의 부정'),
    QuadraticProblemType('all_some_neg', '모든·어떤의 부정'),
    QuadraticProblemType('double_neg', '이중부정'),
    QuadraticProblemType('neg_compound', '복합 조건의 부정'),
    QuadraticProblemType('neg_bound', '경계값 찾기'),
  ],
  'H-PROP-05': [
    QuadraticProblemType('forms', '역 만들기'),
    QuadraticProblemType('equivalent', '같은 참·거짓 찾기'),
    QuadraticProblemType('truth_link', '참·거짓의 연결'),
    QuadraticProblemType('num_forms', '수로 반례 찾기'),
    QuadraticProblemType('implied', '주어진 역이 참일 때'),
  ],
  'H-PROP-06': [
    QuadraticProblemType('suff_nec', '충분·필요 판별'),
    QuadraticProblemType('bicond', '필요충분조건'),
    QuadraticProblemType('arrow', '화살표 읽기'),
    QuadraticProblemType('param', '미지수 구하기'),
    QuadraticProblemType('range', '범위 구하기'),
    QuadraticProblemType('set_truth', '진리집합으로 판단'),
    QuadraticProblemType('chain_rel', '조건 연결하기'),
  ],
  'H-PROP-07': [
    QuadraticProblemType('contrapose', '대우로 바꾸기'),
    QuadraticProblemType('contradiction', '귀류법의 가정'),
    QuadraticProblemType('strategy', '증명 방법 고르기'),
    QuadraticProblemType('blank_contra', '대우 증명 빈칸'),
    QuadraticProblemType('blank_sum', '합·제곱 빈칸'),
    QuadraticProblemType('blank_irr', '귀류법 빈칸'),
  ],
  'H-PROP-08': [
    QuadraticProblemType('abs_ineq', '절대부등식 고르기'),
    QuadraticProblemType('numeric', '수를 넣어 확인'),
    QuadraticProblemType('expand', '전개하기'),
    QuadraticProblemType('pick', '항상 성립하는 식 고르기'),
    QuadraticProblemType('amgm_min', '산술·기하평균의 최솟값'),
    QuadraticProblemType('amgm_eq', '등호 조건'),
    QuadraticProblemType('sum_prod', '합과 곱 조건'),
    QuadraticProblemType('cauchy_max', '코시-슈바르츠의 최댓값'),
    QuadraticProblemType('cauchy_min', '코시-슈바르츠의 최솟값'),
    QuadraticProblemType('prod_recip', '곱의 꼴 최솟값'),
    QuadraticProblemType('shifted', '치환해서 최솟값'),
  ],
  'H-PROP-09': [
    QuadraticProblemType('truth_suff', '진리집합과 충분·필요 미지수'),
    QuadraticProblemType('all_param', '모든·어떤과 미지수'),
    QuadraticProblemType('abs_app', '절대부등식 응용'),
    QuadraticProblemType('proof_mix', '증명 종합'),
    QuadraticProblemType('range_a', '대우·역으로 a 범위'),
  ],
  // ── 이차부등식 H-EQ-05 ──
  'H-EQ-05': [
    QuadraticProblemType('between_out', '두 근 사이·바깥의 해'),
    QuadraticProblemType('with_equals', '등호가 있는 이차부등식'),
    QuadraticProblemType('leading_neg', '이차항의 계수가 음수일 때'),
    QuadraticProblemType('double_root', '중근을 갖는 경우'),
    QuadraticProblemType('no_real_root', '판별식이 음수인 경우'),
    QuadraticProblemType('from_solution', '해로 부등식 구하기'),
  ],
};


List<QuadraticProblemType> quadraticProblemTypesFor(String levelId) =>
    _types[levelId] ?? const <QuadraticProblemType>[];

bool isMiddleQuadraticFunctionLevel(String levelId) =>
    levelId.startsWith('M-FN-') &&
    quadraticProblemTypesFor(levelId).isNotEmpty;

/// 생성된 문제의 첫 문장을 보고 집중 유형을 판별한다.
String quadraticProblemTypeFor(String levelId, MathProblem problem) {
  final types = quadraticProblemTypesFor(levelId);
  if (types.isEmpty) return '';
  // 명제·이차부등식은 생성기가 practiceTypeId를 심는다.
  final tagged = problem.practiceTypeId;
  if (tagged != null &&
      types.any((type) => type.id == tagged) &&
      (levelId.startsWith('H-PROP-') || levelId == 'H-EQ-05')) {
    return tagged;
  }
  final firstLine = problem.question.split('\n').first;
  String pick(String id) =>
      types.any((type) => type.id == id) ? id : types.first.id;

  switch (levelId) {
    case 'M-FN-12':
      return pick(firstLine.contains('아닌') ? 'not_quadratic' : 'is_quadratic');
    case 'M-FN-13':
      if (firstLine.contains('좌표평면')) return pick('graph_compare');
      if (RegExp(r'좁|넓|가까운').hasMatch(firstLine)) return pick('width');
      if (firstLine.contains('꼭짓점') || firstLine.contains('축')) return pick('vertex');
      return pick('direction');
    case 'M-FN-14':
      if (firstLine.contains('(0,0)')) return pick('origin');
      if (firstLine.contains('함께 지나는')) return pick('symmetry');
      if (firstLine.contains('a는')) return pick('fraction');
      return pick('point');
    case 'M-FN-16':
      if (firstLine.contains('x=') && firstLine.contains('y값')) return pick('value');
      if (firstLine.contains('대칭')) return pick('symmetry');
      if (firstLine.contains('평행이동')) return pick('move');
      return pick('vertex');
    case 'M-FN-17':
      if (firstLine.contains('겹치')) return pick('overlap');
      if (firstLine.contains('평행이동')) return pick('move');
      if (firstLine.contains('x=') && firstLine.contains('y값')) return pick('value');
      if (firstLine.contains('설명으로') || firstLine.contains('대칭')) return pick('symmetry');
      return pick('vertex');
    case 'M-FN-18':
      if (RegExp(r'최댓값|최솟값').hasMatch(firstLine)) return pick('max_min');
      if (firstLine.contains('지나는')) return pick('point');
      return pick('vertex');
    case 'M-FN-19':
      if (firstLine.contains('b를')) return pick('coefficient');
      if (firstLine.contains('축에 대한')) return pick('compare');
      return pick('axis');
    case 'M-FN-21':
      if (firstLine.contains('어떤 이차방정식')) return pick('equation');
      if (firstLine.contains('x축과 만나는 점')) return pick('point');
      return pick('intercept');
    case 'M-FN-22':
      if (firstLine.contains('꼭짓점')) return pick('vertex');
      if (firstLine.contains('몇 점')) return pick('count');
      if (firstLine.contains('위치 관계')) return pick('position');
      if (firstLine.contains('판별식')) return pick('discriminant');
      if (firstLine.contains('접하도록')) return pick('tangent');
      if (firstLine.contains('실근 개수')) return pick('roots');
      return pick('vertex');
    case 'M-FN-28':
      if (firstLine.contains('높이')) return pick('projectile');
      if (firstLine.contains('수익')) return pick('revenue');
      if (firstLine.contains('울타리')) return pick('fence');
      if (firstLine.contains('합이') || firstLine.contains('곱')) return pick('product');
      return pick('rectangle');
    case 'M-FN-27':
      return pick(firstLine.contains('기본형') ? 'standard_form' : 'vertex_form');
    case 'M-FN-43':
      if (RegExp(r'증가|감소').hasMatch(firstLine)) return pick('inc_dec');
      if (firstLine.contains('범위')) return pick('range');
      return pick('distance');
    case 'M-FN-44':
      if (firstLine.contains('x절편')) return pick('intercept');
      if (firstLine.contains('같은 함숫값')) return pick('value');
      return pick('symmetry');
    case 'M-FN-45':
      if (firstLine.contains('y=') && firstLine.contains('교점')) return pick('horizontal');
      return pick('line');
    case 'M-FN-46':
      if (firstLine.contains('점을 지날') || firstLine.contains('이 점 (')) {
        return pick('point');
      }
      if (firstLine.contains('축이')) return pick('axis');
      if (firstLine.contains('접할 때')) return pick('tangent');
      if (firstLine.contains('서로 다른 두 점')) return pick('range');
      return pick('min');
    default:
      return types.first.id;
  }
}
