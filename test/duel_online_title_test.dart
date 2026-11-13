import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

void main() {
  const base = DuelOnlineSettings(
    band: DuelOnlineBand.foundation,
    questionCount: 20,
    timeLimitMinutes: 5,
    maxPlayers: 8,
    startMode: DuelStartMode.auto,
  );

  Map<String, dynamic> roomMap(DuelOnlineSettings settings) => {
    'hostUid': 'host',
    'status': 'waiting',
    'subject': 'math',
    'stageIds': <String>[],
    'stageTitles': <String>[],
    'questions': <Object?>[],
    'settingsLocked': true,
    'maxPlayers': settings.maxPlayers,
    'questionCount': settings.questionCount,
    'timeLimitMinutes': settings.timeLimitMinutes,
    'matchKind': DuelMatchKind.online.name,
    'visibility': DuelRoomVisibility.listed.name,
    'band': settings.band.name,
    'startMode': settings.startMode.name,
    'listTitle': settings.title,
    'members': {
      'host': {'uid': 'host', 'displayName': '방장', 'status': 'joined'},
    },
  };

  test('설정이 바뀌면 방 제목이 바뀐다', () {
    expect(base.title, '초등기초 · 20문제 · 5분 · 8인 · 자동');
    expect(
      const DuelOnlineSettings(
        band: DuelOnlineBand.standard,
        questionCount: 10,
        timeLimitMinutes: 3,
        maxPlayers: 4,
        startMode: DuelStartMode.host,
      ).title,
      '초등기본 · 10문제 · 3분 · 4인 · 방장',
    );
    expect(
      const DuelOnlineSettings(
        band: DuelOnlineBand.advanced,
        questionCount: 20,
        timeLimitMinutes: 5,
        maxPlayers: 8,
        startMode: DuelStartMode.auto,
      ).title,
      isNot(base.title),
    );
  });

  test('만든 뒤 제목 재료를 바꾸면 잠금에 걸린다', () {
    final before = roomMap(base);
    expect(DuelRoomLocks.titleInputsChanged(before, {...before}), isFalse);

    final changedCount = {...before, 'questionCount': 10};
    expect(DuelRoomLocks.titleInputsChanged(before, changedCount), isTrue);
    expect(
      DuelRoom.fromDoc('r', changedCount).onlineTitleMatchesSettings,
      isFalse,
    );

    final changedTitle = {...before, 'listTitle': '내 마음대로'};
    expect(DuelRoomLocks.titleInputsChanged(before, changedTitle), isTrue);

    final room = DuelRoom.fromDoc('r', before);
    expect(room.onlineTitleMatchesSettings, isTrue);
    expect(room.band, DuelOnlineBand.foundation);
    expect(room.visibility, DuelRoomVisibility.listed);
    expect(room.listTitle, base.title);
  });

  test('친구 방은 온라인 제목이 없고 예전 필드만으로 읽힌다', () {
    final room = DuelRoom.fromDoc('old', {
      'hostUid': 'a',
      'status': 'waiting',
      'subject': HomeworkSubject.math.name,
      'maxPlayers': 4,
      'members': {
        'a': {'uid': 'a', 'displayName': 'a', 'status': 'joined'},
      },
    });
    expect(room.matchKind, DuelMatchKind.friend);
    expect(room.visibility, DuelRoomVisibility.invite);
    expect(room.listTitle, isNull);
    expect(room.onlineTitleMatchesSettings, isTrue);
    expect(room.startMode, DuelStartMode.auto);
  });

  test('온라인 잠금 키에 제목 재료가 들어 있다', () {
    expect(
      DuelRoomLocks.online,
      containsAll(DuelRoomLocks.titleInputs),
    );
    expect(DuelRoomLocks.friend, isNot(contains('listTitle')));
  });

  test('선택지 밖의 설정은 방이 될 수 없다', () {
    expect(base.isValid, isTrue);
    expect(
      const DuelOnlineSettings(
        band: DuelOnlineBand.foundation,
        questionCount: 12,
        timeLimitMinutes: 5,
        maxPlayers: 8,
        startMode: DuelStartMode.auto,
      ).isValid,
      isFalse,
    );
    expect(
      const DuelOnlineSettings(
        band: DuelOnlineBand.foundation,
        questionCount: 20,
        timeLimitMinutes: 5,
        maxPlayers: 1,
        startMode: DuelStartMode.auto,
      ).isValid,
      isFalse,
    );
  });
}
