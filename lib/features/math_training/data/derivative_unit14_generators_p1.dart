import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 14단원 「그래프와 실근의 개수」의 파라미터 문항 생성기.
abstract final class DerivativeUnit14GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd12_k_roots',
    'd12_interval_roots',
    'd12_fix_multiplicity',
    'd12_line_intersect',
    'd12_sign_interval',
  };

  static MathProblem? generate(String typeId, Random random) => switch (typeId) {
    'd12_k_roots' => _horizontalLevel(random),
    'd12_interval_roots' => _restrictedInterval(random),
    'd12_fix_multiplicity' => _multiplicity(random),
    'd12_line_intersect' => _lineIntersection(random),
    'd12_sign_interval' => _signIntervals(random),
    _ => null,
  };

  static MathProblem _horizontalLevel(Random random) {
    final mode = random.nextInt(4);
    final h = -3 + random.nextInt(7);
    final r = 1 + random.nextInt(3);
    final v = _nonZero(random, -12, 12);
    final low = v - 2 * r * r * r;
    final high = v + 2 * r * r * r;
    final expression = '${_factorShiftedCube(h)}−${3 * r * r}${_factorLinear(h)}${_signedConstant(v)}';
    if (mode == 0) {
      return _mc(
        typeId: 'd12_k_roots',
        stem: '실수 전체에서 f(x)=$expression이다. f(x)=k가 서로 다른 실근 3개를 갖는 k의 범위는?',
        correct: '$low<k<$high',
        distractors: ['$low≤k≤$high', 'k<$low 또는 k>$high', 'k=$low 또는 k=$high', '$low<k≤$high'],
        explanation: '극솟값은 $low, 극댓값은 $high이므로 수평선이 두 극값 사이에 있을 때 각 단조 가지와 한 번씩 만나 3개이다.',
      );
    }
    if (mode == 1) {
      final boundary = random.nextBool() ? low : high;
      return _number(
        typeId: 'd12_k_roots',
        stem: 'f(x)=$expression의 한 극값이 $boundary이다. 방정식 f(x)=$boundary의 서로 다른 실근 수는?',
        correct: 2,
        explanation: '극점의 접점은 중복도와 관계없이 한 위치로 세고 다른 단조 가지의 교점 하나를 더하므로 2개이다.',
      );
    }
    if (mode == 2) {
      final k = random.nextBool() ? low - 1 - random.nextInt(5) : high + 1 + random.nextInt(5);
      return _number(
        typeId: 'd12_k_roots',
        stem: 'f(x)=$expression일 때 방정식 f(x)=$k의 서로 다른 실근 수는?',
        correct: 1,
        explanation: '$k는 두 극값 [$low,$high]의 바깥에 있으므로 수평선은 바깥쪽 가지 한 곳에서만 만난다.',
      );
    }
    final shift = -5 + random.nextInt(11);
    return _mc(
      typeId: 'd12_k_roots',
      stem: 'h(x)=${_factorShiftedCube(h)}${_signedConstant(shift)}일 때 h(x)=k의 서로 다른 실근 수에 대한 설명으로 옳은 것은?',
      correct: '모든 실수 k에 대하여 1개이다.',
      distractors: const ['k=0일 때만 3개이다.', '모든 실수 k에 대하여 3개이다.', 'k가 극값과 같을 때 2개이다.', 'k의 부호에 따라 0개 또는 2개이다.'],
      explanation: '평행이동한 삼차함수는 전체에서 엄격히 증가하고 양 끝이 서로 반대 방향이므로 모든 수평선과 정확히 한 번 만난다.',
    );
  }

  static MathProblem _restrictedInterval(Random random) {
    final mode = random.nextInt(4);
    final a = -5 + random.nextInt(7);
    final b = a + 2 + random.nextInt(3);
    final c = b + 2 + random.nextInt(3);
    final expression = '${_factor(a)}${_factor(b)}${_factor(c)}';
    if (mode == 0) {
      return _number(
        typeId: 'd12_interval_roots',
        stem: 'q(x)=$expression이다. q(x)=0의 제한 구간 ($a,$c] 안에 있는 서로 다른 실근 수는?',
        correct: 2,
        explanation: '열린 끝점 x=$a는 제외하고 x=$b와 닫힌 끝점 x=$c를 포함하므로 2개이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd12_interval_roots',
        stem: 'p(x)=${_factor(a)}²${_factor(b)}이고 제한 구간이 ($a,${b + 1}]일 때 p(x)=0의 서로 다른 실근은?',
        correct: 'x=$b 하나이다.',
        distractors: ['x=$a 하나이다.', 'x=$a, $b의 2개이다.', '중복도를 포함하여 3개이다.', '실근이 없다.'],
        explanation: 'x=$a는 열린 끝점이므로 제외하고, 구간 안의 x=$b만 한 번 센다.',
      );
    }
    if (mode == 2) {
      return _number(
        typeId: 'd12_interval_roots',
        stem: '방정식 ${_factor(a)}${_factor(b)}²=0의 구간 [$a,$b] 안에서 서로 다른 실근 수는?',
        correct: 2,
        explanation: '두 끝점이 모두 포함되고, 이중근 x=$b도 서로 다른 위치 하나로 세므로 2개이다.',
      );
    }
    return _mc(
      typeId: 'd12_interval_roots',
      stem: '방정식 $expression=0을 제한 구간 [$b,$c)에서 풀 때 옳은 설명은?',
      correct: 'x=$b만 포함되고 x=$c는 제외된다.',
      distractors: ['x=$c만 포함된다.', 'x=$b와 x=$c가 모두 포함된다.', '세 실근이 모두 포함된다.', '끝점 여부는 실근 수에 영향을 주지 않는다.'],
      explanation: '왼쪽 닫힌 끝점 $b는 포함하고 오른쪽 열린 끝점 $c는 제외한다.',
    );
  }

  static MathProblem _multiplicity(Random random) {
    final mode = random.nextInt(4);
    final a = -4 + random.nextInt(9);
    var b = -5 + random.nextInt(11);
    if (b == a) b += b < 5 ? 1 : -1;
    final equation = '${_factor(a)}²${_factor(b)}=0';
    if (mode == 0) {
      return _number(
        typeId: 'd12_fix_multiplicity',
        stem: '방정식 $equation의 서로 다른 실근 수는?',
        correct: 2,
        explanation: 'x=$a는 이중근이지만 위치 하나이고 x=$b를 더하여 서로 다른 실근은 2개이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd12_fix_multiplicity',
        stem: '학생이 $equation에서 중복도 2와 1을 더해 서로 다른 실근이 3개라고 했다. 올바른 교정은?',
        correct: '중복도는 3이지만 서로 다른 실근은 x=$a, $b의 2개이다.',
        distractors: ['이중근 x=$a는 제외하여 x=$b 하나만 센다.', '이중근을 두 위치로 세어 3개가 맞다.', '실근은 없고 허근만 있다.', '서로 다른 실근은 x=$a 하나이다.'],
        explanation: '중복도와 서로 다른 x좌표의 개수는 다르다. 접점도 해이지만 같은 위치를 여러 번 세지 않는다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd12_fix_multiplicity',
        stem: '곡선 y=${_factor(a)}²${_factor(b)}가 x축과 만나는 모습에 대한 설명으로 옳은 것은?',
        correct: 'x=$a에서는 접하고 x=$b에서는 가로지른다.',
        distractors: ['x=$a에서 가로지르고 x=$b에서 접한다.', '두 점에서 모두 접한다.', '두 점에서 모두 가로지른다.', 'x=$a는 교점이 아니다.'],
        explanation: '짝수 중복도인 x=$a에서는 부호가 바뀌지 않아 접하고, 단순근 x=$b에서는 가로지른다.',
      );
    }
    return _number(
      typeId: 'd12_fix_multiplicity',
      stem: '방정식 ${_factor(a)}³${_factor(b)}²=0에서 중복도를 포함한 근의 총개수는?',
      correct: 5,
      explanation: '중복도를 포함하면 3+2=5이고, 서로 다른 실근 수를 묻는다면 2개이다.',
    );
  }

  static MathProblem _lineIntersection(Random random) {
    final mode = random.nextInt(4);
    final h = -3 + random.nextInt(7);
    final r = 1 + random.nextInt(4);
    final m = _nonZero(random, -5, 5);
    final n = _nonZero(random, -8, 8);
    if (mode == 0 || mode == 1) {
      final lineSlope = m + r * r;
      final lineIntercept = n - r * r * h;
      final f = '${_factorShiftedCube(h)}${_signedTerm(m, 'x')}${_signedConstant(n)}';
      final line = '${_term(lineSlope, 'x')}${_signedConstant(lineIntercept)}';
      return mode == 0
          ? _number(
              typeId: 'd12_line_intersect',
              stem: '곡선 y=$f와 직선 y=$line의 교점의 서로 다른 x좌표 개수는?',
              correct: 3,
              explanation: '두 식의 차는 ${_factor(h)}(${_factorLinear(h)}²−${r * r})이므로 x=${h - r}, $h, ${h + r}에서 만나 3개이다.',
            )
          : _mc(
              typeId: 'd12_line_intersect',
              stem: '곡선 y=$f와 직선 y=$line의 교점의 x좌표를 모두 고른 것은?',
              correct: '${h - r}, $h, ${h + r}',
              distractors: ['$h, ${h + r}', '${h - r}, ${h + r}', '$h', '${h - r}, $h'],
              explanation: '차이함수를 0으로 놓으면 ${_factor(h)}${_factor(h - r)}${_factor(h + r)}=0이다.',
            );
    }
    var b = h + 1 + random.nextInt(4);
    if (b == h) b++;
    final f = '${_factor(h)}²${_factor(b)}${_signedTerm(m, 'x')}${_signedConstant(n)}';
    final line = '${_term(m, 'x')}${_signedConstant(n)}';
    if (mode == 2) {
      return _number(
        typeId: 'd12_line_intersect',
        stem: '곡선 y=$f와 직선 y=$line의 서로 다른 교점 수는?',
        correct: 2,
        explanation: '두 식의 차가 ${_factor(h)}²${_factor(b)}이므로 x=$h와 x=$b의 두 위치에서 만난다.',
      );
    }
    return _mc(
      typeId: 'd12_line_intersect',
      stem: '곡선 y=$f와 직선 y=$line의 교점에 대한 설명으로 옳은 것은?',
      correct: 'x=$h에서는 접하고 x=$b에서는 가로지른다.',
      distractors: ['x=$h에서 가로지르고 x=$b에서 접한다.', '두 교점에서 모두 접한다.', '서로 다른 교점은 3개이다.', '직선이 기울어져 있으므로 교점은 하나뿐이다.'],
      explanation: '차이함수의 x=$h는 이중근, x=$b는 단순근이다.',
    );
  }

  static MathProblem _signIntervals(Random random) {
    final mode = random.nextInt(4);
    final a = -8 + random.nextInt(15);
    final roots = <int>[a, a + 2, a + 4];
    final points = <int>[a - 1, a + 1, a + 3, a + 5];
    int value(int x) => (x - roots[0]) * (x - roots[1]) * (x - roots[2]);
    final values = [for (final x in points) value(x)];
    final table = 'x: ${points.join(', ')} / p(x): ${values.join(', ')}';
    final intervals = '(${points[0]},${points[1]}), (${points[1]},${points[2]}), (${points[2]},${points[3]})';
    if (mode == 0) {
      return _mc(
        typeId: 'd12_sign_interval',
        stem: '삼차함수 p의 함수값 표가 $table 이다. p(x)=0의 실근이 각각 하나씩 들어 있는 세 열린 구간은?',
        correct: intervals,
        distractors: ['(${points[0]},${points[2]}), (${points[1]},${points[2]}), (${points[2]},${points[3]})', '(${points[0]},${points[1]}), (${points[0]},${points[2]}), (${points[1]},${points[3]})', '(${points[0] - 1},${points[0]}), (${points[1]},${points[2]}), (${points[2]},${points[3]})', '(${points[0]},${points[1]}), (${points[1]},${points[3]}), (${points[3]},${points[3] + 1})'],
        explanation: '연속인 다항함수에서 끝값의 부호가 반대인 서로 겹치지 않는 세 구간마다 실근이 적어도 하나 있다. 삼차식의 상한과 합치므로 각각 정확히 하나이다.',
      );
    }
    if (mode == 1) {
      return _number(
        typeId: 'd12_sign_interval',
        stem: '연속인 삼차함수 p의 표가 $table 이다. 이 자료로 보장되는 서로 다른 실근의 최소 개수는?',
        correct: 3,
        explanation: '연속성과 세 번의 부호 변화로 서로 겹치지 않는 세 구간에 각각 실근이 존재한다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd12_sign_interval',
        stem: '연속인 함수 p에서 p(${points[0]})와 p(${points[1]})의 부호가 반대이다. 반드시 옳은 것은?',
        correct: '구간 (${points[0]},${points[1]})에 p(x)=0인 실수가 적어도 하나 있다.',
        distractors: ['그 구간의 실근은 반드시 정확히 하나이다.', '두 끝점 중 하나가 실근이다.', '그 구간에는 실근이 없다.', '실근은 반드시 중근이다.'],
        explanation: '연속함수는 서로 반대인 두 함수값 사이에서 0을 지나지만, 추가 정보 없이는 정확한 개수까지 정할 수 없다.',
      );
    }
    return _mc(
      typeId: 'd12_sign_interval',
      stem: '연속인 함수에서 구간 양 끝의 함수값 부호가 같을 때의 판단으로 옳은 것은?',
      correct: '그 정보만으로는 구간 안의 실근 유무를 단정할 수 없다.',
      distractors: ['실근이 반드시 없다.', '실근이 반드시 2개이다.', '실근이 반드시 1개이다.', '끝점 중 하나가 반드시 실근이다.'],
      explanation: '같은 부호여도 그래프가 중간에서 x축을 만나거나 접할 수 있으므로 추가 정보가 필요하다.',
    );
  }

  static MathProblem _number({required String typeId, required String stem, required int correct, required String explanation}) {
    final values = <int>[correct];
    for (final delta in const [1, -1, 2, -2, 3, -3, 4, -4]) {
      if (values.length == 5) break;
      if (!values.contains(correct + delta) && correct + delta >= 0) values.add(correct + delta);
    }
    while (values.length < 5) {
      values.add(values.last + 1);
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

  static int _nonZero(Random random, int min, int max) {
    var value = 0;
    while (value == 0) {
      value = min + random.nextInt(max - min + 1);
    }
    return value;
  }

  static String _factor(int root) => root == 0 ? 'x' : root > 0 ? '(x−$root)' : '(x+${-root})';
  static String _factorLinear(int h) => h == 0 ? 'x' : h > 0 ? '(x−$h)' : '(x+${-h})';
  static String _factorShiftedCube(int h) => '${_factorLinear(h)}³';
  static String _signedConstant(int value) => value == 0 ? '' : value > 0 ? '+$value' : '−${-value}';
  static String _term(int coefficient, String variable) => coefficient == 1 ? variable : coefficient == -1 ? '−$variable' : coefficient < 0 ? '−${-coefficient}$variable' : '$coefficient$variable';
  static String _signedTerm(int coefficient, String variable) => coefficient == 0 ? '' : coefficient > 0 ? '+${_term(coefficient, variable)}' : _term(coefficient, variable);
}
