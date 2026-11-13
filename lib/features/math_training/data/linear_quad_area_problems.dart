import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

/// M-FN-39: 두 직선과 두 축이 만드는 사각형 O-A-P-B 넓이.
class LinearQuadAreaProblems {
  LinearQuadAreaProblems._();

  static List<MathProblem> generate(int count, {String? typeId}) {
    final rng = Random(
      'M-FN-39'.codeUnits.fold(0, (a, b) => a + b) ^ 0xf39,
    );
    final types = typeId == null
        ? const [
            'vertices',
            'equations',
            'abs',
            'frac',
            'triangles',
            'intercepts',
            'boundary',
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
    if (typeId == 'boundary') return _boundary(rng);
    final pts = _pick(rng, typeId);
    if (pts == null) return null;
    final a = pts.a;
    final b = pts.b;
    final p = pts.p;
    final q = pts.q;
    final doubled = a.abs() * q.abs() + b.abs() * p.abs();
    if (doubled == 0) return null;
    final area = reducedFraction(doubled, 2);
    final isInt = doubled % 2 == 0;
    final oap = reducedFraction(a.abs() * q.abs(), 2);
    final opb = reducedFraction(b.abs() * p.abs(), 2);
    final useMc = !isInt || typeId == 'frac';
    if (typeId == 'frac' && isInt) return null;
    final extras = _extras(a, b, p, q);
    final right = _right(
      typeId: typeId,
      a: a,
      b: b,
      p: p,
      q: q,
      oap: oap,
      opb: opb,
      area: area,
    );
    const formula =
        '사각형 OAPB 넓이 = △OAP + △OPB. △OAP=½|x절편|·|P의 y|, △OPB=½|y절편|·|P의 x|';
    const steps = [
      '네 꼭짓점 O, A, P, B를 확인한다',
      '교점 P와 경계가 되는 절편 A, B를 구한다',
      '대각선 OP로 두 삼각형을 나눈다',
      '½×밑변×높이를 더하고 절댓값을 쓴다',
    ];
    const tips = [
      '모든 절편이 꼭짓점은 아닙니다. 닫힌 영역의 경계만 씁니다.',
      '길이는 절댓값입니다. 좌표가 음수여도 넓이는 양수입니다.',
      '새 공식을 외우지 않고 삼각형 두 개로 나눕니다.',
    ];

    if (!useMc) {
      final stem = switch (typeId) {
        'equations' || 'intercepts' =>
          '직선 ℓ₁: ${_eqThroughAP(a, p, q)}, ℓ₂: ${_eqThroughBP(b, p, q)}이 만납니다. '
              'ℓ₁의 x절편 A, ℓ₂의 y절편 B, 원점 O, 교점 P가 만드는 사각형 OAPB의 넓이를 구하세요.\n(정수)',
        'abs' =>
          'O=(0, 0), A=($a, 0), B=(0, $b), P=($p, $q)인 사각형 OAPB의 넓이를 구하세요.\n(정수 · 길이는 절댓값)',
        'triangles' =>
          '원점 O, A=($a, 0), B=(0, $b), 교점 P=($p, $q)로 이루어진 사각형 OAPB의 넓이를 구하세요.\n'
              '(대각선 OP로 두 삼각형을 나눠 더하세요. 정수)',
        _ =>
          '원점 O, A=($a, 0), B=(0, $b), 두 직선의 교점 P=($p, $q)로 이루어진 사각형 OAPB의 넓이를 구하세요.\n(정수)',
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
      'equations' || 'intercepts' =>
        '직선 ℓ₁: ${_eqThroughAP(a, p, q)}, ℓ₂: ${_eqThroughBP(b, p, q)}이 만납니다. '
            'ℓ₁의 x절편 A, ℓ₂의 y절편 B, 원점 O, 교점 P가 만드는 사각형 OAPB의 넓이는?',
      _ =>
        'O=(0, 0), A=($a, 0), B=(0, $b), P=($p, $q)인 사각형 OAPB의 넓이는?',
    };
    final qbuf = StringBuffer('$stem\n(답: 번호 1~4)');
    for (var i = 0; i < options.length; i++) {
      qbuf.write('\n${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: qbuf.toString(),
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

  static MathProblem _boundary(Random rng) {
    final options = [
      '사각형 경계를 이루는 네 꼭짓점',
      '두 직선의 기울기 절댓값',
      '두 직선의 식을 곱한 값',
      '원점에서 가장 먼 점',
    ]..shuffle(rng);
    final idx = options.indexOf('사각형 경계를 이루는 네 꼭짓점') + 1;
    final q = StringBuffer(
      '두 직선과 두 축으로 둘러싸인 사각형의 넓이를 구할 때 가장 먼저 확인할 것은?\n(답: 번호 1~4)',
    );
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula: '계산 전에 닫힌 영역 O-A-P-B의 네 꼭짓점을 확인한다',
        steps: const [
          '음영 또는 테두리로 지정된 영역을 본다',
          '원점 O, x절편 A, 교점 P, y절편 B를 표시한다',
          '경계가 아닌 절편은 쓰지 않는다',
          '그다음 두 삼각형 넓이를 더한다',
        ],
        solutionSteps:
            '정답: $idx\n각 직선에는 여러 축 교점이 있을 수 있으므로, 실제 닫힌 영역의 경계를 이루는 O, A, P, B를 먼저 확인해야 합니다.',
        tips: const [
          '모든 절편이 사각형의 꼭짓점이 되는 것은 아닙니다.',
        ],
      ),
      functionExtras: const FunctionProblemExtras(
        kind: FunctionQuizKind.twoLineQuadArea,
        showGraph: false,
      ),
    );
  }

  static ({int a, int b, int p, int q})? _pick(Random rng, String typeId) {
    const mag = [2, 3, 4, 5, 6];
    for (var attempt = 0; attempt < 80; attempt++) {
      final neg = typeId == 'abs' || rng.nextInt(5) == 0;
      final sx = neg && rng.nextBool() ? -1 : 1;
      final sy = neg && rng.nextBool() ? -1 : 1;
      final a = mag[rng.nextInt(mag.length)] * sx;
      final b = mag[rng.nextInt(mag.length)] * sy;
      var p = (1 + rng.nextInt(5)) * sx;
      var q = (1 + rng.nextInt(6)) * sy;
      if (p == a) p = (p.abs() == 6 ? 3 : p + sx);
      if (p == 0 || q == 0) continue;
      if (p.abs() > 7 || q.abs() > 7 || a.abs() > 7 || b.abs() > 7) continue;
      if (p == a) continue; // 세로선 제외
      final doubled = a.abs() * q.abs() + b.abs() * p.abs();
      if (doubled == 0 || doubled > 80) continue;
      final isInt = doubled.isEven;
      if (typeId == 'frac' && isInt) continue;
      if (typeId == 'abs' && a > 0 && b > 0 && p > 0 && q > 0) continue;
      final yInt1Num = -a * q;
      if (yInt1Num % (p - a) != 0) continue;
      final yInt1 = yInt1Num ~/ (p - a);
      if (yInt1.abs() > 8) continue;
      return (a: a, b: b, p: p, q: q);
    }
    return null;
  }

  static FunctionProblemExtras _extras(int a, int b, int p, int q) {
    final dx1 = p - a;
    final g1 = q.abs().gcd(dx1.abs());
    var n1 = q ~/ g1;
    var d1 = dx1 ~/ g1;
    if (d1 < 0) {
      n1 = -n1;
      d1 = -d1;
    }
    final y1 = (-a * q) ~/ dx1;
    final dy2 = q - b;
    final g2 = dy2.abs().gcd(p.abs());
    var n2 = dy2 ~/ g2;
    var d2 = p ~/ g2;
    if (d2 < 0) {
      n2 = -n2;
      d2 = -d2;
    }
    return FunctionProblemExtras(
      kind: FunctionQuizKind.twoLineQuadArea,
      graphLines: [
        GraphLineDescriptor(
          index: 1,
          slopeNumerator: n1,
          slopeDenominator: d1,
          yIntercept: y1,
        ),
        GraphLineDescriptor(
          index: 2,
          slopeNumerator: n2,
          slopeDenominator: d2,
          yIntercept: b,
        ),
      ],
      latticePoints: [
        const GridPoint(0, 0),
        GridPoint(a, 0),
        GridPoint(p, q),
        GridPoint(0, b),
      ],
      hintPoint1: GridPoint(a, 0),
      hintPoint2: GridPoint(0, b),
      graphPoint1: GridPoint(p, q),
      showLatticeDots: true,
      showPointCoordinates: true,
      showGraph: true,
      xIntercept: a,
      yIntercept: b,
    );
  }

  static String _eqThroughAP(int a, int p, int q) {
    final dx = p - a;
    final n = q;
    final d = dx;
    final g = n.abs().gcd(d.abs());
    var nn = n ~/ g;
    var dd = d ~/ g;
    if (dd < 0) {
      nn = -nn;
      dd = -dd;
    }
    final y0 = (-a * q) ~/ dx;
    return 'y=${formatLinearMx(nn, dd)}${_signed(y0)}';
  }

  static String _eqThroughBP(int b, int p, int q) {
    final n = q - b;
    final d = p;
    final g = n.abs().gcd(d.abs());
    var nn = n ~/ g;
    var dd = d ~/ g;
    if (dd < 0) {
      nn = -nn;
      dd = -dd;
    }
    if (nn == 0) return 'y=$b';
    return 'y=${formatLinearMx(nn, dd)}${_signed(b)}';
  }

  static String _signed(int v) {
    if (v == 0) return '';
    return v > 0 ? '+$v' : '$v';
  }

  static String _right({
    required String typeId,
    required int a,
    required int b,
    required int p,
    required int q,
    required String oap,
    required String opb,
    required String area,
  }) {
    final absNote = (a < 0 || b < 0 || p < 0 || q < 0)
        ? '좌표가 음수여도 길이는 절댓값을 씁니다. '
        : '';
    switch (typeId) {
      case 'equations':
      case 'intercepts':
        return '교점 P=($p, $q)입니다. ℓ₁의 x절편 A=($a, 0), ℓ₂의 y절편 B=(0, $b)입니다. '
            '△OAP 넓이=$oap, △OPB 넓이=$opb이므로 전체는 $area입니다.';
      default:
        return '${absNote}△OAP 넓이는 ½×${a.abs()}×${q.abs()}=$oap입니다. '
            '△OPB 넓이는 ½×${b.abs()}×${p.abs()}=$opb입니다. 전체 넓이는 $area입니다.';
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

    add(doubled - 2, 2);
    add(doubled + 2, 2);
    add(doubled + 4, 2);
    add(doubled - 4, 2);
    add(doubled, 1);
    add(doubled * 2, 2);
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
