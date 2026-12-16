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
    '16 reviewed politics lessons load without joining ranked content',
    () async {
      useCareerSourceAssetsIfRequested();
      const course = socialPoliticsPreviewCourse;
      expect(isSocialElectiveAvailable(course), isTrue);
      expect(socialElectiveCourses.containsKey(course), isFalse);
      final chapters = await loadSocialElectiveCatalog(rootBundle, course);
      expect(chapters.map((chapter) => chapter.id), [
        'POL-01',
        'POL-02',
        'POL-03',
        'POL-04',
        'POL-05',
        'POL-06',
        'POL-07',
        'POL-08',
        'POL-09',
        'POL-10',
        'POL-11',
        'POL-12',
        'POL-13',
        'POL-14',
        'POL-15',
        'POL-16',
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
          hasLength(chapter.id == 'POL-07' ? 2 : 1),
        );
        if (chapter.id == 'POL-05') {
          final figure =
              lessonBeats.map((beat) => beat.figure).nonNulls.first
                  as ElemTableFigure;
          expect(figure.rows.map((row) => row.first), ['투입', '결정', '산출', '환류']);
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
        final expanded = {'POL-07', 'POL-10'}.contains(chapter.id);
        for (final (stage, count) in [
          (PracticeStage.evidence, 3),
          (PracticeStage.practicalOne, expanded ? 3 : 2),
          (PracticeStage.practicalTwo, expanded ? 3 : 2),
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
      final course = key('subject-lab-social-정치');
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
      await waitFor(t, key('social-elective-unit-POL-01'));
      expect(key('social-elective-unit-POL-17'), findsNothing);
      final courseMap = find
          .descendant(
            of: find.byType(SocialElectiveClassroom),
            matching: find.byType(Scrollable),
          )
          .first;
      final last = key('social-elective-unit-POL-16');
      await t.scrollUntilVisible(last, 260, scrollable: courseMap);
      await Scrollable.ensureVisible(t.element(last), alignment: .5);
      await t.pumpAndSettle();
      final concept = key('social-elective-map-POL-16-concept');
      await Scrollable.ensureVisible(t.element(concept), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(concept);
      await waitFor(t, find.byType(SocialConceptDialogueScreen));
      Navigator.of(t.element(find.byType(SocialConceptDialogueScreen))).pop();
      await t.pumpAndSettle();
      final ox = key('social-elective-map-POL-16-ox');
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
