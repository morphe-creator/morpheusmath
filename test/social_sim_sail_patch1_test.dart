// Patch 1A/1B: Lv1~4 규칙 플래그·진행 모델·피로도, 현금 보너스 제거,
// 빚 시즌 이월, 음수 금화 긴급 대출, 프리미엄 수요 잔량.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_companion_stats.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_fatigue.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_level_rules.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_pricing.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_voyage_progress.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const t0 = 1798761600000;

SailEngine makeEngine() => SailEngine(
    SailEngine.newState(seed: 73, nowMs: t0, unlockedLevel: 4));

Map<String, dynamic> serialized(SailEngine e) =>
    jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>;

void main() {
  group('Patch 1A 규칙 플래그', () {
    test('레벨 기준과 변수 개방표', () {
      expect([for (final r in kSailLevelRules) r.targetLevelProfit],
          [500, 2500, 7500, 15000]);
      expect(sailVariablesForLevel(1), isEmpty);
      expect(sailIsVariableUnlocked(1, SailVariable.fatigue), isFalse);
      expect(sailIsVariableUnlocked(2, SailVariable.fatigue), isTrue);
      expect(sailIsVariableUnlocked(2, SailVariable.windDirection), isTrue);
      expect(sailIsVariableUnlocked(2, SailVariable.premiumSale), isFalse);
      expect(sailIsVariableUnlocked(3, SailVariable.premiumSale), isTrue);
      expect(sailIsVariableUnlocked(3, SailVariable.loan), isTrue);
      expect(sailIsVariableUnlocked(3, SailVariable.pirateEncounter), isFalse);
      expect(sailIsVariableUnlocked(4, SailVariable.pirateEncounter), isTrue);
      expect(sailIsVariableUnlocked(4, SailVariable.rebellion), isTrue);
      // 누적 개방: Lv4에는 Lv2·3 변수도 열려 있어요.
      expect(sailVariablesForLevel(4), containsAll(SailVariable.values));
    });

    test('파산 정책은 레벨이 높을수록 강해지되 동료·학습·열린 레벨은 유지', () {
      expect(sailLevelRule(1).bankruptcyPolicy.bankruptcyRestart, isFalse);
      expect(sailLevelRule(4).bankruptcyPolicy.bankruptcyRestart, isTrue);
      for (final rule in kSailLevelRules) {
        expect(rule.bankruptcyPolicy.emergencyLoan, isTrue);
        expect(rule.bankruptcyPolicy.keepsCompanions, isTrue);
        expect(rule.bankruptcyPolicy.keepsLearningRecords, isTrue);
        expect(rule.bankruptcyPolicy.keepsUnlockedLevel, isTrue);
      }
    });
  });

  group('Patch 1A 진행 모델', () {
    test('옛 저장(net·lv2만)은 Lv2 래치를 유지하고 기준선은 모른다고 둬요', () {
      final p = SailVoyageProgress.fromJson({'net': 600, 'lv2': true});
      expect(p.level, 2);
      expect(p.level2Unlocked, isTrue);
      expect(p.levelStartNetAssets, isNull);
      // 기준선을 모르면 순자산이 커도 임의로 다음 레벨을 열지 않아요.
      expect(p.evaluateLevelClear(100000).level, 2);
      final fresh = SailVoyageProgress.fromJson({'net': 0});
      expect(fresh.level, 1);
      // rv가 없는 저장은 Patch 1 이전 기록(rulesVersion 1)으로 봐요.
      expect(fresh.rulesVersion, 1);
      expect(fresh.serverStatus, 'local');
    });

    test('옛 기록의 Lv2 래치는 기준선을 잡고, 손실이 나도 다시 잠그지 않아요', () {
      var p = const SailVoyageProgress(levelStartNetAssets: 2100, rulesVersion: 1);
      p = p.record(499, netAssets: 2599);
      expect(p.level, 1);
      p = p.record(1, netAssets: 2600);
      expect(p.level, 2);
      expect(p.levelStartNetAssets, 2600);
      p = p.record(-5000, netAssets: 0);
      expect(p.level, 2);
      expect(p.net, -4500);
    });

    test('레벨 수익·정산 항해 수를 모두 채워야 다음 레벨이 열려요', () {
      var p = const SailVoyageProgress(
        net: 500,
        unlockedLevel: 2,
        levelStartNetAssets: 2600,
      );
      // 수익은 채웠지만 정산 항해가 모자라요.
      expect(p.evaluateLevelClear(5100).level, 2);
      for (var i = 0; i < 6; i++) {
        p = p.recordSettledVoyage();
      }
      // 외부 투입금은 레벨 수익에서 빼요.
      final injected = p.recordExternalInjection(1000);
      expect(injected.levelProfit(5100), 1500);
      expect(injected.evaluateLevelClear(5100).level, 2);
      final opened = p.evaluateLevelClear(5100);
      expect(opened.level, 3);
      expect(opened.levelStartNetAssets, 5100);
      expect(opened.settledVoyagesInLevel, 0);
    });

    test('Lv4 클리어는 로컬 판정 후 서버 검증 대기가 돼요', () {
      const p = SailVoyageProgress(
        unlockedLevel: 4,
        levelStartNetAssets: 20000,
        settledVoyagesInLevel: 8,
      );
      final cleared = p.evaluateLevelClear(35000);
      expect(cleared.level, 4);
      expect(cleared.level4Cleared, isTrue);
      expect(cleared.serverStatus, 'pending');
    });

    test('새 필드 JSON 왕복', () {
      const p = SailVoyageProgress(
        net: 700,
        unlockedLevel: 3,
        levelStartNetAssets: 5100,
        settledVoyagesInLevel: 2,
        usedVariables: {'premiumSale', 'loan'},
        externalInjections: 300,
        serverStatus: 'pending',
      );
      final back = SailVoyageProgress.fromJson(
          jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>);
      expect(back.net, 700);
      expect(back.unlockedLevel, 3);
      expect(back.levelStartNetAssets, 5100);
      expect(back.settledVoyagesInLevel, 2);
      expect(back.usedVariables, {'premiumSale', 'loan'});
      expect(back.externalInjections, 300);
      expect(back.serverStatus, 'pending');
    });
  });

  group('Patch 1A 피로도', () {
    test('구간 시작값과 연속 보간', () {
      expect(sailFatigueMultiplier(0), 1.0);
      expect(sailFatigueMultiplier(30), closeTo(0.92, 1e-9));
      expect(sailFatigueMultiplier(50), closeTo(0.82, 1e-9));
      expect(sailFatigueMultiplier(70), closeTo(0.70, 1e-9));
      expect(sailFatigueMultiplier(85), closeTo(0.58, 1e-9));
      expect(sailFatigueMultiplier(100), closeTo(0.58, 1e-9));
      expect(sailFatigueMultiplier(40), closeTo(0.87, 1e-9));
      expect(sailFatigueSuccessAdjustment(0), 0);
      expect(sailFatigueSuccessAdjustment(85), closeTo(-0.18, 1e-9));
      expect(sailFatigueBand(29), SailFatigueBand.normal);
      expect(sailFatigueBand(85), SailFatigueBand.exhausted);
      expect(sailFatigueNeedsWarning(85), isTrue);
      expect(sailFatigueNeedsWarning(84), isFalse);
    });

    test('증가·회복은 0~100을 넘지 않고 휴식으로 100%를 넘지 않아요', () {
      expect(sailFatigueAfterVoyage(90, voyageDays: 30), 100);
      expect(sailFatigueAfterRest(10, restDays: 30, lodging: true), 0);
      expect(sailEffectiveStat(10, 0), 10);
      expect(sailEffectiveStat(10, 85), closeTo(5.8, 1e-9));
    });

    test('동료 유효 능력치는 피로도 0에서 기존 계산과 같아요', () {
      const base = SailCrewPerks({'negotiator': 10, 'accountant': 5, 'secretary': 3});
      final fresh = SailEffectiveCrewPerks.fromBase(base);
      expect(fresh.buyDiscountPermille, base.buyDiscountPermille);
      expect(fresh.sellBonusPermille, base.sellBonusPermille);
      expect(fresh.rumorCutWhole, base.rumorCut);
      final tired = SailEffectiveCrewPerks.fromBase(base,
          fatigueById: const {'negotiator': 85});
      expect(tired.stat('negotiator'), closeTo(5.8, 1e-9));
      expect(tired.buyDiscountPermille, lessThan(base.buyDiscountPermille));
      // 기본 능력치 자체는 바뀌지 않아요.
      expect(base.stat('negotiator'), 10);
    });
  });

  group('Patch 1B 경제 안전장치', () {
    test('옛 rb는 읽어 제거만 하고 현금 보너스를 지급하지 않아요', () {
      final e = makeEngine();
      final route = sailRoutesBetween('lisbon', 'london').first;
      final ship = e.state.ships.first;
      final launch = e.launch(
        SailPlan(
          origin: 'lisbon',
          dest: 'london',
          routeId: route.id,
          shipId: ship.id,
          cargo: const {},
          crew: SailCrew(sailors: sailShipType(ship.typeId).minCrew),
        ),
        t0,
      );
      expect(launch.ok, isTrue, reason: launch.error);
      expect(e.state.restBonus, isEmpty, reason: '새 항해에는 rb를 만들지 않아요');
      // 옛 저장에서 진행 중이던 항해처럼 rb를 넣어 둬요.
      e.state.restBonus[launch.voyage!.id] = 72;
      final restored = SailEngine(SailState.fromJson(serialized(e)));
      expect(restored.state.restBonus[launch.voyage!.id], 72, reason: 'rb 읽기는 유지');
      restored.sync(launch.voyage!.arriveMs);
      final s = restored.state.voyages.last.settlement!;
      expect(s.ledger.revenues.where((l) => l.key == 'rest'), isEmpty);
      expect(restored.state.restBonus, isEmpty);
      expect(s.reasons.join(), contains('폐지'));
      expect(restored.state.voyageProgress.settledVoyagesInLevel, 0, reason: '빈 배 이동은 무역 실적으로 계산하지 않아요');
    });

    test('빚은 다음 시즌으로 이월되고 두 시즌 등급에 중복 반영되지 않아요', () {
      final e = makeEngine();
      expect(e.borrow(t0).ok, isTrue);
      expect(e.state.debt, 1200);
      e.startNextSeason(t0 + 1);
      expect(e.state.seasonNo, 2);
      expect(e.state.gold, kSailStartGold);
      expect(e.state.debt, 1200);
      expect(e.state.seasonStartAssets, kSailStartAssets - 1200);
      // 새 시즌 시작 시점 순이익은 0이에요(이월 빚을 또 빼지 않아요).
      expect(e.report().profit, 0);
      expect(e.repay(t0 + 2).ok, isTrue);
      expect(e.state.debt, 0);
      expect(e.report().profit, 0, reason: '빚 상환 자체는 이익도 손실도 아니에요');
    });

    test('음수 금화는 긴급 대출로 전환되고 판매 수입으로 기록되지 않아요', () {
      final e = makeEngine();
      e.state.gold = -300;
      final netBefore = e.state.voyageProgress.net;
      e.sync(t0);
      expect(e.state.gold, 0);
      expect(e.state.debt, 300);
      expect(e.state.voyageProgress.net, netBefore);
      expect(e.netAssets, 300, reason: '금화 0 + 배 되팔 값 600 − 긴급 대출 300');
    });

    test('프리미엄 수요 잔량: 작은 수량 반복으로 판매율을 부풀릴 수 없어요', () {
      // 순수 계산: 3상자 × 50%를 두 번이면 총 3상자(반올림이면 4상자).
      final first = sailPremiumSoldQty(3, 0.5, 0);
      expect(first.sold, 1);
      expect(first.residualAfter, closeTo(0.5, 1e-9));
      final second = sailPremiumSoldQty(3, 0.5, first.residualAfter);
      expect(second.sold, 2);
      expect(second.residualAfter, closeTo(0, 1e-9));
      expect(sailSoldQty(3, 0.2), 0);
    });

    test('프리미엄 잔량은 미리보기에서 바뀌지 않고 실제 판매 성공 때만 저장돼요', () {
      final e = makeEngine();
      e.state.warehouses.putIfAbsent('lisbon', () => {})['sugar'] = SailLot(30, 900);
      // +30% 기본 판매율 20%: 3상자면 0.6이라 0상자 팔리고 잔량 0.6이 남아요.
      final pv = e.previewSale(
          'lisbon', 'sugar', 3, SailPriceTier.premium30, SailDiffStrategy.none, t0);
      expect(pv.ok, isTrue, reason: pv.error);
      expect(pv.sold, 0);
      expect(pv.demandResidualAfter, closeTo(0.6, 1e-9));
      expect(e.state.premiumDemandResidual, isEmpty, reason: '미리보기는 저장하지 않아요');
      final sold = e.sellPriced(
          'lisbon', 'sugar', 3, SailPriceTier.premium30, SailDiffStrategy.none, t0);
      expect(sold.sale.sold, 0);
      expect(e.state.premiumDemandResidual.values.single, closeTo(0.6, 1e-9));
      // 연속 시도 감점이 풀린 뒤 다시 내놓으면 잔량 0.6 + 0.6 = 1.2라 1상자 팔려요.
      final later = t0 + 4 * kSailMsPerGameDay;
      final pv2 = e.previewSale(
          'lisbon', 'sugar', 3, SailPriceTier.premium30, SailDiffStrategy.none, later);
      expect(pv2.sold, 1);
      expect(pv2.demandResidualBefore, closeTo(0.6, 1e-9));
      expect(e.state.premiumDemandResidual.values.single, closeTo(0.6, 1e-9),
          reason: '미리보기만으로는 잔량이 그대로예요');
      final sold2 = e.sellPriced(
          'lisbon', 'sugar', 3, SailPriceTier.premium30, SailDiffStrategy.none, later);
      expect(sold2.sale.sold, 1);
      expect(e.state.premiumDemandResidual.values.single, closeTo(0.2, 1e-9));
    });

    test('새 저장 필드 왕복과 옛 저장 기본값', () {
      final e = makeEngine();
      e.state.companionFatigue['navigator'] = 55;
      e.state.crewFatigue['s1'] = 40;
      e.state.premiumDemandResidual['lisbon|sugar|30'] = 0.6;
      final back = SailState.fromJson(serialized(e));
      expect(back.companionFatigue['navigator'], 55);
      expect(back.crewFatigue['s1'], 40);
      expect(back.premiumDemandResidual['lisbon|sugar|30'], closeTo(0.6, 1e-9));
      expect(back.seasonStartAssets, kSailStartAssets);

      final old = serialized(makeEngine())
        ..remove('cfat')
        ..remove('sfat')
        ..remove('pdr')
        ..remove('ssa');
      final legacy = SailState.fromJson(old);
      expect(legacy.companionFatigue, isEmpty);
      expect(legacy.crewFatigue, isEmpty);
      expect(legacy.premiumDemandResidual, isEmpty);
      expect(legacy.seasonStartAssets, isNull);
    });
  });
}
