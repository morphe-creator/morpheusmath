import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';

void main() {
  test('로비 별 자리는 slot마다 같고 그 방의 숨는 곳 안에 있다', () {
    for (final room in LobbyStarRooms.all) {
      final pockets = LobbyStarPockets.forRoom(room);
      expect(pockets.length, greaterThanOrEqualTo(3), reason: room);
      for (var slot = 490000; slot < 490080; slot++) {
        final a = lobbyStarFraction(slot, pockets);
        final b = lobbyStarFraction(slot, pockets);
        expect(a, b, reason: '$room slot $slot');
        expect(
          pockets.any((pocket) => pocket.contains(a)),
          isTrue,
          reason: '$room slot $slot → $a',
        );
      }
    }
  });

  test('한 방에는 활성 별이 최대 하나다', () {
    expect(LobbyStarLimits.maxStars, 5);
    expect(LobbyStarLimits.maxStarsPerRoom, 1);
  });

  test('별 배치 방 ID는 서로 겹치지 않는다', () {
    expect(LobbyStarRooms.all.toSet().length, LobbyStarRooms.all.length);
    expect(LobbyStarRooms.all.length, 13);
    expect(
      LobbyStarRooms.all,
      containsAll([LobbyStarRooms.floor4Lobby, LobbyStarRooms.floor5Lobby]),
    );
  });

  test('로비 별은 바닥 한 줄에만 붙지 않는다', () {
    final pockets = LobbyStarPockets.forRoom(LobbyStarRooms.mainLobby);
    final ys = <double>[];
    for (var slot = 100; slot < 400; slot++) {
      ys.add(lobbyStarFraction(slot, pockets).dy);
    }
    expect(ys.reduce((a, b) => a < b ? a : b), lessThan(0.70));
    expect(ys.reduce((a, b) => a > b ? a : b), greaterThan(0.84));
  });

  test('교실 별은 아래쪽과 위쪽 숨는 곳을 모두 쓴다', () {
    const rooms = [
      LobbyStarRooms.classroomMath,
      LobbyStarRooms.classroomEnglish,
      LobbyStarRooms.classroomScience,
      LobbyStarRooms.classroomKorean,
      LobbyStarRooms.classroomHistory,
      LobbyStarRooms.classroomSocial,
    ];
    for (final room in rooms) {
      final pockets = LobbyStarPockets.forRoom(room);
      final ys = <double>[
        for (var slot = 200; slot < 500; slot++)
          lobbyStarFraction(slot, pockets).dy,
      ];
      final low = ys.reduce((a, b) => a < b ? a : b);
      final high = ys.reduce((a, b) => a > b ? a : b);
      expect(low, lessThan(0.45), reason: room);
      expect(high, greaterThan(0.75), reason: room);
      expect(high - low, greaterThan(0.35), reason: room);
    }
  });

  test('아직 찾지 못한 개수는 1층 로비에만 그린다', () {
    expect(
      LobbyStarClaim.showsRemainingCount(LobbyStarRooms.mainLobby),
      isTrue,
    );
    for (final room in LobbyStarRooms.all) {
      if (room == LobbyStarRooms.mainLobby) continue;
      expect(LobbyStarClaim.showsRemainingCount(room), isFalse, reason: room);
    }
  });
}
