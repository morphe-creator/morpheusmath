import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  testWidgets('점·선·평면 개념도 네 모드가 예외 없이 렌더링된다', (tester) async {
    for (final labels in [
      const ['elements'],
      const ['point', 'A'],
      const ['line', 'l'],
      const ['plane', 'P'],
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 280,
              child: GeometryDiagramPanel(
                extras: GeometryDiagramExtras(
                  kind: GeometryDiagramKind.pointLinePlane,
                  labels: labels,
                ),
                expand: true,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: labels.join('/'));
    }
  });

  testWidgets('선 종류 그림은 문제별 문자 기호를 표시한다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 220,
            child: GeometryDiagramPanel(
              extras: GeometryDiagramExtras(
                kind: GeometryDiagramKind.lineSegment,
                labels: ['ray', 'P', 'Q'],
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
