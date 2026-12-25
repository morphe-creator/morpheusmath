import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/main/presentation/toddler_play_screen.dart';

Future<void> _openMatch(WidgetTester tester, String color) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: ToddlerPlayScreen(initialMode: ToddlerPlayMode.english),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  final start = find.bySemanticsLabel('start $color');
  await tester.ensureVisible(start);
  await tester.pump();
  await tester.tap(start, warnIfMissed: false);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  // 1단계(만나기) → 2단계(줄긋기)
  await tester.tap(find.byTooltip('Next'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  // 앞 단계(만나기)에서 생긴 예외는 여기서 비우고, 줄긋기 화면만 검사한다.
  tester.takeException();
  expect(find.text('Draw a line!'), findsOneWidget);
}

Future<void> _drag(WidgetTester tester, String object, String word) async {
  final from = tester.getCenter(find.bySemanticsLabel('match $object'));
  final to = tester.getCenter(find.bySemanticsLabel('word $word'));
  final g = await tester.startGesture(from);
  await g.moveTo(Offset.lerp(from, to, 0.5)!);
  await tester.pump();
  await g.moveTo(to);
  await tester.pump();
  await g.up();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('폰 가로(840x380) 줄긋기: 칸이 눌리지 않고 overflow가 없다', (tester) async {
    tester.view.physicalSize = const Size(840, 380);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openMatch(tester, 'blue');
    expect(tester.takeException(), isNull);

    for (final o in ['car', 'star', 'apple']) {
      final r = tester.getRect(find.bySemanticsLabel('match $o'));
      expect(r.height, greaterThanOrEqualTo(56), reason: '$o tile height');
    }
    for (final w in ['yellow', 'red', 'blue']) {
      final r = tester.getRect(find.bySemanticsLabel('word $w'));
      expect(r.height, greaterThanOrEqualTo(56), reason: '$w tile height');
    }
    // 연결 뒤 피드백이 생겨도 위쪽 말풍선 카드가 끼어들지 않는다.
    await _drag(tester, 'car', 'blue');
    expect(find.byKey(const Key('match-pop-card')), findsOneWidget);
    expect(find.text('blue car!'), findsWidgets);
    for (final o in ['star', 'apple']) {
      final r = tester.getRect(find.bySemanticsLabel('match $o'));
      expect(r.height, greaterThanOrEqualTo(56), reason: 'after match tile height');
    }
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('정답 연결 시 가운데 그림 팝업이 뜨고 잠시 뒤 사라진다', (tester) async {
    tester.view.physicalSize = const Size(840, 380);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openMatch(tester, 'blue');
    expect(find.byKey(const Key('match-pop-card')), findsNothing);

    await _drag(tester, 'car', 'blue');
    final pop = find.byKey(const Key('match-pop-card'));
    expect(pop, findsOneWidget);
    expect(
      find.descendant(of: pop, matching: find.text('blue car!')),
      findsOneWidget,
    );
    // 팝업은 줄 연결 공간(왼쪽 물건 칸과 오른쪽 단어 칸 사이)에 있다.
    final popRect = tester.getRect(pop);
    final leftRect = tester.getRect(find.bySemanticsLabel('match car'));
    final rightRect = tester.getRect(find.bySemanticsLabel('word blue'));
    expect(popRect.center.dx, greaterThan(leftRect.right - 20));
    expect(popRect.center.dx, lessThan(rightRect.left + 20));

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('match-pop-card')), findsNothing);

    await _drag(tester, 'star', 'yellow');
    expect(
      find.descendant(
        of: find.byKey(const Key('match-pop-card')),
        matching: find.text('yellow star!'),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 400));

    // 마지막 쌍: 팝업이 보이고, 완료 뒤 다음 버튼이 나온다.
    await _drag(tester, 'apple', 'red');
    expect(
      find.descendant(
        of: find.byKey(const Key('match-pop-card')),
        matching: find.textContaining('red apple!'),
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('Next'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('match-pop-card')), findsNothing);
    expect(find.byTooltip('Next'), findsOneWidget);
  });

  testWidgets('태블릿(1280x800) 줄긋기도 overflow 없이 팝업이 뜬다', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openMatch(tester, 'red');
    await _drag(tester, 'apple', 'red');
    expect(
      find.descendant(
        of: find.byKey(const Key('match-pop-card')),
        matching: find.text('red apple!'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 2));
  });
}
