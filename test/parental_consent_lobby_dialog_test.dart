import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_parental_consent_dialog.dart';
import 'package:morpheusmath/features/settings/presentation/parental_consent_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 호출 횟수를 세고, [consented]가 true가 되면 동의 완료 기록을 돌려주는 가짜 확인기.
class _ScriptedVerifier implements ParentalConsentVerifier {
  bool consented = false;
  bool fail = false;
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
    if (fail) throw Exception('offline');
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

class _Lobby extends StatefulWidget {
  const _Lobby({super.key, required this.prefs, required this.verifier});
  final SharedPreferences prefs;
  final ParentalConsentVerifier verifier;
  @override
  State<_Lobby> createState() => _LobbyState();
}

class _LobbyState extends State<_Lobby> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      LobbyParentalConsentPrompt.maybeShow(
        context,
        prefs: widget.prefs,
        verifier: widget.verifier,
      );
    });
  }
  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('lobby'));
}

void main() {
  final dialog = find.byKey(const ValueKey('lobby-parental-consent-dialog'));
  final open = find.byKey(const ValueKey('lobby-parental-consent-open'));
  final later = find.byKey(const ValueKey('lobby-parental-consent-later'));

  Future<SharedPreferences> setup({
    FamilyAgeBand band = FamilyAgeBand.age6to12,
    ParentalConsentStatus? status,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await FamilyAccessPolicy.select(prefs, band);
    if (status != null) {
      await FamilyAccessPolicy.applyConsentRecord(
        prefs,
        ParentalConsentRecord(
          status: status,
          consentVersion: kCurrentParentalConsentVersion,
          verificationMethod: kGmailAppsScriptReplyMethod,
          targetInviteCode: 'KID01',
          consentedAt: status == ParentalConsentStatus.consented
              ? DateTime.utc(2026, 12, 31, 1, 13)
              : null,
          requestId: 'req_resume_1',
          statusPollSecret: 'poll_secret_resume',
        ),
      );
    }
    FamilyAccessPolicy.load(prefs);
    return prefs;
  }

  Future<void> pumpLobby(
    WidgetTester tester,
    SharedPreferences prefs,
    _ScriptedVerifier fake, {
    Size size = const Size(915, 412),
    int entry = 0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        home: _Lobby(key: ValueKey(entry), prefs: prefs, verifier: fake),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final family in ['Roboto', 'Noto Sans KR']) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Bold.ttf'));
      await loader.load();
    }
  });

  setUp(() {
    FamilyAccessPolicy.noteCurrentUid(null);
    ParentalConsentResumeSync.resetForTest();
    LobbyParentalConsentPrompt.resetForTest();
  });

  testWidgets('restricted student without consent sees the popup once per launch', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final prefs = await setup();
    final fake = _ScriptedVerifier();
    await pumpLobby(tester, prefs, fake);
    expect(dialog, findsOneWidget);
    expect(find.text('부모님 동의가 필요해요'), findsOneWidget);
    expect(find.text('동의 요청하기'), findsOneWidget);
    expect(fake.fetchCalls, 0);

    await tester.tap(later);
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);

    await pumpLobby(tester, prefs, fake, entry: 1);
    expect(dialog, findsNothing);

    // 앱을 새로 시작한 상태
    await tester.pumpWidget(const SizedBox.shrink());
    LobbyParentalConsentPrompt.resetForTest();
    await pumpLobby(tester, prefs, fake, entry: 2);
    expect(dialog, findsOneWidget);
  });

  testWidgets('consented and older students do not see the popup', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final fake = _ScriptedVerifier();
    var prefs = await setup(status: ParentalConsentStatus.consented);
    await pumpLobby(tester, prefs, fake);
    expect(dialog, findsNothing);

    prefs = await setup(band: FamilyAgeBand.age14to17);
    await pumpLobby(tester, prefs, fake, entry: 1);
    expect(dialog, findsNothing);
    expect(fake.fetchCalls, 0);
  });

  for (final size in [const Size(915, 412), const Size(640, 320)]) {
    testWidgets('pending popup fits and opens consent screen at $size', (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final prefs = await setup(status: ParentalConsentStatus.pending);
      final fake = _ScriptedVerifier();
      await pumpLobby(tester, prefs, fake, size: size);
      expect(fake.fetchCalls, 1);
      expect(dialog, findsOneWidget);
      expect(find.text(LobbyParentalConsentDialog.pendingBody), findsOneWidget);
      expect(find.text('요청 상태 보기'), findsOneWidget);
      expect(
        find.descendant(of: dialog, matching: find.byType(Scrollable)),
        findsNothing,
      );
      for (final b in [open, later]) {
        final rect = tester.getRect(b);
        expect(rect.top, greaterThanOrEqualTo(0));
        expect(rect.bottom, lessThanOrEqualTo(size.height));
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(size.width));
      }
      expect(tester.takeException(), isNull);

      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(find.byType(ParentalConsentScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('server-confirmed consent suppresses the popup', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final prefs = await setup(status: ParentalConsentStatus.pending);
    final fake = _ScriptedVerifier()..consented = true;
    await pumpLobby(tester, prefs, fake);
    await tester.pump(const Duration(seconds: 5));
    expect(fake.fetchCalls, 1);
    expect(FamilyAccessPolicy.coreOnlineAllowed, isTrue);
    expect(dialog, findsNothing);
  });

  testWidgets('network failure shows popup based on saved pending state', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final prefs = await setup(status: ParentalConsentStatus.pending);
    final fake = _ScriptedVerifier()..fail = true;
    await pumpLobby(tester, prefs, fake);
    expect(dialog, findsOneWidget);
    expect(find.text('요청 상태 보기'), findsOneWidget);
  });

  testWidgets('popup is skipped if consent screen was already seen this launch', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final prefs = await setup();
    final fake = _ScriptedVerifier();
    await tester.pumpWidget(MaterialApp(
      home: ParentalConsentScreen(prefs: prefs, verifier: fake),
    ));
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpLobby(tester, prefs, fake);
    expect(dialog, findsNothing);
  });
}
