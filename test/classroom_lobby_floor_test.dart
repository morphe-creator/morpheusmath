import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/data/classroom_lobby.dart';
import 'package:morpheusmath/features/main/data/classroom_teachers.dart';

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
}
