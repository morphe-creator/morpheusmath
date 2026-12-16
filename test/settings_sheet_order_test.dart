import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/settings/presentation/settings_sheet.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAuth extends GoogleAuthService {
  _TestAuth(SharedPreferences prefs, this.currentAccount) : super(prefs);

  @override
  final GoogleAccountSnapshot? currentAccount;
}

void main() {
  for (final signedIn in [false, true]) {
    testWidgets(
      'settings prioritizes account and progress (signedIn: $signedIn)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final auth = _TestAuth(
          prefs,
          signedIn
              ? const GoogleAccountSnapshot(
                  id: 'test-account',
                  email: 'test@example.com',
                  displayName: 'Test Student',
                )
              : null,
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              googleAuthServiceProvider.overrideWithValue(auth),
            ],
            child: MaterialApp(
              locale: const Locale('ko'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(1.3)),
                child: child!,
              ),
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showSettingsSheet(context),
                    child: const Text('Open test settings'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open test settings'));
        await tester.pumpAndSettle();

        final dialog = find.byType(Dialog);
        final l10n = AppLocalizations.of(tester.element(dialog))!;
        final account = find.text(l10n.googleAccountTitle);
        final audio = find.text(l10n.settingsBackgroundMusic);
        final about = find.text(l10n.settingsAboutTitle);
        expect(account.hitTestable(), findsOneWidget);
        expect(
          tester.getTopLeft(account).dy,
          lessThan(tester.getTopLeft(audio).dy),
        );
        expect(
          tester.getTopLeft(audio).dy,
          lessThan(tester.getTopLeft(about).dy),
        );
        final progress = find.text('진도 상황 로컬 저장');
        if (signedIn) {
          expect(progress.hitTestable(), findsOneWidget);
          expect(
            tester.getTopLeft(progress).dy,
            lessThan(tester.getTopLeft(find.text('표시 이름')).dy),
          );
        } else {
          expect(progress, findsNothing);
          expect(find.text(l10n.googleSignIn).hitTestable(), findsOneWidget);
        }
        await tester.ensureVisible(about);
        await tester.pumpAndSettle();
        expect(about.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
