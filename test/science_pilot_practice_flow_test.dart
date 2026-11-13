import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/data/science_star_session_repository.dart';
import 'package:morpheusmath/features/science/presentation/science_topic_screen.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _topic = 'P-FL-01';

/// 개념 단계가 열려 있고 개념 문제 [wrong]개를 틀린 상태를 저장해 둔다.
Map<String, Object> _seed({
  required int stars,
  int? conceptWrong,
  String phase = 'concept',
  int cs = 3,
  int ps = 0,
}) {
  final ids = ScienceConceptChecks.idsOfTopic(_topic);
  return {
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.blueStars: stars,
    StorageKeys.soundEffectsEnabled: false,
    if (conceptWrong != null) ...{
      scienceStarSessionKey: jsonEncode({
        _topic: {'phase': phase, 'cs': cs, 'ps': ps, 't': 1, 'paid': true},
      }),
      scienceConceptChecksKey: jsonEncode({
        _topic: {
          'r': {
            for (var i = 0; i < ids.length; i++) ids[i]: i < conceptWrong ? 0 : 1,
          },
          't': 1,
        },
      }),
    },
  };
}

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
  // 중1 콘텐츠(asset)는 비동기로 읽으므로, 로딩 표시가 남아 있으면 실제 시간을 조금 주고 다시 넘긴다.
  for (var i = 0;
      i < 40 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
      i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _pump(
  WidgetTester tester,
  SharedPreferences prefs,
  String levelId, {
  Size size = const Size(780, 420),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: ScienceTopicScreen(levelId: levelId)),
    ),
  );
  await _settle(tester);
}

SciencePracticeBook _book(WidgetTester tester) =>
    tester.widget<SciencePracticeBook>(find.byType(SciencePracticeBook));

Finder _choiceText(int index, String text) => find.byWidgetPredicate(
      (w) =>
          w is Text &&
          (w.data == '${index + 1}. $text' || w.data == text),
    );

/// 지금 보이는 문제에 답하고 확인까지 누른다. [correct]가 false면 틀린 보기를 고른다.
Future<void> _answer(WidgetTester tester, {required bool correct}) async {
  final book = _book(tester);
  final item = book.items[book.itemIndex];
  final pick = correct
      ? item.correctIndex
      : (item.correctIndex + 1) % item.choices.length;
  await tester.ensureVisible(_choiceText(pick, item.choices[pick]).first);
  await tester.tap(_choiceText(pick, item.choices[pick]).first);
  await tester.pump();
  await tester.tap(find.text('확인'));
  await _settle(tester);
}

/// 연습 전체를 푼다. [wrongAt]에 든 번호(0부터)는 틀린다.
Future<void> _solveAll(WidgetTester tester, {Set<int> wrongAt = const {}}) async {
  final total = _book(tester).items.length;
  for (var i = 0; i < total; i++) {
    await _answer(tester, correct: !wrongAt.contains(i));
    if (i < total - 1) {
      await tester.tap(find.text('다음 문제'));
      await _settle(tester);
    }
  }
}

void main() {
  tearDown(HomeworkPlaySession.clear);

  testWidgets('3별: 개념 3 + 연습 1을 모두 돌려받고 결과 화면에 반영한다', (tester) async {
    final prefs = await _prefs(_seed(stars: 7, conceptWrong: 0));
    await _pump(tester, prefs, 'P-FL-01-P');
    expect(prefs.getInt(StorageKeys.blueStars), 6); // 연습 1개 선소모
    expect(find.text('결과 보기'), findsNothing);
    await _solveAll(tester, wrongAt: {3});
    expect(find.text('결과 보기'), findsOneWidget);
    expect(find.text('다음 단원'), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 10); // 4개 환급
    await tester.tap(find.text('결과 보기'));
    await _settle(tester);
    expect(find.text('별 3개'), findsOneWidget); // 35/36 = 97%
    expect(find.text('정답 35/36 · 97%'), findsOneWidget);
    expect(find.text('틀린 1개 (개념 0 · 연습 1)'), findsOneWidget);
    expect(find.textContaining('4개를 모두 돌려받았다'), findsOneWidget);
    expect(find.text('오답 다시 풀기'), findsOneWidget);
    final session = ScienceStarSessionRepository(prefs).session(_topic)!;
    expect(session.isSettled, isTrue);
    expect(session.refundPaid, isTrue);
    // 합산 점수가 연습 노드의 기록으로 남는다.
    final best = ScienceScoreRepository(prefs).bestFor('P-FL-01-P')!;
    expect(best.percent, 97);
    expect(tester.takeException(), isNull);
  });

  testWidgets('2별: 소모 4개를 그대로 두고 개념/연습 틀린 개수를 보여 준다', (tester) async {
    final prefs = await _prefs(_seed(stars: 7, conceptWrong: 2));
    await _pump(tester, prefs, 'P-FL-01-P');
    expect(prefs.getInt(StorageKeys.blueStars), 6);
    await _solveAll(tester, wrongAt: {0, 5}); // 개념 2 + 연습 2 = 4개 → 32/36 = 89%
    await tester.tap(find.text('결과 보기'));
    await _settle(tester);
    expect(find.text('별 2개'), findsOneWidget);
    expect(find.text('틀린 4개 (개념 2 · 연습 2)'), findsOneWidget);
    expect(find.textContaining('4개는 돌려받지 못했다'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 6);
    expect(tester.takeException(), isNull);
  });

  testWidgets('오답 다시 풀기: 틀린 개념→연습 순으로 다시 풀고 별·기록·소모는 그대로다', (tester) async {
    final prefs = await _prefs(_seed(stars: 7, conceptWrong: 2));
    await _pump(tester, prefs, 'P-FL-01-P');
    await _solveAll(tester, wrongAt: {0, 5}); // 개념 2 + 연습 2 → 2별
    await tester.tap(find.text('결과 보기'));
    await _settle(tester);
    expect(find.text('별 2개'), findsOneWidget);
    final before = {
      for (final key in [
        scienceStarSessionKey,
        scienceConceptChecksKey,
        StorageKeys.scienceBestScores,
        StorageKeys.blueStars,
      ])
        key: prefs.get(key),
    };

    await tester.tap(find.text('오답 다시 풀기'));
    await _settle(tester);
    var book = _book(tester);
    expect(book.items.length, 4);
    expect(
      book.items.map((i) => i.id).take(2).toList(),
      ['P-FL-01-K-1', 'P-FL-01-K-2'],
    );
    expect(book.items.skip(2).every((i) => i.id.startsWith('P-FL-01-P-')), isTrue);
    expect(find.textContaining('오답 다시 풀기 ·'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await _answer(tester, correct: i != 3); // 마지막 한 문제는 다시 틀린다
      if (i < 3) {
        await tester.tap(find.text('다음 문제'));
        await _settle(tester);
      }
    }
    await tester.tap(find.text('결과 보기'));
    await _settle(tester);
    expect(find.textContaining('오답 다시 풀기 결과 3/4'), findsOneWidget);
    expect(find.text('별 2개'), findsOneWidget); // 별은 그대로
    expect(find.text('틀린 4개 (개념 2 · 연습 2)'), findsOneWidget);
    for (final entry in before.entries) {
      expect(prefs.get(entry.key), entry.value, reason: entry.key);
    }
    expect(prefs.getInt(StorageKeys.blueStars), 6);

    // 한 번 더 다시 풀 수 있고, 이때도 아무것도 바뀌지 않는다.
    await tester.tap(find.text('오답 다시 풀기'));
    await _settle(tester);
    expect(_book(tester).items.length, 4);
    for (final entry in before.entries) {
      expect(prefs.get(entry.key), entry.value, reason: entry.key);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('0별: 소모 유지, 개념 기록이 없으면 개념을 모두 틀린 것으로 센다', (tester) async {
    // 개념 단계는 열렸지만 결과가 한 개도 없는 경우.
    final values = _seed(stars: 7, conceptWrong: 0);
    values.remove(scienceConceptChecksKey);
    final prefs = await _prefs(values);
    await _pump(tester, prefs, 'P-FL-01-P');
    await _solveAll(tester);
    await tester.tap(find.text('결과 보기'));
    await _settle(tester);
    expect(find.text('별 0개'), findsOneWidget); // 23/36 = 64%
    expect(find.text('틀린 13개 (개념 13 · 연습 0)'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 6);
  });

  testWidgets('개념 없이 연습만: 1개 선소모, 3별이면 1개 환급', (tester) async {
    final prefs = await _prefs(_seed(stars: 5));
    await _pump(tester, prefs, 'P-FL-01-P');
    expect(prefs.getInt(StorageKeys.blueStars), 4);
    await _solveAll(tester, wrongAt: {1});
    expect(prefs.getInt(StorageKeys.blueStars), 5);
    await tester.tap(find.text('결과 보기'));
    await _settle(tester);
    expect(find.text('별 3개'), findsOneWidget);
    expect(find.text('개념 문제'), findsNothing);
    expect(find.textContaining('1개를 모두 돌려받았다'), findsOneWidget);
  });

  testWidgets('이전으로 돌아가 다시 답해도 첫 시도 결과가 남는다', (tester) async {
    final prefs = await _prefs(_seed(stars: 5));
    await _pump(tester, prefs, 'P-FL-01-P');
    await _answer(tester, correct: false); // 1번 틀림
    await tester.tap(find.text('다음 문제'));
    await _settle(tester);
    await _answer(tester, correct: true); // 2번 맞음
    await tester.tap(find.text('이전'));
    await _settle(tester);
    await _answer(tester, correct: true); // 1번을 다시 맞게 답함(기록은 그대로)
    await tester.tap(find.text('다음 문제'));
    await _settle(tester);
    await _answer(tester, correct: true); // 2번을 다시 답함
    await tester.tap(find.text('다음 문제'));
    await _settle(tester);
    final total = _book(tester).items.length;
    for (var i = 2; i < total; i++) {
      await _answer(tester, correct: true);
      if (i < total - 1) {
        await tester.tap(find.text('다음 문제'));
        await _settle(tester);
      }
    }
    await tester.tap(find.text('결과 보기'));
    await _settle(tester);
    expect(find.text('틀린 1개 (연습 1)'), findsOneWidget);
  });

  testWidgets('연습을 끝내지 않고 나갔다 다시 들어오면 소모는 확정되고 새로 1개를 쓴다', (tester) async {
    final prefs = await _prefs(_seed(stars: 7, conceptWrong: 0));
    await _pump(tester, prefs, 'P-FL-01-P');
    await _answer(tester, correct: true);
    expect(prefs.getInt(StorageKeys.blueStars), 6);
    await _pump(tester, prefs, 'P-FL-01-P'); // 다시 들어옴(앞 세션은 정산 없이 끝남)
    expect(prefs.getInt(StorageKeys.blueStars), 5);
    final s = ScienceStarSessionRepository(prefs).session(_topic)!;
    expect(s.phase, ScienceStarPhase.practice);
    expect(s.conceptSpent, 0);
    expect(s.practiceSpent, 1);
    expect(ScienceStarSessionRepository(prefs).conceptResults(_topic), isEmpty);
  });

  testWidgets('정산 뒤 같은 화면을 다시 열어도 두 번 환급하지 않는다', (tester) async {
    final prefs = await _prefs(_seed(stars: 7, conceptWrong: 0));
    await _pump(tester, prefs, 'P-FL-01-P');
    await _solveAll(tester);
    expect(prefs.getInt(StorageKeys.blueStars), 10);
    await _pump(tester, prefs, 'P-FL-01-P');
    // 새 입장: 연습 1개를 새로 쓴다. 이전 환급이 또 들어가지는 않는다.
    expect(prefs.getInt(StorageKeys.blueStars), 9);
  });

  testWidgets('별이 없으면 연습에 들어가지 못한다', (tester) async {
    final prefs = await _prefs(_seed(stars: 0));
    await _pump(tester, prefs, 'P-FL-01-P');
    expect(find.byType(SciencePracticeBook), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
    expect(ScienceStarSessionRepository(prefs).session(_topic), isNull);
  });

  testWidgets('과제로 들어온 밀도 연습은 지금 흐름 그대로(1개 선소모, 결과 보기 없음)', (tester) async {
    HomeworkPlaySession.begin(assignmentId: 'a1', stageId: 'P-FL-01-P');
    final prefs = await _prefs(_seed(stars: 5));
    await _pump(tester, prefs, 'P-FL-01-P');
    expect(prefs.getInt(StorageKeys.blueStars), 4);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
    await _solveAll(tester);
    expect(find.text('결과 보기'), findsNothing);
    expect(find.text('목록으로'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 5); // 기존 A/S 환급
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
  });

  testWidgets('시범 밖 단원(압력) 연습은 지금 흐름 그대로다', (tester) async {
    final prefs = await _prefs(_seed(stars: 5));
    await _pump(tester, prefs, 'P-FL-02-P');
    expect(prefs.getInt(StorageKeys.blueStars), 4);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
    expect(find.text('결과 보기'), findsNothing);
  });
}
