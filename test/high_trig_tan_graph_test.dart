import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  test('H-GEO-18~21 generate tan graph problems', () {
    final gen = HighGeometryProblemGenerator();
    for (var n = 18; n <= 21; n++) {
      final id = 'H-GEO-${n.toString().padLeft(2, '0')}';
      final problems = gen.generate(id, 12);
      expect(problems.length, greaterThanOrEqualTo(4), reason: id);
      expect(
        problems.every((p) => p.explanation.length > 10),
        isTrue,
        reason: id,
      );
      final graphProblems = problems.where(
        (p) => p.geometryExtras?.kind == GeometryDiagramKind.trigSinGraph,
      );
      expect(graphProblems.length, greaterThanOrEqualTo(2), reason: id);
      expect(
        graphProblems.every(
          (p) => p.geometryExtras!.markedSides.first == 'trigtan',
        ),
        isTrue,
        reason: id,
      );
      for (final problem in problems) {
        final answer = int.tryParse(problem.answer);
        expect(answer, isNotNull, reason: id);
        expect(answer, inInclusiveRange(1, 5), reason: id);
      }
    }
  });

  test('MathProblemGenerator routes H-GEO-18~21', () async {
    final gen = MathProblemGenerator();
    for (var n = 18; n <= 21; n++) {
      final id = 'H-GEO-${n.toString().padLeft(2, '0')}';
      expect(gen.generate(id, 4).length, greaterThanOrEqualTo(4), reason: id);
      expect(
        (await gen.generateAsync(id, 4)).length,
        greaterThanOrEqualTo(4),
        reason: id,
      );
    }
  });

  testWidgets('tan graph diagram renders without an exception', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 280,
            child: GeometryDiagramPanel(
              extras: const GeometryDiagramExtras(
                kind: GeometryDiagramKind.trigSinGraph,
                labels: ['y = 2 tan 2(x−π/4)+1'],
                markedSides: ['trigtan', '2', '2', '0.25', '1'],
              ),
              expand: true,
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
