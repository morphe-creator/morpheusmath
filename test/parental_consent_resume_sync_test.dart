import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/features/settings/presentation/parental_consent_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 호출 횟수를 세고, [consented]가 true가 되면 동의 완료 기록을 돌려주는 가짜 확인기.
class _ScriptedVerifier implements ParentalConsentVerifier {
  bool consented = false;
  int fetchCalls = 0;

  ParentalConsentRecord _record(ParentalConsentStatus status) => ParentalConsentRecord(
        status: status,
        consentVersion: kCurrentParentalConsentVersion,
        verificationMethod: kGmailAppsScriptReplyMethod,
        targetInviteCode: 'KID01',
        consentedAt: status == ParentalConsentStatus.consented
            ? DateTime.utc(2026, 12, 31, 1, 13)
            : null,
        parentIdentifierMasked: 'mo***@gmail.com',
        requestId: 'req_resume_1',
        statusPollSecret: 'poll_secret_resume',
      );

  @override
  String get methodId => kGmailAppsScriptReplyMethod;

  @override
  Future<ParentalConsentRequestResult> requestConsent({
    required String parentContact,
    required String targetInviteCode,
    required String consentVersion,
    String? studentOwnEmail,
    String purpose = 'online_consent',
  }) async {
    return ParentalConsentRequestResult(
      accepted: true,
      record: _record(ParentalConsentStatus.pending),
    );
  }

  @override
  Future<ParentalConsentStatusResult> fetchStatus({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async {
    fetchCalls++;
    return ParentalConsentStatusResult(
      record: _record(
        consented ? ParentalConsentStatus.consented : ParentalConsentStatus.pending,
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

Future<SharedPreferences> _pendingPrefs() async {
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
      parentIdentifierMasked: 'mo***@gmail.com',
      requestId: 'req_resume_1',
      statusPollSecret: 'poll_secret_resume',
    ),
  );
  FamilyAccessPolicy.load(prefs);
  return prefs;
}

void main() {
  setUp(() {
    ParentalConsentResumeSync.resetForTest();
  });

  test('resume sync does nothing and calls no server when not awaiting a reply', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age14to17);
    FamilyAccessPolicy.load(prefs);
    final fake = _ScriptedVerifier()..consented = true;
    expect(await ParentalConsentResumeSync.checkOnResume(prefs, verifier: fake), isFalse);
    expect(fake.fetchCalls, 0);
  });

  test('resume sync unlocks a restricted session once the parent reply is confirmed', () async {
    final prefs = await _pendingPrefs();
    expect(FamilyAccessPolicy.coreOnlineAllowed, isFalse);
    final fake = _ScriptedVerifier();

    expect(await ParentalConsentResumeSync.checkOnResume(prefs, verifier: fake), isFalse);
    expect(fake.fetchCalls, 1);
    expect(FamilyAccessPolicy.coreOnlineAllowed, isFalse);

    // 30초 안의 다시 확인은 서버를 부르지 않는다.
    fake.consented = true;
    expect(await ParentalConsentResumeSync.checkOnResume(prefs, verifier: fake), isFalse);
    expect(fake.fetchCalls, 1);

    var now = DateTime.now().add(const Duration(seconds: 31));
    ParentalConsentResumeSync.clock = () => now;
    expect(await ParentalConsentResumeSync.checkOnResume(prefs, verifier: fake), isTrue);
    expect(fake.fetchCalls, 2);
    expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);

    final saved = ParentalConsentRepository(prefs).load();
    expect(saved?.status, ParentalConsentStatus.consented);
    expect(saved?.statusPollSecret, 'poll_secret_resume');
    expect(saved?.requestId, 'req_resume_1');

    // 이미 풀렸으면 다시 서버를 부르지 않는다.
    now = now.add(const Duration(minutes: 5));
    await ParentalConsentResumeSync.checkOnResume(prefs, verifier: fake);
    expect(fake.fetchCalls, 2);
  });

  testWidgets('pending consent screen shows the 5 minute notice and polls while visible', (tester) async {
    final prefs = await _pendingPrefs();
    // 테스트에서는 가짜 시간만 흐르고 실제 시계는 거의 흐르지 않으므로,
    // 확인할 때마다 시계를 1분씩 앞으로 돌려 30초 최소 간격에 걸리지 않게 한다.
    var fakeNow = DateTime(2026, 12, 31, 10);
    ParentalConsentResumeSync.clock = () {
      fakeNow = fakeNow.add(const Duration(minutes: 1));
      return fakeNow;
    };
    final fake = _ScriptedVerifier();
    await tester.pumpWidget(MaterialApp(
      home: ParentalConsentScreen(
        prefs: prefs,
        verifier: fake,
        existingInviteCode: 'KID01',
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.textContaining('부모님이 답장하신 뒤 앱에 반영되기까지 최대 5분 정도 걸려요'),
      findsOneWidget,
    );
    expect(fake.fetchCalls, 0);

    // 아직 답장 전: 주기 확인은 하지만 제한은 유지.
    await tester.pump(ParentalConsentResumeSync.waitingScreenInterval);
    await tester.pump();
    expect(fake.fetchCalls, 1);
    expect(FamilyAccessPolicy.coreOnlineAllowed, isFalse);

    // 부모님이 답장함: 다음 주기 확인에서 앱을 다시 켜지 않아도 풀린다.
    fake.consented = true;
    await tester.pump(ParentalConsentResumeSync.waitingScreenInterval);
    await tester.pump();
    await tester.pump();
    expect(fake.fetchCalls, 2);
    expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);
    expect(find.textContaining('보호자 동의가 확인되었어요'), findsOneWidget);

    // 풀린 뒤에는 주기 확인을 멈춘다.
    await tester.pump(ParentalConsentResumeSync.waitingScreenInterval * 2);
    await tester.pump();
    expect(fake.fetchCalls, 2);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('returning to foreground rechecks consent on the waiting screen', (tester) async {
    final prefs = await _pendingPrefs();
    final fake = _ScriptedVerifier()..consented = true;
    await tester.pumpWidget(MaterialApp(
      home: ParentalConsentScreen(
        prefs: prefs,
        verifier: fake,
        existingInviteCode: 'KID01',
      ),
    ));
    await tester.pump();

    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    // 백그라운드에서는 주기 확인을 하지 않는다.
    await tester.pump(ParentalConsentResumeSync.waitingScreenInterval * 2);
    expect(fake.fetchCalls, 0);

    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(fake.fetchCalls, 1);
    expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);
    // 테스트 환경에서는 Firebase 초기화가 실패하므로 4초 제한 타이머가 끝나도록 시간을 흘린다.
    await tester.pump(const Duration(seconds: 5));

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
