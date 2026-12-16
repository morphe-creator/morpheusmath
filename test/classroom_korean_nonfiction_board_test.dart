import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_lab_entry_screen.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void mockPlatform(WidgetTester tester) {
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
  }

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

  /// 허브 + 이동할 곳을 모두 가짜 화면으로 둔 라우터.
  Future<GoRouter> pumpRouted(WidgetTester tester) async {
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
          path: '${StagedReadingRoutes.root}/:field',
          builder: (context, state) => const SizedBox.shrink(),
        ),
        GoRoute(
          path: AppRoutes.koreanVocabulary,
          builder: (context, state) => const SizedBox.shrink(),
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
    return router;
  }

  Future<void> openChooser(WidgetTester tester, String label) async {
    final door = find.text(label);
    expect(door, findsOneWidget, reason: label);
    await tester.tap(door);
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, String key) async {
    final option = find.byKey(ValueKey(key));
    expect(option, findsOneWidget, reason: key);
    await tester.tap(option);
    await tester.pumpAndSettle();
  }

  String locationOf(GoRouter router) =>
      router.routeInformationProvider.value.uri.toString();

  testWidgets('국어학습실 칠판은 초등 국어학습소 + 네 칸이다', (tester) async {
    await pumpRoom(tester);

    for (final label in [
      '초등 국어학습소',
      '비문학 훈련소',
      '어휘훈련소',
      '문법학습소',
      '비문학 분석실',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    for (final gone in ['초등독해 훈련소', '중등독해 훈련소', '고등 비문학 훈련소']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('초등 국어학습소는 맨 위 가로, 나머지는 2×2다', (tester) async {
    await pumpRoom(tester);

    Offset c(String label) => tester.getCenter(find.text(label));
    final featured = c('초등 국어학습소');
    final tl = c('비문학 훈련소');
    final tr = c('어휘훈련소');
    final bl = c('문법학습소');
    final br = c('비문학 분석실');

    expect(featured.dy, lessThan(tl.dy));
    expect(featured.dx, closeTo((tl.dx + tr.dx) / 2, 24));
    expect((tl.dy - tr.dy).abs(), lessThan(1));
    expect((bl.dy - br.dy).abs(), lessThan(1));
    expect(tl.dx, lessThan(tr.dx));
    expect(bl.dx, lessThan(br.dx));
    expect(tl.dy, lessThan(bl.dy));
    expect((tl.dx - bl.dx).abs(), lessThan(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('국어학습실 칠판이 폰과 태블릿 가로에서 넘치지 않는다', (tester) async {
    const sizes = <Size>[
      Size(390, 844),
      Size(800, 360),
      Size(844, 390),
      Size(1024, 768),
      Size(1280, 800),
    ];
    for (final size in sizes) {
      await pumpRoom(tester, size: size);
      expect(tester.takeException(), isNull, reason: '$size');
      for (final label in [
        '초등 국어학습소',
        '비문학 훈련소',
        '어휘훈련소',
        '문법학습소',
        '비문학 분석실',
      ]) {
        final found = find.text(label);
        expect(found, findsOneWidget, reason: '$size $label');
        final rect = tester.getRect(found);
        expect(rect.left, greaterThanOrEqualTo(-0.5), reason: '$size $label');
        expect(rect.top, greaterThanOrEqualTo(-0.5), reason: '$size $label');
        expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
        expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
      }
    }
  });

  testWidgets('고르는 창은 폰·태블릿 가로에서 넘치지 않는다', (tester) async {
    mockPlatform(tester);
    for (final size in const [Size(800, 360), Size(844, 390), Size(1280, 800)]) {
      await pumpRoom(tester, size: size);
      for (final door in ['초등 국어학습소', '비문학 훈련소']) {
        await openChooser(tester, door);
        expect(tester.takeException(), isNull, reason: '$size $door');
        await tester.tap(find.byKey(const ValueKey('door-chooser-close')));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('초등 국어학습소 → 메인 학습이면 초1~6 통합 코스가 열린다', (tester) async {
    mockPlatform(tester);
    await pumpRoom(tester);

    await openChooser(tester, '초등 국어학습소');
    expect(find.text('메인 학습'), findsOneWidget);
    expect(find.text('초등 독해'), findsOneWidget);
    expect(find.text('초등 어휘'), findsOneWidget);

    await pick(tester, 'korean-door-elem-main');
    expect(find.byType(ElemKoLabEntryScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-ko-leave')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('elem-ko-leave')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemKoLabEntryScreen), findsNothing);
    expect(find.text('초등 국어학습소'), findsOneWidget);
  });

  testWidgets('고르는 창 바깥을 누르면 아무 데도 가지 않는다', (tester) async {
    mockPlatform(tester);
    final router = await pumpRouted(tester);
    await openChooser(tester, '비문학 훈련소');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('초등'), findsNothing);
    expect(locationOf(router), '/');
    // 다시 누를 수 있다(잠김 해제).
    await openChooser(tester, '비문학 훈련소');
    expect(find.text('고등'), findsOneWidget);
  });

  testWidgets('초등 국어학습소 → 초등 독해 / 초등 어휘', (tester) async {
    mockPlatform(tester);
    final router = await pumpRouted(tester);

    await openChooser(tester, '초등 국어학습소');
    await pick(tester, 'korean-door-elem-reading');
    expect(
      locationOf(router),
      StagedReadingRoutes.trainingOf(track: StagedReadingTrack.elementary),
    );

    router.go('/');
    await tester.pumpAndSettle();
    await openChooser(tester, '초등 국어학습소');
    await pick(tester, 'korean-door-elem-vocab');
    expect(locationOf(router), '${AppRoutes.koreanVocabulary}?scope=elementary');
  });

  testWidgets('비문학 훈련소 → 초등 / 중등 / 고등', (tester) async {
    mockPlatform(tester);
    final router = await pumpRouted(tester);

    final cases = <String, String>{
      'korean-door-nonfiction-elementary': StagedReadingRoutes.trainingOf(
        track: StagedReadingTrack.elementary,
      ),
      'korean-door-nonfiction-middle': StagedReadingRoutes.trainingOf(
        track: StagedReadingTrack.middle,
      ),
      'korean-door-nonfiction-high': AppRoutes.nonfictionLineage,
    };
    for (final entry in cases.entries) {
      router.go('/');
      await tester.pumpAndSettle();
      await openChooser(tester, '비문학 훈련소');
      expect(find.text('초등'), findsOneWidget);
      expect(find.text('중등'), findsOneWidget);
      expect(find.text('고등'), findsOneWidget);
      await pick(tester, entry.key);
      expect(locationOf(router), entry.value, reason: entry.key);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('어휘훈련소는 중·고등 범위로 바로 연다', (tester) async {
    mockPlatform(tester);
    final router = await pumpRouted(tester);

    await tester.tap(find.text('어휘훈련소'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(locationOf(router), '${AppRoutes.koreanVocabulary}?scope=secondary');
  });
}
