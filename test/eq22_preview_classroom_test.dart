import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

Finder k(String value) => find.byKey(ValueKey(value));

Future<void> open(WidgetTester t, Finder from, Finder to) async {
  await Scrollable.ensureVisible(t.element(from), alignment: 0.5);
  await t.pumpAndSettle();
  expect(from.hitTestable(), findsOneWidget);
  await t.tap(from);
  await t.runAsync(() async {
    for (var i = 0; i < 80 && to.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
    }
  });
  await t.pumpAndSettle();
  expect(to, findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('EQ22 pilot loads the actual common TXT templates', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final unit = await loadPhysics22Unit(
      rootBundle,
      'EQ22-01',
      manifest.listAssets().toSet(),
    );
    expect(unit.plan.unitId, 'EQ22-01');
    expect(unit.plan.steps, hasLength(8)); // Intro plus seven authored scenes.
    final counts = [
      for (final stage in PracticeStage.values)
        unit.items(stage, round: 7).length,
    ];
    expect(counts, [10, 3, 4, 4]);
    expect(
      unit.items(PracticeStage.ox, round: 7).where((e) => e.isTrue),
      hasLength(5),
    );
    for (final stage in PracticeStage.values.skip(1)) {
      for (final item in unit.items(stage)) {
        expect(item.material, isNotNull);
        expect(item.options, hasLength(5));
      }
    }
  });

  testWidgets('opens the pilot from the actual science entry and returns', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(1280, 780));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
        ),
      ),
    );
    await t.pumpAndSettle();
    final card = k('subject-lab-science-전자기와 양자');
    final courseScroll = find
        .descendant(
          of: k('subject-lab-scroll-science'),
          matching: find.byType(Scrollable),
        )
        .first;
    await t.scrollUntilVisible(card, 260, scrollable: courseScroll);
    await open(t, card, k('eq22-unit-EQ22-01'));
    final concept = find.byType(ElemStepConceptView);
    await open(t, k('eq22-map-EQ22-01-concept'), concept);
    Navigator.of(t.element(concept)).pop();
    await t.pumpAndSettle();
    final exam = find.byType(AssessmentScreen);
    await open(t, k('eq22-map-EQ22-01-evidence'), exam);
    expect(t.widget<AssessmentScreen>(exam).items, hasLength(3));
    expect(t.takeException(), isNull);
  });
}
