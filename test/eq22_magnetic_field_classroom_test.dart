import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

Finder key(String k) => find.byKey(ValueKey(k));

Future<void> open(WidgetTester t, Finder from, Finder to) async {
  await Scrollable.ensureVisible(t.element(from), alignment: .5);
  await t.pumpAndSettle();
  expect(from.hitTestable(), findsOneWidget);
  await t.tap(from);
  await t.runAsync(() async {
    for (var i = 0; i < 100 && to.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
    }
  });
  await t.pumpAndSettle();
  expect(to, findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.directContentUnlocksV1: [LearningPassIds.full('science_live.eq22')],
    });
    await SharedPreferences.getInstance();
  });
  test('real EQ22-03 concept, assessment, and original diagram load', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final unit = await loadPhysics22Unit(
      rootBundle,
      'EQ22-03',
      manifest.listAssets().toSet(),
    );
    expect(unit.plan.unitId, 'EQ22-03');
    expect(unit.plan.steps, hasLength(7));
    expect(
      unit.plan.steps.expand((s) => s.beats).where((b) => b.prompt != null),
      hasLength(3),
    );
    expect(
      [
        for (final stage in PracticeStage.values)
          unit.items(stage, round: 7).length,
      ],
      [10, 3, 4, 4],
    );
    expect(
      unit.items(PracticeStage.ox, round: 7).where((q) => q.isTrue),
      hasLength(5),
    );
    expect(unit.plan.steps[4].beats.any((b) => b.figure != null), isTrue);
    for (final step in unit.plan.steps) {
      for (final beat in step.beats) {
        final prompt = beat.prompt;
        if (prompt != null) {
          expect(prompt.choices, hasLength(3));
          expect(prompt.reactions.keys, containsAll(prompt.choices));
        }
      }
    }
    final conceptImage = await rootBundle.load(
      'assets/science/eq22_preview/EQ22-03_C1_views.webp',
    );
    expect(conceptImage.lengthInBytes, greaterThan(1000));
    expect(unit.images['R1'], endsWith('EQ22-03_R1_field_lines.webp'));
    final visual = await rootBundle.load(unit.images['R1']!);
    expect(visual.lengthInBytes, greaterThan(1000));
  });

  testWidgets('science hub opens third EQ lesson and graphical assessment', (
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
    final subject = key('subject-lab-science-전자기와 양자');
    await t.scrollUntilVisible(
      subject,
      260,
      scrollable: find
          .descendant(
            of: key('subject-lab-scroll-science'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await open(t, subject, key('eq22-unit-EQ22-03'));
    expect(key('eq22-unit-EQ22-01'), findsOneWidget);
    final lesson = find.byType(ElemStepConceptView);
    await open(t, key('eq22-map-EQ22-03-concept'), lesson);
    Navigator.of(t.element(lesson)).pop();
    await t.pumpAndSettle();
    final exam = find.byType(AssessmentScreen);
    await open(t, key('eq22-map-EQ22-03-evidence'), exam);
    expect(t.widget<AssessmentScreen>(exam).items, hasLength(3));
    final assessmentDiagram = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          (w.image is AssetImage) &&
          (w.image as AssetImage).assetName.endsWith(
            'EQ22-03_R1_field_lines.webp',
          ),
    );
    expect(assessmentDiagram, findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
