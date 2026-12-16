// 고등 선택과학 v2 · 학습 자유이용권: 1단원 맛보기 · 2단원부터 잠금 · 단원 구매 · 과목 전단원(1단원 할인 · 기구매 공제).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_home_screen.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_progress.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_subjects.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'high_sci_v2_test_helpers.dart';

Future<SharedPreferences> _pump(WidgetTester tester, Map<String, Object> values, {int subject = 0}) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1280, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      highSciV2ProgressProvider.overrideWithValue(HighSciV2ProgressStore(prefs: prefs)),
    ],
    child: PilotApp(home: HighSciV2HomeScreen(initialSubject: subject)),
  ));
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  setUpAll(loadHighSciV2Fonts);
  final physics = highSciV2Subjects.firstWhere((s) => s.id == 'physics1');
  final pass = LearningPassSubjects.highScienceV2(physics);

  test('5과목 모두 카탈로그에 등록: 과목마다 6단원 · 단원 100 · 전단원 500(1단원 할인)', () {
    final ids = LearningPassSubjects.all().map((s) => s.id).toList();
    for (final s in highSciV2Subjects) {
      expect(ids, contains('high_sci_v2.${s.id}'));
      final p = LearningPassSubjects.highScienceV2(s);
      expect(p.unitCount, 6);
      expect(p.unitPrice, 100);
      expect(p.fullPassListPrice, 500);
    }
    expect(ids.toSet().length, ids.length, reason: '과목 id 중복 금지');
    expect(pass.isFreeUnit('물리1-01'), isTrue);
    expect(pass.isFreeUnit('물리1-02'), isFalse);
  });

  testWidgets('1단원은 바로 열리고 2단원은 잠금 표시 → 구매 창 → 단원 구매 후 단원 지도', (tester) async {
    final prefs = await _pump(tester, {StorageKeys.blueStars: 500});
    expect(find.byKey(const ValueKey('hsciLock_물리1-01')), findsNothing);
    expect(find.byKey(const ValueKey('hsciLock_물리1-02')), findsOneWidget);
    expect(find.byKey(const ValueKey('hsciPass_physics1')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('hsciUnit_물리1-02')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('learningPassSheet')), findsOneWidget);
    expect(find.byType(UnitTreeMapScreen), findsNothing);
    await tester.tap(find.byKey(const ValueKey('lpBuyUnit')));
    await tester.pumpAndSettle();
    expect(find.byType(UnitTreeMapScreen), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 400);
    expect(LearningPassStore(prefs).boughtUnit(pass, '물리1-02'), isTrue);
  });

  testWidgets('단원 1개를 산 뒤 전단원은 500 − 100 = 400', (tester) async {
    final prefs = await _pump(tester, {
      StorageKeys.blueStars: 1000,
      StorageKeys.directContentUnlocksV1: [LearningPassIds.unit(pass.id, '물리1-03')],
    });
    expect(LearningPassStore(prefs).fullPassPrice(pass), 400);
    await tester.tap(find.byKey(const ValueKey('learningPassChip_high_sci_v2.physics1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('이미 산 1단원 공제 −100개'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lpBuyFull')));
    await tester.pumpAndSettle();
    expect(prefs.getInt(StorageKeys.blueStars), 600);
    expect(find.byKey(const ValueKey('hsciLock_물리1-06')), findsNothing);
  });

  testWidgets('역학과 에너지도 같은 규칙: 1단원 맛보기 · 2단원 잠금', (tester) async {
    await _pump(tester, {}, subject: 4);
    expect(find.byKey(const ValueKey('hsciLock_역학-01')), findsNothing);
    expect(find.byKey(const ValueKey('hsciLock_역학-02')), findsOneWidget);
    expect(find.byKey(const ValueKey('learningPassChip_high_sci_v2.mech')), findsOneWidget);
  });

  testWidgets('이미 진도가 있는 단원은 이용권 없이 계속 연다(베타 학생 보호)', (tester) async {
    await _pump(tester, {'high_sci_v2:물리1-04:done': 2});
    expect(find.byKey(const ValueKey('hsciLock_물리1-04')), findsNothing);
    expect(find.byKey(const ValueKey('hsciLock_물리1-05')), findsOneWidget);
  });
}
