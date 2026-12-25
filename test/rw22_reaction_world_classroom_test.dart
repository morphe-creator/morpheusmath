import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'career_preview_asset_fixture.dart';

Finder keyed(String id) => find.byKey(ValueKey(id));

Future<void> enter(WidgetTester t, Finder from, Finder to) async {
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
      StorageKeys.directContentUnlocksV1: [
        LearningPassIds.full('science_live.rw22'),
      ],
    });
    await SharedPreferences.getInstance();
  });
  test(
    'every chemical reactions pilot lesson loads concept and assessment data',
    () async {
      useCareerSourceAssetsIfRequested();
      final assets = (await AssetManifest.loadFromAssetBundle(
        rootBundle,
      )).listAssets().toSet();
      for (var n = 1; n <= 14; n++) {
        final id = 'RW22-${n.toString().padLeft(2, '0')}';
        final lesson = await loadPhysics22Unit(rootBundle, id, assets);
        expect(lesson.plan.unitId, id);
        expect(lesson.plan.steps, hasLength(6));
        expect(
          lesson.plan.steps
              .expand((s) => s.beats)
              .where((b) => b.prompt != null),
          hasLength(4),
        );
        expect(
          [
            for (final stage in PracticeStage.values)
              lesson.items(stage, round: 7).length,
          ],
          n == 3
              ? [10, 5, 4, 5]
              : n == 9
              ? [10, 4, 3, 3]
              : [10, 2, 2, 2],
        );
        final ox = lesson.items(PracticeStage.ox, round: 7);
        expect(ox.where((item) => item.isTrue), hasLength(5));
        if (n == 4) {
          final captions = lesson.plan.steps
              .expand((s) => s.beats)
              .map((b) => b.figure)
              .whereType<ElemTableFigure>()
              .map((f) => f.caption);
          expect(
            captions,
            containsAllInOrder([
              '같은 컵에서 벌어지는 두 단계',
              '아세트산 나트륨에서 물은 H⁺를 줘요',
              '염화 암모늄에서 물은 H⁺를 받아요',
            ]),
          );
        }
        if (n == 6) {
          expect(
            ox.where(
              (item) => item.correction?.endsWith('Zn은 환원제예요.') ?? false,
            ),
            hasLength(1),
          );
        }
        final image = lesson.images.values.single;
        expect((await rootBundle.load(image)).lengthInBytes, greaterThan(1000));
      }
    },
  );

  testWidgets(
    'science hub opens the reaction world concept and packaging comparison figure',
    (t) async {
      useCareerSourceAssetsIfRequested();
      await t.binding.setSurfaceSize(const Size(1280, 780));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(
              await SharedPreferences.getInstance(),
            ),
          ],
          child: MaterialApp(
            home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
          ),
        ),
      );
      await t.pumpAndSettle();
      final course = keyed('subject-lab-science-화학 반응의 세계');
      await t.scrollUntilVisible(
        course,
        260,
        scrollable: find
            .descendant(
              of: keyed('subject-lab-scroll-science'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      final map = keyed('rw22-unit-list');
      await enter(t, course, map);
      expect(keyed('rw22-unit-RW22-01'), findsOneWidget);
      final scroll = find
          .descendant(of: map, matching: find.byType(Scrollable))
          .first;
      final fourteenth = keyed('rw22-map-RW22-14-concept');
      if (fourteenth.evaluate().isEmpty)
        await t.scrollUntilVisible(fourteenth, 180, scrollable: scroll);
      final concept = find.byType(ElemStepConceptView);
      await enter(t, fourteenth, concept);
      Navigator.of(t.element(concept)).pop();
      await t.pumpAndSettle();
      final exam = find.byType(AssessmentScreen);
      await enter(t, keyed('rw22-map-RW22-14-evidence'), exam);
      expect(t.widget<AssessmentScreen>(exam).items, hasLength(2));
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName.endsWith(
                'RW22-14_R1_packaging_boundary.webp',
              ),
        ),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );
}
