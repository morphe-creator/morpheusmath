// 「대항해 모페 거상」 화면 스모크 테스트:
// 여러 가로 해상도 × 글자 크기(100%/130%)에서 모든 화면을 열어 오버플로·예외가 없는지,
// 그리고 시장 → 출항 → 도착 정산 → 시즌 리포트 → 세계 지도 흐름이 이어지는지 확인해요.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/floor4/presentation/floor4_hub_screen.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_adapters.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_pricing.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_game_screen.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_panels.dart';
import 'package:morpheusmath/features/social/sim_room/sim_room_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int kT0 = 1798761600000; // 2027-01-01 00:00 UTC 근처 고정 시각

class _Clock {
  int now = kT0;
}

class _RecordingAppSound extends QuizSoundService {
  int suppressed = 0;
  int released = 0;

  @override
  Future<void> suppressBackground() async => suppressed += 1;

  @override
  Future<void> releaseBackgroundSuppression() async => released += 1;
}

Future<(SailController, _Clock)> _make({bool dev = true}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final clock = _Clock();
  final c = SailController(
    repo: SailRepository(prefs),
    notifier: SailInAppNotifier(),
    isDeveloper: dev,
    clock: () => clock.now,
    // 화면 흐름 테스트는 흥정·프리미엄·대출을 쓰는 경험자(Lv4) 기준이에요.
    initial: SailEngine.newState(seed: 20261203, nowMs: kT0, unlockedLevel: 4),
    autoTick: false,
  );
  return (c, clock);
}

Future<void> _pumpApp(
  WidgetTester t,
  Widget home,
  Size size,
  double scale, {
  QuizSoundService? appSound,
  SharedPreferences? prefs,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
        if (appSound != null)
          quizSoundServiceProvider.overrideWithValue(appSound),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (ctx, ch) => MediaQuery(
          data: MediaQuery.of(
            ctx,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: ch!,
        ),
        home: home,
      ),
    ),
  );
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
    // 패널 ListView는 필요한 만큼만 그려요 → 위로 올렸다가 아래로 내려 찾기.
    await t.drag(panel.first, const Offset(0, 5000), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 50));
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await t.drag(panel.first, const Offset(0, -150), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 50));
    }
  }
  expect(f, findsWidgets, reason: key);
  if (f.hitTestable().evaluate().isEmpty) {
    await t.ensureVisible(f.first);
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.tap(f.first, warnIfMissed: false);
  await _settle(t);
}

/// 팝업 안에서 화면 밖에 있는 위젯을 보이게 한 뒤 눌러요.
Future<void> _tapIn(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsWidgets, reason: key);
  await t.ensureVisible(f.first);
  await t.pump(const Duration(milliseconds: 80));
  await t.tap(f.first);
  await _settle(t);
}

void main() {
  test('처음부터 시작은 현재 진행만 지우고 기록은 보존한다', () async {
    SharedPreferences.setMockInitialValues({
      SailRepository.stateKey: '{"current":true}',
      SailRepository.bestKey: '{"best":true}',
      SailRepository.historyKey: <String>['{"history":true}'],
    });
    final prefs = await SharedPreferences.getInstance();

    await SailRepository(prefs).resetCurrentGame();

    expect(prefs.containsKey(SailRepository.stateKey), isFalse);
    expect(prefs.containsKey(SailRepository.bestKey), isTrue);
    expect(prefs.containsKey(SailRepository.historyKey), isTrue);
  });

  testWidgets('흐름: 시장 구매 → 흥정 → 출항 → 도착 정산 → 리포트 → 세계 지도', (t) async {
    final (c, clock) = await _make();
    addTearDown(c.dispose);
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    expect(find.byKey(const ValueKey('sail-port-name')), findsOneWidget);

    // 시장
    await _tap(t, 'sail-rail-market');
    final gold0 = c.state.gold;
    await _tap(t, 'sail-qty-10');
    await _tap(t, 'sail-haggle-5');
    expect(c.state.haggle.portId, 'lisbon');
    await _tap(t, 'sail-buy-sugar');
    expect(c.state.gold, lessThan(gold0));
    expect(c.state.lot('lisbon', 'sugar').qty, 10);
    await _tap(t, 'sail-panel-close');

    // 출항 계획
    c.devAddGold();
    await _tap(t, 'sail-rail-voyage');
    expect(find.byKey(const ValueKey('sail-launch')), findsOneWidget);
    await _tap(t, 'sail-dest-london');
    await _tap(t, 'sail-cargo-sugar-pp');
    await _tap(t, 'sail-crew-guard-p');
    if (find.byKey(const ValueKey('sail-quiz-0')).evaluate().isNotEmpty) {
      await _tap(t, 'sail-quiz-0');
    }
    await _tap(t, 'sail-launch');
    expect(c.engine.activeVoyages, hasLength(1));
    final v = c.engine.activeVoyages.first;
    expect(v.cargo['sugar'], 10);

    // 진행 중 HUD 칩(출항하면 패널이 닫혀요)
    expect(c.panel, SailPanel.none);
    clock.now = kT0 + (v.arriveMs - kT0) ~/ 2;
    c.tick();
    await _settle(t);
    expect(find.byKey(ValueKey('sail-chip-${v.id}')), findsOneWidget);

    // 도착 → 정산서
    clock.now = v.arriveMs + 1000;
    c.tick();
    await _settle(t);
    expect(c.engine.activeVoyages, isEmpty);
    expect(find.byKey(const ValueKey('sail-settlement')), findsOneWidget);
    expect(find.byKey(const ValueKey('sail-ledger-net')), findsWidgets);
    c.closeSettlement();
    while (c.currentFx != null) {
      c.dismissFx();
    }
    await _settle(t);

    // 리포트
    await _tap(t, 'sail-open-report');
    expect(find.byKey(const ValueKey('sail-grade')), findsOneWidget);
    c.closeReport();
    await _settle(t);

    // 세계 지도 → 항구 카드
    await _tap(t, 'sail-toggle-view');
    expect(find.byKey(const ValueKey('sail-map-viewer')), findsOneWidget);
    await _tap(t, 'sail-pin-venice');
    expect(find.byKey(const ValueKey('sail-port-card-venice')), findsOneWidget);
    await _tap(t, 'sail-port-card-close');

    // 시즌 끝 → 다음 시즌
    c.devEndSeason();
    await _settle(t);
    expect(find.byKey(const ValueKey('sail-next-season')), findsOneWidget);
    await _tap(t, 'sail-next-season');
    expect(c.state.seasonNo, 2);
  });


  test('north coast is in the projected map and the southern edge is unchanged', () {
    expect(sailProject(-18, 80).y, greaterThan(0));
    expect(sailProject(0, kSailMapNorth).y, 0);
    expect(sailProject(0, -40).y, kSailMapH);
  });

  for (final size in [const Size(640, 320), const Size(800, 360), const Size(1024, 600)]) {
    testWidgets('northern port remains tappable with HUD and notice at ${size.width}x${size.height}', (t) async {
      final (c, _) = await _make();
      addTearDown(c.dispose);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      c.pushFx(SailFx(kind: SailFxKind.info, text: '새 항해 소식', severity: 1));
      await _pumpApp(t, SailGameScreen(controller: c), size, 1.3);
      await _tap(t, 'sail-toggle-view');
      final map = find.byKey(const ValueKey('sail-map-viewer'));
      final hud = find.byKey(const ValueKey('sail-toggle-view'));
      final north = find.byKey(const ValueKey('sail-pin-london'));
      expect(t.getTopLeft(map).dy, greaterThanOrEqualTo(t.getBottomLeft(hud).dy));
      expect(t.getRect(map).contains(t.getCenter(north)), isTrue);
      expect(north.hitTestable(), findsOneWidget);
      await t.tap(north);
      await _settle(t);
      expect(c.mapSelected, 'london');
      expect(find.byKey(const ValueKey('sail-port-card-london')), findsOneWidget);
      if (size.width == 1024) {
        expect(find.byKey(const ValueKey('sail-card-plan')), findsOneWidget);
        expect(find.byKey(const ValueKey('sail-map-browse-note')), findsOneWidget);
        final before = c.engine.shipsAt('lisbon').length;
        final visit = find.byKey(const ValueKey('sail-card-visit'));
        await t.ensureVisible(visit);
        await _settle(t);
        await t.tap(visit);
        await _settle(t);
        expect(c.portId, 'london');
        expect(c.engine.shipsAt('lisbon').length, before);
        expect(c.engine.shipsAt('london'), isEmpty);
        expect(c.engine.activeVoyages, isEmpty);
      }
      expect(t.takeException(), isNull);
    });
  }

  for (final sufficient in [true, false]) {
    testWidgets('map rumor shows immediate feedback: sufficient=$sufficient', (t) async {
      final (c, _) = await _make();
      addTearDown(c.dispose);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      c.state.gold = sufficient ? 100 : 10;
      final before = c.state.gold;
      await _pumpApp(t, SailGameScreen(controller: c), const Size(640, 320), 1.3);
      await _tap(t, 'sail-toggle-view');
      await t.tap(find.byKey(const ValueKey('sail-pin-london')).hitTestable());
      await _settle(t);
      final button = find.byKey(const ValueKey('sail-card-rumor'));
      expect(button.hitTestable(), findsOneWidget);
      await t.tap(button);
      await _settle(t);
      final result = find.byKey(const ValueKey('sail-card-rumor-result'));
      expect(result.hitTestable(), findsOneWidget);
      final message = t.widget<Text>(result).data!;
      if (sufficient) {
        expect(message, contains('20두캇 지불'));
        expect(c.state.gold, before - SailEngine.rumorFee);
        expect(c.state.rumors['london'], isNotNull);
        expect(button, findsNothing);
        expect(find.byKey(const ValueKey('sail-card-rumor-preview')), findsOneWidget);
        final card = find.byKey(const ValueKey('sail-port-card-london'));
        final scrollable = find.descendant(of: card, matching: find.byType(Scrollable));
        await t.scrollUntilVisible(find.text('시세(소문)'), 75, scrollable: scrollable.first);
        final priceTitle = find.text('시세(소문)');
        await Scrollable.ensureVisible(t.element(priceTitle), alignment: 0.35);
        await _settle(t);
        expect(t.getRect(scrollable.first).contains(t.getCenter(priceTitle)), isTrue);
      } else {
        expect(message, contains('두캇이 모자라요'));
        expect(c.state.gold, before);
        expect(c.state.rumors['london'], isNull);
        expect(button, findsOneWidget);
      }
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('Lisbon trial: bookshelf to possession, price graph, merchant checkout', (t) async {
    final (c, _) = await _make();
    addTearDown(c.dispose);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await _pumpApp(t, SailGameScreen(controller: c), const Size(800, 420), 1.3);
    Future<void> tap(String key) async {
      final f = find.byKey(ValueKey(key));
      if (f.hitTestable().evaluate().isEmpty) {
        final dialog = find.byType(Dialog).last;
        final scroll = find.descendant(of: dialog, matching: find.byType(Scrollable)).first;
        if (f.evaluate().isEmpty) {
          await t.scrollUntilVisible(f, 95, scrollable: scroll);
        }
        await t.ensureVisible(f);
        await _settle(t);
      }
      await t.tap(f);
      await _settle(t);
    }
    await tap('sail-open-town');
    await tap('sail-town-lodging');
    await tap('sail-lodging-secretary');
    await tap('sail-lodging-story-0');
    expect(find.text('처음 들은 이야기 · 호감도 +1'), findsOneWidget);
    await tap('sail-lodging-story-0');
    expect(find.text('다시 들은 이야기 · 호감도 유지'), findsOneWidget);
    await t.tap(find.byTooltip('닫기').last);
    await _settle(t);
    await tap('sail-open-town');
    await tap('sail-town-lodging');
    await tap('sail-lodging-secretary');
    expect(find.text('오늘 남은 대화 0회'), findsOneWidget);
    await tap('sail-lodging-story-1');
    expect(find.text('지금은 더 이야기할 수 없어요. 다음 날 다시 찾아와 주세요.'), findsOneWidget);
    await t.tap(find.byTooltip('닫기').last);
    await _settle(t);

    await tap('sail-open-town');
    await tap('sail-town-books');
    await tap('sail-book-madeira_sugar');
    await tap('sail-book-buy-madeira_sugar');
    expect(c.state.townBooks, contains('madeira_sugar'));
    await t.tap(find.byTooltip('닫기').last);
    await _settle(t);
    await tap('sail-open-possessions');
    expect(find.text('설탕 한 자루의 항해'), findsOneWidget);
    await t.tap(find.byTooltip('닫기').last);
    await _settle(t);
    await tap('sail-open-town');
    await tap('sail-town-shop-lisbon_grocery');
    await tap('sail-town-price-sugar');
    expect(find.text('세로축 가격 · 가로축 거래량'), findsOneWidget);
    await t.tap(find.text('닫기').last);
    await _settle(t);
    await tap('sail-town-plus-sugar');
    await tap('sail-town-checkout');
    await tap('sail-town-companion-hint');
    await tap('sail-town-question-skip');
    await t.tap(find.text('취소').last);
    await _settle(t);
    await tap('sail-town-checkout');
    expect(find.byKey(const ValueKey('sail-town-question-skip')), findsNothing);
    expect(find.text('이번 거래의 답변이 기록됐어요. 창을 다시 열어도 바뀌지 않아요.'), findsOneWidget);
    await tap('sail-town-pay');
    expect(c.state.merchantAnswers['lisbon_grocery'], isNull);
    expect(c.state.lot('lisbon', 'sugar').qty, 1);
    expect(c.state.merchantTrust['lisbon_grocery'], 0.1);
    expect(c.state.merchantTrust['lisbon_merchant'], isNull);
    expect(t.takeException(), isNull);
  });


  String firstRouteDetailKey() => 'sail-route-detail-${sailRoutesBetween('lisbon', sailNeighbors('lisbon').first).first.id}';

  Finder routeDetailButtons() => find.byWidgetPredicate((w) {
        final k = w.key;
        return k is ValueKey<String> && k.value.startsWith('sail-route-detail-') && k.value != 'sail-route-detail-pick';
      });

  testWidgets('출항 계획: 기본은 간단하게, 경로 「세부 정보」는 팝업으로', (t) async {
    final (c, _) = await _make();
    addTearDown(c.dispose);
    c.buy('sugar', 10);
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    await _tap(t, 'sail-rail-voyage');
    // 기본 패널: 경로 카드(이름 + 한 줄 요약 + 위험 배지 + 세부 정보 버튼), 출발 비용, 출항 버튼
    expect(routeDetailButtons(), findsWidgets);
    expect(find.text('세부 정보'), findsWidgets);
    expect(find.textContaining('위험 '), findsWidgets);
    expect(find.textContaining('출발 비용'), findsWidgets);
    expect(find.byKey(const ValueKey('sail-launch')), findsOneWidget);
    // 복잡한 내용은 기본 화면에 없어요.
    expect(find.textContaining('날씨 예보'), findsNothing);
    expect(find.textContaining('막아 낼 확률'), findsNothing);
    expect(find.byKey(const ValueKey('sail-quiz-0')), findsNothing);

    // 세부 정보 팝업 열기
    await _tap(t, firstRouteDetailKey());
    expect(find.byKey(const ValueKey('sail-route-detail')), findsOneWidget);
    expect(find.textContaining('3일 날씨 예보'), findsOneWidget);
    expect(find.textContaining('조우 확률'), findsOneWidget);
    expect(find.textContaining('전투 패배 시 화물 손실 상한'), findsOneWidget);
    expect(find.textContaining('비용 내역'), findsOneWidget);
    expect(t.takeException(), isNull);
    // 닫기
    await t.tap(find.byKey(const ValueKey('sail-dialog-close')));
    await _settle(t);
    expect(find.byKey(const ValueKey('sail-route-detail')), findsNothing);

    // 다른 경로 카드의 세부 정보에서 「이 경로로 정하기」
    final before = c.engine.routeOptions('lisbon', 'london', const SailCrew(sailors: 4), c.state.ships.first.id, c.now());
    if (before.length > 1) {
      final other = before.last.route.id;
      await _tap(t, 'sail-route-detail-$other');
      await _tap(t, 'sail-route-detail-pick');
      expect(find.byKey(const ValueKey('sail-route-detail')), findsNothing);
    }

    // 예상 정산서·계산 미션 팝업
    await _tap(t, 'sail-estimate-open');
    expect(find.byKey(const ValueKey('sail-estimate-dialog')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('sail-dialog-close')));
    await _settle(t);
    expect(find.byKey(const ValueKey('sail-estimate-dialog')), findsNothing);
    // 고급 설정은 접혀 있어요.
    expect(find.byKey(const ValueKey('sail-margin-p')), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('계산 미션은 예상 정산서 팝업에서 풀고 출항해요', (t) async {
    final (c, _) = await _make();
    addTearDown(c.dispose);
    c.buy('sugar', 10);
    c.buyRumor('london');
    c.devAddGold();
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    await _tap(t, 'sail-rail-voyage');
    await _tap(t, 'sail-dest-london');
    await _tap(t, 'sail-cargo-sugar-pp');
    await _tap(t, 'sail-estimate-open');
    expect(find.byKey(const ValueKey('sail-quiz-0')), findsOneWidget);
    await _tap(t, 'sail-quiz-0');
    expect(find.byKey(const ValueKey('sail-quiz-skip')), findsNothing);
    await t.tap(find.byKey(const ValueKey('sail-dialog-close')));
    await _settle(t);
    await _tap(t, 'sail-launch');
    expect(c.engine.activeVoyages, hasLength(1));
  });

  testWidgets('판매 팝업: 총원가·시장가·판매가, 가격 전략·차별화, 정산 결과', (t) async {
    final (c, _) = await _make();
    addTearDown(c.dispose);
    c.buy('sugar', 20);
    final lot0 = c.state.lot('lisbon', 'sugar');
    final cost0 = lot0.avgCost;
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    await _tap(t, 'sail-rail-market');
    await _tap(t, 'sail-qty-10');
    await _tap(t, 'sail-sell-sugar');
    expect(find.byKey(const ValueKey('sail-sell-dialog')), findsOneWidget);
    expect((t.widget(find.byKey(const ValueKey('sail-sell-cost'))) as Text).data, sailFmt(cost0));
    expect(find.byKey(const ValueKey('sail-sell-market')), findsOneWidget);
    expect(find.byKey(const ValueKey('sail-sell-list')), findsOneWidget);
    // 시장가에서는 차별화 칩이 없어요
    expect(find.byKey(const ValueKey('sail-diff-packaging')), findsNothing);
    // 프리미엄 +30% → 차별화 전략 4개
    await _tapIn(t, 'sail-tier-premium30');
    for (final d in SailDiffStrategy.values) {
      expect(find.byKey(ValueKey('sail-diff-${d.name}')), findsOneWidget);
    }
    // 차별화 없음 → 거의 안 팔림
    final soldNone = (t.widget(find.byKey(const ValueKey('sail-sell-sold'))) as Text).data!;
    await _tapIn(t, 'sail-diff-packaging');
    final soldPack = (t.widget(find.byKey(const ValueKey('sail-sell-sold'))) as Text).data!;
    expect(soldPack, isNot(soldNone));
    expect((t.widget(find.byKey(const ValueKey('sail-sell-diffcost'))) as Text).data, isNot('0두캇'));
    // 계산식(접힘)
    await _tapIn(t, 'sail-sell-formula');
    expect(find.textContaining('내 총원가(상자당)'), findsOneWidget);
    expect(find.textContaining('순이익 = 판매액 − 팔린 상자 원가 − 차별화 비용'), findsOneWidget);
    await _tapIn(t, 'sail-sell-formula');

    final gold0 = c.state.gold;
    final pv = c.engine.previewSale('lisbon', 'sugar', 10, SailPriceTier.premium30, SailDiffStrategy.packaging, c.now());
    await _tapIn(t, 'sail-sell-confirm');
    expect(find.byKey(const ValueKey('sail-sell-result')), findsOneWidget);
    expect(c.state.gold, gold0 + pv.revenue - pv.diffCost);
    expect(c.state.lot('lisbon', 'sugar').qty, 20 - pv.sold);
    expect((t.widget(find.byKey(const ValueKey('sail-result-sold'))) as Text).data, '${pv.sold} / 10상자');
    expect(find.byKey(const ValueKey('sail-result-unsold')), findsOneWidget);
    expect(find.byKey(const ValueKey('sail-result-margin')), findsOneWidget);
    expect(find.byKey(const ValueKey('sail-result-diffcost')), findsOneWidget);
    expect((t.widget(find.byKey(const ValueKey('sail-result-net'))) as Text).data, '${sailSigned(pv.netProfit)}두캇');
    expect(t.takeException(), isNull);
    await _tap(t, 'sail-sell-done');
    expect(find.byKey(const ValueKey('sail-sell-result')), findsNothing);
  });

  testWidgets('오른쪽 메뉴 5개: 짙은 네이비 반투명 스크림(알파 0.58~0.68) + 선명한 테두리', (t) async {
    final (c, _) = await _make();
    addTearDown(c.dispose);
    await _pumpApp(t, SailGameScreen(controller: c), const Size(1280, 800), 1.0);
    for (final k in ['market', 'voyage', 'fleet', 'tavern', 'info']) {
      final ink = find.descendant(of: find.byKey(ValueKey('sail-rail-$k')), matching: find.byType(Ink));
      expect(ink, findsOneWidget, reason: k);
      final deco = (t.widget(ink) as Ink).decoration as BoxDecoration;
      final col = deco.color!;
      expect(col.a, inInclusiveRange(0.58, 0.68), reason: '$k 스크림 알파');
      // 짙은 네이비(밝기 낮음)
      expect(col.r + col.g + col.b, lessThan(0.4), reason: k);
      expect(deco.border, isNotNull);
      final txt = find.descendant(of: find.byKey(ValueKey('sail-rail-$k')), matching: find.byType(Text));
      expect((t.widget(txt) as Text).style!.color, Colors.white);
    }
  });

  const sizes = [Size(1280, 800), Size(1024, 600), Size(2000, 1200), Size(800, 480), Size(740, 360)];
  for (final size in sizes) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets('오버플로 없음 ${size.width.toInt()}x${size.height.toInt()} 글자 ${(scale * 100).round()}%', (t) async {
        final (c, clock) = await _make();
        addTearDown(c.dispose);
        // 화면이 다 채워지도록 상태 준비: 화물, 항해 1건, 소문, 빚
        c.buy('sugar', 10);
        c.buy('timber', 10);
        c.borrow();
        c.buyRumor('venice');
        await _pumpApp(t, SailGameScreen(controller: c), size, scale);
        expect(t.takeException(), isNull);

        for (final p in SailPanel.values) {
          if (p == SailPanel.none) continue;
          c.openPanel(p);
          await _settle(t);
          expect(t.takeException(), isNull, reason: 'panel $p');
          // 패널 끝까지 스크롤
          final lv = find.descendant(of: find.byType(SailPanelFrame), matching: find.byType(Scrollable));
          for (var i = 0; i < 14 && lv.evaluate().isNotEmpty; i++) {
            await t.drag(lv.first, const Offset(0, -260), warnIfMissed: false);
            await t.pump(const Duration(milliseconds: 60));
            expect(t.takeException(), isNull, reason: 'panel $p scrolled $i');
          }
          c.openPanel(SailPanel.none);
          await _settle(t);
        }

        // 팝업: 경로 세부 정보 · 예상 정산서 · 판매 · 소리
        c.openPanel(SailPanel.voyage);
        await _settle(t);
        await _tap(t, firstRouteDetailKey());
        expect(find.byKey(const ValueKey('sail-route-detail')), findsOneWidget);
        expect(t.takeException(), isNull, reason: 'route detail popup');
        final dsc = find.descendant(of: find.byKey(const ValueKey('sail-route-detail')), matching: find.byType(Scrollable));
        for (var i = 0; i < 6; i++) {
          await t.drag(dsc.first, const Offset(0, -260), warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 60));
          expect(t.takeException(), isNull, reason: 'route detail scrolled $i');
        }
        await t.tap(find.byKey(const ValueKey('sail-dialog-close')));
        await _settle(t);
        await _tap(t, 'sail-estimate-open');
        expect(t.takeException(), isNull, reason: 'estimate popup');
        await t.tap(find.byKey(const ValueKey('sail-dialog-close')));
        await _settle(t);
        c.openPanel(SailPanel.none);
        c.openPanel(SailPanel.market);
        await _settle(t);
        await _tap(t, 'sail-sell-timber');
        await _tapIn(t, 'sail-tier-premium15');
        await _tapIn(t, 'sail-diff-scarcity');
        await _tapIn(t, 'sail-sell-formula');
        expect(t.takeException(), isNull, reason: 'sell popup');
        final ssc = find.descendant(of: find.byKey(const ValueKey('sail-sell-dialog')), matching: find.byType(Scrollable));
        for (var i = 0; i < 6; i++) {
          await t.drag(ssc.first, const Offset(0, -260), warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 60));
          expect(t.takeException(), isNull, reason: 'sell popup scrolled $i');
        }
        await t.drag(ssc.first, const Offset(0, 3000), warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 60));
        await _tapIn(t, 'sail-sell-confirm');
        expect(find.byKey(const ValueKey('sail-sell-result')), findsOneWidget);
        expect(t.takeException(), isNull, reason: 'sell result');
        await t.tap(find.byKey(const ValueKey('sail-sell-done')));
        await _settle(t);
        c.openPanel(SailPanel.none);
        await _settle(t);

        // 항해 중 + 지도 + 카드
        c.openPanel(SailPanel.voyage);
        await _settle(t);
        final r = c.engine.launch(
          SailPlan(
            origin: 'lisbon',
            dest: 'london',
            routeId: 'lis-lon-safe',
            shipId: c.state.ships.first.id,
            cargo: const {'sugar': 10},
            crew: const SailCrew(sailors: 6, navigators: 1, guards: 2),
          ),
          c.now(),
        );
        expect(r.ok, isTrue, reason: r.error);
        c.openPanel(SailPanel.none);
        clock.now += 20 * 60000;
        c.tick();
        await _settle(t);
        expect(t.takeException(), isNull, reason: 'voyage hud');
        c.setView(SailView.map);
        await _settle(t);
        c.selectOnMap('nagasaki');
        await _settle(t);
        expect(t.takeException(), isNull, reason: 'map card');
        c.selectOnMap(null);
        c.setView(SailView.port);

        // 정산서·리포트 (조우가 탐지됐으면 자동전투로 해결해요)
        c.runAutoBattle();
        c.devArriveNext();
        c.tick();
        await _settle(t);
        expect(find.byKey(const ValueKey('sail-settlement')), findsOneWidget);
        expect(t.takeException(), isNull, reason: 'settlement');
        c.closeSettlement();
        c.devEndSeason();
        await _settle(t);
        expect(find.byKey(const ValueKey('sail-report')), findsOneWidget);
        expect(t.takeException(), isNull, reason: 'report');
      });
    }
  }

  testWidgets('시뮬레이션룸 허브 카드', (t) async {
    await _pumpApp(t, const SocialSimRoomScreen(), const Size(740, 360), 1.3);
    expect(find.byKey(const ValueKey('simroom-sail')), findsOneWidget);
    expect(find.byKey(const ValueKey('simroom-sail-restart')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('시뮬레이션룸은 공용 배경음을 멈추고 나갈 때 복원한다', (t) async {
    final sound = _RecordingAppSound();
    await _pumpApp(
      t,
      const SocialSimRoomScreen(),
      const Size(740, 360),
      1,
      appSound: sound,
    );
    expect(sound.suppressed, 1);

    await t.pumpWidget(
      ProviderScope(
        overrides: [quizSoundServiceProvider.overrideWithValue(sound)],
        child: const MaterialApp(home: SizedBox()),
      ),
    );
    await t.pump();
    expect(sound.released, 1);
  });

  testWidgets('처음부터 버튼은 확인 후 새 대항해 게임으로 들어간다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _pumpApp(t, const SocialSimRoomScreen(), const Size(740, 360), 1, prefs: prefs);

    await t.tap(find.byKey(const ValueKey('simroom-sail-restart')));
    await _settle(t);
    expect(find.text('처음부터 시작할까요?'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('simroom-sail-restart-confirm')));
    await _settle(t);
    expect(find.byKey(const ValueKey('sail-back')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('대항해 뒤로가기 확인 후 시뮬레이션룸으로 복귀', (t) async {
    final (c, _) = await _make();
    addTearDown(c.dispose);
    t.view.physicalSize = const Size(740, 360);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            key: const ValueKey('open-sail'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SailGameScreen(controller: c)),
            ),
            child: const Text('대항해 입장'),
          ),
        ),
      ),
    ));
    await t.tap(find.byKey(const ValueKey('open-sail')));
    await _settle(t);
    expect(find.byKey(const ValueKey('sail-back')), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('sail-back')));
    await _settle(t);
    expect(find.byKey(const ValueKey('sim-leave-confirm')), findsWidgets);
    await t.tap(find.byKey(const ValueKey('sim-leave-confirm')).last);
    await _settle(t);

    expect(find.byKey(const ValueKey('open-sail')), findsOneWidget);
    expect(find.byKey(const ValueKey('sail-back')), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('시뮬레이션룸 앱바 뒤로가기로 이전 화면 복귀', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(740, 360);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const ValueKey('open-simroom'),
              onPressed: () => Navigator.of(context).push(SocialSimRoomScreen.route()),
              child: const Text('룸 입장'),
            ),
          ),
        ),
      ),
    ));
    await t.tap(find.byKey(const ValueKey('open-simroom')));
    await _settle(t);
    expect(find.text('사회 통합 시뮬레이션룸'), findsOneWidget);
    expect(find.text('대항해 모페 거상'), findsOneWidget);
    expect(find.text('업데이트 중'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('simroom-back')));
    await _settle(t);
    expect(find.byKey(const ValueKey('sim-leave-confirm')), findsWidgets);
    await t.tap(find.byKey(const ValueKey('sim-leave-stay')));
    await _settle(t);
    expect(find.text('사회 통합 시뮬레이션룸'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('simroom-back')));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('sim-leave-confirm')).last);
    await _settle(t);
    expect(find.byKey(const ValueKey('open-simroom')), findsOneWidget);
    expect(find.text('사회 통합 시뮬레이션룸'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('시뮬레이션룸 시스템 뒤로가기 확인 후 이전 화면 복귀', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(740, 360);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const ValueKey('open-simroom'),
              onPressed: () => Navigator.of(context).push(SocialSimRoomScreen.route()),
              child: const Text('룸 입장'),
            ),
          ),
        ),
      ),
    ));
    await t.tap(find.byKey(const ValueKey('open-simroom')));
    await _settle(t);
    expect(find.text('사회 통합 시뮬레이션룸'), findsOneWidget);

    expect(await t.binding.handlePopRoute(), isTrue);
    await _settle(t);
    expect(find.byKey(const ValueKey('sim-leave-confirm')), findsWidgets);
    await t.tap(find.byKey(const ValueKey('sim-leave-confirm')).last);
    await _settle(t);
    expect(find.byKey(const ValueKey('open-simroom')), findsOneWidget);
    expect(find.text('사회 통합 시뮬레이션룸'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('4층부터 항해까지 공용 구슬로 표시·고용하고 예전 항해 저장은 유지한다', (t) async {
    const legacyItems = '{"shield":4,"tailwind":3,"compass":5}';
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': 2}),
      SailLocalWallet.key: 78,
      SailLocalItems.key: legacyItems,
    });
    final prefs = await SharedPreferences.getInstance();
    await _pumpApp(t, const Floor4HubScreen(), const Size(1280, 800), 1, prefs: prefs);
    addTearDown(t.view.reset);
    expect(find.bySemanticsLabel('호롱의 구슬 2개'), findsOneWidget);
    final container = ProviderScope.containerOf(t.element(find.byType(Floor4HubScreen)));
    final wallet = container.read(horongOrbControllerProvider.notifier);
    await _tap(t, 'floor4-simroom-open');
    await _tap(t, 'simroom-sail');
    await _tap(t, 'sail-rail-voyage');
    await _tap(t, 'sail-hire-navigator');
    expect(wallet.balance, 2);
    expect(container.read(horongOrbControllerProvider).totalSpent, 0);

    await wallet.earn(2, reason: 'wallet_sync_test');
    await _settle(t);
    expect(find.text('호롱의 구슬 4개', skipOffstage: true), findsOneWidget);
    await _tap(t, 'sail-hire-navigator');
    expect(wallet.balance, 1);
    final saved = HorongOrbRepository(prefs).load();
    expect(saved.totalSpent, 3);
    expect(saved.history.where((item) => item.reason == 'sail_advisor_navigator'), hasLength(1));
    expect(saved.history.first.contentId, 'social_sim_sail');
    expect(prefs.getInt(SailLocalWallet.key), 78);
    expect(prefs.getString(SailLocalItems.key), legacyItems);

    await _tap(t, 'sail-back');
    await t.tap(find.byKey(const ValueKey('sim-leave-confirm')).last);
    await _settle(t);
    expect(find.byType(SocialSimRoomScreen), findsOneWidget);
    await _tap(t, 'simroom-back');
    await t.tap(find.byKey(const ValueKey('sim-leave-confirm')).last);
    await _settle(t);
    expect(find.bySemanticsLabel('호롱의 구슬 1개'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('시뮬레이션룸에서 대항해 입장 후 뒤로가면 룸으로 복귀', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    t.view.physicalSize = const Size(740, 360);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const ValueKey('open-simroom'),
              onPressed: () => Navigator.of(context).push(SocialSimRoomScreen.route()),
              child: const Text('룸 입장'),
            ),
          ),
        ),
      ),
    ));
    await t.tap(find.byKey(const ValueKey('open-simroom')));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('simroom-sail')));
    await _settle(t);
    // 게임 로딩(SharedPreferences)을 기다린다.
    for (var i = 0; i < 20 && find.byKey(const ValueKey('sail-back')).evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const ValueKey('sail-back')), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('sail-back')));
    await _settle(t);
    expect(find.byKey(const ValueKey('sim-leave-confirm')), findsWidgets);
    await t.tap(find.byKey(const ValueKey('sim-leave-confirm')).last);
    await _settle(t);
    expect(find.text('사회 통합 시뮬레이션룸'), findsOneWidget);
    expect(find.byKey(const ValueKey('sail-back')), findsNothing);
    expect(t.takeException(), isNull);
  });
}