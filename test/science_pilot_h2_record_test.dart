import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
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

  testWidgets('H2: 파일럿 연습을 끝내면 지도 별·학교 기록에는 개념+연습 합산 점수만 남는다', (tester) async {
    final ids = ScienceConceptChecks.idsOfTopic(_topic);
    // 개념 문제를 모두 틀린 상태에서 연습을 모두 맞힌다 → 연습 단독이면 100점, 합산이면 훨씬 낮다.
    final prefs = await _prefs(_seed(stars: 7, conceptWrong: ids.length));
    await _pump(tester, prefs, 'P-FL-01-P');
    final practiceTotal = _book(tester).items.length;
    await _solveAll(tester);
    await tester.tap(find.text('결과 보기'));
    await _settle(tester);
    final combined = (practiceTotal * 100 / (practiceTotal + ids.length)).round();
    expect(combined, lessThan(100));
    final best = ScienceScoreRepository(prefs).bestFor('P-FL-01-P')!;
    expect(best.percent, combined, reason: '지도 별(연습 노드 기록)은 합산 점수');
    final school = SchoolRecordRepository(prefs).summary('science');
    final rec = school.recentLevels.where((e) => e.levelId == 'P-FL-01-P').toList();
    expect(rec.length, 1);
    expect(rec.single.score, combined, reason: '학교 기록은 연습 단독(100)이 아니라 합산 점수');
    expect(tester.takeException(), isNull);
  });
}
