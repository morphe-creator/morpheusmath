import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_find_bank.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';

void main() {
  List<String> options(String question) =>
      RegExp(r'^\d+\.\s+(.+)$', multiLine: true)
          .allMatches(question)
          .map((m) => m.group(1)!.trim())
          .toList();

  test('H-DER-18 case 2: side of y=x matches every graph variant', () {
    // a=−2, b=1 고정 그래프 4종의 f(a)−a, f(b)−b
    double f(int v, double x) => switch (v) {
          0 => x * x + 2 * x + 2,
          1 => -x * x + 2 * x + 5,
          2 => x * x - 2 * x + 3,
          _ => -x * x - 2 * x + 8,
        };
    final expected = {
      0: 'A와 B 모두 y=x보다 위', // 4, 4
      1: 'A는 y=x보다 아래, B는 y=x보다 위', // −1, 5
      2: 'A와 B 모두 y=x보다 위', // 13, 1
      3: 'A와 B 모두 y=x보다 위', // 10, 4
    };
    for (var v = 0; v < 4; v++) {
      final da = f(v, -2) + 2;
      final db = f(v, 1) - 1;
      expect(HighCalculusProblemGenerator.rateSideOfLine(da, db), expected[v],
          reason: 'variant $v');
    }
    expect(HighCalculusProblemGenerator.rateSideOfLine(-1, -2),
        'A와 B 모두 y=x보다 아래');
    expect(HighCalculusProblemGenerator.rateSideOfLine(2, -3),
        'A는 y=x보다 위, B는 y=x보다 아래');

    final problems = HighCalculusProblemGenerator().generate('H-DER-18', 40);
    var checked = 0;
    for (final p in problems) {
      if (!p.question.contains('어느 쪽')) continue;
      final g = p.geometryExtras!.rateGraph!;
      final want = HighCalculusProblemGenerator.rateSideOfLine(
          g.fa - g.a, g.fb - g.b);
      final opts = options(p.question);
      expect(opts[int.parse(p.answer) - 1], want, reason: p.question);
      expect(opts.toSet(), HighCalculusProblemGenerator.rateSideOptions.toSet());
      checked++;
    }
    expect(checked, greaterThan(0));
  });

  test('H-DER-06 has only real items and correct value answers', () {
    final bank = HighCalculusDerivativeFindBank.der06;
    expect(bank.length, greaterThanOrEqualTo(40));
    final placeholder = RegExp(r'[QfgFG]\d+');
    for (final it in bank) {
      expect(placeholder.hasMatch(it.question), isFalse, reason: it.question);
      expect(placeholder.hasMatch(it.correct), isFalse, reason: it.correct);
      expect(it.id.startsWith('symbolic'), isFalse);
    }
    int p(String s) => int.parse(s.replaceAll('−', '-'));
    final quot = RegExp(
        r'f\((−?\d+)\)=(−?\d+), f′\(−?\d+\)=(−?\d+), g\(−?\d+\)=(−?\d+), g′\(−?\d+\)=(−?\d+)');
    final recip = RegExp(r'^g\((−?\d+)\)=(−?\d+), g′\(−?\d+\)=(−?\d+)');
    var values = 0;
    for (final it in bank) {
      final q = quot.firstMatch(it.question);
      if (q != null) {
        final fa = p(q.group(2)!), dfa = p(q.group(3)!);
        final ga = p(q.group(4)!), dga = p(q.group(5)!);
        final num = dfa * ga - fa * dga;
        expect(num % (ga * ga), 0);
        expect(p(it.correct), num ~/ (ga * ga), reason: it.question);
        values++;
        continue;
      }
      final r = recip.firstMatch(it.question);
      if (r != null) {
        final ga = p(r.group(2)!), dga = p(r.group(3)!);
        expect(p(it.correct), -dga ~/ (ga * ga), reason: it.question);
        values++;
      }
    }
    expect(values, greaterThanOrEqualTo(30));
    final ps = HighCalculusProblemGenerator().generate('H-DER-06', 40);
    expect(ps.length, 40);
    for (final pr in ps) {
      expect(placeholder.hasMatch(pr.question), isFalse, reason: pr.question);
    }
  });
}
