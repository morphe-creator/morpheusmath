import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 13단원 B 12문항과 T 16문항.
abstract final class DerivativeUnit13FixedP1 {
  static final List<MathProblem> all = <MathProblem>[
    _q('d13q_shape_extrema', '함수 f(x)=x⁴−8x²에 대한 설명으로 옳은 것은?', const [
      '극댓값은 0, 극솟값은 −16이고 W 모양이다.',
      '극댓값은 0, 극솟값은 −16이고 M 모양이다.',
      '극댓값은 16, 극솟값은 0이다.',
      '극값을 하나만 갖는다.',
      '왼쪽은 아래로, 오른쪽은 위로 뻗는다.',
    ], 'f′(x)=4x(x−2)(x+2)이므로 x=0에서 극대 0, x=±2에서 극소 −16인 W 모양이다.'),
    _q('d13q_shape_extrema', '함수 f(x)=−x⁴+8x²의 그래프에 대한 설명으로 옳은 것은?', const [
      '극댓값은 16, 극솟값은 0이고 M 모양이다.',
      '극댓값은 0, 극솟값은 −16이고 W 모양이다.',
      '극댓값은 16이고 극솟값은 없다.',
      '극값을 하나만 갖는다.',
      '양 끝은 위로 뻗는다.',
    ], 'x=±2에서 극대 16, x=0에서 극소 0이고 최고차항 계수가 음수이므로 M 모양이다.'),
    _q('d13q_shape_extrema', '함수 f(x)=x⁴+4x²에 대한 설명으로 옳은 것은?', const [
      'x=0에서 극솟값 0만 갖고 W 모양이 아니다.',
      'x=0에서 극댓값 0을 갖고 W 모양이다.',
      '극댓값은 0, 극솟값은 4이다.',
      'x=±2에서 극소이다.',
      '양 끝은 아래로 뻗는다.',
    ], 'f′(x)=4x(x²+2)이므로 x=0에서만 부호가 음수에서 양수로 바뀐다.'),
    _q('d13q_coeff_change', '모든 실수 k에 대하여 f(x)=x⁴−8x²+k의 극댓값과 극솟값의 차는?', const [
      '16', '0', '8', '32', 'k에 따라 달라진다.'
    ], '극댓값은 k, 극솟값은 k−16이므로 차는 16으로 일정하다.'),
    _q(
      'd13q_derivative_graph',
      'f′(x)=4x³−16x일 때 원함수 f의 극값에 대한 옳은 설명은?',
      const [
        'x=±2에서 극소이고 x=0에서 극대이다.',
        'x=±2에서 극대이고 x=0에서 극소이다.',
        'x=−2에서만 극소이다.',
        'x=0에서는 극값이 아니다.',
        '도함수만으로 극댓값 자체를 정할 수 있다.',
      ],
      '도함수 부호는 −,+,−,+ 순서여서 x=±2에서 극소, x=0에서 극대이다.',
      geometryExtras: _diagram('d13DerivativeW', '도함수의 세 교점과 부호 변화를 읽어요.'),
    ),
    _q(
      'd13q_derivative_graph',
      'f′(x)=4x²(x−3)일 때 옳은 설명은?',
      const [
        'x=0에서 극값이 아니고 평평하게 지나며, x=3에서 극소이다.',
        'x=0에서 극소이고 x=3에서 극대이다.',
        'x=0과 x=3에서 모두 극소이다.',
        'x=0에서 극대이다.',
        'f는 실수 전체에서 감소한다.',
      ],
      'x=0은 중근이라 부호가 바뀌지 않고, x=3에서 음수에서 양수로 바뀐다.',
      geometryExtras: _diagram('d13DerivativeTouch', '중근에서는 x축에 닿고, 단순근에서는 가로질러요.'),
    ),
    _q('d13q_shape_extrema', '다음 중 극값을 세 개 갖는 함수는?', const [
      'y=x⁴−8x²+4x',
      'y=x⁴+8x²',
      'y=x⁴',
      'y=x⁴−4x³',
      'y=(x−1)⁴',
    ], '첫 함수의 도함수 4(x³−4x+1)는 서로 다른 세 실근을 갖는다.'),
    _q('d13q_symmetry', '함수 f(x)=x⁴−8x²+16의 극댓값과 극솟값은?', const [
      '극댓값 16, 극솟값 0',
      '극댓값 0, 극솟값 −16',
      '극댓값 16, 극솟값 −16',
      '극댓값 0, 극솟값 16',
      '극댓값 32, 극솟값 0',
    ], 'x=0에서 16, x=±2에서 0이며 f(x)=(x²−4)²이다.'),
    _q('d13q_shape_extrema', 'f(x)=−x⁴+kx²+1이 극값을 세 개 갖도록 하는 k의 범위는?', const [
      'k>0', 'k<0', 'k≥0', 'k≤0', '모든 실수 k'
    ], 'f′(x)=−2x(2x²−k)가 서로 다른 세 실근을 가지려면 k>0이다.'),
    _q('d13q_shape_extrema', '정수 k=−4부터 4까지 f(x)=x⁴+kx²가 극댓값을 갖게 하는 k의 개수는?', const [
      '4', '5', '3', '9', '8'
    ], '최고차항 계수가 양수이므로 극댓값은 k<0일 때만 생긴다. 가능한 값은 −4,−3,−2,−1이다.'),
    _q('d13q_coeff_change', 'f(x)=x⁴−8x²에서 최고차항만 −x⁴으로 바꾼 g(x)=−x⁴−8x²에 대한 설명으로 옳은 것은?', const [
      '양 끝이 아래로 바뀌고 g는 원점에서 극댓값만 하나 갖는다.',
      'g도 W 모양이다.',
      '양 끝의 방향은 그대로이다.',
      'g는 f를 x축 대칭이동한 함수이다.',
      '두 함수 모두 극댓값을 갖지 않는다.',
    ], 'g′(x)=−4x(x²+4)이므로 x=0에서 극대 하나만 갖고 양 끝은 아래로 뻗는다.'),
    _q('d13q_shape_extrema', 'f(x)=x⁴+kx²−1이 극댓값을 갖도록 하는 k의 범위는?', const [
      'k<0', 'k>0', 'k≤0', 'k≥0', '모든 실수 k'
    ], '상수항은 극값에 영향을 주지 않고, k<0일 때 W 모양이 되어 극댓값이 생긴다.'),
    _q('d13q_coeff_change', 'f(x)=x⁴−8x²에서 이차항만 +8x²로 바꾼 g에 대한 설명으로 옳은 것은?', const [
      'f는 W 모양이고 g는 극솟값만 하나 갖는다.',
      'g는 f를 위로 16만큼 평행이동한 것이다.',
      '두 함수 모두 W 모양이다.',
      '극값의 x좌표는 두 함수가 같다.',
      'g는 M 모양이다.',
    ], 'g′(x)=4x(x²+4)이므로 x=0에서 극소 하나만 갖는다.'),
    _q('d13q_coeff_change', 'f(x)=x⁴−8x²+3에서 상수항만 9로 바꾼 g에 대한 설명으로 옳은 것은?', const [
      'g의 그래프는 f의 그래프를 위로 6만큼 평행이동한 것이다.',
      '극값을 갖는 x좌표가 바뀐다.',
      '극댓값은 같고 극솟값만 바뀐다.',
      'W 모양이 사라진다.',
      'g는 y축 대칭이 아니다.',
    ], '상수항만 6 커졌으므로 도함수와 개형은 그대로이고 y값만 6 커진다.'),
    _q('d13q_coeff_change', 'f(x)=x⁴−8x²+3에서 이차항만 +8x²로 바꾼 g에 대한 설명으로 옳은 것은?', const [
      '양 끝 방향은 같고 g는 극댓값 없이 극솟값만 하나 갖는다.',
      '양 끝 방향이 뒤집힌다.',
      '두 함수 모두 W 모양이다.',
      'g는 f를 위로 16만큼 평행이동한 것이다.',
      '두 함수 모두 극댓값을 갖는다.',
    ], '최고차항은 그대로라 양 끝은 같고, g′(x)=4x(x²+4)이므로 극소 하나만 갖는다.'),
    _q('d13q_derivative_graph', 'f(x)=x⁴−4x³의 극값에 대한 설명으로 옳은 것은?', const [
      '극솟값 −27 하나만 갖는다.',
      '극댓값 0과 극솟값 −27을 모두 갖는다.',
      'x=0과 x=3에서 모두 극소이다.',
      '극값을 갖지 않는다.',
      'x=3에서 극대이다.',
    ], 'f′(x)=4x²(x−3)에서 x=0은 중근이라 극값이 아니고 x=3에서 극소 −27이다.'),
    _q('d13q_shape_extrema', 'f(x)=x⁴−4x²+k에서 f(x)=0이 서로 다른 네 실근을 갖게 하는 정수 k의 개수는?', const [
      '3', '5', '4', '2', '1'
    ], '극댓값 k>0, 극솟값 k−4<0이므로 0<k<4이고 정수는 1,2,3이다.'),
    _q('d13q_shape_extrema', 'f(x)=−x⁴+kx²가 극댓값을 갖도록 하는 k의 범위는?', const [
      '모든 실수 k', 'k>0', 'k<0', 'k≥0', 'k≤0'
    ], '최고차항 계수가 음수이므로 k와 관계없이 극댓값이 존재한다.'),
    _q('d13q_shape_extrema', 'f(x)=x⁴+cx²+1의 극댓값 조건을 구하는 풀이 중 틀린 것은?', const [
      '최고차항 계수가 양수이므로 극값이 하나이면 그 하나가 극대이다.',
      'f′(x)=2x(2x²+c)이다.',
      '극댓값을 가지려면 c<0이다.',
      'c=0이면 극소만 있으므로 등호를 포함하지 않는다.',
      'c>0이면 x=0에서 극소만 갖는다.',
    ], '최고차항 계수가 양수이고 극값이 하나이면 그 하나는 극소이다.'),
    _q('d13q_coeff_change', 'f(x)=x⁴−2x²+k의 극댓값이 1일 때 k는?', const [
      '1', '0', '2', '−1', '1/2'
    ], 'x=0에서 극대이고 f(0)=k이므로 k=1이다.'),
    _q(
      'd13q_derivative_graph',
      'f′(x)=−4x³+16x일 때 원함수의 극값에 대한 설명으로 옳은 것은?',
      const [
        'x=±2에서 극대이고 x=0에서 극소이다.',
        'x=±2에서 극소이고 x=0에서 극대이다.',
        'x=2에서만 극대이다.',
        'x=0에서는 극값이 아니다.',
        '원함수도 x축과 세 번 만난다.',
      ],
      '도함수의 부호는 +,−,+,− 순서이므로 x=±2에서 극대, x=0에서 극소이다.',
      geometryExtras: _diagram('d13DerivativeM', '최고차항 계수가 음수인 도함수의 부호를 읽어요.'),
    ),
    _q('d13q_derivative_graph', 'f′(x)=4x³−16x이고 f(0)=3일 때 극댓값과 극솟값은?', const [
      '3, −13', '−13, 3', '3, 3', '0, −16', '3, 0'
    ], 'f(x)=x⁴−8x²+3이고 x=0에서 3, x=±2에서 −13이다.'),
    _q('d13q_symmetry', 'f(x)=x⁴+px³−8x²+qx+1이 y축 대칭일 때 p+q는?', const [
      '0', '1', '−8', '8', '정할 수 없다.'
    ], '홀수차 항의 계수 p와 q가 모두 0이어야 한다.'),
    _q('d13q_symmetry', 'f(x)=−x⁴+8x²+1의 극댓값과 극솟값은?', const [
      '극댓값 17, 극솟값 1',
      '극댓값 1, 극솟값 17',
      '극댓값 16, 극솟값 0',
      '극댓값 1, 극솟값 −15',
      '극댓값 17, 극솟값 −1',
    ], 'x=±2에서 17, x=0에서 1이고 y축 대칭인 M 모양이다.'),
    _q(
      'd13q_coefficient_sign',
      '그림의 사차함수 f(x)=ax⁴+bx³+cx²+dx+e의 계수 부호로 옳은 것은?',
      const [
        'a>0, b=0, c<0, d=0, e>0',
        'a>0, b=0, c>0, d=0, e>0',
        'a<0, b=0, c>0, d=0, e>0',
        'a>0, b=0, c<0, d=0, e<0',
        'a>0, b≠0, c<0, d≠0, e>0',
      ],
      '양 끝이 위여서 a>0, y축 대칭이라 b=d=0, W 모양이라 c<0, 양의 y절편으로 e>0이다.',
      geometryExtras: _diagram('d13CoeffSignsSymmetric', 'W 모양과 대칭, y절편으로 계수 부호를 읽어요.'),
    ),
    _q(
      'd13q_coefficient_sign',
      '같은 그림에서 0이 아닌 계수 가운데 양수인 것의 개수는?',
      const ['2', '1', '3', '4', '5'],
      'a와 e가 양수이고 c는 음수, b와 d는 0이므로 2개이다.',
      geometryExtras: _diagram('d13CoeffSignsSymmetric', 'W 모양과 대칭, y절편으로 계수 부호를 읽어요.'),
    ),
    _q(
      'd13q_coefficient_sign',
      '그림의 사차함수 계수 부호를 판단한 풀이 가운데 틀린 것은?',
      const [
        'y축과 만나는 점에서 내려가므로 최고차항 계수 a는 음수이다.',
        '양 끝이 위로 뻗으므로 a>0이다.',
        'y절편이 양수이므로 e>0이다.',
        'y축에서 내려가므로 d<0이다.',
        'y축 대칭이 아니므로 b와 d가 모두 0이지는 않다.',
      ],
      'y축에서의 기울기는 d=f′(0)이고 최고차항 계수 a는 양 끝 방향으로 읽는다.',
      geometryExtras: _diagram('d13CoeffSignsTilted', '양 끝과 y축 기울기는 서로 다른 계수의 정보예요.'),
    ),
    _q(
      'd13q_coefficient_sign',
      'y축 대칭인 W 모양 사차함수에서 c<0이라고 판단한 이유로 가장 옳은 것은?',
      const [
        'a>0이고 가운데가 극대·양옆이 극소인 W 모양이기 때문이다.',
        '양 끝이 위로 뻗기 때문이다.',
        'y절편이 양수이기 때문이다.',
        '원점에서 접선이 수평이기 때문이다.',
        '극값이 세 개이면 a의 부호와 관계없이 c<0이기 때문이다.',
      ],
      'a>0인 y축 대칭 사차함수에서 W 모양이 생기는 조건은 c<0이다.',
      geometryExtras: _diagram('d13CoeffSignsSymmetric', 'a의 부호와 W 모양을 함께 봐야 해요.'),
    ),
  ];

  static GeometryDiagramExtras _diagram(String mode, String caption) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.calcCurve,
        labels: [mode, caption],
      );

  static MathProblem _q(
    String typeId,
    String stem,
    List<String> options,
    String explanation, {
    GeometryDiagramExtras? geometryExtras,
  }) => MathProblem(
    question:
        '$stem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
    answer: '1',
    explanation: explanation,
    multipleChoiceGridLayout: true,
    practiceTypeId: typeId,
    geometryExtras: geometryExtras,
  );
}
