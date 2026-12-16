import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/pacific_comparison_figure.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science2_assessment_json.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

Science2Banks bank(String unit) => parseScience2Assessment(
  File(
    'docs/science_concepts/sci2_final/${unit}_assessment.json',
  ).readAsStringSync(),
  unit,
);

void main() {
  testWidgets('실전문제에서 두 단면을 정답 공개 전에 표시한다', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 700);
    addTearDown(t.view.reset);
    final q = bank('SCI2-12').second.singleWhere((q) => q.id.endsWith('P2-03'));
    expect(q.correctOption, 0);
    await t.pumpWidget(
      MaterialApp(
        home: AssessmentScreen(
          unit: '기후 변화',
          mode: AssessmentMode.practice2,
          items: [q],
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(PacificComparisonFigure), findsOneWidget);
    expect(find.text('(가)'), findsOneWidget);
    expect(find.text('(나)'), findsOneWidget);
    expect(find.textContaining('엘니뇨'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('자료해석 표에 단위와 평상시/시기 A가 보인다', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 700);
    addTearDown(t.view.reset);
    final q = bank('SCI2-12').evidence.singleWhere((q) => q.id.endsWith('D02'));
    expect(q.correctOption, 4);
    await t.pumpWidget(
      MaterialApp(
        home: AssessmentScreen(
          unit: '기후 변화',
          mode: AssessmentMode.practice1,
          items: [q],
        ),
      ),
    );
    await t.pumpAndSettle();
    final table = t.widget<DataTable>(find.byType(DataTable).first);
    expect(table.rows, hasLength(2));
    expect(find.text('동부 표층 수온 (℃)'), findsOneWidget);
    expect(find.text('평상시'), findsOneWidget);
    expect(find.text('28'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test('철못과 지시약, 생태계 예시가 자료를 유지한다', () {
    for (final (n, index) in [('06', 1), ('07', 2), ('11', 2)]) {
      final q = bank('SCI2-$n').evidence.first;
      expect(q.material, isNotNull);
      expect(q.correctOption, index);
    }
  });
}
