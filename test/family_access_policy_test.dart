import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/profile/presentation/profile_setup_screen.dart';
import 'package:morpheusmath/main.dart' as app_main;
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/network_check.dart';
import 'package:morpheusmath/core/services/server_ai_proxy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('full app entrypoint compiles', () { expect(app_main.main, isA<Function>()); });
  test('missing/invalid/unknown and under14 always local; preserve prefs', () async {
    SharedPreferences.setMockInitialValues({'existing_progress':'keep'});
    final prefs = await SharedPreferences.getInstance();
    FamilyAccessPolicy.load(prefs);
    expect(FamilyAccessPolicy.hasSelection, false);
    expect(FamilyAccessPolicy.onlineAllowed, false);
    expect(await FirebaseBootstrap.ensureInitialized(), false);
    await prefs.setInt(FamilyAccessPolicy.selectionKey, 14);
    FamilyAccessPolicy.load(prefs);
    expect(FamilyAccessPolicy.onlineAllowed, false);
    for (final band in [FamilyAgeBand.unknown, FamilyAgeBand.under6, FamilyAgeBand.age6to12, FamilyAgeBand.age13]) {
      await FamilyAccessPolicy.select(prefs, band);
      expect(FamilyAccessPolicy.onlineAllowed, false);
      expect(() => FamilyAccessPolicy.requireOnline(), throwsStateError);
      expect(await FirebaseBootstrap.ensureInitialized(), false);
      expect(prefs.getString('existing_progress'), 'keep');
    }
  });
  test('restricted upgrade cannot expose cached online identity or erase progress', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.googleUserId: 'synthetic-uid',
      StorageKeys.googleUserEmail: 'synthetic@example.invalid',
      'existing_progress': 'keep',
      FamilyAccessPolicy.selectionKey: 'unknown',
    });
    final prefs = await SharedPreferences.getInstance();
    FamilyAccessPolicy.load(prefs);
    final auth = GoogleAuthService(prefs);
    expect(auth.currentAccount, isNull);
    expect(await auth.restoreSession(), isNull);
    expect((await auth.signIn()).success, false);
    await auth.signOut();
    expect(prefs.getString(StorageKeys.googleUserId), 'synthetic-uid');
    expect(prefs.getString('existing_progress'), 'keep');
    expect(await NetworkCheck.isOnline(), false);
    await expectLater(ServerAiProxy.complete(provider: 'openai', prompt: 'synthetic'), throwsStateError);
  });
  testWidgets('age choices are explicit and unknown is selectable', (tester) async {
    FamilyAgeBand? selection;
    await tester.pumpWidget(FamilyAgeSelectionScreen(onSelected: (value) async {
      selection = value;
    }));
    expect(find.byType(OutlinedButton), findsNWidgets(6));
    await tester.tap(find.text('응답하지 않음 / Prefer not to say'));
    await tester.pump();
    expect(selection, FamilyAgeBand.unknown);
  });
  testWidgets('restricted first profile starts at local character rather than Google sign-in', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({FamilyAccessPolicy.selectionKey: 'age6to12'});
    final prefs = await SharedPreferences.getInstance();
    FamilyAccessPolicy.load(prefs);
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MaterialApp(home: ProfileSetupScreen()),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.byWidgetPredicate((w) => w is KeyedSubtree && w.key is ValueKey && (w.key as ValueKey).value.toString() == '_SetupStep.character'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is KeyedSubtree && w.key is ValueKey && (w.key as ValueKey).value.toString() == '_SetupStep.google'), findsNothing);
    expect(tester.takeException(), isNull);
    expect(FirebaseBootstrap.isReady, isFalse);
  });
  test('existing older path eligibility and boundary navigation', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    for (final band in [FamilyAgeBand.age14to17, FamilyAgeBand.adult]) {
      await FamilyAccessPolicy.select(prefs, band);
      FamilyAccessPolicy.load(prefs);
      expect(FamilyAccessPolicy.onlineAllowed, true);
    }
    expect(FamilyAccessPolicy.isOnlineOnlyRoute('/duel/online/high'), true);
    expect(FamilyAccessPolicy.isOnlineOnlyRoute('/guardian-report'), false);
    expect(FamilyAccessPolicy.isOnlineOnlyRoute('/classroom/math'), false);
    expect(FamilyAccessPolicy.isOnlineOnlyRoute('/english-reading/elementary'), false);
  });
}