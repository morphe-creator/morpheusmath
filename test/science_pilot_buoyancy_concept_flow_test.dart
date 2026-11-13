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
import 'package:shared_preferences/shared_preferences.dart';

/// 부력(P-FL-03) 이론 노드: 중1 JSON으로 옮겨 가 개념 문제(「문제 풀기」)가 없으므로
/// 하늘별 3개 선소모·세션을 열지 않는다. 시범 개념 흐름은 밀도(P-FL-01)가 맡는다
/// (`science_pilot_concept_flow_test`).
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

  testWidgets('부력 이론 노드 입장: 별을 쓰지 않고 세션도 열지 않으며 개념 문제 단계가 없다', (tester) async {
    final prefs = await _prefs(stars: 10);
    await _pump(tester, prefs, 'P-FL-03-T');
    expect(tester.takeException(), isNull);
    expect(prefs.getInt(StorageKeys.blueStars), 10);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
    expect(ScienceStarSessionRepository(prefs).session('P-FL-03'), isNull);
    expect(find.text('문제 풀기'), findsNothing);
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
  });

  testWidgets('다시 들어와도 별을 쓰지 않는다', (tester) async {
    final prefs = await _prefs(stars: 10);
    await _pump(tester, prefs, 'P-FL-03-T');
    await _pump(tester, prefs, 'P-FL-03-T');
    expect(prefs.getInt(StorageKeys.blueStars), 10);
  });

  testWidgets('하늘별이 2개여도 부력 이론 노드는 막히지 않는다', (tester) async {
    final prefs = await _prefs(stars: 2);
    await _pump(tester, prefs, 'P-FL-03-T');
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 2);
  });

  testWidgets('시범 밖 단원(압력)도 개념 노드에서 별을 쓰지 않는다', (tester) async {
    final prefs = await _prefs(stars: 10);
    await _pump(tester, prefs, 'P-FL-02-T');
    expect(tester.takeException(), isNull);
    expect(prefs.getInt(StorageKeys.blueStars), 10);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
    expect(ScienceConceptChecks.pilotTopicOf('P-FL-02-T'), isNull);
  });

  testWidgets('과제로 들어온 부력 이론 노드도 별을 쓰지 않는다', (tester) async {
    HomeworkPlaySession.begin(assignmentId: 'a1', stageId: 'P-FL-03-T');
    final prefs = await _prefs(stars: 10);
    await _pump(tester, prefs, 'P-FL-03-T');
    expect(tester.takeException(), isNull);
    expect(prefs.getInt(StorageKeys.blueStars), 10);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
  });
}
