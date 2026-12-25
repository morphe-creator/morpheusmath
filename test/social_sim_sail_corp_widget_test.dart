// 2차 핵심 기능 화면 테스트: 시세 분석(수요·공급 곡선) 팝업 · 지역 분쟁 기업 결정 팝업 · 브랜드 HUD
// · 호롱의 구슬 전문가(회계사·항해 전문가) · 블록깨기 공용 아이템 · 5개 해상도 × 글자 100%/130% 오버플로 0.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_adapters.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_corp.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_game_screen.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_panels.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int kT0 = 1798761600000;
const int kSeed = 20261203;

class _Clock {
  int now = kT0;
}

Future<(SailController, _Clock)> _make({bool conflicts = true, int orbs = 10}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final clock = _Clock();
  final c = SailController(
    repo: SailRepository(prefs),
    notifier: SailInAppNotifier(),
    isDeveloper: true,
    clock: () => clock.now,
    initial: SailEngine.newState(seed: kSeed, nowMs: kT0, conflicts: conflicts, unlockedLevel: 4),
    autoTick: false,
    wallet: SailLocalWallet(starter: orbs),
    items: SailLocalItems(),
  );
  await c.refreshAssets();
  return (c, clock);
}

SailConflict _first() => sailConflictsForSeason(kSeed, 1).first;

/// 첫 분쟁이 막 시작된 시각으로 옮겨요.
void _toConflict(SailController c, _Clock clock) {
  clock.now = kT0 + ((_first().startDay + 0.3) * kSailMsPerGameDay).round();
  c.tick();
}

Future<void> _pumpApp(WidgetTester t, Widget home, Size size, double scale) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    builder: (ctx, ch) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: ch!),
    home: home,
  ));
  await _settle(t);
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _tap(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  final panel = find.descendant(of: find.byType(SailPanelFrame), matching: find.byType(Scrollable));
  if (f.evaluate().isEmpty && panel.evaluate().isNotEmpty) {
    await t.drag(panel.first, const Offset(0, 5000), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 50));
    for (var i = 0; i < 50 && f.evaluate().isEmpty; i++) {
      await t.drag(panel.first, const Offset(0, -150), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 50));
    }
  }
  expect(f, findsWidgets, reason: key);
  if (f.hitTestable().evaluate().isEmpty) {
    await t.ensureVisible(f.first);
    await t.pump(const Duration(milliseconds: 50));
  }
  // 끌기 뒤 관성 스크롤이 멈춘 다음 눌러요(스크롤 중 첫 탭은 스크롤만 멈춰요).
  await _settle(t);
  await t.tap(f.first, warnIfMissed: false);
  await _settle(t);
}

Future<void> _tapIn(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsWidgets, reason: key);
  await t.ensureVisible(f.first);
  await t.pump(const Duration(milliseconds: 80));
  await t.tap(f.first);
  await _settle(t);
}

String _text(WidgetTester t, String key) => (t.widget<Text>(find.byKey(ValueKey(key)))).data ?? '';

Future<void> _scrollAll(WidgetTester t, Finder scope, String reason) async {
  final sc = find.descendant(of: scope, matching: find.byType(Scrollable));
  for (var i = 0; i < 12 && sc.evaluate().isNotEmpty; i++) {
    await t.drag(sc.first, const Offset(0, -260), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 60));
    expect(t.takeException(), isNull, reason: '$reason scrolled $i');
  }
}

void main() {
  testWidgets('시세 분석: 품목 행의 버튼 → 수요·공급 곡선 그래프 + 왜 올랐는지 설명(분쟁 항구 필수품)', (t) async {
    final (c, clock) = await _make();
    addTearDown(c.dispose);
    _toConflict(c, clock);
    c.decideConflict(SailConflictChoice.neutral);
    final cf = _first();
    c.state.posts.add(cf.portId);
    c.goToPort(cf.portId);
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    await _tap(t, 'sail-rail-market');
    await _tap(t, 'sail-curve-sugar');
    expect(find.byKey(const ValueKey('sail-curve-dialog')), findsOneWidget);
    expect(find.byKey(const ValueKey('sail-curve-graph')), findsOneWidget);
    expect(_text(t, 'sail-curve-headline'), contains('올랐어요'));
    expect(_text(t, 'sail-curve-explain'), contains('분쟁'));
    expect(find.textContaining('공급 ← 왼쪽'), findsWidgets);
    expect(t.takeException(), isNull);
    await t.tap(find.byKey(const ValueKey('sail-dialog-close')));
    await _settle(t);
    expect(find.byKey(const ValueKey('sail-curve-dialog')), findsNothing);
  });

  testWidgets('지역 분쟁: 결정 팝업 → 나중에 → 상단 「분쟁 결정」 → 인도적 지원 → 브랜드 HUD 75', (t) async {
    final (c, clock) = await _make();
    addTearDown(c.dispose);
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    expect(_text(t, 'sail-hud-brand'), '브랜드 50 · 보통');
    expect(find.byKey(const ValueKey('sail-conflict-sheet')), findsNothing);
    _toConflict(c, clock);
    await _settle(t);
    expect(find.byKey(const ValueKey('sail-conflict-sheet')), findsOneWidget);
    for (final ch in SailConflictChoice.values) {
      expect(find.byKey(ValueKey('sail-conflict-${ch.name}')), findsOneWidget);
    }
    await _tap(t, 'sail-conflict-later');
    expect(find.byKey(const ValueKey('sail-conflict-sheet')), findsNothing);
    await _tap(t, 'sail-hud-conflict');
    expect(find.byKey(const ValueKey('sail-conflict-sheet')), findsOneWidget);
    final gold = c.state.gold;
    await _tap(t, 'sail-conflict-pick-aid');
    expect(find.byKey(const ValueKey('sail-conflict-sheet')), findsNothing);
    expect(c.state.gold, gold - kSailAidCost);
    expect(_text(t, 'sail-hud-brand'), '브랜드 75 · 믿음직한 상단');
    expect(find.byKey(const ValueKey('sail-hud-conflict')), findsNothing);
    // 정보 패널 브랜드 카드
    await _tap(t, 'sail-rail-info');
    await _tap(t, 'sail-brand-card');
    expect(_text(t, 'sail-brand-value'), contains('75 / 100'));
    expect(find.textContaining('인도적·자원 지원'), findsWidgets);
  });

  testWidgets('출항 계획: 구슬로 회계사·항해 전문가 고용 → 분석·추천 → 추천대로 설정 · 순풍 부스트 출항', (t) async {
    final (c, _) = await _make(conflicts: false);
    addTearDown(c.dispose);
    c.buy('wool', 10);
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    await _tap(t, 'sail-rail-voyage');
    await _tap(t, 'sail-cargo-wool-pp');
    await _tap(t, 'sail-hire-accountant');
    expect(c.orbs, 10 - SailAdvisor.accountant.orbCost);
    await _tap(t, 'sail-acct-voyage');
    expect(_text(t, 'sail-acct-net'), isNotEmpty);
    await _tap(t, 'sail-hire-navigator');
    expect(c.orbs, 10 - SailAdvisor.accountant.orbCost - SailAdvisor.navigator.orbCost);
    await _tap(t, 'sail-nav-recommend');
    expect(_text(t, 'sail-nav-recommend'), startsWith('추천 목적지:'));
    SailPlan panelPlan() => (t.state<State>(find.byType(SailVoyagePanel)) as dynamic).plan as SailPlan;
    final adv = c.engine.adviseVoyage(panelPlan(), c.now());
    final applyBtn = find.byKey(const ValueKey('sail-apply-advice'));
    if (applyBtn.evaluate().isNotEmpty) {
      await _tap(t, 'sail-apply-advice');
    }
    final plan = panelPlan();
    expect(plan.dest, adv.best!.dest);
    expect(plan.routeId, adv.best!.option.route.id);
    // 순풍 부스트 선택 → 출항 → 아이템 1개 사용
    await _tap(t, 'sail-item-tailwind');
    final before = c.itemCounts[SailItemKind.tailwind]!;
    await _tap(t, 'sail-launch');
    await _settle(t);
    expect(c.state.voyages, hasLength(1));
    expect(c.state.voyages.single.items, [SailItemKind.tailwind]);
    expect(c.itemCounts[SailItemKind.tailwind], before - 1);
    expect(c.state.quizTried, 0, reason: '회계사 분석을 보면 계산 미션은 없어요');
  });

  testWidgets('판매 팝업: 회계사 고용 → 추천 판매가·전략·최대 순이익 → 추천대로 설정', (t) async {
    final (c, _) = await _make(conflicts: false);
    addTearDown(c.dispose);
    c.buy('pepper', 10);
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    await _tap(t, 'sail-rail-market');
    await _tap(t, 'sail-sell-pepper');
    await _tapIn(t, 'sail-hire-accountant-sell');
    expect(find.byKey(const ValueKey('sail-acct-best')), findsOneWidget);
    final rec = c.engine.recommendSale('lisbon', 'pepper', 5, c.now())!;
    expect(_text(t, 'sail-acct-best'), '${sailSigned(rec.netProfit)}두캇');
    await _tapIn(t, 'sail-acct-apply');
    expect(t.widget<ChoiceChip>(find.byKey(ValueKey('sail-tier-${rec.tier.name}'))).selected, isTrue);
    expect(_text(t, 'sail-sell-net'), '${sailSigned(rec.netProfit)}두캇');
  });

  testWidgets('시장 흥정: 행운의 나침반을 고르면 성공률 +20%p로 보이고, 흥정하면 1개 써요', (t) async {
    final (c, _) = await _make(conflicts: false);
    addTearDown(c.dispose);
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    await _tap(t, 'sail-rail-market');
    final base = (c.engine.haggleChance('lisbon', 5) * 100).round();
    final lucky = (c.engine.haggleChance('lisbon', 5, bonus: kSailCompassBonus) * 100).round();
    expect(find.text('5% (성공 $base%)'), findsOneWidget);
    await _tap(t, 'sail-item-compass');
    expect(find.text('5% (성공 $lucky%)'), findsOneWidget);
    await _tap(t, 'sail-haggle-5');
    expect(c.itemCounts[SailItemKind.compass], 1);
    expect(c.state.haggle.chance, closeTo(lucky / 100, 0.006));
  });

  const sizes = [Size(1280, 800), Size(1024, 600), Size(2000, 1200), Size(800, 480), Size(740, 360)];
  for (final size in sizes) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets('2차 화면 오버플로 없음 ${size.width.toInt()}x${size.height.toInt()} 글자 ${(scale * 100).round()}%', (t) async {
        final (c, clock) = await _make();
        addTearDown(c.dispose);
        c.buy('pepper', 10);
        c.buy('sugar', 10);
        await _pumpApp(t, SailGameScreen(controller: c), size, scale);
        // 분쟁 결정 팝업
        _toConflict(c, clock);
        await _settle(t);
        expect(find.byKey(const ValueKey('sail-conflict-sheet')), findsOneWidget);
        expect(t.takeException(), isNull, reason: 'conflict sheet');
        await _scrollAll(t, find.byKey(const ValueKey('sail-conflict-sheet')), 'conflict sheet');
        c.decideConflict(SailConflictChoice.neutral);
        await _settle(t);
        // 전문가 고용 상태로 출항 계획 · 정보 패널
        c.engine.hireAdvisor(SailAdvisor.accountant, c.now());
        c.engine.hireAdvisor(SailAdvisor.navigator, c.now());
        for (final p in [SailPanel.voyage, SailPanel.info, SailPanel.market]) {
          c.openPanel(p);
          await _settle(t);
          expect(t.takeException(), isNull, reason: 'panel $p');
          await _scrollAll(t, find.byType(SailPanelFrame), 'panel $p');
          if (p != SailPanel.market) {
            c.openPanel(SailPanel.none);
            await _settle(t);
          }
        }
        // 시세 분석 팝업
        await _tap(t, 'sail-curve-sugar');
        expect(find.byKey(const ValueKey('sail-curve-dialog')), findsOneWidget);
        expect(t.takeException(), isNull, reason: 'curve popup');
        await _scrollAll(t, find.byKey(const ValueKey('sail-curve-dialog')), 'curve popup');
        await t.tap(find.byKey(const ValueKey('sail-dialog-close')));
        await _settle(t);
        // 회계사가 있는 판매 팝업
        await _tap(t, 'sail-sell-pepper');
        expect(find.byKey(const ValueKey('sail-acct-best')), findsOneWidget);
        expect(t.takeException(), isNull, reason: 'sell popup with accountant');
        await _scrollAll(t, find.byKey(const ValueKey('sail-sell-dialog')), 'sell popup');
        await t.tap(find.byKey(const ValueKey('sail-dialog-close')));
        await _settle(t);
        expect(t.takeException(), isNull);
      });
    }
  }
}
