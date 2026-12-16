import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/templates/source_blocks/source_blocks.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'four approved courses resolve all 52 bundled units and question banks',
    () async {
      var units = 0;
      var items = 0;
      for (final course in socialElectiveCourses.keys) {
        final chapters = await loadSocialElectiveCatalog(rootBundle, course);
        units += chapters.length;
        for (final chapter in chapters) {
          final unit = await loadSocialElectiveUnit(
            rootBundle,
            course,
            chapter.id,
          );
          expect(unit.plan.unitId, chapter.id);
          items += unit.bank.statements.length + unit.bank.questions.length;
          for (final stage in PracticeStage.values) {
            final offered = unit.items(stage, round: 2026);
            expect(offered, isNotEmpty, reason: '${chapter.id}/$stage');
            expect(offered.map((e) => e.id).toSet().length, offered.length);
            if (stage == PracticeStage.ox) {
              expect(offered, hasLength(10));
              expect(offered.where((e) => e.isTrue), hasLength(5));
              expect(
                offered
                    .where((e) => !e.isTrue)
                    .every((e) => e.correction != null),
                isTrue,
              );
            }
            if (stage == PracticeStage.evidence) {
              expect(offered.every((e) => e.material != null), isTrue);
            }
            if (stage == PracticeStage.practicalTwo ||
                stage == PracticeStage.practicalOne) {
              expect(
                offered.every(
                  (e) => e.correctOption != null && e.options.length == 5,
                ),
                isTrue,
              );
            }
          }
          if (chapter.id == 'SAC-01') {
            expect(unit.recap, isNotNull);
            expect(
              unit
                  .items(PracticeStage.practicalTwo)
                  .any((e) => e.prompt.contains('〈보기〉')),
              isTrue,
            );
          }
        }
      }
      expect(units, 52);
      expect(items, 3235);
      final worldFive = await rootBundle.loadString(
        '${socialElectiveAssets}WHI-05.txt',
      );
      expect(worldFive, contains('이 돈은 정부가 그해 세금으로 거둔 돈과는 달라요.'));
      expect(worldFive, isNot(contains('이 돈은 조세로 그해 세금으로')));
    },
  );

  testWidgets(
    'social lab opens elective unit dialogue and assessment with its source card',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(
          home: SubjectLabEntryScreen(kind: SubjectLabKind.social),
        ),
      );
      await tester.pumpAndSettle();
      final course = find.byKey(const ValueKey('subject-lab-social-사회와 문화'));
      await tester.scrollUntilVisible(
        course,
        220,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('subject-lab-scroll-social')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(course);
      await tester.tap(course);
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 160)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SocialElectiveClassroom), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('social-elective-unit-SAC-01')),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 160)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('social-elective-concept')));
      await tester.pumpAndSettle();
      expect(find.byType(SocialConceptDialogueScreen), findsOneWidget);
      Navigator.of(
        tester.element(find.byType(SocialConceptDialogueScreen)),
      ).pop();
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('social-elective-stage-evidence')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AssessmentScreen), findsOneWidget);
      expect(find.byType(PracticeSourceView), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
