import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  test('all 17 units load and keep the four assessment stages', () async {
    const course = '윤리와 사상';
    expect(isSocialElectiveAvailable(course), isTrue);
    expect(socialElectiveCourses.containsKey(course), isFalse);
    final chapters = await loadSocialElectiveCatalog(rootBundle, course);
    expect(chapters.map((c) => c.id), [
      for (var i = 1; i <= 17; i++) 'THT-${i.toString().padLeft(2, '0')}',
    ]);
    var count = 0;
    for (final chapter in chapters) {
      final unit = await loadSocialElectiveUnit(rootBundle, course, chapter.id);
      expect(unit.plan.unitId, chapter.id);
      final chapterNo = int.parse(chapter.id.substring(4));
      expect(
        unit.recap!.items.length,
        chapterNo <= 5 ? greaterThanOrEqualTo(6) : 5,
      );
      count += unit.bank.statementPool(PracticeStage.ox).length;
      final image = await rootBundle.load(unit.recap!.imagePath);
      expect(image.lengthInBytes, greaterThan(1000));
      for (final stage in PracticeStage.values) {
        final items = unit.items(stage);
        expect(items, isNotEmpty);
        if (stage == PracticeStage.ox) {
          expect(items, hasLength(10));
          expect(items.where((i) => i.isTrue), hasLength(5));
        }
        if (stage == PracticeStage.evidence) {
          expect(items.every((i) => i.material != null), isTrue);
        }
        if (stage == PracticeStage.practicalOne ||
            stage == PracticeStage.practicalTwo) {
          expect(
            items.every(
              (i) => i.options.length == 5 && i.correctOption != null,
            ),
            isTrue,
          );
        }
      }
      if (chapter.id == 'THT-02') {
        expect(
          unit
              .items(PracticeStage.practicalTwo)
              .any((i) => i.id == 'THT-02-F13' && i.correctOption == 3),
          isTrue,
        );
      }
    }
    expect(count, 240);
  });

  test(
    'ethics classroom balances OX without alternating predictable answers',
    () async {
      final chapters = await loadSocialElectiveCatalog(
        rootBundle,
        socialEthicsCourse,
      );
      for (final chapter in chapters) {
        final unit = await loadSocialElectiveUnit(
          rootBundle,
          socialEthicsCourse,
          chapter.id,
        );
        final layouts = <String>{};
        for (var round = 0; round < 8; round++) {
          final items = unit.items(PracticeStage.ox, round: round);
          final truth = items.map((item) => item.isTrue).toList();
          expect(truth.length, 10, reason: chapter.id);
          expect(truth.where((value) => value).length, 5, reason: chapter.id);
          expect(
            [for (var i = 1; i < truth.length; i++) truth[i] == truth[i - 1]],
            contains(true),
            reason: chapter.id,
          );
          layouts.add(truth.map((value) => value ? 'O' : 'X').join());
        }
        expect(layouts.length, greaterThan(1), reason: chapter.id);
      }
    },
  );

  testWidgets(
    'social lab opens the preview and launches lesson and assessment',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      await t.binding.setSurfaceSize(const Size(1280, 820));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        const MaterialApp(
          home: SubjectLabEntryScreen(kind: SubjectLabKind.social),
        ),
      );
      await t.pumpAndSettle();
      final course = key('subject-lab-social-윤리와 사상');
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
      await waitFor(t, key('social-elective-unit-THT-03'));
      expect(find.text('윤리와 사상 · 2022 개정'), findsOneWidget);
      expect(key('social-elective-unit-THT-18'), findsNothing);
      final courseMap = find
          .descendant(
            of: find.byType(SocialElectiveClassroom),
            matching: find.byType(Scrollable),
          )
          .first;
      final last = key('social-elective-unit-THT-17');
      await t.scrollUntilVisible(last, 260, scrollable: courseMap);
      await Scrollable.ensureVisible(t.element(last), alignment: .5);
      await t.pumpAndSettle();
      final concept = key('social-elective-map-THT-17-concept');
      await Scrollable.ensureVisible(t.element(concept), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(concept);
      await waitFor(t, find.byType(SocialConceptDialogueScreen));
      Navigator.of(t.element(find.byType(SocialConceptDialogueScreen))).pop();
      await t.pumpAndSettle();
      final ox = key('social-elective-map-THT-17-ox');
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
