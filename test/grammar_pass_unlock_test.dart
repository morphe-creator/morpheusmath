import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_training_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester tester, Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    ...values,
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const GrammarTrainingScreen(),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('영문법 학습 자유이용권이 없으면 순서대로만 열리고 잠긴 단원이 있다', (tester) async {
    await _pump(tester, {});
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
  });

  testWidgets('영문법 학습 자유이용권이 있으면 이 트리의 모든 단원이 열린다', (tester) async {
    await _pump(tester, {StorageKeys.englishGrammarCoreTreeOwned: true});
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
  });

  testWidgets('다른 트리의 이용권은 이 트리의 잠금을 풀지 않는다', (tester) async {
    await _pump(tester, {StorageKeys.englishGrammarModifiersTreeOwned: true});
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
  });
}
