import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/function_graph_lab_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_hub_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_math_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required Widget home,
  String linearLabel = 'linear-open',
}) async {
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
  final router = GoRouter(
    initialLocation: '/here',
    routes: [
      GoRoute(path: '/here', builder: (_, _) => home),
      GoRoute(
        path: AppRoutes.classroomMath,
        builder: (_, _) => const Scaffold(body: Text('class')),
      ),
      GoRoute(
        path: AppRoutes.mathGraphLab,
        builder: (_, _) => const Scaffold(body: Text('hub-back')),
      ),
      GoRoute(
        path: AppRoutes.shop,
        builder: (_, _) => const Scaffold(body: Text('shop')),
      ),
      GoRoute(
        path: AppRoutes.mathGraphLabLinear,
        builder: (_, _) => Scaffold(body: Text(linearLabel)),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('좁은 화면은 그래프를 위에, 조작을 아래에 둔다', (tester) async {
    await _pump(
      tester,
      size: const Size(390, 800),
      home: const FunctionGraphLabScreen.linear(),
    );
    expect(find.text('일차함수 연구소'), findsOneWidget);
    expect(find.text('y = x + 1'), findsOneWidget);
    expect(find.text('지금'), findsOneWidget);
    expect(find.text('기준'), findsOneWidget);
    expect(find.text('기준 y = x'), findsOneWidget);

    final plot = tester.getTopLeft(find.byKey(const Key('graph-lab-plot')));
    final hint = tester.getTopLeft(find.text('상수를 하나씩 바꾸면 노란 점선이 직전 그래프입니다.'));
    expect(hint.dy, greaterThan(plot.dy + 80));
    expect(hint.dx, lessThan(plot.dx + 80));
  });

  testWidgets('넓은 화면은 그래프와 조작을 나란히 둔다', (tester) async {
    await _pump(
      tester,
      size: const Size(1100, 720),
      home: const FunctionGraphLabScreen.quadratic(),
    );
    final plot = tester.getTopLeft(find.byKey(const Key('graph-lab-plot')));
    final chip = tester.getTopLeft(find.text('꼭짓점식 a, p, q'));
    expect(chip.dx, greaterThan(plot.dx + 200));
  });

  testWidgets('좁은 상단은 탐구와 예측을 다음 줄에 둔다', (tester) async {
    await _pump(
      tester,
      size: const Size(360, 800),
      home: const FunctionGraphLabScreen.cubic(),
    );
    final title = tester.getTopLeft(find.text('삼차함수 연구소'));
    final predict = tester.getTopLeft(find.text('예측'));
    final reset = tester.getTopLeft(find.text('초기화'));
    expect(predict.dy, greaterThan(title.dy + 8));
    expect((reset.dy - predict.dy).abs(), lessThan(4));
  });

  testWidgets('삼각함수 기준 곡선은 고른 함수를 따른다', (tester) async {
    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.trig(),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('기준 y = sin x'), findsOneWidget);
    await tester.tap(find.text('cos'));
    await tester.pump();
    expect(find.text('기준 y = cos x'), findsOneWidget);
    expect(find.text('y = cos x'), findsOneWidget);
    await tester.tap(find.text('tan'));
    await tester.pump();
    expect(find.text('기준 y = tan x'), findsOneWidget);
  });

  testWidgets('허브 카드는 곡선 미리보기로 연구실을 연다', (tester) async {
    await _pump(
      tester,
      size: const Size(800, 1400),
      home: const GraphLabHubScreen(),
    );
    expect(find.text('그래프 연구소'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('graph-lab-thumb-linear')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.show_chart_rounded), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('graph-lab-thumb-trig')),
      400,
    );
    expect(find.byKey(const ValueKey('graph-lab-thumb-trig')), findsOneWidget);
    expect(find.byIcon(Icons.waves_rounded), findsNothing);
    tester.state<ScrollableState>(find.byType(Scrollable)).position.jumpTo(0);
    await tester.pump();

    await tester.tap(find.text('일차함수 연구소'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('linear-open'), findsOneWidget);
  });

  testWidgets('절댓값 연구소와 역함수 보기가 있다', (tester) async {
    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.absolute(),
    );
    expect(find.text('절댓값 연구소'), findsOneWidget);
    expect(find.text('y = |x|'), findsOneWidget);
    expect(find.text('기준 y = |x|'), findsOneWidget);
    expect(find.text('초기화'), findsOneWidget);
    expect(find.text('처음 식'), findsNothing);
    final explore = tester.getTopLeft(find.text('탐구'));
    final predict = tester.getTopLeft(find.text('예측'));
    final reset = tester.getTopLeft(find.text('초기화'));
    expect((reset.dy - explore.dy).abs(), lessThan(4));
    expect((reset.dy - predict.dy).abs(), lessThan(4));
    expect(reset.dx, greaterThan(predict.dx));

    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.exponential(),
    );
    expect(find.text('역함수와 y = x'), findsOneWidget);
    await tester.tap(find.text('역함수와 y = x'));
    await tester.pump();
    expect(find.text('역함수'), findsOneWidget);
    expect(find.text('y = x'), findsOneWidget);
  });

  testWidgets('계수 a는 1/4를 지나고 초기화는 처음 식으로 되돌린다', (tester) async {
    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.quadratic(),
    );
    expect(find.text('a = 1'), findsOneWidget);
    expect(find.text('p = 0'), findsOneWidget);
    expect(find.text('q = 0'), findsOneWidget);

    final a = tester.getCenter(find.byKey(const ValueKey('graph-lab-step-a')));
    final p = tester.getCenter(find.byKey(const ValueKey('graph-lab-step-p')));
    final q = tester.getCenter(find.byKey(const ValueKey('graph-lab-step-q')));
    expect((a.dy - p.dy).abs(), lessThan(2));
    expect((p.dy - q.dy).abs(), lessThan(2));
    expect(p.dx, greaterThan(a.dx + 40));
    expect(q.dx, greaterThan(p.dx + 40));
    expect(((p.dx - a.dx) - (q.dx - p.dx)).abs(), lessThan(16));

    Future<void> minusA() async {
      await tester.tap(find.widgetWithIcon(IconButton, Icons.remove).first);
      await tester.pump();
    }

    await minusA();
    expect(find.text('a = 0.5'), findsOneWidget);
    await minusA();
    final quarterLabel = find.byWidgetPredicate(
      (widget) => widget is GraphLabMathText && widget.expression == 'a = 1/4',
    );
    expect(quarterLabel, findsOneWidget);
    expect(find.text('a = 1/4'), findsNothing);
    expect(
      find.descendant(of: quarterLabel, matching: find.text('1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: quarterLabel, matching: find.text('4')),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is GraphLabMathText &&
            widget.expression.contains('y = (1/4)x²'),
      ),
      findsWidgets,
    );
    await minusA();
    await minusA();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is GraphLabMathText && widget.expression == 'a = −1/4',
      ),
      findsOneWidget,
    );
    expect(find.text('a = −1/4'), findsNothing);

    final quarter = tester.getCenter(
      find.byKey(const ValueKey('graph-lab-step-a')),
    );
    final pAfter = tester.getCenter(
      find.byKey(const ValueKey('graph-lab-step-p')),
    );
    final qAfter = tester.getCenter(
      find.byKey(const ValueKey('graph-lab-step-q')),
    );
    expect((quarter.dx - a.dx).abs(), lessThan(8));
    expect((quarter.dy - a.dy).abs(), lessThan(2));
    expect((pAfter.dx - p.dx).abs(), lessThan(2));
    expect((qAfter.dx - q.dx).abs(), lessThan(2));
    expect((pAfter.dy - quarter.dy).abs(), lessThan(2));

    await tester.tap(find.text('초기화'));
    await tester.pump();
    expect(find.text('a = 1'), findsOneWidget);
    expect(find.text('y = x²'), findsWidgets);
    final reset = tester.getTopLeft(find.text('초기화'));
    final predict = tester.getTopLeft(find.text('예측'));
    expect((reset.dy - predict.dy).abs(), lessThan(4));
  });

  testWidgets('예측은 기본형을 먼저 보여 준 뒤 문제를 연다', (tester) async {
    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.quadratic(),
    );
    await tester.tap(find.text('예측'));
    await tester.pump();
    expect(find.text('기본형'), findsOneWidget);
    expect(find.text('문제 보기'), findsOneWidget);
    expect(find.textContaining('이 기본형에서'), findsNothing);
    final forms = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          (widget.data == 'y = a(x − p)² + q' ||
              widget.data == 'y = ax² + bx + c'),
    );
    expect(forms, findsWidgets);

    await tester.tap(find.text('문제 보기'));
    await tester.pump();
    expect(find.textContaining('이 기본형에서'), findsOneWidget);
    expect(forms, findsWidgets);
  });

  testWidgets('원의 방정식 연구소가 표준형으로 열린다', (tester) async {
    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.circle(),
    );
    expect(find.text('원의 방정식 연구소'), findsOneWidget);
    expect(find.text('x² + y² = 4'), findsWidgets);
    expect(find.text('r = 2'), findsOneWidget);
    expect(find.text('표준형 r, p, q'), findsOneWidget);

    await tester.tap(find.text('일반형 a, b, c'));
    await tester.pump();
    expect(find.text('x² + y² − 4 = 0'), findsWidgets);
    expect(find.text('a = 0'), findsOneWidget);
    expect(find.text('c = −4'), findsOneWidget);
  });

  testWidgets('유리함수와 무리함수는 분수선과 근호 가로선으로 식을 그린다', (tester) async {
    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.rational(),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('y = (x + 1)/(x + 2)'), findsNothing);
    expect(find.text('기준 y = 1/x'), findsNothing);
    expect(find.text('x + 1'), findsWidgets);
    expect(find.text('x + 2'), findsWidgets);
    expect(find.text('1'), findsWidgets);
    expect(find.textContaining('/'), findsNothing);

    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.radical(),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('y = √x'), findsNothing);
    expect(find.text('기준 y = √x'), findsNothing);
    expect(find.textContaining('√'), findsNothing);
    expect(find.text('x − p'), findsWidgets);
  });

  testWidgets('다른 연구소의 분수와 근호도 가로선으로 그린다', (tester) async {
    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.trig(),
    );
    await tester.scrollUntilVisible(find.textContaining('주기는'), 200);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('/'), findsNothing);
    expect(find.text('2π'), findsWidgets);
    expect(find.text('|b|'), findsWidgets);

    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.circle(),
    );
    await tester.tap(find.text('일반형 a, b, c'));
    await tester.pump();
    await tester.scrollUntilVisible(find.textContaining('반지름은'), 200);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('/'), findsNothing);
    expect(find.textContaining('√'), findsNothing);
    expect(find.text('a² + b² − 4c'), findsWidgets);

    await _pump(
      tester,
      size: const Size(1100, 800),
      home: const FunctionGraphLabScreen.quadratic(),
    );
    await tester.tap(find.text('일반식 a, b, c'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('2a'), 200);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('/'), findsNothing);
    expect(find.text('2a'), findsWidgets);
  });
}
