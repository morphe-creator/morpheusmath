import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  final gen = MiddleGeometryProblemGenerator(random: null);

  test('사각형·원·입체 객관식의 정답 위치를 섞는다', () {
    final generator = MiddleGeometryProblemGenerator(random: Random(123));
    for (final id in [
      'M-GEO-41',
      'M-GEO-47',
      'M-GEO-52',
      'M-GEO-64',
      'M-GEO-65',
      'M-GEO-66',
    ]) {
      final positions = generator.generate(id, 20).map((p) => p.answer).toSet();
      expect(positions.length, greaterThan(1), reason: id);
    }
  });

  test('M-GEO-64 원과 부채꼴은 20문항 이상을 모두 다르게 만든다', () {
    final problems = MiddleGeometryProblemGenerator(
      random: Random(64),
    ).generate('M-GEO-64', 24);
    expect(problems.length, 24);
    expect(problems.map((problem) => problem.question).toSet().length, 24);
    for (final problem in problems) {
      expect(
        problem.geometryExtras?.kind,
        GeometryDiagramKind.elementaryCircle,
      );
      final lines = problem.question.split('\n');
      final answerPosition = int.parse(problem.answer);
      expect(answerPosition, inInclusiveRange(1, 4));
      expect(lines.length, greaterThanOrEqualTo(5));
      expect(lines[answerPosition], startsWith('$answerPosition. '));
    }
  });

  group('3단계 사·원·입체 빈출 유형', () {
    for (final id in [
      'M-GEO-41',
      'M-GEO-42',
      'M-GEO-43',
      'M-GEO-44',
      'M-GEO-45',
      'M-GEO-46',
      'M-GEO-47',
      'M-GEO-48',
      'M-GEO-49',
      'M-GEO-50',
      'M-GEO-51',
      'M-GEO-52',
      'M-GEO-53',
      'M-GEO-54',
      'M-GEO-55',
      'M-GEO-56',
    ]) {
      test('$id: 16문항 · 4지 · stem 다양', () {
        final ps = gen.generate(id, 16);
        expect(ps.length, 16);
        final stems = <String>{};
        for (final p in ps) {
          expect(p.geometryExtras, isNotNull, reason: id);
          final lines = p.question.split('\n');
          expect(lines.length, greaterThanOrEqualTo(5));
          final opts = lines
              .skip(1)
              .where((l) => RegExp(r'^\d+\.').hasMatch(l));
          expect(opts.length, 4, reason: p.question);
          stems.add(lines.first.trim());
        }
        // 빈출 유형만 섞어도 stem 은 여러 개
        expect(stems.length, greaterThanOrEqualTo(3), reason: id);
      });
    }

    test('사각형 kind', () {
      for (final p in gen.generate('M-GEO-42', 10)) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.middleQuadrilateral);
      }
    });

    test('원 kind', () {
      for (final p in gen.generate('M-GEO-47', 8)) {
        expect(
          p.geometryExtras!.kind,
          GeometryDiagramKind.middleCircleProperty,
        );
      }
    });

    test('입체 kind', () {
      for (final p in gen.generate('M-GEO-52', 8)) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.middleSolid);
      }
    });

    test('M-GEO-52 겉넓이: 삼각·사각·원기둥 소제목·도형 치수', () {
      final titles = <String>{};
      for (final p in gen.generate('M-GEO-52', 36)) {
        final q = p.question;
        expect(
          q.contains('【삼각기둥 겉넓이】') ||
              q.contains('【사각기둥 겉넓이】') ||
              q.contains('【원기둥 겉넓이】'),
          isTrue,
          reason: q,
        );
        if (q.contains('【삼각기둥')) titles.add('tri');
        if (q.contains('【사각기둥')) titles.add('rect');
        if (q.contains('【원기둥')) titles.add('cyl');
        final sides = p.geometryExtras!.markedSides;
        expect(sides, isNotEmpty, reason: q);
        expect(sides.every((s) => s.trim().isNotEmpty), isTrue);
      }
      expect(titles, containsAll(['tri', 'rect', 'cyl']));
    });

    test('M-GEO-54 뿔: 삼각·사각·원뿔 소제목 다양', () {
      final titles = <String>{};
      for (final p in gen.generate('M-GEO-54', 36)) {
        final q = p.question;
        expect(
          q.contains('【삼각뿔') || q.contains('【사각뿔') || q.contains('【원뿔'),
          isTrue,
          reason: q,
        );
        if (q.contains('【삼각뿔')) titles.add('tri');
        if (q.contains('【사각뿔')) titles.add('sq');
        if (q.contains('【원뿔')) titles.add('cone');
      }
      expect(titles, containsAll(['tri', 'sq', 'cone']));
    });

    test('M-GEO-55 입체4는 문제별 도형 종류와 수치를 함께 전달한다', () {
      final problems = MiddleGeometryProblemGenerator(
        random: Random(55),
      ).generate('M-GEO-55', 60);
      final modes = <String>{};

      for (final problem in problems) {
        final extras = problem.geometryExtras!;
        expect(extras.kind, GeometryDiagramKind.middleSolid);
        final mode = extras.labels.first;
        modes.add(mode);
        expect(
          mode,
          isIn(const [
            'cutSolid',
            'hollowCylinder',
            'cylinderCone',
            'waterTransfer',
            'rectangleRotation',
          ]),
        );
        switch (mode) {
          case 'cutSolid':
            expect(extras.markedSides, hasLength(3));
            expect(problem.question, contains('직육면체'));
            break;
          case 'hollowCylinder':
            expect(extras.markedSides, hasLength(3));
            expect(problem.question, contains('구멍 뚫린 원기둥'));
            break;
          case 'cylinderCone':
            expect(extras.markedSides, hasLength(3));
            expect(problem.question, contains('원기둥 위 원뿔'));
            break;
          case 'waterTransfer':
            expect(problem.question, contains('원기둥 하나'));
            expect(problem.question, contains('원뿔'));
            break;
          case 'rectangleRotation':
            expect(extras.markedSides, hasLength(2));
            expect(problem.question, contains('직사각형'));
            break;
        }
        for (final value in extras.markedSides) {
          expect(problem.question, contains(value), reason: problem.question);
        }
      }

      expect(
        modes,
        containsAll(const [
          'cutSolid',
          'hollowCylinder',
          'cylinderCone',
          'waterTransfer',
          'rectangleRotation',
        ]),
      );
    });

    test('M-GEO-56 구는 다양한 반지름과 정확한 기약분수를 만든다', () {
      final problems = MiddleGeometryProblemGenerator(
        random: Random(56),
      ).generate('M-GEO-56', 60);
      final radii = <int>{};
      var fractionalVolumeCount = 0;

      for (final problem in problems) {
        final sides = problem.geometryExtras!.markedSides;
        if (sides.isEmpty) continue;
        final radius = int.parse(sides.single);
        radii.add(radius);

        if (!problem.question.contains('부피는 몇 π')) continue;
        final answerNumber = int.parse(problem.answer);
        final answerLine = problem.question.split('\n')[answerNumber];
        expect(answerLine, isNot(contains('/')), reason: answerLine);

        if (radius % 3 != 0) {
          fractionalVolumeCount++;
          expect(answerLine, contains('⁄3π'), reason: answerLine);
        }
      }

      expect(radii.length, greaterThanOrEqualTo(6));
      expect(radii.difference(const {3, 6}), isNotEmpty);
      expect(fractionalVolumeCount, greaterThan(0));
    });
  });

  testWidgets('구의 분수 보기는 빗금 없이 세로형 분수로 표시된다', (tester) async {
    const rawAnswer = '256⁄3π';
    expect(
      MathExpressionDisplay.normalizeMathExpression(rawAnswer),
      '256/3π',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MathExpressionDisplay(
            expression: rawAnswer,
            style: TextStyle(fontSize: 24),
          ),
        ),
      ),
    );

    final renderedText = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '')
        .join();
    expect(renderedText, contains('256'));
    expect(renderedText, contains('3'));
    expect(renderedText, isNot(contains('/')));
    expect(renderedText, isNot(contains('⁄')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('입체4의 전용 도형 다섯 종류가 화면에서 오류 없이 그려진다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(920, 414);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    const cases = [
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.middleSolid,
        labels: ['cutSolid'],
        markedSides: ['6', '5', '4'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.middleSolid,
        labels: ['hollowCylinder'],
        markedSides: ['5', '2', '4'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.middleSolid,
        labels: ['cylinderCone'],
        markedSides: ['3', '4', '3'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.middleSolid,
        labels: ['waterTransfer'],
      ),
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.middleSolid,
        labels: ['rectangleRotation'],
        markedSides: ['2', '3'],
      ),
    ];

    for (final extras in cases) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 420,
              height: 220,
              child: GeometryDiagramPanel(extras: extras),
            ),
          ),
        ),
      );
      expect(
        find.byType(CustomPaint),
        findsWidgets,
        reason: extras.labels.first,
      );
      expect(tester.takeException(), isNull, reason: extras.labels.first);
    }
  });

  group('원주각은 외심 라인 유지', () {
    test('M-GEO-26 은 삼각형 줄기에 있다', () {
      expect(middleTriangleLevelIds, contains('M-GEO-26'));
      expect(middleCircleLevelIds, isNot(contains('M-GEO-26')));
      expect(middleGeometryDisplayLevel('M-GEO-26'), 14);
    });

    test('이론이 외심 연장을 명시', () {
      expect(MiddleGeometryTheoryPages.hasTheory('M-GEO-26'), isTrue);
      final pages = MiddleGeometryTheoryPages.pagesFor('M-GEO-26');
      expect(pages.any((p) => p.contains('외심') && p.contains('연장')), isTrue);
    });
  });

  group('3단계 이론', () {
    test('합동·평행사변형 이론', () {
      for (final id in ['M-GEO-58', 'M-GEO-42']) {
        expect(MiddleGeometryTheoryPages.hasTheory(id), isTrue);
        expect(MiddleGeometryTheoryPages.pagesFor(id), isNotEmpty);
      }
    });
  });
}
