import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_practice_screen.dart';

void main() {
  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: GraphPracticeScreen.quadratic()),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('태블릿 가로에서 문제 그래프와 2x2 보기를 함께 표시한다', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1280, 800));

    expect(find.textContaining('연습문제'), findsOneWidget);
    expect(find.text('확인'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('폰 가로에서도 연습 화면이 오버플로 없이 표시된다', (tester) async {
    await pumpAt(tester, const Size(915, 412));

    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('확인'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('보기 선택 후 확인하면 해설과 다음 버튼으로 전환된다', (tester) async {
    await pumpAt(tester, const Size(1280, 800));

    final choice = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(InkWell),
    );
    await tester.tap(choice.first);
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();

    expect(find.text('다음'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('세로 화면에서는 회전 안내를 표시한다', (tester) async {
    await pumpAt(tester, const Size(360, 640));

    expect(find.text('태블릿 가로 화면에서 연습해 주세요.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
