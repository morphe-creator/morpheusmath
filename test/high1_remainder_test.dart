import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_remainder_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_checklist.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_remainder.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<int> ints(String source) => RegExp(
  r'-?\d+',
).allMatches(source.replaceAll('−', '-')).map((m) => int.parse(m[0]!)).toList();

void main() {
  final tree = unitH1Remainder.trees.single;
  test('concept, prerequisite links and all 5 levels are wired', () {
    final p = tree.screens.first.lessonPlan as ElemLessonPlan;
    expect(p.steps, hasLength(5));
    expect(
      ElemPrereqChecklist.forUnit(
        unitH1Remainder.id,
      ).every((concept) => ElemPrereqChecklist.targetOf(concept) != null),
      isTrue,
    );
    expect(h1RemainderLadder.steps.map((step) => step.level.number), [
      2,
      3,
      4,
      5,
    ]);
    expect(
      h1RemainderLadder.steps.every((step) => step.guideScreens.isNotEmpty),
      isTrue,
    );
    expect(
      ElemAdvanced.unlocked(
        unitH1Remainder,
        h1RemainderLadder,
        5,
        (key) => key == '${tree.id}/adv4',
      ),
      isTrue,
    );
  });
  test(
    'the three basic generators supply unique practice separate from the examples',
    () {
      for (var i = 1; i <= 3; i++) {
        final problems = tree.stages[i].buildSet(Random(i), count: 30);
        expect(problems, hasLength(30));
        expect(problems.map((p) => p.prompt).toSet(), hasLength(30));
        for (final p in problems) {
          expect(p.twoPass!.workedExample!.prompt, isNot(p.prompt));
          final n = ints(p.prompt);
          if (i == 1) {
            final [k, c, minusRoot] = n;
            final root = -minusRoot;
            // The sign on the divisor may be displayed with a separating space.
            final actual = p.prompt.contains('x − ') ? root.abs() : -root.abs();
            expect(
              int.parse(p.answer),
              actual * actual * actual + k * actual + c,
            );
          } else if (i == 2) {
            final [leading, b, c, d, e] = n;
            final numerator = leading * e * e - b * e * d + c * d * d;
            expect(numerator, int.parse(p.answer) * d * d);
          } else {
            final expected = '${n[0] + 1}x + ${n[1]}';
            expect(p.answer, expected);
            expect(p.choices!.toSet(), hasLength(5));
          }
        }
      }
    },
  );
  test(
    'advanced answers match independent equations and polynomial reduction',
    () {
      for (final step in h1RemainderLadder.steps) {
        final random = Random(step.level.number);
        for (var i = 0; i < 80; i++) {
          final p = step.gen(random, i).problem;
          final n = ints(p.prompt), ans = int.parse(p.answer);
          switch (step.level.number) {
            case 2:
              final [c, a, r] = n;
              expect(a * a + ans * a + c, r);
            case 3:
              final [one, value1, minusOne, value2, subtractOne, t] = n;
              expect([one, minusOne, subtractOne], [1, -1, 1]);
              expect(2 * ans, (value1 - value2) * t + value1 + value2);
            case 4:
              final [a, k, b, c, one, t] = n;
              expect(one, 1);
              final coefficients = List<int>.filled(max(a, b) + 1, 0);
              coefficients[a] = 1;
              coefficients[b] += k;
              coefficients[0] = c;
              for (var j = coefficients.length - 1; j >= 2; j--) {
                coefficients[j - 1] -= coefficients[j];
                coefficients[j - 2] -= coefficients[j];
              }
              expect(coefficients[0] + t * coefficients[1], ans);
            case 5:
              final [lead, one, p1, minusOne, pm, sub, qAt, qValue, x] = n;
              expect([lead, one, minusOne, sub], [1, 1, -1, 1]);
              final b = (p1 - pm) ~/ 2 - 1;
              final fromQ =
                  ((qAt - 1) * qValue + p1) - qAt * qAt * qAt - b * qAt;
              final a = (fromQ - (p1 - 1 - b)) ~/ (qAt * qAt - 1);
              final c = p1 - 1 - b - a;
              expect(x * x * x + a * x * x + b * x + c, ans);
          }
        }
      }
    },
  );
  testWidgets('worked example and dialogue precede a different scored item', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1050, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ElemPracticeScreen(
            tree: tree,
            stageIndex: 1,
            random: Random(18),
            enableSound: false,
            questionCount: 10,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> press(String key) async {
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }

    final guide = find.byKey(const ValueKey('elem-twopass'));
    expect(guide, findsOneWidget);
    expect(find.textContaining('x³ + 2x + 1'), findsWidgets);
    await press('elem-twopass-explain');
    await press('elem-twopass-explain-next');
    await press('elem-twopass-explain-next');
    await press('elem-twopass-start');
    await press('elem-twopass-choice-0');
    await press('elem-twopass-next');
    await press('elem-twopass-choice-2');
    await press('elem-twopass-next');
    await press('elem-twopass-go');
    expect(guide, findsNothing);
    expect(find.textContaining('x³ + 2x + 1'), findsNothing);
  });
}
