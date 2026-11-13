import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

void main() {
  DuelMember m({
    required String uid,
    required int correct,
    required int ms,
  }) =>
      DuelMember(
        uid: uid,
        displayName: uid,
        status: DuelMemberStatus.submitted,
        correctCount: correct,
        elapsedMs: ms,
      );

  test('점수가 같으면 더 빠른 쪽이 이긴다', () {
    final o = DuelOutcome.fromMembers([
      m(uid: 'a', correct: 7, ms: 40000),
      m(uid: 'b', correct: 7, ms: 32000),
    ]);
    expect(o.kind, DuelRecordKind.win);
    expect(o.winnerUids, ['b']);
  });

  test('한 명만 있으면 시작 조건이 아니다', () {
    final room = DuelRoom(
      id: 'r',
      hostUid: 'a',
      status: DuelRoomStatus.waiting,
      subject: HomeworkSubject.korean,
      stageIds: const [],
      stageTitles: const [],
      questions: const [],
      settingsLocked: true,
      members: {
        'a': DuelMember(
          uid: 'a',
          displayName: 'a',
          status: DuelMemberStatus.ready,
        ),
      },
      maxPlayers: 4,
    );
    expect(room.allInRoomReady, isFalse);
  });

  test('첫 제출 후 2분이 지나면 강제 종료 시각이 된다', () {
    final first = DateTime(2026, 9, 28, 12, 0, 0);
    final room = DuelRoom(
      id: 'r',
      hostUid: 'a',
      status: DuelRoomStatus.playing,
      subject: HomeworkSubject.math,
      stageIds: const [],
      stageTitles: const [],
      questions: const [],
      settingsLocked: true,
      members: {
        'a': DuelMember(
          uid: 'a',
          displayName: 'a',
          status: DuelMemberStatus.submitted,
          submittedAt: first,
          correctCount: 8,
        ),
        'b': DuelMember(
          uid: 'b',
          displayName: 'b',
          status: DuelMemberStatus.playing,
        ),
      },
      maxPlayers: 4,
      timeLimitMinutes: 5,
      firstSubmittedAt: first,
    );
    expect(room.forceEndAt, first.add(DuelOnlineTiming.settleGrace));
    expect(room.forceEndDue(first.add(const Duration(minutes: 1))), isFalse);
    expect(room.forceEndDue(first.add(const Duration(minutes: 2))), isTrue);
    expect(room.allSubmitted, isFalse);
    expect(
      room.waitSecondsLeft(now: first.add(const Duration(seconds: 50))),
      70,
    );
    expect(room.waitSecondsLeft(now: first.add(const Duration(minutes: 2))), 0);
  });

  test('첫 제출 시각이 없으면 제출 시각부터 2분을 센다', () {
    final submitted = DateTime(2026, 9, 28, 12, 0, 0);
    final room = DuelRoom(
      id: 'r',
      hostUid: 'a',
      status: DuelRoomStatus.playing,
      subject: HomeworkSubject.math,
      stageIds: const [],
      stageTitles: const [],
      questions: const [],
      settingsLocked: true,
      members: {
        'a': DuelMember(
          uid: 'a',
          displayName: 'a',
          status: DuelMemberStatus.submitted,
        ),
      },
      maxPlayers: 4,
      timeLimitMinutes: 5,
    );
    expect(
      room.waitSecondsLeft(
        now: submitted.add(const Duration(seconds: 3)),
        fallbackStart: submitted,
      ),
      117,
    );
  });

  test('점수와 시간이 모두 같으면 무승부', () {
    final o = DuelOutcome.fromMembers([
      m(uid: 'a', correct: 5, ms: 10000),
      m(uid: 'b', correct: 5, ms: 10000),
    ]);
    expect(o.kind, DuelRecordKind.draw);
    expect(o.winnerUids, ['a', 'b']);
  });
}
