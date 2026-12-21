import 'package:flutter/foundation.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/word_training/presentation/word_quiz_screen.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_notebook.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final handwriting in [false, true]) {
    testWidgets(
      handwriting ? '휴대폰 노트의 필기판에 세로 획이 남는다' : '필기 미지원 환경에서도 키보드 답안을 제출한다',
      (tester) async {
        debugDefaultTargetPlatformOverride = handwriting
            ? TargetPlatform.android
            : TargetPlatform.windows;
        try {
          tester.view.physicalSize = const Size(320, 600);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          SharedPreferences.setMockInitialValues({
            StorageKeys.starsUnifiedMigrated: true,
            StorageKeys.starsTriColorMigrated: true,
            StorageKeys.starsStarterPackV2: true,
            StorageKeys.blueStars: 10,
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
            ],
          );
          addTearDown(router.dispose);
          await tester.pumpWidget(
            ProviderScope(
              overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
              child: MaterialApp.router(
                theme: ThemeData.dark(),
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
            if (find
                .byType(handwriting ? AnswerInkPad : TextFormField)
                .evaluate()
                .isNotEmpty)
              break;
          }
          expect(find.byType(WordNotebook), findsOneWidget);

          if (handwriting) {
            final pad = find.byType(AnswerInkPad);
            expect(pad, findsOneWidget);
            final before = tester.getTopLeft(pad);
            final gesture = await tester.startGesture(
              tester.getCenter(pad) - const Offset(0, 28),
            );
            await gesture.moveBy(const Offset(0, 20));
            await gesture.moveBy(const Offset(0, 25));
            await gesture.up();
            await tester.pump();
            expect(tester.state<AnswerInkPadState>(pad).hasInk, isTrue);
            expect(tester.getTopLeft(pad), before);
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox());
            return;
          }
          final field = find.byType(TextFormField);
          expect(field, findsOneWidget);
          await tester.enterText(field, 'invalidword');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          for (var i = 0; i < 15; i++) {
            await tester.pump(const Duration(milliseconds: 75));
          }
          expect(find.byType(TextFormField), findsNothing);
          expect(tester.takeException(), isNull);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  }
}
