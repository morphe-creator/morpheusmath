import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_course_screen.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/elem_science_adapter.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/self_contained.dart';
import 'package:morpheusmath/features/worksheet_export/src/model/worksheet_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'six courses retain canonical IDs and nonempty standalone export pools',
    () {
      for (final course in ElemScienceCourses.all) {
        final units = elementaryScienceWorksheetUnits(course);
        final groups = learningTreeWorksheetGroups(
          LearningPassSubjects.elemScience(course.grade),
          units,
        );
        expect(groups, hasLength(1));
        expect(units.map((u) => u.id), course.units.map((u) => u.id));
        for (final unit in units) {
          final probs = unit.sources
              .whereType<FixedProblemSource>()
              .expand((source) => source.problems)
              .toList();
          expect(probs.length, greaterThanOrEqualTo(5), reason: unit.id);
          expect(probs.where(needsMissingMaterial), isEmpty);
        }
      }
    },
  );
  for (final button in ['모의시험 보기', '학습지 만들기']) {
    testWidgets('course opens $button range chooser', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      t.view.physicalSize = const Size(360, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: ElemScienceCourseScreen(course: ElemScienceCourses.grade4),
          ),
        ),
      );
      await t.pumpAndSettle();
      final f = find.text(button);
      expect(f, findsOneWidget);
      await t.tap(f);
      await t.pumpAndSettle();
      expect(
        find.text(ElemScienceCourses.grade4.units.first.title),
        findsWidgets,
      );
      expect(t.takeException(), isNull);
    });
  }
}
