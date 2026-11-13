import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

/// M-FN-41: 삼각형 넓이로 빠진 절편 찾기.
class LinearAreaToInterceptProblems {
  LinearAreaToInterceptProblems._();

  static List<MathProblem> generate(int count, {String? typeId}) {
    final rng = Random(
      'M-FN-41'.codeUnits.fold(0, (a, b) => a + b) ^ 0xf41,
    );
    final types = typeId == null
        ? const [
            'mag',
            'sign_x',
            'sign_y',
            'missing',
            'frac',
          ]
        : [typeId];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 80) {
      final t = types[i % types.length];
      i++;
      final p = switch (t) {
        'missing' => _missing(rng),
        'mag' => _mag(rng),
        'frac' => _signed(rng, askX: true, frac: true),
        'sign_y' => _signed(rng, askX: false, frac: false),
        _ => _signed(rng, askX: true, frac: false),
      };
      if (p == null) continue;
      if (!seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  static MathProblem? _mag(Random rng) {
    final known = 2 + rng.nextInt(5);
    final unknownAbs = 2 + rng.nextInt(5);
    if ((known * unknownAbs).isOdd) return null;
    final area = (known * unknownAbs) ~/ 2;
    final askX = rng.nextBool();
    final knownAxis = askX ? 'y절편' : 'x절편';
    final askAxis = askX ? 'x절편' : 'y절편';
    return MathProblem(
      question:
          '삼각형의 넓이가 $area이고 $knownAxis의 절댓값이 $known일 때 $askAxis의 절댓값을 구하세요.\n(양의 정수)',
      answer: '$unknownAbs',
      explanation: HighGeometryExplanation.build(
        formula: '|빠진 절편| = 2A ÷ |알려진 절편|',
        steps: const [
          '넓이 A와 알려진 절편을 확인한다',
          '2A를 알려진 절편의 절댓값으로 나눈다',
          '그 값이 빠진 절편의 크기이다',
        ],
        solutionSteps:
            '정답: $unknownAbs\n|$askAxis|=2×$area/$known=$unknownAbs입니다.',
        tips: const [
          '넓이만으로는 크기만 알 수 있고 부호는 모릅니다.',
          'A만 나누지 말고 2A를 나눕니다.',
        ],
      ),
      functionExtras: const FunctionProblemExtras(
        kind: FunctionQuizKind.areaToIntercept,
        showGraph: false,
      ),
    );
  }

  static MathProblem? _signed(
    Random rng, {
    required bool askX,
    required bool frac,
  }) {
    final down = rng.nextBool();
    final knownPos = rng.nextBool();
    late final int area;
    late final int knownAbs;
    late final String unknownText;
    late final int unknownSignedNum;
    late final int unknownSignedDen;
    if (frac) {
      final k = [2, 4, 6][rng.nextInt(3)];
      final n = [3, 5, 7, 9][rng.nextInt(4)];
      if ((k * n) % 4 != 0) return null;
      area = (k * n) ~/ 4;
      knownAbs = k;
      unknownSignedDen = 2;
      unknownSignedNum = (down == knownPos ? 1 : -1) * n;
      unknownText = reducedFraction(unknownSignedNum, unknownSignedDen);
    } else {
      final k = 2 + rng.nextInt(5);
      final u = 2 + rng.nextInt(5);
      if ((k * u).isOdd) return null;
      area = (k * u) ~/ 2;
      knownAbs = k;
      unknownSignedDen = 1;
      unknownSignedNum = (down == knownPos ? 1 : -1) * u;
      unknownText = '$unknownSignedNum';
    }
    final knownSigned = knownPos ? knownAbs : -knownAbs;
    final dir = down ? '우하향' : '우상향';
    final knownAxis = askX ? 'y절편' : 'x절편';
    final askAxis = askX ? 'x절편' : 'y절편';
    final a = askX ? unknownSignedNum : knownSigned;
    final b = askX ? knownSigned : unknownSignedNum;
    final aDen = askX ? unknownSignedDen : 1;
    final bDen = askX ? 1 : unknownSignedDen;
    final options = _choices(rng, unknownText, unknownSignedNum, unknownSignedDen);
    if (options == null) return null;
    final idx = options.indexOf(unknownText) + 1;
    if (idx < 1) return null;
    final q = StringBuffer(
      '삼각형의 넓이가 $area, $knownAxis이 $knownSigned이고 직선이 $dir할 때 $askAxis은?\n(답: 번호 1~4)',
    );
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }
    final extras = (aDen == 1 && bDen == 1 && a.abs() <= 7 && b.abs() <= 7)
        ? FunctionProblemExtras(
            kind: FunctionQuizKind.areaToIntercept,
            yIntercept: b,
            xIntercept: a,
            slopeNumerator: -b,
            slopeDenominator: a == 0 ? 1 : a,
            latticePoints: [
              const GridPoint(0, 0),
              GridPoint(a, 0),
              GridPoint(0, b),
            ],
            showLatticeDots: true,
            showPointCoordinates: true,
            showGraph: true,
          )
        : const FunctionProblemExtras(
            kind: FunctionQuizKind.areaToIntercept,
            showGraph: false,
          );
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula:
            '|빠진 절편|=2A÷|알려진 절편|. 우하향이면 부호 같음, 우상향이면 부호 다름',
        steps: const [
          '2A를 나눠 크기를 구한다',
          '우상향·우하향으로 부호를 본다',
          '두 절편 부호가 같으면 m<0, 다르면 m>0',
        ],
        solutionSteps:
            '정답: $idx. $unknownText\n|$askAxis|=2×$area/$knownAbs=${reducedFraction(unknownSignedNum.abs(), unknownSignedDen)}입니다. '
            '$dir이므로 $askAxis은 $unknownText입니다.',
        tips: const [
          '먼저 크기를 구하고 마지막에 부호를 붙입니다.',
        ],
      ),
      functionExtras: extras,
    );
  }

  static MathProblem _missing(Random rng) {
    final known = 2 + rng.nextInt(5);
    var unknownAbs = 2 + rng.nextInt(5);
    if ((known * unknownAbs).isOdd) unknownAbs = known.isEven ? 3 : 4;
    if ((known * unknownAbs).isOdd) unknownAbs = 4;
    final area = (known * unknownAbs) ~/ 2;
    final correct = '절댓값은 $unknownAbs이지만 부호는 추가 정보가 필요하다';
    final options = [
      correct,
      '반드시 $unknownAbs이다',
      '반드시 -$unknownAbs이다',
      'x절편은 0이다',
    ]..shuffle(rng);
    final idx = options.indexOf(correct) + 1;
    final q = StringBuffer(
      '넓이가 $area이고 y절편이 $known라는 정보만 있을 때 x절편에 대한 설명으로 옳은 것은?\n(답: 번호 1~4)',
    );
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula: '|x절편|=2A÷|y절편|. 부호는 넓이만으로 알 수 없다',
        steps: const [
          '2A를 알려진 절편으로 나눈다',
          '그 값이 절댓값이다',
          '좌우 위치는 그래프 방향 등이 더 필요하다',
        ],
        solutionSteps:
            '정답: $idx\n|x절편|=2×$area/$known=$unknownAbs이지만 넓이만으로는 좌우 위치를 알 수 없습니다.',
        tips: const [
          '넓이 → 절편의 크기, 부호 → 그래프나 추가 조건.',
        ],
      ),
      functionExtras: const FunctionProblemExtras(
        kind: FunctionQuizKind.areaToIntercept,
        showGraph: false,
      ),
    );
  }

  static List<String>? _choices(
    Random rng,
    String correct,
    int num,
    int den,
  ) {
    final seen = <String>{correct};
    final wrongs = <String>[];
    void add(int n, int d) {
      if (wrongs.length >= 3) return;
      if (d == 0) return;
      final eq = reducedFraction(n, d);
      if (seen.add(eq)) wrongs.add(eq);
    }

    add(-num, den);
    add(den, num.abs() == 0 ? 1 : num.abs());
    add(-den * num.sign, num.abs() == 0 ? 1 : num.abs());
    add(num, den * 2);
    var guard = 0;
    while (wrongs.length < 3 && guard < 20) {
      guard++;
      add(num + rng.nextInt(5) - 2, den);
    }
    if (wrongs.length < 3) return null;
    final options = [correct, ...wrongs.take(3)]..shuffle(rng);
    return options;
  }
}
