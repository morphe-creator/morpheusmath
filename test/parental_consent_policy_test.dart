import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/guardian_email_quota_notice.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_pin_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/settings/presentation/parental_consent_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeParentalConsentVerifier implements ParentalConsentVerifier {
  _FakeParentalConsentVerifier({
    this.methodId = kGmailAppsScriptReplyMethod,
    this.quotaOnRequest,
  });

  @override
  final String methodId;
  GuardianEmailQuotaNotice? quotaOnRequest;
  int requestCalls = 0;
  int fetchCalls = 0;
  int revokeCalls = 0;
  ParentalConsentRecord? lastRecord;

  @override
  Future<ParentalConsentRequestResult> requestConsent({
    required String parentContact,
    required String targetInviteCode,
    required String consentVersion,
    String? studentOwnEmail,
    String purpose = 'online_consent',
  }) async {
    requestCalls++;
    final err = ParentalConsentValidator.validateParentEmail(
      parentContact,
      studentOwnEmail: studentOwnEmail,
    );
    if (err != null) {
      return ParentalConsentRequestResult(accepted: false, errorMessage: err);
    }
    if (quotaOnRequest != null && quotaOnRequest!.blocked) {
      return ParentalConsentRequestResult(
        accepted: false,
        quotaNotice: quotaOnRequest,
        errorMessage: quotaOnRequest!.message,
      );
    }
    lastRecord = ParentalConsentRecord(
      status: ParentalConsentStatus.pending,
      consentVersion: consentVersion,
      verificationMethod: methodId,
      targetInviteCode: targetInviteCode,
      parentIdentifierMasked: ParentalConsentValidator.maskEmail(parentContact),
      requestId: 'req_test_1',
      statusPollSecret: 'poll_secret_1',
    );
    return ParentalConsentRequestResult(accepted: true, record: lastRecord);
  }

  @override
  Future<ParentalConsentStatusResult> fetchStatus({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async {
    fetchCalls++;
    if (lastRecord != null) {
      lastRecord = ParentalConsentRecord(
        status: ParentalConsentStatus.consented,
        consentVersion: lastRecord!.consentVersion,
        verificationMethod: methodId,
        targetInviteCode: targetInviteCode,
        consentedAt: DateTime.utc(2026, 12, 31, 6, 30),
        parentIdentifierMasked: lastRecord!.parentIdentifierMasked,
        requestId: requestId ?? lastRecord!.requestId,
        statusPollSecret: statusPollSecret,
      );
    }
    return ParentalConsentStatusResult(record: lastRecord);
  }

  @override
  Future<void> revokeConsent({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async {
    revokeCalls++;
    if (lastRecord != null) {
      lastRecord = ParentalConsentRecord(
        status: ParentalConsentStatus.revoked,
        consentVersion: lastRecord!.consentVersion,
        verificationMethod: methodId,
        targetInviteCode: targetInviteCode,
        consentedAt: lastRecord!.consentedAt,
        revokedAt: DateTime.utc(2026, 12, 31, 7, 0),
        parentIdentifierMasked: lastRecord!.parentIdentifierMasked,
        requestId: requestId ?? lastRecord!.requestId,
      );
    }
  }
}

void main() {
  tearDown(() {
    GamificationRepository.signedInCheck = null;
    GamificationRepository.deferServerGrants = null;
  });

  group('FamilyAccessPolicy feature split & parental consent', () {
    test('restricted age before consent blocks all online features', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      FamilyAccessPolicy.load(prefs);

      expect(FamilyAccessPolicy.isRestrictedAge, isTrue);
      expect(FamilyAccessPolicy.isRestrictedAgeLocalOnly, isTrue);
      expect(FamilyAccessPolicy.coreOnlineAllowed, isFalse);
      expect(FamilyAccessPolicy.socialFriendsAllowed, isFalse);
      expect(FamilyAccessPolicy.onlineDuelAllowed, isFalse);
      expect(FamilyAccessPolicy.commerceAndAdsAllowed, isFalse);
      expect(FamilyAccessPolicy.externalAiAndMediaAllowed, isFalse);
      expect(FamilyAccessPolicy.isRouteBlocked('/progress-friends'), isTrue);
      expect(FamilyAccessPolicy.isRouteBlocked('/shop'), isTrue);
      expect(FamilyAccessPolicy.isRouteBlocked('/duel/online/high'), isTrue);
      expect(FamilyAccessPolicy.isRouteBlocked('/ai-wrong-note'), isTrue);
      expect(FamilyAccessPolicy.isRouteBlocked('/classroom/math'), isFalse);
    });

    test('restricted age AFTER parental consent opens core online only; keeps friends/duel/shop/AI closed', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      await FamilyAccessPolicy.applyConsentRecord(
        prefs,
        ParentalConsentRecord(
          status: ParentalConsentStatus.consented,
          consentVersion: kCurrentParentalConsentVersion,
          verificationMethod: kGmailAppsScriptReplyMethod,
          targetInviteCode: 'STU123',
          consentedAt: DateTime.utc(2026, 12, 31, 6, 30),
          parentIdentifierMasked: 'pa***@example.com',
        ),
      );
      FamilyAccessPolicy.load(prefs);

      expect(FamilyAccessPolicy.hasParentalConsent, isTrue);
      expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);
      expect(FamilyAccessPolicy.isRouteBlocked('/progress-friends'), isFalse);
      // Still closed after consent
      expect(FamilyAccessPolicy.socialFriendsAllowed, isFalse);
      expect(FamilyAccessPolicy.onlineDuelAllowed, isFalse);
      expect(FamilyAccessPolicy.commerceAndAdsAllowed, isFalse);
      expect(FamilyAccessPolicy.externalAiAndMediaAllowed, isFalse);
      expect(FamilyAccessPolicy.isRouteBlocked('/shop'), isTrue);
      expect(FamilyAccessPolicy.isRouteBlocked('/duel/online/high'), isTrue);
      expect(FamilyAccessPolicy.isRouteBlocked('/ai-wrong-note'), isTrue);
      expect(() => FamilyAccessPolicy.requireExternalAi(), throwsStateError);
      expect(
        FamilyAccessPolicy.consentRecord?.verificationMethod,
        kGmailAppsScriptReplyMethod,
      );
    });

    test('revoking consent closes core online immediately without deleting local stars or progress', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.redStars: 50,
        StorageKeys.blueStars: 30,
        StorageKeys.yellowStars: 10,
      });
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age13);
      await FamilyAccessPolicy.applyConsentRecord(
        prefs,
        ParentalConsentRecord(
          status: ParentalConsentStatus.consented,
          consentVersion: kCurrentParentalConsentVersion,
          verificationMethod: 'phone_identity_future',
          targetInviteCode: 'STU999',
          consentedAt: DateTime.utc(2026, 12, 31, 6, 30),
        ),
      );
      expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);

      await FamilyAccessPolicy.revokeConsentLocally(prefs);
      FamilyAccessPolicy.load(prefs);

      expect(FamilyAccessPolicy.hasParentalConsent, isFalse);
      expect(FamilyAccessPolicy.coreOnlineAllowed, isFalse);
      expect(prefs.getInt(StorageKeys.redStars), 50);
      expect(prefs.getInt(StorageKeys.blueStars), 30);
      expect(prefs.getInt(StorageKeys.yellowStars), 10);
    });

    test('14+ age band behavior is completely unchanged', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      for (final band in [FamilyAgeBand.age14to17, FamilyAgeBand.adult]) {
        await FamilyAccessPolicy.select(prefs, band);
        FamilyAccessPolicy.load(prefs);
        expect(FamilyAccessPolicy.isAdultOrTeen, isTrue);
        expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);
        expect(FamilyAccessPolicy.socialFriendsAllowed, isTrue);
        expect(FamilyAccessPolicy.onlineDuelAllowed, isTrue);
        expect(FamilyAccessPolicy.commerceAndAdsAllowed, isTrue);
        expect(FamilyAccessPolicy.externalAiAndMediaAllowed, isTrue);
        expect(FamilyAccessPolicy.isRouteBlocked('/shop'), isFalse);
        expect(FamilyAccessPolicy.isRouteBlocked('/duel/online/high'), isFalse);
        expect(FamilyAccessPolicy.isRouteBlocked('/ai-wrong-note'), isFalse);
      }
    });
  });

  group('GamificationRepository local stars before consent & no duplicate server grants', () {
    test('restricted age local mode allows local star earn, exchange, and spend WITHOUT queueing server grants/spends', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.starsUnifiedMigrated: true,
        StorageKeys.starsTriColorMigrated: true,
        StorageKeys.starsStarterPackV2: true,
        StorageKeys.redStars: 10,
        StorageKeys.blueStars: 5,
        StorageKeys.yellowStars: 2,
      });
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      FamilyAccessPolicy.load(prefs);

      // Simulate guest (not signed in)
      GamificationRepository.signedInCheck = () => false;
      GamificationRepository.deferServerGrants = () => true;

      final repo = GamificationRepository(prefs);
      await repo.addStars(
        StarKind.blue,
        StarEconomy.lessonAttemptCost,
        category: StarLedgerCategory.refund,
        labelKo: '연산 환급',
      );
      expect(repo.blueStars, 5 + StarEconomy.lessonAttemptCost);

      final exBlue = await repo.exchangeRedToBlue(2);
      expect(exBlue, isTrue);
      expect(repo.redStars, 8);
      expect(
        repo.blueStars,
        5 + StarEconomy.lessonAttemptCost + 2 * StarEconomy.redToBlueRate,
      );

      final exYellow = await repo.exchangeRedToYellow(3);
      expect(exYellow, isTrue);
      expect(repo.redStars, 5);
      expect(repo.yellowStars, 2 + 3 * StarEconomy.redToYellowRate);

      final spent = await repo.spendStars(StarKind.yellow, 1);
      expect(spent, isTrue);

      // No server grant or spend events queued in restricted local mode -> prevents double grant on later login
      expect(repo.pendingStarGrantEvents(), isEmpty);
      expect(repo.pendingStarSpendEvents(), isEmpty);
    });

    test('14+ non-logged-in guest still cannot earn or exchange stars (unchanged)', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.starsUnifiedMigrated: true,
        StorageKeys.starsTriColorMigrated: true,
        StorageKeys.starsStarterPackV2: true,
        StorageKeys.redStars: 10,
        StorageKeys.blueStars: 5,
        StorageKeys.yellowStars: 2,
      });
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age14to17);
      FamilyAccessPolicy.load(prefs);

      GamificationRepository.signedInCheck = () => false;
      final repo = GamificationRepository(prefs);

      await repo.addStars(StarKind.blue, 5, category: StarLedgerCategory.refund);
      expect(repo.blueStars, 5);
      expect(await repo.exchangeRedToBlue(1), isFalse);
      expect(await repo.exchangeRedToYellow(1), isFalse);
    });

    test('existing logged-in student choosing <=13 keeps existing stars and resumes after consent', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.starsUnifiedMigrated: true,
        StorageKeys.starsTriColorMigrated: true,
        StorageKeys.starsStarterPackV2: true,
        StorageKeys.redStars: 77,
        StorageKeys.blueStars: 44,
        StorageKeys.yellowStars: 19,
      });
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age13);
      FamilyAccessPolicy.load(prefs);

      final repo = GamificationRepository(prefs);
      expect(repo.redStars, 77);
      expect(repo.blueStars, 44);
      expect(repo.yellowStars, 19);

      await FamilyAccessPolicy.applyConsentRecord(
        prefs,
        ParentalConsentRecord(
          status: ParentalConsentStatus.consented,
          consentVersion: kCurrentParentalConsentVersion,
          verificationMethod: kGmailAppsScriptReplyMethod,
          targetInviteCode: 'EXIST1',
          consentedAt: DateTime.utc(2026, 12, 31, 6, 35),
        ),
      );
      expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);
      expect(repo.redStars, 77);
      expect(repo.blueStars, 44);
      expect(repo.yellowStars, 19);
    });
  });

  group('Validator & Quota notice', () {
    test('rejects student own email as parent email', () {
      expect(
        ParentalConsentValidator.validateParentEmail(
          'Student@Gmail.com',
          studentOwnEmail: 'student@gmail.com',
        ),
        isNotNull,
      );
      expect(
        ParentalConsentValidator.validateParentEmail(
          'parent@gmail.com',
          studentOwnEmail: 'student@gmail.com',
        ),
        isNull,
      );
    });

    test('parses daily quota exceeded notice with KST retry label', () {
      final notice = GuardianEmailQuotaNotice.fromServer({
        'status': 'daily',
        'serverNow': '2026-12-31T00:00:00.000Z',
        'retryAt': '2027-01-01T00:00:00.000Z',
        'dailyLimit': 100,
        'remainingDaily': 0,
      });
      expect(notice.blocked, isTrue);
      expect(notice.message, contains('한도에 도달'));
      expect(notice.retryLabel, contains('한국시간'));
    });
  });

  group('ParentalConsentScreen & GuardianAgeManagementDialog widgets', () {
    testWidgets('consent flow works in landscape phone viewport without overflow and has no in-app code bypass', (tester) async {
      tester.view.physicalSize = const Size(740, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      FamilyAccessPolicy.load(prefs);

      final fake = _FakeParentalConsentVerifier(methodId: kGmailAppsScriptReplyMethod, quotaOnRequest: null);
      await tester.pumpWidget(MaterialApp(
        home: ParentalConsentScreen(
          prefs: prefs,
          verifier: fake,
          existingInviteCode: 'KID01',
          studentOwnEmail: 'kid@gmail.com',
        ),
      ));
      await tester.pumpAndSettle();

      // Check acknowledgement, enter parent email, send
      await tester.ensureVisible(find.byKey(const ValueKey('parental-consent-ack')));
      await tester.tap(find.byKey(const ValueKey('parental-consent-ack')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('parental-consent-email')),
        'mom@gmail.com',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('parental-consent-send')));
      await tester.tap(find.byKey(const ValueKey('parental-consent-send')));
      await tester.pumpAndSettle();

      expect(fake.requestCalls, 1);
      expect(FamilyAccessPolicy.coreOnlineAllowed, isFalse);
      expect(find.byKey(const ValueKey('parental-consent-refresh')), findsOneWidget);

      // Refresh status -> verified reply -> opens coreOnlineAllowed
      await tester.ensureVisible(find.byKey(const ValueKey('parental-consent-refresh')));
      await tester.tap(find.byKey(const ValueKey('parental-consent-refresh')));
      await tester.pumpAndSettle();

      expect(fake.fetchCalls, 1);
      expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);
      expect(FamilyAccessPolicy.socialFriendsAllowed, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('GuardianAgeManagementDialog requires PIN before exposing age band chips', (tester) async {
      tester.view.physicalSize = const Size(900, 650);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await GuardianPinRepository(prefs).setPin('1234');
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      FamilyAccessPolicy.load(prefs);

      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Scaffold(
            body: GuardianAgeManagementDialog(prefs: prefs),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      // Age chips MUST be hidden before PIN unlock
      expect(find.byKey(const ValueKey('guardian-pin-gate')), findsOneWidget);
      expect(find.byKey(const ValueKey('age-band-adult')), findsNothing);

      // Enter PIN 1234
      for (final digit in ['1', '2', '3', '4']) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      // Now unlocked -> can change age band
      expect(find.byKey(const ValueKey('age-band-adult')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('age-band-adult')));
      await tester.pumpAndSettle();
      expect(FamilyAccessPolicy.band, FamilyAgeBand.adult);
      expect(FamilyAccessPolicy.isAdultOrTeen, isTrue);

      // Can also lower back to age6to12
      await tester.tap(find.byKey(const ValueKey('age-band-age6to12')));
      await tester.pumpAndSettle();
      expect(FamilyAccessPolicy.band, FamilyAgeBand.age6to12);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no existing PIN cannot raise age by itself', (tester) async {
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
      FamilyAccessPolicy.load(prefs);
      expect(GuardianPinRepository(prefs).hasPin, isFalse);

      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Scaffold(
            body: GuardianAgeManagementDialog(prefs: prefs),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('age-band-adult')), findsOneWidget);
      expect(find.byKey(const ValueKey('age-change-send')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('age-band-adult')));
      await tester.pumpAndSettle();
      expect(FamilyAccessPolicy.band, FamilyAgeBand.age6to12);
      expect(FamilyAccessPolicy.isAdultOrTeen, isFalse);
    });

    testWidgets('existing PIN allows raising age after verification', (tester) async {
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await GuardianPinRepository(prefs).setPin('2468');
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.unknown);
      FamilyAccessPolicy.load(prefs);

      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Scaffold(
            body: GuardianAgeManagementDialog(prefs: prefs),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('age-band-adult')), findsNothing);
      for (final digit in ['2', '4', '6', '8']) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('age-band-age14to17')));
      await tester.pumpAndSettle();
      expect(FamilyAccessPolicy.band, FamilyAgeBand.age14to17);
    });

    testWidgets('confirmed age-change reply allows raising without an existing PIN', (tester) async {
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'parental_age_change_confirmed_v1': true,
      });
      final prefs = await SharedPreferences.getInstance();
      await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age13);
      FamilyAccessPolicy.load(prefs);

      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Scaffold(
            body: GuardianAgeManagementDialog(prefs: prefs),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('age-band-adult')));
      await tester.pumpAndSettle();
      expect(FamilyAccessPolicy.band, FamilyAgeBand.adult);
      expect(prefs.getBool('parental_age_change_confirmed_v1'), isNot(true));
    });

  });
}
