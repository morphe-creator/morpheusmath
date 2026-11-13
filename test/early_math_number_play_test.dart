import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_number_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpPlay(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'early_math_streak_number_cards': 0,
      'early_math_streak_finger_count': 0,
      'early_math_streak_same_count': 0,
      'early_math_streak_number_picture': 0,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          soundEffectsEnabledProvider.overrideWithBuild(
            (ref, notifier) => false,
          ),
        ],
        child: const MaterialApp(home: EarlyMathNumberPlayScreen()),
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

  String readTile(WidgetTester tester) {
    return tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const Key('early-math-number-tile')),
            matching: find.byType(Text),
          ),
        )
        .data!;
  }

  test('다음 문제는 방금 숫자를 바로 반복하지 않는다', () {
    final random = Random(7);
    final seen = <int>{};
    int? previous;
    for (var i = 0; i < 20; i++) {
      final next = rollEarlyMathTarget(random, 5, avoid: previous);
      if (previous != null) expect(next, isNot(previous));
      expect(next, inInclusiveRange(1, 5));
      seen.add(next);
      previous = next;
    }
    expect(seen.length, greaterThan(1));
  });

  test('그림 보기는 서로 다른 4개이고 정답이 첫 칸에 고정되지 않는다', () {
    final random = Random(4);
    var leading = 0;
    for (var target = 1; target <= 5; target++) {
      for (var i = 0; i < 8; i++) {
        final choices = earlyMathPictureChoices(
          target: target,
          max: 5,
          random: random,
        );
        expect(choices, hasLength(4));
        expect(choices.toSet(), hasLength(4));
        expect(choices, contains(target));
        if (choices.first == target) leading++;
      }
    }
    expect(leading, lessThan(40));
  });

  testWidgets('숫자 카드의 정답이 계속 1로 머물지 않는다', (tester) async {
    await pumpPlay(tester);
    await tester.tap(find.text('숫자 카드'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();

    final seen = <String>{};
    for (var round = 0; round < 6; round++) {
      final value = readTile(tester);
      seen.add(value);
      final buttonValues = tester
          .widgetList(
            find.byWidgetPredicate((widget) {
              final key = widget.key;
              return key is ValueKey<String> &&
                  key.value.startsWith('early-math-answer-');
            }),
          )
          .map(
            (widget) => int.parse(
              (widget.key! as ValueKey<String>).value.replaceFirst(
                'early-math-answer-',
                '',
              ),
            ),
          )
          .toList();
      expect(buttonValues.first, 1);
      expect(
        buttonValues,
        List<int>.generate(buttonValues.length, (index) => index + 1),
      );
      expect(buttonValues.length, anyOf(5, 10));
      expect(buttonValues, contains(int.parse(value)));
      await tapVisible(
        tester,
        find.byKey(ValueKey('early-math-answer-$value')),
      );
      await tapVisible(tester, find.text('정답 확인'));
      await tapVisible(tester, find.text('다음 숫자'));
    }
    expect(seen.length, greaterThan(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('숫자 카드는 정답을 두 번 누르면 확정된다', (tester) async {
    await pumpPlay(tester);
    await tester.tap(find.text('숫자 카드'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();
    final value = readTile(tester);
    final answer = find.byKey(ValueKey('early-math-answer-$value'));
    await tapVisible(tester, answer);
    expect(find.text('다음 숫자'), findsNothing);
    expect(find.text('정답이면 한 번 더 눌러 줘요.'), findsOneWidget);
    await tapVisible(tester, answer);
    expect(find.text('다음 숫자'), findsOneWidget);
  });

  testWidgets('그림 정답 카드가 첫 칸에 고정되지 않는다', (tester) async {
    await pumpPlay(tester);
    await tester.tap(find.text('숫자와 그림'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10개'));
    await tester.pumpAndSettle();

    final slots = <int>{};
    for (var round = 0; round < 8; round++) {
      final target = int.parse(readTile(tester));
      final order = tester
          .widgetList(
            find.byWidgetPredicate((widget) {
              final key = widget.key;
              return key is ValueKey<String> &&
                  key.value.startsWith('early-math-picture-');
            }),
          )
          .map(
            (widget) => int.parse(
              (widget.key! as ValueKey<String>).value.replaceFirst(
                'early-math-picture-',
                '',
              ),
            ),
          )
          .toList();
      expect(order, hasLength(4));
      expect(order.toSet(), hasLength(4));
      expect(order, contains(target));
      slots.add(order.indexOf(target));
      await tapVisible(
        tester,
        find.byKey(ValueKey('early-math-picture-$target')),
      );
      await tapVisible(tester, find.text('정답 확인'));
      await tapVisible(tester, find.text('다음 숫자'));
    }
    expect(slots.length, greaterThan(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('문제는 왼쪽, 보기는 오른쪽이고 화면을 밀지 않는다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final size in const [
      Size(360, 640),
      Size(800, 360),
      Size(900, 540),
      Size(1280, 800),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await pumpPlay(tester);
      _expectNumberSplit(tester);
      expect(tester.takeException(), isNull);
    }

    await tester.binding.setSurfaceSize(const Size(900, 540));
    await pumpPlay(tester);
    for (final mode in ['손가락 세기', '같은 개수', '숫자와 그림']) {
      await tester.tap(find.text(mode));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('10개'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      _expectNumberSplit(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('놀이 바꾸기'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
  });
}

void _expectNumberSplit(WidgetTester tester) {
  final question = find.byWidgetPredicate((widget) {
    if (widget is! Text) return false;
    final data = widget.data ?? '';
    return data.contains('찾아 봐') || data.contains('연결해 봐');
  });
  final choices = find.textContaining('골라 봐');
  expect(question, findsOneWidget);
  expect(choices, findsOneWidget);
  final questionRect = tester.getRect(question);
  final choiceRect = tester.getRect(choices);
  expect(questionRect.left, lessThan(choiceRect.left));
  expect(choiceRect.top, lessThan(questionRect.bottom));
  for (final state in tester.stateList<ScrollableState>(
    find.descendant(
      of: find.byKey(const Key('early-math-number-split')),
      matching: find.byType(Scrollable),
    ),
  )) {
    expect(state.position.maxScrollExtent, 0);
  }
}
