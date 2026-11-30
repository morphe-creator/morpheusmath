import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 19단원 「삼차함수 조건과 그래프 종합 [심화]」 문항 생성기.
abstract final class DerivativeUnit19GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd17_system_restore',
    'd17_factor_restore',
    'd17_square_cond',
    'd17_abs_root_count',
    'd17_interval_extremum',
    'd17_min_slope_tangent',
  };

  static MathProblem? generate(String typeId, Random random) => switch (typeId) {
    'd17_system_restore' => _systemRestore(random),
    'd17_factor_restore' => _factorRestore(random),
    'd17_square_cond' => _squareCondition(random),
    'd17_abs_root_count' => _absoluteRootCount(random),
    'd17_interval_extremum' => _intervalExtremum(random),
    'd17_min_slope_tangent' => _minimumSlopeTangent(random),
    _ => null,
  };

  static MathProblem _systemRestore(Random random) {
    final mode = random.nextInt(4);
    final p = -4 + random.nextInt(6);
    final q = p + 2 * (1 + random.nextInt(3));
    final a = _nonZero(random, -3, 3);
    final b = -3 * a * (p + q) ~/ 2;
    final c = 3 * a * p * q;
    final d = -8 + random.nextInt(17);
    final fp = _value(a, b, c, d, p);
    final fq = _value(a, b, c, d, q);
    final function = _poly3(a, b, c, d);

    if (mode == 0) {
      return _mc(
        'd17_system_restore',
        '삼차함수 f(x)=Ax³+Bx²+Cx+D가 f′($p)=f′($q)=0, f($p)=$fp, f($q)=$fq를 만족할 때 f(x)는?',
        function,
        [
          _poly3(-a, -b, -c, d),
          _poly3(a, -b, c, d),
          _poly3(a, b, -c, d),
          _poly3(a, b, c, d + 1),
        ],
        'f′(x)=${3 * a}(x${_signed(-p)})(x${_signed(-q)})로 놓고 계수를 비교한 뒤 두 함숫값 조건을 적용하면 f(x)=$function이다. 모든 원조건에 다시 대입해 확인한다.',
      );
    }
    if (mode == 1) {
      final r = q + 1 + random.nextInt(3);
      final value = _value(a, b, c, d, r);
      return _number(
        'd17_system_restore',
        '삼차함수 f가 f′($p)=f′($q)=0, f($p)=$fp, f($q)=$fq를 만족할 때 f($r)의 값은?',
        value,
        '조건을 계수로 옮기면 f(x)=$function이다. 따라서 f($r)=$value이다.',
      );
    }
    if (mode == 2) {
      final first = a > 0 ? '극대' : '극소';
      final second = a > 0 ? '극소' : '극대';
      return _mc(
        'd17_system_restore',
        '삼차함수 f가 f′($p)=f′($q)=0이고 최고차항 계수가 $a일 때 두 위치의 극값 종류는?',
        'x=$p에서 $first, x=$q에서 $second',
        [
          'x=$p에서 $second, x=$q에서 $first',
          '두 위치 모두 극대',
          '두 위치 모두 극소',
          '두 위치 모두 극값이 아니다.',
        ],
        'f′(x)=${3 * a}(x${_signed(-p)})(x${_signed(-q)})의 부호 변화를 확인하면 x=$p에서 $first, x=$q에서 $second이다.',
      );
    }
    return _mc(
      'd17_system_restore',
      'f′($p)=f′($q)=0과 f($p)=$fp만으로 삼차함수가 하나로 정해지지 않는 이유는?',
      '도함수의 두 근과 한 함숫값만으로는 최고차항 계수가 남을 수 있기 때문이다.',
      const [
        '삼차함수는 도함수를 가질 수 없기 때문이다.',
        '도함수의 두 근은 항상 같은 조건이기 때문이다.',
        '함숫값 조건은 도함수에 대입해야 하기 때문이다.',
        '삼차함수의 최고차항 계수는 언제나 1이기 때문이다.',
      ],
      '도함수는 f′(x)=3A(x−p)(x−q) 꼴이고 A가 남는다. 한 함숫값은 수직 위치를 정할 뿐 A까지 정하지 못할 수 있다.',
    );
  }

  static MathProblem _factorRestore(Random random) {
    final mode = random.nextInt(4);
    final r = _nonZero(random, -3, 3);
    var s = -4 + random.nextInt(9);
    while (s == r) {
      s = -4 + random.nextInt(9);
    }
    final f0 = -r * r * s;
    final v = r + 2 + random.nextInt(3);
    final value = (v - r) * (v - r) * (v - s);
    final factored = '(x${_signed(-r)})²(x${_signed(-s)})';

    if (mode == 0) {
      return _number(
        'd17_factor_restore',
        '최고차항 계수가 1인 삼차함수 f가 f($r)=f′($r)=0, f(0)=$f0을 만족할 때 f($v)의 값은?',
        value,
        'f($r)=f′($r)=0이므로 x=$r은 중근이다. f(x)=(x${_signed(-r)})²(x−β)로 놓고 f(0)=$f0을 적용하면 β=$s, 따라서 f($v)=$value이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd17_factor_restore',
        '최고차항 계수가 1인 삼차함수 f가 f($r)=f′($r)=0, f(0)=$f0을 만족할 때 f(x)는?',
        factored,
        [
          '(x${_signed(-r)})(x${_signed(-s)})²',
          '(x${_signed(r)})²(x${_signed(-s)})',
          '(x${_signed(-r)})³',
          '(x${_signed(-r)})(x${_signed(-s)})',
        ],
        '함숫값과 도함숫값이 모두 0인 x=$r은 중근이다. 최고차항 계수가 1이고 f(0)=$f0이므로 f(x)=$factored이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd17_factor_restore',
        'f($r)=0이고 f′($r)=0이라는 조건에서 바로 알 수 있는 것은?',
        'f(x)는 (x${_signed(-r)})²을 인수로 갖는다.',
        [
          'f(x)는 (x${_signed(-r)})만 정확히 한 번 인수로 갖는다.',
          'f(x)는 (x${_signed(r)})²을 인수로 갖는다.',
          'x=$r에서 반드시 극대이다.',
          'f(x)의 최고차항 계수는 0이다.',
        ],
        'f($r)=0은 x=$r이 근이라는 뜻이고 f′($r)=0까지 만족하므로 적어도 중근이다. 따라서 (x${_signed(-r)})²이 인수이다.',
      );
    }
    return _mc(
      'd17_factor_restore',
      '조건 f($r)=f′($r)=0을 보고 f(x)=(x${_signed(-r)})(x−β)²로 놓은 풀이의 오류는?',
      '중근으로 확인된 것은 x=$r이므로 (x${_signed(-r)})²을 써야 한다.',
      const [
        '도함수 조건은 인수와 관계가 없다.',
        '삼차함수는 인수분해할 수 없다.',
        '중근은 항상 β에서 생긴다.',
        '최고차항 계수는 반드시 0이어야 한다.',
      ],
      '함숫값과 도함숫값이 함께 0인 바로 그 위치가 중근이다. 따라서 제곱해야 할 인수는 x−r이다.',
    );
  }

  static MathProblem _squareCondition(Random random) {
    final mode = random.nextInt(4);
    // x=±1에서 극값 ±k(2≤k≤10)이므로 f(r)²=k²≤100이다.
    final r = random.nextBool() ? 1 : -1;
    final k = 2 + random.nextInt(9);
    final magnitude = k * r * r;
    final bPlus = -2 * r - k;
    final cPlus = -3 * r * r - 2 * bPlus * r;
    final bMinus = -2 * r + k;
    final cMinus = -3 * r * r - 2 * bMinus * r;
    final plus = _poly3(1, bPlus, cPlus, 0);
    final minus = _poly3(1, bMinus, cMinus, 0);

    if (mode == 0) {
      return _mc(
        'd17_square_cond',
        '최고차항 계수가 1인 삼차함수 f가 f(0)=0, f′($r)=0, f($r)²=${magnitude * magnitude}을 만족할 때 가능한 함수의 개수는?',
        '2개',
        const ['0개', '1개', '3개', '4개'],
        'f($r)²=${magnitude * magnitude}에서 f($r)=±$magnitude 두 경우를 모두 써야 한다. 각각 $plus, $minus가 되어 가능한 함수는 2개이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd17_square_cond',
        'f(0)=0, f′($r)=0, f($r)²=${magnitude * magnitude}을 만족하는 최고차항 계수 1의 삼차함수를 모두 고른 것은?',
        '$plus, $minus',
        [plus, minus, '$plus, ${_poly3(1, bMinus, -cMinus, 0)}', '그런 함수는 없다.'],
        'f($r)=+$magnitude와 f($r)=−$magnitude를 각각 대입하면 두 함수 $plus, $minus를 얻는다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd17_square_cond',
        '최고차항 계수가 1인 삼차함수 f가 f(0)=0, f′($r)=0, f($r)²=${magnitude * magnitude}을 만족한다. f($r)=$magnitude인 함수와 f($r)=−$magnitude인 함수의 x=$r에서의 극값 종류는?',
        '앞의 함수는 극대, 뒤의 함수는 극소',
        const ['앞의 함수는 극소, 뒤의 함수는 극대', '두 함수 모두 극대', '두 함수 모두 극소', '두 함수 모두 극값이 아니다.'],
        '두 함수의 f′($r)=0을 확인한 뒤 도함수 부호를 보면 f($r)=$magnitude인 함수는 극대, f($r)=−$magnitude인 함수는 극소이다.',
      );
    }
    return _mc(
      'd17_square_cond',
      'f($r)²=${magnitude * magnitude}에서 f($r)=$magnitude만 사용한 풀이를 바르게 고친 것은?',
      'f($r)=$magnitude와 f($r)=−$magnitude를 모두 나누어 확인한다.',
      ['제곱을 없애지 않고 한 경우만 계산한다.', 'f($r)=0으로 바꾼다.', 'f′($r)의 부호만 확인한다.', '최고차항 계수를 0으로 둔다.'],
      '제곱 조건은 양수와 음수 두 경우를 모두 만든다. 각 경우에서 계수를 구하고 극값 종류까지 다시 확인해야 한다.',
    );
  }

  static MathProblem _absoluteRootCount(Random random) {
    final mode = random.nextInt(4);
    final a = 1 + random.nextInt(4);
    final r = 1 + random.nextInt(4);
    final height = 2 * a * r * r * r;
    final function = _poly3(a, 0, -3 * a * r * r, 0);

    if (mode == 0) {
      final k = 1 + random.nextInt(height - 1);
      return _mc(
        'd17_abs_root_count',
        '삼차함수 f(x)=$function에 대하여 |f(x)|=$k의 서로 다른 실근의 개수는?',
        '6개',
        const ['2개', '3개', '4개', '5개'],
        'f의 극댓값은 $height, 극솟값은 −$height이다. 0<$k<$height이므로 f=$k와 f=−$k가 각각 서로 다른 세 근을 가져 합계 6개이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd17_abs_root_count',
        '삼차함수 f(x)=$function에서 극댓값의 절댓값과 같은 수 $height에 대하여 방정식 |f(x)|=$height의 서로 다른 실근의 개수는?',
        '4개',
        const ['2개', '3개', '5개', '6개'],
        '수평선 y=$height와 y=−$height은 각각 한 극점에서 접하고 다른 한 점에서 만나므로 두 근씩, 합계 4개이다.',
      );
    }
    if (mode == 2) {
      final k = height + 1 + random.nextInt(6);
      return _mc(
        'd17_abs_root_count',
        '삼차함수 f(x)=$function의 모든 극값의 절댓값보다 큰 수 $k에 대하여 방정식 |f(x)|=$k가 갖는 서로 다른 실근의 개수는?',
        '2개',
        const ['3개', '4개', '5개', '6개'],
        '$k>$height이므로 y=$k와 y=−$k는 각각 삼차함수와 한 번씩만 만난다. 두 수준은 달라 해도 겹치지 않아 합계 2개이다.',
      );
    }
    return _mc(
      'd17_abs_root_count',
      '삼차함수 f(x)=$function의 그래프가 x축과 만나는 점의 개수는?',
      '3개',
      const ['1개', '2개', '4개', '6개'],
      '|f(x)|=0은 f(x)=0과 같은 하나의 식이다. f(x)=${a}x(x²−${3 * r * r})이므로 서로 다른 실근은 3개이다.',
    );
  }

  static MathProblem _intervalExtremum(Random random) {
    final mode = random.nextInt(4);
    final p = -4 + random.nextInt(5);
    final q = p + 2 * (1 + random.nextInt(3));
    final a = _nonZero(random, -3, 3);
    final b = -3 * a * (p + q) ~/ 2;
    final c = 3 * a * p * q;
    final d = -7 + random.nextInt(15);
    final left = p - 1;
    final right = q + 1;
    final candidates = <int>[left, p, q, right];
    final values = <int, int>{for (final x in candidates) x: _value(a, b, c, d, x)};
    final maxValue = values.values.reduce(max);
    final minValue = values.values.reduce(min);
    final maxXs = values.entries.where((e) => e.value == maxValue).map((e) => e.key).toList()..sort();
    final minXs = values.entries.where((e) => e.value == minValue).map((e) => e.key).toList()..sort();
    final function = _poly3(a, b, c, d);

    if (mode == 0) {
      return _number(
        'd17_interval_extremum',
        '삼차함수 f(x)=$function의 닫힌 구간 [$left,$right]에서 최댓값은?',
        maxValue,
        '끝점 $left, $right과 내부 정지점 $p, $q의 함숫값을 모두 비교하면 최댓값은 $maxValue이다.',
      );
    }
    if (mode == 1) {
      return _number(
        'd17_interval_extremum',
        '삼차함수 f(x)=$function의 닫힌 구간 [$left,$right]에서 최솟값은?',
        minValue,
        '끝점과 내부 정지점을 모두 후보에 넣어 비교하면 최솟값은 $minValue이다.',
      );
    }
    if (mode == 2) {
      final answer = '최대: x=${maxXs.join(', ')}, 최소: x=${minXs.join(', ')}';
      return _mc(
        'd17_interval_extremum',
        '삼차함수 f(x)=$function가 닫힌 구간 [$left,$right]에서 최댓값과 최솟값을 갖는 모든 x를 바르게 나타낸 것은?',
        answer,
        [
          '최대: x=$p, 최소: x=$q',
          '최대: x=$right, 최소: x=$left',
          '최대: x=$left, 최소: x=$right',
          '최대: x=$q, 최소: x=$p',
        ],
        '후보 x=$left, $p, $q, $right의 함숫값을 비교하면 $answer이다. 같은 값이 여러 위치에서 나오면 모두 써야 한다.',
      );
    }
    return _mc(
      'd17_interval_extremum',
      '닫힌 구간 [$left,$right]에서 f(x)=$function의 최대·최소를 구할 때 반드시 비교해야 하는 후보는?',
      '구간의 두 끝점과 구간 안의 모든 정지점',
      const ['구간 안의 정지점만', '구간의 두 끝점만', 'y절편과 x절편만', '도함수의 최고차항만'],
      '닫힌 구간에서는 내부 정지점뿐 아니라 양 끝점에서도 최대·최소가 달성될 수 있다.',
    );
  }

  static MathProblem _minimumSlopeTangent(Random random) {
    final mode = random.nextInt(4);
    final h = -3 + random.nextInt(7);
    final m = 1 + random.nextInt(5);
    final s = 1 + random.nextInt(4);
    final intercept = 2 * m * s;
    final b = -3 * h;
    final c = m + 3 * h * h;
    final d = intercept - h * h * h;
    final function = _poly3(1, b, c, d);
    final line = _line(m, intercept);
    final area = 2 * m * s * s;

    if (mode == 0) {
      return _mc(
        'd17_min_slope_tangent',
        '곡선 y=$function의 접선 중 기울기가 가장 작은 직선은?',
        line,
        [
          _line(m, -intercept),
          _line(m + 1, intercept),
          _line(m, intercept + 1),
          _line(-m, intercept),
        ],
        'f′(t)=3(t${_signed(-h)})²+$m이므로 t=$h에서 최소 기울기 $m을 갖는다. 접선은 $line이다.',
      );
    }
    if (mode == 1) {
      return _number(
        'd17_min_slope_tangent',
        '곡선 y=$function의 접선 기울기의 최솟값은?',
        m,
        'f′(t)=3(t${_signed(-h)})²+$m이고 제곱항은 0 이상이므로 최솟값은 $m이다.',
      );
    }
    if (mode == 2) {
      return _number(
        'd17_min_slope_tangent',
        '곡선 y=$function에서 기울기가 가장 작은 접선과 두 좌표축으로 둘러싸인 삼각형의 넓이는?',
        area,
        '최소 기울기 접선은 $line이다. 축 교점은 (−${2 * s},0), (0,$intercept)이므로 넓이는 1/2×${2 * s}×$intercept=$area이다.',
      );
    }
    return _mc(
      'd17_min_slope_tangent',
      '삼차함수의 접선 중 기울기가 가장 작은 직선을 찾는 절차로 옳은 것은?',
      '도함수의 최솟값을 만드는 접점 t를 찾고 그 점에서 접선식을 세운다.',
      const ['원함수의 최솟값을 접선 기울기로 쓴다.', 'y절편이 가장 작은 직선을 고른다.', '도함수가 0인 점만 확인한다.', '함수의 x절편을 접점으로 정한다.'],
      '접선의 기울기는 f′(t)이다. 먼저 이 이차식의 최솟값과 그때의 t를 구한 뒤 접선식을 만들어야 한다.',
    );
  }

  static MathProblem _number(String id, String stem, int answer, String explanation) {
    final distractors = <String>[];
    for (final delta in const [1, -1, 2, -2, 3, -3, 4, -4]) {
      if (distractors.length == 4) break;
      final value = '${answer + delta}';
      if (value != '$answer' && !distractors.contains(value)) distractors.add(value);
    }
    return _mc(id, stem, '$answer', distractors, explanation);
  }

  static MathProblem _mc(String id, String stem, String answer, List<String> distractors, String explanation) {
    final options = <String>[answer];
    for (final value in distractors) {
      if (options.length == 5) break;
      if (!options.contains(value)) options.add(value);
    }
    var filler = 1;
    while (options.length < 5) {
      options.add('해당 없음 ${filler++}');
    }
    return MathProblem(
      question: '$stem\n${[for (var i = 0; i < 5; i++) '${i + 1}. ${options[i]}'].join('\n')}',
      answer: '1',
      explanation: explanation,
      multipleChoiceGridLayout: true,
      practiceTypeId: id,
    );
  }

  static int _value(int a, int b, int c, int d, int x) => a * x * x * x + b * x * x + c * x + d;

  static int _nonZero(Random random, int min, int max) {
    var value = 0;
    while (value == 0) {
      value = min + random.nextInt(max - min + 1);
    }
    return value;
  }

  static String _poly3(int a, int b, int c, int d) {
    final parts = <String>[];
    void add(int coefficient, String variable) {
      if (coefficient == 0) return;
      final abs = coefficient.abs();
      final body = '${abs == 1 && variable.isNotEmpty ? '' : abs}$variable';
      if (parts.isEmpty) {
        parts.add(coefficient < 0 ? '−$body' : body);
      } else {
        parts.add(coefficient < 0 ? '−$body' : '+$body');
      }
    }
    add(a, 'x³');
    add(b, 'x²');
    add(c, 'x');
    add(d, '');
    return parts.join();
  }

  static String _line(int slope, int intercept) {
    final x = slope == 1 ? 'x' : slope == -1 ? '−x' : slope < 0 ? '−${-slope}x' : '${slope}x';
    return 'y=$x${_signed(intercept)}';
  }

  static String _signed(int value) => value == 0 ? '' : value > 0 ? '+$value' : '−${-value}';
}
