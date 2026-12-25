import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'career_preview_asset_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.directContentUnlocksV1: [
        LearningPassIds.full('science_live.bg22'),
      ],
    });
    await SharedPreferences.getInstance();
  });
  test(
    'biological inheritance lessons parse and include evidence assets',
    () async {
      useCareerSourceAssetsIfRequested();
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets().toSet();
      for (var n = 1; n <= 17; n++) {
        final id = 'BG22-${n.toString().padLeft(2, '0')}';
        final unit = await loadPhysics22Unit(rootBundle, id, assets);
        expect(unit.plan.unitId, id);
        expect(unit.plan.steps, hasLength(6));
        final beats = unit.plan.steps.expand((s) => s.beats).toList();
        expect(
          beats.where((b) => b.figure != null),
          hasLength(n >= 10 ? 5 : 4),
        );
        final prompts = beats.map((b) => b.prompt).nonNulls.toList();
        expect(prompts, hasLength(4));
        for (final prompt in prompts) {
          expect(prompt.choices, contains(prompt.answer));
          expect(prompt.reactions.keys.toSet(), prompt.choices.toSet());
        }
        expect(
          [
            for (final stage in PracticeStage.values)
              unit.items(stage, round: 0).length,
          ],
          [2, 3].contains(n)
              ? [10, 5, 4, 4]
              : (n <= 4 ? [10, 3, 3, 3] : [10, 2, 2, 2]),
        );
        final ox = unit.items(PracticeStage.ox, round: 0);
        expect(ox.where((item) => item.isTrue), hasLength(5));
        if (n <= 4) {
          final nextOx = unit.items(PracticeStage.ox, round: 1);
          expect(nextOx.where((item) => item.isTrue), hasLength(5));
          expect(
            nextOx
                .map((item) => item.id)
                .toSet()
                .difference(ox.map((item) => item.id).toSet()),
            hasLength(2),
          );
        }
        expect(unit.images.keys, ['R1']);
        expect(
          (await rootBundle.load(unit.images['R1']!)).lengthInBytes,
          greaterThan(1000),
        );
      }
    },
  );
  testWidgets('science hub previews the BG22 classroom and lesson', (t) async {
    useCareerSourceAssetsIfRequested();
    await t.binding.setSurfaceSize(const Size(1280, 820));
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
    Finder key(String k) => find.byKey(ValueKey(k));
    final hub = key('subject-lab-science-생물의 유전');
    final hubScroll = find
        .descendant(
          of: key('subject-lab-scroll-science'),
          matching: find.byType(Scrollable),
        )
        .first;
    await t.scrollUntilVisible(hub, 220, scrollable: hubScroll);
    await Scrollable.ensureVisible(t.element(hub), alignment: .5);
    await t.pumpAndSettle();
    await t.tap(hub);
    await t.pumpAndSettle();
    final map = key('bg22-unit-list');
    final scroll = find
        .descendant(of: map, matching: find.byType(Scrollable))
        .first;
    final lesson = key('bg22-map-BG22-17-concept');
    if (lesson.evaluate().isEmpty) {
      await t.scrollUntilVisible(lesson, 180, scrollable: scroll);
    }
    await Scrollable.ensureVisible(t.element(lesson), alignment: .5);
    await t.pumpAndSettle();
    await t.tap(lesson);
    final concept = find.byType(ElemStepConceptView);
    await t.runAsync(() async {
      for (var i = 0; i < 100 && concept.evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await t.pump();
      }
    });
    await t.pumpAndSettle();
    expect(concept, findsOneWidget);
    expect(t.widget<ElemStepConceptView>(concept).plan.unitId, 'BG22-17');
    Navigator.of(t.element(concept)).pop();
    await t.pumpAndSettle();
    final evidence = key('bg22-map-BG22-17-evidence');
    if (evidence.evaluate().isEmpty) {
      await t.scrollUntilVisible(evidence, 180, scrollable: scroll);
    }
    await Scrollable.ensureVisible(t.element(evidence), alignment: .5);
    await t.pumpAndSettle();
    await t.tap(evidence);
    final assessment = find.byType(AssessmentScreen);
    await t.runAsync(() async {
      for (var i = 0; i < 100 && assessment.evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await t.pump();
      }
    });
    await t.pumpAndSettle();
    expect(assessment, findsOneWidget);
    expect(t.widget<AssessmentScreen>(assessment).items, hasLength(2));
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.endsWith(
              'BG22-17_R1_ethics_record.webp',
            ),
      ),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
  });
}
