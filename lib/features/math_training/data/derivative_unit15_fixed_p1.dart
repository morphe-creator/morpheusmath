import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 15단원 「최대·최소와 방정식·부등식 활용」 B 7문항·T 4문항.
abstract final class DerivativeUnit15FixedP1 {
  static final List<MathProblem> all = <MathProblem>[
    _q('d13_closed_interval', 'f(x)=x³−6x²+9x+1의 구간 [0,5]에서 학생이 내부의 f′(x)=0인 점만 비교했다. 빠뜨린 후보와 실제 최댓값을 바르게 고친 것은?', const ['빠뜨린 후보는 0,5이고 최댓값은 21, x=5이다.', '빠뜨린 후보는 0뿐이고 최댓값은 5, x=1이다.', '빠뜨린 후보는 5뿐이고 최댓값은 1, x=3이다.', '끝점은 후보가 아니며 최댓값은 5이다.', '최댓값은 21이지만 x=0에서 달성한다.'], 'f′(x)=3(x−1)(x−3)이므로 내부 후보 1,3과 끝점 0,5를 모두 비교한다. 함수값은 1,5,1,21이므로 최댓값은 21이고 x=5에서 달성한다.', geometryExtras: _diagram('d15ClosedCandidates', '끝점과 내부 f′=0 후보를 모두 비교해.')),
    _q('d13_closed_interval', 'f(x)=x²−2x를 닫힌 구간 [−1,3]에서 볼 때 최댓값과 그 값을 만드는 모든 x는?', const ['최댓값 3, x=−1 또는 3', '최댓값 3, x=3만', '최댓값 −1, x=1', '최댓값 3, x=−1만', '최댓값 1, x=1'], '후보 −1,1,3에서 함수값은 3,−1,3이다. 최댓값은 3이고 양 끝점 −1과 3에서 모두 달성한다.', geometryExtras: _diagram('d15ClosedCandidates', '같은 최댓값을 두 위치에서 달성할 수 있어.')),
    _q('d13_all_x_ineq', '모든 x∈[0,3]에 대하여 −x²+4x−1≤k가 성립하기 위한 k의 범위는?', const ['k≥3', 'k≥−1', 'k≤3', '−1≤k≤3', 'k>3'], '함수의 후보 0,2,3에서 값은 −1,3,2이므로 최댓값은 3이다. 모든 값이 k 이하이려면 k≥3이다.'),
    _q('d13_all_x_ineq', '모든 x∈[−2,1]에서 x²+2x+C>0이 되게 하는 실수 C에 대한 옳은 설명은?', const ['C>1이며 가능한 C의 최솟값은 없다.', 'C≥1이고 가능한 C의 최솟값은 1이다.', 'C>1이고 가능한 C의 최솟값은 1이다.', 'C≤1이고 가능한 C의 최댓값은 1이다.', 'C>0이고 가능한 C의 최솟값은 없다.'], 'x²+2x+C=(x+1)²+C−1의 최솟값은 C−1이다. 엄격한 부등식에는 C>1이 필요하고, 1보다 큰 실수 중 가장 작은 수는 없다.'),
    _q('d13_solution_exists', 'f(x)=x³−3x+4이다. 방정식 f(x)=k가 닫힌 구간 [0,2]에서 적어도 하나의 해를 갖는 k의 범위는?', const ['2≤k≤6', '2<k<6', 'k≥6', 'k≤2', '2≤k≤4'], '후보 0,1,2에서 함수값은 4,2,6이다. 연속함수의 치역은 [2,6]이므로 해가 존재할 조건은 2≤k≤6이다.', geometryExtras: _diagram('d15RangeExistence', '해가 존재하는 k는 구간의 치역이야.')),
    _q('d13_application', '한 변이 6 cm인 정사각형 종이의 네 모서리에서 한 변이 x cm인 정사각형을 잘라 상자를 만든다. 올바른 허용 범위·부피 함수·최대 부피는?', const ['0<x<3, V(x)=x(6−2x)², 최대 16 cm³이고 x=1', '0≤x≤6, V(x)=x(6−x)², 최대 16 cm²이고 x=1', '0<x<6, V(x)=x²(6−2x), 최대 8 cm³이고 x=2', '0<x<3, V(x)=x(6−x)², 최대 25 cm³이고 x=1', 'x>0, V(x)=(6−2x)², 최대 36 cm³이고 x=0'], '높이 x와 밑면 한 변 6−2x가 양수이므로 0<x<3이다. V′(x)=12(x−1)(x−3)이므로 허용 범위에서 x=1일 때 최대 부피 16 cm³을 갖는다.', geometryExtras: _diagram('d15BoxOptimization', '변수 범위와 목적함수를 먼저 세워.')),
    _q('d13_closed_interval', 'f(x)=x²−2x+2를 열린 구간 (0,2)에서만 볼 때 옳은 설명은?', const ['최댓값은 없고 최솟값은 1이다.', '최댓값 2, 최솟값 1이다.', '최댓값 1, 최솟값 2이다.', '최댓값과 최솟값이 모두 없다.', '최댓값 2이고 최솟값은 없다.'], 'f(x)=(x−1)²+1이므로 내부 x=1에서 최솟값 1을 달성한다. 끝값 2에는 가까워지지만 끝점이 제외되어 최댓값은 없다.', geometryExtras: _diagram('d15OpenInterval', '빈 끝점의 값은 실제 함수값이 아니야.')),
    _q('d13_letter_interval', 'f(x)=x²−2x이고 [t,t+2]에서의 최솟값을 g(t)라 할 때 g(0)+g(1)+g(2)의 값은?', const ['−2', '−1', '−3', '0', '11'], 'f(x)=(x−1)²−1이다. g(0)=−1, g(1)=−1, g(2)=0이므로 합은 −2이다.'),
    _q('d13_letter_interval', '구간 [0,a](a>0)에서 f(x)=x³−3x²의 최솟값이 −4가 되도록 하는 a의 범위는?', const ['a≥2', '0<a<2', 'a>3', 'a=2만', 'a≤2'], 'f′(x)=3x(x−2)이고 x=2에서 극솟값 −4를 갖는다. 구간에 x=2가 포함되는 a≥2일 때 최솟값이 −4이다.'),
    _q('d13_half_range_ineq', 'x≥0인 모든 실수 x에 대하여 x³−3x+k≥0이 성립하도록 하는 k의 최솟값은?', const ['2', '−2', '0', '4', '1'], 'g(x)=x³−3x는 x=1에서 최솟값 −2를 갖는다. −2+k≥0이어야 하므로 k의 최솟값은 2이다.'),
    _q('d13_half_range_ineq', 'x≥−1인 모든 실수 x에 대하여 x³−3x²−9x+a≥0이 성립하도록 하는 a의 최솟값은?', const ['27', '−27', '18', '9', '30'], 'h′(x)=3(x−3)(x+1)이므로 x≥−1에서 h는 x=3까지 감소한 뒤 증가한다. h(3)=−27이므로 a≥27이고 최솟값은 27이다.'),
  ];

  static MathProblem _q(String typeId, String stem, List<String> options, String explanation, {GeometryDiagramExtras? geometryExtras}) => MathProblem(
    question: '$stem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
    answer: '1',
    explanation: explanation,
    multipleChoiceGridLayout: true,
    practiceTypeId: typeId,
    geometryExtras: geometryExtras,
  );

  static GeometryDiagramExtras _diagram(String id, String caption) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.calcCurve,
    labels: [id, caption],
  );
}
