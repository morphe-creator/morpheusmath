import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scroll_hint.dart';

const _hint = ValueKey<String>('elem-scroll-hint');

void main() {
  Future<void> pumpBox(
    WidgetTester tester, {
    required double height,
    required double content,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(400, height + 120);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              height: height,
              child: ElemScrollHint(
                child: ListView(
                  children: [
                    SizedBox(height: content, child: const Text('본문')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('긴 내용에서는 ▼가 보이고, 끝까지 내리면 사라지며 pumpAndSettle이 멈춘다', (
    tester,
  ) async {
    await pumpBox(tester, height: 200, content: 800);
    await tester.pumpAndSettle();
    expect(find.byKey(_hint), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.byKey(_hint), findsNothing);
  });

  testWidgets('짧은 내용에서는 ▼가 보이지 않는다', (tester) async {
    await pumpBox(tester, height: 200, content: 80);
    await tester.pumpAndSettle();
    expect(find.byKey(_hint), findsNothing);
  });

  testWidgets('위로 다시 올리면 ▼가 다시 보인다', (tester) async {
    await pumpBox(tester, height: 200, content: 800);
    await tester.pumpAndSettle();
    expect(find.byKey(_hint), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.byKey(_hint), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, 700));
    await tester.pumpAndSettle();
    expect(find.byKey(_hint), findsOneWidget);
  });

  testWidgets('▼가 아래 단추 위에 겹쳐도 그 단추가 눌린다(터치를 가로채지 않음)', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 320);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 200,
            child: ElemScrollHint(
              child: ListView(
                children: [
                  const SizedBox(height: 170),
                  // ▼(가운데 아래, 높이 20 · 바닥에서 2)와 겹치는 줄 단추
                  SizedBox(
                    height: 30,
                    child: TextButton(key: const ValueKey('under'), onPressed: () => taps++, child: const Text('보기')),
                  ),
                  const SizedBox(height: 400),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hint = find.byKey(_hint);
    expect(hint, findsOneWidget);
    final under = tester.getRect(find.byKey(const ValueKey('under')));
    expect(under.overlaps(tester.getRect(hint)), isTrue);
    await tester.tapAt(tester.getCenter(hint));
    await tester.pump();
    expect(taps, 1);
  });
}
