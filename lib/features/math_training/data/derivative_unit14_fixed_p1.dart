import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 14단원 「그래프와 실근의 개수」 B 7문항.
abstract final class DerivativeUnit14FixedP1 {
  static final List<MathProblem> all = <MathProblem>[
    _q(
      'd12_k_roots',
      '실수 전체에서 f(x)=−x³+6x²−9x+5이다. f(x)=k가 서로 다른 실근 3개를 갖는 k의 범위는?',
      const ['1<k<5', '1≤k≤5', 'k<1 또는 k>5', 'k=1 또는 k=5', '1<k≤5'],
      'f′(x)=−3(x−1)(x−3)이고 극솟값은 1, 극댓값은 5이다. 수평선이 두 극값 사이에 있을 때 세 단조 가지와 각각 한 번 만나므로 1<k<5이다.',
      geometryExtras: _diagram('d14CubicLevels', '극솟값 1과 극댓값 5 사이의 수평선은 세 번 만나요.'),
    ),
    _q(
      'd12_fix_multiplicity',
      'p(x)=x³−3x²−9x+5이다. p(x)=10의 서로 다른 실근을 바르게 센 것은?',
      const [
        'x=−1과 x=5의 2개',
        'x=−1을 두 번 세고 x=5를 더한 3개',
        '이중근 x=−1을 제외한 1개',
        'x=−1 하나',
        '실근이 없다.',
      ],
      'p(x)−10=(x+1)²(x−5)이므로 −1은 이중근, 5는 단순근이다. 서로 다른 위치는 −1과 5의 2개이다.',
    ),
    _q(
      'd12_interval_roots',
      'q(x)=x³−3x²+4이다. 방정식 q(x)=0의 제한 구간 (−1,3] 안에 있는 서로 다른 실근 수는?',
      const ['1개', '0개', '2개', '3개', '4개'],
      'q(x)=(x−2)²(x+1)이다. x=−1은 열린 끝점이라 제외하고 x=2만 포함하므로 1개이다.',
      geometryExtras: _diagram('d14RestrictedRoots', '열린 끝점 −1은 제외하고 접점 x=2는 포함해요.'),
    ),
    _q(
      'd12_k_roots',
      '다항함수 f의 도함수가 f′(x)=3(x−2)(x+2)일 때 f(x)=0의 서로 다른 실근 수에 대한 설명으로 옳은 것은?',
      const [
        '주어진 자료만으로 정해지지 않으며 f(0)을 알면 결정할 수 있다.',
        '항상 3개이다.',
        '항상 2개이다.',
        '항상 1개이다.',
        '도함수의 부호만으로 정확히 3개 또는 1개로 정해진다.',
      ],
      '도함수는 극점의 x좌표와 증감만 알려 준다. 원함수를 위아래로 옮기면 도함수는 같아도 x축과 만나는 개수가 달라지므로 함숫값 정보가 더 필요하다.',
      geometryExtras: _diagram('d14DerivativeOnly', '같은 도함수라도 원함수의 세로 위치에 따라 실근 수가 달라져요.'),
    ),
    _q(
      'd12_k_roots',
      'f(x)=−(x+2)³+6이다. f(x)=k의 서로 다른 실근 수에 대한 옳은 설명은?',
      const [
        '모든 실수 k에 대하여 1개이다.',
        'k=6일 때만 3개이다.',
        'k=6일 때 2개이고 나머지는 1개이다.',
        '모든 실수 k에 대하여 3개이다.',
        'k>6이면 3개, k<6이면 1개이다.',
      ],
      'f′(x)=−3(x+2)²은 x=−2의 양옆에서 모두 음수이다. 함수는 전체에서 엄격히 감소하므로 모든 수평선과 정확히 한 번 만난다.',
      geometryExtras: _diagram('d14MonotoneCubic', '수평으로 지나가는 점이 있어도 전체에서는 계속 감소해요.'),
    ),
    _q(
      'd12_line_intersect',
      '곡선 y=x³−3x+1과 직선 y=x+1의 교점의 서로 다른 x좌표 개수는?',
      const ['3개', '1개', '2개', '4개', '0개'],
      '두 식의 차는 x³−4x=x(x−2)(x+2)이므로 x=−2,0,2에서 만나 3개이다.',
      geometryExtras: _diagram('d14LineIntersections', '곡선과 기울어진 직선은 차이함수로 비교해요.'),
    ),
    _q(
      'd12_sign_interval',
      '삼차함수 p의 함수값이 p(−1)=−2, p(0)=1, p(1)=−2, p(3)=−2, p(4)=13이다. p(x)=0의 서로 다른 실근이 각각 하나씩 들어 있는 세 열린 구간은?',
      const [
        '(−1,0), (0,1), (3,4)',
        '(−1,0), (1,3), (3,4)',
        '(−1,0), (0,1), (1,3)',
        '(−2,−1), (0,1), (3,4)',
        '(0,1), (1,3), (3,4)',
      ],
      '끝값의 부호가 반대인 (−1,0), (0,1), (3,4)에 각각 실근이 존재한다. 삼차식의 서로 다른 실근은 최대 3개이므로 각 구간에 정확히 하나씩 있다.',
    ),
  ];

  static MathProblem _q(
    String typeId,
    String stem,
    List<String> options,
    String explanation, {
    GeometryDiagramExtras? geometryExtras,
  }) => MathProblem(
    question: '$stem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
    answer: '1',
    explanation: explanation,
    multipleChoiceGridLayout: true,
    practiceTypeId: typeId,
    geometryExtras: geometryExtras,
  );

  static GeometryDiagramExtras _diagram(String mode, String caption) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.calcCurve,
        labels: [mode, caption],
      );
}
