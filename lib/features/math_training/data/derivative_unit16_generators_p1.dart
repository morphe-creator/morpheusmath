import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 16단원 「속도·가속도와 미분 종합」의 파라미터 문항 생성기.
abstract final class DerivativeUnit16GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd14_one_point_values',
    'd14_direction_change',
    'd14_displacement_distance',
    'd14_table_motion',
    'd14_two_points',
    'd14_velocity_zero_cond',
  };

  static MathProblem? generate(String typeId, Random random) => switch (typeId) {
    'd14_one_point_values' => _onePoint(random),
    'd14_direction_change' => _direction(random),
    'd14_displacement_distance' => _distance(random),
    'd14_table_motion' => _table(random),
    'd14_two_points' => _twoPoints(random),
    'd14_velocity_zero_cond' => _velocityCondition(random),
    _ => null,
  };

  static MathProblem _onePoint(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -4, 4);
    final b = -10 + random.nextInt(21);
    final c = -8 + random.nextInt(17);
    final t = random.nextInt(7);
    final position = a * t * t + b * t + c;
    final velocity = 2 * a * t + b;
    final acceleration = 2 * a;
    final s = '${_term(a, 't²')}${_signedTerm(b, 't')}${_signed(c)}';
    if (mode == 0) {
      return _mc('d14_one_point_values', '위치가 s(t)=$s m일 때 $t초에서의 (속도, 가속도, 속력)는?', '($velocity m/s, $acceleration m/s², ${velocity.abs()} m/s)', ['($position m, $velocity m/s, $acceleration m/s²)', '(${velocity.abs()} m/s, $acceleration m/s², $velocity m/s)', '($velocity m/s, 0 m/s², ${velocity.abs()} m/s)', '($position m/s, $acceleration m/s², ${position.abs()} m/s)'], 'v(t)=${_term(2 * a, 't')}${_signed(b)}, a(t)=$acceleration이고 속력은 |v($t)|=${velocity.abs()}이다.');
    }
    if (mode == 1) return _number('d14_one_point_values', '위치가 s(t)=$s m일 때 $t초에서의 순간속도는?', velocity, '위치식을 한 번 미분해 v(t)=${_term(2 * a, 't')}${_signed(b)}를 얻고 t=$t를 대입한다.');
    if (mode == 2) return _number('d14_one_point_values', '위치가 s(t)=$s m일 때 $t초에서의 속력은?', velocity.abs(), '속력은 속도의 절댓값이므로 |$velocity|=${velocity.abs()} m/s이다.');
    return _mc('d14_one_point_values', '위치가 s(t)=$s m인 운동에 대한 설명으로 옳은 것은?', '가속도는 모든 시각에서 $acceleration m/s²이다.', ['가속도는 모든 시각에서 $b m/s²이다.', '위치가 0이면 속도도 반드시 0이다.', '속력은 항상 속도와 같은 부호를 갖는다.', '속도 단위는 m/s²이다.'], '가속도는 위치식을 두 번 미분한 s′′(t)=$acceleration이다. 위치·속도·속력의 뜻과 단위를 구별해야 한다.');
  }

  static MathProblem _direction(Random random) {
    final mode = random.nextInt(4);
    final a = 1 + random.nextInt(6);
    var b = 1 + random.nextInt(7);
    if (b == a) b = b == 7 ? b - 1 : b + 1;
    final low = min(a, b);
    final high = max(a, b);
    if (mode == 0) {
      return _mc('d14_direction_change', '0≤t≤${high + 1}에서 v(t)=(t−$a)²(t−$b)일 때 정지시각과 방향 전환 시각은?', '정지 $low,$high초 / 방향 전환 $b초', ['정지 $low,$high초 / 방향 전환 $low,$high초', '정지 $b초 / 방향 전환 $b초', '정지 $a초 / 방향 전환 없음', '정지 $low,$high초 / 방향 전환 없음'], 't=$a는 짝수 중근이라 양쪽 부호가 같고, 단순근 t=$b에서만 속도 부호가 바뀐다.');
    }
    if (mode == 1) return _mc('d14_direction_change', '속도 v(t)=(t−$a)²인 점이 t=$a에서 보이는 운동은?', '잠깐 정지하지만 양쪽에서 같은 양의 방향으로 움직인다.', ['정지하면서 반드시 방향을 바꾼다.', '양쪽에서 음의 방향으로 움직인다.', '그 시각의 위치가 0이다.', '가속도가 항상 0이다.'], '속도는 t=$a에서 0이지만 양쪽에서 양수이므로 방향은 바뀌지 않는다.');
    if (mode == 2) return _mc('d14_direction_change', '관측 범위가 0≤t≤$a이고 v(t)=t−$a일 때 t=$a에 대한 판단으로 옳은 것은?', '끝시각에서 정지하지만 관측 범위 안의 양쪽 방향 전환으로 셀 수 없다.', ['관측 중 방향 전환이 정확히 한 번이다.', '속도가 0이 아니므로 정지가 아니다.', '음의 시각의 운동까지 확인해야 한다.', '끝시각은 언제나 방향 전환이다.'], '방향 전환은 주어진 범위 안에서 시각 양쪽의 속도 부호를 확인해야 한다. 끝시각 뒤 운동은 주어지지 않았다.');
    return _mc('d14_direction_change', '속도가 0인 시각을 찾은 뒤 방향 전환 여부를 판단하는 방법은?', '주어진 시간 범위 안에서 그 시각 양쪽의 속도 부호가 바뀌는지 확인한다.', ['위치가 0인지 확인한다.', '가속도가 양수인지 확인한다.', '속도의 중복도와 관계없이 모두 전환으로 센다.', '속력의 단위만 확인한다.'], '정지는 v=0이고 방향 전환은 그 전후의 속도 부호 변화다.');
  }

  static MathProblem _distance(Random random) {
    final mode = random.nextInt(4);
    final h = 1 + random.nextInt(7);
    final left = 1 + random.nextInt(5);
    final right = 1 + random.nextInt(5);
    final c = -10 + random.nextInt(21);
    final start = h - left;
    final end = h + right;
    final displacement = right * right - left * left;
    final distance = right * right + left * left;
    final s = '(t−$h)²${_signed(c)}';
    if (mode == 0) return _mc('d14_displacement_distance', '위치가 s(t)=$s m일 때 $start초부터 $end초까지의 (변위, 총 이동거리)는?', '($displacement m, $distance m)', ['($distance m, $displacement m)', '($displacement m, ${displacement.abs()} m)', '(${displacement.abs()} m, $distance m)', '(0 m, $distance m)'], 'v(t)=2(t−$h)이므로 t=$h에서 방향이 바뀐다. 변위는 끝 위치−처음 위치이고, 거리는 방향 전환점에서 나눈 위치 차의 절댓값 합이다.');
    if (mode == 1) return _number('d14_displacement_distance', '위치가 s(t)=$s m일 때 $start초부터 $end초까지의 총 이동거리는?', distance, 't=$h에서 방향이 바뀌므로 왼쪽 이동 $left² m와 오른쪽 이동 $right² m를 더해 $distance m이다.');
    if (mode == 2) return _number('d14_displacement_distance', '위치가 s(t)=$s m일 때 $start초부터 $end초까지의 변위는?', displacement, '변위는 s($end)−s($start)=$right²−$left²=$displacement m이다.');
    return _mc('d14_displacement_distance', '왕복 운동의 변위와 총 이동거리에 대한 설명으로 옳은 것은?', '처음과 끝 위치가 같아 변위가 0이어도 총 이동거리는 양수일 수 있다.', ['변위와 총 이동거리는 항상 같다.', '총 이동거리는 음수가 될 수 있다.', '변위는 각 구간 이동거리의 절댓값 합이다.', '끝점 위치만 알면 중간 왕복과 관계없이 총 이동거리가 정해진다.'], '변위는 끝 위치와 처음 위치의 차이고, 이동거리는 지나온 길이를 방향별로 나누어 더한 값이다.');
  }

  static MathProblem _table(Random random) {
    final mode = random.nextInt(4);
    final t = 2 + random.nextInt(7);
    final start = -10 + random.nextInt(21);
    final end = -10 + random.nextInt(21);
    final mid = -12 + random.nextInt(25);
    final delta = end - start;
    final table = 't(s): 0, 1, $t / s(m): $start, $mid, $end';
    if (mode == 0) return _mc('d14_table_motion', '위치표가 $table 일 때 반드시 옳은 것은?', '평균속도는 ${_fraction(delta, t)} m/s이고 총 이동거리는 이 표만으로 정확히 정할 수 없다.', ['평균속도는 ${_fraction((end - start).abs(), t)} m/s이고 총 이동거리는 정해진다.', '평균속도는 ${mid - start} m/s이다.', '총 이동거리는 반드시 ${(mid - start).abs() + (end - mid).abs()} m이다.', '표 사이에는 방향 전환이 없다고 보아야 한다.'], '평균속도는 전체 변위를 전체 시간으로 나눈다. 표 사이에서 추가 왕복이 있었는지는 알 수 없어 총 이동거리는 확정할 수 없다.');
    if (mode == 1) return _mc('d14_table_motion', '위치표가 $table 일 때 평균속도를 나타낸 식은?', '($end−$start)/$t', ['|$end−$start|/$t', '($mid−$start)/1', '($end+$start)/$t', '($end−$mid)/$t'], '평균속도는 (끝 위치−처음 위치)/(끝 시각−처음 시각)이다.');
    if (mode == 2) return _mc('d14_table_motion', '위치표가 $table 일 때 총 이동거리를 확정하려면 추가로 필요한 정보는?', '표 사이에서의 운동 방향과 모든 방향 전환 정보', ['처음 위치의 부호만', '끝 위치의 절댓값만', '시간 단위만', '평균속도의 부호만'], '몇 시각의 위치만으로는 그 사이의 추가 왕복을 배제할 수 없다.');
    return _mc('d14_table_motion', '미분가능한 운동의 몇 시각 위치만 주어졌을 때의 판단으로 옳은 것은?', '표의 연속 두 위치 차를 더한 값은 추가 왕복이 없다고 보장될 때만 총 이동거리이다.', ['항상 정확한 총 이동거리이다.', '평균속도도 정할 수 없다.', '중간 위치는 평균속도 계산에 반드시 필요하다.', '총 이동거리는 변위보다 항상 작다.'], '정확한 총 이동거리에는 구간별 방향을 알 수 있는 자료가 필요하다.');
  }

  static MathProblem _twoPoints(Random random) {
    final mode = random.nextInt(4);
    final t = 1 + random.nextInt(7);
    final p = -8 + random.nextInt(17);
    final q = p + 4 * t;
    final c1 = -8 + random.nextInt(17);
    final c2 = -8 + random.nextInt(17);
    final xp = 't²${_signedTerm(p, 't')}${_signed(c1)}';
    final xq = '−t²${_signedTerm(q, 't')}${_signed(c2)}';
    final posP = t * t + p * t + c1;
    final posQ = -t * t + q * t + c2;
    if (mode == 0) return _number('d14_two_points', '두 점의 위치가 xP=$xp, xQ=$xq일 때 두 점의 속도가 같아지는 시각은?', t, 'vP=2t${_signed(p)}, vQ=−2t${_signed(q)}이고 두 식을 같게 놓으면 시각은 $t이다.');
    if (mode == 1) return _number('d14_two_points', '두 점의 위치가 xP=$xp, xQ=$xq일 때 속도가 같아지는 순간 두 점 사이의 거리는?', (posP - posQ).abs(), '속도가 같은 시각 t=$t를 두 위치식에 대입하면 위치는 $posP, $posQ이므로 거리는 ${ (posP - posQ).abs() }이다.');
    if (mode == 2) return _mc('d14_two_points', '두 점의 위치가 xP=$xp, xQ=$xq일 때 두 점의 가속도는?', 'P는 2, Q는 −2', ['P는 −2, Q는 2', '둘 다 2', '둘 다 −2', '속도가 같아질 때만 둘 다 0'], '각 위치식을 두 번 미분하면 가속도는 각각 2와 −2이다.');
    return _mc('d14_two_points', '두 점의 속도가 같아지는 시각을 구하는 식으로 옳은 것은?', '각 위치식을 미분한 뒤 vP(t)=vQ(t)를 푼다.', ['xP(t)=xQ(t)를 풀면 항상 충분하다.', '두 가속도를 더해 0으로 놓는다.', '두 위치의 절댓값을 같게 놓는다.', '처음 위치만 비교한다.'], '위치가 같은 시각과 속도가 같은 시각은 다른 조건이다.');
  }

  static MathProblem _velocityCondition(Random random) {
    final mode = random.nextInt(4);
    final r = 2 + random.nextInt(6);
    // c=r이면 v(t)=3(t−r)²의 중근이라 방향을 바꾸지 않으므로 제외한다.
    final c = 1 + random.nextInt(r - 1);
    final a = 6 * r * c - 3 * c * c;
    final other = 2 * r - c;
    if (mode == 0) return _number('d14_velocity_zero_cond', '위치가 s(t)=t³−${3 * r}t²+at인 점이 t=$c에서 방향을 바꿀 때 a의 값은?', a, 'v(t)=3t²−${6 * r}t+a이고 v($c)=0에서 a=$a이다. 다른 근 $other와 서로 달라 부호도 바뀐다.');
    if (mode == 1) return _number('d14_velocity_zero_cond', '위치가 s(t)=t³−${3 * r}t²+at인 점이 t=$c에서 방향을 바꿀 때 a와 다른 방향 전환 시각의 합은?', a + other, 'a=$a이면 v(t)=3(t−$c)(t−$other)이고 두 단순근에서 방향이 바뀐다. 구하는 합은 ${a + other}이다.');
    if (mode == 2) return _mc('d14_velocity_zero_cond', 't>0에서 s(t)=t³−${3 * r}t²+at인 점이 운동 방향을 바꾸지 않기 위한 충분하고 필요한 a의 범위는?', 'a≥${3 * r * r}', ['a>${3 * r * r}', 'a≤${3 * r * r}', 'a<${3 * r * r}', 'a=${r * r}'], 'v(t)=3t²−${6 * r}t+a의 판별식이 0 이하이면 부호가 바뀌지 않는다. D/4=${9 * r * r}−3a≤0에서 a≥${3 * r * r}이다.');
    return _mc('d14_velocity_zero_cond', '특정 시각에 방향을 바꾼다는 조건을 매개변수 문제에 적용하는 순서는?', '그 시각에 v=0으로 상수를 정한 뒤 양쪽에서 v의 부호가 바뀌는지 확인한다.', ['그 시각에 s=0만 대입한다.', '가속도가 0인지 여부만 확인한다.', 'v=0이면 중복도와 관계없이 전환으로 확정한다.', '위치의 부호가 바뀌는지만 확인한다.'], '방향 전환에는 정지 조건과 전후 속도 부호 변화가 모두 필요하다.');
  }

  static String _fraction(int numerator, int denominator) {
    var a = numerator.abs();
    var b = denominator.abs();
    while (b != 0) {
      final r = a % b;
      a = b;
      b = r;
    }
    final g = a == 0 ? 1 : a;
    final n = numerator ~/ g;
    final d = denominator ~/ g;
    final sign = (n < 0) != (d < 0) && n != 0 ? '−' : '';
    if (d.abs() == 1) return '$sign${n.abs()}';
    return '$sign${n.abs()}/${d.abs()}';
  }

  static int _nonZero(Random random, int min, int max) { var v = 0; while (v == 0) { v = min + random.nextInt(max - min + 1); } return v; }
  static MathProblem _number(
    String id,
    String stem,
    int answer,
    String explanation,
  ) {
    final values = <int>[answer];
    for (final delta in const [1, -1, 2, -2, 3, -3, 4, -4, 5, -5]) {
      if (values.length == 5) break;
      final value = answer + delta;
      if (!values.contains(value)) values.add(value);
    }
    return _mc(
      id,
      stem,
      '$answer',
      values.skip(1).map((value) => '$value').toList(),
      explanation,
    );
  }
  static MathProblem _mc(String id, String stem, String answer, List<String> distractors, String explanation) {
    final options = <String>[answer];
    for (final value in distractors) { if (options.length == 5) break; if (!options.contains(value)) options.add(value); }
    var filler = 1;
    while (options.length < 5) { final value = '해당 없음 ${filler++}'; if (!options.contains(value)) options.add(value); }
    return MathProblem(question: '$stem\n${[for (var i = 0; i < 5; i++) '${i + 1}. ${options[i]}'].join('\n')}', answer: '1', explanation: explanation, multipleChoiceGridLayout: true, practiceTypeId: id);
  }
  static String _term(int c, String v) => c == 1 ? v : c == -1 ? '−$v' : c < 0 ? '−${-c}$v' : '$c$v';
  static String _signed(int n) => n == 0 ? '' : n > 0 ? '+$n' : '−${-n}';
  static String _signedTerm(int c, String v) => c == 0 ? '' : c > 0 ? '+${_term(c, v)}' : _term(c, v);
}
