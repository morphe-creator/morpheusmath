// 중등 과학(새 23단원) 앱 연결: 학습소 홈 → 단원 → 노드 흐름 · 진도 저장 · 보상(별빛 파편 · 호롱의 구슬).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_home_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_progress.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_rewards.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_unit_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/flow.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_nodes.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/prereq_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/screens.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/shell.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart';

import 'mid_sci_v2_test_helpers.dart';

class _Wallet {
  final orbs = <String>[];
  final shards = <String>[];
  MidSciV2RewardHook hook() => MidSciV2RewardHook(
        earnOrb: (amount, {required reason, dedupeKey}) async {
          if (orbs.contains(dedupeKey)) return false;
          orbs.add(dedupeKey!);
          return true;
        },
        dropShard: ({required correct, required total, dedupeKey}) async {
          if (shards.contains(dedupeKey)) return 0;
          shards.add(dedupeKey!);
          return 1;
        },
      );
}

void main() {
  setUpAll(loadMidSciV2Fonts);

  Future<(_Wallet, SharedPreferences)> pumpApp(WidgetTester t, Widget home, {Map<String, Object> prefs = const {}}) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues(prefs);
    final sp = await SharedPreferences.getInstance();
    final w = _Wallet();
    await t.pumpWidget(ProviderScope(
      overrides: [
        midSciV2ProgressProvider.overrideWithValue(MidSciV2ProgressStore(prefs: sp)),
        midSciV2RewardHookProvider.overrideWithValue(w.hook()),
      ],
      child: MaterialApp(theme: ThemeData(fontFamily: 'K'), home: home),
    ));
    await t.pumpAndSettle();
    return (w, sp);
  }

  test('23단원 · 학년 범위 · id', () {
    expect(allUnits.length, 23);
    expect([for (final g in [1, 2, 3]) sciUnitsOfGrade(g).length], [7, 8, 8]);
    expect(sciUnitIndexOf(sciUnitId(22)), 22);
    expect(sciUnitIndexOf('mid_sci_g1_u01'), isNull, reason: '기존 중등 과학 id와 섞이지 않는다');
    expect(MidSciV2Keys.owns('mid_sci_v2_u05:done'), isTrue);
    expect(MidSciV2Keys.owns('mid_sci_g1_u01:concept'), isFalse);
  });

  testWidgets('홈: 중1 7 · 중2 8 · 중3 8 카드, 이전 학습소 버튼', (t) async {
    await pumpApp(t, MidSciV2HomeScreen(legacyHomeBuilder: (_) => const Scaffold(body: Text('구 학습소'))));
    expect(find.byKey(const ValueKey('msciUnit0')), findsOneWidget);
    final lastFirstGrade = find.byKey(const ValueKey('msciUnit6'));
    await t.scrollUntilVisible(
      lastFirstGrade,
      280,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('msciGrid1')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(lastFirstGrade, findsOneWidget);
    await t.tap(find.byKey(const ValueKey('msciTab3')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('msciUnit15')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('msciLegacy')));
    await t.pumpAndSettle();
    expect(find.text('구 학습소'), findsOneWidget);
  });

  testWidgets('대단원 오른쪽 첫 노드에서 단원 지도 없이 바로 학습하고 진도를 저장한다', (t) async {
    final (_, prefs) = await pumpApp(t, const MidSciV2HomeScreen());
    final first = find.byKey(const ValueKey('msci-map-node-0-0'));
    final next = find.byKey(const ValueKey('msci-map-node-0-1'));
    expect(find.text('학습 지도'), findsNothing);
    expect(first, findsOneWidget);
    expect(next, findsOneWidget);
    expect(t.getTopLeft(first).dx, greaterThan(t.getTopLeft(find.byKey(const ValueKey('msciUnit0'))).dx));
    await t.tap(first);
    await t.pumpAndSettle();
    final prereq = find.byType(MidSciPrereqScreen);
    if (prereq.evaluate().isNotEmpty) {
      t.widget<MidSciPrereqScreen>(prereq).onStart();
      await t.pumpAndSettle();
    }
    expect(find.byType(UnitRoadmapScreen), findsNothing);
    final concept = find.byType(MathConceptNodeScreen);
    final content = concept.evaluate().isEmpty ? find.byType(ConceptStudyScreen) : concept;
    expect(content, findsOneWidget);
    UnitFlowScope.maybeOf(t.element(content))!.onComplete();
    await t.pumpAndSettle();
    expect(prefs.getInt(MidSciV2Keys.done(sciUnitId(0))), 1);
    expect(first, findsOneWidget);
    expect(next, findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('홈 넘침 0 (2개 크기 × 글자 100/130%)', (t) async {
    for (final size in midSciV2Sizes) {
      for (final sc in midSciV2Scales) {
        for (final g in [1, 2, 3]) {
          SharedPreferences.setMockInitialValues({});
          await pumpMidSciV2(t, ProviderScope(child: MidSciV2HomeScreen(initialGrade: g)), size, sc);
          await t.pump(const Duration(milliseconds: 100));
          expect(t.takeException(), isNull, reason: '$size @$sc 중$g');
        }
      }
    }
    t.view.resetPhysicalSize();
  });

  testWidgets('단원: 저장된 진도로 열고, 노드를 마치면 저장 + Step 별빛 파편 + 완주 구슬 +2', (t) async {
    // 새 방식(mathStyle)으로 바뀐 단원은 옛 로드맵이 아니라서, 아직 옛 방식인 첫 단원으로 시험한다. 모두 바뀌었으면 건너뛴다.
    final idx = allUnits.indexWhere((u) => u.mathStyle == null);
    if (idx < 0) return;
    final (w, sp) = await pumpApp(t, MidSciV2UnitScreen(index: idx), prefs: {'mid_sci_v2_u${(idx + 1).toString().padLeft(2, '0')}:done': 2});
    expect(find.byType(UnitRoadmapScreen), findsOneWidget);
    expect(find.text('Step 1 시작  ›'), findsOneWidget);
    final n = UnitFlowScreen.nodeCount(allUnits[idx]);
    for (var i = 2; i < n; i++) {
      await t.ensureVisible(find.byKey(ValueKey('roadNode$i'))); await t.pump(); await t.tap(find.byKey(ValueKey('roadNode$i')));
      await t.pumpAndSettle();
      UnitFlowScope.maybeOf(t.element(find.byType(NodeShell).last))!.onComplete();
      await t.pumpAndSettle();
    }
    final uid = 'mid_sci_v2_u${(idx + 1).toString().padLeft(2, '0')}';
    expect(sp.getInt('$uid:done'), n);
    expect(w.shards, ['mid-sci-v2-step:$uid:1', 'mid-sci-v2-step:$uid:2', 'mid-sci-v2-step:$uid:3']);
    expect(w.orbs, ['mid-sci-v2-unit-complete:$uid']);
    // 다 마친 단원을 다시 해도 보상은 한 번
    final again = await w.hook().onNodeDone(idx, n);
    expect(again, isNull);
  });

  testWidgets('개념학습을 버튼으로 끝까지 넘기면 지도로 돌아와 다음 노드가 열린다', (t) async {
    // 새 방식(mathStyle)으로 옮긴 단원은 개념학습 노드가 없다 → 아직 옛 방식인 첫 단원으로 시험(모두 옮겨졌으면 건너뜀).
    final idx = allUnits.indexWhere((u) => u.mathStyle == null);
    if (idx < 0) {
      markTestSkipped('모든 단원이 새 방식이라 옛 개념학습 노드가 없음');
      return;
    }
    final (_, sp) = await pumpApp(t, MidSciV2UnitScreen(index: idx));
    await t.ensureVisible(find.byKey(const ValueKey('roadNode0'))); await t.pump(); await t.tap(find.byKey(const ValueKey('roadNode0')));
    await t.pumpAndSettle();
    for (var k = 0; k < 300 && find.byType(ConceptStudyScreen).evaluate().isNotEmpty; k++) {
      await t.tap(find.byType(NavBtn).last);
      await t.pumpAndSettle();
    }
    expect(find.byType(ConceptStudyScreen), findsNothing);
    expect(sp.getInt(MidSciV2Keys.done(sciUnitId(idx))), 1);
    expect(find.text('개념대화 시작  ›'), findsOneWidget);
    expect(find.byType(UnitRoadmapScreen), findsOneWidget);
  });
}
