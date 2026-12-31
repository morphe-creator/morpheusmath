import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

CloudSyncService _sync(
  SharedPreferences prefs,
  FakeFirebaseFirestore db,
  MockUser user,
) => CloudSyncService(
  prefs: prefs,
  gamification: GamificationRepository(prefs),
  scores: TrainingScoreRepository(prefs),
  wordScores: WordScoreRepository(prefs),
  grammarScores: GrammarScoreRepository(prefs),
  firestoreOverride: db,
  userOverride: user,
);

ParentalConsentRecord _consented() => ParentalConsentRecord(
  status: ParentalConsentStatus.consented,
  consentVersion: kCurrentParentalConsentVersion,
  verificationMethod: kGmailAppsScriptReplyMethod,
  targetInviteCode: 'LOCAL-ABC',
  consentedAt: DateTime.utc(2026, 12, 31, 7),
  requestId: 'pc_1',
  statusPollSecret: 'secret',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    FamilyAccessPolicy.noteCurrentUid(null);
  });

  test(
    'restricted unlinked deletion wipes own data then deletes auth',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
      FamilyAccessPolicy.noteCurrentUid('kid');
      expect(FamilyAccessPolicy.onlineDataAllowed, isFalse);

      final db = FakeFirebaseFirestore();
      await db.collection('users').doc('kid').set({'inviteCode': 'KID001'});
      await db.collection('users').doc('other').set({'inviteCode': 'OTH001'});
      await db.collection('friendRequests').doc('mine').set({'fromUid': 'kid'});
      await db.collection('friendRequests').doc('theirs').set({
        'fromUid': 'other',
      });

      final user = MockUser(uid: 'kid', email: 'kid@example.com');
      final sync = _sync(prefs, db, user);
      addTearDown(sync.dispose);
      final friends = FriendRepository(
        sync,
        prefs,
        firestore: db,
        auth: MockFirebaseAuth(mockUser: user, signedIn: true),
      );

      final order = <String>[];
      final auth = GoogleAuthService(prefs);
      final result = await auth.deleteMyAccount(
        userOverride: user,
        deleteUserOverride: (deleted) async {
          order.add('auth:${deleted.uid}');
        },
        wipeCloud: (uid) async {
          await friends.deleteMySocialData(expectedUid: uid);
          await sync.deleteMyCloudData(expectedUid: uid);
          order.add('wipe');
        },
      );

      expect(result.isSuccess, isTrue);
      expect(order, ['wipe', 'auth:kid']);
      expect((await db.collection('users').doc('kid').get()).exists, isFalse);
      expect((await db.collection('users').doc('other').get()).exists, isTrue);
      expect(
        (await db.collection('friendRequests').doc('mine').get()).exists,
        isFalse,
      );
      expect(
        (await db.collection('friendRequests').doc('theirs').get()).exists,
        isTrue,
      );
    },
  );

  test('wipe failure does not delete auth and reports failure', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    FamilyAccessPolicy.noteCurrentUid('kid');
    final user = MockUser(uid: 'kid');
    var authDeletes = 0;
    final auth = GoogleAuthService(prefs);
    final result = await auth.deleteMyAccount(
      userOverride: user,
      deleteUserOverride: (_) async {
        authDeletes++;
      },
      wipeCloud: (uid) async {
        throw StateError('wipe unavailable');
      },
    );
    expect(result.isSuccess, isFalse);
    expect(result.isFailed, isTrue);
    expect(result.message, contains('보류'));
    expect(authDeletes, 0);
  });

  test('restricted deletion does not touch another uid document', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age13);
    FamilyAccessPolicy.noteCurrentUid('kid');
    final db = FakeFirebaseFirestore();
    await db.collection('users').doc('kid').set({'n': 1});
    await db.collection('users').doc('other').set({'n': 2});
    final sync = _sync(prefs, db, MockUser(uid: 'kid'));
    addTearDown(sync.dispose);
    await sync.deleteMyCloudData();
    expect((await db.collection('users').doc('kid').get()).exists, isFalse);
    expect((await db.collection('users').doc('other').get()).data()?['n'], 2);
  });

  test('account switch during wipe keeps auth and reports failure', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    final user = MockUser(uid: 'kid');
    var authDeletes = 0;
    final auth = GoogleAuthService(prefs);
    final result = await auth.deleteMyAccount(
      userOverride: user,
      currentUserOverride: () => MockUser(uid: 'other'),
      deleteUserOverride: (_) async {
        authDeletes++;
      },
      wipeCloud: (uid) async {},
    );
    expect(result.isFailed, isTrue);
    expect(authDeletes, 0);
  });

  test('14+ deletion still wipes own profile and deletes auth', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age14to17);
    FamilyAccessPolicy.noteCurrentUid('teen');
    expect(FamilyAccessPolicy.onlineDataAllowed, isTrue);

    final db = FakeFirebaseFirestore();
    await db.collection('users').doc('teen').set({'inviteCode': 'TEEN01'});
    await db.collection('users').doc('other').set({'inviteCode': 'OTH001'});
    final user = MockUser(uid: 'teen', email: 'teen@example.com');
    final sync = _sync(prefs, db, user);
    addTearDown(sync.dispose);

    var authDeletes = 0;
    final auth = GoogleAuthService(prefs);
    final result = await auth.deleteMyAccount(
      userOverride: user,
      deleteUserOverride: (_) async {
        authDeletes++;
      },
      wipeCloud: (uid) async {
        await sync.deleteMyCloudData(expectedUid: uid);
      },
    );
    expect(result.isSuccess, isTrue);
    expect(authDeletes, 1);
    expect((await db.collection('users').doc('teen').get()).exists, isFalse);
    expect((await db.collection('users').doc('other').get()).exists, isTrue);
  });
  test('cloud deletion rejects mismatched expected UID', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = FakeFirebaseFirestore();
    await db.collection('users').doc('other').set({'n': 1});
    final sync = _sync(prefs, db, MockUser(uid: 'other'));
    addTearDown(sync.dispose);
    await expectLater(
      sync.deleteMyCloudData(expectedUid: 'kid'),
      throwsStateError,
    );
    expect((await db.collection('users').doc('other').get()).exists, isTrue);
  });

  test('owned deletion failure prevents auth deletion', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = FakeFirebaseFirestore();
    final user = MockUser(uid: 'kid');
    final doc = db
        .collection('users')
        .doc('kid')
        .collection('private')
        .doc('account');
    await doc.set({'data': 1});
    whenCalling(Invocation.method(#delete, null))
        .on(doc)
        .thenThrow(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        );
    final sync = _sync(prefs, db, user);
    addTearDown(sync.dispose);
    int authDeletes = 0;
    final result = await GoogleAuthService(prefs).deleteMyAccount(
      userOverride: user,
      deleteUserOverride: (_) async {
        authDeletes++;
      },
      wipeCloud: (uid) => sync.deleteMyCloudData(expectedUid: uid),
    );
    expect(result.isFailed, isTrue);
    expect(authDeletes, 0);
    expect((await doc.get()).exists, isTrue);
  });

  test(
    'owned index and nested documents are wiped without touching others',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = FakeFirebaseFirestore();
      final sync = _sync(prefs, db, MockUser(uid: 'kid'));
      addTearDown(sync.dispose);
      for (final c in ['inviteIndex', 'emailIndex']) {
        await db.collection(c).doc('mine').set({'uid': 'kid'});
        await db.collection(c).doc('other').set({'uid': 'other'});
      }
      final private = db
          .collection('users')
          .doc('kid')
          .collection('privateProgress')
          .doc('math');
      await private.set({'records': {}});
      await sync.deleteMyCloudData(expectedUid: 'kid');
      for (final c in ['inviteIndex', 'emailIndex']) {
        expect((await db.collection(c).doc('mine').get()).exists, isFalse);
        expect((await db.collection(c).doc('other').get()).exists, isTrue);
      }
      expect((await private.get()).exists, isFalse);
    },
  );
}
