import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_learning_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_sequential_dictation_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 별관 문장 받아쓰기는 단계마다 50문장 풀에서 섞어 10문제만 내고 끝난다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const round = KoreanSequentialDictationScreen.hangulRoundSize;

  test('한 판 문항 수는 진도 상수와 같은 10이다', () {
    expect(round, 10);
  });

  for (final size in const [Size(360, 640), Size(800, 360), Size(1280, 800)]) {
    testWidgets(
      '${size.width.toInt()}x${size.height.toInt()} 한 판은 1/10으로 시작하고 10문제라고 안내한다',
      (tester) async {
        final prefs = await _prefs();
        await _show(
          tester,
          size,
          const KoreanSequentialDictationScreen(
            sentenceLevel: 1,
            roundSize: round,
          ),
          prefs,
        );
        await _pumpLoaded(tester);
        expect(_progress(tester), '1/$round');
        expect(find.textContaining('이 단계는 문장 $round문제예요.'), findsOneWidget);
        expect(find.textContaining('50문제'), findsNothing);
        expect(find.textContaining('/50'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final size in const [Size(360, 640), Size(800, 360), Size(1280, 800)]) {
    testWidgets(
      '${size.width.toInt()}x${size.height.toInt()} 10문제를 다 풀면 결과를 보여 주고 한 번만 기록한다',
      (tester) async {
        final prefs = await _prefs();
        final reports = <(int, int)>[];
        await _show(
          tester,
          size,
          KoreanSequentialDictationScreen(
            sentenceLevel: 1,
            roundSize: round,
            onFinished: (correct, total) => reports.add((correct, total)),
          ),
          prefs,
        );
        await _pumpLoaded(tester);

        final seen = <String>{};
        for (var q = 1; q <= round; q++) {
          expect(_progress(tester), '$q/$round');
          seen.add(_progress(tester));
          await _answerCurrent(tester);
          final next = find.byKey(const Key('sentence-dictation-next'));
          expect(
            find.descendant(
              of: next,
              matching: find.text(q == round ? '결과 보기' : '다음 문장'),
            ),
            findsOneWidget,
          );
          if (q < round) expect(reports, isEmpty);
          await tester.tap(next);
          await tester.pump();
        }

        expect(seen, hasLength(round));
        expect(
          find.byKey(const Key('sentence-dictation-round-done')),
          findsOneWidget,
        );
        expect(reports, hasLength(1));
        expect(reports.single.$2, round);
        expect(reports.single.$1, inInclusiveRange(0, round));
        expect(
          find.text('처음에 맞힌 문장 ${reports.single.$1}/$round'),
          findsOneWidget,
        );
        _expectInside(
          tester,
          find.byKey(const Key('sentence-dictation-round-again')),
          size,
        );
        _expectInside(
          tester,
          find.byKey(const Key('sentence-dictation-round-close')),
          size,
        );
        expect(tester.takeException(), isNull);

        // 다시 하면 새로 섞은 10문제로 처음부터 한다.
        await tester.tap(
          find.byKey(const Key('sentence-dictation-round-again')),
        );
        await tester.pump();
        expect(
          find.byKey(const Key('sentence-dictation-round-done')),
          findsNothing,
        );
        expect(_progress(tester), '1/$round');
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('본관처럼 문항 수를 주지 않으면 50문장 풀을 그대로 돌린다', (tester) async {
    final prefs = await _prefs();
    await _show(
      tester,
      const Size(800, 700),
      const KoreanSequentialDictationScreen(sentenceLevel: 1),
      prefs,
    );
    await _pumpLoaded(tester);
    expect(_progress(tester), '1/50');
    expect(find.textContaining('이 단계는 문장 50문제예요.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('한글 길에서 연 문장 받아쓰기는 10문제 한 판이다', (tester) async {
    final prefs = await _prefs();
    await _show(
      tester,
      const Size(1280, 800),
      const KoreanHangulLearningScreen(),
      prefs,
    );
    await tester.pump(const Duration(milliseconds: 50));
    await _revealDoor(tester, 'hangul-door-sentence_dictation');
    await tester.tap(find.byKey(const Key('hangul-door-sentence_dictation')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final level = find.byKey(const Key('hangul-level-sentence_dictation-1'));
    await tester.ensureVisible(level);
    await tester.pump();
    await tester.tap(level);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _pumpLoaded(tester);
    final screen = tester.widget<KoreanSequentialDictationScreen>(
      find.byType(KoreanSequentialDictationScreen),
    );
    expect(screen.roundSize, round);
    expect(_progress(tester), '1/$round');
    expect(find.textContaining('50문제'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

/// 지금 문장의 어절을 차례로 고르고 정답 확인까지 누른다. 맞고 틀림은 상관없다.
Future<void> _answerCurrent(WidgetTester tester) async {
  for (var guard = 0; guard < 8; guard++) {
    final confirm = find.widgetWithText(FilledButton, '정답 확인');
    if (confirm.evaluate().isNotEmpty &&
        tester.widget<FilledButton>(confirm).onPressed != null) {
      break;
    }
    final choices = find.descendant(
      of: find.byKey(const Key('dictation-choices')),
      matching: find.byType(OutlinedButton),
    );
    await tester.ensureVisible(choices.first);
    await tester.tap(choices.first);
    await tester.pump();
    final next = find.widgetWithText(FilledButton, '다음 어절');
    if (next.evaluate().isNotEmpty &&
        tester.widget<FilledButton>(next).onPressed != null) {
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pump();
    }
  }
  final confirm = find.widgetWithText(FilledButton, '정답 확인');
  await tester.ensureVisible(confirm);
  await tester.tap(confirm);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

String _progress(WidgetTester tester) {
  return tester
      .widgetList<Text>(find.byType(Text))
      .map((text) => text.data ?? '')
      .firstWhere((data) => RegExp(r'^\d+/\d+$').hasMatch(data));
}

void _expectInside(WidgetTester tester, Finder finder, Size size) {
  final rect = tester.getRect(finder);
  expect(rect.width, greaterThan(0));
  expect(rect.left, greaterThanOrEqualTo(-0.5));
  expect(rect.top, greaterThanOrEqualTo(-0.5));
  expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
  expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
}

Future<void> _revealDoor(WidgetTester tester, String key) async {
  final door = find.byKey(Key(key));
  final board = find.byKey(const Key('hangul-path-board'));
  if (board.evaluate().isNotEmpty && door.evaluate().isEmpty) {
    final scrollable = find
        .descendant(of: board, matching: find.byType(Scrollable))
        .first;
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pump();
    if (door.evaluate().isEmpty) {
      await tester.scrollUntilVisible(door, 80, scrollable: scrollable);
    }
  }
  await tester.ensureVisible(door);
  await tester.pump();
}

Future<void> _pumpLoaded(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
  });
  await tester.pump();
}

Future<SharedPreferences> _prefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

Future<void> _show(
  WidgetTester tester,
  Size size,
  Widget home,
  SharedPreferences prefs,
) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: home),
    ),
  );
}
