import 'dart:math';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';

/// 대기실 프로필 열 수.
///
/// 4명까지는 한 줄(2인은 왼쪽·오른쪽)이고, 5명째부터 다음 줄에 둔다.
/// 화면이 좁아도 열을 줄이지 않고 칸만 작아진다.
int duelLobbySlotColumns(int slotCount) {
  if (slotCount <= 1) return 1;
  return min(4, slotCount);
}

/// 대기실 무대 배치. 지금 인원이 아니라 방 정원으로 정해서
/// 사람이 들어오고 나가도 화면이 바뀌지 않는다.
enum DuelLobbyArrangement {
  /// 2인 방: 두 카드가 마주 보고 가운데에 VS.
  versus,

  /// 3~4인 방: 받침대 한 줄.
  singleRow,

  /// 5~8인 방: 4칸씩 두 줄.
  twoRows,
}

/// 화면에 그릴 자리 수(2~8).
int duelLobbyCapacity(int maxPlayers) =>
    maxPlayers.clamp(2, StarEconomy.duelMaxPlayers);

DuelLobbyArrangement duelLobbyArrangement(int capacity) {
  if (capacity <= 2) return DuelLobbyArrangement.versus;
  if (capacity <= 4) return DuelLobbyArrangement.singleRow;
  return DuelLobbyArrangement.twoRows;
}

/// 받침대 배치의 줄 수·열 수. VS 배치는 1줄 2칸으로 본다.
({int rows, int cols}) duelLobbyGrid(int capacity) {
  final cap = duelLobbyCapacity(capacity);
  return switch (duelLobbyArrangement(cap)) {
    DuelLobbyArrangement.versus => (rows: 1, cols: 2),
    DuelLobbyArrangement.singleRow => (rows: 1, cols: cap),
    DuelLobbyArrangement.twoRows => (rows: 2, cols: 4),
  };
}

/// 정원만큼의 자리. 방장은 맨 앞 칸에 고정하고, 나머지는 들어온(초대된)
/// 순서대로 채운다. 누가 나가면 뒤 사람이 한 칸씩 당겨진다.
List<DuelMember?> duelLobbySlots({
  required Iterable<DuelMember> members,
  required String hostUid,
  required int capacity,
}) {
  final seated = members.where((m) => m.occupiesSlot).toList();
  DateTime? at(DuelMember m) => m.invitedAt ?? m.joinedAt;
  final order = [for (var i = 0; i < seated.length; i++) i];
  order.sort((ia, ib) {
    final a = seated[ia];
    final b = seated[ib];
    final ah = a.uid == hostUid;
    final bh = b.uid == hostUid;
    if (ah != bh) return ah ? -1 : 1;
    final ta = at(a);
    final tb = at(b);
    if (ta != null && tb != null) {
      final c = ta.compareTo(tb);
      if (c != 0) return c;
    } else if (ta != null) {
      return -1;
    } else if (tb != null) {
      return 1;
    }
    return ia.compareTo(ib);
  });
  final slots = List<DuelMember?>.filled(capacity, null);
  for (var i = 0; i < order.length && i < capacity; i++) {
    slots[i] = seated[order[i]];
  }
  return slots;
}

String _countKo(int n) => switch (n) {
  1 => '한 명',
  2 => '두 명',
  3 => '세 명',
  4 => '네 명',
  _ => '$n명',
};

/// 준비 버튼 아래 한 줄 안내. 왜 아직 시작하지 못하는지 알려 준다.
String duelLobbyStartHint({required DuelRoom room, required String? myUid}) {
  if (room.status != DuelRoomStatus.waiting) return '대결을 시작하고 있어요';
  final live = room.inRoom;
  if (live.length < 2) {
    final invited = room.members.values.any(
      (m) => m.status == DuelMemberStatus.invited,
    );
    return invited ? '초대한 친구가 들어오면 준비할 수 있어요' : '한 명이 더 들어오면 준비할 수 있어요';
  }
  final notReady = live
      .where((m) => m.status == DuelMemberStatus.joined)
      .toList();
  if (notReady.isEmpty) {
    if (room.startMode == DuelStartMode.host) {
      return room.hostUid == myUid
          ? '모두 준비됐어요. 대결 시작을 눌러 주세요'
          : '모두 준비됐어요. 방장이 시작하면 열려요';
    }
    return '모두 준비됐어요. 곧 시작해요';
  }
  final me = myUid == null ? null : room.members[myUid];
  if (me != null && me.status == DuelMemberStatus.joined) {
    if (notReady.length == 1) return '내가 준비하면 시작해요';
    return '준비를 누르고 ${_countKo(notReady.length - 1)}을 더 기다려요';
  }
  return '${_countKo(notReady.length)}이 더 준비하면 시작해요';
}

/// 온라인 대기 방이 닫히는 시각과 그 유지 시간. 친구 방은 null.
({DateTime closesAt, Duration window})? duelLobbyCloseClock(DuelRoom room) {
  if (room.matchKind != DuelMatchKind.online ||
      room.status != DuelRoomStatus.waiting) {
    return null;
  }
  final created = room.createdAt;
  if (created == null) return null;
  final window = room.inRoom.length < 2
      ? DuelOnlineTiming.hostOnlyTtl
      : DuelOnlineTiming.waitingTtl;
  return (closesAt: created.add(window), window: window);
}
