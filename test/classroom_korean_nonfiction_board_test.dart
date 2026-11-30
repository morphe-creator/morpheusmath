import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpRoom(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: ClassroomHubScreen.korean()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('국어학습실 칠판에 초등·중등 독해 훈련소와 고등 비문학 훈련소가 있다', (tester) async {
    await pumpRoom(tester);

    expect(find.text('어휘훈련소'), findsOneWidget);
    expect(find.text('문법학습소'), findsOneWidget);
    expect(find.text('비문학 분석실'), findsOneWidget);
    expect(find.text('초등독해 훈련소'), findsOneWidget);
    expect(find.text('중등독해 훈련소'), findsOneWidget);
    expect(find.text('고등 비문학 훈련소'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('왼쪽은 초등·중등·고등 비문학, 오른쪽은 어휘·문법·분석실이다', (tester) async {
    await pumpRoom(tester);

    const left = ['초등독해 훈련소', '중등독해 훈련소', '고등 비문학 훈련소'];
    const right = ['어휘훈련소', '문법학습소', '비문학 분석실'];
    final leftCenters = [
      for (final label in left) tester.getCenter(find.text(label)),
    ];
    final rightCenters = [
      for (final label in right) tester.getCenter(find.text(label)),
    ];

    for (var row = 0; row < 3; row++) {
      expect(leftCenters[row].dx, lessThan(rightCenters[row].dx));
      expect(
        (leftCenters[row].dy - rightCenters[row].dy).abs(),
        lessThan(1),
        reason: '${left[row]}와 ${right[row]}는 같은 행이어야 한다',
      );
    }
    expect(leftCenters[0].dy, lessThan(leftCenters[1].dy));
    expect(leftCenters[1].dy, lessThan(leftCenters[2].dy));
    expect(rightCenters[0].dy, lessThan(rightCenters[1].dy));
    expect(rightCenters[1].dy, lessThan(rightCenters[2].dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('국어학습실 칠판이 폰과 태블릿 가로에서 넘치지 않는다', (tester) async {
    const sizes = <Size>[
      Size(390, 844),
      Size(844, 390),
      Size(1024, 768),
      Size(1280, 800),
    ];
    for (final size in sizes) {
      await pumpRoom(tester, size: size);
      expect(
        tester.takeException(),
        isNull,
        reason: '${size.width}x${size.height}',
      );
      final training = find.text('고등 비문학 훈련소');
      final studio = find.text('비문학 분석실');
      expect(training, findsOneWidget, reason: '${size.width}');
      expect(studio, findsOneWidget, reason: '${size.width}');
      final trainingRect = tester.getRect(training);
      final studioRect = tester.getRect(studio);
      expect(trainingRect.left, greaterThanOrEqualTo(-0.5));
      expect(trainingRect.top, greaterThanOrEqualTo(-0.5));
      expect(trainingRect.right, lessThanOrEqualTo(size.width + 0.5));
      expect(trainingRect.bottom, lessThanOrEqualTo(size.height + 0.5));
      expect(studioRect.right, lessThanOrEqualTo(size.width + 0.5));
      expect(studioRect.bottom, lessThanOrEqualTo(size.height + 0.5));
      for (final label in ['초등독해 훈련소', '중등독해 훈련소']) {
        final found = find.text(label);
        expect(found, findsOneWidget, reason: '${size.width} $label');
        final rect = tester.getRect(found);
        expect(rect.left, greaterThanOrEqualTo(-0.5));
        expect(rect.top, greaterThanOrEqualTo(-0.5));
        expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
        expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
      }
    }
  });

  testWidgets('고등 비문학 훈련소는 허브를 건너뛰고 철학 계보로 바로 간다', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const ClassroomHubScreen.korean(),
        ),
        GoRoute(
          path: AppRoutes.nonfictionLineage,
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: AppRoutes.nonfictionTraining,
          builder: (context, state) => const Scaffold(body: Text('고등 허브 화면')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final door = find.text('고등 비문학 훈련소');
    expect(door, findsOneWidget);
    await tester.ensureVisible(door);
    await tester.tap(door);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.nonfictionLineage,
      reason: '현재 위치 ${router.routeInformationProvider.value.uri}',
    );
    expect(find.text('고등 허브 화면'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
