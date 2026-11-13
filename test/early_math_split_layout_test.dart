import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_clock_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_compare_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_counting_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_shape_play_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_skip_count_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const sizes = <Size>[
    Size(360, 640),
    Size(800, 360),
    Size(900, 540),
    Size(1280, 800),
  ];

  testWidgets('세기 놀이는 문제가 왼쪽, 해설이 오른쪽이고 화면을 밀지 않는다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, const EarlyMathCountingScreen());
    await tester.tap(find.text('10'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('10개'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    for (final size in sizes) {
      await tester.binding.setSurfaceSize(size);
      await tester.pump();
      _expectLeft(
        tester,
        const Key('early-math-count-split'),
        find.text('사물을 하나씩 눌러 봐.'),
        find.textContaining('세었어'),
      );
      _expectStill(tester, const Key('early-math-count-split'));
    }

    await tester.binding.setSurfaceSize(const Size(900, 540));
    await tester.pump();
    for (final mode in ['빠진 숫자', '개수 고르기']) {
      await tester.tap(find.text(mode));
      await tester.pump();
      final prompt = mode == '빠진 숫자' ? '빠진 숫자를 찾아 봐.' : '그림은 모두 몇 개일까?';
      _expectLeft(
        tester,
        const Key('early-math-count-split'),
        find.text(prompt),
        find.text('알맞은 숫자를 골라 봐'),
      );
      _expectStill(tester, const Key('early-math-count-split'));
    }

    final stars = tester.widgetList(find.text('⭐')).length;
    await tester.tap(find.byKey(ValueKey('early-math-count-choice-$stars')));
    await tester.pump();
    await tester.tap(find.text('정답 확인'));
    await tester.pump();
    _expectLeft(
      tester,
      const Key('early-math-count-split'),
      find.text('그림은 모두 몇 개일까?'),
      find.text('정답이야! $stars개야.'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('뛰어세기는 문제가 왼쪽, 해설이 오른쪽이고 첫 누름에 밀리지 않는다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, const EarlyMathSkipCountScreen());
    await tester.tap(find.text('2씩'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('10개'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    for (final size in sizes) {
      await tester.binding.setSurfaceSize(size);
      await tester.pump();
      _expectLeft(
        tester,
        const Key('early-math-skip-split'),
        find.text('빈칸에 들어갈 수를 찾아 봐'),
        find.byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> &&
              key.value.startsWith('early-math-skip-choice-');
        }),
      );
      _expectStill(tester, const Key('early-math-skip-split'));
    }

    await tester.binding.setSurfaceSize(const Size(900, 540));
    await tester.pump();
    final before = tester.getTopLeft(find.text('빈칸에 들어갈 수를 찾아 봐'));
    final answer = _keySuffix(tester, 'early-math-skip-answer-').single;
    await tester.tap(find.byKey(ValueKey('early-math-skip-choice-$answer')));
    await tester.pump();
    final after = tester.getTopLeft(find.text('한 번 더 정답을 눌러봐.'));
    expect((after.dy - before.dy).abs(), lessThan(1));
    expect(find.text('다음 수'), findsNothing);
    expect(find.text('정답이면 한 번 더 눌러 줘요.'), findsNothing);
    await tester.tap(find.text('정답 확인'));
    await tester.pump();
    _expectLeft(
      tester,
      const Key('early-math-skip-split'),
      find.byKey(ValueKey('early-math-skip-answer-$answer')),
      find.text('정답이야!'),
    );
    expect(find.text('다음 수'), findsOneWidget);
    expect(find.text('정답 확인'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('비교 놀이는 묶음이 왼쪽, 보기와 해설이 오른쪽이다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, const EarlyMathCompareScreen());
    await tester.tap(find.text('10개'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    for (final size in sizes) {
      await tester.binding.setSurfaceSize(size);
      await tester.pump();
      _expectLeft(
        tester,
        const Key('early-math-compare-split'),
        find.byKey(const Key('early-math-compare-mark-왼쪽')),
        find.text('왼쪽이에요'),
      );
      _expectStill(tester, const Key('early-math-compare-split'));
    }

    await tester.binding.setSurfaceSize(const Size(900, 540));
    await tester.pump();
    await tester.tap(find.text('왼쪽이에요'));
    await tester.pump();
    await tester.tap(find.text('정답 확인'));
    await tester.pump();
    _expectLeft(
      tester,
      const Key('early-math-compare-split'),
      find.byKey(const Key('early-math-compare-mark-왼쪽')),
      find.byWidgetPredicate((widget) {
        if (widget is! Text) return false;
        final data = widget.data ?? '';
        return data == '정답이야!' || data == '괜찮아. 다시 세어 보자.';
      }),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('모양과 위치는 문제가 왼쪽, 보기와 해설이 오른쪽이다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, const EarlyMathShapePlayScreen());
    await tester.tap(find.text('모양 찾기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('10개'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    for (final size in sizes) {
      await tester.binding.setSurfaceSize(size);
      await tester.pump();
      _expectLeft(
        tester,
        const Key('early-math-shape-split'),
        find.text('알맞은 모양을 찾아 봐'),
        find.text('세모'),
      );
      _expectStill(tester, const Key('early-math-shape-split'));
    }

    await tester.binding.setSurfaceSize(const Size(900, 540));
    await tester.pump();
    await tester.tap(find.text('동그라미'));
    await tester.pump();
    await tester.tap(find.text('정답 확인'));
    await tester.pump();
    _expectLeft(
      tester,
      const Key('early-math-shape-split'),
      find.byKey(const Key('early-math-shape-scene')),
      find.byWidgetPredicate((widget) {
        if (widget is! Text) return false;
        final data = widget.data ?? '';
        return data == '정답이야!' || data == '괜찮아. 다시 찾아 보자.';
      }),
    );

    await tester.tap(find.byTooltip('놀이 바꾸기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('위치 찾기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('10개'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    _expectLeft(
      tester,
      const Key('early-math-shape-split'),
      find.byKey(const Key('early-math-position-cross')),
      find.text('중앙'),
    );
    _expectStill(tester, const Key('early-math-shape-split'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('시계 읽기는 좁은 화면에서도 시계가 왼쪽, 문제가 오른쪽이다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, const EarlyMathClockScreen());
    await tester.tap(find.text('레벨 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('10개'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    for (final size in sizes) {
      await tester.binding.setSurfaceSize(size);
      await tester.pump();
      _expectLeft(
        tester,
        const Key('early-math-clock-split'),
        find.byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> &&
              key.value.startsWith('early-math-clock-shown-');
        }),
        find.text('지금 몇 시일까?'),
      );
      _expectStill(tester, const Key('early-math-clock-split'));
    }
    expect(tester.takeException(), isNull);
  });
}

Future<void> _open(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(800, 600));
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundEffectsEnabledProvider.overrideWithBuild((ref, notifier) => false),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void _expectLeft(
  WidgetTester tester,
  Key split,
  Finder problem,
  Finder answer,
) {
  expect(problem, findsOneWidget);
  expect(answer, findsWidgets);
  final splitRect = tester.getRect(find.byKey(split));
  final problemRect = tester.getRect(problem);
  final answerRect = tester.getRect(answer.first);
  expect(problemRect.center.dx, lessThan(splitRect.center.dx));
  expect(answerRect.center.dx, greaterThan(splitRect.center.dx));
  expect(problemRect.left, lessThan(answerRect.left));
  expect(problemRect.bottom, lessThanOrEqualTo(splitRect.bottom + 1));
  expect(answerRect.bottom, lessThanOrEqualTo(splitRect.bottom + 1));
}

void _expectStill(WidgetTester tester, Key split) {
  expect(
    find.ancestor(of: find.byKey(split), matching: find.byType(Scrollable)),
    findsNothing,
  );
  for (final state in tester.stateList<ScrollableState>(
    find.descendant(of: find.byKey(split), matching: find.byType(Scrollable)),
  )) {
    expect(state.position.maxScrollExtent, 0);
  }
  expect(tester.takeException(), isNull);
}

List<String> _keySuffix(WidgetTester tester, String prefix) {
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
