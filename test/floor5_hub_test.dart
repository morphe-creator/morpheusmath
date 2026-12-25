import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/floor4/presentation/floor4_hub_screen.dart';
import 'package:morpheusmath/features/floor5/presentation/floor5_hub_screen.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_classroom_screen.dart';
import 'package:morpheusmath/features/main/presentation/floor2_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_nameplate.dart';
import 'package:morpheusmath/features/second_language/presentation/second_language_hub_screen.dart';
import 'package:morpheusmath/features/tech_home/tech_home_classroom.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _travelLabel = ValueKey('lobby-travel-label');
const _prev = ValueKey('lobby-travel-prev');
const _next = ValueKey('lobby-travel-next');
const _go = ValueKey('lobby-travel-go');
const _room = ValueKey('floor5-informatics-open');
const _secondLang = ValueKey('floor5-second-language-open');
const _techHome = ValueKey('floor5-tech-home-open');

void main() {
  test('5층, 정보교실, 제2외국어관은 운영 앱 라우터에 등록되어 있다', () async {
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
    expect(paths, contains(SecondLanguageHubScreen.route));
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

  testWidgets('일반 학생 계정: 5층 왼쪽 기술·가정과 오른쪽 제2외국어관이 열려 진입·복귀 가능', (tester) async {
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
        GoRoute(
          path: SecondLanguageHubScreen.route,
          builder: (context, state) => const SecondLanguageHubScreen(),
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
    // 왼쪽 기술·가정(2026-12-25)과 오른쪽 제2외국어관 모두 일반 학생에게 열린다.
    expect(find.text('공사 중'), findsNothing);
    expect(find.byKey(const ValueKey('floor5-construction-left')), findsNothing);
    expect(find.byKey(const ValueKey('floor5-construction-right')), findsNothing);
    expect(find.byKey(_secondLang), findsOneWidget);
    expect(find.byKey(_techHome), findsOneWidget);
    expect(find.text('기술·가정'), findsOneWidget);
    expect(find.text('고등 정보교실'), findsOneWidget);
    expect(find.text('제2외국어관'), findsOneWidget);
    // 세 문 명판은 정보교실과 같은 글자 스타일(크기 22 · w900 · 크림색)이고, 따로 판을 그리지 않는다.
    for (final label in ['기술·가정', '고등 정보교실', '제2외국어관']) {
      final style = tester.widget<Text>(find.text(label)).style!;
      expect(style.fontSize, 22, reason: label);
      expect(style.fontWeight, FontWeight.w900, reason: label);
      expect(style.color, const Color(0xFFFFF3C4), reason: label);
    }
    expect(find.byType(SchoolNameplate), findsOneWidget); // 왼쪽 위 「5층 정보·기술」만

    await tester.tap(find.byKey(_techHome), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TechHomeClassroom), findsOneWidget);
    Navigator.of(tester.element(find.byType(TechHomeClassroom))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(Floor5HubScreen), findsOneWidget);

    await tester.tap(find.byKey(_secondLang), warnIfMissed: false);
    await tester.pump();
    final firstLesson = find.textContaining('히라가나 あ행');
    for (var attempt = 0; attempt < 80 && firstLesson.evaluate().isEmpty; attempt++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 25));
    }
    expect(firstLesson, findsWidgets);
    await tester.pumpAndSettle();
    expect(find.byType(SecondLanguageHubScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('second-lang-back')));
    await tester.pumpAndSettle();
    expect(find.byType(Floor5HubScreen), findsOneWidget);

    final door = tester.getRect(find.byKey(_room));
    expect(door.overlaps(tester.getRect(find.byKey(_go))), isFalse);

    // 중앙 문: 고등 정보교실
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

  testWidgets('개발자 계정: 두 교실이 열리고 제2외국어관 진입·복귀 가능', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      StorageKeys.googleUserId: 'test-developer',
      StorageKeys.googleUserEmail: AdminConfig.googleEmail,
    });
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: AppRoutes.lobbyFloor5,
      routes: [
        GoRoute(
          path: AppRoutes.lobbyFloor5,
          builder: (context, state) => const Floor5HubScreen(),
        ),
        GoRoute(
          path: SecondLanguageHubScreen.route,
          builder: (context, state) => const SecondLanguageHubScreen(),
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

    // 기존 공개 플래그를 켜지 않아도 로그인한 개발자에게 두 문이 열린다.
    expect(find.text('공사 중'), findsNothing);
    expect(find.byKey(_techHome), findsOneWidget);
    expect(find.text('제2외국어관'), findsOneWidget);
    expect(find.byKey(_secondLang), findsOneWidget);

    await tester.tap(find.byKey(_secondLang), warnIfMissed: false);
    await tester.pump();
    // Asset reads complete on the real clock; fake-time settling alone can
    // keep pumping the loading indicator before a larger catalog is ready.
    final firstLesson = find.textContaining('히라가나 あ행');
    for (var attempt = 0; attempt < 80 && firstLesson.evaluate().isEmpty; attempt++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 25));
    }
    expect(firstLesson, findsWidgets);
    await tester.pumpAndSettle();
    expect(find.byType(SecondLanguageHubScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('second-lang-back')));
    await tester.pumpAndSettle();
    expect(find.byType(Floor5HubScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
