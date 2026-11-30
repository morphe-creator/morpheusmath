import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/word_training/presentation/word_quiz_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('매점에서 별을 충전해 돌아오면 단어 테스트 초시계가 시작된다', (tester) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      StorageKeys.starsUnifiedMigrated: true,
      StorageKeys.starsTriColorMigrated: true,
      StorageKeys.starsStarterPackV2: true,
      StorageKeys.redStars: 1,
      StorageKeys.blueStars: 0,
      StorageKeys.yellowStars: 0,
      StorageKeys.soundEffectsEnabled: false,
    });
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const WordQuizScreen(
            themeId: 'elementary_topic_numbers_time',
            count: 1,
          ),
        ),
        GoRoute(
          path: AppRoutes.shop,
          builder: (_, _) => _RefillShop(prefs: prefs),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ko'),
        ),
      ),
    );
    for (var i = 0; i < 80; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 25));
      if (find.text('별이 모두 소진되었어요').evaluate().isNotEmpty) break;
    }

    expect(
      find.text('별이 모두 소진되었어요'),
      findsOneWidget,
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((widget) => widget.data)
          .whereType<String>()
          .join(' | '),
    );
    await tester.tap(find.text('매점으로 이동'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('별이 모두 소진되었어요'), findsNothing);
    final elapsed = tester.widget<Text>(
      find.byKey(const ValueKey('word-quiz-elapsed')),
    );
    expect(elapsed.data, isNot('0.0s'));
    expect(tester.takeException(), isNull);
  });
}

class _RefillShop extends StatefulWidget {
  const _RefillShop({required this.prefs});

  final SharedPreferences prefs;

  @override
  State<_RefillShop> createState() => _RefillShopState();
}

class _RefillShopState extends State<_RefillShop> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await widget.prefs.setInt(StorageKeys.blueStars, 1);
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('별 충전'));
}
