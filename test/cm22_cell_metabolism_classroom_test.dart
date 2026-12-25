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
        LearningPassIds.full('science_live.cm22'),
      ],
    });
    await SharedPreferences.getInstance();
  });
  test(
    'every cell metabolism lesson loads concept and assessment data',
    () async {
      useCareerSourceAssetsIfRequested();
      final assets = (await AssetManifest.loadFromAssetBundle(
        rootBundle,
      )).listAssets().toSet();
      for (var n = 1; n <= 18; n++) {
        final id = 'CM22-${n.toString().padLeft(2, '0')}';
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
          [5, 8].contains(n)
              ? [10, 4, 3, 3]
              : [
                  10,
                  n == 16 ? 3 : 2,
                  n == 17 ? 3 : 2,
                  n == 16 || n == 17 ? 3 : 2,
                ],
        );
        final ox = lesson.items(PracticeStage.ox, round: 7);
        expect(ox.where((item) => item.isTrue), hasLength(5));
        final beats = lesson.plan.steps.expand((step) => step.beats).toList();
        expect(
          beats.where((beat) => beat.figure != null).length,
          greaterThanOrEqualTo(2),
          reason: '$id has scene-linked visual support',
        );
        if (id == 'CM22-09') {
          final paths = beats
              .map((b) => b.figure)
              .whereType<ElemPlaneFigure>()
              .single;
          expect(paths.segs.length, greaterThan(15));
          expect(paths.dots, hasLength(2));
        }
        if (id == 'CM22-17' || id == 'CM22-18') {
          final recap = lesson.plan.steps.last;
          expect(recap.title, '마지막 정리');
          final table = recap.beats
              .map((b) => b.figure)
              .whereType<ElemTableFigure>()
              .single;
          expect(table.rows, hasLength(4));
          expect(
            table.caption,
            id == 'CM22-17' ? '두 막의 공통 원리와 서로 다른 출발·도착' : '연구 질문과 관찰이 말해 주는 범위',
          );
          final caption = id == 'CM22-17'
              ? '두 막을 지나는 H⁺의 길 비교'
              : '같은 순서를 설명할 수 있는 두 가설';
          expect(
            beats
                .map((b) => b.figure)
                .whereType<ElemTableFigure>()
                .map((f) => f.caption),
            contains(caption),
          );
        }
        final prompts = beats.map((beat) => beat.prompt).nonNulls.toList();
        for (final prompt in prompts) {
          expect(
            prompt.choices,
            contains(prompt.answer),
            reason: '$id: ${prompt.question}',
          );
          expect(
            prompt.reactions.keys.toSet(),
            prompt.choices.toSet(),
            reason: '$id: ${prompt.question}',
          );
        }
        if (id == 'CM22-11') {
          expect(prompts[0].answer, contains('내막'));
          expect(prompts[1].answer, contains('기질'));
        }
        final image = lesson.images.values.single;
        expect((await rootBundle.load(image)).lengthInBytes, greaterThan(1000));
      }
    },
  );

  testWidgets(
    'science hub opens metabolism visuals, TCA, photosynthesis and the latest evidence',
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
      final course = keyed('subject-lab-science-세포와 물질대사');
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
      final map = keyed('cm22-unit-list');
      await enter(t, course, map);
      expect(keyed('cm22-unit-CM22-01'), findsOneWidget);
      final scroll = find
          .descendant(of: map, matching: find.byType(Scrollable))
          .first;
      final metabolism = keyed('cm22-map-CM22-06-concept');
      if (metabolism.evaluate().isEmpty) {
        await t.scrollUntilVisible(metabolism, 180, scrollable: scroll);
      }
      final metabolismView = find.byType(ElemStepConceptView);
      await enter(t, metabolism, metabolismView);
      final plan = t.widget<ElemStepConceptView>(metabolismView).plan;
      final beats = plan.steps.expand((step) => step.beats).toList();
      expect(beats.where((beat) => beat.figure != null), hasLength(4));
      final firstCheck = beats
          .firstWhere((beat) => beat.prompt != null)
          .prompt!;
      expect(firstCheck.answer, contains('포도당이 분해'));
      expect(firstCheck.choices, hasLength(3));
      expect(firstCheck.reactions.keys.toSet(), firstCheck.choices.toSet());
      final nestedAsset = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.endsWith(
              'CM22-06_F01_reaction_vs_transport.webp',
            ),
      );
      for (var i = 0; i < 8 && nestedAsset.evaluate().isEmpty; i++) {
        await t.tap(keyed('elem-concept-next'));
        await t.pumpAndSettle();
      }
      expect(nestedAsset, findsOneWidget);
      Navigator.of(t.element(metabolismView)).pop();
      await t.pumpAndSettle();
      final twelfth = keyed('cm22-map-CM22-12-concept');
      if (twelfth.evaluate().isEmpty)
        await t.scrollUntilVisible(twelfth, 180, scrollable: scroll);
      final concept = find.byType(ElemStepConceptView);
      await enter(t, twelfth, concept);
      await t.tap(keyed('elem-concept-next'));
      await t.pumpAndSettle();
      final lessonStep = t.widget<Text>(keyed('elem-step-current')).data;
      await t.tap(keyed('cm22-tca-open'));
      await t.pumpAndSettle();
      final tca = find.byKey(const ValueKey('cm22-tca-dialog'));
      expect(tca, findsOneWidget);
      Navigator.of(t.element(tca)).pop();
      await t.pumpAndSettle();
      expect(tca, findsNothing);
      expect(t.widget<Text>(keyed('elem-step-current')).data, lessonStep);
      Navigator.of(t.element(concept)).pop();
      await t.pumpAndSettle();
      final sixteenth = keyed('cm22-map-CM22-16-concept');
      if (sixteenth.evaluate().isEmpty) {
        await t.scrollUntilVisible(sixteenth, 180, scrollable: scroll);
      }
      await enter(t, sixteenth, concept);
      await t.tap(keyed('elem-concept-next'));
      await t.pumpAndSettle();
      final photoStep = t.widget<Text>(keyed('elem-step-current')).data;
      await t.tap(keyed('cm22-photosynthesis-open'));
      await t.pumpAndSettle();
      final photosynthesis = keyed('cm22-photosynthesis-dialog');
      expect(photosynthesis, findsOneWidget);
      Navigator.of(t.element(photosynthesis)).pop();
      await t.pumpAndSettle();
      expect(photosynthesis, findsNothing);
      expect(t.widget<Text>(keyed('elem-step-current')).data, photoStep);
      Navigator.of(t.element(concept)).pop();
      await t.pumpAndSettle();
      final exam = find.byType(AssessmentScreen);
      final latest = keyed('cm22-map-CM22-18-evidence');
      if (latest.evaluate().isEmpty) {
        await t.scrollUntilVisible(latest, 180, scrollable: scroll);
      }
      await enter(t, latest, exam);
      expect(t.widget<AssessmentScreen>(exam).items, hasLength(2));
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName.endsWith(
                'CM22-18_R1_history_cards.webp',
              ),
        ),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );
}
