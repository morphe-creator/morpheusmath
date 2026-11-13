import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_eval.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_practice_screen.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_training_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_choice_panel.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// English grammar practice: when the finish dialog appears the score save is
/// done and the map (entry screen) already shows the new total stars.

/// Counts how many times the map's score repository provider was invalidated.
base class _RepoInvalidations extends ProviderObserver {
  var count = 0;

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    if (context.provider == grammarScoreRepositoryProvider) count++;
  }
}

String _multipleChoiceLevelId() {
  for (final l in grammarBasicUnit1Levels) {
    if (!l.isPractice || !grammarInterpretOnlyIds.contains(l.id)) continue;
    if (grammarEvalSpecFor(l.id) != null) continue;
    final items = samplePracticeFor(l.id);
    if (items.isNotEmpty && items.every((i) => !i.isBuild)) return l.id;
  }
  throw StateError('no multiple-choice-only practice level without eval');
}

Finder _mapHeader() => find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_GrammarMapHeader',
  skipOffstage: false,
);

Finder _headerText(String text) => find.descendant(
  of: _mapHeader(),
  matching: find.text(text),
  skipOffstage: false,
);

void main() {
  testWidgets('practice result dialog appears after save and the map total updates',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final levelId = _multipleChoiceLevelId();
    SharedPreferences.setMockInitialValues({
      StorageKeys.starsUnifiedMigrated: true,
      StorageKeys.starsTriColorMigrated: true,
      StorageKeys.starsStarterPackV2: true,
      StorageKeys.englishGrammarCoreTreeOwned: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final observer = _RepoInvalidations();
    final router = GoRouter(
      initialLocation: AppRoutes.grammarTraining,
      routes: [
        GoRoute(
          path: AppRoutes.grammarTraining,
          builder: (context, state) => const GrammarTrainingScreen(),
          routes: [
            GoRoute(
              path: 'practice',
              builder: (context, state) => GrammarPracticeScreen(
                key: ValueKey(state.uri.queryParameters['levelId']),
                levelId: state.uri.queryParameters['levelId']!,
              ),
            ),
          ],
        ),
        GoRoute(path: AppRoutes.shop, builder: (_, _) => const SizedBox()),
        GoRoute(
          path: AppRoutes.classroomEnglish,
          builder: (_, _) => const SizedBox(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        observers: [observer],
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(_headerText('0'), findsWidgets);

    unawaited(router.push('${AppRoutes.grammarTraining}/practice?levelId=$levelId'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GrammarPracticeScreen), findsOneWidget);

    final dyn = tester.state(find.byType(GrammarPracticeScreen)) as dynamic;
    final total = (dyn.problems as List).length;
    for (var i = 0; i < total; i++) {
      final item = (dyn.problems as List)[i];
      tester
          .widget<QuizChoicePanel>(find.byType(QuizChoicePanel))
          .onSelected((item.correctIndex as int) + 1);
      await tester.pump();
      await tester.tap(find.text('정답 확인'));
      await tester.pump();
      await tester.tap(find.text(i == total - 1 ? '완료' : '다음 문제'));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 50));

    // Finish dialog is up: save and invalidation are already done.
    expect(find.text('연습 완료'), findsOneWidget);
    expect(
      GrammarScoreRepository(prefs).starsForLevel(levelId),
      3,
      reason: 'score must be stored before the dialog',
    );
    expect(observer.count, greaterThan(0));
    // (The map behind the dialog is offstage and is not laid out, so its total
    // is asserted after we are back on it.)

    await tester.tap(find.text('맵으로'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(GrammarPracticeScreen), findsNothing);
    expect(_headerText('3'), findsWidgets);
  });
}