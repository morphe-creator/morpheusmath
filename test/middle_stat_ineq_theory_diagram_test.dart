import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_theory_pages.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_stat_diagram.dart';

void main() {
  group('M-ST 통계 개념 시각', () {
    test('모든 통계 레벨에 mstat 다이어그램이 있다', () {
      for (var n = 1; n <= 12; n++) {
        final id = 'M-ST-${n.toString().padLeft(2, '0')}';
        expect(MiddleStatisticsTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleStatisticsTheoryPages.pagesFor(id);
        expect(
          pages.any((p) => p.startsWith('__DIAGRAM:mstat_')),
          isTrue,
          reason: id,
        );
      }
    });

    test('히스토그램·산점도 마커', () {
      expect(
        MiddleStatisticsTheoryPages.pagesFor('M-ST-03'),
        contains('__DIAGRAM:mstat_hist__'),
      );
      expect(
        MiddleStatisticsTheoryPages.pagesFor('M-ST-10'),
        contains('__DIAGRAM:mstat_scatter__'),
      );
      expect(
        MiddleStatisticsTheoryPages.pagesFor('M-ST-11'),
        contains('__DIAGRAM:mstat_stem__'),
      );
      expect(
        MiddleStatisticsTheoryPages.pagesFor('M-ST-12'),
        contains('__DIAGRAM:mstat_polygon__'),
      );
    });

    testWidgets('도수표·줄기와 잎·도수분포다각형이 그려진다', (tester) async {
      Future<void> pump(TheoryStatKind kind) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 360,
                height: 220,
                child: TheoryStatDiagram(kind: kind, title: '그림', body: '설명'),
              ),
            ),
          ),
        );
        expect(find.byType(TheoryStatDiagram), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      await pump(TheoryStatKind.freqTable);
      await pump(TheoryStatKind.stemLeaf);
      await pump(TheoryStatKind.frequencyPolygon);
    });
  });

  group('M-INEQ 부등식 수직선', () {
    test('핵심 레벨에 mineq 수직선이 있다', () {
      for (final id in [
        'M-INEQ-01',
        'M-INEQ-02',
        'M-INEQ-05',
        'M-INEQ-12',
        'M-INEQ-13',
        'M-INEQ-18',
        'M-INEQ-19',
        'M-INEQ-14',
      ]) {
        expect(MiddleEquationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleEquationTheoryPages.pagesFor(id);
        expect(
          pages.any((p) => p.startsWith('__DIAGRAM:mineq_')),
          isTrue,
          reason: id,
        );
      }
    });

    test('음수 반전·절댓값 마커', () {
      expect(
        MiddleEquationTheoryPages.pagesFor('M-INEQ-05'),
        contains('__DIAGRAM:mineq_flip__'),
      );
      expect(
        MiddleEquationTheoryPages.pagesFor('M-INEQ-18'),
        contains('__DIAGRAM:mineq_abs_in__'),
      );
      expect(
        MiddleEquationTheoryPages.pagesFor('M-INEQ-18'),
        contains('__DIAGRAM:mineq_abs_out__'),
      );
    });
  });
}
