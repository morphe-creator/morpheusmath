import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

void main() {
  group('formatHalfOf', () {
    test('integer half', () {
      expect(formatHalfOf(40), '20');
      expect(formatHalfOf(15 * 7), '52.5');
    });

    test('does not round 52.5 to 53', () {
      expect(formatHalfOf(105), '52.5');
      expect(formatHalfOf(105), isNot('53'));
    });
  });

  group('E-QUAD-10 trapezoid area consistency', () {
    final generator = ElementaryGeometryProblemGenerator();
    final re = RegExp(
      r'윗변 (\d+)cm, 아랫변 (\d+)cm, 높이 (\d+)cm인 사다리꼴의 넓이는\?',
    );

    test('answer matches (top+bottom)×height÷2 for many samples', () {
      final problems = generator.generate('E-QUAD-10', 120);
      expect(problems, isNotEmpty);
      for (final p in problems) {
        final match = re.firstMatch(p.question);
        expect(match, isNotNull, reason: p.question);
        final top = int.parse(match!.group(1)!);
        final bottom = int.parse(match.group(2)!);
        final h = int.parse(match.group(3)!);
        final expected = formatHalfOf((top + bottom) * h);
        expect(
          p.answer,
          expected,
          reason: 'top=$top bottom=$bottom h=$h → expected $expected',
        );
        expect(p.explanation, contains(expected));
      }
    });
  });

  group('E-TRM triangle area consistency', () {
    final generator = ElementaryGeometryProblemGenerator();
    final forwardRe = RegExp(
      r'밑변 (\d+)cm, 높이 (\d+)cm인 삼각형의 넓이는\?',
    );

    test('E-TRM-05 answer matches base×height÷2', () {
      final problems = generator.generate('E-TRM-05', 80);
      for (final p in problems) {
        final match = forwardRe.firstMatch(p.question);
        if (match == null) continue;
        final base = int.parse(match.group(1)!);
        final height = int.parse(match.group(2)!);
        expect(p.answer, formatHalfOf(base * height));
      }
    });
  });
}