import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english/presentation/english_maker_screen.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpAt(
    WidgetTester tester, {
    required Size size,
    required double textScale,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(const {});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          gamificationRepositoryProvider.overrideWithValue(
            GamificationRepository(prefs),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const EnglishMakerScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  for (final size in [const Size(640, 360), const Size(1280, 800)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        '영어문제 제작소 ${size.width.toInt()}×${size.height.toInt()} 글자 $scale배 — 1행 3열·넘침 없음',
        (tester) async {
          await pumpAt(tester, size: size, textScale: scale);

          expect(tester.takeException(), isNull);
          expect(
            find.byKey(const ValueKey('english-maker-studio-row')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('english-maker-data-studio')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('english-maker-problem-studio')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('english-maker-quick-ai-studio')),
            findsOneWidget,
          );
          expect(find.text('새 지문 입력 및 AI 지문 추출로 데이터 추가'), findsNothing);
          expect(find.textContaining('워크북'), findsNothing);

          final data = tester.getRect(
            find.byKey(const ValueKey('english-maker-data-studio')),
          );
          final problem = tester.getRect(
            find.byKey(const ValueKey('english-maker-problem-studio')),
          );
          final quickAi = tester.getRect(
            find.byKey(const ValueKey('english-maker-quick-ai-studio')),
          );
          expect(data.top, closeTo(problem.top, 0.1));
          expect(problem.top, closeTo(quickAi.top, 0.1));
          expect(data.right, lessThan(problem.left));
          expect(problem.right, lessThan(quickAi.left));
        },
      );
    }
  }
}
