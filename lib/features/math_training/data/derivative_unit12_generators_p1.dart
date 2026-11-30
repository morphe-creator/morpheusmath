import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 12단원 「삼차함수의 그래프와 계수」의 파라미터 문항 생성기.
abstract final class DerivativeUnit12GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd12c_coeff_change',
    'd12c_shape_discriminant',
    'd12c_derivative_graph',
    'd12c_inflection_symmetry',
    'd12c_coefficient_sign',
  };

  static MathProblem? generate(String typeId, Random random) =>
      switch (typeId) {
        'd12c_coeff_change' => _coefficientChange(random),
        'd12c_shape_discriminant' => _shapeDiscriminant(random),
        'd12c_derivative_graph' => _derivativeGraph(random),
        'd12c_inflection_symmetry' => _inflectionSymmetry(random),
        'd12c_coefficient_sign' => _coefficientSign(random),
        _ => null,
      };

  static MathProblem _coefficientChange(Random random) {
    final mode = random.nextInt(4);
    final k = _nonZero(random, -8, 8);
    final b = 3 * _nonZero(random, -4, 4);
    final c = _nonZero(random, -7, 7);
    if (mode == 0) {
      return _mc(
        typeId: 'd12c_coeff_change',
        stem: 'f(x)=x³−3x+$k에서 상수항만 ${k + 3}으로 바꾼 함수 g에 대한 설명으로 옳은 것은?',
        correct: 'g의 그래프는 f의 그래프를 위로 3만큼 평행이동한 것이다.',
        distractors: const [
          '극값을 갖는 x좌표가 3만큼 커진다.',
          '변곡점의 x좌표가 3만큼 커진다.',
          '극댓값만 3만큼 커지고 극솟값은 그대로이다.',
          '최고차항의 부호가 바뀌어 양 끝의 방향이 뒤집힌다.',
        ],
        explanation: '상수항은 모든 함숫값에 같은 수를 더하므로 그래프를 위아래로만 평행이동한다.',
      );
    }
    if (mode == 1) {
      final x = -b ~/ 3;
      return _number(
        typeId: 'd12c_coeff_change',
        stem: 'f(x)=x³+${_term(b, 'x²')}+$c의 변곡점의 x좌표는?',
        correct: x,
        explanation: 'a=1, 이차항의 계수는 $b이므로 변곡점의 x좌표는 −b/(3a)=$x이다.',
      );
    }
    if (mode == 2) {
      return _number(
        typeId: 'd12c_coeff_change',
        stem: 'f(x)=2x³−5x²+${_term(c, 'x')}+$k일 때 y축과 만나는 점에서 접선의 기울기는?',
        correct: c,
        explanation: 'f′(0)은 일차항의 계수와 같으므로 f′(0)=$c이다.',
      );
    }
    final positive = random.nextBool();
    final lead = positive ? 1 + random.nextInt(4) : -(1 + random.nextInt(4));
    return _mc(
      typeId: 'd12c_coeff_change',
      stem:
          '삼차함수 f(x)=${_term(lead, 'x³')}+${_term(b, 'x²')}+${_term(c, 'x')}+$k의 양 끝 방향은?',
      correct: positive ? '왼쪽은 아래로, 오른쪽은 위로 뻗는다.' : '왼쪽은 위로, 오른쪽은 아래로 뻗는다.',
      distractors: positive
          ? const [
              '왼쪽은 위로, 오른쪽은 아래로 뻗는다.',
              '양쪽 모두 위로 뻗는다.',
              '양쪽 모두 아래로 뻗는다.',
              '상수항의 부호가 없으면 정할 수 없다.',
            ]
          : const [
              '왼쪽은 아래로, 오른쪽은 위로 뻗는다.',
              '양쪽 모두 위로 뻗는다.',
              '양쪽 모두 아래로 뻗는다.',
              '일차항의 부호가 없으면 정할 수 없다.',
            ],
      explanation: '삼차함수의 양 끝 방향은 최고차항 계수의 부호로 정한다.',
    );
  }

  static MathProblem _shapeDiscriminant(Random random) {
    final mode = random.nextInt(4);
    final r = 1 + random.nextInt(7);
    final shift = _nonZero(random, -5, 5);
    if (mode == 0) {
      return _mc(
        typeId: 'd12c_shape_discriminant',
        stem: 'f(x)=x³+ax²+${3 * r * r}x+$shift가 극값을 갖도록 하는 a의 범위는?',
        correct: 'a<${-3 * r} 또는 a>${3 * r}',
        distractors: [
          '${-3 * r}≤a≤${3 * r}',
          '${-3 * r}<a<${3 * r}',
          'a≤${-3 * r} 또는 a≥${3 * r}',
          '모든 실수 a',
        ],
        explanation: '도함수의 판별식이 0보다 커야 하므로 4a²−36·$r²>0이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd12c_shape_discriminant',
        stem: '삼차함수의 도함수 f′(x)=3x²−${6 * r}x+k가 중근을 갖도록 하는 k는?',
        correct: '${3 * r * r}',
        distractors: ['${r * r}', '${6 * r}', '${9 * r * r}', '0'],
        explanation: '판별식 (${6 * r})²−12k=0에서 k=${3 * r * r}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd12c_shape_discriminant',
        stem: '삼차함수 f의 도함수의 판별식이 0일 때 그래프에 대한 설명으로 옳은 것은?',
        correct: '변곡점에서 수평 접선을 가지지만 극값은 없다.',
        distractors: const [
          '극댓값과 극솟값을 하나씩 갖는다.',
          '도함수가 0인 점이 없으므로 수평 접선도 없다.',
          '양 끝이 같은 방향으로 뻗는다.',
          '변곡점에서 미분가능하지 않다.',
        ],
        explanation: '도함수의 중근에서는 양옆 부호가 바뀌지 않아 극값이 생기지 않는다.',
      );
    }
    final values = <int>[for (var k = -r; k <= 3 * r; k++) k];
    final count = values.where((k) => k < 3).length;
    return _number(
      typeId: 'd12c_shape_discriminant',
      stem: '정수 k가 ${-r}≤k≤${3 * r}이고 f(x)=x³−3x²+kx가 극값을 가질 때 가능한 k의 개수는?',
      correct: count,
      explanation: 'f′의 판별식은 36−12k이고, 극값을 가지려면 k<3이다. 주어진 정수 범위와 함께 센다.',
    );
  }

  static MathProblem _derivativeGraph(Random random) {
    final mode = random.nextInt(4);
    final p = -4 + random.nextInt(6);
    final q = p + 2 + random.nextInt(4);
    final positive = random.nextBool();
    final sign = positive ? '' : '−';
    if (mode == 0) {
      return _mc(
        typeId: 'd12c_derivative_graph',
        stem:
            'f′(x)=${sign}3${_factor(p)}${_factor(q)}일 때 극대가 되는 x값과 극소가 되는 x값을 순서대로 나타낸 것은?',
        correct: positive ? '($p,$q)' : '($q,$p)',
        distractors: [
          positive ? '($q,$p)' : '($p,$q)',
          '($p,$p)',
          '($q,$q)',
          '극값이 없다.',
        ],
        explanation: '도함수 부호가 +→−이면 극대, −→+이면 극소이다.',
      );
    }
    if (mode == 1) {
      final a = -5 + random.nextInt(11);
      return _mc(
        typeId: 'd12c_derivative_graph',
        stem: 'f′(x)=3${_factor(a)}²일 때 x=$a에서의 판정으로 옳은 것은?',
        correct: '수평 접선은 있지만 극값은 아니며 f는 실수 전체에서 증가한다.',
        distractors: const [
          '도함수가 0이므로 반드시 극대이다.',
          '도함수가 0이므로 반드시 극소이다.',
          'x=a의 왼쪽에서 감소하고 오른쪽에서 증가한다.',
          '그 점에서 미분가능하지 않다.',
        ],
        explanation: '도함수는 한 점에서만 0이고 양옆에서 양수이므로 증가가 이어진다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd12c_derivative_graph',
        stem: '삼차함수 f의 도함수 그래프가 위로 열린 포물선이고 x=$p, $q에서 x축을 가로지른다. 옳은 설명은?',
        correct: 'x=$p에서 극대이고 x=$q에서 극소이다.',
        distractors: [
          'x=$p에서 극소이고 x=$q에서 극대이다.',
          '두 점에서 모두 극대이다.',
          '두 점에서 모두 극소이다.',
          '도함수 그래프만으로 극값의 위치를 정할 수 없다.',
        ],
        explanation: '위로 열린 포물선의 부호는 +,−,+ 순서이므로 원함수는 증가·감소·증가한다.',
      );
    }
    final h = -4 + random.nextInt(9);
    return _mc(
      typeId: 'd12c_derivative_graph',
      stem: 'f′(x)=−3${_factor(h)}²일 때 원함수 f의 개형으로 옳은 것은?',
      correct: 'x=$h에서 수평 접선을 가지며 실수 전체에서 감소한다.',
      distractors: [
        'x=$h에서 극댓값을 갖는다.',
        'x=$h에서 극솟값을 갖는다.',
        '실수 전체에서 증가한다.',
        'x=$h에서 미분가능하지 않다.',
      ],
      explanation: '도함수는 모든 실수에서 0 이하이고 한 점에서만 0이므로 감소가 이어진다.',
    );
  }

  static MathProblem _inflectionSymmetry(Random random) {
    final mode = random.nextInt(4);
    final h = -3 + random.nextInt(7);
    final k = -6 + random.nextInt(13);
    final dx = 1 + random.nextInt(5);
    final dy = 1 + random.nextInt(8);
    if (mode == 0) {
      return _mc(
        typeId: 'd12c_inflection_symmetry',
        stem: '삼차함수의 변곡점이 ($h,$k)이고 한 극점이 (${h - dx},${k + dy})일 때 다른 극점은?',
        correct: '(${h + dx},${k - dy})',
        distractors: [
          '(${h + dx},${k + dy})',
          '(${h - dx},${k - dy})',
          '($h,${k - dy})',
          '(${h + 2 * dx},${k - 2 * dy})',
        ],
        explanation: '삼차함수의 두 극점은 변곡점에 대하여 점대칭이다.',
      );
    }
    if (mode == 1) {
      final max = k + dy;
      final min = k - dy;
      return _number(
        typeId: 'd12c_inflection_symmetry',
        stem: '삼차함수의 극댓값이 $max, 극솟값이 $min일 때 변곡점의 y좌표는?',
        correct: k,
        explanation: '변곡점의 y좌표는 두 극값의 평균 ($max+$min)/2=$k이다.',
      );
    }
    if (mode == 2) {
      final a = _nonZero(random, -3, 3);
      final b = -3 * a * h;
      return _number(
        typeId: 'd12c_inflection_symmetry',
        stem: 'f(x)=${_term(a, 'x³')}+${_term(b, 'x²')}+2x−1의 변곡점의 x좌표는?',
        correct: h,
        explanation: '−b/(3a)=−($b)/(3·$a)=$h이다.',
      );
    }
    return _mc(
      typeId: 'd12c_inflection_symmetry',
      stem: '극값을 두 개 갖는 삼차함수에서 반드시 성립하는 관계는?',
      correct: '두 극점의 중점이 변곡점이다.',
      distractors: const [
        '변곡점은 항상 원점이다.',
        '두 극댓값의 합이 변곡점의 x좌표이다.',
        '극대점과 극소점의 x좌표는 항상 서로 반대이다.',
        '변곡점에서는 반드시 극값을 갖는다.',
      ],
      explanation: '삼차함수의 그래프는 변곡점에 대하여 점대칭이다.',
    );
  }

  static MathProblem _coefficientSign(Random random) {
    final mode = random.nextInt(4);
    final name = const ['f', 'g', 'h', 'p'][random.nextInt(4)];
    final aPositive = random.nextBool();
    final inflectionRight = random.nextBool();
    final slopePositive = random.nextBool();
    final interceptPositive = random.nextBool();
    final a = aPositive ? 'a>0' : 'a<0';
    final bPositive = aPositive ? !inflectionRight : inflectionRight;
    final b = bPositive ? 'b>0' : 'b<0';
    final c = slopePositive ? 'c>0' : 'c<0';
    final d = interceptPositive ? 'd>0' : 'd<0';
    if (mode == 0) {
      return _mc(
        typeId: 'd12c_coefficient_sign',
        stem:
            '삼차함수 $name(x)=ax³+bx²+cx+d의 그래프가 ${aPositive ? '왼쪽 아래·오른쪽 위' : '왼쪽 위·오른쪽 아래'}이고, 변곡점은 원점의 ${inflectionRight ? '오른쪽' : '왼쪽'}에 있다. a와 b의 부호는?',
        correct: '$a, $b',
        distractors: [
          '$a, ${bPositive ? 'b<0' : 'b>0'}',
          '${aPositive ? 'a<0' : 'a>0'}, $b',
          '${aPositive ? 'a<0' : 'a>0'}, ${bPositive ? 'b<0' : 'b>0'}',
          'a와 b의 부호를 모두 정할 수 없다.',
        ],
        explanation: '양 끝으로 a의 부호를 정하고, −b/(3a)의 부호로 b의 부호를 정한다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd12c_coefficient_sign',
        stem:
            '삼차함수 $name의 그래프가 y축과 만나는 점에서 ${slopePositive ? '올라가고' : '내려가며'}, y절편은 ${interceptPositive ? '양수' : '음수'}이다. c와 d의 부호는?',
        correct: '$c, $d',
        distractors: [
          '${slopePositive ? 'c<0' : 'c>0'}, $d',
          '$c, ${interceptPositive ? 'd<0' : 'd>0'}',
          '${slopePositive ? 'c<0' : 'c>0'}, ${interceptPositive ? 'd<0' : 'd>0'}',
          'c와 d의 부호를 모두 정할 수 없다.',
        ],
        explanation: 'c=f′(0)은 y축에서의 접선 기울기이고 d=f(0)은 y절편이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd12c_coefficient_sign',
        stem: '삼차함수 $name(x)=ax³+bx²+cx+d에서 계수와 그래프 정보의 연결로 옳은 것은?',
        correct: 'd는 y절편, c는 y축과 만나는 점에서의 접선 기울기이다.',
        distractors: const [
          'c는 y절편, d는 양 끝의 방향을 정한다.',
          'b의 부호만 알면 양 끝의 방향을 정할 수 있다.',
          'a는 변곡점의 y좌표만 정하고 양 끝과는 무관하다.',
          'd만 바꾸면 변곡점의 x좌표가 달라진다.',
        ],
        explanation: 'f(0)=d이고 f′(0)=c이다. 양 끝은 a, 변곡점의 x좌표는 a와 b로 정한다.',
      );
    }
    final positives = [
      aPositive,
      bPositive,
      slopePositive,
      interceptPositive,
    ].where((v) => v).length;
    return _number(
      typeId: 'd12c_coefficient_sign',
      stem: '삼차함수 $name의 그래프에서 $a, $b, $c, $d로 판정되었다. 양수인 계수의 개수는?',
      correct: positives,
      explanation: '네 부호를 하나씩 세면 양수인 계수는 $positives개이다.',
    );
  }

  static MathProblem _number({
    required String typeId,
    required String stem,
    required int correct,
    required String explanation,
  }) {
    final values = <int>[correct];
    for (final delta in const [1, -1, 2, -2, 3, -3, 4, -4]) {
      if (values.length == 5) break;
      if (!values.contains(correct + delta)) values.add(correct + delta);
    }
    return _mc(
      typeId: typeId,
      stem: stem,
      correct: '$correct',
      distractors: values.skip(1).map((v) => '$v').toList(),
      explanation: explanation,
    );
  }

  static MathProblem _mc({
    required String typeId,
    required String stem,
    required String correct,
    required List<String> distractors,
    required String explanation,
  }) {
    final options = <String>[correct];
    for (final option in distractors) {
      if (options.length == 5) break;
      if (!options.contains(option)) options.add(option);
    }
    var fill = 1;
    while (options.length < 5) {
      final option = '위 설명만으로는 정할 수 없다${fill == 1 ? '' : ' ($fill)'}.';
      if (!options.contains(option)) options.add(option);
      fill++;
    }
    return MathProblem(
      question:
          '$stem\n${[for (var i = 0; i < 5; i++) '${i + 1}. ${options[i]}'].join('\n')}',
      answer: '1',
      explanation: explanation,
      multipleChoiceGridLayout: true,
      practiceTypeId: typeId,
    );
  }

  static int _nonZero(Random random, int min, int max) {
    var value = 0;
    while (value == 0) {
      value = min + random.nextInt(max - min + 1);
    }
    return value;
  }

  static String _factor(int root) => root == 0
      ? 'x'
      : root > 0
      ? '(x−$root)'
      : '(x+${-root})';

  static String _term(int coefficient, String variable) {
    if (coefficient == 0) return '0';
    if (coefficient == 1) return variable;
    if (coefficient == -1) return '−$variable';
    return coefficient < 0
        ? '−${-coefficient}$variable'
        : '$coefficient$variable';
  }
}
