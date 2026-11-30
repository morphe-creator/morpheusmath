import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/result/quiz_result_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

void main() {
  const result = QuizSessionResult(
    levelId: 'result-layout-check',
    levelTitle: '연산 결과',
    totalCount: 20,
    correctCount: 18,
    attempts: [],
    grade: MathGrade.s,
    timeScore: 43,
    accuracyScore: 45,
    totalScore: 88,
    totalElapsedMs: 65400,
    averageMsPerQuestion: 3270,
  );
  for (final size in [const Size(640, 360), const Size(1024, 768)]) {
    for (final reduced in [false, true]) {
      testWidgets('result layout and final values $size reduced=$reduced', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: MaterialApp(
              locale: const Locale('ko'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reduced),
                child: child!,
              ),
              home: const QuizResultScreen(result: result),
            ),
          ),
        );
        await tester.pump();
        if (!reduced) {
          expect(find.text('88'), findsNothing);
          await tester.pump(const Duration(milliseconds: 1700));
        }
        expect(find.text('88'), findsOneWidget);
        expect(find.text('43'), findsOneWidget);
        expect(find.text('45'), findsOneWidget);
        expect(find.text('65.4s'), findsOneWidget);
        expect(find.text('3.3s'), findsOneWidget);
        expect(find.text('등급'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -500),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
}
