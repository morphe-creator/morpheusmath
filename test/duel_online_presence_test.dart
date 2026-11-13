import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/domain/duel_online_presence.dart';

void main() {
  final created = DateTime.utc(2026, 10, 2, 1);

  DuelRoom room({
    String status = 'waiting',
    String matchKind = 'online',
    String startMode = 'auto',
    DateTime? at,
    Map<String, Map<String, String>> members = const {
      'host': {
        'uid': 'host',
        'displayName': '방장',
        'status': 'joined',
      },
    },
  }) {
    return DuelRoom.fromDoc('r', {
      'hostUid': 'host',
      'status': status,
      'subject': 'math',
      'maxPlayers': 8,
      'matchKind': matchKind,
      'visibility': 'listed',
      'band': 'foundation',
      'startMode': startMode,
      'listTitle': '초등기초 · 20문제 · 5분 · 8인 · 자동',
      if (at != null) 'createdAt': at.toIso8601String(),
      'members': members,
    });
  }

  Map<String, String> seat(String uid, String status, DateTime joined) => {
    'uid': uid,
    'displayName': uid,
    'status': status,
    'joinedAt': joined.toIso8601String(),
  };

  test('방장만 있으면 5분, 두 명 이상이면 15분에 목록에서 빠진다', () {
    final solo = room(at: created);
    final almostFive = created
        .add(DuelOnlineTiming.hostOnlyTtl)
        .subtract(const Duration(seconds: 1));
    final five = created.add(DuelOnlineTiming.hostOnlyTtl);
    expect(solo.isWaitingExpired(almostFive), isFalse);
    expect(solo.visibleInOnlineList('host', now: almostFive), isTrue);
    expect(solo.isWaitingExpired(five), isTrue);
    expect(solo.visibleInOnlineList('host', now: five), isFalse);
    expect(DuelOnlinePresence.sweepWaiting(solo, five)?.cancel, isTrue);

    final pair = room(
      at: created,
      members: {
        'host': seat('host', 'joined', created),
        'a': seat('a', 'joined', created),
      },
    );
    final fifteen = created.add(DuelOnlineTiming.waitingTtl);
    expect(pair.isWaitingExpired(five), isFalse);
    expect(pair.visibleInOnlineList('host', now: five), isTrue);
    expect(pair.isWaitingExpired(fifteen), isTrue);
    expect(pair.visibleInOnlineList('host', now: fifteen), isFalse);
    expect(DuelOnlinePresence.sweepWaiting(pair, fifteen)?.cancel, isTrue);
    expect(
      room(status: 'playing', at: created).isWaitingExpired(fifteen),
      isFalse,
    );
    expect(
      DuelOnlinePresence.sweepWaiting(
        room(
          at: created,
          members: {
            'host': seat('host', 'joined', created),
            'slow': seat('slow', 'joined', created),
          },
        ),
        created.add(const Duration(minutes: 2)),
      ),
      isNull,
    );
  });

  test('직접 나가면 손님은 자리만 비우고 방장 방은 모드에 따른다', () {
    final guestJoined = created.add(const Duration(seconds: 10));
    final open = room(
      at: created,
      members: {
        'host': seat('host', 'joined', created),
        'a': seat('a', 'joined', guestJoined),
        'b': seat('b', 'ready', guestJoined.add(const Duration(seconds: 5))),
      },
    );
    final guest = DuelOnlinePresence.voluntaryLeave(open, 'a');
    expect(guest?.cancel, isFalse);
    expect(guest?.nextHostUid, isNull);
    expect(guest?.releaseUids, ['a']);
    expect(guest?.releaseAs, DuelMemberStatus.left);

    final host = DuelOnlinePresence.voluntaryLeave(open, 'host');
    expect(host?.cancel, isFalse);
    expect(host?.nextHostUid, 'a');
    expect(host?.releaseAs, DuelMemberStatus.left);

    expect(
      DuelOnlinePresence.voluntaryLeave(
        room(at: created, startMode: 'host', members: {
          'host': seat('host', 'joined', created),
          'a': seat('a', 'ready', guestJoined),
        }),
        'host',
      )?.cancel,
      isTrue,
    );
    expect(
      DuelOnlinePresence.voluntaryLeave(room(at: created), 'host')?.cancel,
      isTrue,
    );
    expect(DuelOnlinePresence.voluntaryLeave(open, 'gone'), isNull);
  });

  test('닫힌 방에는 다시 들어가지 못한다', () {
    expect(
      room(status: 'cancelled').blockOnlineJoin('guest'),
      '방이 닫혔습니다.',
    );
  });
}
