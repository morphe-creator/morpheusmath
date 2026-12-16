import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/floor4/presentation/floor4_hub_screen.dart';
import 'package:morpheusmath/features/floor5/presentation/floor5_hub_screen.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_classroom_screen.dart';
import 'package:morpheusmath/features/main/presentation/floor2_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _travelLabel = ValueKey('lobby-travel-label');
const _prev = ValueKey('lobby-travel-prev');
const _next = ValueKey('lobby-travel-next');
const _go = ValueKey('lobby-travel-go');
const _room = ValueKey('floor5-informatics-open');

void main() {
  test('5층과 정보교실은 운영 앱 라우터에 등록되어 있다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    final paths = container
        .read(routerProvider)
        .configuration
        .routes
        .whereType<GoRoute>()
        .map((route) => route.path);
    expect(paths, contains(AppRoutes.lobbyFloor5));
    expect(paths, contains(InformaticsClassroomScreen.route));
    for (final place in LobbyPlaceId.values.where(
      (p) => p != LobbyPlaceId.floor5,
    )) {
      expect(lobbyTravelDestinations(place), contains(LobbyPlaceId.floor5));
    }
    expect(lobbyTravelDestinations(LobbyPlaceId.floor5).map((p) => p.labelKo), [
      '매점',
      '1층',
      '2층',
      '3층',
      '4층',
    ]);
  });

  testWidgets('1층에서 5층을 선택하고 정보교실 뒤로가기 및 4층·2층 이동', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: AppRoutes.main,
      routes: [
        GoRoute(
          path: AppRoutes.main,
          builder: (context, state) => Scaffold(
            body: Align(
              alignment: Alignment.bottomRight,
              child: LobbyFloorTravel(
                current: LobbyPlaceId.floor1,
                onTravel: (place) => navigateLobbyPlace(context, place),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.lobbyFloor2,
          builder: (context, state) => const Floor2HubScreen(),
        ),
        GoRoute(
          path: AppRoutes.lobbyFloor4,
          builder: (context, state) => const Floor4HubScreen(),
        ),
        GoRoute(
          path: AppRoutes.lobbyFloor5,
          builder: (context, state) => const Floor5HubScreen(),
        ),
        GoRoute(
          path: InformaticsClassroomScreen.route,
          builder: (context, state) => const InformaticsClassroomScreen(),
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
    await tester.pumpAndSettle();

    Future<void> press(Key key) async {
      await tester.tap(find.byKey(key), warnIfMissed: false);
      await tester.pumpAndSettle();
    }

    String selected() => tester.widget<Text>(find.byKey(_travelLabel)).data!;
    await press(_prev);
    expect(selected(), '5층');
    await press(_go);
    expect(find.byType(Floor5HubScreen), findsOneWidget);
    expect(find.text('5층 정보·기술'), findsOneWidget);
    expect(find.text('공사 중'), findsNWidgets(2));
    for (final side in ['left', 'right']) {
      final room = find.byKey(ValueKey('floor5-construction-$side'));
      expect(room, findsOneWidget);
      await tester.tap(room, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(Floor5HubScreen), findsOneWidget);
      expect(find.byType(InformaticsClassroomScreen), findsNothing);
      expect(router.canPop(), isFalse);
    }
    final door = tester.getRect(find.byKey(_room));
    expect(door.overlaps(tester.getRect(find.byKey(_go))), isFalse);

    await press(_room);
    expect(find.byType(InformaticsClassroomScreen), findsOneWidget);
    await tester.tap(find.byTooltip('뒤로'));
    await tester.pumpAndSettle();
    expect(find.byType(Floor5HubScreen), findsOneWidget);
    expect(router.canPop(), isFalse);

    await press(_prev);
    expect(selected(), '4층');
    await press(_go);
    expect(find.byType(Floor4HubScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('floor4-lounge-open')), findsOneWidget);
    await press(_prev);
    expect(selected(), '5층');
    await press(_go);
    expect(find.byType(Floor5HubScreen), findsOneWidget);
    await press(_next);
    await press(_next);
    expect(selected(), '2층');
    await press(_go);
    expect(find.byType(Floor2HubScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
