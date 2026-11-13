import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/data/science_star_session_repository.dart';
import 'package:morpheusmath/features/science/presentation/science_topic_screen.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 부력(P-FL-03)은 중1 JSON으로 옮겨 가 개념 문제(-K-)가 없어졌다. 그래서 시범 별 흐름
/// (개념 3개 선소모·광고로 채워 입장)에서 빠졌다. 광고로 채워 입장하는 시범 흐름은
/// 밀도(P-FL-01)에서 `science_pilot_ad_flow_test`가 확인한다.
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

void main() {
  tearDown(HomeworkPlaySession.clear);

  test('부력은 더 이상 시범 별 흐름(개념 선소모) 단원이 아니다', () {
    expect(ScienceMiddle1Json.isMiddle1Level('P-FL-03-T'), isTrue);
    expect(
      ScienceConceptChecks.idsOfTopic('P-FL-03'),
      isNotEmpty,
    ); // 옛 등록부는 그대로
  });

  testWidgets('부력 이론 노드: 하늘별이 0개여도 부족 안내·광고 없이 열리고 아무것도 쓰지 않는다', (
    tester,
  ) async {
    final prefs = await _prefs(stars: 0);
    await _pump(tester, prefs, 'P-FL-03-T');
    expect(tester.takeException(), isNull);
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(find.text('광고보기'), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
    expect(ScienceStarSessionRepository(prefs).session('P-FL-03'), isNull);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
  });

  testWidgets('부력 연습 노드: 하늘별이 있으면 일반 흐름대로 1개만 쓰고 시범 세션은 없다', (tester) async {
    final prefs = await _prefs(stars: 5);
    await _pump(tester, prefs, 'P-FL-03-P');
    expect(tester.takeException(), isNull);
    expect(find.byType(SciencePracticeBook), findsOneWidget);
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 4);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
  });

  testWidgets('부력 연습 노드: 하늘별이 0개면 일반 부족 화면이 나오고 연습은 열리지 않는다', (tester) async {
    final prefs = await _prefs(stars: 0);
    await _pump(tester, prefs, 'P-FL-03-P');
    expect(find.byType(BlueStarDepletedPanel), findsOneWidget);
    expect(find.byType(SciencePracticeBook), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
  });

  testWidgets('과제로 들어오면 부력 연습에서 별을 쓰지 않는 흐름도 그대로다', (tester) async {
    HomeworkPlaySession.begin(assignmentId: 'a1', stageId: 'P-FL-03-T');
    final prefs = await _prefs(stars: 0);
    await _pump(tester, prefs, 'P-FL-03-T');
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
  });
}
