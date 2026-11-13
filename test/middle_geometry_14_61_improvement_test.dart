import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  final generator = MiddleGeometryProblemGenerator(random: null);

  group('실제 다음 5개 도형 레벨 개선', () {
    test('M-GEO-14는 문자 입력 없이 네 핵심 유형과 오른쪽 도형을 사용한다', () {
      final problems = generator.generate('M-GEO-14', 16);
      final modes = <String>{};

      for (final problem in problems) {
        expect(problem.answer, matches(RegExp(r'^[1-4]$')));
        expect(problem.question, contains('\n1. '));
        expect(problem.geometryExtras, isNotNull);
        expect(
          problem.geometryExtras!.kind,
          GeometryDiagramKind.triangleConstruction,
        );
        modes.add(problem.geometryExtras!.labels.first);
      }

      expect(
        modes,
        containsAll(['opposite', 'sss', 'sssImpossible', 'sas', 'asa']),
      );
    });

    test('SSS 가능·불가능 문제는 실제 길이를 도형 데이터로 전달한다', () {
      final problems = generator.generate('M-GEO-14', 16);
      final possible = problems.firstWhere(
        (p) => p.geometryExtras!.labels.first == 'sss',
      );
      final impossible = problems.firstWhere(
        (p) => p.geometryExtras!.labels.first == 'sssImpossible',
      );

      expect(possible.geometryExtras!.markedSides, ['4', '5', '8']);
      expect(impossible.geometryExtras!.markedSides, ['3', '4', '8']);
      expect(possible.answer, '1');
      expect(impossible.answer, '2');
    });

    test('M-GEO-58·59는 구분과 완성을 분리하고 SSS·SAS·ASA를 모두 다룬다', () {
      for (final id in ['M-GEO-58', 'M-GEO-59']) {
        final problems = generator.generate(id, 12);
        final patterns = problems
            .map((p) => p.geometryExtras!.labels.first)
            .toSet();
        expect(patterns, containsAll(['SSS', 'SAS', 'ASA']));
        for (final problem in problems) {
          expect(problem.answer, matches(RegExp(r'^[1-4]$')));
          expect(
            problem.geometryExtras!.kind,
            GeometryDiagramKind.triangleCongruence,
          );
        }
      }

      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-58'),
        isNot(same(MiddleGeometryTheoryPages.pagesFor('M-GEO-59'))),
      );
    });

    test('M-GEO-60은 부족한 정보와 실제 불일치를 구분한다', () {
      final theory = MiddleGeometryTheoryPages.pagesFor('M-GEO-60').join('\n');
      expect(theory, contains('합동이라고 단정할 수 없다'));
      expect(theory, contains('대응값이 다름'));
      expect(theory, contains('SSA'));
      expect(theory, isNot(contains('SSA → 항상 합동 아님')));
    });

    test('M-GEO-61은 RHS·RHA로 통일하고 잘못된 RHS-SAS 설명을 쓰지 않는다', () {
      final theory = MiddleGeometryTheoryPages.pagesFor('M-GEO-61').join('\n');
      expect(theory, contains('RHS'));
      expect(theory, contains('RHA'));
      expect(theory, contains('피타고라스'));
      expect(theory, contains('SSS'));
      expect(theory, isNot(contains('HL')));
      expect(theory, isNot(contains('HA·HL')));
      expect(theory, contains('SAS로 설명하면 안 돼'));

      final problems = generator.generate('M-GEO-61', 20);
      for (final problem in problems) {
        expect(problem.answer, matches(RegExp(r'^[1-4]$')));
        expect(
          problem.geometryExtras!.kind,
          GeometryDiagramKind.rightTriangleCongruence,
        );
      }
    });

    test('다섯 개념서는 유형 예제와 최종정리를 포함한다', () {
      for (final id in [
        'M-GEO-14',
        'M-GEO-58',
        'M-GEO-59',
        'M-GEO-60',
        'M-GEO-61',
      ]) {
        final pages = MiddleGeometryTheoryPages.pagesFor(id).join('\n');
        expect(pages, contains('예제'));
        expect(pages, contains('최종정리'));
      }
    });
    testWidgets('삼각형 작도 다섯 모드가 예외 없이 렌더링된다', (tester) async {
      const diagrams = [
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleConstruction,
          labels: ['opposite'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleConstruction,
          labels: ['sss'],
          markedSides: ['4', '5', '8'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleConstruction,
          labels: ['sssImpossible'],
          markedSides: ['3', '4', '8'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleConstruction,
          labels: ['sas'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.triangleConstruction,
          labels: ['asa'],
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
        expect(
          tester.takeException(),
          isNull,
          reason: '${extras.kind}/${extras.labels}',
        );
      }
    });
  });
}
