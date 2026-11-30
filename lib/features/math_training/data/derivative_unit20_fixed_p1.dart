import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 20단원 B-01~B-08 고정 문항.
abstract final class DerivativeUnit20FixedP1 {
  static final List<MathProblem> all = <MathProblem>[
    _q(
      'd18_claim_range',
      '실수 C에 대하여 f(x)=x²−2x+C이고 a=1, b=3이다. 다음 세 주장이 모두 성립하는 C의 범위는? ㄱ. f(a)/a<f(b)/b  ㄴ. f′(a)<f′(b)  ㄷ. f(b)−f(a)>b−a',
      const ['C<3', 'C≤3', 'C>3', 'C≥3', '모든 실수'],
      '원점 연결선 기울기는 C−1과 (C+3)/3이므로 ㄱ에서 C<3을 얻는다. ㄴ은 0<4로 항상 참이고 ㄷ은 4>2로 항상 참이어서 최종 범위는 C<3이다.',
      diagram: _diagram('d20ComparisonLines', '원점 연결선·접선·할선은 각각 따로 계산해.'),
    ),
    _q(
      'd18_claim_range',
      'g(x)=x²+1+c이고 c는 실수이다. 원점과 (−2,g(−2)), (−1,g(−1))을 잇는 두 직선의 기울기가 모두 음수이고, 첫째 기울기가 둘째보다 작을 c의 범위는?',
      const ['−2<c<1', '−2≤c<1', '−5<c<1', 'c>1', 'c<1'],
      '두 기울기는 −(5+c)/2와 −(2+c)이다. 둘 다 음수이려면 c>−2이고, 첫째가 더 작으려면 c<1이므로 −2<c<1이다. 양 끝에서는 각각 기울기 0 또는 같은 기울기가 되어 제외된다.',
    ),
    _q(
      'd18_guarantee',
      '다항함수 f가 f(0)=0, f(2)=2, f′(1)=1을 만족한다. 구간 [0,2]의 평균변화율 m에 대하여 f′(0)<m<f′(2)가 보장되지 않음을 보이는 반례쌍은?',
      const [
        'f(x)=x²−x, g(x)=−x²+3x',
        'f(x)=x²−x, g(x)=x²+x',
        'f(x)=x²+x, g(x)=−x²+3x',
        'f(x)=x², g(x)=−x²+2x',
        'f(x)=x+1, g(x)=−x+1',
      ],
      '두 함수는 모두 세 조건을 만족하고 평균변화율은 1이다. 그러나 f의 양끝 미분계수는 −1, 3이고 g의 양끝 미분계수는 3, −1이어서 같은 자료에서 결론이 달라진다.',
      diagram: _diagram('d20CounterexamplePair', '같은 가정을 모두 만족하지만 끝점 기울기 순서는 반대야.'),
    ),
    _q(
      'd18_guarantee',
      '다항함수 f가 f(1)=2, f(3)=4를 만족하고 m은 [1,3]에서의 평균변화율이다. 다음 추가자료 중 f′(1)<m을 반드시 보장하는 것은? 각 보기는 따로 적용한다.',
      const [
        'f는 이차함수이고 f(2)=2이다.',
        'f(2)=2이다.',
        'f′(1)=f′(3)이다.',
        'f(1)<f(3)이다.',
        'f′(3)>m이다.',
      ],
      'm=1이다. ①에서는 세 점을 지나는 이차함수가 f(x)=x²−3x+4로 유일하여 f′(1)=−1<1이다. ②는 여기에 λ(x−1)(x−2)(x−3)을 더해 f′(1)을 바꿀 수 있다. ③·④·⑤도 f′(1)<m을 강제하지 못한다.',
    ),
    _q(
      'd18_guarantee',
      'f는 [−1,2]에서 연속이고 (−1,2)에서 미분가능하다. f(−1)=4를 유지하고 모든 내부 x에서 f′(x)<−2가 성립하도록 f(2)=k를 정할 때 옳은 것은?',
      const [
        'k<−2이고, 예를 들어 k=−5일 때 f(x)=−3x+1이 가능하다.',
        'k≤−2이고, k=−2일 때 f(x)=−2x+2가 가능하다.',
        'k>−2이고, 예를 들어 k=1이 가능하다.',
        '모든 실수 k가 가능하다.',
        '어떤 k도 가능하지 않다.',
      ],
      '평균값 정리로 (k−4)/3<−2가 필요하므로 k<−2이다. 반대로 k<−2이면 두 끝점을 잇는 일차함수의 기울기가 −2보다 작아 충분하다. 기존 k=1은 평균기울기 −1이라 조건과 모순된다.',
    ),
    _q(
      'd18_sign_combo',
      'f는 실수 전체에서 미분가능하고 a<0<b, f(a)>0>f(b), f′(a)<0, f′(b)=0이다. 반드시 참인 주장만을 고른 것은? ㄱ. f(a)/a<f(b)/b  ㄴ. (f(b)−f(a))/(b−a)<0  ㄷ. f′(a)/f′(b)<0',
      const ['ㄴ', 'ㄱ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      'ㄴ은 음수인 분자를 양수 b−a로 나누므로 참이다. ㄷ은 분모가 0이라 정의되지 않는다. ㄱ의 두 기울기는 모두 음수지만 어느 쪽이 더 작은지는 조건만으로 정해지지 않는다.',
    ),
    _q(
      'd18_tangent_intercept',
      'f는 a, b에서 미분가능하고 a<0<b이다. 각 접선이 a에서 y=mx+r, b에서 y=nx+s이며 r>0, s>0일 때 반드시 옳은 것은?',
      const [
        'f(a)/a<m이고 n<f(b)/b이다.',
        'm<f(a)/a이고 f(b)/b<n이다.',
        'f(a)/a<m이고 f(b)/b<n이다.',
        'm<f(a)/a이고 n<f(b)/b이다.',
        'r>0, s>0이므로 m<0이고 n>0이다.',
      ],
      '접선이 접점을 지나므로 f(a)=ma+r, f(b)=nb+s이다. 따라서 m−f(a)/a=−r/a>0이고 n−f(b)/b=−s/b<0이어서 f(a)/a<m, n<f(b)/b이다.',
      diagram: _diagram('d20TangentIntercept', '접선의 절편을 접점 통과식에 넣고 입력 부호를 확인해.'),
    ),
    _q(
      'd18_guarantee',
      '다항함수 f가 f(1)=1, 모든 1<x<3에서 1<f′(x)<2를 만족한다. 다음 중 보장되는 주장만을 고른 것은? ㄱ. f(3)/3>f(1)/1  ㄴ. 2<f(3)−f(1)<4  ㄷ. f′(1)<f′(3)',
      const ['ㄱ, ㄴ', 'ㄱ', 'ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      '평균값 정리로 1<(f(3)−f(1))/2<2이므로 ㄴ이 보장된다. 따라서 f(3)>3이고 ㄱ도 참이다. 내부의 도함수 범위는 양끝 미분계수의 증가 순서를 보장하지 않으므로 ㄷ은 보장되지 않는다.',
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
