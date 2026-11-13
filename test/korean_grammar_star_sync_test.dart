import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_grammar_topic_screen.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_grammar_training_screen.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Korean grammar practice: after the last answer the star save must be
/// finished and the map (entry screen) must show the stars once we go back.

const _levelId = 'KG-PH-02-P';

int _earnedStars(String levelId) {
  final row = find.byKey(
    ValueKey('grammar-node-stars-$levelId'),
    skipOffstage: false,
  );
  return find
      .descendant(
        of: row,
        matching: find.byIcon(Icons.star_rounded),
        skipOffstage: false,
      )
      .evaluate()
      .length;
}

Future<void> _answerAll(WidgetTester tester, {required bool allCorrect}) async {
  final bookFinder = find.byType(SciencePracticeBook);
  var guard = 0;
  while (guard++ < 200) {
    final book = tester.widget<SciencePracticeBook>(bookFinder);
    final item = book.items[book.itemIndex];
    final last = book.itemIndex >= book.items.length - 1;
    final pick = allCorrect
        ? item.correctIndex
        : (item.correctIndex + 1) % item.choices.length;
    final choice = find
        .descendant(
          of: bookFinder,
          matching: find.byWidgetPredicate(
            (w) =>
                w is Text &&
                (w.data == item.choices[pick] ||
                    w.data == '${pick + 1}. ${item.choices[pick]}'),
          ),
        )
        .first;
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    if (last) return;
    await tester.tap(find.text('다음 문제'));
    await tester.pump();
  }
  fail('could not finish the practice items');
}

Future<GoRouter> _pumpMap(
  WidgetTester tester,
  SharedPreferences prefs,
  ProviderObserver observer,
) async {
  final router = GoRouter(
    initialLocation: AppRoutes.koreanGrammar,
    routes: [
      GoRoute(
        path: AppRoutes.koreanGrammar,
        builder: (_, _) => const KoreanGrammarTrainingScreen(),
      ),
      GoRoute(
        path: AppRoutes.koreanGrammarTopic,
        builder: (_, state) => KoreanGrammarTopicScreen(
          key: ValueKey(state.uri.queryParameters['levelId']),
          levelId: state.uri.queryParameters['levelId']!,
        ),
      ),
      GoRoute(path: AppRoutes.shop, builder: (_, _) => const SizedBox()),
      GoRoute(
        path: AppRoutes.classroomKorean,
        builder: (_, _) => const SizedBox(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      observers: [observer],
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  return router;
}

base class _StoreInvalidations extends ProviderObserver {
  var count = 0;

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    if (context.provider == lessonMasteryStoreProvider) count++;
  }
}

Future<void> _openTopic(WidgetTester tester, GoRouter router) async {
  unawaited(router.push('${AppRoutes.koreanGrammarTopic}?levelId=$_levelId'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.byType(SciencePracticeBook), findsOneWidget);
}

void main() {
  testWidgets('practice stars are saved and the map shows them right after leaving',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final conceptKey = lessonChapterKey(
      LessonTrack.koreanGrammar,
      'KG-PH-02-T',
    );
    SharedPreferences.setMockInitialValues({
      'lesson_best_stars_v1': '{"koreanGrammar|$conceptKey|concept":3}',
    });
    final prefs = await SharedPreferences.getInstance();
    final observer = _StoreInvalidations();
    final router = await _pumpMap(tester, prefs, observer);
    expect(_earnedStars(_levelId), 0);

    await _openTopic(tester, router);
    await _answerAll(tester, allCorrect: true);
    // Let the save chain run, then leave through the back arrow.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(SciencePracticeBook), findsNothing);
    final practiceKey = lessonChapterKey(LessonTrack.koreanGrammar, _levelId);
    expect(
      LessonMasteryStore(prefs).bestStars(
        LessonTrack.koreanGrammar,
        practiceKey,
        LessonStage.practice,
      ),
      3,
    );
    expect(observer.count, greaterThan(0));
    expect(_earnedStars(_levelId), 3);
  });

  testWidgets('leaving immediately after the last answer still saves the stars',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final conceptKey = lessonChapterKey(
      LessonTrack.koreanGrammar,
      'KG-PH-02-T',
    );
    SharedPreferences.setMockInitialValues({
      'lesson_best_stars_v1': '{"koreanGrammar|$conceptKey|concept":3}',
    });
    final prefs = await SharedPreferences.getInstance();
    final router = await _pumpMap(tester, prefs, _StoreInvalidations());

    await _openTopic(tester, router);
    await _answerAll(tester, allCorrect: true);
    await tester.tap(find.byIcon(Icons.arrow_back));
    // A single frame later the save must already be visible to the map.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(_earnedStars(_levelId), 3);
  });
}