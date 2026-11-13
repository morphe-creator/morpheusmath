import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/function_graph_lab_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester tester, Widget home, Size size) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: home),
    ),
  );
  await tester.pump();
}

Finder _pane() =>
    find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;

/// 조작판(ListView)을 아래로, 안 보이면 위로 굴려 보이게 한다.
Future<void> _reveal(WidgetTester tester, Finder target) async {
  for (final delta in const [200.0, -200.0]) {
    try {
      await tester.scrollUntilVisible(
        target,
        delta,
        scrollable: _pane(),
        maxScrolls: 80,
      );
      await tester.ensureVisible(target);
      await tester.pump();
      return;
    } on StateError {
      // 반대 방향으로 다시 찾는다.
    }
  }
  fail('화면에서 찾지 못했어요: $target');
}

Finder _input(String label) => find.byKey(ValueKey('graph-lab-coef-input-$label'));

Future<String> _inputText(WidgetTester tester, String label) async {
  await _reveal(tester, _input(label));
  return tester.widget<TextField>(_input(label)).controller!.text;
}

Future<void> _type(WidgetTester tester, String label, String text) async {
  await _reveal(tester, _input(label));
  await tester.enterText(_input(label), text);
  await tester.pump();
}

void main() {
  const wide = Size(1600, 1300);

  testWidgets('삼차: 도함수 추가를 누르면 겹쳐 그리고 다시 누르면 숨긴다', (tester) async {
    await _pump(tester, const FunctionGraphLabScreen.cubic(), wide);
    expect(find.text('도함수 y = f′(x)'), findsNothing);
    expect(find.byKey(const Key('graph-lab-derivative-notes')), findsNothing);

    final toggle = find.byKey(const Key('graph-lab-derivative-toggle'));
    await _reveal(tester, toggle);
    expect(find.text('도함수 추가'), findsOneWidget);
    await tester.tap(find.text('도함수 추가'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('도함수 y = f′(x)'), findsOneWidget, reason: '범례');
    expect(find.text('극대·극소 점'), findsOneWidget);
    expect(find.text('도함수 숨기기'), findsOneWidget);
    expect(find.byKey(const Key('graph-lab-derivative-notes')), findsOneWidget);
    // 시작식 y = x³ 의 도함수는 3x² 이고 극값은 없다.
    expect(find.textContaining('f′(x) = 3x²'), findsOneWidget);

    await tester.tap(find.text('도함수 숨기기'));
    await tester.pump();
    expect(find.text('도함수 y = f′(x)'), findsNothing);
    expect(find.byKey(const Key('graph-lab-derivative-notes')), findsNothing);
    expect(find.text('도함수 추가'), findsOneWidget);
  });

  testWidgets('삼차: 계수 a, b, c, d 입력칸이 있고 값이 그래프 식에 반영된다', (tester) async {
    await _pump(tester, const FunctionGraphLabScreen.cubic(), wide);
    for (final l in ['a', 'b', 'c', 'd']) {
      await _reveal(tester, _input(l));
      expect(_input(l), findsOneWidget);
    }
    expect(_input('e'), findsNothing);
    expect(await _inputText(tester, 'a'), '1');

    await _type(tester, 'b', '-3');
    expect(find.text('y = x³ − 3x²'), findsOneWidget);
    await _type(tester, 'a', '2');
    expect(find.text('y = 2x³ − 3x²'), findsOneWidget);
    await _type(tester, 'd', '4');
    expect(find.text('y = 2x³ − 3x² + 4'), findsOneWidget);
  });

  testWidgets('삼차: 최고차항 0과 잘못된 입력은 안내 문구로 막고 그래프는 그대로', (tester) async {
    await _pump(tester, const FunctionGraphLabScreen.cubic(), wide);
    await _type(tester, 'a', '0');
    expect(find.textContaining('최고차항의 계수 a는 0이 될 수 없어요'), findsOneWidget);
    expect(find.text('y = x³'), findsOneWidget, reason: '직전 식 유지');

    await _type(tester, 'a', 'abc');
    expect(find.textContaining('숫자나 분수로 입력'), findsOneWidget);
    expect(find.text('y = x³'), findsOneWidget);

    await _type(tester, 'a', '1/0');
    expect(find.textContaining('분모는 0'), findsOneWidget);
    expect(find.text('y = x³'), findsOneWidget);

    await _type(tester, 'a', '99');
    expect(find.textContaining('20 사이'), findsOneWidget);

    await _type(tester, 'c', 'x');
    expect(find.textContaining('숫자나 분수로 입력'), findsOneWidget);

    await _type(tester, 'a', '-1/2');
    expect(find.textContaining('최고차항의 계수 a는 0이 될 수 없어요'), findsNothing);
    expect(find.text('y = −0.5x³'), findsOneWidget);
  });

  testWidgets('삼차: 0.5 단위 버튼과 입력칸이 서로 맞는다', (tester) async {
    // 조작판 전체가 한 화면에 들어오도록 아주 큰 가로 화면으로 건다.
    await _pump(tester, const FunctionGraphLabScreen.cubic(), const Size(3000, 2400));
    await _type(tester, 'b', '-1/2');
    await _reveal(tester, find.byKey(const ValueKey('graph-lab-step-b')));
    expect(find.text('b = −0.5'), findsOneWidget);

    final plusB = find.descendant(
      of: find.byKey(const ValueKey('graph-lab-step-b')),
      matching: find.byIcon(Icons.add),
    );
    await _reveal(tester, plusB);
    await tester.tap(plusB);
    await tester.pump();
    expect(find.text('b = 0'), findsOneWidget);
    await _reveal(tester, _input('b'));
    expect(await _inputText(tester, 'b'), '0');

    await _type(tester, 'b', '1/3');
    await _reveal(tester, plusB);
    await tester.tap(plusB);
    await tester.pump();
    expect(await _inputText(tester, 'b'), '0.5', reason: '1/3 에서 + 는 가장 가까운 0.5 칸으로');

    final minusB = find.descendant(
      of: find.byKey(const ValueKey('graph-lab-step-b')),
      matching: find.byIcon(Icons.remove),
    );
    await _reveal(tester, minusB);
    await tester.tap(minusB);
    await tester.pump();
    expect(await _inputText(tester, 'b'), '0');

    // 오류가 떠 있던 칸도 버튼을 누르면 올바른 값으로 돌아온다.
    await _type(tester, 'b', 'zzz');
    expect(find.textContaining('숫자나 분수로 입력'), findsOneWidget);
    await _reveal(tester, plusB);
    await tester.tap(plusB);
    await tester.pump();
    expect(find.textContaining('숫자나 분수로 입력'), findsNothing);
    expect(await _inputText(tester, 'b'), '0.5');
  });

  testWidgets('삼차: 입력 후 초기화하면 칸도 처음 값으로 돌아온다', (tester) async {
    await _pump(tester, const FunctionGraphLabScreen.cubic(), wide);
    await _type(tester, 'c', '-3');
    await tester.tap(find.text('초기화'));
    await tester.pump();
    await _reveal(tester, _input('c'));
    expect(await _inputText(tester, 'c'), '0');
    expect(find.text('y = x³'), findsOneWidget);
  });

  testWidgets('삼차: 좁은 폰 화면에서도 입력칸과 버튼이 넘치지 않는다', (tester) async {
    await _pump(tester, const FunctionGraphLabScreen.cubic(), const Size(360, 740));
    await _reveal(tester, find.byKey(const Key('graph-lab-derivative-toggle')));
    await tester.tap(find.text('도함수 추가'));
    await tester.pump();
    await _type(tester, 'a', '0');
    expect(tester.takeException(), isNull);
  });

  testWidgets('사차: 사차함수 연구소는 a~e 입력칸과 도함수 추가가 있다', (tester) async {
    await _pump(tester, const FunctionGraphLabScreen.quartic(), wide);
    expect(find.text('사차함수 연구소'), findsOneWidget);
    expect(find.text('y = x⁴ − 2x²'), findsOneWidget);
    expect(find.text('기준 y = x⁴'), findsOneWidget);
    for (final l in ['a', 'b', 'c', 'd', 'e']) {
      await _reveal(tester, _input(l));
      expect(_input(l), findsOneWidget);
    }
    expect(await _inputText(tester, 'c'), '-2');

    await _type(tester, 'e', '3');
    expect(find.text('y = x⁴ − 2x² + 3'), findsOneWidget);
    await _type(tester, 'a', '0');
    expect(find.textContaining('x⁴ 항이 사라져 사차함수가 아니에요'), findsOneWidget);

    final toggle = find.byKey(const Key('graph-lab-derivative-toggle'));
    await _reveal(tester, toggle);
    await tester.tap(find.text('도함수 추가'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('도함수 y = f′(x)'), findsOneWidget);
    await _reveal(tester, find.byKey(const Key('graph-lab-derivative-notes')));
    expect(find.textContaining('f′(x) = 4x³ − 4x'), findsOneWidget);
    expect(find.textContaining('극소  x = −1'), findsOneWidget);
    expect(find.textContaining('극대  x = 0'), findsOneWidget);
  });

  testWidgets('다른 연구소에는 계수 입력칸과 도함수 버튼이 나오지 않는다', (tester) async {
    await _pump(tester, const FunctionGraphLabScreen.quadratic(), wide);
    expect(find.byKey(const Key('graph-lab-coef-inputs')), findsNothing);
    expect(find.byKey(const Key('graph-lab-derivative-toggle')), findsNothing);
  });

  testWidgets('예측 모드에서는 도함수가 그려지지 않는다', (tester) async {
    await _pump(tester, const FunctionGraphLabScreen.quartic(), wide);
    await _reveal(tester, find.byKey(const Key('graph-lab-derivative-toggle')));
    await tester.tap(find.text('도함수 추가'));
    await tester.pump();
    expect(find.text('도함수 y = f′(x)'), findsOneWidget);
    await tester.tap(find.text('예측'));
    await tester.pump();
    expect(find.text('도함수 y = f′(x)'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
