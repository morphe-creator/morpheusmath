import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';

void main() {
  test('4층이 장소 이동 목록에 들어 있다', () {
    expect(LobbyPlaceId.floor4.labelKo, '4층');
    expect(LobbyPlaceId.floor4.route, AppRoutes.lobbyFloor4);
    expect(LobbyPlaceId.floor4.isFloor, isTrue);
    expect(
      lobbyTravelDestinations(LobbyPlaceId.floor1).map((e) => e.labelKo),
      ['매점', '2층', '3층', '4층', '5층'],
    );
    expect(
      lobbyTravelDestinations(LobbyPlaceId.floor4).map((e) => e.labelKo),
      ['매점', '1층', '2층', '3층', '5층'],
    );
    expect(
      lobbyTravelDestinations(LobbyPlaceId.shop).map((e) => e.labelKo),
      ['1층', '2층', '3층', '4층', '5층'],
    );
  });
}
