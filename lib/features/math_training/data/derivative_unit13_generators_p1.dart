import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 13단원 「사차함수의 그래프와 계수」의 파라미터 문항 생성기.
abstract final class DerivativeUnit13GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd13q_coeff_change',
    'd13q_shape_extrema',
    'd13q_derivative_graph',
    'd13q_symmetry',
    'd13q_coefficient_sign',
  };

  static MathProblem? generate(String typeId, Random random) => switch (typeId) {
    'd13q_coeff_change' => _coefficientChange(random),
    'd13q_shape_extrema' => _shapeExtrema(random),
    'd13q_derivative_graph' => _derivativeGraph(random),
    'd13q_symmetry' => _symmetry(random),
    'd13q_coefficient_sign' => _coefficientSign(random),
    _ => null,
  };

  static MathProblem _coefficientChange(Random random) {
    final mode = random.nextInt(4);
    final r = 1 + random.nextInt(5);
    final shift = _nonZero(random, -8, 8);
    if (mode == 0) {
      final delta = 1 + random.nextInt(7);
      return _mc(
        typeId: 'd13q_coeff_change',
        stem:
            'f(x)=x⁴−${2 * r * r}x²+$shift에서 상수항만 ${shift + delta}로 바꾼 함수 g에 대한 설명으로 옳은 것은?',
        correct: 'g의 그래프는 f의 그래프를 위로 $delta만큼 평행이동한 것이다.',
        distractors: [
          '극값을 갖는 x좌표가 모두 $delta만큼 커진다.',
          '극댓값만 $delta만큼 커지고 극솟값은 그대로이다.',
          '극값의 개수가 하나 줄어든다.',
          '양 끝의 방향이 뒤집힌다.',
        ],
        explanation: '상수항은 도함수에 들어가지 않으므로 모든 함숫값만 같은 양만큼 바꾼다.',
      );
    }
    if (mode == 1) {
      final positive = random.nextBool();
      final a = positive ? 1 + random.nextInt(4) : -(1 + random.nextInt(4));
      return _mc(
        typeId: 'd13q_coeff_change',
        stem: '사차함수 f(x)=${_term(a, 'x⁴')}−${2 * r * r}x²+$shift의 양 끝 방향은?',
        correct: positive ? '양쪽 모두 위로 뻗는다.' : '양쪽 모두 아래로 뻗는다.',
        distractors: positive
            ? const [
                '양쪽 모두 아래로 뻗는다.',
                '왼쪽은 아래로, 오른쪽은 위로 뻗는다.',
                '왼쪽은 위로, 오른쪽은 아래로 뻗는다.',
                '상수항의 부호가 없으면 정할 수 없다.',
              ]
            : const [
                '양쪽 모두 위로 뻗는다.',
                '왼쪽은 아래로, 오른쪽은 위로 뻗는다.',
                '왼쪽은 위로, 오른쪽은 아래로 뻗는다.',
                '이차항의 부호가 없으면 정할 수 없다.',
              ],
        explanation: '짝수차 함수의 양 끝은 같은 방향이고, 그 방향은 최고차항 계수의 부호로 정한다.',
      );
    }
    if (mode == 2) {
      final c = -2 * r * r;
      return _mc(
        typeId: 'd13q_coeff_change',
        stem: 'f(x)=x⁴${_signed(c, 'x²')}+1에서 이차항을 없앤 g(x)=x⁴+1에 대한 설명으로 옳은 것은?',
        correct: 'f는 극값이 세 개이고 g는 극솟값만 하나 갖는다.',
        distractors: const [
          '두 함수 모두 극값을 세 개 갖는다.',
          'g는 f를 위로 평행이동한 함수이다.',
          '두 함수의 양 끝 방향이 서로 반대이다.',
          'g는 극댓값만 하나 갖는다.',
        ],
        explanation: 'f′(x)=2x(2x²+c)는 c<0일 때 세 실근을 갖지만, g′(x)=4x³은 x=0에서만 부호가 바뀐다.',
      );
    }
    final d = _nonZero(random, -12, 12);
    return _number(
      typeId: 'd13q_coeff_change',
      stem: 'f(x)=2x⁴−3x³+5x²${_signed(d, 'x')}+$shift일 때 y축과 만나는 점에서 접선의 기울기는?',
      correct: d,
      explanation: 'f′(0)은 일차항의 계수와 같으므로 $d이다.',
    );
  }

  static MathProblem _shapeExtrema(Random random) {
    final mode = random.nextInt(4);
    final r = 1 + random.nextInt(6);
    final k = _nonZero(random, -7, 7);
    if (mode == 0) {
      return _mc(
        typeId: 'd13q_shape_extrema',
        stem: 'f(x)=x⁴+cx²+$k가 극값을 세 개 갖도록 하는 c의 범위는?',
        correct: 'c<0',
        distractors: const ['c>0', 'c≥0', 'c≤0', '모든 실수 c'],
        explanation: 'f′(x)=2x(2x²+c)가 서로 다른 세 실근을 가지려면 c<0이어야 한다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd13q_shape_extrema',
        stem: 'f(x)=−x⁴+cx²+$k가 극값을 세 개 갖도록 하는 c의 범위는?',
        correct: 'c>0',
        distractors: const ['c<0', 'c≥0', 'c≤0', '모든 실수 c'],
        explanation: 'f′(x)=−2x(2x²−c)가 서로 다른 세 실근을 가지려면 c>0이어야 한다.',
      );
    }
    if (mode == 2) {
      final values = <int>[for (var n = -r; n <= r; n++) n];
      final count = values.where((n) => n < 0).length;
      return _number(
        typeId: 'd13q_shape_extrema',
        stem: '정수 k가 ${-r}≤k≤$r이고 f(x)=x⁴+kx²가 극댓값을 가질 때 가능한 k의 개수는?',
        correct: count,
        explanation: '최고차항 계수가 양수일 때 극댓값은 W 모양에서만 생기므로 k<0인 정수를 센다.',
      );
    }
    return _mc(
      typeId: 'd13q_shape_extrema',
      stem: 'f(x)=−x⁴+kx²+$r가 극댓값을 갖도록 하는 k의 범위는?',
      correct: '모든 실수 k',
      distractors: const ['k>0', 'k<0', 'k≥0', 'k≤0'],
      explanation: '최고차항 계수가 음수이면 양 끝이 아래로 향하므로 극값이 하나이든 세 개이든 극댓값이 존재한다.',
    );
  }

  static MathProblem _derivativeGraph(Random random) {
    final mode = random.nextInt(4);
    final r = 1 + random.nextInt(5);
    final h = -4 + random.nextInt(9);
    if (mode == 0) {
      final positive = random.nextBool();
      final lead = positive ? '4' : '−4';
      return _mc(
        typeId: 'd13q_derivative_graph',
        stem: 'f′(x)=${lead}x(x−$r)(x+$r)일 때 원함수 f의 개형으로 옳은 것은?',
        correct: positive
            ? 'x=±$r에서 극소, x=0에서 극대인 W 모양이다.'
            : 'x=±$r에서 극대, x=0에서 극소인 M 모양이다.',
        distractors: positive
            ? [
                'x=±$r에서 극대, x=0에서 극소인 M 모양이다.',
                'x=0에서만 극소이다.',
                '세 점에서 모두 극소이다.',
                '도함수의 영점에서는 모두 극값이 아니다.',
              ]
            : [
                'x=±$r에서 극소, x=0에서 극대인 W 모양이다.',
                'x=0에서만 극대이다.',
                '세 점에서 모두 극대이다.',
                '도함수의 영점에서는 모두 극값이 아니다.',
              ],
        explanation: '도함수의 부호 변화를 왼쪽부터 읽어 극대와 극소를 판정한다.',
      );
    }
    if (mode == 1) {
      final q = h + 1 + random.nextInt(5);
      return _mc(
        typeId: 'd13q_derivative_graph',
        stem: 'f′(x)=4${_factor(h)}²${_factor(q)}일 때 옳은 설명은?',
        correct: 'x=$h에서는 극값이 아니고, x=$q에서 극소이다.',
        distractors: [
          'x=$h와 x=$q에서 모두 극소이다.',
          'x=$h에서 극대, x=$q에서 극소이다.',
          'x=$h에서만 극소이다.',
          '도함수가 0인 점이 두 개이므로 극값도 두 개이다.',
        ],
        explanation: '중근 x=$h에서는 부호가 바뀌지 않고, 단순근 x=$q에서 음수에서 양수로 바뀐다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd13q_derivative_graph',
        stem: 'f′(x)=4${_factor(h)}³일 때 x=$h에서의 판정으로 옳은 것은?',
        correct: '도함수의 부호가 음수에서 양수로 바뀌므로 평평한 극소이다.',
        distractors: const [
          '중근이므로 극값이 아니다.',
          '도함수의 부호가 양수에서 음수로 바뀌므로 극대이다.',
          '그 점에서 미분가능하지 않다.',
          '수평 접선이 없으므로 극값이 아니다.',
        ],
        explanation: '삼중근은 홀수 중복도이므로 도함수의 부호가 바뀐다.',
      );
    }
    final c = _nonZero(random, -9, 9);
    return _mc(
      typeId: 'd13q_derivative_graph',
      stem: 'f′(x)=4x³+${2 * c}x이고 f(0)=$r일 때 원함수의 상수항은?',
      correct: '$r',
      distractors: ['$c', '${2 * c}', '${4 * r}', '0'],
      explanation: '도함수만으로는 상수항이 사라지지만 f(0)=$r이므로 원함수의 상수항은 $r이다.',
    );
  }

  static MathProblem _symmetry(Random random) {
    final mode = random.nextInt(4);
    final r = 1 + random.nextInt(5);
    final e = _nonZero(random, -8, 8);
    if (mode == 0) {
      return _mc(
        typeId: 'd13q_symmetry',
        stem: 'f(x)=x⁴+px³−${2 * r * r}x²+qx+$e가 y축에 대하여 대칭이기 위한 조건은?',
        correct: 'p=0이고 q=0',
        distractors: const ['p=0', 'q=0', 'p+q=0', 'p=q'],
        explanation: '짝함수가 되려면 홀수차 항인 삼차항과 일차항의 계수가 모두 0이어야 한다.',
      );
    }
    if (mode == 1) {
      final min = e - r * r * r * r;
      return _mc(
        typeId: 'd13q_symmetry',
        stem: 'y축 대칭인 사차함수가 x=$r에서 극솟값 $min을 갖는다. 반드시 성립하는 것은?',
        correct: 'x=${-r}에서도 같은 극솟값 $min을 갖는다.',
        distractors: [
          'x=${-r}에서는 극댓값을 갖는다.',
          'x=0에서도 같은 극솟값을 갖는다.',
          '그래프는 원점에 대하여 대칭이다.',
          '극값은 하나뿐이다.',
        ],
        explanation: 'y축 대칭이면 x=r과 x=−r에서 같은 종류와 같은 값의 극값을 갖는다.',
      );
    }
    if (mode == 2) {
      final max = e;
      final min = e - r * r * r * r;
      return _number(
        typeId: 'd13q_symmetry',
        stem: 'y축 대칭인 W 모양 사차함수의 극댓값이 $max, 극솟값이 $min일 때 두 값의 차는?',
        correct: max - min,
        explanation: '극댓값과 극솟값을 빼면 ${max - min}이고, 상수항을 바꾸어도 이 차는 변하지 않는다.',
      );
    }
    return _mc(
      typeId: 'd13q_symmetry',
      stem: '사차함수 f(x)=ax⁴+bx³+cx²+dx+e가 y축 대칭일 때 반드시 옳은 것은?',
      correct: 'b=0이고 d=0이다.',
      distractors: const [
        'a=0이고 c=0이다.',
        'c=0이고 e=0이다.',
        'b+d=0이면 충분하다.',
        '반드시 W 모양이다.',
      ],
      explanation: 'y축 대칭은 홀수차 항이 없는 조건이며, 극값의 개형은 a와 c의 부호를 더 봐야 한다.',
    );
  }

  static MathProblem _coefficientSign(Random random) {
    final mode = random.nextInt(4);
    final name = const ['f', 'g', 'h', 'p'][random.nextInt(4)];
    final up = random.nextBool();
    final symmetric = random.nextBool();
    final slopeUp = random.nextBool();
    final interceptUp = random.nextBool();
    if (mode == 0) {
      return _mc(
        typeId: 'd13q_coefficient_sign',
        stem: '사차함수 $name(x)=ax⁴+bx³+cx²+dx+e의 양 끝이 ${up ? '위' : '아래'}로 뻗는다. a의 부호는?',
        correct: up ? 'a>0' : 'a<0',
        distractors: [up ? 'a<0' : 'a>0', 'a=0', 'a≥0', '정할 수 없다.'],
        explanation: '사차함수의 양 끝 방향은 최고차항 계수 a의 부호가 정한다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd13q_coefficient_sign',
        stem: '사차함수 $name의 그래프가 ${symmetric ? 'y축에 대하여 대칭' : 'y축에 대하여 대칭이 아님'}이다. b와 d에 대한 설명은?',
        correct: symmetric ? 'b=0이고 d=0이다.' : 'b와 d가 모두 0인 것은 아니다.',
        distractors: symmetric
            ? const ['b+d=0이면 충분하다.', 'b=0이면 충분하다.', 'd=0이면 충분하다.', 'b와 d의 부호가 같다.']
            : const ['b=0이고 d=0이다.', 'b+d=0이다.', 'b와 d가 반드시 모두 양수이다.', 'b와 d가 반드시 모두 음수이다.'],
        explanation: 'y축 대칭은 홀수차 항인 bx³와 dx가 모두 없는 조건이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd13q_coefficient_sign',
        stem: '사차함수 $name의 그래프가 y축과 만나는 점에서 ${slopeUp ? '올라가고' : '내려가며'}, y절편은 ${interceptUp ? '양수' : '음수'}이다. d와 e의 부호는?',
        correct: '${slopeUp ? 'd>0' : 'd<0'}, ${interceptUp ? 'e>0' : 'e<0'}',
        distractors: [
          '${slopeUp ? 'd<0' : 'd>0'}, ${interceptUp ? 'e>0' : 'e<0'}',
          '${slopeUp ? 'd>0' : 'd<0'}, ${interceptUp ? 'e<0' : 'e>0'}',
          '${slopeUp ? 'd<0' : 'd>0'}, ${interceptUp ? 'e<0' : 'e>0'}',
          'd와 e의 부호를 정할 수 없다.',
        ],
        explanation: 'd=f′(0)은 y축에서의 접선 기울기이고 e=f(0)은 y절편이다.',
      );
    }
    final wShape = random.nextBool();
    return _mc(
      typeId: 'd13q_coefficient_sign',
      stem: 'y축 대칭이고 a>0인 사차함수 $name(x)=ax⁴+cx²+e가 ${wShape ? 'W 모양' : '극솟값 하나인 모양'}이다. c의 부호는?',
      correct: wShape ? 'c<0' : 'c≥0',
      distractors: wShape
          ? const ['c>0', 'c=0', 'c≤0', '정할 수 없다.']
          : const ['c<0', 'c>0', 'c=0', '정할 수 없다.'],
      explanation: 'a>0일 때 c<0이면 극값 세 개인 W 모양이고 c≥0이면 극소 하나이다.',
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
      final option = '위 정보만으로 정할 수 없다${fill == 1 ? '' : ' ($fill)'}.';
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
    if (coefficient == 1) return variable;
    if (coefficient == -1) return '−$variable';
    return coefficient < 0
        ? '−${-coefficient}$variable'
        : '$coefficient$variable';
  }

  static String _signed(int coefficient, String variable) {
    if (coefficient == 0) return '';
    final sign = coefficient > 0 ? '+' : '−';
    final abs = coefficient.abs();
    return '$sign${abs == 1 ? '' : abs}$variable';
  }
}
