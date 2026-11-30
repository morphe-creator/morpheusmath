import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

/// 미적분 개념정리 `__DIAGRAM:id__` → 그래프 extras.
/// 오른쪽 칸 그래프 탭과 단독 도형 페이지가 같은 그림을 재사용한다.
class CalculusTheoryDiagrams {
  CalculusTheoryDiagrams._();

  static GeometryDiagramExtras? extrasFor(String marker) {
    final id = marker.replaceAll('__DIAGRAM:', '').replaceAll('__', '').trim();

    switch (id) {
      case 'calc_tangent':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['tangent', 'y=x² · x=1 에서 접선'],
        );
      case 'calc_antiderivative':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['antiderivative', '원시함수는 상수만큼 위아래로 이동해도 도함수는 같아.'],
        );
      case 'calc_secant':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['secant', '할선 → 접선 (h→0)'],
        );
      case 'calc_area':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['area', 'y=x²  [0,2] 넓이'],
        );
      case 'calc_below':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['below', 'y=x−1  [0,2] 축 아래'],
        );
      case 'calc_even':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['even', '짝함수 y=x²'],
        );
      case 'calc_odd':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['odd', '홀함수 y=x³'],
        );
      case 'calc_ivt':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['ivt', '사이값 · f(1)=−1, f(3)=3'],
        );
      case 'calc_rolle':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['rolle', '롤 · f(0)=f(2)=0'],
        );
      case 'calc_squeeze':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['squeeze', '−|x| ≤ x sin(1/x) ≤ |x|'],
        );
      case 'calc_sinc':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['sinc', 'sin x / x → 1'],
        );
      case 'calc_twocurves':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['twocurves', 'y=x 와 y=x² 사이'],
        );
      case 'calc_extrema':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['y=x³−3x', 'extrema'],
          markedSides: ['extrema', 'poly3', '1', '0', '-3', '0'],
        );
      case 'calc_motion':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['motion', 'v(t)=3t²−3 · 정지 t=−1, 1'],
        );
      case 'der06_power_area':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['powerArea', '늘어난 넓이 2xh+h²'],
        );
      case 'der07_product_area':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['productArea', '곱의 변화량 gΔf+fΔg+ΔfΔg'],
        );
      case 'der08_chain_flow':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['chainFlow', '입력 변화가 안쪽 함수와 바깥 함수를 차례로 지나가요.'],
        );
      case 'der09_tangent_conditions':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['tangentConditions', '접점 통과와 기울기 일치가 모두 필요해요.'],
        );
      case 'der09_tangent_crossing':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['tangentCrossing', '접선은 접점에서 곡선을 가로지를 수도 있어요.'],
        );
      case 'der10_rolle_hypothesis':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['rolleHypothesis', '끝값 일치와 내부의 수평 접선을 함께 살펴봐요.'],
        );
      case 'der10_mvt_secant':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['mvtSecant', '끝점 할선과 평행한 내부 접선이 있어요.'],
        );
      case 'der11_derivative_sign':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d11DerivativeSign', 'f′의 부호로 f의 증가·감소를 읽어요.'],
        );
      case 'der11_single_slope':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d11SingleSlope', '한 점의 기울기는 전체 증감을 정하지 않아요.'],
        );
      case 'der11_local_extrema':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d11LocalExtrema', '극점의 위치와 극값을 구별해요.'],
        );
      case 'der11_flat_point':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d11FlatPoint', '수평 접선이어도 극값이 아닐 수 있어요.'],
        );
      case 'der11_even_root':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d11EvenRoot', '도함수의 중근에서는 부호가 바뀌지 않아요.'],
        );
      case 'der11_separated_extrema':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d11SeparatedExtrema', '서로 떨어진 극값은 이름만으로 대소를 정하지 않아요.'],
        );
      case 'der12_quadratic_coeff':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d12QuadraticCoeff', '이차함수의 계수 변화부터 확인해요.'],
        );
      case 'der12_leading_coeff':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d12LeadingCoeff', 'a의 부호가 삼차함수의 양 끝을 뒤집어요.'],
        );
      case 'der12_vertical_shift':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d12VerticalShift', '상수항은 그래프를 위아래로만 옮겨요.'],
        );
      case 'der12_linear_coeff':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d12LinearCoeff', '일차항에 따라 극값의 유무가 달라져요.'],
        );
      case 'der12_quadratic_term':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d12QuadraticTerm', '이차항은 변곡점을 좌우로 옮겨요.'],
        );
      case 'der12_discriminant_shapes':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d12DiscriminantShapes', 'D>0, D=0, D<0의 개형을 비교해요.'],
        );
      case 'der12_extrema_symmetry':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d12ExtremaSymmetry', '두 극점의 중점이 변곡점이에요.'],
        );
      case 'der12_derivative_graph':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d12DerivativeGraph', '도함수의 교점과 부호 변화로 극값을 읽어요.'],
        );
      case 'der12_coefficient_signs':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d12CoeffSignsPositive', '양 끝·변곡점·기울기·y절편을 나누어 읽어요.'],
        );
      case 'der13_leading_coeff':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d13LeadingCoeff', 'a의 부호가 사차함수의 양 끝을 정해요.'],
        );
      case 'der13_vertical_shift':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d13VerticalShift', '상수항은 W 모양을 위아래로만 옮겨요.'],
        );
      case 'der13_quadratic_term':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d13QuadraticTerm', '이차항의 부호가 W·M 모양을 갈라요.'],
        );
      case 'der13_even_symmetry':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d13EvenSymmetry', '두 옆의 극점은 y축에 대하여 대칭이에요.'],
        );
      case 'der13_linear_tilt':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d13LinearTilt', '일차항이 y축 대칭을 깨고 그래프를 기울여요.'],
        );
      case 'der13_cubic_term':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d13CubicTerm', '도함수의 중근에서는 극값이 생기지 않아요.'],
        );
      case 'der13_extrema_cases':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d13ExtremaCases', '세 교점·중근·삼중근을 비교해요.'],
        );
      case 'der13_derivative_graph':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d13DerivativeW', '도함수의 부호 변화로 W 모양을 읽어요.'],
        );
      case 'der13_coefficient_signs':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d13CoeffSignsSymmetric', '양 끝·대칭·W 모양·y절편을 나누어 읽어요.'],
        );
      case 'der14_intersection_meaning':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d14IntersectionMeaning', '가로지르는 교점과 접점 모두 실근이에요.'],
        );
      case 'der14_cubic_levels':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d14CubicLevels', '극값 사이의 수평선은 세 단조 가지와 만나요.'],
        );
      case 'der14_monotone_cubic':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d14MonotoneCubic', '수평으로 지나가도 계속 증가·감소할 수 있어요.'],
        );
      case 'der14_line_intersections':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d14LineIntersections', '기울어진 직선과는 차이함수로 비교해요.'],
        );
      case 'der15_closed_candidates':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d15ClosedCandidates', '끝점과 내부 후보의 함수값을 모두 비교해요.'],
        );
      case 'der15_open_interval':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d15OpenInterval', '제외된 끝점의 값은 최대·최소로 세지 않아요.'],
        );
      case 'der15_range_existence':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d15RangeExistence', '해가 존재하는 k의 범위는 함수의 치역이에요.'],
        );
      case 'der15_box_optimization':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['d15BoxOptimization', '허용 범위 안에서 부피가 가장 큰 점을 찾아요.'],
        );
      case 'der16_motion_quantities':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d16MotionQuantities', '위치·속도·가속도의 그래프 역할을 구별해요.']);
      case 'der16_direction_change':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d16DirectionChange', '속도 0인 점의 양쪽 부호를 확인해요.']);
      case 'der16_speed_acceleration':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d16SpeedAcceleration', '속도와 가속도의 부호로 속력 변화를 읽어요.']);
      case 'der16_displacement_distance':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d16DisplacementDistance', '변위와 이동거리는 서로 다른 양이에요.']);
      case 'der17_external_point':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d17ExternalPoint', '통과점과 곡선 위 접점을 구별해요.']);
      case 'der17_root_check':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d17RootCheck', '인수로 나누기 전에 0인 후보를 확인해요.']);
      case 'der17_candidate_verify':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d17CandidateVerify', '교점마다 기울기까지 비교해 접점을 찾아요.']);
      case 'der18_line_dedup':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d18LineDedup', '서로 다른 접점에서 같은 직선이 나오는지 확인해요.']);
      case 'der18_slope_range':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d18SlopeRange', '도함수 그래프와 높이 m인 직선의 교점 수를 세어요.']);
      case 'der18_point_condition':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d18PointCondition', '조건 함수 H(t)와 높이 k의 교점 수를 세어요.']);
      case 'der19_condition_family':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d19ConditionFamily', '정지 위치가 같아도 최고차항 계수에 따라 다른 함수가 돼요.']);
      case 'der19_extrema_verify':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d19ExtremaVerify', '도함수의 영점 양쪽에서 부호가 바뀌는지 확인해요.']);
      case 'der19_absolute_tangent':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d19AbsoluteLevels', 'f=A와 f=−A의 교점을 나누어 세어요.']);
      case 'der20_three_comparisons':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d20ComparisonLines', '원점 연결선·접선·할선은 서로 다른 기울기예요.']);
      case 'der20_counterexample_pair':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d20CounterexamplePair', '같은 끝점 자료에서도 접선 기울기 순서는 달라질 수 있어요.']);
      case 'der20_tangent_intercept':
        return const GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: ['d20TangentIntercept', '접선 절편과 접점의 부호로 원점 연결선과 비교해요.']);
      case 'rational_limit_infinity':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2/(x-1)+3', 'infinity', '+'],
          markedSides: ['aqp', '2', '1', '3'],
        );
      case 'rational_limit_asymptote':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2/(x-1)+3', 'asymptote', '+'],
          markedSides: ['aqp', '2', '1', '3'],
        );
      case 'rational_limit_continuous':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2/(x-1)+3', 'continuous', '3'],
          markedSides: ['aqp', '2', '1', '3'],
        );
      case 'onesided_right':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(2x+1)/(x-3)', 'asymptote', '+'],
          markedSides: ['lin', '2', '1', '1', '-3'],
        );
      case 'onesided_left':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(2x+1)/(x-3)', 'asymptote', '-'],
          markedSides: ['lin', '2', '1', '1', '-3'],
        );
      case 'onesided_inf_plus':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(2x+1)/(x-3)', 'infinity', '+'],
          markedSides: ['lin', '2', '1', '1', '-3'],
        );
      case 'onesided_inf_minus':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(2x+1)/(x-3)', 'infinity', '-'],
          markedSides: ['lin', '2', '1', '1', '-3'],
        );
      case 'radical_start':
      case 'radical_twosided':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2√(x-1)+3', 'continuous', '1'],
          markedSides: ['sqrt', '2', '1', '3'],
        );
      case 'radical_right':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2√(x-1)+3', 'asymptote', '+'],
          markedSides: ['sqrt', '2', '1', '3'],
        );
      case 'radical_left':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['2√(x-1)+3', 'asymptote', '-'],
          markedSides: ['sqrt', '2', '1', '3'],
        );
      case 'piece_hole':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['x+1 (x≠1) · 구멍', 'continuous'],
          markedSides: ['piece2', '1', '1', '1', '1', '1', 'none'],
        );
      case 'piece_jump':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['점프 · 좌2 우1', 'continuous'],
          markedSides: ['piece2', '1', '1', '2', '-1', '1', '0'],
        );
      case 'piece_left':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['좌극한 x→1-', 'asymptote', '-'],
          markedSides: ['piece2', '1', '1', '2', '-1', '1', '0'],
        );
      case 'piece_right':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['우극한 x→1+', 'asymptote', '+'],
          markedSides: ['piece2', '1', '1', '2', '-1', '1', '0'],
        );
      case 'lim10_zz_hole':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(x²-1)/(x-1)', 'removable', '1', 'x+1', 'lim=2'],
          markedSides: ['removable', '1', '2'],
        );
      case 'lim10_zz_steps':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(x²-4)/(x-2)', 'removable', '2', 'x+2', 'lim=4'],
          markedSides: ['removable', '2', '4'],
        );
      case 'lim11_zero':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√(x+1)-√x', 'zero', '+', '유리화 → 0', 'lim=0'],
          markedSides: ['infinf', 'zero', 'plus', '0'],
        );
      case 'lim11_half':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√(x²+2x)-x', 'half', '+', '유리화', 'lim=1'],
          markedSides: ['infinf', 'half', 'plus', '1'],
        );
      case 'lim11_mhalf':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['√(x²+2x)+x', 'mhalf', '-', 'x→−∞', 'lim=-1'],
          markedSides: ['infinf', 'mhalf', 'minus', '-1'],
        );
      case 'lim12_const':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(2/x)·(3x+1) → 6', 'finite', '+', '같은 차수', 'lim=6'],
          markedSides: ['zeroinf', 'finite', 'plus', '6'],
        );
      case 'lim12_zero':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(2/x²)·x → 0', 'zero', '+', '분모 차수↑', 'lim=0'],
          markedSides: ['zeroinf', 'zero', 'plus', '0'],
        );
      case 'lim12_inf':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['(1/x)·x² → ∞', 'inf', '+', '분자 차수↑', 'lim=∞'],
          markedSides: ['zeroinf', 'inf', 'plus', '∞'],
        );
      case 'lim9_same':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['f/g → 2', 'same', '+', 'f=2x²+3x', 'g=x²+1'],
          markedSides: ['polyratio', '2', '2', '2', '1', 'plus', '2'],
        );
      case 'lim9_zero':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['f/g → 0', 'zero', '+', 'f=x+1', 'g=x²+1'],
          markedSides: ['polyratio', '1', '2', '1', '1', 'plus', '0'],
        );
      case 'lim9_inf':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['f/g → ∞', 'inf', '+', 'f=x²', 'g=x+1'],
          markedSides: ['polyratio', '2', '1', '1', '1', 'plus', '∞'],
        );
      case 'lim8_absv':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['y=|x-1|', 'continuous', '1'],
          markedSides: ['absv', '1'],
        );
      case 'lim8_ratio':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['y=(|x|)/(x)', 'continuous', '0'],
          markedSides: ['absratio', '0'],
        );
      case 'lim8_fabs':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['g=|x-1|', 'continuous', '1', 'f(t)=2t+3'],
          markedSides: ['absv', '1'],
        );
      case 'lim8_absg':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['y=|2x-2|', 'continuous', '2', 'at 2 → |2|=2'],
          markedSides: ['absfold', '2', '-2'],
        );
      case 'lim7_rational':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['g=2/(x-1)+3', 'infinity', '+', 'f(t)=t+1'],
          markedSides: ['aqp', '2', '1', '3'],
        );
      case 'lim7_quad':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['g=(x-1)²+2', 'continuous', '1', 'f(t)=2t'],
          markedSides: ['quad', '1', '1', '2'],
        );
      case 'lim7_radical':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['g=2√(x-1)+3', 'asymptote', '+', 'f(t)=t-1'],
          markedSides: ['sqrt', '2', '1', '3'],
        );
      case 'comp_fg_ok':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['f(g)', '1', 'comp'],
          markedSides: [
            'comp2',
            '1',
            '1',
            '1',
            '1',
            '2',
            '3',
            '1',
            '1',
            '1',
            '1',
            '1',
            '2',
          ],
        );
      case 'comp_fg_hole':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['f(g)', '1', 'comp'],
          markedSides: [
            'comp2',
            '1',
            '1',
            '1',
            '1',
            '2',
            'none',
            '1',
            '1',
            '1',
            '1',
            '1',
            '2',
          ],
        );
      case 'comp_fg_jump':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['f(g)', '1', 'comp'],
          markedSides: [
            'comp2',
            '1',
            '1',
            '1',
            '-1',
            '2',
            '3',
            '1',
            '1',
            '1',
            '1',
            '1',
            '2',
          ],
        );
      case 'comp_gf':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rationalLimitGraph,
          labels: ['g(f)', '1', 'comp'],
          markedSides: [
            'comp2',
            '1',
            '1',
            '1',
            '1',
            '1',
            '2',
            '-1',
            '2',
            '1',
            '-2',
            '2',
            '0',
          ],
        );
      case 'der05_origin_tangent':
        return _derivativeRate(
          curve: const [
            RateGraphPoint(-3, 9),
            RateGraphPoint(-2, 6),
            RateGraphPoint(-1, 4),
            RateGraphPoint(0, 3),
            RateGraphPoint(1, 3),
            RateGraphPoint(2, 3),
            RateGraphPoint(3, 1),
          ],
          a: 2,
          b: 0,
          c: 1,
          fa: 3,
          fb: 3,
          fc: 3,
          mA: -2,
          mB: 0,
          mC: -1,
          flags: 'pointA,tangentA,originA',
          id: 'der05_origin_tangent',
        );
      case 'der05_secant_tangents':
        return _derivativeRate(
          curve: const [
            RateGraphPoint(-3, 5),
            RateGraphPoint(-2, 2),
            RateGraphPoint(-1, 0),
            RateGraphPoint(0, -1),
            RateGraphPoint(1, -1),
            RateGraphPoint(2, 1),
            RateGraphPoint(3, 4),
          ],
          a: 0,
          b: 2,
          c: 1,
          fa: -1,
          fb: 1,
          fc: -1,
          mA: 0,
          mB: 2,
          mC: 1,
          flags: 'pointA,pointB,secant,tangentA,tangentB',
          id: 'der05_secant_tangents',
        );
      case 'der05_shift':
        return _derivativeRate(
          curve: const [
            RateGraphPoint(-3, -2),
            RateGraphPoint(-2, -1),
            RateGraphPoint(-1, 0),
            RateGraphPoint(0, 1),
            RateGraphPoint(1, 2),
            RateGraphPoint(2, 3),
            RateGraphPoint(3, 4),
          ],
          comparisonCurve: const [
            RateGraphPoint(-3, 0),
            RateGraphPoint(-2, 1),
            RateGraphPoint(-1, 2),
            RateGraphPoint(0, 3),
            RateGraphPoint(1, 4),
            RateGraphPoint(2, 5),
            RateGraphPoint(3, 6),
          ],
          a: -2,
          b: 2,
          c: 0,
          fa: -1,
          fb: 3,
          fc: 1,
          mA: 1,
          mB: 1,
          mC: 1,
          flags:
              'pointA,pointB,secant,tangentA,shiftPoints,originA,originShiftA',
          shift: 2,
          id: 'der05_shift',
        );
      case 'der05_b1':
        return _derivativeRate(
          curve: const [
            RateGraphPoint(-3, 10),
            RateGraphPoint(-2, 6.5),
            RateGraphPoint(-1, 4),
            RateGraphPoint(0, 2.5),
            RateGraphPoint(1, 2),
            RateGraphPoint(2, 2.5),
            RateGraphPoint(3, 4),
          ],
          a: 1,
          b: 3,
          c: 2,
          fa: 2,
          fb: 4,
          fc: 2.5,
          mA: 0,
          mB: 2,
          mC: 1,
          flags: 'pointA,pointB,tangentA,secant',
          id: 'der05_b1',
        );
      case 'der05_b2':
        return _derivativeRate(
          curve: const [
            RateGraphPoint(-3, 13),
            RateGraphPoint(-2, 7),
            RateGraphPoint(-1, 3),
            RateGraphPoint(0, 1),
            RateGraphPoint(1, 1),
            RateGraphPoint(2, 3),
            RateGraphPoint(3, 7),
          ],
          a: 0,
          b: 2,
          c: 1,
          fa: 1,
          fb: 3,
          fc: 1,
          mA: -1,
          mB: 3,
          mC: 1,
          flags: 'pointA,pointB,tangentA,tangentB,secant',
          id: 'der05_b2',
        );
      case 'der05_b3':
        return _derivativeRate(
          curve: const [
            RateGraphPoint(-3, 18.5),
            RateGraphPoint(-2, 13),
            RateGraphPoint(-1, 8.5),
            RateGraphPoint(0, 5),
            RateGraphPoint(1, 2.5),
            RateGraphPoint(2, 1),
            RateGraphPoint(3, 0.5),
          ],
          a: 0,
          b: 2,
          c: 1,
          fa: 5,
          fb: 1,
          fc: 2.5,
          mA: -3,
          mB: -1,
          mC: -2,
          flags: 'pointA,pointB,tangentA,tangentB',
          id: 'der05_b3',
        );
      case 'der05_b4':
        return _derivativeRate(
          curve: const [
            RateGraphPoint(-3, 19),
            RateGraphPoint(-2, 12),
            RateGraphPoint(-1, 7),
            RateGraphPoint(0, 4),
            RateGraphPoint(1, 3),
            RateGraphPoint(2, 4),
            RateGraphPoint(3, 7),
          ],
          a: 0,
          b: 2,
          c: 1,
          fa: 4,
          fb: 4,
          fc: 3,
          mA: -2,
          mB: 2,
          mC: 0,
          flags: 'pointA,pointB,pointC,secant,tangentC',
          id: 'der05_b4',
        );
      case 'der05_b7':
        return _derivativeRate(
          curve: const [
            RateGraphPoint(-3, -4),
            RateGraphPoint(-2, -2),
            RateGraphPoint(-1, 0),
            RateGraphPoint(0, 2),
            RateGraphPoint(1, 4),
            RateGraphPoint(2, 6),
            RateGraphPoint(3, 8),
          ],
          a: 0,
          b: 2,
          c: 1,
          fa: 2,
          fb: 6,
          fc: 4,
          mA: 2,
          mB: 2,
          mC: 2,
          flags: 'pointA,tangentA,originA',
          id: 'der05_b7',
        );
      case 'rate_compare_graph':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.rateCompareGraph,
          labels: ['A(a,f(a))', 'B(b,f(b))'],
          rateGraph: RateCompareGraphData(
            curve: [
              RateGraphPoint(-3, 5),
              RateGraphPoint(-2, 2),
              RateGraphPoint(-1, 1),
              RateGraphPoint(0, 2),
              RateGraphPoint(1, 5),
              RateGraphPoint(2, 10),
              RateGraphPoint(3, 17),
            ],
            a: -2,
            b: 1,
            c: 2,
            fa: 2,
            fb: 5,
            fc: 10,
          ),
        );
      case 'int04_xminus2':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['signedLine', 'y=x−2 (0≤x≤4)'],
          markedSides: ['1', '-2', '0', '4'],
        );
      case 'int04_xminus1':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['signedLine', 'y=x−1 (0≤x≤4)'],
          markedSides: ['1', '-1', '0', '4'],
        );
      case 'int04_2xminus4':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['signedLine', 'y=2x−4 (0≤x≤5)'],
          markedSides: ['2', '-4', '0', '5'],
        );
      case 'int04_2x':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['signedLine', 'y=2x (0≤x≤3)'],
          markedSides: ['2', '0', '0', '3'],
        );
      case 'int04_negxplus4':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['signedLine', 'y=−x+4 (0≤x≤6)'],
          markedSides: ['-1', '4', '0', '6'],
        );

      case 'int09_above':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['polyArea', 'y=3x²+1 (0≤x≤2): x축 위의 넓이'],
          markedSides: ['0', '2', '1', '0', '3'],
        );
      case 'int09_below':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['polyArea', 'y=3x²−12 (0≤x≤2): x축 아래의 넓이'],
          markedSides: ['0', '2', '-12', '0', '3'],
        );
      case 'int09_cross':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['polyArea', 'y=3x²−6x (0≤x≤3): 아래 S₂, 위 S₁'],
          markedSides: ['0', '3', '0', '-6', '3'],
        );
      case 'int09_enclosed':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['polyArea', 'y=−3x²+6x 와 x축으로 둘러싸인 도형'],
          markedSides: ['0', '2', '0', '6', '-3'],
        );
      case 'int10_between':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['twoPolyArea', '두 곡선 사이의 넓이 (파란 부분)'],
          markedSides: ['0', '2', 'none', '2', '0', '3', '-1', '2', '0'],
        );
      case 'int10_enclosed':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['twoPolyArea', 'y=6x 와 y=3x² 로 둘러싸인 도형'],
          markedSides: ['0', '2', 'none', '0', '6', '0', '0', '0', '3'],
        );
      case 'int10_swap':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['twoPolyArea', 'y=3x² 과 y=3x (0≤x≤2): 교점 x=1에서 위아래가 바뀐다'],
          markedSides: ['0', '2', '1', '0', '0', '3', '0', '3', '0'],
        );
      case 'int11_v6minus2t':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['signedLine', 'v=6−2t 의 그래프 (0≤t≤6)'],
          markedSides: ['-2', '6', '0', '6'],
        );
      case 'int15a_absk':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['int15aAbsK', '0≤k≤L일 때 |x−k|의 두 직각삼각형'],
        );
      case 'int13_family':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['int13Family', 'y=x²+C 와 점 (1,4)'],
        );
      case 'int17_fxmin':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['int17FxMin', 'F(x)=(x³)/(3)−2x²+3x−(4)/(3)의 극소'],
        );
      case 'int18_tan':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['twoPolyN', 'y=x³과 접선 y=3x−2 (−2≤x≤1)'],
          markedSides: ['-2', '1', 'none', '3', '0', '0', '0', '1', '-2', '3'],
        );
      case 'int18_odd':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['polyArea', 'y=x³−x (−1≤x≤1): 두 넓이가 같다'],
          markedSides: ['-1', '1', '0', '-1', '0', '1'],
        );
      case 'int18a_ext':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['twoPolyN', 'y=x³+16과 접선 y=12x (−4≤x≤2)'],
          markedSides: ['-4', '2', 'none', '3', '16', '0', '0', '1', '0', '12'],
        );
      case 'int18a_inv':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['twoPolyN', 'y=x²과 y=1 (0≤x≤1): 칠한 부분이 ∫g'],
          markedSides: ['0', '1', 'none', '2', '0', '0', '1', '1'],
        );
      case 'int19_v2tminus2':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['signedLine', 'v=2t−2 의 그래프 (0≤t≤2)'],
          markedSides: ['2', '-2', '0', '2'],
        );
      case 'int04_s1s2':
        return const GeometryDiagramExtras(
          kind: GeometryDiagramKind.calcCurve,
          labels: ['s1s2', 'x축 위 넓이 S₁, 아래 넓이 S₂'],
        );
      default:
        return null;
    }
  }

  static GeometryDiagramExtras _derivativeRate({
    required List<RateGraphPoint> curve,
    List<RateGraphPoint> comparisonCurve = const <RateGraphPoint>[],
    required double a,
    required double b,
    required double c,
    required double fa,
    required double fb,
    required double fc,
    required double mA,
    required double mB,
    required double mC,
    required String flags,
    required String id,
    double shift = 0,
  }) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.rateCompareGraph,
    labels: ['A', 'B', 'C', id, '그래프로 보는 변화율'],
    markedSides: ['derivativeRate', '$mA', '$mB', '$mC', flags, '$shift'],
    rateGraph: RateCompareGraphData(
      curve: curve,
      comparisonCurve: comparisonCurve,
      a: a,
      b: b,
      c: c,
      fa: fa,
      fb: fb,
      fc: fc,
    ),
  );
}
