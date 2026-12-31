import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

CloudSyncService _sync(
  SharedPreferences prefs,
  FakeFirebaseFirestore db,
  MockUser user,
) =>
    CloudSyncService(
      prefs: prefs,
      gamification: GamificationRepository(prefs),
      scores: TrainingScoreRepository(prefs),
      wordScores: WordScoreRepository(prefs),
      grammarScores: GrammarScoreRepository(prefs),
      firestoreOverride: db,
      userOverride: user,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('표시 이름', () {
    test('닉네임이 없으면 구글 이름·이메일이 있어도 학습자', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.googleUserDisplayName: '홍길동',
        StorageKeys.googleUserEmail: 'hong@example.com',
      });
      final prefs = await SharedPreferences.getInstance();
      final user = MockUser(
        uid: 'me',
        email: 'hong@example.com',
        displayName: '홍길동',
      );
      expect(resolveDisplayName(prefs, user: user), '학습자');
    });

    test('직접 정한 닉네임은 그대로 쓴다', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.customDisplayName: '별빛',
        StorageKeys.googleUserDisplayName: '홍길동',
      });
      final prefs = await SharedPreferences.getInstance();
      expect(resolveDisplayName(prefs), '별빛');
    });

    test('다른 사람 문서는 닉네임만, 없으면 학습자', () {
      expect(
        publicNameFromProfile({
          'nickname': '별빛',
          'displayName': '홍길동',
          'email': 'hong@example.com',
        }),
        '별빛',
      );
      expect(
        publicNameFromProfile({
          'displayName': '홍길동',
          'email': 'hong@example.com',
        }),
        '학습자',
      );
      final profile = CloudUserProfile.fromMap('other', {
        'displayName': 'hong@example.com',
        'email': 'hong@example.com',
        'photoUrl': 'https://example.com/p.png',
      });
      expect(profile.displayName, '학습자');
      expect(profile.email, isEmpty);
      expect(profile.photoUrl, isNull);
    });
  });

  group('공유 문서와 본인 전용 문서', () {
    test('새 프로필은 users 문서에 이메일·구글 이름·사진 주소를 쓰지 않는다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = FakeFirebaseFirestore();
      final user = MockUser(
        uid: 'me',
        email: 'hong@example.com',
        displayName: '홍길동',
        photoURL: 'https://example.com/p.png',
      );
      final sync = _sync(prefs, db, user);
      addTearDown(sync.dispose);

      await sync.ensureUserProfile();
      await sync.onSignedIn();

      final data = (await db.collection('users').doc('me').get()).data()!;
      expect(data.containsKey('email'), isFalse);
      expect(data.containsKey('googleDisplayName'), isFalse);
      expect(data.containsKey('photoUrl'), isFalse);
      expect(data['displayName'], '학습자');

      final private = await db
          .collection('users')
          .doc('me')
          .collection('private')
          .doc('account')
          .get();
      expect(private.exists, isTrue);
      expect(private.data()!['email'], 'hong@example.com');
    });

    test('예전 문서의 이메일·구글 이름·사진 주소는 로그인 뒤 지워진다', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.customDisplayName: '별빛',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = FakeFirebaseFirestore();
      await db.collection('users').doc('me').set({
        'email': 'hong@example.com',
        'displayName': '홍길동',
        'googleDisplayName': '홍길동',
        'photoUrl': 'https://example.com/p.png',
        'inviteCode': 'ABC234',
        'nickname': '별빛',
      });
      await db.collection('emailIndex').doc('hong@example.com').set({
        'uid': 'me',
        'email': 'hong@example.com',
      });
      final user = MockUser(
        uid: 'me',
        email: 'Hong@example.com',
        displayName: '홍길동',
        photoURL: 'https://example.com/p.png',
      );
      final sync = _sync(prefs, db, user);
      addTearDown(sync.dispose);

      await sync.ensureUserProfile();

      final data = (await db.collection('users').doc('me').get()).data()!;
      expect(data.containsKey('email'), isFalse);
      expect(data.containsKey('googleDisplayName'), isFalse);
      expect(data.containsKey('photoUrl'), isFalse);
      expect(data['displayName'], '별빛');
      expect(data['nickname'], '별빛');
      expect(
        (await db.collection('emailIndex').doc('hong@example.com').get())
            .exists,
        isFalse,
      );
    });

    test('이메일로는 다른 사용자를 찾지 않는다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = FakeFirebaseFirestore();
      await db.collection('emailIndex').doc('other@example.com').set({
        'uid': 'other',
        'email': 'other@example.com',
      });
      final sync = _sync(prefs, db, MockUser(uid: 'me'));
      addTearDown(sync.dispose);
      expect(await sync.fetchByEmail('other@example.com'), isNull);
      expect(await sync.fetchByInviteCodeOrEmail('other@example.com'), isNull);
    });

    test('계정 삭제는 본인 전용 계정 정보도 지운다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = FakeFirebaseFirestore();
      final user = MockUser(uid: 'me', email: 'hong@example.com');
      final sync = _sync(prefs, db, user);
      addTearDown(sync.dispose);
      await sync.ensureUserProfile();
      await sync.onSignedIn();
      await sync.deleteMyCloudData();
      expect((await db.collection('users').doc('me').get()).exists, isFalse);
      expect(
        (await db
                .collection('users')
                .doc('me')
                .collection('private')
                .doc('account')
                .get())
            .exists,
        isFalse,
      );
    });
  });

  group('친구·선생님·보호자 읽기', () {
    test('친구 목록은 닉네임만 보이고 이메일·사진 주소는 비어 있다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = FakeFirebaseFirestore();
      await db.collection('friendships').doc('friend_me').set({
        'uids': ['friend', 'me'],
        'status': 'accepted',
        'relation': 'friend',
      });
      await db.collection('friendships').doc('me_teacher').set({
        'uids': ['me', 'teacher'],
        'status': 'accepted',
        'relation': 'teacher_student',
        'teacherUid': 'teacher',
        'studentUid': 'me',
      });
      // 예전 버전 문서: 닉네임 없이 구글 이름·이메일·사진이 들어 있다.
      await db.collection('users').doc('friend').set({
        'displayName': '김철수',
        'email': 'chulsoo@example.com',
        'googleDisplayName': '김철수',
        'photoUrl': 'https://example.com/c.png',
        'progress': {'level': 3},
      });
      await db.collection('users').doc('teacher').set({
        'nickname': '수학쌤',
        'email': 'teacher@example.com',
        'photoUrl': 'https://example.com/t.png',
      });
      final sync = _sync(prefs, db, MockUser(uid: 'me'));
      addTearDown(sync.dispose);
      final repo = FriendRepository(
        sync,
        prefs,
        firestore: db,
        auth: MockFirebaseAuth(mockUser: MockUser(uid: 'me'), signedIn: true),
      );
      final links = await repo.listFriends();
      final byUid = {for (final l in links) l.uid: l};
      expect(byUid['friend']!.displayName, '학습자');
      expect(byUid['teacher']!.displayName, '수학쌤');
      for (final l in links) {
        expect(l.email, isEmpty);
        expect(l.photoUrl, isNull);
      }
    });
  });

  group('로컬 규칙 파일', () {
    test('본인 전용 문서와 emailIndex는 본인만 읽는다', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(
        rules.contains('match /private/{docId} {\n        allow read, write: if isMe(uid);'),
        isTrue,
      );
      expect(
        rules.contains(
          'allow read: if signedIn() && resource.data.uid == request.auth.uid;',
        ),
        isTrue,
      );
      expect(rules.contains('allow read: if signedIn();\n      allow create, update: if signedIn()\n        && request.resource.data.uid == request.auth.uid\n        && request.resource.data.email is string'), isFalse);
    });
  });
}
