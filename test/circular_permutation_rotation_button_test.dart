import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/features/math_training/elementary/presentation/elem_circular_permutation_board.dart';

void main() {
  const button = '시계 방향으로 한 칸 회전';
  const suffix = '. A부터 시계 방향으로 A, B, C, D. 같은 순서예요.';

  Future<void> show(WidgetTester tester, {bool reduce = false}) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: const SizedBox(
            height: 160,
            width: 260,
            child: CircularPermutationBoard(
              visual: CircularPermutationVisual.rotation,
            ),
          ),
        ),
      ),
    ));
  }

  testWidgets('four guarded clockwise presses restore the starting arrangement',
      (tester) async {
    await show(tester);
    final control = find.text(button);
    expect(find.bySemanticsLabel('처음 자리$suffix'), findsOneWidget);
    for (var seat = 1; seat <= 4; seat++) {
      await tester.tap(control);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.bySemanticsLabel('시계 방향으로 회전 중'), findsOneWidget);
      expect(tester.widget<TextButton>(find.byType(TextButton)).onPressed, isNull);
      await tester.tap(control);
      await tester.pumpAndSettle();
      final position = seat == 4 ? '네 번 회전해 처음 자리로 돌아왔어요' : '${seat}칸 회전';
      expect(find.bySemanticsLabel('$position$suffix'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion advances immediately', (tester) async {
    await show(tester, reduce: true);
    await tester.tap(find.text(button));
    await tester.pump();
    expect(find.bySemanticsLabel('1칸 회전$suffix'), findsOneWidget);
    expect(find.bySemanticsLabel('시계 방향으로 회전 중'), findsNothing);
  });
}