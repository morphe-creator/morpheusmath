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
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_map_eras.dart';
import 'package:morpheusmath/features/history/presentation/history_stage_result.dart';
import 'package:morpheusmath/features/history/presentation/history_topic_screen.dart';
import 'package:morpheusmath/features/history/presentation/history_training_screen.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 역사학습소 연습문제: 결과 화면이 뜰 때 별 저장·상태 갱신이 끝나 있고,
/// 뒤에 있는 입구(맵) 화면에도 같은 별이 보여야 한다.

/// lessonMasteryStoreProvider가 무효화(dispose)된 횟수. 입구 화면 갱신 신호다.
base class _StoreInvalidations extends ProviderObserver {
  var count = 0;

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    if (context.provider == lessonMasteryStoreProvider) count++;
  }
}

ScienceLevel _practiceLevel() {
  return HistoryForest.allLevels.firstWhere(
    (l) =>
        l.isPractice &&
        l.playable &&
        l.id.startsWith('HST1-') &&
        HistoryPractice.forLevelId(l.id).isNotEmpty,
  );
}

int _earnedStars(WidgetTester tester, String levelId) {
  final row = find.byKey(
    ValueKey('history-node-stars-$levelId'),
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
  fail('문항을 끝내지 못했다');
}

void main() {
  testWidgets('연습 결과가 뜨면 저장·상태 갱신이 끝나 있고 입구 화면에 별이 보인다', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final level = _practiceLevel();
    final zone = HistoryForest.zones.firstWhere((z) => z.levels.contains(level));
    final tree = HistoryTree.values.firstWhere((t) => t.zoneIds.contains(zone.id));
    final era = historyMapEraOfZone(zone.id)!;

    SharedPreferences.setMockInitialValues({'history_tester_unlock': true});
    final prefs = await SharedPreferences.getInstance();
    final observer = _StoreInvalidations();
    final router = GoRouter(
      initialLocation: AppRoutes.historyTraining,
      routes: [
        GoRoute(
          path: AppRoutes.historyTraining,
          builder: (context, state) => const HistoryTrainingScreen(),
          routes: [
            GoRoute(
              path: 'topic',
              builder: (context, state) => HistoryTopicScreen(
                key: ValueKey(state.uri.queryParameters['levelId']),
                levelId: state.uri.queryParameters['levelId']!,
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        observers: [observer],
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // 입구 화면에서 해당 단원이 보이도록 트리·시대를 고른다.
    final treeChip = find.byKey(ValueKey('history-tree-${tree.name}'));
    await tester.tap(treeChip);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(ValueKey('history-era-${era.name}')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_earnedStars(tester, level.id), 0);

    // 연습 화면을 위에 쌓는다(입구 화면은 뒤에 살아 있다).
    unawaited(router.push('${AppRoutes.historyTopic}?levelId=${level.id}'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SciencePracticeBook), findsOneWidget);

    await _answerAll(tester, allCorrect: true);
    await tester.tap(find.text('결과 보기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // 결과 화면이 뜬 시점: 저장이 끝났고, 입구 화면 상태도 이미 갱신됐다.
    expect(find.byType(HistoryStageResult), findsOneWidget);
    final store = LessonMasteryStore(prefs);
    expect(
      store.bestStars(
        LessonTrack.history,
        lessonChapterKey(LessonTrack.history, level.id),
        LessonStage.practice,
      ),
      3,
    );
    expect(observer.count, greaterThan(0), reason: '저장 뒤 store provider가 무효화돼야 한다');

    // 돌아와도 그대로 3개.
    await tester.tap(find.byKey(const ValueKey('history-result-list')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HistoryStageResult), findsNothing);
    expect(find.byType(HistoryTrainingScreen), findsOneWidget);
    expect(_earnedStars(tester, level.id), 3);
  });

  testWidgets('나중에 덜 맞아도 최고 별은 유지되고 입구 화면은 그대로다', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final level = _practiceLevel();
    final zone = HistoryForest.zones.firstWhere((z) => z.levels.contains(level));
    final tree = HistoryTree.values.firstWhere((t) => t.zoneIds.contains(zone.id));
    final era = historyMapEraOfZone(zone.id)!;
    final key = lessonChapterKey(LessonTrack.history, level.id);

    SharedPreferences.setMockInitialValues({
      'history_tester_unlock': true,
      'lesson_best_stars_v1': '{"history|$key|practice":3}',
    });
    final prefs = await SharedPreferences.getInstance();
    final observer = _StoreInvalidations();
    final router = GoRouter(
      initialLocation: AppRoutes.historyTraining,
      routes: [
        GoRoute(
          path: AppRoutes.historyTraining,
          builder: (context, state) => const HistoryTrainingScreen(),
          routes: [
            GoRoute(
              path: 'topic',
              builder: (context, state) => HistoryTopicScreen(
                key: ValueKey(state.uri.queryParameters['levelId']),
                levelId: state.uri.queryParameters['levelId']!,
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        observers: [observer],
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(ValueKey('history-tree-${tree.name}')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(ValueKey('history-era-${era.name}')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_earnedStars(tester, level.id), 3);

    unawaited(router.push('${AppRoutes.historyTopic}?levelId=${level.id}'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await _answerAll(tester, allCorrect: false);
    await tester.tap(find.text('결과 보기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(HistoryStageResult), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('history-result-list')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HistoryTrainingScreen), findsOneWidget);
    expect(_earnedStars(tester, level.id), 3);
  });
}