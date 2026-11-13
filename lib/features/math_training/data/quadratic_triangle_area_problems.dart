import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

/// M-FN-38: x·y절편, 꼭짓점, 함수값 점으로 만든 삼각형 넓이 문제 은행.
class QuadraticTriangleAreaProblems {
  QuadraticTriangleAreaProblems._();

  static List<MathProblem> generate(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    while (out.length < count && index < count * 40) {
      final type = index % 5;
      final problem = switch (type) {
        0 => _xyIntercepts(index ~/ 5),
        1 => _rootsVertex(index ~/ 5),
        2 => _originIntercepts(index ~/ 5),
        3 => _vertexYIntercept(index ~/ 5),
        _ => _pointOnGraph(index ~/ 5),
      };
      index++;
      if (problem != null && seen.add(problem.question)) {
        out.add(problem);
      }
    }
    // 부족하면 앞에서 순환
    if (out.isEmpty) return const [];
    while (out.length < count) {
      out.add(out[out.length % out.length]);
    }
    return out.take(count).toList();
  }

  static double _triangleArea3(
    int x1,
    int y1,
    int x2,
    int y2,
    int x3,
    int y3,
  ) {
    final s = (x1 * (y2 - y3) + x2 * (y3 - y1) + x3 * (y1 - y2)).abs();
    return s / 2.0;
  }

  static String _formatAreaAnswer(double area) {
    final doubled = area * 2;
    if ((doubled - doubled.round()).abs() < 1e-9) {
      final n = doubled.round();
      if (n % 2 == 0) return '${n ~/ 2}';
      return reducedFraction(n, 2);
    }
    return area.toString();
  }

  static List<String> _areaMcOptions(String correct) {
    final pool = <String>{correct};
    final asInt = int.tryParse(correct);
    if (asInt != null) {
      for (final d in [
        asInt * 2,
        asInt + 1,
        asInt - 1,
        asInt + 2,
        (asInt / 2).round(),
        asInt + 3,
        asInt * 2 + 1,
      ]) {
        if (d > 0 && d != asInt) pool.add('$d');
        if (pool.length >= 4) break;
      }
    } else {
      pool.addAll(['1', '2', '3', '4', '5', '6', '8', '12']);
    }
    var k = 1;
    while (pool.length < 4) {
      pool.add('${10 + k}');
      k++;
    }
    final list = pool.take(4).toList()..remove(correct);
    return [correct, ...list.take(3)];
  }

  static String _signedShift(int value) {
    if (value == 0) return '';
    return value > 0 ? '+$value' : '$value';
  }

  static String _signedConstant(int value) {
    if (value == 0) return '';
    return value > 0 ? '+$value' : '$value';
  }

  static String _formatRootEquation(int a, int r1, int r2) {
    final aPart = switch (a) {
      1 => '',
      -1 => '-',
      _ => '$a',
    };
    return 'y=$aPart(x${_signedShift(-r1)})(x${_signedShift(-r2)})';
  }

  static String _formatVertexEquation(int a, int p, int q) {
    final aPart = switch (a) {
      1 => '',
      -1 => '-',
      _ => '$a',
    };
    final xPart = p == 0 ? 'x²' : '(x${_signedShift(-p)})²';
    return 'y=$aPart$xPart${_signedConstant(q)}';
  }

  static String _formatAx2C(int a, int c) {
    final aPart = a == 1
        ? 'x²'
        : a == -1
            ? '-x²'
            : '${a}x²';
    return 'y=$aPart${_signedConstant(c)}';
  }

  static MathProblem _mc({
    required String question,
    required List<String> options,
    required String explanation,
    FunctionProblemExtras? extras,
  }) {
    final unique = <String>[];
    for (final o in options) {
      if (!unique.contains(o)) unique.add(o);
    }
    final correct = options.first;
    if (!unique.contains(correct)) unique.insert(0, correct);
    final finalOpts = unique.take(4).toList();
    // ensure 4
    var k = 1;
    while (finalOpts.length < 4) {
      final cand = '${20 + k}';
      if (!finalOpts.contains(cand)) finalOpts.add(cand);
      k++;
    }
    final answer = finalOpts.indexOf(correct) + 1;
    final stem = StringBuffer()..writeln(question);
    for (var i = 0; i < finalOpts.length; i++) {
      stem.writeln('${i + 1}. ${finalOpts[i]}');
    }
    return MathProblem(
      question: stem.toString().trim(),
      answer: '${answer > 0 ? answer : 1}',
      explanation: explanation,
      functionExtras: extras,
    );
  }

  /// ① 두 x절편 + y절편
  static MathProblem? _xyIntercepts(int index) {
    const cases = <(int, int, int)>[
      (1, -2, 4),
      (1, -3, 3),
      (1, -1, 5),
      (1, -4, 2),
      (2, -1, 3),
      (-1, -2, 4),
      (-1, -3, 1),
      (1, 1, 5),
      (1, -5, -1),
      (2, -2, 2),
      (-2, -1, 4),
      (1, -2, 6),
    ];
    final (a, r1, r2) = cases[index % cases.length];
    if (r1 == r2) return null;
    final y0 = a * r1 * r2;
    final base = (r2 - r1).abs();
    final height = y0.abs();
    if (base == 0 || height == 0) return null;
    final area = base * height / 2.0;
    if (area < 1 || area > 80) return null;
    final answer = _formatAreaAnswer(area);
    final eq = _formatRootEquation(a, r1, r2);
    final b = -a * (r1 + r2);
    final c = y0;
    return _mc(
      question:
          '이차함수 $eq 의 그래프가 x축과 만나는 두 점과 y축과 만나는 점을 꼭짓점으로 하는 삼각형의 넓이는?',
      options: _areaMcOptions(answer),
      explanation:
          '【원리】 x절편 ($r1,0), ($r2,0), y절편 (0,$y0).\n'
          'x축 위 밑변 길이 = |$r2−$r1|=$base,\n'
          '높이 = |y절편|=$height\n'
          '넓이 = ½ × $base × $height = $answer\n\n'
          '【검산】 신발끈: ½|$r1(0−$y0)+$r2($y0−0)+0(0−0)| = $answer',
      extras: FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticGraphChoice,
        parabolas: [
          ParabolaDescriptor(
            index: 1,
            aNumerator: a,
            aDenominator: 1,
            b: b,
            c: c,
            showVertex: true,
          ),
        ],
        graphPoint1: GridPoint(r1, 0),
        graphPoint2: GridPoint(r2, 0),
        latticePoints: [GridPoint(0, y0)],
        showLatticeDots: true,
        showPointCoordinates: true,
      ),
    );
  }

  /// ② 두 x절편 + 꼭짓점
  static MathProblem? _rootsVertex(int index) {
    const cases = <(int, int, int)>[
      (0, 2, -4),
      (1, 2, -4),
      (0, 3, -3),
      (2, 2, 4),
      (-1, 2, -2),
      (0, 1, -4),
      (1, 1, -3),
      (0, 2, 4),
      (3, 2, -2),
      (-2, 3, -3),
      (1, 3, 3),
      (0, 4, -4),
    ];
    final (p, d, q) = cases[index % cases.length];
    if (d <= 0 || q == 0) return null;
    final r1 = p - d;
    final r2 = p + d;
    final aNum = -q;
    final aDen = d * d;
    final g = aNum.gcd(aDen);
    final a = aNum ~/ g;
    if (aDen ~/ g != 1) return null;
    final base = (r2 - r1).abs();
    final height = q.abs();
    final area = base * height / 2.0;
    if (area < 1 || area > 80) return null;
    final answer = _formatAreaAnswer(area);
    final eq = _formatVertexEquation(a, p, q);
    final bCoef = -2 * a * p;
    final cCoef = a * p * p + q;
    return _mc(
      question:
          '이차함수 $eq 의 그래프가 x축과 만나는 두 점과 꼭짓점을 꼭짓점으로 하는 삼각형의 넓이는?',
      options: _areaMcOptions(answer),
      explanation:
          '【원리】 x절편 ($r1,0), ($r2,0), 꼭짓점 ($p,$q).\n'
          '밑변 = |$r2−$r1|=$base (x축),\n'
          '높이 = |꼭짓점 y|=$height\n'
          '넓이 = ½ × $base × $height = $answer',
      extras: FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticGraphChoice,
        parabolas: [
          ParabolaDescriptor(
            index: 1,
            aNumerator: a,
            aDenominator: 1,
            b: bCoef,
            c: cCoef,
            showVertex: true,
          ),
        ],
        graphPoint1: GridPoint(r1, 0),
        graphPoint2: GridPoint(r2, 0),
        showPointCoordinates: true,
      ),
    );
  }

  /// ③ 원점 · x절편 · y절편
  static MathProblem? _originIntercepts(int index) {
    const cases = <(int, int, int)>[
      (1, 4, -2),
      (1, 3, -1),
      (1, 5, -1),
      (1, 2, -4),
      (2, 2, -1),
      (-1, 3, 1),
      (-1, 4, 2),
      (1, -3, 2),
      (1, -4, 1),
      (2, 3, -1),
      (-2, 2, 1),
      (1, 6, -2),
    ];
    final (a, r, r2) = cases[index % cases.length];
    if (r == 0 || r2 == 0) return null;
    final y0 = a * r * r2;
    if (y0 == 0) return null;
    final area = r.abs() * y0.abs() / 2.0;
    if (area < 1 || area > 80) return null;
    final answer = _formatAreaAnswer(area);
    final eq = _formatRootEquation(a, r, r2);
    final b = -a * (r + r2);
    return _mc(
      question:
          '이차함수 $eq 의 그래프에서 원점 O(0,0), x절편 중 한 점 A($r,0), y절편 B(0,$y0)를 꼭짓점으로 하는 삼각형 OAB의 넓이는?',
      options: _areaMcOptions(answer),
      explanation:
          '【원리】 직각삼각형 OAB (∠AOB=90° 축 위).\n'
          'OA=$r (절댓값 ${r.abs()}), OB=$y0 (절댓값 ${y0.abs()})\n'
          '넓이 = ½ × ${r.abs()} × ${y0.abs()} = $answer\n\n'
          '※ 다른 x절편 ($r2,0)은 이 삼각형에 쓰이지 않습니다.',
      extras: FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticGraphChoice,
        parabolas: [
          ParabolaDescriptor(
            index: 1,
            aNumerator: a,
            aDenominator: 1,
            b: b,
            c: y0,
            showVertex: true,
          ),
        ],
        graphPoint1: GridPoint(r, 0),
        graphPoint2: GridPoint(0, y0),
        latticePoints: const [GridPoint(0, 0)],
        showLatticeDots: true,
        showPointCoordinates: true,
      ),
    );
  }

  /// ④ 꼭짓점 + y절편 + 수선발
  static MathProblem? _vertexYIntercept(int index) {
    const cases = <(int, int, int)>[
      (1, 2, -3),
      (1, 3, -1),
      (1, -2, -2),
      (-1, 2, 3),
      (1, 2, 1),
      (2, 1, -2),
      (-1, 3, 2),
      (1, -3, -3),
      (1, 4, -2),
      (-2, 1, 2),
      (1, -1, -4),
      (2, -2, -1),
    ];
    final (a, p, q) = cases[index % cases.length];
    if (p == 0 || q == 0) return null;
    final y0 = a * p * p + q;
    final area = p.abs() * q.abs() / 2.0;
    if (area < 1 || area > 60) return null;
    final areaCheck = _triangleArea3(p, q, p, 0, 0, y0);
    if ((areaCheck - area).abs() > 1e-6) return null;
    final answer = _formatAreaAnswer(area);
    final eq = _formatVertexEquation(a, p, q);
    final bCoef = -2 * a * p;
    return _mc(
      question:
          '이차함수 $eq 의 꼭짓점 V($p,$q), y절편 B(0,$y0), '
          '꼭짓점에서 x축에 내린 수선의 발 F($p,0)를 꼭짓점으로 하는 삼각형 VBF의 넓이는?',
      options: _areaMcOptions(answer),
      explanation:
          '【원리】 V($p,$q), F($p,0)는 세로 변 길이 |q|=${q.abs()}.\n'
          'F와 y축 방향: 밑변에 해당하는 가로는 |p|=${p.abs()}.\n'
          '넓이 = ½ × ${p.abs()} × ${q.abs()} = $answer\n\n'
          '(신발끈으로 V,F,B 계산해도 동일)',
      extras: FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticGraphChoice,
        parabolas: [
          ParabolaDescriptor(
            index: 1,
            aNumerator: a,
            aDenominator: 1,
            b: bCoef,
            c: y0,
            showVertex: true,
          ),
        ],
        graphPoint1: GridPoint(p, 0),
        graphPoint2: GridPoint(0, y0),
        showPointCoordinates: true,
      ),
    );
  }

  /// ⑤ 원점·(t,0)·P(t,f(t))
  static MathProblem? _pointOnGraph(int index) {
    const cases = <(int, int, int)>[
      (1, 0, 3),
      (1, 0, 2),
      (1, -1, 2),
      (1, -4, 3),
      (-1, 4, 1),
      (-1, 9, 2),
      (1, 0, 4),
      (2, 0, 2),
      (1, 2, 2),
      (-1, 5, 1),
      (1, -3, 2),
      (1, 0, 1),
    ];
    final (a, c, t) = cases[index % cases.length];
    if (t == 0) return null;
    final yt = a * t * t + c;
    if (yt == 0) return null;
    final area = t.abs() * yt.abs() / 2.0;
    if (area <= 0 || area > 80) return null;
    final answer = _formatAreaAnswer(area);
    final eq = _formatAx2C(a, c);
    return _mc(
      question:
          '이차함수 $eq 위에서 x=$t 인 점을 P, x축 위 점 A($t,0), 원점 O라 할 때 '
          '삼각형 OAP의 넓이는?',
      options: _areaMcOptions(answer),
      explanation:
          '【원리】 P($t,$yt), A($t,0), O(0,0).\n'
          'OA=$t, AP=|$yt| 인 직각삼각형 (∠A=90°).\n'
          '넓이 = ½ × ${t.abs()} × ${yt.abs()} = $answer\n\n'
          'P의 y좌표 = f($t)=$a·$t²${_signedConstant(c)}=$yt',
      extras: FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticGraphChoice,
        parabolas: [
          ParabolaDescriptor(
            index: 1,
            aNumerator: a,
            aDenominator: 1,
            b: 0,
            c: c,
            showVertex: true,
          ),
        ],
        graphPoint1: GridPoint(t, yt),
        graphPoint2: GridPoint(t, 0),
        latticePoints: const [GridPoint(0, 0)],
        showLatticeDots: true,
        showPointCoordinates: true,
      ),
    );
  }
}
