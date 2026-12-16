import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_classroom.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

Future<void> _waitFor(
  WidgetTester tester,
  Finder finder,
  Future<void> Function() action,
) async {
  await tester.runAsync(() async {
    await action();
    await tester.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await tester.pump();
    }
  });
  expect(finder, findsOneWidget);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('timed science assessment submits unanswered items on expiry', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AssessmentScreen(
          unit: 'Test',
          mode: AssessmentMode.practice2,
          timeLimit: const Duration(seconds: 1),
          items: const [
            AssessmentItem(
              id: 'science-timeout',
              prompt: 'What changed?',
              explanation: 'Compare the two observations.',
              options: ['A', 'B'],
              correctOption: 0,
            ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('assessment-result')), findsOneWidget);
    expect(find.text('0 / 1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('assessment-review-0')));
    await tester.pumpAndSettle();
    expect(find.textContaining('미응답'), findsOneWidget);
  });

  testWidgets('SCI1 and SCI2 use ready unit lists and exact quotas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final grade in [1, 2]) {
      final open = find.byKey(ValueKey('science-range-mock-$grade'));
      await _waitFor(
        tester,
        open,
        () => tester.pumpWidget(
          MaterialApp(
            key: ValueKey(grade),
            home: ScienceTxtClassroom(grade: grade, fixedGrade: true),
          ),
        ),
      );
      final id = 'SCI$grade-01';
      final unit = find.byKey(ValueKey('range-mock-unit-$id'));
      await _waitFor(tester, unit, () => tester.tap(open));
      final start = find.byKey(const ValueKey('range-mock-start'));
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      await tester.tap(unit);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      final quotas = {'low': 1, 'middle': 0, 'high': 0};
      for (final entry in quotas.entries) {
        await tester.enterText(
          find.byKey(ValueKey('range-mock-count-${entry.key}')),
          '${entry.value}',
        );
      }
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(start).onPressed, isNotNull);
      await _waitFor(
        tester,
        find.byType(AssessmentScreen),
        () => tester.tap(start),
      );

      final screen = tester.widget<AssessmentScreen>(
        find.byType(AssessmentScreen),
      );
      expect(screen.items, hasLength(1));
      final item = screen.items.single;
      expect(item.id, startsWith('$id-'));
      expect(item.material, isNotNull);
      expect(find.byKey(const ValueKey('assessment-material')), findsOneWidget);

      expect(screen.timeLimit, const Duration(minutes: 2));
      expect(find.textContaining('남은 시간'), findsOneWidget);
      final selected = find.byKey(
        ValueKey('assessment-choice-${item.correctOption}'),
      );
      await tester.tap(selected);
      await tester.pump();
      await tester.tap(selected);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('assessment-feedback')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('assessment-next')));
      await tester.pumpAndSettle();
      expect(find.text('1 / 1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('assessment-review-0')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('assessment-feedback')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
