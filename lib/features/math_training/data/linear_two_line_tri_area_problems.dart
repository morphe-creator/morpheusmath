import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

/// M-FN-42: 두 직선과 한 좌표축이 만드는 삼각형 넓이.
class LinearTwoLineTriAreaProblems {
  LinearTwoLineTriAreaProblems._();

  static List<MathProblem> generate(int count, {String? typeId}) {
    final rng = Random(
      'M-FN-42'.codeUnits.fold(0, (a, b) => a + b) ^ 0xf42,
    );
    final types = typeId == null
        ? const [
            'y_axis',
            'x_axis',
            'abs',
            'neg_meet',
            'order',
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
    final yAxis = switch (typeId) {
      'x_axis' => false,
      'order' => rng.nextBool(),
      'frac' => rng.nextBool(),
      _ => true,
    };
    final scene = _pick(
      rng,
      yAxis: yAxis,
      wantFrac: typeId == 'frac',
      wantNegB: typeId == 'abs',
      wantNegP: typeId == 'neg_meet',
    );
    if (scene == null) return null;
    final doubled = yAxis
        ? (scene.b1 - scene.b2).abs() * scene.p.abs()
        : (scene.a1 - scene.a2).abs() * scene.q.abs();
    if (doubled == 0) return null;
    final area = reducedFraction(doubled, 2);
    final useMc = typeId == 'frac' ||
        typeId == 'abs' ||
        typeId == 'neg_meet' ||
        doubled.isOdd;
    final eq1 = _eq(scene.m1, scene.b1);
    final eq2 = _eq(scene.m2, scene.b2);
    final axisKo = yAxis ? 'y축' : 'x축';
    final extras = _extras(scene, yAxis);
    const formula =
        'y축 삼각형 = ½×|b₁−b₂|×|교점의 x|. x축 삼각형 = ½×|a₁−a₂|×|교점의 y|';
    const steps = [
      '두 식을 같게 두어 교점을 구한다',
      '사용하는 축의 두 절편을 구한다',
      '두 절편 사이 거리를 밑변으로 잡는다',
      '교점에서 그 축까지를 높이로 잡아 ½×밑변×높이',
    ];
    const tips = [
      '밑변은 같은 축에 있는 두 절편의 차의 절댓값입니다.',
      '높이는 교점에서 그 축까지입니다. y축이면 |x|, x축이면 |y|입니다.',
      '½를 빼먹지 않습니다.',
    ];
    final right = _right(scene, yAxis: yAxis, area: area);
    if (!useMc) {
      final orderHint = typeId == 'order'
          ? '교점을 먼저 구한 뒤 절편 사이 거리를 밑변으로. '
          : '';
      return MathProblem(
        question:
            '두 직선 $eq1, $eq2와 $axisKo이 만드는 삼각형의 넓이를 구하세요.\n($orderHint정수)',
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

    final alt = yAxis
        ? (scene.b1 - scene.b2).abs() * scene.q.abs()
        : (scene.a1 - scene.a2).abs() * scene.p.abs();
    final options = _choices(rng, doubled, alt);
    if (options == null) return null;
    final idx = options.indexOf(area) + 1;
    if (idx < 1) return null;
    final q = StringBuffer(
      '두 직선 $eq1, $eq2와 $axisKo이 만드는 삼각형의 넓이는?\n(답: 번호 1~4)',
    );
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

  static ({int m1, int b1, int m2, int b2, int p, int q, int a1, int a2})?
      _pick(
    Random rng, {
    required bool yAxis,
    required bool wantFrac,
    required bool wantNegB,
    required bool wantNegP,
  }) {
    const slopes = [-3, -2, -1, 1, 2, 3];
    const mag = [1, 2, 3, 4, 5, 6];
    for (var attempt = 0; attempt < 80; attempt++) {
      final m1 = slopes[rng.nextInt(slopes.length)];
      var m2 = slopes[rng.nextInt(slopes.length)];
      if (m1 == m2) continue;
      late final int b1;
      late final int b2;
      late final int a1;
      late final int a2;
      if (yAxis) {
        var s1 = rng.nextBool() ? 1 : -1;
        var s2 = rng.nextBool() ? 1 : -1;
        if (wantNegB) {
          s1 = -1;
          s2 = rng.nextBool() ? -1 : 1;
        } else if (!wantNegP) {
          s1 = 1;
          s2 = 1;
        }
        b1 = mag[rng.nextInt(mag.length)] * s1;
        b2 = mag[rng.nextInt(mag.length)] * s2;
        if (b1 == b2) continue;
        final den = m1 - m2;
        if ((b2 - b1) % den != 0) continue;
        final p = (b2 - b1) ~/ den;
        final q = m1 * p + b1;
        if (p == 0) continue;
        if (wantNegP && p >= 0) continue;
        if (!wantNegP && !wantNegB && !wantFrac && p < 0) continue;
        if (wantNegB && b1 >= 0 && b2 >= 0) continue;
        a1 = m1 == 0 ? 0 : (b1 % m1 == 0 ? -b1 ~/ m1 : 99);
        a2 = m2 == 0 ? 0 : (b2 % m2 == 0 ? -b2 ~/ m2 : 99);
        if (!_inGrid(p, q, b1, b2)) continue;
        final doubled = (b1 - b2).abs() * p.abs();
        if (!_areaOk(doubled, wantFrac)) continue;
        return (m1: m1, b1: b1, m2: m2, b2: b2, p: p, q: q, a1: a1, a2: a2);
      } else {
        a1 = mag[rng.nextInt(mag.length)] * (rng.nextBool() ? 1 : -1);
        a2 = mag[rng.nextInt(mag.length)] * (rng.nextBool() ? 1 : -1);
        if (a1 == a2) continue;
        b1 = -m1 * a1;
        b2 = -m2 * a2;
        final den = m1 - m2;
        if ((b2 - b1) % den != 0) continue;
        final p = (b2 - b1) ~/ den;
        final q = m1 * p + b1;
        if (q == 0) continue;
        if (wantNegP && p >= 0) continue;
        if (!_inGrid(p, q, b1, b2)) continue;
        if (a1.abs() > 7 || a2.abs() > 7) continue;
        final doubled = (a1 - a2).abs() * q.abs();
        if (!_areaOk(doubled, wantFrac)) continue;
        return (m1: m1, b1: b1, m2: m2, b2: b2, p: p, q: q, a1: a1, a2: a2);
      }
    }
    return null;
  }

  static bool _inGrid(int p, int q, int b1, int b2) =>
      p.abs() <= 7 && q.abs() <= 7 && b1.abs() <= 7 && b2.abs() <= 7;

  static bool _areaOk(int doubled, bool wantFrac) {
    if (doubled == 0 || doubled > 60) return false;
    final isInt = doubled.isEven;
    if (wantFrac && isInt) return false;
    if (!wantFrac && !isInt) return false;
    return true;
  }

  static FunctionProblemExtras _extras(
    ({int m1, int b1, int m2, int b2, int p, int q, int a1, int a2}) s,
    bool yAxis,
  ) {
    return FunctionProblemExtras(
      kind: FunctionQuizKind.twoLineTriArea,
      graphLines: [
        GraphLineDescriptor(
          index: 1,
          slopeNumerator: s.m1,
          slopeDenominator: 1,
          yIntercept: s.b1,
        ),
        GraphLineDescriptor(
          index: 2,
          slopeNumerator: s.m2,
          slopeDenominator: 1,
          yIntercept: s.b2,
        ),
      ],
      latticePoints: [
        GridPoint(s.p, s.q),
        if (yAxis) GridPoint(0, s.b1),
        if (yAxis) GridPoint(0, s.b2),
        if (!yAxis) GridPoint(s.a1, 0),
        if (!yAxis) GridPoint(s.a2, 0),
      ],
      graphPoint1: GridPoint(s.p, s.q),
      showLatticeDots: true,
      showPointCoordinates: true,
      showGraph: true,
    );
  }

  static String _eq(int m, int b) =>
      'y=${formatLinearMx(m, 1)}${_signed(b)}';

  static String _signed(int v) {
    if (v == 0) return '';
    return v > 0 ? '+$v' : '$v';
  }

  static String _right(
    ({int m1, int b1, int m2, int b2, int p, int q, int a1, int a2}) s, {
    required bool yAxis,
    required String area,
  }) {
    if (yAxis) {
      final base = (s.b1 - s.b2).abs();
      return '교점은 (${s.p}, ${s.q})입니다. y절편은 ${s.b1}과 ${s.b2}이므로 밑변은 $base, '
          '높이는 |${s.p}|=${s.p.abs()}입니다. 넓이=½×$base×${s.p.abs()}=$area입니다.';
    }
    final base = (s.a1 - s.a2).abs();
    return '교점은 (${s.p}, ${s.q})입니다. x절편은 ${s.a1}과 ${s.a2}이므로 밑변은 $base, '
        '높이는 |${s.q}|=${s.q.abs()}입니다. 넓이=½×$base×${s.q.abs()}=$area입니다.';
  }

  static List<String>? _choices(Random rng, int doubled, int altDoubled) {
    final correct = reducedFraction(doubled, 2);
    final seen = <String>{correct};
    final wrongs = <String>[];
    void add(int num, int den) {
      if (wrongs.length >= 3) return;
      if (den == 0 || num <= 0) return;
      final eq = reducedFraction(num, den);
      if (seen.add(eq)) wrongs.add(eq);
    }

    add(doubled, 1);
    add(altDoubled, 2);
    add(doubled + 2, 2);
    add(doubled - 2, 2);
    add(doubled * 2, 2);
    add(altDoubled, 1);
    var guard = 0;
    while (wrongs.length < 3 && guard < 20) {
      guard++;
      add(doubled + 2 * (rng.nextInt(5) + 1), 2);
    }
    if (wrongs.length < 3) return null;
    final options = [correct, ...wrongs.take(3)]..shuffle(rng);
    return options;
  }
}
