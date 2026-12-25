// 블록게임(땅따먹기) 진입·방 만들기 흐름의 아기자기한 모션 검증.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/lounge/presentation/lounge_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_memory.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_cute_motion.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_lobby_screen.dart';

ValueKey<String> _k(String s) => ValueKey(s);

double _scaleOf(WidgetTester t, Finder bounce) {
  final scale = t.widget<AnimatedScale>(
    find.descendant(of: bounce, matching: find.byType(AnimatedScale)).first,
  );
  return scale.scale;
}

void main() {
  testWidgets('버튼은 누르면 쫀득하게 줄고 떼면 원래 크기로 돌아온다', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: PvpPressBounce(
              key: ValueKey('bounce'),
              child: SizedBox(width: 120, height: 48),
            ),
          ),
        ),
      ),
    );
    final bounce = find.byKey(const ValueKey('bounce'));
    expect(_scaleOf(t, bounce), 1);

    final gesture = await t.startGesture(t.getCenter(bounce));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(_scaleOf(t, bounce), lessThan(1));

    await gesture.up();
    await t.pump();
    await t.pumpAndSettle();
    expect(_scaleOf(t, bounce), 1);
    // 반복 애니메이션이 없어 프레임이 더 예약되지 않는다.
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('등장 연출은 한 번만 재생되고 끝나면 멈춘다', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: PvpPopIn(
          delay: Duration(milliseconds: 80),
          child: SizedBox(width: 40, height: 40),
        ),
      ),
    );
    double opacity() => t
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(PvpPopIn),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;
    expect(opacity(), 0);
    await t.pump(const Duration(milliseconds: 60));
    expect(opacity(), 0);
    await t.pumpAndSettle();
    expect(opacity(), 1);
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('단계 전환은 이전 화면을 겹쳐 두지 않고 새 화면만 등장시킨다', (t) async {
    Widget app(String key) => MaterialApp(
      home: PvpStepSwitcher(
        stepKey: key,
        child: SizedBox(key: const ValueKey('same'), child: Text(key)),
      ),
    );
    await t.pumpWidget(app('a'));
    await t.pumpWidget(app('b'));
    await t.pump(const Duration(milliseconds: 80));
    // 같은 Key를 가진 이전·다음 화면이 동시에 트리에 있으면 오류가 난다.
    expect(t.takeException(), isNull);
    expect(find.byKey(const ValueKey('same')), findsOneWidget);
    expect(find.text('a'), findsNothing);
    final fade = t.widget<FadeTransition>(
      find.descendant(
        of: find.byType(PvpStepSwitcher),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, lessThan(1));
    await t.pumpAndSettle();
    expect(fade.opacity.value, 1);
  });

  testWidgets('커스텀 화면 전환은 fade + scale로 들어오고 320ms 안에 끝난다', (t) async {
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        home: const Scaffold(body: Text('hub')),
      ),
    );
    nav.currentState!.push(
      pvpCuteRoute<void>(
        builder: (_) => const Scaffold(body: Text('lobby')),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(ScaleTransition), findsWidgets);
    expect(find.byType(FadeTransition), findsWidgets);
    await t.pump(const Duration(milliseconds: 240));
    await t.pumpAndSettle();
    expect(find.text('lobby'), findsOneWidget);
    final route = ModalRoute.of(t.element(find.text('lobby')))!;
    expect(route.animation!.value, 1);
  });

  group('로비 흐름', () {
    Future<void> pumpLobby(WidgetTester t, Widget home) async {
      t.view.physicalSize = const Size(1280, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({
        StorageKeys.horongOrbWallet: jsonEncode({'balance': 5}),
        StorageKeys.customDisplayName: '모페학생',
      });
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          loungeBlockRemoteRankingProvider.overrideWithValue(null),
          loungeBlockSignedInUidProvider.overrideWithValue(null),
          pvpOnlineRoomServiceProvider.overrideWithValue(null),
        ],
      );
      addTearDown(c.dispose);
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(home: home),
        ),
      );
      await t.pump(const Duration(milliseconds: 50));
    }

    testWidgets('블록게임 허브 카드가 순서대로 등장하고 같이하기 카드에 누름 탄성이 있다', (t) async {
      await pumpLobby(t, const LoungeScreen());
      expect(find.byType(PvpPopIn), findsNWidgets(4));
      final card = find.byKey(_k('lounge-block-pvp-open'));
      final bounce = find.descendant(
        of: card,
        matching: find.byType(PvpPressBounce),
      );
      expect(bounce, findsOneWidget);
      final g = await t.startGesture(
        t.getCenter(card),
        kind: PointerDeviceKind.touch,
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(_scaleOf(t, bounce), lessThan(1));
      await g.up();
      await t.pump();
      // 손을 떼면 카드가 대전 로비를 열므로, 화면이 넘어가기 전에 탄성이 돌아오는지 본다.
      await t.pump(const Duration(milliseconds: 260));
      expect(bounce, findsOneWidget);
      expect(_scaleOf(t, bounce), 1);
      await t.pumpAndSettle();
    });

    testWidgets('같이하기 → 방 만들기 → 대기방 단계 전환에 등장 연출이 있고 pumpAndSettle이 끝난다', (
      t,
    ) async {
      final server = PvpMemoryServer(random: math.Random(3));
      await pumpLobby(
        t,
        LoungePvpLobbyScreen(service: InMemoryPvpRoomService(server, 'me')),
      );
      expect(find.byType(PvpStepSwitcher), findsOneWidget);

      await t.tap(find.byKey(_k('pvp-together-1v1')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 80));
      expect(find.byKey(_k('pvp-step-together')), findsNothing);
      expect(find.byKey(_k('pvp-step-ways')), findsOneWidget);
      await t.pumpAndSettle();

      final way = find.byKey(_k('pvp-way-create'));
      expect(
        find.ancestor(of: way, matching: find.byType(PvpPressBounce)),
        findsOneWidget,
      );
      await t.tap(way);
      await t.pumpAndSettle();
      expect(find.byKey(_k('pvp-step-create')), findsOneWidget);

      // 옵션 칩: 선택 전환은 AnimatedContainer·AnimatedScale로 부드럽게.
      final ranked = find.byKey(_k('pvp-mode-ranked'));
      expect(
        find.descendant(of: ranked, matching: find.byType(AnimatedContainer)),
        findsOneWidget,
      );
      await t.tap(ranked);
      await t.pumpAndSettle();

      final create = find.byKey(_k('pvp-room-create'));
      expect(
        find.ancestor(of: create, matching: find.byType(PvpPressBounce)),
        findsOneWidget,
      );
      await t.tap(create);
      await t.pump();
      await t.pump();
      await t.pumpAndSettle();
      expect(find.byKey(_k('pvp-room-code')), findsOneWidget);
      expect(find.byKey(_k('pvp-lobby-settings')), findsOneWidget);
      expect(t.takeException(), isNull);

      // 뒤로: 대기방에서는 로비를 벗어난다.
      expect(
        find.ancestor(
          of: find.byKey(_k('pvp-ready')),
          matching: find.byType(PvpPressBounce),
        ),
        findsOneWidget,
      );
    });

    testWidgets('허브의 같이하기는 커스텀 전환으로 대전 로비를 연다', (t) async {
      await pumpLobby(t, const LoungeScreen());
      await t.pumpAndSettle();
      await t.tap(find.byKey(_k('lounge-block-pvp-open')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 120));
      final route = ModalRoute.of(
        t.element(find.byType(LoungePvpLobbyScreen)),
      )!;
      expect(route, isA<PageRouteBuilder<void>>());
      expect(route.transitionDuration, const Duration(milliseconds: 320));
      await t.pumpAndSettle();
      expect(find.byKey(_k('pvp-step-together')), findsOneWidget);
    });
  });
}
