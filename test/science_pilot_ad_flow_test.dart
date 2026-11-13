import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/science/data/science_star_ad_refill.dart';
import 'package:morpheusmath/features/science/data/science_star_session_repository.dart';
import 'package:morpheusmath/features/science/presentation/science_topic_screen.dart';
import 'package:morpheusmath/features/shop/data/shop_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 광고를 띄우는 대신 정해 둔 결과를 내는 가짜. 보상·교환은 실제 지갑(저장소)에 한다.
class _MockAds implements ScienceStarAdSource {
  _MockAds(this._ref, this.script);

  final Ref _ref;

  /// null이면 성공, 값이 있으면 그 이유로 실패.
  final List<AdRewardFailure?> script;
  int shown = 0;

  GamificationRepository get _g => _ref.read(gamificationRepositoryProvider);

  @override
  int get blueStars => _g.blueStars;
  @override
  int get redStars => _g.redStars;

  @override
  Future<AdRewardResult> watchAd() async {
    shown++;
    final next = script.isEmpty ? null : script.removeAt(0);
    if (next != null) return AdRewardResult(success: false, reason: next);
    await _g.addStars(
      StarKind.red,
      2,
      category: StarLedgerCategory.ad,
      labelKo: '광고 보상',
    );
    return AdRewardResult(
      success: true,
      starsGranted: 2,
      newBalance: _g.redStars,
    );
  }

  @override
  Future<bool> exchangeRedToBlue(int redAmount) => _g.exchangeRedToBlue(redAmount);
}

Future<SharedPreferences> _prefs({int blue = 2, int red = 0}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.blueStars: blue,
    StorageKeys.redStars: red,
    StorageKeys.soundEffectsEnabled: false,
  });
  return SharedPreferences.getInstance();
}

_MockAds? _ads;

Future<void> _pump(
  WidgetTester tester,
  SharedPreferences prefs,
  String levelId, {
  List<AdRewardFailure?> script = const [],
  Size size = const Size(780, 360),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  _ads = null;
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        scienceStarAdSourceProvider.overrideWith(
          (ref) => _ads = _MockAds(ref, List.of(script)),
        ),
      ],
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

Future<void> _tapAd(WidgetTester tester) async {
  await tester.tap(find.text('광고보기'));
  await _settle(tester);
}

void main() {
  tearDown(HomeworkPlaySession.clear);

  testWidgets('개념 노드: 하늘별 2개면 부족 안내와 광고보기가 나오고 아직 쓰지 않는다', (tester) async {
    final prefs = await _prefs(blue: 2);
    await _pump(tester, prefs, 'P-FL-01-T');
    expect(find.byType(BlueStarDepletedPanel), findsOneWidget);
    expect(find.text('광고보기'), findsOneWidget);
    expect(find.text('하늘 별이 부족해요'), findsOneWidget);
    expect(find.textContaining('하늘 별 3개가 필요해요'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 2);
    expect(ScienceStarSessionRepository(prefs).session('P-FL-01'), isNull);
    expect(_ads?.shown ?? 0, 0);
  });

  testWidgets('개념 노드: 광고 성공 → 바로 입장해 3개 선소모', (tester) async {
    final prefs = await _prefs(blue: 2);
    await _pump(tester, prefs, 'P-FL-01-T');
    await _tapAd(tester);
    expect(tester.takeException(), isNull);
    expect(_ads!.shown, 1);
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    // 하늘 2 + 교환 3 = 5 → 선소모 3 → 2
    expect(prefs.getInt(StorageKeys.blueStars), 2);
    expect(prefs.getInt(StorageKeys.redStars), 1);
    final s = ScienceStarSessionRepository(prefs).session('P-FL-01')!;
    expect(s.phase, ScienceStarPhase.concept);
    expect(s.conceptSpent, StarEconomy.conceptLessonCost);
    expect(find.text('문제 풀기'), findsOneWidget);
  });

  testWidgets('개념 노드: 하늘별 0개여도 광고 1번이면 입장(만능 1개 교환)', (tester) async {
    final prefs = await _prefs(blue: 0);
    await _pump(tester, prefs, 'P-FL-01-T');
    await _tapAd(tester);
    // 필요 3개 = 만능 1개 → 광고 1번이면 충분
    expect(_ads!.shown, 1);
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
    expect(
      ScienceStarSessionRepository(prefs).session('P-FL-01')!.conceptSpent,
      3,
    );
  });

  testWidgets('광고를 닫으면 입장하지 않고 하늘별은 그대로', (tester) async {
    final prefs = await _prefs(blue: 2);
    await _pump(
      tester,
      prefs,
      'P-FL-01-T',
      script: [AdRewardFailure.dismissedWithoutReward],
    );
    await _tapAd(tester);
    expect(find.byType(BlueStarDepletedPanel), findsOneWidget);
    expect(find.textContaining('받지 못했어요'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 2);
    expect(prefs.getInt(StorageKeys.redStars) ?? 0, 0);
    expect(ScienceStarSessionRepository(prefs).session('P-FL-01'), isNull);
    expect(find.text('문제 풀기'), findsNothing);
  });

  testWidgets('광고 실패면 안내하고 다시 시도할 수 있다', (tester) async {
    final prefs = await _prefs(blue: 1);
    await _pump(
      tester,
      prefs,
      'P-FL-01-T',
      script: [AdRewardFailure.adFailed, null],
    );
    await _tapAd(tester);
    expect(find.textContaining('불러오지 못했어요'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 1);
    expect(ScienceStarSessionRepository(prefs).session('P-FL-01'), isNull);
    // 다시 누르면 이번에는 성공
    await tester.pump(const Duration(seconds: 5));
    await _tapAd(tester);
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 1); // 1+3-3
    expect(
      ScienceStarSessionRepository(prefs).session('P-FL-01')!.conceptSpent,
      3,
    );
  });

  testWidgets('연습 노드: 하늘별 0개 → 광고 후 입장해 1개만 선소모', (tester) async {
    final prefs = await _prefs(blue: 0);
    await _pump(tester, prefs, 'P-FL-01-P');
    expect(find.byType(BlueStarDepletedPanel), findsOneWidget);
    expect(find.textContaining('하늘 별 1개가 필요해요'), findsOneWidget);
    await _tapAd(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    // 교환 3 → 선소모 1 → 2, 만능 1개 남음
    expect(prefs.getInt(StorageKeys.blueStars), 2);
    expect(prefs.getInt(StorageKeys.redStars), 1);
    final s = ScienceStarSessionRepository(prefs).session('P-FL-01')!;
    expect(s.practiceSpent, StarEconomy.lessonAttemptCost);
  });

  testWidgets('연습 노드: 광고를 닫으면 입장하지 않는다', (tester) async {
    final prefs = await _prefs(blue: 0);
    await _pump(
      tester,
      prefs,
      'P-FL-01-P',
      script: [AdRewardFailure.dismissedWithoutReward],
    );
    await _tapAd(tester);
    expect(find.byType(BlueStarDepletedPanel), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
    expect(ScienceStarSessionRepository(prefs).session('P-FL-01'), isNull);
  });

  testWidgets('광고보기가 아니라 만능별 교환으로 채워도 자동으로 입장한다', (tester) async {
    final prefs = await _prefs(blue: 2, red: 2);
    await _pump(tester, prefs, 'P-FL-01-T');
    expect(find.byType(BlueStarDepletedPanel), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ScienceTopicScreen)),
    );
    final ok = await tester.runAsync(
      () => container.read(gamificationRepositoryProvider).exchangeRedToBlue(1),
    );
    expect(ok, isTrue);
    container.invalidate(gamificationRepositoryProvider);
    await _settle(tester);
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 2); // 2+3-3
    expect(_ads?.shown ?? 0, 0);
    expect(
      ScienceStarSessionRepository(prefs).session('P-FL-01')!.conceptSpent,
      3,
    );
  });

  testWidgets('하늘별이 충분하면 광고 없이 지금까지처럼 입장한다', (tester) async {
    final prefs = await _prefs(blue: 10);
    await _pump(tester, prefs, 'P-FL-01-T');
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(find.text('광고보기'), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 7);
    expect(_ads?.shown ?? 0, 0);
  });

  testWidgets('과제로 들어오면 광고·선소모 모두 없다', (tester) async {
    HomeworkPlaySession.begin(assignmentId: 'a1', stageId: 'P-FL-01-T');
    final prefs = await _prefs(blue: 0);
    await _pump(tester, prefs, 'P-FL-01-T');
    expect(find.byType(BlueStarDepletedPanel), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
  });

  testWidgets('폭 400 이상 화면에서 쪽지 4개가 넘치지 않는다', (tester) async {
    for (final size in const [Size(412, 800), Size(640, 360), Size(780, 360)]) {
      final prefs = await _prefs(blue: 0);
      await _pump(tester, prefs, 'P-FL-01-T', size: size);
      expect(find.text('광고보기'), findsOneWidget, reason: '$size');
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });
}
