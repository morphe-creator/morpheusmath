import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  group('H-GEO-34/35 centroid MC', () {
    test('basic pool is multiple choice with full coordinates', () {
      final gen = HighGeometryProblemGenerator(random: Random(1));
      final problems = gen.generate('H-GEO-34', 12);
      expect(problems.length, 12);

      final re = RegExp(
        r'A\((-?\d+),\s*(-?\d+)\),\s*B\((-?\d+),\s*(-?\d+)\),\s*C\((-?\d+),\s*(-?\d+)\)',
      );
      final optRe = RegExp(r'^(\d+)\.\s*\((-?\d+),\s*(-?\d+)\)\s*$', multiLine: true);

      for (final p in problems) {
        expect(p.answer, anyOf('1', '2', '3', '4'));
        final m = re.firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final ax = int.parse(m!.group(1)!);
        final ay = int.parse(m.group(2)!);
        final bx = int.parse(m.group(3)!);
        final by = int.parse(m.group(4)!);
        final cx = int.parse(m.group(5)!);
        final cy = int.parse(m.group(6)!);
        final gx = (ax + bx + cx) ~/ 3;
        final gy = (ay + by + cy) ~/ 3;
        expect((ax + bx + cx) % 3, 0);
        expect((ay + by + cy) % 3, 0);

        final opts = optRe.allMatches(p.question).toList();
        expect(opts.length, 4, reason: p.question);
        final correct = '(${gx}, ${gy})';
        final ansIdx = int.parse(p.answer);
        final chosen = '(${opts[ansIdx - 1].group(2)}, ${opts[ansIdx - 1].group(3)})';
        expect(chosen, correct);

        expect(p.geometryExtras?.kind, GeometryDiagramKind.coordinateDivision);
        final coords = p.geometryExtras!.markedSides;
        expect(coords.length, 8);
        expect(coords[6], '$gx');
        expect(coords[7], '$gy');
      }
    });

    test('app pool also MC full coordinates', () {
      final gen = HighGeometryProblemGenerator(random: Random(2));
      final problems = gen.generate('H-GEO-35', 8);
      expect(problems, isNotEmpty);
      for (final p in problems) {
        expect(p.answer, anyOf('1', '2', '3', '4'));
        expect(p.question.contains('1.'), isTrue);
      }
    });
  });
}
