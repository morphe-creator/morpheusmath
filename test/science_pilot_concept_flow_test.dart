import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/data/science_star_session_repository.dart';
import 'package:morpheusmath/features/science/presentation/science_topic_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 밀도 이론 노드(`P-FL-01-T`) 입장: 하늘별 3개 선소모, 개념 문제 결과 저장.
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
  String levelId, {
  Size size = const Size(780, 360),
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

/// 별이 반짝이는 배경이 계속 움직이므로 pumpAndSettle 대신 짧게 여러 번 넘긴다.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Finder _choice(int n) => find.byWidgetPredicate(
      (w) => w is Text && (w.data ?? '').startsWith('$n. '),
    );

void main() {
  tearDown(HomeworkPlaySession.clear);

  testWidgets('개념 노드 입장: 하늘별 3개를 미리 쓰고 세션을 연다', (tester) async {
    final prefs = await _prefs(stars: 10);
    await _pump(tester, prefs, 'P-FL-01-T');
    expect(tester.takeException(), isNull);
    expect(prefs.getInt(StorageKeys.blueStars), 7);
    final repo = ScienceStarSessionRepository(prefs);
    final s = repo.session('P-FL-01')!;
    expect(s.phase, ScienceStarPhase.concept);
    expect(s.conceptSpent, 3);
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(find.text('문제 풀기'), findsOneWidget); // 개념 쪽이 열렸다
  });

  testWidgets('개념 문제를 확인하면 첫 시도 결과가 저장된다', (tester) async {
    final prefs = await _prefs(stars: 10);
    await _pump(tester, prefs, 'P-FL-01-T');
    final repo = ScienceStarSessionRepository(prefs);
    // 1쪽의 이야기·요점을 넘겨 「문제 풀기」까지 간다.
    for (var i = 0; i < 12 && find.text('문제 풀기').evaluate().isEmpty; i++) {
      final next = find.text('다음');
      if (next.evaluate().isEmpty) break;
      await tester.tap(next.first);
      await _settle(tester);
    }
    await tester.tap(find.text('문제 풀기'));
    await _settle(tester);
    expect(find.text('개념 문제 1/2'), findsOneWidget);
    await tester.tap(_choice(1));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await _settle(tester);
    final saved = repo.conceptResults('P-FL-01');
    expect(saved.keys, ['P-FL-01-K-1']);
    // 같은 문제를 다시 보아도 첫 결과가 남는다.
    final first = saved['P-FL-01-K-1'];
    await repo.recordConcept('P-FL-01', 'P-FL-01-K-1', !first!);
    expect(repo.conceptResults('P-FL-01')['P-FL-01-K-1'], first);
    expect(prefs.getInt(StorageKeys.blueStars), 7);
  });

  testWidgets('다시 들어오면 더 쓰지 않는다(열린 세션 이어 가기)', (tester) async {
    final prefs = await _prefs(stars: 10);
    await _pump(tester, prefs, 'P-FL-01-T');
    expect(prefs.getInt(StorageKeys.blueStars), 7);
    await _pump(tester, prefs, 'P-FL-01-T');
    expect(prefs.getInt(StorageKeys.blueStars), 7);
  });

  testWidgets('하늘별이 3개 미만이면 들어가지 못하고 아무것도 쓰지 않는다', (tester) async {
    final prefs = await _prefs(stars: 2);
    await _pump(tester, prefs, 'P-FL-01-T');
    expect(find.byType(BlueStarDepletedPanel), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 2);
    expect(ScienceStarSessionRepository(prefs).session('P-FL-01'), isNull);
  });

  testWidgets('시범 밖 단원(압력)은 개념 노드에서 별을 쓰지 않는다', (tester) async {
    final prefs = await _prefs(stars: 10);
    await _pump(tester, prefs, 'P-FL-02-T');
    expect(tester.takeException(), isNull);
    expect(prefs.getInt(StorageKeys.blueStars), 10);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
    expect(ScienceConceptChecks.pilotTopicOf('P-FL-02-T'), isNull);
  });

  testWidgets('과제로 들어온 밀도 이론 노드는 지금까지처럼 별을 쓰지 않는다', (tester) async {
    HomeworkPlaySession.begin(assignmentId: 'a1', stageId: 'P-FL-01-T');
    final prefs = await _prefs(stars: 10);
    await _pump(tester, prefs, 'P-FL-01-T');
    expect(tester.takeException(), isNull);
    expect(prefs.getInt(StorageKeys.blueStars), 10);
    expect(prefs.containsKey(scienceStarSessionKey), isFalse);
  });
}
