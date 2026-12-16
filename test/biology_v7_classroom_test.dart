import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/biology_v7/biology_v7_classroom.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

Finder k(String id) => find.byKey(ValueKey(id));

Future<void> asyncOpen(
  WidgetTester t,
  Finder to,
  Future<void> Function() act,
) async {
  await t.runAsync(() async {
    await act();
    for (var i = 0; i < 120 && to.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
    }
  });
  expect(to, findsOneWidget);
  await t.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'all thirty original concepts, eight study materials and still WebPs are loadable',
    () async {
      final data = await loadBiologyIndex(rootBundle);
      expect(data.length, 30);
      var steps = 0, checks = 0, figures = 0, materials = 0;
      final assetKeys = (await AssetManifest.loadFromAssetBundle(
        rootBundle,
      )).listAssets();
      for (final e in data.entries) {
        final plan = await loadBiologyPlan(rootBundle, e.key, e.value);
        expect(plan.unitId, e.key);
        steps += plan.steps.where((s) => !s.isIntro).length;
        checks += [
          ...plan.steps,
          ...plan.supplements,
        ].expand((s) => s.beats).where((b) => b.prompt != null).length;
        expect(plan.supplements.length, e.key == 'BIO-07' ? 1 : 0);
        final visuals = biologyVisuals(e.value);
        figures += visuals.length;
        for (final v in visuals) {
          expect(assetKeys, contains('$biologyAssets${v['file']}'));
          expect(v['trigger'], anyOf('exact_dialogue', 'review_only'));
        }
        for (final (mode, length) in [
          (AssessmentMode.ox, 15),
          (AssessmentMode.practice1, e.key == 'BIO-11' ? 12 : 10),
          (AssessmentMode.practice2, e.key == 'BIO-11' ? 12 : 10),
        ]) {
          final set = biologyAssessment(e.value, mode);
          expect(set, hasLength(length));
          expect(set.map((q) => q.id).toSet(), hasLength(length));
          materials += set.where((q) => q.material != null).length;
          if (mode != AssessmentMode.ox) {
            expect(
              set.every(
                (q) =>
                    q.options.length == 5 &&
                    q.correctOption! >= 0 &&
                    q.correctOption! < 5,
              ),
              isTrue,
            );
          }
        }
      }
      expect([steps, checks, figures, materials], [239, 269, 143, 8]);
    },
  );

  test(
    'BIO-v7 unit keys use 448 vetted OX and supply ten-question friend duels',
    () {
      final ids = RevisedScience3F.unitsFor('생명과학').toList();
      expect(ids, [
        for (var i = 1; i <= 30; i++)
          'bio-v7:BIO-${i.toString().padLeft(2, '0')}',
      ]);
      expect(ids.map(RevisedScience3F.itemsFor).expand((v) => v).length, 448);
      for (final id in ids) {
        final questions = DuelQuestionFactory.build(
          subject: HomeworkSubject.science,
          stageIds: [id],
          count: 10,
          seed: 37,
        );
        expect(questions, hasLength(10), reason: id);
        expect(questions.map((q) => q.id).toSet(), hasLength(10));
      }
    },
  );

  testWidgets(
    'opens Biology from the actual science menu and exercises OX and original WebP',
    (t) async {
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
      final card = k('subject-lab-science-생명과학');
      await t.ensureVisible(card);
      await asyncOpen(t, k('biology-v7-map'), () => t.tap(card));
      final concept = k('biology-unit-BIO-01');
      await asyncOpen(
        t,
        find.byType(ElemStepConceptView),
        () => t.tap(concept),
      );
      await t.tap(k('elem-step-picker'));
      await t.pumpAndSettle();
      await t.tap(find.text('세포와 생명의 기준'));
      await t.pumpAndSettle();
      final art = k('biology-art-BIO-01-V01.webp');
      expect(art, findsNothing);
      final next = find.text('다음');
      for (var i = 0; i < 4 && art.evaluate().isEmpty; i++) {
        await t.tap(next);
        await t.pumpAndSettle();
      }
      expect(art, findsOneWidget);
      await t.tap(next);
      await t.pumpAndSettle();
      expect(art, findsNothing);
      Navigator.of(t.element(find.byType(ElemStepConceptView))).pop();
      await t.pumpAndSettle();
      await t.tap(k('biology-map-BIO-01-ox'));
      await t.pumpAndSettle();
      expect(
        t.widget<AssessmentScreen>(find.byType(AssessmentScreen)).items,
        hasLength(10),
      );
      expect(t.takeException(), isNull);
    },
  );
}
