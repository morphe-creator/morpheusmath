import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/data/science_star_session_repository.dart';
import 'package:morpheusmath/features/science/presentation/science_topic_screen.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 부력(P-FL-03) 연습 노드: 중1 JSON으로 옮겨 가 시범 별 흐름(개념+연습 합산 정산)에서 빠졌다.
/// 지금은 압력(P-FL-02)과 같은 일반 흐름(1개 선소모, 정답률이 높으면 환급, 결과 보기 없음).
/// 개념+연습 합산 정산은 밀도(P-FL-01)가 `science_pilot_practice_flow_test`에서 확인한다.
Future<SharedPreferences> _prefs({int stars = 10}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.blueStars: stars,
    StorageKeys.soundEffectsEnabled: false,
  });
  return SharedPreferences.getInstance();
}

Future<void> _pump(
  WidgetTester tester,
  SharedPreferences prefs,
  String levelId,
) async {
  tester.view.physicalSize = const Size(780, 420);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // 중1 콘텐츠(asset)는 실제 비동기로 읽으므로 화면을 띄우기 전에 미리 읽어 둔다.
  await tester.runAsync(() => ScienceMiddle1Json.loadForLevel(levelId));
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: ScienceTopicScreen(levelId: levelId)),
    ),
  );
  // 별이 반짝이는 배경이 계속 움직이므로 pumpAndSettle 대신 짧게 여러 번 넘긴다.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
  // 별을 쓰는 저장소 호출은 실제 시간이 필요하므로, 로딩 표시가 사라질 때까지 조금 기다린다.
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 120));
    if (i >= 3 && find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

SciencePracticeBook _book(WidgetTester tester) =>
    tester.widget<SciencePracticeBook>(find.byType(SciencePracticeBook));

Finder _choiceText(int index, String text) => find.byWidgetPredicate(
  (w) => w is Text && (w.data == '${index + 1}. $text' || w.data == text),
);

/// 지금 보이는 문제에 답하고 확인까지 누른다.
Future<void> _answerCorrect(WidgetTester tester) async {
  final book = _book(tester);
  final item = book.items[book.itemIndex];
  final pick = item.correctIndex;
  await tester.ensureVisible(_choiceText(pick, item.choices[pick]).first);
  await tester.tap(_choiceText(pick, item.choices[pick]).first);
  await tester.pump();
  await tester.tap(find.text('확인'));
  await _settle(tester);
}

Future<void> _solveAllCorrect(WidgetTester tester) async {
  final total = _book(tester).items.length;
  for (var i = 0; i < total; i++) {
    await _answerCorrect(tester);
    if (i < total - 1) {
      await tester.tap(find.text('다음 문제'));
      await _settle(tester);
    }
  }
}

void main() {
  tearDown(HomeworkPlaySession.clear);

  testWidgets('부력 연습: 1개 선소모, 시범 세션 없음, 결과 보기 없음', (tester) async {
    final prefs = await _prefs(stars: 5);
    await _pump(tester, prefs, 'P-FL-03-P');
    expect(tester.takeException(), isNull);
    expect(prefs.getInt(StorageKeys.blueStars), 4);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
    expect(find.text('결과 보기'), findsNothing);
  });

  testWidgets('부력 연습을 모두 맞히면 일반 흐름대로 선소모 1개를 돌려받는다', (tester) async {
    final prefs = await _prefs(stars: 5);
    await _pump(tester, prefs, 'P-FL-03-P');
    await _solveAllCorrect(tester);
    expect(find.text('결과 보기'), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 5);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
  });

  testWidgets('별이 없으면 연습에 들어가지 못한다', (tester) async {
    final prefs = await _prefs(stars: 0);
    await _pump(tester, prefs, 'P-FL-03-P');
    expect(find.byType(BlueStarDepletedPanel), findsOneWidget);
    expect(find.byType(SciencePracticeBook), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
    expect(ScienceStarSessionRepository(prefs).session('P-FL-03'), isNull);
  });

  testWidgets('과제로 들어온 부력 연습은 지금 흐름 그대로(1개 선소모, 결과 보기 없음)', (tester) async {
    HomeworkPlaySession.begin(assignmentId: 'a1', stageId: 'P-FL-03-P');
    final prefs = await _prefs(stars: 5);
    await _pump(tester, prefs, 'P-FL-03-P');
    expect(prefs.getInt(StorageKeys.blueStars), 4);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
    expect(find.text('결과 보기'), findsNothing);
  });

  testWidgets('시범 밖 단원(압력) 연습도 같은 일반 흐름이다', (tester) async {
    final prefs = await _prefs(stars: 5);
    await _pump(tester, prefs, 'P-FL-02-P');
    expect(prefs.getInt(StorageKeys.blueStars), 4);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
    expect(find.text('결과 보기'), findsNothing);
  });
}
