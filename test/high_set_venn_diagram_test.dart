import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  test('벤 원 글자는 문제 이름을 따르고 없으면 A, B', () {
    expect(vennCircleNames(const ['union', '캡션']), ('A', 'B'));
    expect(vennCircleNames(const ['disk_a', 'C 원 전체', 'C', 'D']), ('C', 'D'));
    expect(vennCircleNames(const ['difference', 'X 에만', 'X', 'Y']), ('X', 'Y'));
    expect(vennCircleNames(const ['intersection', '겹친 가운데', '', '']), (
      'A',
      'B',
    ));
  });

  test('서로소 두 원은 전체집합 안에 있고 겹치지 않는다', () {
    for (final size in const [Size(280, 280), Size(360, 200), Size(200, 320)]) {
      final uW = size.width * 0.88;
      final uH = size.height * 0.72;
      final layout = vennDisjointCircles(universeWidth: uW, universeHeight: uH);
      final cx = size.width / 2;
      final cy = size.height / 2;
      expect(layout.radius, greaterThan(8), reason: '$size');
      expect(
        cx - layout.halfSeparation - layout.radius,
        greaterThanOrEqualTo(cx - uW / 2),
        reason: '$size 왼쪽',
      );
      expect(
        cx + layout.halfSeparation + layout.radius,
        lessThanOrEqualTo(cx + uW / 2),
        reason: '$size 오른쪽',
      );
      expect(
        cy - layout.radius,
        greaterThanOrEqualTo(cy - uH / 2),
        reason: '$size 위',
      );
      expect(
        cy + layout.radius,
        lessThanOrEqualTo(cy + uH / 2),
        reason: '$size 아래',
      );
      expect(
        layout.halfSeparation * 2,
        greaterThan(layout.radius * 2),
        reason: '$size 간격',
      );
    }
  });

  test('집합4 개수는 집합과 등호로 잇지 않는다', () {
    final s4 = HighCommonMath2TheoryPages.pagesFor('H-SET-04').join('\n');
    expect(s4.contains('n(A−B) = n(A)−n(A∩B)'), isTrue);
    expect(s4.contains('n(B−A) = n(B)−n(A∩B)'), isTrue);
    expect(s4.contains('A−B = n(A)'), isFalse);
    expect(s4.contains('A에만'), isTrue);
  });

  test('집합5 그림 마커가 문장과 맞다', () {
    final pages = HighCommonMath2TheoryPages.pagesFor('H-SET-05');
    final complement = pages.firstWhere((p) => p.contains('venn_complement'));
    expect(complement.contains('원 A 하나'), isTrue);
    expect(complement.contains('차 그림'), isFalse);

    final atLeast = pages.firstWhere((p) => p.contains('venn_union'));
    expect(atLeast.contains('적어도 하나'), isTrue);
    expect(atLeast.contains('A∪B'), isTrue);

    final difference = pages.firstWhere((p) => p.contains('venn_difference'));
    expect(difference.contains('A−B'), isTrue);
    expect(difference.contains('초승달'), isTrue);
  });

  test('집합6 드모르간 그림과 실수 문장이 맞다', () {
    final pages = HighCommonMath2TheoryPages.pagesFor('H-SET-06');
    final union = pages.firstWhere((p) => p.contains('venn_demorgan_u'));
    expect(union.contains('합의 바깥'), isTrue);

    final inter = pages.firstWhere((p) => p.contains('venn_demorgan_i'));
    expect(inter.contains('(A∩B)ᶜ 를 두 길로'), isTrue);
    expect(inter.contains('(A∪B)ᶜ 를 두 길로'), isFalse);

    final joined = pages.join('\n');
    expect(joined.contains('(A∪B∪C)ᶜ = Aᶜ ∪ B ∪ C'), isTrue);
    expect(joined.contains('→ Aᶜ ∩ Bᶜ ∩ Cᶜ'), isTrue);
    expect(joined.contains('(A∪B∪C)ᶜ = Aᶜ ∩ Bᶜ ∩ Cᶜ'), isFalse);
  });

  testWidgets('여·서로소·드모르간 벤이 그려진다', (tester) async {
    for (final mode in [
      'complement',
      'disjoint',
      'demorgan_union',
      'demorgan_inter',
      'disk_a',
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                height: 220,
                child: GeometryDiagramPanel(
                  extras: GeometryDiagramExtras(
                    kind: GeometryDiagramKind.vennDiagram,
                    labels: [mode, '캡션'],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(GeometryDiagramPanel), findsOneWidget);
    }

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              height: 220,
              child: GeometryDiagramPanel(
                extras: GeometryDiagramExtras(
                  kind: GeometryDiagramKind.vennDiagram,
                  labels: ['disk_a', 'C 원 전체', 'C', 'D'],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(GeometryDiagramPanel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
