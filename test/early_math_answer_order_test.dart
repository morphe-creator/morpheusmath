import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/early_math_curriculum.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_counting_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_compare_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_shape_play_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_skip_count_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('세기 보기는 네 개까지 겹치지 않고 정답 위치가 섞인다', () {
    final random = Random(17);
    final slots = <int>{};
    for (var answer = 1; answer <= 10; answer++) {
      final choices = earlyMathCountChoices(
        answer: answer,
        max: 10,
        random: random,
      );
      expect(choices, hasLength(4));
      expect(choices.toSet(), hasLength(4));
      expect(choices, contains(answer));
      slots.add(choices.indexOf(answer));
    }
    expect(slots.length, greaterThan(1));
    for (final max in [2, 3]) {
      final small = earlyMathCountChoices(
        answer: 1,
        max: max,
        random: Random(1),
      );
      expect(small, hasLength(4));
      expect(small.toSet(), hasLength(4));
      expect(small, contains(1));
    }
  });

  test('비교 문제에는 더 많은 쪽과 더 적은 쪽 질문이 고르게 섞인다', () {
    final random = Random(23);
    var less = 0;
    var more = 0;
    EarlyMathCompareProblem? previous;
    for (var i = 0; i < 100; i++) {
      final problem = rollEarlyMathCompare(
        random: random,
        previousLeft: previous?.left,
        previousRight: previous?.right,
      );
      expect(problem.left, inInclusiveRange(1, 5));
      expect(problem.right, inInclusiveRange(1, 5));
      if (previous != null) {
        expect((
          problem.left,
          problem.right,
        ), isNot((previous.left, previous.right)));
      }
      if (problem.asksLess) {
        less++;
        expect(problem.prompt, '어느 쪽이 더 적을까?');
      } else {
        more++;
        expect(problem.prompt, '어느 쪽이 더 많을까?');
      }
      previous = problem;
    }
    expect(less, inInclusiveRange(35, 65));
    expect(more, inInclusiveRange(35, 65));
  });

  test('모양 이름은 바로 앞에서 고른 이름을 반복하지 않는다', () {
    final random = Random(3);
    const names = ['동그라미', '세모', '네모'];
    final seen = <String>{};
    String? previous;
    for (var i = 0; i < 12; i++) {
      final next = rollEarlyMathLabel(random, names, avoid: previous);
      if (previous != null) expect(next, isNot(previous));
      expect(names, contains(next));
      seen.add(next);
      previous = next;
    }
    expect(seen.length, greaterThan(1));
  });

  test('뛰어세기 빈칸 보기는 섞이고 바로 같은 답을 반복하지 않는다', () {
    final random = Random(5);
    var leading = 0;
    for (final step in [2, 5, 10]) {
      int? previous;
      for (var i = 0; i < 8; i++) {
        final problem = rollEarlyMathSkip(
          random: random,
          step: step,
          avoidAnswer: previous,
        );
        expect(problem.terms.where((term) => term == null), hasLength(1));
        expect(problem.choices, hasLength(4));
        expect(problem.choices.toSet(), hasLength(4));
        expect(problem.choices, contains(problem.answer));
        expect(problem.answer % step, 0);
        if (previous != null) expect(problem.answer, isNot(previous));
        if (problem.choices.first == problem.answer) leading++;
        previous = problem.answer;
      }
    }
    expect(leading, lessThan(24));
  });

  test('뛰어세기는 하나부터 열까지 세기 다음에 있다', () {
    final units = EarlyMathCurriculum.unitsFor(EarlyMathStage.preschool);
    expect(units.map((unit) => unit.id).toList(), [
      'early-number-01',
      'early-number-02',
      'early-number-12',
      'early-number-03',
      'early-number-04',
      'early-number-13',
    ]);
    expect(units.last.title, '시계 읽기');
    expect(units[2].title, '뛰어세기');
    expect(units.last.activities, isNot(contains('몇 시간 몇 분 뒤')));
    final grade2 = EarlyMathCurriculum.unitsFor(EarlyMathStage.grade2);
    expect(
      grade2.singleWhere((unit) => unit.id == 'early-number-10').activities,
      contains('몇 시간 몇 분 뒤'),
    );
  });

  Future<void> pumpPlay(WidgetTester tester, Widget screen) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          soundEffectsEnabledProvider.overrideWithBuild(
            (ref, notifier) => false,
          ),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  List<String> keysStarting(WidgetTester tester, String prefix) {
    return tester
        .widgetList(
          find.byWidgetPredicate((widget) {
            final key = widget.key;
            return key is ValueKey<String> && key.value.startsWith(prefix);
          }),
        )
        .map(
          (widget) =>
              (widget.key! as ValueKey<String>).value.replaceFirst(prefix, ''),
        )
        .toList();
  }

  testWidgets('빠진 숫자의 정답이 왼쪽 첫 칸에 고정되지 않는다', (tester) async {
    await pumpPlay(tester, const EarlyMathCountingScreen());
    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('빠진 숫자'));
    await tester.pumpAndSettle();

    final slots = <int>{};
    for (var round = 0; round < 6; round++) {
      final answer = int.parse(
        keysStarting(tester, 'early-math-count-answer-').single,
      );
      final choices = keysStarting(
        tester,
        'early-math-count-choice-',
      ).map(int.parse).toList();
      expect(choices, hasLength(4));
      expect(choices.toSet(), hasLength(4));
      expect(choices, contains(answer));
      slots.add(choices.indexOf(answer));
      await tapVisible(
        tester,
        find.byKey(ValueKey('early-math-count-choice-$answer')),
      );
      await tapVisible(tester, find.text('정답 확인'));
      await tapVisible(tester, find.text('다음 문제'));
    }
    expect(slots.length, greaterThan(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('하나씩 세기는 모두 누른 뒤 개수 보기를 골라야 정답 처리된다', (tester) async {
    await pumpPlay(tester, const EarlyMathCountingScreen());
    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();

    final answer = find.text('🍎').evaluate().length;
    expect(answer, greaterThan(0));
    for (var i = 0; i < answer; i++) {
      await tester.tap(find.text('🍎').first);
      await tester.pump();
    }

    expect(find.text('모두 몇 개였을까?'), findsOneWidget);
    final choices = keysStarting(
      tester,
      'early-math-count-choice-',
    ).map(int.parse).toList();
    expect(choices, hasLength(4));
    expect(choices.toSet(), hasLength(4));
    expect(choices, contains(answer));
    expect(find.text('다음 문제'), findsNothing);

    await tapVisible(
      tester,
      find.byKey(ValueKey('early-math-count-choice-$answer')),
    );
    await tapVisible(tester, find.text('정답 확인'));
    expect(find.text('정답이야! $answer개야.'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('early_math_streak_tap_and_count'), 1);
  });

  testWidgets('모양 찾기의 첫 문제가 동그라미에 고정되지 않는다', (tester) async {
    await pumpPlay(tester, const EarlyMathShapePlayScreen());
    await tester.tap(find.text('모양 찾기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();

    final seen = <String>{};
    for (var round = 0; round < 4; round++) {
      final shape = keysStarting(tester, 'early-math-shape-target-').single;
      seen.add(shape);
      await tapVisible(tester, find.text(shape));
      await tapVisible(tester, find.text('정답 확인'));
      await tapVisible(tester, find.text('다음'));
    }
    expect(seen.length, greaterThan(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('뛰어세기 정답 카드가 첫 칸에 고정되지 않는다', (tester) async {
    await pumpPlay(tester, const EarlyMathSkipCountScreen());
    expect(find.text('몇 씩 뛰어 셀까?'), findsOneWidget);
    expect(find.text('둘씩 뛰어 세어요'), findsNothing);
    expect(find.text('다섯씩 뛰어 세어요'), findsNothing);
    expect(find.text('열씩 뛰어 세어요'), findsNothing);
    await tester.tap(find.text('2씩'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();
    expect(find.text('몇 씩 뛰어 셀까?'), findsNothing);
    expect(find.text('2씩 뛰어세기'), findsOneWidget);
    expect(find.text('2씩 뛰어 세어 봐'), findsNothing);

    final slots = <int>{};
    final answers = <int>{};
    for (var round = 0; round < 6; round++) {
      final answer = int.parse(
        keysStarting(tester, 'early-math-skip-answer-').single,
      );
      final choices = keysStarting(
        tester,
        'early-math-skip-choice-',
      ).map(int.parse).toList();
      expect(choices, hasLength(4));
      expect(choices.toSet(), hasLength(4));
      expect(choices, contains(answer));
      slots.add(choices.indexOf(answer));
      answers.add(answer);
      await tapVisible(
        tester,
        find.byKey(ValueKey('early-math-skip-choice-$answer')),
      );
      if (round == 0) {
        expect(find.text('한 번 더 정답을 눌러봐.'), findsOneWidget);
        expect(find.text('정답이면 한 번 더 눌러 줘요.'), findsNothing);
        expect(find.text('다음 수'), findsNothing);
      }
      await tapVisible(tester, find.text('정답 확인'));
      expect(find.text('다음 수'), findsOneWidget);
      await tapVisible(tester, find.text('다음 수'));
    }
    expect(slots.length, greaterThan(1));
    expect(answers.length, greaterThan(1));
    expect(tester.takeException(), isNull);
  });
}
