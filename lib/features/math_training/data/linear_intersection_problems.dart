import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// M-FN-35: 두 직선의 교점 = 연립방정식의 해.
class LinearIntersectionProblems {
  LinearIntersectionProblems._();

  static List<MathProblem> generate(int count, {String? typeId}) {
    final rng = Random(
      'M-FN-35'.codeUnits.fold(0, (a, b) => a + b) ^ 0xf35,
    );
    final types = typeId == null
        ? const [
            'equal',
            'neg',
            'system',
            'parallel',
            'same',
            'check',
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
    switch (typeId) {
      case 'parallel':
        return _parallel(rng);
      case 'same':
        return _sameLine(rng);
      default:
        return _intersect(rng, typeId);
    }
  }

  static MathProblem? _intersect(Random rng, String typeId) {
    final line = _pickMeet(rng, wantNeg: typeId == 'neg');
    if (line == null) return null;
    final m1 = line.m1;
    final b1 = line.b1;
    final m2 = line.m2;
    final b2 = line.b2;
    final x = line.x;
    final y = line.y;
    final eq1 = _eq(m1, b1);
    final eq2 = _eq(m2, b2);
    final correct = '($x, $y)';
    final options = _pointChoices(rng, x, y);
    if (options == null) return null;
    final idx = options.indexOf(correct) + 1;
    if (idx < 1) return null;
    final stem = switch (typeId) {
      'system' => '두 직선 $eq1, $eq2의 교점(연립방정식의 해)은?',
      'check' => '두 직선 $eq1, $eq2의 교점으로 옳은 것은?',
      _ => '두 직선 $eq1, $eq2의 교점은?',
    };
    final q = StringBuffer('$stem\n(답: 번호 1~4)');
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }
    final right = switch (typeId) {
      'check' =>
        '교점에서 $eq1과 $eq2의 y가 같으므로 x=$x, y=$y입니다. '
            '$correct을 두 식에 넣으면 모두 성립합니다.',
      'system' =>
        '그래프의 교점과 연립방정식의 해는 같습니다. $eq1, $eq2를 연립하면 x=$x, y=$y이므로 교점은 $correct입니다.',
      _ =>
        '교점에서 두 y가 같으므로 $eq1의 오른쪽과 $eq2의 오른쪽을 같게 둡니다. '
            '정리하면 x=$x이고, 한 식에 넣으면 y=$y이므로 교점은 $correct입니다.',
    };
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula: '교점에서는 y₁=y₂. 두 식의 오른쪽을 같게 두어 x를 구하고, 한 식에 넣어 y를 구한다',
        steps: const [
          '두 식을 같게 놓는다',
          'x를 구한다',
          '한 식에 넣어 y를 구한다',
          '두 식에 모두 대입해 검산한다',
        ],
        solutionSteps: '정답: $idx. $correct\n$right',
        tips: const [
          '교점은 두 식을 동시에 만족하는 하나의 (x, y)입니다.',
          '구한 좌표를 두 식에 모두 넣어 같은 y가 나오는지 확인합니다.',
        ],
      ),
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.lineIntersection,
        graphLines: [
          GraphLineDescriptor(
            index: 1,
            slopeNumerator: m1,
            slopeDenominator: 1,
            yIntercept: b1,
          ),
          GraphLineDescriptor(
            index: 2,
            slopeNumerator: m2,
            slopeDenominator: 1,
            yIntercept: b2,
          ),
        ],
        latticePoints: [GridPoint(x, y)],
        graphPoint1: GridPoint(x, y),
        showLatticeDots: true,
        showPointCoordinates: true,
        showGraph: true,
      ),
    );
  }

  static MathProblem _parallel(Random rng) {
    final m = (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
    var b1 = 1 + rng.nextInt(5);
    var b2 = 1 + rng.nextInt(5);
    if (b2 == b1) b2 = b1 + 2;
    final correct = '${_eq(m, b1)}, ${_eq(m, b2)}';
    final others = <String>[
      '${_eq(m, b1)}, ${_eq(-m, b1 + 1)}',
      '${_eq(m + 1, b1)}, ${_eq(m - 1, b2)}',
      '${_eq(1, 0)}, ${_eq(-2, 3)}',
    ];
    final options = [correct, ...others]..shuffle(rng);
    final idx = options.indexOf(correct) + 1;
    final q = StringBuffer('다음 중 서로 만나지 않는 두 직선은?\n(답: 번호 1~4)');
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula: '기울기가 같고 y절편이 다르면 평행 → 교점 없음',
        steps: const [
          '각 쌍의 기울기를 비교한다',
          '기울기가 같으면 y절편을 본다',
          'y절편이 다르면 평행이다',
        ],
        solutionSteps:
            '정답: $idx\n$correct는 기울기가 모두 ${formatFunctionSlope(m, 1)}이고 y절편이 다르므로 평행합니다. 따라서 교점이 없습니다.',
        tips: const [
          '기울기가 다르면 한 점에서 만납니다.',
          '기울기와 y절편이 모두 같으면 같은 직선입니다.',
        ],
      ),
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.lineIntersection,
        graphLines: [
          GraphLineDescriptor(
            index: 1,
            slopeNumerator: m,
            slopeDenominator: 1,
            yIntercept: b1,
          ),
          GraphLineDescriptor(
            index: 2,
            slopeNumerator: m,
            slopeDenominator: 1,
            yIntercept: b2,
          ),
        ],
        showGraph: true,
      ),
    );
  }

  static MathProblem _sameLine(Random rng) {
    final m = (1 + rng.nextInt(3)) * (rng.nextBool() ? 1 : -1);
    final b = (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
    final eq = _eq(m, b);
    final doubled = _doubledEq(m, b);
    final correct = '$eq, $doubled';
    final others = <String>[
      '$eq, ${_eq(m, b + (b > 0 ? 2 : -2))}',
      '${_eq(m, b)}, ${_eq(-m, b)}',
      '${_eq(m + 1, 1)}, ${_eq(m - 1, -1)}',
    ];
    final options = [correct, ...others]..shuffle(rng);
    final idx = options.indexOf(correct) + 1;
    final q = StringBuffer(
      '다음 중 같은 직선이어서 공통점이 무수히 많은 것은?\n(답: 번호 1~4)',
    );
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula: '기울기와 y절편이 모두 같으면 같은 직선 → 공통점이 무수히 많다',
        steps: const [
          '두 식을 y=mx+b로 정리한다',
          '기울기와 y절편을 비교한다',
          '둘 다 같으면 같은 직선이다',
        ],
        solutionSteps:
            '정답: $idx\n$doubled를 정리하면 $eq와 같습니다. 기울기와 y절편이 모두 같으므로 같은 직선입니다.',
        tips: const [
          '평행은 기울기만 같고 y절편이 다른 경우입니다.',
        ],
      ),
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.lineIntersection,
        graphLines: [
          GraphLineDescriptor(
            index: 1,
            slopeNumerator: m,
            slopeDenominator: 1,
            yIntercept: b,
          ),
        ],
        showGraph: true,
      ),
    );
  }

  static ({int m1, int b1, int m2, int b2, int x, int y})? _pickMeet(
    Random rng, {
    required bool wantNeg,
  }) {
    for (var attempt = 0; attempt < 60; attempt++) {
      final m1 = (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
      var m2 = (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
      if (m2 == m1) m2 = m1 + (m1 > 0 ? -1 : 1);
      if (m2 == 0 || m1 == m2) continue;
      final b1 = rng.nextInt(9) - 4;
      final b2 = rng.nextInt(9) - 4;
      final den = m1 - m2;
      final num = b2 - b1;
      if (den == 0 || num % den != 0) continue;
      final x = num ~/ den;
      final y = m1 * x + b1;
      if (x.abs() > 6 || y.abs() > 6) continue;
      if (wantNeg && x >= 0 && y >= 0) continue;
      if (!wantNeg && rng.nextBool() && (x < 0 || y < 0)) continue;
      return (m1: m1, b1: b1, m2: m2, b2: b2, x: x, y: y);
    }
    return null;
  }

  static List<String>? _pointChoices(Random rng, int x, int y) {
    final correct = '($x, $y)';
    final seen = <String>{correct};
    final wrongs = <String>[];
    void add(int xx, int yy) {
      if (wrongs.length >= 3) return;
      final s = '($xx, $yy)';
      if (seen.add(s)) wrongs.add(s);
    }

    add(x + 1, y);
    add(x, y + 1);
    add(x - 1, y - 1);
    add(y, x);
    add(x + 2, y - 1);
    var guard = 0;
    while (wrongs.length < 3 && guard < 20) {
      guard++;
      add(x + rng.nextInt(5) - 2, y + rng.nextInt(5) - 2);
    }
    if (wrongs.length < 3) return null;
    final options = [correct, ...wrongs.take(3)]..shuffle(rng);
    return options;
  }

  static String _eq(int m, int b) =>
      'y=${formatLinearMx(m, 1)}${_signed(b)}';

  static String _doubledEq(int m, int b) {
    final mx = 2 * m;
    final bb = 2 * b;
    final right = '${mx}x${_signed(bb)}';
    return '2y=$right';
  }

  static String _signed(int v) {
    if (v == 0) return '';
    return v > 0 ? '+$v' : '$v';
  }
}
