import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_scroll_more_hint.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/tree_counting_diagram.dart';

void main() {
  testWidgets('나무그림 이론 페이지는 아래로 드래그하면 아래 가지가 보인다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 220,
            child: TheoryScrollMoreHint(
              child: TreeCountingDiagram(
                roomy: true,
                data: TreeCountingDiagramData(
                  levels: [
                    ['상의A', '상의B', '상의C'],
                    ['하의1', '하의2'],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final scrollable = find.byType(Scrollable);
    expect(scrollable, findsOneWidget);
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.maxScrollExtent, greaterThan(40));

    await tester.drag(scrollable, const Offset(0, -160));
    await tester.pump();
    expect(position.pixels, greaterThan(40));
  });
}
