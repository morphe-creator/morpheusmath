import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends Fake implements CloudSyncService {}

void main() {
  group('InboxNotifications', () {
    test('total sums requests, unclaimed gifts, and unread mails', () {
      expect(
        InboxNotifications.total(
          incomingRequests: 1,
          unclaimedGifts: 2,
          unreadMails: 3,
        ),
        6,
      );
      expect(
        InboxNotifications.total(
          incomingRequests: 0,
          unclaimedGifts: 0,
          unreadMails: 0,
        ),
        0,
      );
    });

    test('badgeLabel hides zero and caps at 99+', () {
      expect(InboxNotifications.badgeLabel(0), isNull);
      expect(InboxNotifications.badgeLabel(-3), isNull);
      expect(InboxNotifications.badgeLabel(1), '1');
      expect(InboxNotifications.badgeLabel(99), '99');
      expect(InboxNotifications.badgeLabel(100), '99+');
      expect(InboxNotifications.badgeLabel(250), '99+');
    });

    test('inbox and connect counts are split and homework stays in inbox', () {
      expect(
        InboxNotifications.inboxTabCount(
          unclaimedGifts: 2,
          unreadMails: 3,
          assignedHomework: 4,
        ),
        9,
      );
      expect(InboxNotifications.connectCount(incomingRequests: 5), 5);
      const counts = InboxNotificationCounts(
        incomingRequests: 5,
        unclaimedGifts: 2,
        unreadMails: 3,
        assignedHomework: 4,
      );
      expect(counts.connect, 5);
      expect(counts.inbox, 9);
      expect(counts.social, 14);
      expect(
        InboxNotifications.total(
          incomingRequests: 5,
          unclaimedGifts: 2,
          unreadMails: 3,
        ),
        10,
      );
    });

    test('unclaimed gifts cannot be deleted, claimed or local ones can', () {
      const unclaimed = GiftMail(
        id: 'g1',
        fromUid: 'admin',
        toUid: 'me',
        fromName: '관리자',
        subject: '선물',
        redStars: 5,
      );
      const claimed = GiftMail(
        id: 'g2',
        fromUid: 'admin',
        toUid: 'me',
        fromName: '관리자',
        subject: '선물',
        redStars: 3,
        claimed: true,
      );
      expect(InboxNotifications.canDeleteGift(unclaimed), isFalse);
      expect(InboxNotifications.canBulkDeleteGift(unclaimed), isFalse);
      expect(
        InboxNotifications.canDeleteGift(
          unclaimed,
          locallyClaimed: const {'g1'},
        ),
        isTrue,
      );
      expect(InboxNotifications.canDeleteGift(claimed), isTrue);
      expect(InboxNotifications.canBulkDeleteGift(claimed), isTrue);
    });

    test('bulk delete includes only read progress mail', () {
      const unread = ProgressMail(
        id: 'm1',
        fromUid: 'a',
        toUid: 'me',
        fromName: '친구',
        subject: '진도',
        progress: ProgressSummary(),
      );
      const read = ProgressMail(
        id: 'm2',
        fromUid: 'a',
        toUid: 'me',
        fromName: '친구',
        subject: '진도',
        progress: ProgressSummary(),
        read: true,
      );
      expect(InboxNotifications.canBulkDeleteProgressMail(unread), isFalse);
      expect(InboxNotifications.canBulkDeleteProgressMail(read), isTrue);
    });
  });

  group('FriendRepository mail delete and counts', () {
    late FakeFirebaseFirestore db;
    late SharedPreferences prefs;

    Future<FriendRepository> repository(String uid) async => FriendRepository(
      _Sync(),
      prefs,
      firestore: db,
      auth: MockFirebaseAuth(mockUser: MockUser(uid: uid), signedIn: true),
    );

    Future<void> seedMail({
      required String id,
      required String toUid,
      bool read = false,
    }) async {
      await db.collection('progressMails').doc(id).set({
        'fromUid': 'sender',
        'toUid': toUid,
        'fromName': '보낸 사람',
        'subject': id,
        'progress': const ProgressSummary().toMap(),
        'read': read,
        'createdAt': '2026-11-10T10:00:00',
      });
    }

    Future<void> seedGift({
      required String id,
      required String toUid,
      bool claimed = false,
      int stars = 4,
    }) async {
      await db.collection('giftMails').doc(id).set({
        'fromUid': 'admin',
        'toUid': toUid,
        'fromName': '관리자',
        'subject': '만능 별',
        'redStars': stars,
        'claimed': claimed,
        'createdAt': '2026-11-10T10:00:00',
      });
    }

    Future<void> seedRequest(String id) async {
      await db.collection('friendRequests').doc(id).set({
        'fromUid': 'sender',
        'toUid': 'me',
        'fromName': '보낸 사람',
        'status': 'pending',
        'relationOffer': 'friend',
        'createdAt': '2026-11-10T10:00:00',
      });
    }

    setUp(() async {
      db = FakeFirebaseFirestore();
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test(
      'countUnreadNotifications sums requests, gifts, and unread mail',
      () async {
        final me = await repository('me');
        expect(await me.countUnreadNotifications(), 0);
        await seedRequest('r1');
        await seedMail(id: 'u1', toUid: 'me', read: false);
        await seedMail(id: 'rmail', toUid: 'me', read: true);
        await seedGift(id: 'gOpen', toUid: 'me', claimed: false);
        await seedGift(id: 'gDone', toUid: 'me', claimed: true);
        expect(await me.countUnreadNotifications(), 3);
        expect(
          await me.countUnreadNotifications(locallyClaimed: const {'gOpen'}),
          2,
        );
      },
    );

    test('deleteProgressMail removes the document and it stays gone', () async {
      final me = await repository('me');
      await seedMail(id: 'keep', toUid: 'me', read: true);
      await seedMail(id: 'gone', toUid: 'me', read: false);
      expect(await me.deleteProgressMail('gone'), isNull);
      expect(
        (await db.collection('progressMails').doc('gone').get()).exists,
        isFalse,
      );
      expect(
        (await db.collection('progressMails').doc('keep').get()).exists,
        isTrue,
      );
      expect((await me.listInbox()).map((m) => m.id), ['keep']);
    });

    test('unclaimed gift is not deleted; claimed gift is removed', () async {
      final me = await repository('me');
      await seedGift(id: 'open', toUid: 'me', claimed: false);
      await seedGift(id: 'done', toUid: 'me', claimed: true);
      expect(await me.deleteGiftMail('open'), '아직 받지 않은 선물은 지울 수 없습니다');
      expect(
        (await db.collection('giftMails').doc('open').get()).exists,
        isTrue,
      );
      expect(await me.deleteGiftMail('done'), isNull);
      expect(
        (await db.collection('giftMails').doc('done').get()).exists,
        isFalse,
      );
      expect(
        await me.deleteGiftMail('open', locallyClaimed: const {'open'}),
        isNull,
      );
      expect(
        (await db.collection('giftMails').doc('open').get()).exists,
        isFalse,
      );
    });

    test('deleteReadInbox removes only read mail and claimed gifts', () async {
      final me = await repository('me');
      await seedMail(id: 'unread', toUid: 'me', read: false);
      await seedMail(id: 'read1', toUid: 'me', read: true);
      await seedGift(id: 'open', toUid: 'me', claimed: false);
      await seedGift(id: 'done', toUid: 'me', claimed: true);
      expect(await me.deleteReadInbox(), 2);
      final mails = (await me.listInbox()).map((m) => m.id).toSet();
      final gifts = (await me.listGiftInbox()).map((g) => g.id).toSet();
      expect(mails, {'unread'});
      expect(gifts, {'open'});
    });

    test('cannot delete another user mail', () async {
      final me = await repository('me');
      await seedMail(id: 'other', toUid: 'someone', read: true);
      await seedGift(id: 'otherGift', toUid: 'someone', claimed: true);
      expect(await me.deleteProgressMail('other'), '이 우편을 지울 수 없습니다');
      expect(await me.deleteGiftMail('otherGift'), '이 우편을 지울 수 없습니다');
      expect(
        (await db.collection('progressMails').doc('other').get()).exists,
        isTrue,
      );
      expect(
        (await db.collection('giftMails').doc('otherGift').get()).exists,
        isTrue,
      );
    });

    test('count falls after markMailRead', () async {
      final me = await repository('me');
      await seedMail(id: 'm1', toUid: 'me', read: false);
      expect(await me.countUnreadNotifications(), 1);
      await me.markMailRead('m1');
      expect(await me.countUnreadNotifications(), 0);
    });
  });
}
