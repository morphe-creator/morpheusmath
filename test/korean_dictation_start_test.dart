import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/korean_dictation_word_quiz_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_dictation_wordbook_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_sequential_dictation_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('받아쓰기 시작은 1단계 단어를 고르면 단어 듣기 화면으로 들어간다', (tester) async {
    final prefs = await _prefs();
    await _show(
      tester,
      const Size(800, 700),
      const KoreanDictationWordbookScreen(),
      prefs,
    );
    await _pumpLoaded(tester);

    await tester.tap(find.text('받아쓰기 시작'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dictation-start-dialog')), findsOneWidget);
    expect(find.text('단어를 듣고 찾기'), findsOneWidget);
    expect(find.text('문장 받아쓰기'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('dictation-start-confirm')),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const Key('dictation-word-level-1')));
    await tester.pump();
    expect(find.text('1단계 단어 20문제를 듣고 찾아요.'), findsOneWidget);
    expect(find.textContaining('한 단계에 20문제'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dictation-start-confirm')));
    await _pumpLoaded(tester);
    expect(find.text('단어 듣기'), findsOneWidget);
    expect(find.byKey(const Key('word-listen-choices')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('word-listen-choices')),
        matching: find.byType(OutlinedButton),
      ),
      findsNWidgets(4),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('문장 받아쓰기는 1단계를 고르면 2어절 화면으로 들어간다', (tester) async {
    final prefs = await _prefs();
    await _show(
      tester,
      const Size(800, 700),
      const KoreanDictationWordbookScreen(),
      prefs,
    );
    await _pumpLoaded(tester);

    await tester.tap(find.text('받아쓰기 시작'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dictation-sentence-level-1')));
    await tester.pump();
    expect(find.text('1단계 · 2어절 문장 50문제를 받아써요.'), findsOneWidget);
    expect(find.textContaining('한 단계에 50문제'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dictation-start-confirm')));
    await _pumpLoaded(tester);
    expect(find.text('문장 듣기'), findsOneWidget);
    expect(find.text('1단계 · 2어절'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('20어절 문장은 좁은 화면에서도 넘치지 않는다', (tester) async {
    final prefs = await _prefs();
    await _show(
      tester,
      const Size(360, 640),
      const KoreanSequentialDictationScreen(sentenceLevel: 20),
      prefs,
    );
    await _pumpLoaded(tester);
    expect(find.text('20단계 · 20어절'), findsOneWidget);
    expect(find.text('문장 듣기'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('dictation-choices')),
        matching: find.byType(OutlinedButton),
      ),
      findsNWidgets(6),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('단어 받아쓰기에서 틀리면 같은 문제를 다시 푼다', (tester) async {
    final prefs = await _prefs();
    await _show(
      tester,
      const Size(800, 640),
      const KoreanDictationWordQuizScreen(level: KoreanDictationLevel.syllable),
      prefs,
    );
    await _pumpLoaded(tester);

    final wrongAt = await _missWord(tester);
    expect(find.text('틀렸어요. 다시 풀거나 다음 단어로 갈 수 있어요.'), findsOneWidget);
    _expectInside(
      tester,
      find.byKey(const Key('dictation-retry')),
      const Size(800, 640),
    );
    _expectInside(
      tester,
      find.widgetWithText(FilledButton, '다음 단어'),
      const Size(800, 640),
    );

    await tester.tap(find.byKey(const Key('dictation-retry')));
    await tester.pump();
    expect(_progress(tester), wrongAt);
    expect(find.text('______'), findsOneWidget);
    expect(find.byKey(const Key('dictation-retry')), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '정답 확인'))
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('문장 받아쓰기에서 틀리면 첫 어절부터 다시 푼다', (tester) async {
    final prefs = await _prefs();
    const size = Size(360, 640);
    await _show(
      tester,
      size,
      const KoreanSequentialDictationScreen(sentenceLevel: 1),
      prefs,
    );
    await _pumpLoaded(tester);

    final wrongAt = await _missSentence(tester);
    expect(find.text('틀렸어요. 다시 풀기로 이 문장을 처음부터 고를 수 있어요.'), findsOneWidget);
    _expectInside(tester, find.byKey(const Key('dictation-retry')), size);
    _expectInside(tester, find.widgetWithText(FilledButton, '다음 문장'), size);

    await tester.tap(find.byKey(const Key('dictation-retry')));
    await tester.pump();
    expect(_progress(tester), wrongAt);
    expect(find.textContaining('1번째 어절'), findsOneWidget);
    expect(find.text('______'), findsNWidgets(2));
    expect(find.byKey(const Key('dictation-retry')), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '다음 어절'))
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('단어 5단계도 듣고 고르는 화면이 열린다', (tester) async {
    final prefs = await _prefs();
    await _show(
      tester,
      const Size(800, 640),
      const KoreanDictationWordQuizScreen(
        level: KoreanDictationLevel.finalAndComplex,
      ),
      prefs,
    );
    await _pumpLoaded(tester);
    expect(find.text('단어 듣기'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('word-listen-choices')),
        matching: find.byType(OutlinedButton),
      ),
      findsNWidgets(4),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('좁은 단어 듣기는 왼쪽 듣기와 오른쪽 보기', (tester) async {
    final prefs = await _prefs();
    const size = Size(360, 640);
    await _show(
      tester,
      size,
      const KoreanDictationWordQuizScreen(level: KoreanDictationLevel.syllable),
      prefs,
    );
    await _pumpLoaded(tester);
    final card = tester.getRect(find.byKey(const Key('word-listen-card')));
    final choices = tester.getRect(
      find.byKey(const Key('word-listen-choices')),
    );
    expect(card.center.dx, lessThan(choices.center.dx));
    expect(card.right, lessThanOrEqualTo(choices.left + 16));
    _expectInside(tester, find.text('단어 듣기'), size);
    _expectInside(tester, find.byKey(const Key('word-listen-choices')), size);
    expect(tester.takeException(), isNull);
  });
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

Future<String> _missWord(WidgetTester tester) async {
  for (var attempt = 0; attempt < 12; attempt++) {
    await tester.tap(
      find
          .descendant(
            of: find.byKey(const Key('word-listen-choices')),
            matching: find.byType(OutlinedButton),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, '정답 확인'));
    await tester.pump();
    if (find.byKey(const Key('dictation-retry')).evaluate().isNotEmpty) {
      return _progress(tester);
    }
    await tester.tap(find.widgetWithText(FilledButton, '다음 단어'));
    await tester.pump();
  }
  fail('틀린 단어 문제가 나오지 않았습니다.');
}

Future<String> _missSentence(WidgetTester tester) async {
  for (var attempt = 0; attempt < 12; attempt++) {
    for (var guard = 0; guard < 6; guard++) {
      final confirm = find.widgetWithText(FilledButton, '정답 확인');
      if (confirm.evaluate().isNotEmpty &&
          tester.widget<FilledButton>(confirm).onPressed != null) {
        break;
      }
      await tester.tap(
        find
            .descendant(
              of: find.byKey(const Key('dictation-choices')),
              matching: find.byType(OutlinedButton),
            )
            .first,
      );
      await tester.pump();
      final next = find.widgetWithText(FilledButton, '다음 어절');
      if (next.evaluate().isNotEmpty &&
          tester.widget<FilledButton>(next).onPressed != null) {
        await tester.tap(next);
        await tester.pump();
      }
    }
    await tester.tap(find.widgetWithText(FilledButton, '정답 확인'));
    await tester.pump();
    if (find.byKey(const Key('dictation-retry')).evaluate().isNotEmpty) {
      return _progress(tester);
    }
    await tester.tap(find.widgetWithText(FilledButton, '다음 문장'));
    await tester.pump();
  }
  fail('틀린 문장 문제가 나오지 않았습니다.');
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
