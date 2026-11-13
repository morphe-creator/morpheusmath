import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';

void main() {
  DuelRoom room({
    String status = 'waiting',
    String matchKind = 'online',
    String visibility = 'listed',
    int maxPlayers = 2,
    Map<String, Map<String, String>> members = const {
      'host': {'uid': 'host', 'displayName': '방장', 'status': 'joined'},
    },
  }) {
    return DuelRoom.fromDoc('r', {
      'hostUid': 'host',
      'status': status,
      'subject': 'math',
      'maxPlayers': maxPlayers,
      'questionCount': 20,
      'timeLimitMinutes': 5,
      'matchKind': matchKind,
      'visibility': visibility,
      'band': 'foundation',
      'startMode': 'auto',
      'listTitle': '초등기초 · 20문제 · 5분 · 2인 · 자동',
      'members': members,
    });
  }

  test('채널 대기 목록 키는 밴드마다 하나다', () {
    expect(
      DuelOnlineBand.foundation.waitingListKey,
      'online:foundation:waiting',
    );
    expect(DuelOnlineBand.standard.waitingListKey, 'online:standard:waiting');
    expect(DuelOnlineBand.advanced.waitingListKey, 'online:advanced:waiting');
  });

  test('빈자리가 있으면 들어가고, 이미 있으면 그대로 둔다', () {
    final open = room();
    expect(open.blockOnlineJoin('guest'), isNull);
    expect(open.blockOnlineJoin('host'), isNull);
    expect(open.visibleInOnlineList(null), isTrue);
    expect(open.visibleInOnlineList('guest'), isTrue);
  });

  test('가득 찬 방은 안에 있는 사람만 목록에서 다시 연다', () {
    final full = room(
      members: const {
        'host': {'uid': 'host', 'displayName': '방장', 'status': 'joined'},
        'guest': {'uid': 'guest', 'displayName': '손님', 'status': 'ready'},
      },
    );
    expect(full.blockOnlineJoin('other'), '방이 가득 찼습니다.');
    expect(full.blockOnlineJoin('host'), isNull);
    expect(full.visibleInOnlineList('other'), isFalse);
    expect(full.visibleInOnlineList(null), isFalse);
    expect(full.visibleInOnlineList('host'), isTrue);
  });

  test('강퇴된 사람과 이미 시작한 방, 친구 방은 입장할 수 없다', () {
    final kicked = room(
      members: const {
        'host': {'uid': 'host', 'displayName': '방장', 'status': 'joined'},
        'guest': {'uid': 'guest', 'displayName': '손님', 'status': 'kicked'},
      },
    );
    expect(kicked.blockOnlineJoin('guest'), '이 방에는 다시 들어갈 수 없습니다.');

    expect(room(status: 'playing').blockOnlineJoin('guest'), '이미 시작된 방입니다.');
    expect(room(status: 'playing').visibleInOnlineList('host'), isFalse);

    final friend = room(matchKind: 'friend', visibility: 'invite');
    expect(friend.blockOnlineJoin('guest'), '온라인 대기 방이 아닙니다.');
  });

  test('문항 목록만 바꿔 붙인다', () {
    final open = room();
    final next = open.withQuestions(const [
      DuelQuestion(
        id: 'q1',
        prompt: '1+1',
        sentence: '',
        options: ['2', '3'],
        correctIndex: 0,
      ),
    ]);
    expect(open.questions, isEmpty);
    expect(next.questions, hasLength(1));
    expect(next.listTitle, open.listTitle);
    expect(next.members.keys, open.members.keys);
  });
}
