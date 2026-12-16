// 학습 자유이용권 구매 → 단원/트리 열림 확인(2026-12-05): 중등 과학 새 학습소 노드 · 홈 🔒 갱신 · 초등 사회.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_home_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_progress.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_unit_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mid_sci_v2_test_helpers.dart';

void main() {
  setUpAll(loadMidSciV2Fonts);

  Future<SharedPreferences> pump(WidgetTester t, Widget home, {Map<String, Object> prefs = const {}, Future<void> Function(SharedPreferences)? seed}) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues(prefs);
    final sp = await SharedPreferences.getInstance();
    if (seed != null) await seed(sp);
    await t.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sp),
        midSciV2ProgressProvider.overrideWithValue(MidSciV2ProgressStore(prefs: sp)),
      ],
      child: MaterialApp(theme: ThemeData(fontFamily: 'K'), home: home),
    ));
    await t.pumpAndSettle();
    return sp;
  }

  final g1 = LearningPassSubjects.midScienceV2(1);

  testWidgets('작은 화면의 단원·전단원 구매 전에 배포 안내가 보인다', (t) async {
    final prefs = await pump(t, const Scaffold());
    t.view.physicalSize = const Size(320, 560);
    for (final focus in [null, sciUnitId(1)]) {
      await t.pumpWidget(
        ProviderScope(
          key: ValueKey(focus),
          child: MaterialApp(
            home: LearningPassSheet(subject: g1, prefs: prefs, focusUnitId: focus),
          ),
        ),
      );
      await t.pumpAndSettle();
      final notice = find.byKey(const ValueKey('learningPassDistributionNotice'));
      final buy = find.byKey(const ValueKey('lpBuyFull'));
      expect(notice, findsOneWidget);
      expect(buy.hitTestable(), findsOneWidget);
      expect(t.getRect(notice).bottom, lessThan(t.getRect(buy).top));
      if (focus != null) {
        expect(find.byKey(const ValueKey('lpBuyUnit')).hitTestable(), findsOneWidget);
      }
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('중1 과학 2번째 대단원 구매 → 그 단원 노드가 모두 열림(잠금 아이콘 없음)', (t) async {
    await pump(t, const MidSciV2UnitScreen(index: 1), seed: (sp) => LearningPassStore(sp).grantUnit(g1, sciUnitId(1)));
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    final n = 3;
    await t.ensureVisible(find.byKey(ValueKey('roadNode$n')));
    await t.pump();
    await t.tap(find.byKey(ValueKey('roadNode$n')));
    await t.pumpAndSettle();
    expect(find.byKey(ValueKey('roadNode$n')), findsNothing, reason: '노드 화면으로 들어갔다');
  });

  testWidgets('이용권이 없으면 뒤쪽 노드는 잠겨 있다(기존 동작 유지)', (t) async {
    await pump(t, const MidSciV2UnitScreen(index: 1));
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
  });

  testWidgets('중1 과학 전단원 구매 → 다른 대단원도 노드가 모두 열림', (t) async {
    await pump(t, const MidSciV2UnitScreen(index: 4), seed: (sp) => LearningPassStore(sp).grantFull(g1));
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
  });

  testWidgets('하늘별로 산 옛 구매 기록(같은 id)도 그대로 열린다', (t) async {
    await pump(t, const MidSciV2UnitScreen(index: 2), prefs: {
      StorageKeys.directContentUnlocksV1: [LearningPassIds.unit(g1.id, sciUnitId(2))],
    });
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
  });

  testWidgets('홈: 머리띠 → 단원 구매 → 그 카드의 🔒가 바로 사라진다(다시 들어가지 않아도)', (t) async {
    await pump(t, const MidSciV2HomeScreen(), prefs: {StorageKeys.redStars: 1000});
    final node = find.ancestor(
      of: find.byKey(const ValueKey('msci-map-node-1-0')),
      matching: find.byType(ElemSubunitNode),
    );
    expect(t.widget<ElemSubunitNode>(node).statusText, '이용권 필요');
    await t.tap(find.byKey(const ValueKey('msciPass1')));
    await t.pumpAndSettle();
    final buy = find.byKey(ValueKey('lpBuyUnit_${sciUnitId(1)}'));
    await t.ensureVisible(buy);
    await t.tap(buy);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('lpClose')));
    await t.pumpAndSettle();
    expect(t.widget<ElemSubunitNode>(node).statusText, isNot('이용권 필요'));
  });

  testWidgets('다른 과목(초3 사회): 단원 구매 · 전단원 구매 뒤 ensureLearningPassUnit 이 바로 통과', (t) async {
    final s = LearningPassSubjects.elemSocial(3);
    SharedPreferences.setMockInitialValues({StorageKeys.redStars: 1000});
    final sp = await SharedPreferences.getInstance();
    final results = <bool>[];
    await t.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      child: MaterialApp(home: Scaffold(body: Builder(builder: (c) => Column(children: [
        TextButton(onPressed: () async => results.add(await ensureLearningPassUnit(c, subject: s, unitId: s.unitIds[1])), child: const Text('둘째')),
        TextButton(onPressed: () async => results.add(await ensureLearningPassUnit(c, subject: s, unitId: s.unitIds[3])), child: const Text('넷째')),
      ])))),
    ));
    await t.tap(find.text('둘째'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('lpBuyUnit')));
    await t.pumpAndSettle();
    expect(results, [true]);
    expect(sp.getInt(StorageKeys.redStars), 850);
    await LearningPassStore(sp).grantFull(s);
    await t.tap(find.text('넷째'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('learningPassSheet')), findsNothing);
    expect(results, [true, true]);
  });
}