import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/counsel/data/developer_message_repository.dart';

void main() {
  group('DeveloperMessage.fromMap', () {
    test('필드를 읽고 미리보기를 자른다', () {
      final m = DeveloperMessage.fromMap('a1', {
        'senderUid': 'u1',
        'senderEmail': 'student@example.com',
        'nickname': '은솔',
        'grade': '초3',
        'appVersion': '0.1.4+32',
        'createdAt': DateTime.utc(2026, 11, 24, 12, 30),
        'body':
            '칠판이 가려요. 글씨가 작아서 뒤에서는 잘 안 보여요. 조금 더 크게 해 주세요. 그리고 다음 단원 안내도 더 분명하면 좋겠어요.',
        'read': false,
        'reply': '확인',
        'repliedAt': '2026-11-24T13:00:00Z',
      });
      expect(m.id, 'a1');
      expect(m.senderUid, 'u1');
      expect(m.senderEmail, 'student@example.com');
      expect(m.nickname, '은솔');
      expect(m.grade, '초3');
      expect(m.appVersion, '0.1.4+32');
      expect(m.read, isFalse);
      expect(m.reply, '확인');
      expect(m.hasReply, isTrue);
      expect(m.preview.endsWith('…'), isTrue);
      expect(m.preview.length, lessThanOrEqualTo(49));
      expect(formatDeveloperMessageTimeKo(m.createdAt), '2026.11.24 21:30');
    });
  });

  group('DeveloperMessageRepository', () {
    late FakeFirebaseFirestore db;
    late DeveloperMessageRepository repo;

    setUp(() {
      db = FakeFirebaseFirestore();
      repo = DeveloperMessageRepository(
        firestore: db,
        currentUid: () => 'u1',
        currentEmail: () => 'student@example.com',
      );
    });

    test('빈 글과 너무 긴 글은 보내지 않는다', () async {
      expect(
        () => repo.send(
          body: '   ',
          nickname: '은솔',
          grade: '초3',
          appVersion: '0.1.4+32',
        ),
        throwsA(
          isA<DeveloperMessageException>().having(
            (e) => e.code,
            'code',
            'empty_body',
          ),
        ),
      );
      expect(
        () => repo.send(
          body: '가' * (developerMessageMaxBodyLength + 1),
          nickname: '은솔',
          grade: '초3',
          appVersion: '0.1.4+32',
        ),
        throwsA(
          isA<DeveloperMessageException>().having(
            (e) => e.code,
            'code',
            'too_long',
          ),
        ),
      );
    });

    test('로그인이 없으면 보내지 않는다', () async {
      final unsigned = DeveloperMessageRepository(
        firestore: db,
        currentUid: () => null,
      );
      expect(
        () => unsigned.send(
          body: '칠판이 가려요',
          nickname: '은솔',
          grade: '초3',
          appVersion: '0.1.4+32',
        ),
        throwsA(
          isA<DeveloperMessageException>().having(
            (e) => e.code,
            'code',
            'not_signed_in',
          ),
        ),
      );
    });

    test('쪽지를 저장하고 새 글이 위에 오며 읽음·메모를 남긴다', () async {
      final first = await repo.send(
        body: '  칠판이 가려요  ',
        nickname: '은솔',
        grade: '초3',
        appVersion: '0.1.4+32',
      );
      final later = DeveloperMessageRepository(
        firestore: db,
        currentUid: () => 'u2',
        currentEmail: () => 'u2@example.com',
      );
      final second = await later.send(
        body: '단어장이 느려요',
        nickname: '민재',
        grade: '중1',
        appVersion: '0.1.4+32',
        senderEmail: 'u2@example.com',
      );

      final items = await repo.list();
      expect(items.map((m) => m.id), [second, first]);
      expect(items.first.nickname, '민재');
      expect(items.first.grade, '중1');
      expect(items.first.body, '단어장이 느려요');
      expect(items.first.read, isFalse);
      expect(items.last.body, '칠판이 가려요');
      expect(items.last.senderEmail, 'student@example.com');
      expect(await repo.unreadCount(), 2);

      await repo.markRead(second);
      expect(await repo.unreadCount(), 1);
      final afterRead = await repo.list();
      expect(afterRead.first.read, isTrue);

      await repo.saveReply(second, '  다음 주에 볼게요  ');
      final afterReply = await repo.list();
      expect(afterReply.first.reply, '다음 주에 볼게요');
      expect(afterReply.first.hasReply, isTrue);
      expect(afterReply.first.repliedAt, isNotNull);
    });
  });
}
