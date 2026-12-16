import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'career_preview_asset_fixture.dart';

Finder key(String value) => find.byKey(ValueKey(value));

Future<void> waitFor(WidgetTester t, Finder target) async {
  await t.pump();
  await t.runAsync(() async {
    for (var i = 0; i < 80 && target.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
    }
  });
  await t.pumpAndSettle();
  expect(target, findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    '15 reviewed Korean geography inquiry lessons load without joining ranked content',
    () async {
      useCareerSourceAssetsIfRequested();
      const course = socialKoreanGeographyPreviewCourse;
      expect(isSocialElectiveAvailable(course), isTrue);
      expect(socialElectiveCourses.containsKey(course), isFalse);
      final chapters = await loadSocialElectiveCatalog(rootBundle, course);
      expect(chapters.map((chapter) => chapter.id), [
        'KGT-01',
        'KGT-02',
        'KGT-03',
        'KGT-04',
        'KGT-05',
        'KGT-06',
        'KGT-07',
        'KGT-08',
        'KGT-09',
        'KGT-10',
        'KGT-11',
        'KGT-12',
        'KGT-13',
        'KGT-14',
        'KGT-15',
      ]);
      for (final chapter in chapters) {
        final unit = await loadSocialElectiveUnit(
          rootBundle,
          course,
          chapter.id,
        );
        expect(unit.plan.unitId, chapter.id);
        expect(
          unit.plan.steps,
          hasLength(8),
        ); // Intro plus seven authored steps.
        expect(unit.plan.steps.first.type, 'intro');
        final lessonBeats = unit.plan.steps
            .skip(1)
            .expand((step) => step.beats);
        expect(lessonBeats.where((beat) => beat.prompt != null), hasLength(6));
        expect(
          lessonBeats.where((beat) => beat.figure != null),
          hasLength(chapter.id == 'KGT-12' ? 2 : 1),
        );
        if (chapter.id == 'KGT-12' || chapter.id == 'KGT-13') {
          final figure =
              lessonBeats.map((beat) => beat.figure).nonNulls.first
                  as ElemExternalFigure;
          final key = 'assets/social/electives_2022/${chapter.id}_F04.webp';
          expect(figure.args.first, key);
          expect((await rootBundle.load(key)).lengthInBytes, greaterThan(1000));
        }
        final ox = unit.items(PracticeStage.ox);
        expect(ox, hasLength(10));
        expect(ox.where((item) => item.isTrue), hasLength(5));
        expect(
          ox
              .where((item) => !item.isTrue)
              .every((item) => item.correction?.isNotEmpty ?? false),
          isTrue,
        );
        final practicalCount =
            (chapter.id == 'KGT-06' || chapter.id == 'KGT-12') ? 3 : 2;
        for (final (stage, count) in [
          (PracticeStage.evidence, 3),
          (PracticeStage.practicalOne, practicalCount),
          (PracticeStage.practicalTwo, practicalCount),
        ]) {
          final items = unit.items(stage);
          expect(items, hasLength(count));
          expect(
            items.every(
              (item) => item.material != null && item.explanation.isNotEmpty,
            ),
            isTrue,
          );
        }
      }
    },
  );

  testWidgets(
    'social lab opens the preview and launches lesson and assessment',
    (t) async {
      useCareerSourceAssetsIfRequested();
      SharedPreferences.setMockInitialValues({});
      await t.binding.setSurfaceSize(const Size(1280, 820));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        const MaterialApp(
          home: SubjectLabEntryScreen(kind: SubjectLabKind.social),
        ),
      );
      await t.pumpAndSettle();
      final course = key('subject-lab-social-한국지리 탐구');
      final scroll = find
          .descendant(
            of: key('subject-lab-scroll-social'),
            matching: find.byType(Scrollable),
          )
          .first;
      await t.scrollUntilVisible(course, 220, scrollable: scroll);
      await Scrollable.ensureVisible(t.element(course), alignment: .5);
      await t.pumpAndSettle();
      expect(course.hitTestable(), findsOneWidget);
      await t.tap(course);
      await waitFor(t, key('social-elective-unit-KGT-01'));
      expect(key('social-elective-unit-KGT-16'), findsNothing);
      final courseMap = find
          .descendant(
            of: find.byType(SocialElectiveClassroom),
            matching: find.byType(Scrollable),
          )
          .first;
      final last = key('social-elective-unit-KGT-15');
      await t.scrollUntilVisible(last, 260, scrollable: courseMap);
      await Scrollable.ensureVisible(t.element(last), alignment: .5);
      await t.pumpAndSettle();
      final concept = key('social-elective-map-KGT-15-concept');
      await Scrollable.ensureVisible(t.element(concept), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(concept);
      await waitFor(t, find.byType(SocialConceptDialogueScreen));
      Navigator.of(t.element(find.byType(SocialConceptDialogueScreen))).pop();
      await t.pumpAndSettle();
      final ox = key('social-elective-map-KGT-15-ox');
      await Scrollable.ensureVisible(t.element(ox), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(ox);
      await waitFor(t, find.byType(AssessmentScreen));
      expect(
        t.widget<AssessmentScreen>(find.byType(AssessmentScreen)).items,
        hasLength(10),
      );
      expect(t.takeException(), isNull);
    },
  );
}
