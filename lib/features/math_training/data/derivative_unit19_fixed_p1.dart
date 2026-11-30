import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 19단원 B-01~B-07, T-01~T-02 고정 문항.
/// 사차함수 T-03·T-04는 지침 §1-7에 따라 H-DER-23으로 이동되어 제외한다.
abstract final class DerivativeUnit19FixedP1 {
  static final List<MathProblem> all = <MathProblem>[
    _q(
      'd17_system_restore',
      '삼차함수 f(x)=ax³+bx²+cx+d가 f′(−1)=f′(2)=0, f(−1)=6, f(2)=−21을 만족할 때 f(x)와 극값 종류를 바르게 나타낸 것은?',
      const [
        'f(x)=2x³−3x²−12x−1, x=−1에서 극대이고 x=2에서 극소이다.',
        'f(x)=2x³+3x²−12x−1, x=−1에서 극소이고 x=2에서 극대이다.',
        'f(x)=x³−3x²−6x−1, x=−1에서 극대이고 x=2에서 극소이다.',
        'f(x)=2x³−3x²+12x−1, 두 위치 모두 극값이 아니다.',
        '조건을 만족하는 삼차함수는 없다.',
      ],
      'f′(x)=3a(x+1)(x−2)로 놓고 계수를 비교한다. 함수값 차에서 a=2를 얻고 나머지 계수는 b=−3, c=−12, d=−1이다. f′의 부호는 +,−,+이므로 −1에서 극대, 2에서 극소이다.',
      diagram: _diagram('d19ConditionFamily', '도함수의 두 근과 함수값으로 남은 계수를 정해.'),
    ),
    _q(
      'd17_system_restore',
      'f′(−1)=f′(1)=0, f(−1)+f(1)=4, f(0)=2인 삼차함수 f를 하나로 정하기 위해 추가할 정보는?',
      const ['f(1)=0', 'f′(1)=0', 'f(−1)+f(1)=4', 'f(0)=2', 'f′(−1)=0'],
      '주어진 조건은 f(x)=a(x³−3x)+2로 정리되어 a가 남는다. f(1)=0을 추가하면 −2a+2=0에서 a=1로 유일하게 정해진다. 다른 보기는 이미 주어진 정보를 반복한다.',
    ),
    _q(
      'd17_system_restore',
      '삼차함수 f가 f′(0)=f′(2)=0, f(0)=f(2)=1을 만족한다고 할 때 옳은 결론은?',
      const ['조건을 만족하는 삼차함수는 없다.', 'f(x)=1이 유일한 삼차함수이다.', '최고차항 계수는 0 아닌 아무 실수나 가능하다.', 'f(x)=x³−3x²+1이다.', 'f(x)=−x³+3x²+1이다.'],
      'f′(x)=3ax(x−2)이므로 f(x)=ax³−3ax²+1이다. f(2)=1을 대입하면 a=0이 되어 삼차함수 조건 a≠0과 모순된다.',
    ),
    _q(
      'd17_square_cond',
      '최고차항 계수가 1인 삼차함수 f가 f(0)=0, f′(1)=0, f(1)²=4를 만족한다. 가능한 함수와 x=1에서의 극값 종류를 바르게 나타낸 것은?',
      const [
        'x³−3x는 극소 −2, x³−4x²+5x는 극대 2이다.',
        'x³−3x 하나만 가능하며 극소 −2이다.',
        'x³−4x²+5x 하나만 가능하며 극대 2이다.',
        '두 함수 모두 x=1에서 극대이다.',
        '두 함수 모두 x=1에서 극소이다.',
      ],
      'f(1)²=4에서 f(1)=−2와 2를 모두 확인한다. 각각 f=x³−3x, f=x³−4x²+5x이고 도함수 부호 변화는 각각 −→+, +→−이다.',
    ),
    _q(
      'd17_abs_root_count',
      '최고차항 계수가 1인 삼차함수 f가 f′(0)=f′(2)=0, f(0)=3을 만족할 때 |f(x)|=3의 서로 다른 실근 개수는?',
      const ['3개', '2개', '4개', '5개', '6개'],
      'f(x)=x³−3x²+3이다. f=3은 서로 다른 근 0,3을 갖고 f=−3은 극솟값 −1보다 낮아 한 근만 갖는다. 두 수준은 달라 해가 겹치지 않으므로 합계 3개이다.',
      diagram: _diagram('d19AbsoluteLevels', 'f=3과 f=−3의 교점을 따로 센 뒤 합쳐.'),
    ),
    _q(
      'd17_interval_extremum',
      'f′(−2)=f′(0)=0, f(−2)=−3, f(0)=1인 삼차함수 f가 [−3,1]에서 최댓값과 최솟값을 갖는 모든 x는?',
      const ['최대: x=−3, 0, 최소: x=−2, 1', '최대: x=0, 최소: x=−2', '최대: x=−2, 1, 최소: x=−3, 0', '최대: x=−3, 최소: x=1', '최대: x=1, 최소: x=−3'],
      'f(x)=−x³−3x²+1이다. 후보 x=−3,−2,0,1에서 함숫값은 각각 1,−3,1,−3이므로 최대는 −3과 0, 최소는 −2와 1에서 얻는다.',
    ),
    _q(
      'd17_min_slope_tangent',
      '곡선 y=x³−3x²+5x+3의 접선 중 기울기가 가장 작은 직선과 두 좌표축으로 둘러싸인 삼각형의 넓이는?',
      const ['접선 y=2x+4, 넓이 4', '접선 y=2x−4, 넓이 4', '접선 y=x+2, 넓이 2', '접선 y=2x+4, 넓이 8', '접선 y=3x+3, 넓이 3/2'],
      'f′(t)=3(t−1)²+2이므로 t=1에서 최소 기울기 2이다. f(1)=6이므로 접선은 y=2x+4이고 축 교점은 (−2,0), (0,4)여서 넓이는 4이다.',
      diagram: _diagram('d19MinimumSlope', '도함수의 최솟값을 만드는 접점에서 접선식을 세워.'),
    ),
    _q(
      'd17_factor_restore',
      '최고차항 계수가 1인 삼차함수 f가 f(1)=f′(1)=0, f(0)=−2를 만족할 때 f(3)의 값은?',
      const ['4', '2', '8', '20', '0'],
      'x=1은 중근이므로 f(x)=(x−1)²(x−β)로 놓는다. f(0)=−β=−2에서 β=2이고 f(3)=2²×1=4이다.',
    ),
    _q(
      'd17_factor_restore',
      '최고차항 계수가 1인 삼차함수 f가 f′(−1)=f′(3)=0이고 x=−1에서 극댓값 10을 갖는다. f(x)와 극솟값은?',
      const [
        'f(x)=x³−3x²−9x+5, 극솟값 −22',
        'f(x)=x³+3x²−9x+5, 극솟값 −4',
        'f(x)=x³−3x²+9x+5, 극솟값 10',
        'f(x)=x³−3x²−9x−5, 극솟값 −32',
        '조건을 만족하는 함수는 없다.',
      ],
      'f′(x)=3(x+1)(x−3)이므로 f=x³−3x²−9x+C이다. f(−1)=10에서 C=5이고 x=3에서 극소이며 f(3)=−22이다.',
    ),
  ];

  static MathProblem _q(String typeId, String stem, List<String> options, String explanation, {GeometryDiagramExtras? diagram}) => MathProblem(
    question: '$stem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
    answer: '1',
    explanation: explanation,
    multipleChoiceGridLayout: true,
    practiceTypeId: typeId,
    geometryExtras: diagram,
  );

  static GeometryDiagramExtras _diagram(String kind, String caption) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.calcCurve,
    labels: [kind, caption],
  );
}
