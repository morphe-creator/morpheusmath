import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/presentation/science_math_unit_map.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science2_assessment_json.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_classroom.dart';

Future<void> waitVisible(
  WidgetTester t,
  Finder finder,
  Future<void> Function() go,
) async {
  await t.runAsync(() async {
    await go();
    await t.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
    }
  });
  expect(finder, findsOneWidget);
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'SCI2 production menu shows revised WebP and four practice modes',
    (t) async {
      t.view.physicalSize = const Size(430, 780);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final key = find.byKey(const ValueKey('science-summary-open-SCI2-01'));
      await waitVisible(
        t,
        key,
        () => t.pumpWidget(
          const MaterialApp(
            home: ScienceTxtClassroom(grade: 2, fixedGrade: true),
          ),
        ),
      );
      final map = t.widget<ScienceMathUnitMap>(find.byType(ScienceMathUnitMap));
      expect(map.units, hasLength(19));
      for (final unit in map.units) {
        final statuses = unit.stages.skip(1).take(4)
            .map((stage) => stage.status).toList();
        expect(statuses, ['SCI2-05', 'SCI2-08'].contains(unit.id)
            ? ['6문항', '4문항', '6문항', '6문항']
            : ['6문항', '2문항', '5문항', '5문항'], reason: unit.id);
      }
      expect(find.text('옆으로 밀어 나머지 학습 단계를 보세요.'), findsOneWidget);
      final horizontal = find.byKey(
        const ValueKey('science-txt-list-2-horizontal'),
      );
      expect(horizontal, findsOneWidget);
      expect(
        find.byKey(const ValueKey('science-range-mock-2')),
        findsOneWidget,
      );
      await t.ensureVisible(key);
      await t.pumpAndSettle();
      await waitVisible(
        t,
        find.byKey(const ValueKey('science-summary-webp-SCI2-01')),
        () => t.tap(key),
      );
      expect(
        find.byKey(const ValueKey('science-summary-webp-SCI2-01')),
        findsOneWidget,
      );
      await waitVisible(
        t,
        find.text('자료해석'),
        () => t.tap(
          find.byKey(const ValueKey('science-summary-assessment-SCI2-01')),
        ),
      );
      for (final label in ['개념 OX', '자료해석', '실전문제 1', '실전문제 2']) {
        expect(find.text(label), findsOneWidget);
      }
      await t.tap(find.text('자료해석'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('assessment-question')), findsOneWidget);
      expect(find.byKey(const ValueKey('assessment-material')), findsOneWidget);
      expect(find.byKey(const ValueKey('assessment-feedback')), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('expanded SCI2 bank menu opens all four evidence questions',
      (t) async {
    final bank = await t.runAsync(
      () => loadScience2Assessment(rootBundle, 'SCI2-05'),
    );
    await t.pumpWidget(MaterialApp(home: Science2AssessmentMenu(
      title: '확장 검수',
      banks: Future.value(bank!),
    )));
    await t.pumpAndSettle();
    expect(find.text('4문항'), findsOneWidget);
    expect(find.text('6문항'), findsNWidgets(3));
    await t.tap(find.text('자료해석'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('assessment-question')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
