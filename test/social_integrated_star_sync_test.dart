import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_quiz_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_training_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Integrated social quiz: the star save is finished (and the store provider
/// invalidated afterwards) before we leave, and the map shows the saved stars.

const _unit = 'INT2-01';

base class _StoreInvalidations extends ProviderObserver {
  _StoreInvalidations(this.prefs);

  final SharedPreferences prefs;
  var count = 0;

  /// Raw saved JSON at the moment of the latest invalidation.
  String? savedAtInvalidation;

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    if (context.provider != lessonMasteryStoreProvider) return;
    count++;
    savedAtInvalidation = prefs.getString(StorageKeys.lessonBestStarsV1);
  }
}

int _nodeStars() {
  final row = find.byKey(
    const ValueKey('social-node-stars-$_unit'),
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

Future<void> _answerAllConcept(WidgetTester tester) async {
  for (var step = 0; step < 40; step++) {
    if (find
        .byKey(const ValueKey('social-concept-leave'))
        .evaluate()
        .isNotEmpty) {
      return;
    }
    final card = find.byKey(const ValueKey('social-question-card'));
    expect(card, findsOneWidget);
    final choice = find
        .descendant(of: card, matching: find.byType(InkWell))
        .first;
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    final next = find.text('다음 문제');
    if (next.evaluate().isNotEmpty) {
      await tester.tap(next);
      await tester.pump();
    }
  }
  fail('concept quiz did not reach its finish button');
}

void main() {
  testWidgets('concept quiz: save finishes, store is invalidated after it, map shows stars',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.starsUnifiedMigrated: true,
      StorageKeys.starsTriColorMigrated: true,
      StorageKeys.starsStarterPackV2: true,
      StorageKeys.blueStars: 40,
      StorageKeys.soundEffectsEnabled: false,
    });
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final observer = _StoreInvalidations(prefs);
    final router = GoRouter(
      initialLocation: '/social-training/integrated-2',
      routes: [
        GoRoute(
          path: '/social-training/integrated-2',
          builder: (_, _) => const SocialIntegratedTrainingScreen(),
          routes: [
            GoRoute(
              path: 'quiz',
              builder: (_, state) => SocialIntegratedQuizScreen(
                unitId: state.uri.queryParameters['unit'] ?? '',
                layerName: state.uri.queryParameters['layer'] ?? '',
                assessmentId: state.uri.queryParameters['assessment'],
                assessmentUnits: state.uri.queryParameters['units'] ?? '',
                assessmentCount:
                    int.tryParse(state.uri.queryParameters['count'] ?? '') ??
                    0,
              ),
            ),
          ],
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
    await tester.pump(const Duration(milliseconds: 300));
    expect(_nodeStars(), 0);

    unawaited(router.push('/social-training/integrated-2/quiz?unit=$_unit&layer=concept'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await _answerAllConcept(tester);

    // Leave straight away: the screen must wait for the save chain.
    await tester.tap(find.byKey(const ValueKey('social-concept-leave')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SocialIntegratedQuizScreen), findsNothing);

    final saved = LessonMasteryStore(prefs).bestStars(
      socialTrackOf(_unit),
      lessonChapterKey(socialTrackOf(_unit), _unit),
      LessonStage.concept,
    );
    final raw = prefs.getString(StorageKeys.lessonBestStarsV1);
    expect(raw, isNotNull);
    expect(jsonDecode(raw!), isA<Map>());
    expect(observer.count, greaterThan(0));
    // The store was invalidated only after the write had landed.
    expect(observer.savedAtInvalidation, raw);
    expect(_nodeStars(), saved);
  });
}