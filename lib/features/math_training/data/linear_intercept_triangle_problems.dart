import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

/// M-FN-40: 한 직선의 두 절편과 원점이 만드는 직각삼각형 넓이.
class LinearInterceptTriangleProblems {
  LinearInterceptTriangleProblems._();

  static List<MathProblem> generate(int count, {String? typeId}) {
    final rng = Random(
      'M-FN-40'.codeUnits.fold(0, (a, b) => a + b) ^ 0xf40,
    );
    final types = typeId == null
        ? const [
            'given',
            'abs',
            'equation',
            'graph',
            'frac',
          ]
        : [typeId];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 80) {
      final t = types[i % types.length];
      i++;
      final p = _make(rng, t);
      if (p == null) continue;
      if (!seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  static MathProblem? _make(Random rng, String typeId) {
    final pair = _pick(rng, typeId);
    if (pair == null) return null;
    final a = pair.a;
    final b = pair.b;
    final doubled = a.abs() * b.abs();
    if (doubled == 0) return null;
    final area = reducedFraction(doubled, 2);
    final isInt = doubled.isEven;
    if (typeId == 'frac' && isInt) return null;
    if (typeId != 'frac' && !isInt) return null;
    final useMc = !isInt;
    final m = _slopeFromIntercepts(a, b);
    if (m == null) return null;
    final extras = FunctionProblemExtras(
      kind: FunctionQuizKind.interceptTriangleArea,
      slopeNumerator: m.$1,
      slopeDenominator: m.$2,
      yIntercept: b,
      xIntercept: a,
      latticePoints: [
        const GridPoint(0, 0),
        GridPoint(a, 0),
        GridPoint(0, b),
      ],
      hintPoint1: GridPoint(a, 0),
      hintPoint2: GridPoint(0, b),
      showLatticeDots: true,
      showPointCoordinates: true,
      showGraph: typeId != 'equation' || rng.nextBool(),
    );
    final eq = 'y=${formatLinearMx(m.$1, m.$2)}${_signed(b)}';
    const formula = '삼각형 OAB 넓이 = ½ × |x절편| × |y절편|. OA와 OB는 수직';
    const steps = [
      'x절편 a, y절편 b를 구하거나 읽는다',
      '길이는 절댓값을 쓴다',
      '½×|a|×|b|를 계산한다',
      '부호를 곱해 음의 넓이가 되지 않는지 본다',
    ];
    const tips = [
      '좌표의 부호는 위치, 절댓값은 길이입니다.',
      '½를 빼먹지 않습니다.',
    ];
    final right = _right(typeId: typeId, a: a, b: b, eq: eq, area: area);

    if (!useMc) {
      final stem = switch (typeId) {
        'equation' =>
          '일차함수 $eq의 그래프와 두 좌표축이 만드는 삼각형의 넓이를 구하세요.\n(정수)',
        'graph' =>
          '그래프에서 x절편이 $a, y절편이 $b로 읽힐 때 삼각형의 넓이를 구하세요.\n(정수)',
        'abs' =>
          'x절편이 $a, y절편이 $b인 직선과 두 좌표축이 만드는 삼각형의 넓이를 구하세요.\n(정수 · 길이는 절댓값)',
        _ =>
          'x절편이 $a, y절편이 $b인 직선과 두 좌표축이 만드는 삼각형의 넓이를 구하세요.\n(정수)',
      };
      return MathProblem(
        question: stem,
        answer: area,
        explanation: HighGeometryExplanation.build(
          formula: formula,
          steps: steps,
          solutionSteps: '정답: $area\n$right',
          tips: tips,
        ),
        functionExtras: extras,
      );
    }

    final options = _fracChoices(rng, doubled);
    if (options == null) return null;
    final idx = options.indexOf(area) + 1;
    if (idx < 1) return null;
    final stem = switch (typeId) {
      'equation' => '일차함수 $eq의 그래프와 두 좌표축이 만드는 삼각형의 넓이는?',
      'graph' => '그래프에서 x절편이 $a, y절편이 $b로 읽힐 때 삼각형의 넓이는?',
      _ => 'x절편이 $a, y절편이 $b인 직선과 두 좌표축이 만드는 삼각형의 넓이는?',
    };
    final q = StringBuffer('$stem\n(답: 번호 1~4)');
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula: formula,
        steps: steps,
        solutionSteps: '정답: $idx. $area\n$right',
        tips: tips,
      ),
      functionExtras: extras,
    );
  }

  static ({int a, int b})? _pick(Random rng, String typeId) {
    const mag = [2, 3, 4, 5, 6];
    for (var attempt = 0; attempt < 60; attempt++) {
      var sa = 1;
      var sb = 1;
      if (typeId == 'abs' || rng.nextInt(3) == 0) {
        sa = rng.nextBool() ? -1 : 1;
        sb = rng.nextBool() ? -1 : 1;
        if (typeId == 'abs' && sa > 0 && sb > 0) sa = -1;
      }
      final a = mag[rng.nextInt(mag.length)] * sa;
      final b = mag[rng.nextInt(mag.length)] * sb;
      if (a == 0 || b == 0) continue;
      if (a.abs() > 7 || b.abs() > 7) continue;
      final doubled = a.abs() * b.abs();
      final isInt = doubled.isEven;
      if (typeId == 'frac' && isInt) continue;
      if (typeId != 'frac' && !isInt) continue;
      return (a: a, b: b);
    }
    return null;
  }

  static (int, int)? _slopeFromIntercepts(int a, int b) {
    // m = -b/a
    final n0 = -b;
    final d0 = a;
    if (d0 == 0) return null;
    final g = n0.abs().gcd(d0.abs());
    var n = n0 ~/ g;
    var d = d0 ~/ g;
    if (d < 0) {
      n = -n;
      d = -d;
    }
    return (n, d);
  }

  static String _signed(int v) {
    if (v == 0) return '';
    return v > 0 ? '+$v' : '$v';
  }

  static String _right({
    required String typeId,
    required int a,
    required int b,
    required String eq,
    required String area,
  }) {
    switch (typeId) {
      case 'equation':
        return '$eq에서 y절편은 $b, x절편은 $a입니다. '
            '길이는 ${a.abs()}와 ${b.abs()}이므로 넓이는 ½×${a.abs()}×${b.abs()}=$area입니다.';
      case 'abs':
        return '길이는 |$a|=${a.abs()}, |$b|=${b.abs()}입니다. '
            '넓이는 ½×${a.abs()}×${b.abs()}=$area입니다. 부호를 그대로 곱하지 않습니다.';
      default:
        return '밑변 ${a.abs()}, 높이 ${b.abs()}이므로 넓이는 ½×${a.abs()}×${b.abs()}=$area입니다.';
    }
  }

  static List<String>? _fracChoices(Random rng, int doubled) {
    final correct = reducedFraction(doubled, 2);
    final seen = <String>{correct};
    final wrongs = <String>[];
    void add(int num, int den) {
      if (wrongs.length >= 3) return;
      if (den == 0 || num <= 0) return;
      final eq = reducedFraction(num, den);
      if (seen.add(eq)) wrongs.add(eq);
    }

    add(doubled, 1); // ½ 누락
    add(doubled - 2, 2);
    add(doubled + 2, 2);
    add(doubled + 4, 2);
    var guard = 0;
    while (wrongs.length < 3 && guard < 20) {
      guard++;
      add(doubled + (rng.nextInt(5) - 2) * 2, 2);
    }
    if (wrongs.length < 3) return null;
    final options = [correct, ...wrongs.take(3)]..shuffle(rng);
    return options;
  }
}
