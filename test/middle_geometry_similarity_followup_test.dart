import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  test('M-GEO-49 원주각 유형이 한 유형에 몰리지 않는다', () {
    for (var seed = 1; seed <= 5; seed++) {
      final problems = MiddleGeometryProblemGenerator(random: Random(seed))
          .generate('M-GEO-49', 80);
      expect(problems, hasLength(80));
      final counts = <String, int>{};
      for (final problem in problems) {
        final type = switch (true) {
          _ when problem.question.startsWith('같은 호를 보는 원주각이') => '중심각 계산',
          _ when problem.question.startsWith('같은 호를 보는 중심각이') => '원주각 계산',
          _ when problem.question.startsWith('지름 ') => '지름의 원주각',
          _ when problem.question.startsWith('원에 내접한') => '지름의 원주각',
          _ when problem.question.startsWith('원에서 지름') => '지름의 원주각',
          _ when problem.question.startsWith('같은 호 ') => '같은 호의 두 원주각',
          _ when problem.question.startsWith('호 ') => '같은 호의 두 원주각',
          _ when problem.question.startsWith('한 원에서 호') => '중심각·원주각 응용',
          _ => '알 수 없는 유형',
        };
        expect(type, isNot('알 수 없는 유형'), reason: problem.question);
        counts[type] = (counts[type] ?? 0) + 1;
      }
      expect(counts.values, everyElement(lessThanOrEqualTo(16)), reason: '$seed $counts');
      expect(counts.keys, hasLength(5));
    }
  });

  testWidgets('닮음·평행선·무게중심 보조 그림이 예외 없이 그려진다', (tester) async {
    const diagrams = [
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['A', 'parallel', '2:3', 'EF'],
        markedSides: ['12', '18'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidSixAreas,
        labels: ['6조각', '1:1:1:1:1:1'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.parallelTriangleAngles,
        labels: ['ratio'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.triangleCongruence,
        labels: ['ratio', '2:3'],
        markedSides: ['8', '', '', '12'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.triangleCongruence,
        labels: ['shadow', '1.5m', '2m', '12m'],
        markedAngles: ['90°', '', '', '90°'],
      ),
    ];

    for (final extras in diagrams) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 420,
              height: 300,
              child: GeometryDiagramPanel(extras: extras, expand: true),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: '${extras.kind}/${extras.labels}');
    }
  });
}
