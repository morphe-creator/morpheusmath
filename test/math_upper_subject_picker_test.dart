import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_entry_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const dialog = ValueKey('math-lab-subject-dialog');
const open = ValueKey('math-lab-subject-open');
const all = ValueKey('math-lab-subject-all');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> mount(WidgetTester tester, Size view) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = view;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      ElemLabRecent.keyFor(middle: true): '7|m1-integer|중1-정수-01|개념정리',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(home: MidLabEntryScreen(
        enableSound: false,
        showSubjectPickerOnEntry: true,
        store: ElemProgressStore(prefs),
      )),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(dialog), findsOneWidget);
    return prefs;
  }

  test('the four projections use only their registered unit IDs, without overlap', () {
    final seen = <String>{};
    for (final subject in ElemHighSubject.values) {
      final grade = ElemCourses.forGrade(subject.grade)!;
      final subset = grade.units.where((u) => subject.unitIds.contains(u.id));
      expect(subset.map((u) => u.id).toSet(), subject.unitIds);
      for (final unit in subset) {
        expect(seen.add(unit.id), isTrue);
        expect(unit.allTrees, isNotEmpty);
        expect(unit.id, isNot(contains('-ai-')));
      }
    }
  });

  for (final subject in ElemHighSubject.values) {
    testWidgets('entry routes to '+subject.label+' and back without repeating the popup', (tester) async {
      final prefs = await mount(tester, subject == ElemHighSubject.geometry ? const Size(1100, 688) : const Size(892, 412));
      final choice = find.byKey(ValueKey('math-lab-subject-'+subject.name));
      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pumpAndSettle();
      final lesson = tester.widget<ElemCourseScreen>(find.byType(ElemCourseScreen));
      expect(lesson.subject, subject);
      expect(lesson.grade, subject.grade);
      expect(lesson.h3AiOnly, isFalse);
      expect(find.textContaining(subject.label+' · 개념정리와 연산'), findsOneWidget);
      expect(prefs.getString(ElemLabRecent.keyFor(middle: true)),
          '7|m1-integer|중1-정수-01|개념정리');
      final correct = ElemCourses.forGrade(subject.grade)!.units.firstWhere((u) => subject.unitIds.contains(u.id)).title;
      expect(find.text(correct), findsWidgets);
      final another = ElemCourses.forGrade(subject.grade)!.units.firstWhere((u) => !subject.unitIds.contains(u.id)).title;
      expect(find.text(another), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      expect(find.byType(ElemCourseScreen), findsNothing);
      expect(find.byKey(dialog), findsNothing);
      expect(find.byKey(open), findsOneWidget);
    });
  }

  testWidgets('grade selection survives and the chooser reopens on small landscape', (tester) async {
    await mount(tester, const Size(800, 360));
    await tester.tap(find.byKey(all));
    await tester.pumpAndSettle();
    expect(find.byKey(dialog), findsNothing);
    await tester.tap(find.byKey(open));
    await tester.pumpAndSettle();
    expect(find.byKey(dialog), findsOneWidget);
    await tester.tap(find.byKey(all));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mid-lab-grade-1')));
    await tester.pumpAndSettle();
    final course = tester.widget<ElemCourseScreen>(find.byType(ElemCourseScreen));
    expect(course.grade, 7);
    expect(course.subject, isNull);
    expect(tester.takeException(), isNull);
  });
}
