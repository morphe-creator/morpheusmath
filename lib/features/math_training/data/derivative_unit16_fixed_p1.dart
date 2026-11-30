import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 16단원 「속도·가속도와 미분 종합」 B 7문항·T 4문항.
abstract final class DerivativeUnit16FixedP1 {
  static final List<MathProblem> all = <MathProblem>[
    _q('d14_one_point_values', '위치가 s(t)=3t²−14t+9 m인 점의 2초에서의 (속도, 가속도, 속력)는?', const ['(−2 m/s, 6 m/s², 2 m/s)', '(−7 m, −2 m/s, 6 m/s²)', '(2 m/s, 6 m/s², −2 m/s)', '(−2 m/s, 0 m/s², 2 m/s)', '(−2 m/s, 6 m/s², −2 m/s)'], 'v(t)=6t−14, a(t)=6이므로 v(2)=−2 m/s, a(2)=6 m/s²이고 속력은 2 m/s이다.', diagram: _diagram('d16MotionQuantities', '위치의 기울기는 속도, 속도의 기울기는 가속도야.')),
    _q('d14_direction_change', '0≤t≤4에서 v(t)=(t−1)²(t−3)일 때 정지시각과 방향 전환 시각은?', const ['정지 1,3초 / 전환 3초', '정지 1,3초 / 전환 1,3초', '정지 3초 / 전환 3초', '정지 1초 / 전환 없음', '정지 1,3초 / 전환 없음'], '1은 이중근이라 속도 부호가 바뀌지 않고 3은 단순근이라 음수에서 양수로 바뀐다.', diagram: _diagram('d16DirectionChange', '속도 0인 점의 양쪽 부호를 확인해.')),
    _q('d14_displacement_distance', '위치가 s(t)=2t³−9t²+12t+1 m일 때 0초부터 3초까지의 (변위, 총 이동거리)는?', const ['(9 m, 11 m)', '(11 m, 9 m)', '(9 m, 9 m)', '(−9 m, 11 m)', '(9 m, 10 m)'], 'v(t)=6(t−1)(t−2)이므로 1,2초에서 나눈다. 위치는 1,6,5,10이고 변위는 9 m, 이동거리는 5+1+5=11 m이다.', diagram: _diagram('d16DisplacementDistance', '방향 전환점에서 나누어 위치 차의 절댓값을 더해.')),
    _q('d14_table_motion', '0≤t≤3에서 위치가 s(0)=4, s(1)=8, s(3)=−2이고 표 사이 운동은 주어지지 않았다. 반드시 옳은 것은?', const ['평균속도 −2 m/s이며 총 이동거리는 정확히 정할 수 없다.', '평균속도 2 m/s이며 총 이동거리는 정할 수 없다.', '평균속도 −2 m/s이며 총 이동거리는 14 m이다.', '평균속도 14/3 m/s이며 총 이동거리는 14 m이다.', '평균속도 −2 m/s이며 총 이동거리는 6 m이다.'], '평균속도는 (−2−4)/3=−2 m/s이다. 표 사이의 추가 왕복을 배제할 수 없어 총 이동거리는 확정할 수 없다.'),
    _q('d14_one_point_values', '1<t<3에서 속도가 v(t)=2t−8인 운동에 대한 설명으로 옳은 것은?', const ['음의 방향으로 움직이고 가속도는 양수이며 속력이 감소한다.', '양의 방향으로 움직이고 속력이 증가한다.', '음의 방향으로 움직이고 속력이 증가한다.', '가속도가 음수이고 속력이 감소한다.', '양의 방향으로 움직이고 가속도는 음수이다.'], '이 구간에서 v<0, a=2>0이므로 음의 방향으로 움직이지만 속도는 0에 가까워져 속력은 감소한다.'),
    _q('d14_one_point_values', 'G는 위치 s(t)=−t²+4t+3, H는 속도 v(t)=−2t+4의 그래프이다. 1초의 (속력, 가속도)를 읽는 방법은?', const ['(G의 접선 기울기의 절댓값, H의 접선 기울기)', '(G의 y값, H의 y값)', '(H의 접선 기울기의 절댓값, G의 접선 기울기)', '(H의 y값의 절댓값, G의 y값)', '(H의 접선 기울기, G의 접선 기울기)'], '위치 그래프 G의 접선 기울기가 속도이므로 그 절댓값이 속력이고, 속도 그래프 H의 접선 기울기가 가속도이다.', diagram: _diagram('d16MotionQuantities', '그래프의 y값과 접선 기울기의 역할을 구별해.')),
    _q('d14_direction_change', '0≤t≤2에서 s(t)=t³−12t+7이다. v(t)=0의 모든 대수적 해, 범위 안 정지시각, 범위 내부 방향 전환을 바르게 구별한 것은?', const ['대수적 해 −2,2 / 정지 2초 / 내부 방향 전환 없음', '대수적 해 −2,2 / 정지 −2,2초 / 방향 전환 2번', '대수적 해 2 / 정지 2초 / 방향 전환 1번', '대수적 해 −2 / 정지 없음 / 방향 전환 없음', '대수적 해 −2,2 / 정지 2초 / 내부 방향 전환 2초'], 'v(t)=3(t−2)(t+2)이다. −2는 범위 밖이고 2는 끝시각이라 이후 부호가 주어지지 않았으므로 범위 내부 전환으로 세지 않는다.'),
    _q('d14_two_points', 'xP=t²−4t, xQ=−t²+8t일 때 두 점의 속도가 같아지는 순간 두 점 사이의 거리는?', const ['18', '12', '15', '3', '2'], 'vP=2t−4, vQ=−2t+8에서 t=3이다. 두 위치는 −3과 15이므로 거리는 18이다.'),
    _q('d14_two_points', 'xP=t³−3t, xQ=2t²+t이고 t≥0일 때 속도가 같아지는 시각과 그 순간 두 점의 가속도는?', const ['t=2, aP=12, aQ=4', 't=−2/3, aP=−4, aQ=4', 't=2, aP=6, aQ=2', 't=1, aP=6, aQ=4', 't=0, aP=0, aQ=4'], '3t²−3=4t+1에서 (3t+2)(t−2)=0이고 t≥0이므로 t=2이다. 가속도는 6t와 4이므로 12와 4이다.'),
    _q('d14_velocity_zero_cond', 's(t)=t³−6t²+at인 점이 t=1에서 방향을 바꿀 때 a와 다른 방향 전환 시각의 합은?', const ['12', '9', '3', '4', '13'], 'v(t)=3t²−12t+a이고 v(1)=0에서 a=9이다. v=3(t−1)(t−3)이므로 다른 전환 시각은 3, 합은 12이다.'),
    _q('d14_velocity_zero_cond', 't>0에서 s(t)=t³−3t²+at인 점이 운동 방향을 바꾸지 않도록 하는 a의 범위는?', const ['a≥3', 'a>3', 'a≤3', 'a<3', '0≤a≤3'], 'v(t)=3t²−6t+a의 판별식이 0 이하이면 부호가 바뀌지 않는다. D/4=9−3a≤0에서 a≥3이다.'),
  ];

  static MathProblem _q(String id, String stem, List<String> options, String explanation, {GeometryDiagramExtras? diagram}) => MathProblem(question: '$stem\n${[for (var i=0;i<5;i++) '${i+1}. ${options[i]}'].join('\n')}', answer: '1', explanation: explanation, multipleChoiceGridLayout: true, practiceTypeId: id, geometryExtras: diagram);
  static GeometryDiagramExtras _diagram(String id, String caption) => GeometryDiagramExtras(kind: GeometryDiagramKind.calcCurve, labels: [id, caption]);
}
