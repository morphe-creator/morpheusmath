// 고등 사회학습소 v2 · 학습 자유이용권: 1단원 맛보기 · 2단원부터 잠금 · 단원 구매 · 과목 전단원(1단원 할인 · 기구매 공제).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_home_screen.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_progress.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_tracks.dart';
import 'package:morpheusmath/features/social/high_v2/template/template.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'high_social_v2_test_helpers.dart';

Future<SharedPreferences> _pump(WidgetTester tester, Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1280, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      highSocV2ProgressProvider.overrideWithValue(HighSocV2ProgressStore(prefs: prefs)),
    ],
    child: const PilotApp(home: HighSocV2HomeScreen()),
  ));
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  final tongsa = highSocV2Subjects.firstWhere((s) => s.id == 'tongsa');
  final pass = LearningPassSubjects.highSocialV2(tongsa);

  test('통합사회 10단원: 단원 100 · 전단원 900(1단원 할인)', () {
    expect(pass.unitCount, 10);
    expect(pass.unitPrice, 100);
    expect(pass.fullPassListPrice, 900);
    expect(pass.isFreeUnit('통사1-01'), isTrue);
    expect(pass.isFreeUnit('통사1-02'), isFalse);
  });

  testWidgets('1단원은 바로 열리고 2단원은 잠금 표시 → 구매 창 → 단원 구매 후 단원 지도', (tester) async {
    final prefs = await _pump(tester, {StorageKeys.blueStars: 500});
    expect(find.byKey(const ValueKey('hsv2Lock_통사1-01')), findsNothing);
    expect(find.byKey(const ValueKey('hsv2Lock_통사1-02')), findsOneWidget);
    expect(find.byKey(const ValueKey('hsv2Pass_tongsa')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('hsv2Unit_통사1-02')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('learningPassSheet')), findsOneWidget);
    expect(find.byType(UnitTreeMapScreen), findsNothing);
    await tester.tap(find.byKey(const ValueKey('lpBuyUnit')));
    await tester.pumpAndSettle();
    expect(find.byType(UnitTreeMapScreen), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 400);
    expect(LearningPassStore(prefs).boughtUnit(pass, '통사1-02'), isTrue);
  });

  testWidgets('단원 1개를 산 뒤 전단원은 900 − 100 = 800', (tester) async {
    final prefs = await _pump(tester, {
      StorageKeys.blueStars: 1000,
      StorageKeys.directContentUnlocksV1: [LearningPassIds.unit(pass.id, '통사1-03')],
    });
    expect(LearningPassStore(prefs).fullPassPrice(pass), 800);
    await tester.tap(find.byKey(const ValueKey('learningPassChip_high_soc_v2.tongsa')));
    await tester.pumpAndSettle();
    expect(find.textContaining('이미 산 1단원 공제 −100개'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lpBuyFull')));
    await tester.pumpAndSettle();
    expect(prefs.getInt(StorageKeys.blueStars), 200);
    expect(find.byKey(const ValueKey('hsv2Lock_통사1-10')), findsNothing);
  });

  testWidgets('이미 진도가 있는 단원은 이용권 없이 계속 연다(베타 학생 보호)', (tester) async {
    await _pump(tester, {'high_soc_v2:통사1-04:done': 2});
    expect(find.byKey(const ValueKey('hsv2Lock_통사1-04')), findsNothing);
    expect(find.byKey(const ValueKey('hsv2Lock_통사1-05')), findsOneWidget);
  });
}
