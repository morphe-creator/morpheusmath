import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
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
    '12 reviewed urban future inquiry lessons load without joining ranked content',
    () async {
      useCareerSourceAssetsIfRequested();
      const course = socialUrbanFuturePreviewCourse;
      expect(isSocialElectiveAvailable(course), isTrue);
      expect(socialElectiveCourses.containsKey(course), isFalse);
      final chapters = await loadSocialElectiveCatalog(rootBundle, course);
      expect(chapters.map((chapter) => chapter.id), [
        'UFT-01',
        'UFT-02',
        'UFT-03',
        'UFT-04',
        'UFT-05',
        'UFT-06',
        'UFT-07',
        'UFT-08',
        'UFT-09',
        'UFT-10',
        'UFT-11',
        'UFT-12',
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
        final lessonNumber = int.parse(chapter.id.substring(4));
        expect(
          lessonBeats.where((beat) => beat.figure != null),
          hasLength(lessonNumber < 10 ? 1 : 2),
        );
        if (lessonNumber >= 10) {
          expect(
            unit.plan.steps.last.beats.where((beat) => beat.figure != null),
            hasLength(1),
          );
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
            (chapter.id == 'UFT-09' || chapter.id == 'UFT-11') ? 3 : 2;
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
      final course = key('subject-lab-social-도시의 미래 탐구');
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
      await waitFor(t, key('social-elective-unit-UFT-01'));
      expect(key('social-elective-unit-UFT-13'), findsNothing);
      final courseMap = find
          .descendant(
            of: find.byType(SocialElectiveClassroom),
            matching: find.byType(Scrollable),
          )
          .first;
      final last = key('social-elective-unit-UFT-12');
      await t.scrollUntilVisible(last, 260, scrollable: courseMap);
      await Scrollable.ensureVisible(t.element(last), alignment: .5);
      await t.pumpAndSettle();
      final concept = key('social-elective-map-UFT-12-concept');
      await Scrollable.ensureVisible(t.element(concept), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(concept);
      await waitFor(t, find.byType(SocialConceptDialogueScreen));
      Navigator.of(t.element(find.byType(SocialConceptDialogueScreen))).pop();
      await t.pumpAndSettle();
      final ox = key('social-elective-map-UFT-12-ox');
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
