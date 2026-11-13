import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/function_graph_lab_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/widgets/function_curve_painter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester tester, Size size, Widget home) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/here',
    routes: [GoRoute(path: '/here', builder: (_, _) => home)],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1500));
}

/// (화면, 정사각 좌표면 한 변 ≥ 짧은 변 × 비율)
const _cases = <(Size, double)>[
  (Size(360, 640), 0.75), // 폰 세로
  (Size(412, 915), 0.85), // 큰 폰 세로
  (Size(640, 360), 0.5), // 폰 가로
  (Size(915, 412), 0.55), // 큰 폰 가로
  (Size(800, 1280), 0.75), // 태블릿 세로
  (Size(1280, 800), 0.6), // 태블릿 가로
];

void main() {
  for (final (size, ratio) in _cases) {
    testWidgets('그래프가 화면을 충분히 쓴다 '
        '${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      for (final screen in const [
        FunctionGraphLabScreen.quadratic(),
        FunctionGraphLabScreen.trig(),
      ]) {
        await _pump(tester, size, screen);
        expect(tester.takeException(), isNull);
        final finder = find.byKey(const Key('graph-lab-plot'));
        final rect = tester.getRect(finder);
        final side = FunctionCurvePainter.plotSide(rect.size);
        final shortSide = math.min(size.width, size.height);
        expect(
          side,
          greaterThanOrEqualTo(shortSide * ratio),
          reason: 'canvas=${rect.size} side=$side',
        );
        // 화면 밖으로 나가지 않는다.
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(size.width));
        expect(rect.bottom, lessThanOrEqualTo(size.height));
      }
    });
  }

  testWidgets('예측 모드도 넘침 없이 크게 그린다 (360x640)', (tester) async {
    await _pump(
      tester,
      const Size(360, 640),
      const FunctionGraphLabScreen.quadratic(),
    );
    await tester.tap(find.text('예측'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    final rect = tester.getRect(find.byKey(const Key('graph-lab-plot')));
    expect(FunctionCurvePainter.plotSide(rect.size), greaterThan(360 * 0.72));
  });
}
