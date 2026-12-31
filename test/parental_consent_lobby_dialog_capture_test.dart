// 환경 변수가 지정된 경우에만 로비 동의 안내 팝업을 PNG로 저장한다.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_parental_consent_dialog.dart';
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
  final dir = Platform.environment['MOPHE_CONSENT_SCREENSHOTS'];
  for (final pending in [false, true]) {
    testWidgets(
      pending ? 'capture pending consent popup' : 'capture initial consent popup',
      (tester) async {
        tester.view.physicalSize = const Size(915 * 2, 412 * 2);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final SharedPreferences prefs;
        if (pending) {
          prefs = await _pendingPrefs();
        } else {
          SharedPreferences.setMockInitialValues({});
          prefs = await SharedPreferences.getInstance();
          await FamilyAccessPolicy.select(prefs, FamilyAgeBand.age6to12);
          FamilyAccessPolicy.load(prefs);
        }
        FamilyAccessPolicy.noteCurrentUid(null);
        ParentalConsentResumeSync.resetForTest();
        LobbyParentalConsentPrompt.resetForTest();

        const boundaryKey = ValueKey('consent-capture');
        late BuildContext lobbyContext;
        await tester.runAsync(() async {
          final regular = File(r'C:\Windows\Fonts\malgun.ttf').readAsBytesSync();
          final bold = File(r'C:\Windows\Fonts\malgunbd.ttf').readAsBytesSync();
          for (final family in [
            'Roboto',
            'Ahem',
            'Noto Sans KR',
            'Noto Sans JP',
            'Noto Sans SC',
            'sans-serif',
          ]) {
            final loader = FontLoader(family)
              ..addFont(Future.value(ByteData.sublistView(regular)))
              ..addFont(Future.value(ByteData.sublistView(bold)));
            await loader.load();
          }
          final icons = FontLoader('MaterialIcons')
            ..addFont(Future.value(ByteData.sublistView(
              File(r'C:\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf')
                  .readAsBytesSync(),
            )));
          await icons.load();
        });

        await tester.pumpWidget(
          RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark,
              locale: const Locale('ko'),
              home: Builder(
                builder: (context) {
                  lobbyContext = context;
                  return const Scaffold(
                    backgroundColor: Color(0xFFE8D7B8),
                    body: SizedBox.expand(
                      child: Image(
                        image: AssetImage('assets/image/intro/lobby_hallway_v3.webp'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.runAsync(() async {
          await precacheImage(
            const AssetImage('assets/image/intro/lobby_hallway_v3.webp'),
            lobbyContext,
          );
        });

        final shown = LobbyParentalConsentPrompt.maybeShow(
          lobbyContext,
          prefs: prefs,
          verifier: _ScriptedVerifier(),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.runAsync(() async {
          for (final image in tester.widgetList<Image>(find.byType(Image))) {
            await precacheImage(image.image, lobbyContext);
          }
        });
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('lobby-parental-consent-dialog')), findsOneWidget);

        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(boundaryKey),
          );
          final image = await boundary.toImage(pixelRatio: 2);
          try {
            final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
            Directory(dir!).createSync(recursive: true);
            final name = pending ? 'lobby_consent_pending' : 'lobby_consent_initial';
            File('$dir/$name.png').writeAsBytesSync(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            );
          } finally {
            image.dispose();
          }
        });

        await tester.tap(find.byKey(const ValueKey('lobby-parental-consent-later')));
        await tester.pumpAndSettle();
        await shown;
        await tester.pumpWidget(const SizedBox.shrink());
      },
      skip: dir == null,
    );
  }
}
