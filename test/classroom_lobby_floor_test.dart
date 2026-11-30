import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/data/classroom_lobby.dart';
import 'package:morpheusmath/features/main/data/classroom_teachers.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';

void main() {
  test('1층 교실에서 나가면 1층 로비로 돌아간다', () {
    expect(ClassroomLobby.routeFor(ClassroomSubject.korean), AppRoutes.main);
    expect(ClassroomLobby.routeFor(ClassroomSubject.math), AppRoutes.main);
    expect(ClassroomLobby.routeFor(ClassroomSubject.english), AppRoutes.main);
    expect(ClassroomLobby.floor1Route, AppRoutes.main);
  });

  test('2층 교실에서 나가면 2층 로비로 돌아간다', () {
    expect(
      ClassroomLobby.routeFor(ClassroomSubject.science),
      AppRoutes.lobbyFloor2,
    );
    expect(
      ClassroomLobby.routeFor(ClassroomSubject.history),
      AppRoutes.lobbyFloor2,
    );
    expect(
      ClassroomLobby.routeFor(ClassroomSubject.social),
      AppRoutes.lobbyFloor2,
    );
    expect(ClassroomLobby.floor2Route, AppRoutes.lobbyFloor2);
  });

  testWidgets('1·2·3층 방 문은 이동 연출 없이 즉시 목적지로 전환한다', (tester) async {
    const source = '/source';
    const destinations = <String>[
      AppRoutes.classroomMath,
      AppRoutes.classroomScience,
      AppRoutes.teachersOffice,
    ];
    var destination = destinations.first;
    final router = GoRouter(
      initialLocation: source,
      routes: [
        GoRoute(
          path: source,
          builder: (context, state) => Material(
            child: TextButton(
              key: const ValueKey('enter-lobby-room'),
              onPressed: () => navigateLobbyRoom(context, destination),
              child: const Text('입장'),
            ),
          ),
        ),
        for (final route in destinations)
          GoRoute(
            path: route,
            builder: (context, state) => Material(child: Text(route)),
          ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    for (final route in destinations) {
      destination = route;
      router.go(source);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('enter-lobby-room')));

      expect(router.routeInformationProvider.value.uri.path, route);
      await tester.pumpAndSettle();
      expect(find.text(route), findsOneWidget);
    }
  });
}
