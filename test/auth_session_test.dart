import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/auth_session.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_connection_banner.dart';

void main() {
  group('resolveLobbyAuthNotice', () {
    test('세션 복원 전에는 로그인되어 있지 않아도 경고를 숨긴다', () {
      expect(
        resolveLobbyAuthNotice(
          authRestoreFinished: false,
          signedIn: false,
        ),
        LobbyAuthNotice.hidden,
      );
    });

    test('복원 전 로그인 흔적이 있어도 경고를 숨긴다', () {
      expect(
        resolveLobbyAuthNotice(
          authRestoreFinished: false,
          signedIn: true,
          online: false,
        ),
        LobbyAuthNotice.hidden,
      );
    });

    test('복원 후 로그인이 없으면 게스트 경고를 띄운다', () {
      expect(
        resolveLobbyAuthNotice(
          authRestoreFinished: true,
          signedIn: false,
        ),
        LobbyAuthNotice.guest,
      );
    });

    test('복원 후 로그인이 있고 온라인이면 경고를 숨긴다', () {
      expect(
        resolveLobbyAuthNotice(
          authRestoreFinished: true,
          signedIn: true,
          online: true,
        ),
        LobbyAuthNotice.hidden,
      );
    });

    test('복원 후 로그인은 됐지만 오프라인이면 연결 안내만 띄운다', () {
      expect(
        resolveLobbyAuthNotice(
          authRestoreFinished: true,
          signedIn: true,
          online: false,
        ),
        LobbyAuthNotice.offline,
      );
    });

    test('로그인된 뒤에도 연결 확인 중이면 경고를 숨긴다', () {
      expect(
        resolveLobbyAuthNotice(
          authRestoreFinished: true,
          signedIn: true,
        ),
        LobbyAuthNotice.hidden,
      );
    });
  });

  group('waitForPersistedAuthState', () {
    test('이미 사용자가 있으면 스트림을 기다리지 않는다', () async {
      final user = await waitForPersistedAuthState<String>(
        current: 'uid-1',
        authStateChanges: const Stream.empty(),
        timeout: const Duration(milliseconds: 50),
      );
      expect(user, 'uid-1');
    });

    test('현재 값이 없으면 첫 auth 이벤트를 기다린다', () async {
      final user = await waitForPersistedAuthState<String>(
        current: null,
        authStateChanges: Stream<String?>.fromIterable(['uid-restored']),
        timeout: const Duration(milliseconds: 200),
      );
      expect(user, 'uid-restored');
    });

    test('첫 이벤트가 널이면 로그인이 없는 것으로 본다', () async {
      final user = await waitForPersistedAuthState<String>(
        current: null,
        authStateChanges: Stream<String?>.fromIterable([null]),
        timeout: const Duration(milliseconds: 200),
      );
      expect(user, isNull);
    });

    test('제한 시간 안에 이벤트가 없으면 현재 값(널)을 돌려준다', () async {
      final controller = StreamController<String?>();
      addTearDown(controller.close);
      final user = await waitForPersistedAuthState<String>(
        current: null,
        authStateChanges: controller.stream,
        timeout: const Duration(milliseconds: 30),
      );
      expect(user, isNull);
    });

    test('스트림이 이벤트 없이 닫혀도 널을 돌려준다', () async {
      final user = await waitForPersistedAuthState<String>(
        current: null,
        authStateChanges: const Stream.empty(),
        timeout: const Duration(milliseconds: 30),
      );
      expect(user, isNull);
    });
  });

  testWidgets('로그인하기를 누르면 상점이 아니라 구글 로그인 콜백을 실행한다', (tester) async {
    var loginCalls = 0;
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (context, _) => Scaffold(
            body: TextButton(
              key: const ValueKey('open-guest'),
              onPressed: () {
                unawaited(
                  showLobbyGuestDialog(
                    context,
                    onLogin: () async {
                      loginCalls += 1;
                    },
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.shop,
          builder: (_, _) => const Scaffold(body: Text('shop-login')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-guest')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lobby-guest-login')));
    await tester.pumpAndSettle();

    expect(loginCalls, 1);
    expect(find.text('shop-login'), findsNothing);
  });
}
