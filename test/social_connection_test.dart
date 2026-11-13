import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends Fake implements CloudSyncService {
  @override
  Future<CloudUserProfile?> fetchByInviteCodeOrEmail(String raw) async =>
      CloudUserProfile.fromMap('recipient', {'displayName': '받는 사람'});

  @override
  Future<CloudUserProfile?> fetchUser(String uid) async =>
      CloudUserProfile.fromMap(uid, {'displayName': uid});
}

void main() {
  late FakeFirebaseFirestore db;
  late SharedPreferences prefs;

  Future<FriendRepository> repository(String uid) async => FriendRepository(
    _Sync(),
    prefs,
    firestore: db,
    auth: MockFirebaseAuth(mockUser: MockUser(uid: uid), signedIn: true),
  );

  Future<void> seed(RelationOffer offer) async {
    await db.collection('friendRequests').doc('request').set({
      'fromUid': 'sender',
      'toUid': 'recipient',
      'fromName': '보낸 사람',
      'status': 'pending',
      'relationOffer': offer.wire,
      'createdAt': '2026-09-17T10:00:00',
    });
  }

  setUp(() async {
    db = FakeFirebaseFirestore();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  for (final offer in RelationOffer.values) {
    test('send, inbox, accept, both lists: ${offer.name}', () async {
      final sender = await repository('sender');
      final recipient = await repository('recipient');
      expect(
        await sender.sendRequestByInviteCode('CODE', relation: offer),
        isNull,
      );
      final incoming = await recipient.incomingRequests();
      expect(incoming, hasLength(1));
      expect(incoming.single.relationOffer, offer);
      await recipient.acceptRequest(incoming.single.id);
      expect(await recipient.incomingRequests(), isEmpty);
      final senderLinks = await sender.listFriends();
      final recipientLinks = await recipient.listFriends();
      expect(senderLinks.single.uid, 'recipient');
      expect(recipientLinks.single.uid, 'sender');
      if (offer == RelationOffer.friend) {
        expect(senderLinks.single.relation, FriendshipRelation.friend);
        expect(await sender.listMyStudents(), isEmpty);
        expect(await recipient.listMyStudents(), isEmpty);
      } else {
        final teacher = offer == RelationOffer.iAmTeacher ? sender : recipient;
        final student = offer == RelationOffer.iAmTeacher ? recipient : sender;
        expect(await teacher.listMyStudents(), hasLength(1));
        expect(await student.listMyStudents(), isEmpty);
      }
      // Retrying an acknowledged acceptance does not create another relationship.
      await recipient.acceptRequest(incoming.single.id);
      expect((await db.collection('friendships').get()).docs, hasLength(1));
    });
  }

  test(
    'reject removes pending request without creating a relationship',
    () async {
      await seed(RelationOffer.friend);
      final recipient = await repository('recipient');
      await recipient.rejectRequest('request');
      expect(await recipient.incomingRequests(), isEmpty);
      expect((await db.collection('friendships').get()).docs, isEmpty);
      await expectLater(recipient.acceptRequest('request'), throwsStateError);
    },
  );

  test('sender cannot accept or reject their own outgoing request', () async {
    await seed(RelationOffer.friend);
    final sender = await repository('sender');
    await expectLater(sender.acceptRequest('request'), throwsStateError);
    await expectLater(sender.rejectRequest('request'), throwsStateError);
    expect(
      (await db.collection('friendRequests').doc('request').get())
          .data()?['status'],
      'pending',
    );
  });

  test('missing request is an error', () async {
    final recipient = await repository('recipient');
    await expectLater(recipient.acceptRequest('missing'), throwsStateError);
  });

  test('repeat outgoing request is detected', () async {
    await seed(RelationOffer.friend);
    final sender = await repository('sender');
    expect(await sender.sendRequestByInviteCode('CODE'), '이미 요청을 보냈습니다');
    expect((await db.collection('friendRequests').get()).docs, hasLength(1));
  });

  test('reverse request points to existing inbox request', () async {
    await db.collection('friendRequests').doc('reverse').set({
      'fromUid': 'recipient',
      'toUid': 'sender',
      'status': 'pending',
    });
    final sender = await repository('sender');
    expect(await sender.sendRequestByInviteCode('CODE'), contains('우편함'));
    expect((await db.collection('friendRequests').get()).docs, hasLength(1));
  });

  test('incoming stream updates after acceptance', () async {
    await seed(RelationOffer.friend);
    final recipient = await repository('recipient');
    final events = <List<FriendRequest>>[];
    final subscription = recipient.watchIncomingRequests().listen(events.add);
    await Future<void>.delayed(Duration.zero);
    await recipient.acceptRequest('request');
    await Future<void>.delayed(Duration.zero);
    expect(events.first, hasLength(1));
    expect(events.last, isEmpty);
    await subscription.cancel();
  });

  test('self connection data is rejected', () {
    const request = FriendRequest(
      id: 'bad',
      fromUid: 'same',
      toUid: 'same',
      fromName: '',
      status: FriendRequestStatus.pending,
    );
    expect(() => request.acceptedFriendship('same'), throwsStateError);
  });
}
