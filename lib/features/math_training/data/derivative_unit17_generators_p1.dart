import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 17단원 「곡선 밖 점에서의 접선」의 파라미터 문항 생성기.
abstract final class DerivativeUnit17GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd15_external_lines',
    'd15_point_condition',
    'd15_wrong_slope',
    'd15_quadrant_cond',
  };

  static MathProblem? generate(String typeId, Random random) => switch (typeId) {
    'd15_external_lines' => _externalLines(random),
    'd15_point_condition' => _pointCondition(random),
    'd15_wrong_slope' => _wrongSlope(random),
    'd15_quadrant_cond' => _quadrantCondition(random),
    _ => null,
  };

  static MathProblem _externalLines(Random random) {
    final mode = random.nextInt(4);
    final c = -6 + random.nextInt(13);
    var r = -6 + random.nextInt(13);
    var s = -6 + random.nextInt(13);
    while (r == s || (r - s).abs().isOdd) {
      r = -6 + random.nextInt(13);
      s = -6 + random.nextInt(13);
    }
    final p = (r + s) ~/ 2;
    final q = c + r * s;
    final lineR = _line(2 * r, c - r * r);
    final lineS = _line(2 * s, c - s * s);
    final function = 'x²${_signed(c)}';
    final point = 'P($p,$q)';
    final rootPair = r < s ? '$r, $s' : '$s, $r';

    if (mode == 0) {
      return _mc(
        'd15_external_lines',
        '곡선 y=$function 밖의 점 $point를 지나는 모든 접선은?',
        '$lineR, $lineS',
        [
          _line(2 * p, q - 2 * p * p),
          '$lineR 한 개뿐이다.',
          '${_line(r, c - r * r)}, ${_line(s, c - s * s)}',
          '${_line(-2 * r, c - r * r)}, ${_line(-2 * s, c - s * s)}',
        ],
        '접점을 t로 두면 접선은 y=2tx−t²${_signed(c)}이다. $point를 대입한 접점 조건의 두 근은 $rootPair이므로 두 접선은 $lineR, $lineS이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd15_external_lines',
        '곡선 y=$function 밖의 점 $point를 지나는 서로 다른 접선의 개수는?',
        '2개',
        const ['0개', '1개', '3개', '무수히 많다.'],
        '접점 조건의 서로 다른 실근이 $rootPair이고 두 직선의 기울기도 서로 다르므로 접선은 2개이다.',
      );
    }
    if (mode == 2) {
      return _number(
        'd15_external_lines',
        '곡선 y=$function 밖의 점 $point를 지나는 모든 접선의 기울기의 합은?',
        2 * (r + s),
        '두 접점은 t=$r, $s이고 기울기는 각각 ${2 * r}, ${2 * s}이므로 합은 ${2 * (r + s)}이다.',
      );
    }
    return _mc(
      'd15_external_lines',
      '곡선 y=$function 밖의 점 $point를 지나는 접선을 구하는 첫 단계로 옳은 것은?',
      '접점을 (t,f(t))로 두고 q=f′(t)(p−t)+f(t)를 세운다.',
      const [
        '주어진 점의 x좌표 p를 곧바로 접점으로 둔다.',
        '기울기를 f′(p) 하나로 정한다.',
        '접점의 y좌표를 q로 고정한다.',
        '곡선과 주어진 점 사이의 거리부터 구한다.',
      ],
      '주어진 점은 접선이 지나야 하는 점이고 접점은 곡선 위의 미지점이다. 두 점을 구별해 통과 조건을 세운다.',
    );
  }

  static MathProblem _pointCondition(Random random) {
    final mode = random.nextInt(4);
    final a = -(2 + random.nextInt(7));
    final b = _nonZero(random, -6, 6);
    final c = -6 + random.nextInt(13);
    final q = b + c;
    final function = 'x³${_signedTerm(a, 'x²')}${_signedTerm(b, 'x')}${_signed(c)}';
    final tangent = _line(b, c);
    final middle = 3 - a;
    final last = 2 * a;
    final condition = 't(−2t²+${middle}t${_signed(last)})=0';

    if (mode == 0) {
      return _mc(
        'd15_point_condition',
        '곡선 y=$function 밖의 점 P(1,$q)를 지나는 접선의 접점 조건이 $condition일 때 모든 실근은?',
        't=0',
        ['t=1', 't=0, 1', '실근이 없다.', '모든 실수'],
        '이차인수의 판별식은 ${middle * middle + 8 * last}<0이므로 실근이 없고, 나머지 인수에서 t=0만 남는다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd15_point_condition',
        '곡선 y=$function 밖의 점 P(1,$q)를 지나는 접선은?',
        tangent,
        [
          _line(3 + 2 * a + b, q - (3 + 2 * a + b)),
          _line(b, q),
          _line(-b, c),
          '접선이 존재하지 않는다.',
        ],
        '접점 조건 $condition의 유일한 실근은 t=0이다. f(0)=$c, f′(0)=$b이므로 접선은 $tangent이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd15_point_condition',
        '접점 조건 $condition에서 t로 나눈 뒤 접선이 없다고 결론 내린 풀이의 교정으로 옳은 것은?',
        '나누기 전에 t=0을 따로 확인해야 하며, 이 경우 실제 접선이 나온다.',
        const [
          't는 접점의 x좌표이므로 항상 양수라고 두면 된다.',
          '이차인수에 실근이 없으므로 원래 식에도 실근이 없다.',
          't=0은 기울기가 0일 때만 확인한다.',
          '주어진 점의 x좌표가 1이므로 t=1만 확인한다.',
        ],
        '식의 인수 t는 0이 될 수 있다. 인수로 나누기 전에 t=0이 원래 조건과 실제 접선을 만족하는지 확인해야 한다.',
      );
    }
    return _mc(
      'd15_point_condition',
      '곡선 y=$function 밖의 점 P(1,$q)를 지나는 서로 다른 접선의 개수는?',
      '1개',
      const ['0개', '2개', '3개', '무수히 많다.'],
      '접점 조건의 유일한 실근은 t=0이고 여기서 접선 $tangent 하나를 얻는다.',
    );
  }

  static MathProblem _wrongSlope(Random random) {
    final mode = random.nextInt(4);
    final t = _nonZero(random, -4, 4);
    var p = -6 + random.nextInt(13);
    while (p == t || p == -2 * t) {
      p = -6 + random.nextInt(13);
    }
    final a = -5 + random.nextInt(11);
    final c = -5 + random.nextInt(11);
    final slope = 3 * t * t + a;
    final intercept = c - 2 * t * t * t;
    final q = slope * p + intercept;
    final function = 'x³${_signedTerm(a, 'x')}${_signed(c)}';
    final tangent = _line(slope, intercept);
    final wrongSlope = 3 * p * p + a;

    if (mode == 0) {
      return _mc(
        'd15_wrong_slope',
        '곡선 y=$function 밖의 점 P($p,$q)를 지나고 x=$t에서 접하는 직선은?',
        tangent,
        [
          _line(wrongSlope, q - wrongSlope * p),
          _line(slope, q),
          _line(-slope, intercept),
          '그런 직선은 존재하지 않는다.',
        ],
        '접점은 x=$t이므로 기울기는 f′($t)=$slope이다. 접점과 P를 모두 지나는 직선은 $tangent이다.',
      );
    }
    if (mode == 1) {
      return _number(
        'd15_wrong_slope',
        '곡선 y=$function의 접선이 곡선 밖의 점 P($p,$q)를 지나고 x=$t에서 접할 때 접선의 기울기는?',
        slope,
        '접선 기울기는 통과점의 x좌표가 아니라 접점 x=$t에서의 도함숫값 f′($t)=$slope이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd15_wrong_slope',
        '곡선 밖의 점 P($p,$q)를 지나는 접선의 기울기를 f′($p)=$wrongSlope로 정한 풀이가 틀린 이유는?',
        'P는 접선의 통과점일 뿐 곡선 위 접점이 아니기 때문이다.',
        const [
          '도함수는 곡선의 기울기를 나타내지 않기 때문이다.',
          '곡선 밖 점에서는 접선이 언제나 존재하지 않기 때문이다.',
          '접선의 기울기는 항상 0이기 때문이다.',
          '접점의 y좌표는 반드시 주어진 점과 같아야 하기 때문이다.',
        ],
        '접선 기울기는 실제 접점 t에서의 f′(t)이다. 곡선 밖 통과점의 x좌표를 접점으로 바꾸어 쓰면 안 된다.',
      );
    }
    return _mc(
      'd15_wrong_slope',
      '직선 $tangent이 곡선 y=$function에 x=$t에서 접하는지 확인하는 방법으로 옳은 것은?',
      '직선이 (t,f(t))와 P를 지나고 직선 기울기가 f′(t)인지 모두 확인한다.',
      const [
        '직선이 P만 지나면 접선으로 확정한다.',
        '직선과 곡선이 한 번이라도 만나면 접선으로 확정한다.',
        'f′(p)가 직선 기울기인지 확인한다.',
        '접점과 P의 y좌표가 같은지만 확인한다.',
      ],
      '접점 통과, 도함수 기울기, 주어진 점 통과의 세 조건을 따로 검산해야 한다.',
    );
  }

  static MathProblem _quadrantCondition(Random random) {
    final mode = random.nextInt(4);
    // 수 크기를 억제하려고 (h, k) 조합을 제한하고 접점 쪽(σ)과 k의 부호로 사분면을 바꾼다.
    const pairs = [
      [1, 1], [1, -1], [1, 2], [1, -2], [1, 3], [1, -3], [2, 1], [2, -1],
    ];
    final pair = pairs[random.nextInt(pairs.length)];
    final h = pair[0];
    final k = pair[1];
    final side = random.nextBool() ? 1 : -1;
    final p = 2 * h * side;
    final t = 3 * h * side;
    final y = k * t * t * t;
    final slope = 3 * k * t * t;
    final intercept = -2 * k * t * t * t;
    final function = k == 1 ? 'x³' : k == -1 ? '−x³' : '${k < 0 ? '−${-k}' : k}x³';
    final tangent = _line(slope, intercept);
    final quadrant = t > 0 ? (y > 0 ? 1 : 4) : (y > 0 ? 2 : 3);
    final xSign = t > 0 ? '양수' : '음수';
    final ySign = y > 0 ? '양수' : '음수';
    final pText = p < 0 ? '−${-p}' : '$p';
    final tText = t < 0 ? '−${-t}' : '$t';
    final yText = y < 0 ? '−${-y}' : '$y';
    final negYText = y > 0 ? '−$y' : '${-y}';
    final negTText = t > 0 ? '−$t' : '${-t}';

    if (mode == 0) {
      return _mc(
        'd15_quadrant_cond',
        '곡선 y=$function에 접하면서 P($pText,0)를 지나는 직선 중 접점이 제$quadrant사분면에 있는 직선은?',
        tangent,
        [_line(-slope, intercept), 'y=0', _line(slope, -intercept), _line(slope, 0)],
        '통과 조건의 접점 후보는 t=0, $tText이다. 원점은 사분면에 속하지 않고 ($tText,$yText)는 x좌표가 $xSign, y좌표가 $ySign라 제$quadrant사분면이므로 접선은 $tangent이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd15_quadrant_cond',
        '곡선 y=$function에 접하면서 P($pText,0)를 지나는 접선의 접점이 제$quadrant사분면에 있을 때 그 접점은?',
        '($tText,$yText)',
        ['(0,0)', '($tText,$negYText)', '($negTText,$yText)', '($pText,0)'],
        '접점 후보 t=0, $tText 중 원점은 사분면에 속하지 않는다. t=$tText에서는 x좌표가 $xSign, y좌표가 $ySign이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd15_quadrant_cond',
        '곡선 y=$function과 점 P($pText,0)에 대한 접점 후보가 t=0, $tText일 때 제$quadrant사분면 조건을 만족하는 후보의 개수는?',
        '1개',
        const ['0개', '2개', '3개', '조건만으로 알 수 없다.'],
        't=0은 원점이라 어느 사분면에도 속하지 않고, t=$tText에서의 접점 ($tText,$yText)만 제$quadrant사분면에 있다.',
      );
    }
    return _mc(
      'd15_quadrant_cond',
      '접점이 제3사분면에 있다는 조건을 적용하는 방법으로 옳은 것은?',
      '모든 실근 후보를 구한 뒤 t<0이고 f(t)<0인 후보만 남긴다.',
      const [
        '접점의 x좌표만 음수이면 충분하다.',
        '접점의 y좌표만 음수이면 충분하다.',
        '원점도 제3사분면에 포함한다.',
        '음의 기울기를 가진 후보만 남긴다.',
      ],
      '제3사분면은 접점의 x좌표와 y좌표가 모두 음수인 조건이다. 축 위의 점은 어떤 사분면에도 속하지 않는다.',
    );
  }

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

  static MathProblem _mc(
    String id,
    String stem,
    String answer,
    List<String> distractors,
    String explanation,
  ) {
    final options = <String>[answer];
    for (final value in distractors) {
      if (options.length == 5) break;
      if (!options.contains(value)) options.add(value);
    }
    var filler = 1;
    while (options.length < 5) {
      final value = '해당 없음 ${filler++}';
      if (!options.contains(value)) options.add(value);
    }
    return MathProblem(
      question:
          '$stem\n${[for (var i = 0; i < 5; i++) '${i + 1}. ${options[i]}'].join('\n')}',
      answer: '1',
      explanation: explanation,
      multipleChoiceGridLayout: true,
      practiceTypeId: id,
    );
  }

  static int _nonZero(Random random, int min, int max) {
    var value = 0;
    while (value == 0) {
      value = min + random.nextInt(max - min + 1);
    }
    return value;
  }

  static String _line(int slope, int intercept) {
    final xTerm = switch (slope) {
      0 => '0',
      1 => 'x',
      -1 => '−x',
      < 0 => '−${-slope}x',
      _ => '${slope}x',
    };
    if (slope == 0) return 'y=$intercept';
    return 'y=$xTerm${_signed(intercept)}';
  }

  static String _signed(int value) =>
      value == 0 ? '' : value > 0 ? '+$value' : '−${-value}';

  static String _signedTerm(int coefficient, String variable) {
    if (coefficient == 0) return '';
    if (coefficient == 1) return '+$variable';
    if (coefficient == -1) return '−$variable';
    return coefficient > 0
        ? '+$coefficient$variable'
        : '−${-coefficient}$variable';
  }
}
