import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';

/// 대기 중인 온라인 방에서 자리를 어떻게 비울지.
class DuelOnlineSweep {
  const DuelOnlineSweep._({
    required this.cancel,
    required this.releaseUids,
    required this.releaseAs,
    this.nextHostUid,
  });

  const DuelOnlineSweep.cancel()
    : this._(
        cancel: true,
        releaseUids: const [],
        releaseAs: DuelMemberStatus.left,
      );

  const DuelOnlineSweep.release(
    List<String> uids, {
    required DuelMemberStatus releaseAs,
  }) : this._(cancel: false, releaseUids: uids, releaseAs: releaseAs);

  const DuelOnlineSweep.handoff({
    required String nextHostUid,
    required List<String> releaseUids,
    required DuelMemberStatus releaseAs,
  }) : this._(
         cancel: false,
         releaseUids: releaseUids,
         releaseAs: releaseAs,
         nextHostUid: nextHostUid,
       );

  final bool cancel;
  final List<String> releaseUids;
  final DuelMemberStatus releaseAs;
  final String? nextHostUid;

  DuelOnlineSweep withoutHost() {
    if (nextHostUid == null) return this;
    return DuelOnlineSweep.release(releaseUids, releaseAs: releaseAs);
  }
}

/// 온라인 대기실의 나가기와 유지 시간. 서버 시각표는 쓰지 않는다.
abstract final class DuelOnlinePresence {
  static DuelOnlineSweep? voluntaryLeave(DuelRoom room, String uid) {
    if (!_openOnline(room)) return null;
    final me = room.members[uid];
    if (me == null || !me.isInRoom) return null;
    if (room.hostUid != uid) {
      return DuelOnlineSweep.release(
        [uid],
        releaseAs: DuelMemberStatus.left,
      );
    }
    final others = room.inRoom.where((m) => m.uid != uid);
    if (room.startMode == DuelStartMode.host || others.isEmpty) {
      return const DuelOnlineSweep.cancel();
    }
    final next = _earliest(room, others);
    if (next == null) return const DuelOnlineSweep.cancel();
    return DuelOnlineSweep.handoff(
      nextHostUid: next,
      releaseUids: [uid],
      releaseAs: DuelMemberStatus.left,
    );
  }

  /// 방장만 있으면 5분, 두 명 이상이면 15분이 지나면 방을 닫는다.
  static DuelOnlineSweep? sweepWaiting(DuelRoom room, DateTime now) {
    if (!_openOnline(room)) return null;
    if (room.isWaitingExpired(now)) return const DuelOnlineSweep.cancel();
    return null;
  }

  static bool _openOnline(DuelRoom room) =>
      room.matchKind == DuelMatchKind.online &&
      room.status == DuelRoomStatus.waiting;

  static String? _earliest(DuelRoom room, Iterable<DuelMember> members) {
    final list = members.toList();
    if (list.isEmpty) return null;
    list.sort((a, b) {
      final at =
          a.joinedAt ??
          room.createdAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bt =
          b.joinedAt ??
          room.createdAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final byTime = at.compareTo(bt);
      if (byTime != 0) return byTime;
      return a.uid.compareTo(b.uid);
    });
    return list.first.uid;
  }
}
