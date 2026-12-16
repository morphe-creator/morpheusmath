import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science1_unit_map.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_assessment_menu.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

Finder k(String id) => find.byKey(ValueKey(id));

List<ElemLessonPlan> makePlans() => [
  for (final n in [17, 1, 5, 2, 25])
    ElemLessonPlan(
      unitId: 'SCI1-${n.toString().padLeft(2, '0')}',
      title: '단원 $n',
      treeId: 'track-$n',
      steps: const [],
    ),
];

final bank = ScienceUnitAssessment(
  title: '시간과 공간',
  caption: '',
  ox: [
    for (int i = 0; i < 10; i++)
      AssessmentItem(
        id: 'ox-$i',
        prompt: '진술',
        explanation: '설명',
        falseClause: i >= 5 ? 0 : null,
      ),
  ],
  one: const [],
  two: const [],
);

Future<void> mount(
  WidgetTester t,
  double width,
  ValueChanged<String> opened,
) async {
  await t.binding.setSurfaceSize(Size(width, 800));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: Scaffold(
        body: Science1UnitMap(
          plans: makePlans(),
          assessmentOf: (id) => id == 'SCI1-01' ? bank : null,
          hasSummary: (id) => id == 'SCI1-01' || id == 'SCI1-25',
          openUnit: (plan) => opened(plan.unitId),
          openConcept: (plan) => opened(plan.unitId),
          openAssessment: (bank, mode) => opened(mode.name),
          openSummary: (plan) => opened('${plan.unitId}-summary'),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'same math map components, sorted science sections and direct modes',
    (t) async {
      var last = '';
      await mount(t, 1000, (id) => last = id);
      expect(find.byType(ElemUnitMapNode), findsWidgets);
      expect(find.byType(ElemChainLink), findsWidgets);
      expect(find.text('Ⅰ. 과학의 기초'), findsOneWidget);
      expect(find.text('Ⅱ. 물질과 규칙성'), findsOneWidget);
      expect(find.text('Ⅲ. 시스템과 상호작용'), findsOneWidget);
      expect(
        t.getTopLeft(k('science-txt-SCI1-01')).dy,
        lessThan(t.getTopLeft(k('science-txt-SCI1-05')).dy),
      );
      await t.tap(k('science1-map-SCI1-01-ox'));
      expect(last, 'ox');
      final disabled = t.widget<InkWell>(k('science1-map-SCI1-01-practice1'));
      expect(disabled.onTap, isNull);
      await t.tap(k('science-txt-SCI1-01'));
      expect(last, 'SCI1-01');
    },
  );

  testWidgets(
    'phone scrolls horizontally to summary and vertically to last unit',
    (t) async {
      var last = '';
      await mount(t, 390, (id) => last = id);
      final horizontal = k('science1-unit-map-horizontal');
      expect(horizontal, findsOneWidget);
      final summary = k('science-summary-open-SCI1-01');
      expect(summary.hitTestable(), findsNothing);
      await t.drag(horizontal, const Offset(-680, 0));
      await t.pumpAndSettle();
      expect(summary.hitTestable(), findsOneWidget);
      await t.tap(summary);
      expect(last, 'SCI1-01-summary');
      final vertical = find.descendant(
        of: k('science-txt-list-1'),
        matching: find.byType(Scrollable),
      );
      await t.scrollUntilVisible(
        k('science-summary-open-SCI1-25'),
        230,
        scrollable: vertical,
      );
      await t.pumpAndSettle();
      final lastSummary = k('science-summary-open-SCI1-25');
      if (lastSummary.hitTestable().evaluate().isEmpty) {
        await t.drag(horizontal, const Offset(-680, 0));
        await t.pumpAndSettle();
      }
      expect(lastSummary.hitTestable(), findsOneWidget);
      await t.tap(lastSummary);
      expect(last, 'SCI1-25-summary');
      expect(t.takeException(), isNull);
    },
  );
}
