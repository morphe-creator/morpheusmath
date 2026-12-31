import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_parental_consent_dialog.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DelayedLinker
    implements ParentalConsentVerifier, ParentalConsentAccountLinker {
  _DelayedLinker(this.gate, this.result);
  final Completer<void> gate;
  final ParentalConsentLinkResult result;

  @override
  String get methodId => kGmailAppsScriptReplyMethod;

  @override
  Future<ParentalConsentRequestResult> requestConsent({
    required String parentContact,
    required String targetInviteCode,
    required String consentVersion,
    String? studentOwnEmail,
    String purpose = 'online_consent',
  }) async => const ParentalConsentRequestResult(accepted: false);

  @override
  Future<ParentalConsentStatusResult> fetchStatus({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async => const ParentalConsentStatusResult(record: null);

  @override
  Future<void> revokeConsent({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async {}

  @override
  Future<ParentalConsentLinkResult> linkToAccount({
    required String requestId,
    required String statusPollSecret,
  }) async {
    await gate.future;
    return result;
  }

  @override
  Future<ParentalConsentRecord?> fetchAccountConsent({
    required String targetInviteCode,
  }) async => null;

  @override
  Future<void> deleteAccountRecords({String? expectedUid}) async {}
}

class _DelayedStatus implements ParentalConsentVerifier {
  _DelayedStatus(this.gate);
  final Completer<void> gate;
  int fetchCalls = 0;

  @override
  String get methodId => kGmailAppsScriptReplyMethod;

  @override
  Future<ParentalConsentRequestResult> requestConsent({
    required String parentContact,
    required String targetInviteCode,
    required String consentVersion,
    String? studentOwnEmail,
    String purpose = 'online_consent',
  }) async => const ParentalConsentRequestResult(accepted: false);

  @override
  Future<ParentalConsentStatusResult> fetchStatus({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async {
    fetchCalls++;
    await gate.future;
    return ParentalConsentStatusResult(
      record: ParentalConsentRecord(
        status: ParentalConsentStatus.consented,
        consentVersion: kCurrentParentalConsentVersion,
        verificationMethod: kGmailAppsScriptReplyMethod,
        targetInviteCode: 'KID01',
        consentedAt: DateTime.utc(2026, 12, 31, 1),
        requestId: 'req_old',
        statusPollSecret: 'secret_old',
      ),
    );
  }

  @override
  Future<void> revokeConsent({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async {}
}

ParentalConsentRecord _consented({String? linkedUid, bool pending = false}) {
  return ParentalConsentRecord(
    status: ParentalConsentStatus.consented,
    consentVersion: kCurrentParentalConsentVersion,
    verificationMethod: kGmailAppsScriptReplyMethod,
    targetInviteCode: 'LOCAL-ABC',
    consentedAt: DateTime.utc(2026, 12, 31, 7),
    requestId: 'pc_1',
    statusPollSecret: 'secret',
    linkedUid: linkedUid,
    linkPending: pending,
  );
}

class _ScriptedLinker
    implements ParentalConsentVerifier, ParentalConsentAccountLinker {
  _ScriptedLinker(this.result);
  ParentalConsentLinkResult result;
  int linkCalls = 0;

  @override
  String get methodId => kGmailAppsScriptReplyMethod;

  @override
  Future<ParentalConsentRequestResult> requestConsent({
    required String parentContact,
    required String targetInviteCode,
    required String consentVersion,
    String? studentOwnEmail,
    String purpose = 'online_consent',
  }) async => const ParentalConsentRequestResult(accepted: false);

  @override
  Future<ParentalConsentStatusResult> fetchStatus({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async => const ParentalConsentStatusResult(record: null);

  @override
  Future<void> revokeConsent({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async {}

  @override
  Future<ParentalConsentLinkResult> linkToAccount({
    required String requestId,
    required String statusPollSecret,
  }) async {
    linkCalls++;
    return result;
  }

  @override
  Future<ParentalConsentRecord?> fetchAccountConsent({
    required String targetInviteCode,
  }) async => null;

  @override
  Future<void> deleteAccountRecords({String? expectedUid}) async {}
}

CloudSyncService _sync(
  SharedPreferences prefs,
  FakeFirebaseFirestore db,
  MockUser user, {
  ParentalConsentVerifier? verifier,
}) => CloudSyncService(
  prefs: prefs,
  gamification: GamificationRepository(prefs),
  scores: TrainingScoreRepository(prefs),
  wordScores: WordScoreRepository(prefs),
  grammarScores: GrammarScoreRepository(prefs),
  firestoreOverride: db,
  userOverride: user,
  consentVerifierOverride: verifier,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    FamilyAccessPolicy.noteCurrentUid(null);
  });

  test(
    'signed-in unbound or pending consent is not treated as consent',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
      FamilyAccessPolicy.noteCurrentUid('uid-a');
      expect(FamilyAccessPolicy.hasParentalConsent, isFalse);
      expect(FamilyAccessPolicy.onlineDataAllowed, isFalse);
      expect(FamilyAccessPolicy.consentLinkedTo('uid-a'), isFalse);

      await FamilyAccessPolicy.applyConsentRecord(
        prefs,
        _consented(linkedUid: 'uid-a', pending: true),
      );
      FamilyAccessPolicy.noteCurrentUid('uid-a');
      expect(FamilyAccessPolicy.hasParentalConsent, isFalse);
      expect(FamilyAccessPolicy.onlineDataAllowedFor('uid-a'), isFalse);

      await FamilyAccessPolicy.applyConsentRecord(
        prefs,
        _consented(linkedUid: 'uid-a'),
      );
      FamilyAccessPolicy.noteCurrentUid('uid-a');
      expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
      expect(FamilyAccessPolicy.onlineDataAllowedFor('uid-a'), isTrue);
      expect(FamilyAccessPolicy.onlineDataAllowedFor('uid-b'), isFalse);
    },
  );

  test('signed-out active consent still allows the login entry', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age13);
    await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
    FamilyAccessPolicy.noteCurrentUid(null);
    expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
    expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);
    expect(FamilyAccessPolicy.onlineDataAllowed, isFalse);
  });

  test('14+ online data stays allowed without parental consent', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age14to17);
    FamilyAccessPolicy.noteCurrentUid('teen');
    expect(FamilyAccessPolicy.onlineDataAllowed, isTrue);
    expect(FamilyAccessPolicy.onlineDataAllowedFor('teen'), isTrue);
    expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);

    final db = FakeFirebaseFirestore();
    final sync = _sync(
      prefs,
      db,
      MockUser(uid: 'teen', email: 'teen@example.com'),
    );
    addTearDown(sync.dispose);
    await sync.onSignedIn();
    final data = (await db.collection('users').doc('teen').get()).data();
    expect(data, isNotNull);
  });

  test('restricted unconsented sign-in does not upload profile', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    FamilyAccessPolicy.noteCurrentUid(null);
    final db = FakeFirebaseFirestore();
    final sync = _sync(
      prefs,
      db,
      MockUser(uid: 'kid', email: 'kid@example.com'),
    );
    addTearDown(sync.dispose);
    await sync.onSignedIn();
    expect((await db.collection('users').doc('kid').get()).exists, isFalse);
  });

  test('link failure keeps restricted account local only', () async {
    SharedPreferences.setMockInitialValues({'redStars': 4});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
    final db = FakeFirebaseFirestore();
    final sync = _sync(
      prefs,
      db,
      MockUser(uid: 'kid', email: 'kid@example.com'),
    );
    addTearDown(sync.dispose);
    await sync.onSignedIn();
    expect((await db.collection('users').doc('kid').get()).exists, isFalse);
    expect(prefs.getInt('redStars'), 4);
    final saved = ParentalConsentRepository(prefs).load();
    expect(saved?.isActive, isTrue);
  });

  test('late link response does not overwrite a newer account state', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
    final gate = Completer<void>();
    final fake = _DelayedLinker(
      gate,
      const ParentalConsentLinkResult(
        linked: true,
        targetUid: 'uid-a',
        targetInviteCode: 'ABC123',
      ),
    );
    final pending = ParentalConsentAccountBinder(
      prefs,
      verifier: fake,
    ).onSignedIn('uid-a');
    await Future<void>.delayed(Duration.zero);
    FamilyAccessPolicy.noteCurrentUid('uid-b');
    gate.complete();
    expect(await pending, isFalse);
    final saved = ParentalConsentRepository(prefs).load()!;
    expect(saved.linkedUid, isNot('uid-a'));
    expect(FamilyAccessPolicy.consentLinkedTo('uid-a'), isFalse);
  });

  test(
    'late consent status does not overwrite a newer pending request',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      await FamilyAccessPolicy.applyConsentRecord(
        prefs,
        const ParentalConsentRecord(
          status: ParentalConsentStatus.pending,
          consentVersion: kCurrentParentalConsentVersion,
          verificationMethod: kGmailAppsScriptReplyMethod,
          targetInviteCode: 'KID01',
          requestId: 'req_old',
          statusPollSecret: 'secret_old',
        ),
      );
      ParentalConsentResumeSync.resetForTest();
      final gate = Completer<void>();
      final fake = _DelayedStatus(gate);
      final running = ParentalConsentResumeSync.syncIfPending(
        prefs,
        verifier: fake,
        force: true,
      );
      await Future<void>.delayed(Duration.zero);
      await FamilyAccessPolicy.applyConsentRecord(
        prefs,
        const ParentalConsentRecord(
          status: ParentalConsentStatus.pending,
          consentVersion: kCurrentParentalConsentVersion,
          verificationMethod: kGmailAppsScriptReplyMethod,
          targetInviteCode: 'KID01',
          requestId: 'req_new',
          statusPollSecret: 'secret_new',
        ),
      );
      gate.complete();
      expect(await running, isFalse);
      final saved = ParentalConsentRepository(prefs).load()!;
      expect(saved.requestId, 'req_new');
      expect(saved.status, ParentalConsentStatus.pending);
    },
  );

  test('manual status match requires request id and target', () {
    const local = ParentalConsentRecord(
      status: ParentalConsentStatus.pending,
      consentVersion: kCurrentParentalConsentVersion,
      verificationMethod: kGmailAppsScriptReplyMethod,
      targetInviteCode: 'KID01',
      requestId: 'req_1',
    );
    const same = ParentalConsentRecord(
      status: ParentalConsentStatus.consented,
      consentVersion: kCurrentParentalConsentVersion,
      verificationMethod: kGmailAppsScriptReplyMethod,
      targetInviteCode: 'KID01',
      requestId: 'req_1',
    );
    const other = ParentalConsentRecord(
      status: ParentalConsentStatus.consented,
      consentVersion: kCurrentParentalConsentVersion,
      verificationMethod: kGmailAppsScriptReplyMethod,
      targetInviteCode: 'KID01',
      requestId: 'req_2',
    );
    expect(
      ParentalConsentResumeSync.responseMatchesLocal(
        local: local,
        remote: same,
        targetInviteCode: 'KID01',
      ),
      isTrue,
    );
    expect(
      ParentalConsentResumeSync.responseMatchesLocal(
        local: local,
        remote: other,
        targetInviteCode: 'KID01',
      ),
      isFalse,
    );
  });

  test('lobby consent copy does not promise friends or duel', () {
    final wide = LobbyParentalConsentDialog.displayBody(900);
    final narrow = LobbyParentalConsentDialog.displayBody(400);
    expect(wide.contains('친구'), isFalse);
    expect(wide.contains('대결'), isFalse);
    expect(wide.contains('진도 저장'), isTrue);
    expect(narrow.contains('친구'), isFalse);
    expect(narrow.contains('진도 저장'), isTrue);
  });

  test('consented first login links once and then uploads', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
    FamilyAccessPolicy.noteCurrentUid(null);
    final fake = _ScriptedLinker(
      const ParentalConsentLinkResult(
        linked: true,
        targetUid: 'kid',
        targetInviteCode: 'ABC123',
      ),
    );
    final db = FakeFirebaseFirestore();
    final sync = _sync(
      prefs,
      db,
      MockUser(uid: 'kid', email: 'kid@example.com'),
      verifier: fake,
    );
    addTearDown(sync.dispose);
    await sync.onSignedIn();
    expect(fake.linkCalls, 1);
    final saved = ParentalConsentRepository(prefs).load()!;
    expect(saved.linkedUid, 'kid');
    expect(saved.linkPending, isFalse);
    expect(FamilyAccessPolicy.onlineDataAllowedFor('kid'), isTrue);
    expect((await db.collection('users').doc('kid').get()).exists, isTrue);
  });

  test(
    'failed link is retried and upload opens after retry succeeds',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
      final fake = _ScriptedLinker(
        const ParentalConsentLinkResult(linked: false, networkFailed: true),
      );
      final db = FakeFirebaseFirestore();
      final sync = _sync(
        prefs,
        db,
        MockUser(uid: 'kid', email: 'kid@example.com'),
        verifier: fake,
      );
      addTearDown(sync.dispose);
      await sync.onSignedIn();
      expect(fake.linkCalls, 1);
      expect((await db.collection('users').doc('kid').get()).exists, isFalse);
      expect(ParentalConsentRepository(prefs).load()!.linkPending, isTrue);

      fake.result = const ParentalConsentLinkResult(
        linked: true,
        targetUid: 'kid',
        targetInviteCode: 'ABC123',
      );
      await sync.onSignedIn();
      expect(fake.linkCalls, 2);
      expect(ParentalConsentRepository(prefs).load()!.linkedUid, 'kid');
      expect((await db.collection('users').doc('kid').get()).exists, isTrue);
    },
  );

  test('switching to another uid does not upload restricted data', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    await FamilyAccessPolicy.applyConsentRecord(
      prefs,
      _consented(linkedUid: 'kid'),
    );
    final fake = _ScriptedLinker(
      const ParentalConsentLinkResult(
        linked: true,
        targetUid: 'other',
        targetInviteCode: 'ABC123',
      ),
    );
    final db = FakeFirebaseFirestore();
    final sync = _sync(
      prefs,
      db,
      MockUser(uid: 'other', email: 'other@example.com'),
      verifier: fake,
    );
    addTearDown(sync.dispose);
    await sync.onSignedIn();
    expect((await db.collection('users').doc('other').get()).exists, isFalse);
    expect(FamilyAccessPolicy.onlineDataAllowedFor('other'), isFalse);
  });

  test('restricted local sign-out does not throw and keeps progress', () async {
    SharedPreferences.setMockInitialValues({'existing_progress': 'keep'});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    FamilyAccessPolicy.load(prefs);
    final auth = GoogleAuthService(prefs);
    await auth.signOut();
    expect(prefs.getString('existing_progress'), 'keep');
  });
}
