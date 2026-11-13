import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_dictation_sentence_bank.dart';
import 'package:morpheusmath/features/korean/presentation/korean_sequential_dictation_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('받아쓰기 문제 순서는 은행을 그대로 두고 회차만 섞는다', () {
    final source = [for (var i = 0; i < 20; i++) 'q$i'];
    final first = shuffledDictationRound(source, Random(1));
    final second = shuffledDictationRound(source, Random(2));
    expect(source, [for (var i = 0; i < 20; i++) 'q$i']);
    expect(first, hasLength(source.length));
    expect(first.toSet(), source.toSet());
    expect(first, isNot(orderedEquals(source)));
    expect(second, isNot(orderedEquals(first)));
  });

  test('받아쓰기 네 보기는 정답이 항상 첫 칸이 아니게 섞인다', () {
    final token = koreanDictationSentenceBank.first.tokens.first;
    expect(token.choices.first, token.answer);
    var answerFirst = 0;
    for (var seed = 0; seed < 30; seed++) {
      final shuffled = token.withShuffledChoices(Random(seed));
      expect(shuffled.answer, token.answer);
      expect(shuffled.choices.toSet(), token.choices.toSet());
      expect(shuffled.choices, hasLength(4));
      if (shuffled.choices.first == token.answer) answerFirst++;
    }
    expect(answerFirst, greaterThan(0));
    expect(answerFirst, lessThan(30));
  });

  testWidgets('넓은 받아쓰기는 왼쪽 문장과 오른쪽 2행 2열이고 확인 뒤 표시가 나온다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const size = Size(800, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: KoreanSequentialDictationScreen()),
      ),
    );
    await _pumpLoaded(tester);

    expect(find.text('문장 듣기'), findsOneWidget);
    final sentence = tester.getRect(
      find.byKey(const Key('dictation-sentence')),
    );
    final choices = tester.getRect(find.byKey(const Key('dictation-choices')));
    expect(sentence.center.dx, lessThan(size.width / 2));
    expect(choices.center.dx, greaterThan(size.width / 2));

    final buttons = find.descendant(
      of: find.byKey(const Key('dictation-choices')),
      matching: find.byType(OutlinedButton),
    );
    expect(buttons, findsNWidgets(4));
    final rects = [
      for (final element in buttons.evaluate())
        (element.renderObject! as RenderBox).localToGlobal(Offset.zero) &
            (element.renderObject! as RenderBox).size,
    ];
    expect(_bands(rects.map((rect) => rect.top).toList()), 2);
    expect(_bands(rects.map((rect) => rect.left).toList()), 2);

    for (var guard = 0; guard < 6; guard++) {
      final confirm = find.widgetWithText(FilledButton, '정답 확인');
      if (confirm.evaluate().isNotEmpty &&
          tester.widget<FilledButton>(confirm).onPressed != null) {
        break;
      }
      await tester.tap(buttons.first);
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

    expect(
      find.descendant(
        of: find.byKey(const Key('dictation-sentence')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              (widget.icon == Icons.circle_outlined ||
                  widget.icon == Icons.check_rounded),
        ),
      ),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpLoaded(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
  });
  await tester.pump();
}

int _bands(List<double> values) {
  final sorted = [...values]..sort();
  var count = 1;
  for (var index = 1; index < sorted.length; index++) {
    if (sorted[index] - sorted[index - 1] > 24) count++;
  }
  return count;
}
