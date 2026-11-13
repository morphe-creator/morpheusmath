import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';

void main() {
  group('H-GEO-28 internal division basic pool', () {
    test('every answer matches exact formula without rounding', () {
      final gen = HighGeometryProblemGenerator(random: null);
      final problems = gen.generate('H-GEO-28', 40);
      expect(problems, isNotEmpty);
      expect(problems.length, greaterThanOrEqualTo(20));

      final re = RegExp(
        r'A\((-?\d+),\s*(-?\d+)\),\s*B\((-?\d+),\s*(-?\d+)\)를\s*'
        r'(\d+):(\d+)로 내분하는 점 P의 (x|y)좌표',
      );

      for (final p in problems) {
        final m = re.firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final ax = int.parse(m!.group(1)!);
        final ay = int.parse(m.group(2)!);
        final bx = int.parse(m.group(3)!);
        final by = int.parse(m.group(4)!);
        final mr = int.parse(m.group(5)!);
        final nr = int.parse(m.group(6)!);
        final askX = m.group(7) == 'x';
        final den = mr + nr;
        final nx = nr * ax + mr * bx;
        final ny = nr * ay + mr * by;
        expect(nx % den, 0, reason: 'x not exact: ${p.question}');
        expect(ny % den, 0, reason: 'y not exact: ${p.question}');
        final px = nx ~/ den;
        final py = ny ~/ den;
        final expected = askX ? '$px' : '$py';
        expect(p.answer, expected, reason: p.question);
      }
    });
  });
}
