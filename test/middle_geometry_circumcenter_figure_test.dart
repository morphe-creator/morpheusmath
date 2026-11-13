import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_banks.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  final gen = MiddleGeometryProblemGenerator(random: Random(7));

  test('직각삼각형 외심 문항만 right 라벨을 가진다', () {
    final right25 = gen.generate('M-GEO-25', 24);
    expect(right25, isNotEmpty);
    for (final p in right25) {
      expect(p.question, contains('직각삼각형'));
      expect(p.geometryExtras?.kind, GeometryDiagramKind.circumcenterProof);
      expect(p.geometryExtras!.labels, contains('right'));
      expect(p.geometryExtras!.highlightOption, isNotNull);
    }

    for (final id in ['M-GEO-23', 'M-GEO-24']) {
      final problems = gen.generate(id, 40);
      if (id == 'M-GEO-23') {
        expect(
          problems.any((p) => p.question.contains('직각삼각형')),
          isTrue,
          reason: id,
        );
      }
      expect(
        problems.any((p) => p.question.contains('빗변의 길이가')),
        isFalse,
        reason: id,
      );
      for (final p in problems) {
        final rightStem = p.question.contains('직각삼각형');
        expect(
          p.geometryExtras!.labels.contains('right'),
          rightStem,
          reason: p.question,
        );
        expect(p.geometryExtras!.highlightOption, isNotNull);
      }
    }
  });

  test('외심과 원주각 문제는 도수 값을 그림 데이터에 두되 문제 표시로 구분한다', () {
    for (final id in ['M-GEO-26', 'M-GEO-49']) {
      final problems = gen.generate(id, 24);
      final numbered = problems.where(
        (p) =>
            p.geometryExtras?.centerAngle != null ||
            p.geometryExtras?.inscribedAngle != null,
      );
      expect(numbered, isNotEmpty, reason: id);
      for (final p in numbered) {
        expect(p.geometryExtras!.highlightOption, isNotNull, reason: id);
      }
      expect(
        problems.any((p) => p.geometryExtras?.centerAngle == 180),
        isTrue,
        reason: id,
      );
    }
  });

  test('직각삼각형 빗변 중선 그림에 등식을 넣지 않는다', () {
    final problems = HighAnalyticGeometryBanks.generate(
      'H-GEO-38',
      16,
      Random(3),
    );
    final rights = problems.where((p) => p.question.contains('직각삼각형'));
    expect(rights, isNotEmpty);
    for (final p in rights) {
      final extras = p.geometryExtras!;
      expect(extras.kind, GeometryDiagramKind.centroidMedian);
      expect(extras.labels, contains('right'));
      expect(extras.labels.join(' '), isNot(contains('빗변/2')));
      expect(extras.labels.join(' '), isNot(contains('절반')));
      expect(extras.markedSides.join(' '), isNot(contains('m=c/2')));
      expect(extras.markedSides.join(' '), isNot(contains('c/2')));
      expect(p.question, isNot(contains('절반')));
    }
  });

  testWidgets('외심·내심·직각 참고 그림이 예외 없이 그려진다', (tester) async {
    const figures = [
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.circumcenterProof,
        labels: ['right'],
        highlightOption: 1,
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.circumcenterProof,
        labels: ['acute', 'legend'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.circumcenterProof,
        labels: ['right', 'legend'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.middleCircleProperty,
        labels: ['inscribed'],
        centerAngle: 180,
        inscribedAngle: 90,
        highlightOption: 1,
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.middleCircleProperty,
        labels: ['inscribed'],
        centerAngle: 80,
        inscribedAngle: 40,
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.incenter,
        labels: ['angle'],
        markedAngles: ['', '', '', '110°'],
        highlightOption: 1,
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['pappus', 'right'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['pappus', 'right', '빗변 중선 = 빗변/2'],
        markedSides: ['c', 'b', 'a/2', 'm=c/2'],
      ),
    ];

    for (final extras in figures) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 420,
              height: 280,
              child: GeometryDiagramPanel(extras: extras, expand: true),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
