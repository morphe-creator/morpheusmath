import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 17단원 B-01~B-06 고정 문항.
abstract final class DerivativeUnit17FixedP1 {
  static final List<MathProblem> all = <MathProblem>[
    _q(
      'd15_external_lines',
      '점 P(2,2)를 지나 곡선 y=x²−2x+3에 접하는 모든 직선을 바르게 모은 것은?',
      const [
        'y=2, y=4x−6',
        'y=2, y=4x+6',
        'y=4x−6 한 개뿐이다.',
        'y=2x−2, y=−2x+6',
        'y=2, y=4x−6, y=−4x+10',
      ],
      '접점을 t로 두고 P를 접선식에 대입하면 (t−1)(t−3)=0이다. t=1에서는 y=2, t=3에서는 y=4x−6을 얻고 두 직선 모두 P를 지난다.',
      diagram: _diagram('d17ExternalPoint', '곡선 밖의 한 점에서 서로 다른 두 접선이 그어질 수 있어.'),
    ),
    _q(
      'd15_wrong_slope',
      'f(x)=x³−2x+1이고 P(0,3)가 곡선 밖에 있다. P를 지나는 실제 접선의 접점과 직선은?',
      const [
        '접점 (−1,2), 접선 y=x+3',
        '접점 (0,1), 접선 y=−2x+3',
        '접점 (1,0), 접선 y=x+3',
        '접점 (−1,2), 접선 y=−2x+3',
        '접선이 존재하지 않는다.',
      ],
      '통과 조건은 3=−2t³+1이다. 유일한 실근 t=−1에서 f(−1)=2, f′(−1)=1이므로 접선은 y=x+3이다. f′(0)은 통과점의 x좌표를 접점으로 오해한 값이다.',
    ),
    _q(
      'd15_point_condition',
      'f(x)=x³−3x²+2x+5와 P(1,7)의 접점 조건이 −2t(t²−3t+3)=0이다. t로 나눈 뒤 접선이 없다고 한 풀이의 바른 교정은?',
      const [
        't=0을 복원하면 접선은 y=2x+5이다.',
        't=1을 골라 y=−x+8로 정한다.',
        '이차식에 실근이 없으므로 학생의 결론이 옳다.',
        't=0을 복원하면 접선은 y=2x+7이다.',
        't=0을 복원하면 접선은 y=2x+5와 y=−x+6이다.',
      ],
      '이차인수의 판별식은 음수지만 나누어 없앤 t=0은 실제 후보다. f(0)=5, f′(0)=2이므로 y=2x+5이고 P(1,7)를 지난다.',
      diagram: _diagram('d17RootCheck', '인수로 나누기 전에 0인 후보를 따로 확인해.'),
    ),
    _q(
      'd15_external_lines',
      'f(x)=x³+x²−x+2이고 L은 y=4x−1이다. 곡선과 L의 교점 x좌표가 −3, 1일 때 L의 접점을 바르게 판정한 것은?',
      const [
        '(1,3)에서 f′(1)=4이므로 그 점이 접점이다.',
        '(−3,−13)은 교점이므로 그 점이 접점이다.',
        '두 교점이 모두 접점이다.',
        'P(0,−1)를 지나므로 두 교점 모두 접점이다.',
        'f′(0)=−1이므로 L은 접선이 아니다.',
      ],
      'f′(1)=4로 직선 기울기와 같고 f(1)=3이므로 (1,3)이 접점이다. x=−3에서는 f′(−3)=20이므로 단순 교점이다.',
      diagram: _diagram('d17CandidateVerify', '교점마다 곡선의 기울기와 직선 기울기를 비교해.'),
    ),
    _q(
      'd15_quadrant_cond',
      '곡선 y=4x³에 접하면서 P(−1,0)를 지나는 직선 중 접점이 제3사분면에 있는 직선은?',
      const ['y=27x+27', 'y=−27x−27', 'y=27x−27', 'y=0', 'y=27x+27/2'],
      '접점 조건의 실근은 0, −3/2이다. 원점은 사분면에 속하지 않고 t=−3/2에서는 접점의 두 좌표가 모두 음수다. 기울기는 27이므로 y=27x+27이다.',
    ),
    _q(
      'd15_external_lines',
      '곡선 y=x³에 접하면서 곡선 밖의 점 P(7/3,9)를 지나는 모든 직선을 바르게 모은 것은?',
      const [
        'y=3x+2, y=27x/4−27/4, y=27x−54',
        'y=3x+2, y=27x−54',
        'y=3x−2, y=27x/4+27/4, y=27x+54',
        'y=27x/4−27/4 한 개뿐이다.',
        'y=3x+2, y=27x/4−27/4, y=27x+54',
      ],
      '접선 y=3t²x−2t³에 P를 대입하면 (t+1)(2t−3)(t−3)=0이다. t=−1, 3/2, 3에서 세 직선을 얻고 기울기가 모두 달라 서로 다른 접선이다.',
      diagram: _diagram('d17ExternalPoint', '모든 실근을 접선식으로 바꾸고 중복 여부까지 확인해.'),
    ),
  ];

  static MathProblem _q(
    String typeId,
    String stem,
    List<String> options,
    String explanation, {
    GeometryDiagramExtras? diagram,
  }) => MathProblem(
    question:
        '$stem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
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
