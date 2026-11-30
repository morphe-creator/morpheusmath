import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 18단원 B-01~B-06 고정 문항.
abstract final class DerivativeUnit18FixedP1 {
  static final List<MathProblem> all = <MathProblem>[
    _q(
      'd16_slope_count',
      'f(x)=((x−1)²−1)²+2에서 기울기가 0인 접점 수와 서로 다른 접선 수는?',
      const ['접점 3개, 접선 2개', '접점 3개, 접선 3개', '접점 2개, 접선 2개', '접점 2개, 접선 3개', '접점 1개, 접선 1개'],
      'f′(x)=4(x−1)((x−1)²−1)이므로 접점은 x=0,1,2이다. 접선은 각각 y=2, y=3, y=2이므로 접점은 3개지만 서로 다른 직선은 2개이다.',
      diagram: _diagram('d18LineDedup', '접점이 달라도 같은 수평 접선이 나올 수 있어.'),
    ),
    _q(
      'd16_slope_count',
      '곡선 y=−x³+3x+4에서 기울기가 m인 서로 다른 접선이 정확히 2개 존재하기 위한 m의 범위는?',
      const ['m<3', 'm≤3', 'm>3', 'm≥3', 'm=3'],
      'f′(x)=−3x²+3의 최댓값은 3이다. f′(t)=m이 서로 다른 두 실근을 가지려면 m<3이어야 한다. m=3에서는 t=0 하나만 남는다.',
      diagram: _diagram('d18SlopeRange', '도함수 그래프와 수평선의 교점 수를 비교해.'),
    ),
    _q(
      'd16_slope_through_point',
      '곡선 y=x³−3x+2의 기울기가 0인 접선 중 점 P(2,0)를 지나는 직선은?',
      const ['y=0', 'y=4', 'y=3x−6', 'y=−3x+6', '그런 접선은 없다.'],
      'f′(x)=3x²−3=0에서 t=±1이다. 접선은 y=0, y=4이고 이 중 P(2,0)를 지나는 직선은 y=0 하나이다.',
    ),
    _q(
      'd16_point_count',
      '곡선 y=x³+2x+1에 점 P(2,k)에서 그은 서로 다른 접선이 정확히 3개이기 위한 k의 범위는?',
      const ['5<k<13', '5≤k≤13', 'k<5 또는 k>13', 'k=5 또는 k=13', '5<k≤13'],
      '접점 조건은 k=−2t³+6t²+5이다. 오른쪽 함수는 t=0에서 5, t=2에서 13을 경곗값으로 가지므로 5<k<13에서 서로 다른 세 접선이 생긴다.',
      diagram: _diagram('d18PointCondition', '접점 조건 함수와 높이 k의 교점 수를 세어.'),
    ),
    _q(
      'd16_derivative_only',
      'f′(x)=3x²만 알고 있을 때 점 P(1,0)에서 곡선 y=f(x)에 그은 접선의 개수를 정하기 위해 추가로 필요한 정보는?',
      const ['f(0)', 'f′(0)', 'f′(1)', 'f″(0)', '도함수의 최고차항 계수'],
      'f(x)=x³+C이므로 도함수만으로는 세로 위치 C가 정해지지 않는다. f(0)=C를 알면 접점 조건을 완전히 세울 수 있다.',
    ),
    _q(
      'd16_slope_count',
      'f(x)=2x−3에서 기울기가 2인 접선의 접점 수와 서로 다른 접선 수는?',
      const ['접점은 무수히 많고 접선은 1개이다.', '접점과 접선이 모두 무수히 많다.', '접점과 접선이 모두 1개이다.', '접점은 1개이고 접선은 무수히 많다.', '접점과 접선이 모두 없다.'],
      '일차함수의 모든 점에서 기울기는 2이고 접선은 함수 자신 y=2x−3이다. 따라서 접점은 무수히 많지만 서로 다른 접선은 하나이다.',
    ),
  ];

  static MathProblem _q(
    String typeId,
    String stem,
    List<String> options,
    String explanation, {
    GeometryDiagramExtras? diagram,
  }) => MathProblem(
    question: '$stem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
    answer: '1',
    explanation: explanation,
    multipleChoiceGridLayout: true,
    practiceTypeId: typeId,
    geometryExtras: diagram,
  );

  static GeometryDiagramExtras _diagram(String kind, String caption) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.calcCurve,
        labels: [kind, caption],
      );
}
