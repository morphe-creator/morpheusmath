import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLinker
    implements ParentalConsentVerifier, ParentalConsentAccountLinker {
  _FakeLinker(this.result);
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

void main() {
  test('new local target is random and not time based', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = ParentalConsentRepository(prefs);
    final a = await repo.resolveTargetCode();
    expect(a.startsWith('LOCAL-'), isTrue);
    expect(a.length, 'LOCAL-'.length + 32);
    expect(RegExp(r'^LOCAL-[0-9A-F]{32}$').hasMatch(a), isTrue);
  });

  test('new student consent links once to signed-in uid', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
    final fake = _FakeLinker(
      const ParentalConsentLinkResult(
        linked: true,
        targetUid: 'uid-new',
        targetInviteCode: 'ABC123',
      ),
    );
    await ParentalConsentAccountBinder(
      prefs,
      verifier: fake,
    ).onSignedIn('uid-new');
    final saved = ParentalConsentRepository(prefs).load()!;
    expect(fake.linkCalls, 1);
    expect(saved.linkedUid, 'uid-new');
    expect(saved.targetInviteCode, 'ABC123');
    expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
  });

  test('network failure keeps consent and marks retry', () async {
    SharedPreferences.setMockInitialValues({'redStars': 9});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age13);
    await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
    final fake = _FakeLinker(
      const ParentalConsentLinkResult(linked: false, networkFailed: true),
    );
    await ParentalConsentAccountBinder(
      prefs,
      verifier: fake,
    ).onSignedIn('uid-a');
    final saved = ParentalConsentRepository(prefs).load()!;
    expect(saved.isActive, isTrue);
    expect(saved.linkPending, isTrue);
    expect(prefs.getInt('redStars'), 9);
  });

  test(
    'reuse by another account is rejected and does not apply consent',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      await FamilyAccessPolicy.applyConsentRecord(
        prefs,
        _consented(linkedUid: 'uid-a'),
      );
      FamilyAccessPolicy.noteCurrentUid('uid-b');
      FamilyAccessPolicy.load(prefs);
      expect(FamilyAccessPolicy.hasParentalConsent, isFalse);

      final fake = _FakeLinker(
        const ParentalConsentLinkResult(
          linked: false,
          reason: 'already_linked',
        ),
      );
      await ParentalConsentAccountBinder(
        prefs,
        verifier: fake,
      ).onSignedIn('uid-b');
      expect(FamilyAccessPolicy.hasParentalConsent, isFalse);
      expect(ParentalConsentRepository(prefs).load()!.linkedUid, 'uid-a');
    },
  );

  test('logout keeps consent for the same student to sign in again', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    await FamilyAccessPolicy.applyConsentRecord(
      prefs,
      _consented(linkedUid: 'uid-a'),
    );
    FamilyAccessPolicy.noteCurrentUid('uid-a');
    FamilyAccessPolicy.load(prefs);
    expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
    await ParentalConsentAccountBinder(prefs).onSignedOut();
    expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
    FamilyAccessPolicy.noteCurrentUid('uid-a');
    expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
  });

  test('account deletion clears local consent record', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
    await FamilyAccessPolicy.applyConsentRecord(
      prefs,
      _consented(linkedUid: 'uid-a'),
    );
    await ParentalConsentAccountBinder(
      prefs,
      verifier: _FakeLinker(const ParentalConsentLinkResult(linked: false)),
    ).onAccountDeleted('uid-a');
    expect(ParentalConsentRepository(prefs).load(), isNull);
    expect(FamilyAccessPolicy.hasParentalConsent, isFalse);
  });

  test('existing student links when invite code matches', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age13);
    await FamilyAccessPolicy.applyConsentRecord(
      prefs,
      ParentalConsentRecord(
        status: ParentalConsentStatus.consented,
        consentVersion: kCurrentParentalConsentVersion,
        verificationMethod: kGmailAppsScriptReplyMethod,
        targetInviteCode: 'OLD999',
        consentedAt: DateTime.utc(2026, 12, 31, 7),
        requestId: 'pc_old',
        statusPollSecret: 'secret',
      ),
    );
    final fake = _FakeLinker(
      const ParentalConsentLinkResult(
        linked: true,
        targetUid: 'uid-old',
        targetInviteCode: 'OLD999',
      ),
    );
    await ParentalConsentAccountBinder(
      prefs,
      verifier: fake,
    ).onSignedIn('uid-old', inviteCode: 'OLD999');
    final saved = ParentalConsentRepository(prefs).load()!;
    expect(fake.linkCalls, 1);
    expect(saved.linkedUid, 'uid-old');
    expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
  });

  test(
    'other account cannot claim consent before the first link finishes',
    () async {
      SharedPreferences.setMockInitialValues({'redStars': 4});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      await FamilyAccessPolicy.applyConsentRecord(prefs, _consented());
      final fake = _FakeLinker(
        const ParentalConsentLinkResult(linked: false, networkFailed: true),
      );
      final binder = ParentalConsentAccountBinder(prefs, verifier: fake);
      await binder.onSignedIn('uid-a');
      expect(ParentalConsentRepository(prefs).load()!.linkPending, isTrue);

      fake.result = const ParentalConsentLinkResult(
        linked: true,
        targetUid: 'uid-b',
        targetInviteCode: 'BBB',
      );
      await binder.onSignedIn('uid-b');
      expect(fake.linkCalls, 1);
      expect(FamilyAccessPolicy.hasParentalConsent, isFalse);
      expect(ParentalConsentRepository(prefs).load()!.linkedUid, isNull);
      expect(prefs.getInt('redStars'), 4);

      fake.result = const ParentalConsentLinkResult(
        linked: true,
        targetUid: 'uid-a',
        targetInviteCode: 'AAA',
      );
      await binder.onSignedIn('uid-a');
      expect(fake.linkCalls, 2);
      expect(ParentalConsentRepository(prefs).load()!.linkedUid, 'uid-a');
      expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
    },
  );

  test('switching to another linked account does not reuse consent', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.unknown);
    await FamilyAccessPolicy.applyConsentRecord(
      prefs,
      _consented(linkedUid: 'uid-a'),
    );
    final fake = _FakeLinker(const ParentalConsentLinkResult(linked: true));
    final binder = ParentalConsentAccountBinder(prefs, verifier: fake);
    await binder.onSignedIn('uid-a');
    expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
    await binder.onSignedOut();
    await binder.onSignedIn('uid-b');
    expect(fake.linkCalls, 0);
    expect(FamilyAccessPolicy.hasParentalConsent, isFalse);
    await binder.onSignedIn('uid-a');
    expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
  });
}
