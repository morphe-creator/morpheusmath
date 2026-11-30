import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 15단원 「최대·최소와 방정식·부등식 활용」의 파라미터 문항 생성기.
abstract final class DerivativeUnit15GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd13_closed_interval',
    'd13_all_x_ineq',
    'd13_solution_exists',
    'd13_application',
    'd13_letter_interval',
    'd13_half_range_ineq',
  };

  static MathProblem? generate(String typeId, Random random) => switch (typeId) {
    'd13_closed_interval' => _closedInterval(random),
    'd13_all_x_ineq' => _allXInequality(random),
    'd13_solution_exists' => _solutionExists(random),
    'd13_application' => _application(random),
    'd13_letter_interval' => _letterInterval(random),
    'd13_half_range_ineq' => _halfRangeInequality(random),
    _ => null,
  };

  static MathProblem _closedInterval(Random random) {
    final mode = random.nextInt(4);
    final h = -4 + random.nextInt(9);
    final v = -6 + random.nextInt(13);
    final left = 1 + random.nextInt(4);
    final right = 1 + random.nextInt(4);
    final a = h - left;
    final b = h + right;
    final maxValue = v + max(left * left, right * right).toInt();
    final expression = '${_square(h)}${_signed(v)}';
    if (mode == 0) {
      return _number(
        typeId: 'd13_closed_interval',
        stem: 'f(x)=$expression의 닫힌 구간 [$a,$b]에서의 최솟값은?',
        correct: v,
        explanation: '꼭짓점 x=$h가 구간 안에 있고 f($h)=$v이므로 최솟값은 $v이다. 끝점과 내부 후보의 함수값을 함께 비교해야 한다.',
      );
    }
    if (mode == 1) {
      return _number(
        typeId: 'd13_closed_interval',
        stem: 'f(x)=$expression의 닫힌 구간 [$a,$b]에서의 최댓값은?',
        correct: maxValue,
        explanation: '위로 열린 포물선이므로 최댓값은 꼭짓점에서 더 먼 끝점에서 달성한다. 두 끝점 값을 비교하면 $maxValue이다.',
      );
    }
    if (mode == 2) {
      final r = 1 + random.nextInt(5);
      final value = v + r * r;
      return _mc(
        typeId: 'd13_closed_interval',
        stem: 'f(x)=$expression의 구간 [${h - r},${h + r}]에서 최댓값과 그 값을 만드는 모든 x를 바르게 나타낸 것은?',
        correct: '최댓값 $value, x=${h - r} 또는 ${h + r}',
        distractors: ['최댓값 $value, x=${h + r}', '최댓값 $v, x=$h', '최솟값 $value, x=${h - r} 또는 ${h + r}', '최댓값 ${value + 1}, x=$h'],
        explanation: '양 끝점은 꼭짓점 x=$h에서 같은 거리이므로 함수값이 모두 $value이다. 최댓값은 하나의 y값이지만 달성 위치는 둘일 수 있다.',
      );
    }
    final r = 2 + random.nextInt(4);
    return _mc(
      typeId: 'd13_closed_interval',
      stem: 'f(x)=$expression을 열린 구간 (${h - r},${h + r})에서만 볼 때 옳은 설명은?',
      correct: '최솟값 $v은 x=$h에서 달성하지만 최댓값은 없다.',
      distractors: ['최댓값과 최솟값이 모두 없다.', '최댓값 ${v + r * r}, 최솟값 $v이다.', '최댓값 $v만 있고 최솟값은 없다.', '두 끝점에서 최댓값 ${v + r * r}을 달성한다.'],
      explanation: '꼭짓점 x=$h는 구간에 들어 있어 최솟값 $v을 달성한다. 제외된 끝점의 값에는 가까워질 뿐 달성하지 않으므로 최댓값은 없다.',
    );
  }

  static MathProblem _allXInequality(Random random) {
    final mode = random.nextInt(4);
    final h = -5 + random.nextInt(11);
    final value = -8 + random.nextInt(17);
    if (mode == 0) {
      return _mc(
        typeId: 'd13_all_x_ineq',
        stem: '모든 실수 x에 대하여 −${_square(h)}${_signed(value)}≤k가 성립하기 위한 k의 범위는?',
        correct: 'k≥$value',
        distractors: ['k≤$value', 'k>$value', 'k<$value', 'k=$value'],
        explanation: '왼쪽 함수의 최댓값은 x=$h에서 $value이다. 모든 함수값이 k 이하이려면 최댓값까지 포함해 k≥$value이어야 한다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd13_all_x_ineq',
        stem: '모든 실수 x에 대하여 ${_square(h)}${_signed(value)}≥k가 성립하기 위한 k의 범위는?',
        correct: 'k≤$value',
        distractors: ['k≥$value', 'k<$value', 'k>$value', 'k=$value'],
        explanation: '왼쪽 함수의 최솟값은 x=$h에서 $value이다. 모든 함수값이 k 이상일 조건은 k≤$value이다.',
      );
    }
    if (mode == 2) {
      final c = 1 + random.nextInt(10);
      return _mc(
        typeId: 'd13_all_x_ineq',
        stem: '모든 실수 x에 대하여 ${_square(h)}+C−$c>0이 되게 하는 실수 C에 대한 옳은 설명은?',
        correct: 'C>$c이고 가능한 C의 최솟값은 없다.',
        distractors: ['C≥$c이고 최솟값은 $c이다.', 'C>$c이고 최솟값은 $c이다.', 'C<$c이고 최댓값은 $c이다.', 'C≥0이고 최솟값은 0이다.'],
        explanation: 'x=$h에서 제곱항이 0이므로 엄격한 부등식에는 C−$c>0, 즉 C>$c이 필요하다. 열린 범위에는 가장 작은 실수가 없다.',
      );
    }
    return _mc(
      typeId: 'd13_all_x_ineq',
      stem: '어떤 한 x에서 f(x)≤k임을 확인한 뒤 모든 x에서 f(x)≤k라고 결론 내렸다. 올바른 교정은?',
      correct: '정한 범위에서 f의 최댓값이 존재하면 그 최댓값이 k 이하인지 확인해야 한다.',
      distractors: ['한 점에서 성립하면 연속성 때문에 모든 점에서 성립한다.', 'f의 최솟값이 k 이하인지 확인하면 충분하다.', '도함수가 0인 점 하나만 확인하면 충분하다.', 'k의 부호만 확인하면 충분하다.'],
      explanation: '어떤 x 하나의 조건과 모든 x의 조건은 다르다. 상방 부등식은 범위 전체의 최댓값으로 판단한다.',
    );
  }

  static MathProblem _solutionExists(Random random) {
    final mode = random.nextInt(4);
    final h = -4 + random.nextInt(9);
    final v = -8 + random.nextInt(17);
    final r = 2 + random.nextInt(5);
    final upper = v + r * r;
    final expression = '${_square(h)}${_signed(v)}';
    if (mode == 0) {
      return _mc(
        typeId: 'd13_solution_exists',
        stem: 'f(x)=$expression일 때 방정식 f(x)=k가 [${h - r},${h + r}]에서 적어도 하나의 해를 갖는 k의 범위는?',
        correct: '$v≤k≤$upper',
        distractors: ['$v<k<$upper', 'k≤$v', 'k≥$upper', '$v≤k<$upper'],
        explanation: '연속함수의 닫힌 구간 치역은 최솟값 $v부터 최댓값 $upper까지이므로 그 사이의 k와 정확히 한 번 이상 만난다.',
      );
    }
    if (mode == 1) {
      return _number(
        typeId: 'd13_solution_exists',
        stem: '방정식 $expression=k가 [${h - r},${h + r}]에서 해를 갖게 하는 정수 k의 개수는?',
        correct: upper - v + 1,
        explanation: '가능한 k는 $v≤k≤$upper이고 양 끝도 포함하므로 정수의 개수는 ${upper - v + 1}개이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd13_solution_exists',
        stem: 'f(x)=−${_square(h)}${_signed(upper)}일 때 f(x)=k가 [${h - r},${h + r}]에서 해를 갖는 범위는?',
        correct: '$v≤k≤$upper',
        distractors: ['$v<k<$upper', 'k≥$upper', 'k≤$v', '$v<k≤$upper'],
        explanation: '아래로 열린 포물선은 꼭짓점에서 $upper, 양 끝에서 $v을 달성한다. 연속이므로 그 사이의 모든 값을 갖는다.',
      );
    }
    return _mc(
      typeId: 'd13_solution_exists',
      stem: 'f(x)=$expression을 열린 구간 (${h - r},${h + r})에서 볼 때 f(x)=k가 해를 갖는 k의 범위는?',
      correct: '$v≤k<$upper',
      distractors: ['$v<k<$upper', '$v≤k≤$upper', 'k<$upper', '$v<k≤$upper'],
      explanation: '내부 꼭짓점의 최솟값 $v은 달성하지만 제외된 양 끝의 값 $upper은 달성하지 않는다.',
    );
  }

  static MathProblem _application(Random random) {
    final mode = random.nextInt(4);
    if (mode == 0 || mode == 1) {
      // 최대 넓이가 100 이하가 되도록 범위를 잡는다.
      if (random.nextBool()) {
        // 담장 한 면을 이용한 울타리: 길이 L=4m, x=m에서 최대 넓이 2m².
        final m = 2 + random.nextInt(6);
        final length = 4 * m;
        final maxArea = 2 * m * m;
        return mode == 0
            ? _number(
                typeId: 'd13_application',
                stem: '길이 $length m인 철망으로 담장 한 면을 이용해 직사각형 울타리를 만든다. 담장에 수직인 변을 x m라 할 때 넓이 A(x)=x($length−2x)의 최댓값은?',
                correct: maxArea,
                explanation: '0<x<${length ~/ 2}이고 A′(x)=$length−4x이므로 x=$m에서 증가에서 감소로 바뀐다. 최대 넓이는 $maxArea m²이다.',
              )
            : _mc(
                typeId: 'd13_application',
                stem: '길이 $length m인 철망으로 담장 한 면을 이용해 직사각형 울타리를 만들 때, 넓이가 최대인 담장에 수직인 변 x와 최대 넓이를 바르게 나타낸 것은?',
                correct: 'x=$m m, 최대 넓이 $maxArea m²',
                distractors: ['x=${2 * m} m, 최대 넓이 $maxArea m²', 'x=$m m, 최대 넓이 ${m * m} m²', 'x=${length ~/ 3} m, 최대 넓이 ${4 * m * m} m²', 'x=$maxArea m, 최대 넓이 $m m²'],
                explanation: 'A(x)=x($length−2x), A′(x)=$length−4x=0에서 x=$m이고, 이때 다른 변은 ${2 * m} m이다. 변의 길이와 넓이의 값·단위를 구별해야 한다.',
              );
      }
      final halfPerimeter = 4 + 2 * random.nextInt(9);
      final side = halfPerimeter ~/ 2;
      final maxArea = side * side;
      return mode == 0
          ? _number(
              typeId: 'd13_application',
              stem: '둘레가 ${2 * halfPerimeter} cm인 직사각형의 한 변을 x cm라 할 때 넓이 A(x)=x($halfPerimeter−x)의 최댓값은?',
              correct: maxArea,
              explanation: '0<x<$halfPerimeter이고 A′(x)=$halfPerimeter−2x이므로 x=$side에서 증가에서 감소로 바뀐다. 최대 넓이는 $maxArea cm²이다.',
            )
          : _mc(
              typeId: 'd13_application',
              stem: '둘레가 ${2 * halfPerimeter} cm인 직사각형의 넓이가 최대가 될 때 한 변 x와 최대 넓이를 바르게 나타낸 것은?',
              correct: 'x=$side cm, 최대 넓이 $maxArea cm²',
              distractors: ['x=$maxArea cm, 최대 넓이 $side cm²', 'x=$halfPerimeter cm, 최대 넓이 0 cm²', 'x=${side - 1} cm, 최대 넓이 $maxArea cm²', 'x=$side cm, 최대 넓이 ${2 * maxArea} cm²'],
              explanation: '두 변이 같을 때 넓이가 최대다. 변수의 길이와 목적함수인 넓이의 값·단위를 구별해야 한다.',
            );
    }
    final paper = 6 * (1 + random.nextInt(8));
    final cut = paper ~/ 6;
    final base = paper - 2 * cut;
    final volume = cut * base * base;
    if (mode == 2) {
      return _mc(
        typeId: 'd13_application',
        stem: '한 변이 $paper cm인 정사각형 종이의 네 모서리에서 한 변이 x cm인 정사각형을 잘라 상자를 만든다. x의 허용 범위와 부피 함수는?',
        correct: '0<x<${paper ~/ 2}, V(x)=x($paper−2x)²',
        distractors: ['0≤x≤$paper, V(x)=x($paper−x)²', '0<x<$paper, V(x)=x²($paper−2x)', '0<x<${paper ~/ 2}, V(x)=x($paper−x)²', 'x>0, V(x)=($paper−2x)²'],
        explanation: '높이 x와 밑면 한 변 $paper−2x가 모두 양수여야 하므로 0<x<${paper ~/ 2}이고 부피는 x($paper−2x)²이다.',
      );
    }
    if (volume > 100) {
      // 부피가 세 자리가 되면 부피 대신 자르는 길이와 밑면 한 변을 묻는다.
      return _mc(
        typeId: 'd13_application',
        stem: '한 변이 $paper cm인 정사각형 종이의 네 모서리에서 같은 크기의 정사각형을 잘라 뚜껑 없는 상자를 만든다. 부피가 최대일 때 자르는 길이와 밑면 한 변은?',
        correct: '자르는 길이 $cut cm, 밑면 한 변 $base cm',
        distractors: ['자르는 길이 ${paper ~/ 4} cm, 밑면 한 변 ${paper ~/ 2} cm', '자르는 길이 $base cm, 밑면 한 변 $cut cm', '자르는 길이 ${2 * cut} cm, 밑면 한 변 ${paper - 4 * cut} cm', '자르는 길이 ${paper ~/ 2} cm, 밑면 한 변 0 cm'],
        explanation: 'V(x)=x($paper−2x)²에서 V′(x)=($paper−2x)($paper−6x)이므로 허용 범위 0<x<${paper ~/ 2}에서 x=$cut일 때 증가에서 감소로 바뀐다. 이때 밑면 한 변은 $paper−${2 * cut}=$base cm이다.',
      );
    }
    return _mc(
      typeId: 'd13_application',
      stem: '한 변이 $paper cm인 정사각형 종이로 만든 뚜껑 없는 상자의 최대 부피와 그때 자르는 길이는?',
      correct: '최대 부피 $volume cm³, 자르는 길이 $cut cm',
      distractors: ['최대 부피 $volume cm², 자르는 길이 $cut cm', '최대 부피 ${volume + base} cm³, 자르는 길이 $base cm', '최대 부피 $base cm³, 자르는 길이 $volume cm', '최대 부피 ${cut * paper} cm³, 자르는 길이 ${paper ~/ 2} cm'],
      explanation: 'V(x)=x($paper−2x)²이고 허용 범위에서 x=$cut일 때 증가에서 감소로 바뀐다. 이때 밑면 한 변은 $base cm이고 부피는 $volume cm³이다.',
    );
  }

  static MathProblem _letterInterval(Random random) {
    final mode = random.nextInt(4);
    final h = -4 + random.nextInt(9);
    final v = -6 + random.nextInt(13);
    final length = 2 + random.nextInt(4);
    final expression = '${_square(h)}${_signed(v)}';
    if (mode == 0) {
      final t = h + 1 + random.nextInt(4);
      final value = (t - h) * (t - h) + v;
      return _number(
        typeId: 'd13_letter_interval',
        stem: 'f(x)=$expression이고 구간 [t,t+$length]에서의 최솟값을 g(t)라 할 때 g($t)의 값은?',
        correct: value,
        explanation: 't=$t이면 구간은 [$t,${t + length}]이고 꼭짓점 x=$h는 구간의 왼쪽 밖에 있다. 이 구간에서 증가하므로 왼쪽 끝값 $value이 최솟값이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd13_letter_interval',
        stem: 'f(x)=$expression이고 [t,t+$length]에서의 최솟값이 $v이 되게 하는 t의 범위는?',
        correct: '${h - length}≤t≤$h',
        distractors: ['t<$h', '$h≤t≤${h + length}', 't≤${h - length}', '${h - length}<t<$h'],
        explanation: '최솟값 $v은 꼭짓점 x=$h가 구간 안에 있을 때 달성한다. t≤$h≤t+$length를 풀면 ${h - length}≤t≤$h이다.',
      );
    }
    if (mode == 2) {
      final sum = 3 * v + 1;
      return _number(
        typeId: 'd13_letter_interval',
        stem: 'f(x)=$expression이고 [t,t+$length]에서의 최솟값을 g(t)라 할 때 g(${h - length})+g($h)+g(${h + 1})의 값은?',
        correct: sum,
        explanation: '앞의 두 구간에는 꼭짓점 x=$h가 포함되어 각각 $v이다. t=${h + 1}에서는 왼쪽 끝값 ${v + 1}이 최소이므로 합은 $sum이다.',
      );
    }
    return _mc(
      typeId: 'd13_letter_interval',
      stem: '문자로 주어진 구간 [t,t+$length]에서 $expression의 최솟값을 구하는 첫 판단으로 가장 적절한 것은?',
      correct: '꼭짓점 x=$h가 구간 안에 있는지 t≤$h≤t+$length를 확인한다.',
      distractors: ['항상 왼쪽 끝점만 대입한다.', '항상 오른쪽 끝점만 대입한다.', '구간과 관계없이 최솟값은 존재하지 않는다.', '도함수의 최댓값을 먼저 구한다.'],
      explanation: '문자 구간에서는 내부 후보가 구간에 포함되는지에 따라 경우가 나뉜다. 포함되지 않으면 가까운 끝점의 값을 비교한다.',
    );
  }

  static MathProblem _halfRangeInequality(Random random) {
    final mode = random.nextInt(4);
    final h = -4 + random.nextInt(9);
    final r = 1 + random.nextInt(4);
    final minimumX = h + r;
    final needed = 2 * r * r * r;
    final base = '${_shiftedCube(h)}−${3 * r * r}${_linear(h)}';
    if (mode == 0) {
      return _number(
        typeId: 'd13_half_range_ineq',
        stem: 'x≥${h - r}인 모든 실수 x에 대하여 $base+k≥0이 성립하도록 하는 k의 최솟값은?',
        correct: needed,
        explanation: '도함수는 3${_linear(h)}²−${3 * r * r}이고 범위 안의 최솟값은 x=$minimumX에서 −$needed이다. 따라서 k≥$needed이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd13_half_range_ineq',
        stem: 'x≥${h - r}인 모든 x에서 $base+k>0이 성립하기 위한 k의 범위는?',
        correct: 'k>$needed',
        distractors: ['k≥$needed', 'k≤$needed', 'k<$needed', 'k=$needed'],
        explanation: '기본 함수가 x=$minimumX에서 −$needed을 실제로 달성한다. 엄격한 양수가 되려면 k>$needed이어야 한다.',
      );
    }
    if (mode == 2) {
      return _number(
        typeId: 'd13_half_range_ineq',
        stem: '함수 f(x)=$base의 범위 x≥${h - r}에서 최솟값을 만드는 x는?',
        correct: minimumX,
        explanation: '도함수의 영점은 ${h - r}, $minimumX이고, 정의역의 왼쪽 끝에서 감소한 뒤 x=$minimumX부터 증가하므로 그 점에서 최소이다.',
      );
    }
    return _mc(
      typeId: 'd13_half_range_ineq',
      stem: 'x≥${h - r}에서 함수 $base의 최솟값을 찾는 방법으로 옳은 것은?',
      correct: '정의역의 끝점과 내부의 f′(x)=0 후보를 비교하고 x가 커질 때의 증감도 확인한다.',
      distractors: ['내부 후보만 보고 끝점은 항상 제외한다.', 'x가 무한히 커질 때의 값만 확인한다.', '도함수의 최댓값을 원함수의 최솟값으로 쓴다.', '한 점에서 함수값이 음수인지 여부만 확인한다.'],
      explanation: '반무한 구간에서는 포함된 끝점, 내부 정지점, 무한히 갈 때의 방향을 함께 확인해야 한다.',
    );
  }

  static MathProblem _number({required String typeId, required String stem, required int correct, required String explanation}) {
    final values = <int>[correct];
    for (final delta in const [1, -1, 2, -2, 3, -3, 4, -4, 5, -5]) {
      if (values.length == 5) break;
      if (!values.contains(correct + delta)) values.add(correct + delta);
    }
    return _mc(typeId: typeId, stem: stem, correct: '$correct', distractors: values.skip(1).map((v) => '$v').toList(), explanation: explanation);
  }

  static MathProblem _mc({required String typeId, required String stem, required String correct, required List<String> distractors, required String explanation}) {
    final options = <String>[correct];
    for (final option in distractors) {
      if (options.length == 5) break;
      if (!options.contains(option)) options.add(option);
    }
    return MathProblem(
      question: '$stem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
      answer: '1',
      explanation: explanation,
      multipleChoiceGridLayout: true,
      practiceTypeId: typeId,
    );
  }

  static String _square(int h) => h == 0 ? 'x²' : h > 0 ? '(x−$h)²' : '(x+${-h})²';
  static String _linear(int h) => h == 0 ? 'x' : h > 0 ? '(x−$h)' : '(x+${-h})';
  static String _shiftedCube(int h) => '${_linear(h)}³';
  static String _signed(int value) => value == 0 ? '' : value > 0 ? '+$value' : '−${-value}';
}
