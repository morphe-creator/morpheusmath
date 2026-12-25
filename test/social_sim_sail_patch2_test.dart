// Patch 2: Lv1~2 변수 중립화, 바람 방향·몬순, 피로도 시간 흐름,
// 동료 기여 표시, 바이올렛 정보 품질, 첫 왕복 튜토리얼 배속,
// 순자산 기준 레벨 평가, 메인 기회 카드.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_contribution.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_core.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_fatigue.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_level_rules.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_pricing.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_voyage_progress.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_wind.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const t0 = 1798761600000;
const dayMs = kSailMsPerGameDay;

SailEngine atLevel(int level, {int seed = 73}) => SailEngine(
    SailEngine.newState(seed: seed, nowMs: t0, unlockedLevel: level));

SailPlan planTo(SailEngine e, String dest, {Map<String, int> cargo = const {}}) {
  final route = sailRoutesBetween('lisbon', dest)
      .firstWhere((r) => r.kind == SailRouteKind.sea);
  return SailPlan(
    origin: 'lisbon',
    dest: dest,
    routeId: route.id,
    shipId: e.state.ships.first.id,
    cargo: cargo,
    crew: const SailCrew(sailors: 6),
  );
}

void main() {
  group('Lv1 변수 중립화(계산에서도 중립)', () {
    test('계절·뉴스·압력·분쟁·브랜드가 가격에 들어가지 않아요', () {
      final e = atLevel(1);
      e.state.brand = 100; // 브랜드가 높아도 Lv1에서는 중립
      final q = e.quote('lisbon', 'sugar', t0 + 200 * dayMs);
      expect(q.parts!.season, 1.0);
      expect(q.parts!.news, 1.0);
      expect(q.parts!.pressure, 1.0);
      expect(q.parts!.conflict, 1.0);
      expect(q.seasonHint, isEmpty);
      expect(e.newsAt(t0 + 200 * dayMs), isNull);
      expect(e.brandGrade.saleMul, 1.0);
      expect(e.brandGrade.taxMul, 1.0);
      // 많이 사도 거래 압력이 쌓이지 않아요.
      final before = e.quote('lisbon', 'sugar', t0).buy;
      expect(e.buy('lisbon', 'sugar', 10, t0).ok, isTrue);
      expect(e.quote('lisbon', 'sugar', t0).buy, before);
      expect(e.state.market['lisbon']?['sugar'], isNull);
    });

    test('날씨·바람·습격·검문이 중립이고 항로가 사용 가능해요', () {
      final e = atLevel(1);
      final opts = e.routeOptions(
          'lisbon', 'london', const SailCrew(sailors: 6), 's1', t0);
      expect(opts, isNotEmpty);
      for (final o in opts) {
        expect(o.raidChance, 0);
        expect(o.customsChance, 0);
        expect(o.windLabel, isEmpty);
        expect(o.forecast.every((f) => f.weather == SailWeather.clear), isTrue);
      }
      expect(sailWeatherAt(1, SailRegion.indian, 100, weatherRiskOn: false),
          SailWeather.clear);
    });

    test('흥정·프리미엄·대출·복수 선박·카라반이 잠겨 있어요', () {
      final e = atLevel(1);
      final h = e.haggle('lisbon', 5, t0);
      expect(h.status, SailHaggleStatus.locked);
      expect(h.message, contains('Lv 2'));
      expect(e.state.haggleTries, 0);
      e.state.warehouses['lisbon'] = {'sugar': SailLot(10, 500)};
      final pv = e.previewSale('lisbon', 'sugar', 5,
          SailPriceTier.premium15, SailDiffStrategy.packaging, t0);
      expect(pv.ok, isFalse);
      expect(pv.error, contains('Lv 3'));
      expect(e.borrow(t0).ok, isFalse);
      expect(e.buyShip('lisbon', 'caravel', t0).ok, isFalse);
      final land = sailRoutesBetween('venice', 'london')
          .firstWhere((r) => r.kind == SailRouteKind.land);
      final errs = e.validate(
          SailPlan(
              origin: 'venice',
              dest: 'london',
              routeId: land.id,
              cargo: const {},
              crew: const SailCrew()),
          nowMs: t0);
      expect(errs.join(), contains('Lv 3'));
    });

    test('신뢰도는 변하지 않고 피로도는 쌓이지도 적용되지도 않아요', () {
      final e = atLevel(1);
      final trust0 = e.trustOf('lisbon');
      expect(e.buy('lisbon', 'sugar', 5, t0).ok, isTrue);
      expect(e.trustOf('lisbon'), trust0);
      e.state.hiredCompanions.add('navigator');
      e.state.companionFatigue['navigator'] = 90;
      expect(e.companionEffectiveStat('navigator'),
          e.companionStat('navigator').toDouble());
      final r = e.launch(planTo(e, 'london'), t0);
      expect(r.ok, isTrue, reason: r.error);
      e.sync(r.voyage!.arriveMs);
      expect(e.state.crewFatigue, isEmpty);
      expect(e.restAtLodging(t0).ok, isFalse);
    });

    test('소문 신선도는 숨기고 바이올렛 범위도 아직 없어요', () {
      final e = atLevel(1);
      expect(e.buyRumor('london', t0).ok, isTrue);
      final q = e.quote('london', 'sugar', t0 + 5 * dayMs);
      expect(q.buy, isNotNull);
      expect(q.infoAgeDays, isNull);
      expect(q.sellLow, isNull);
    });
  });

  group('Lv2 개방과 Lv3 잠금 유지', () {
    test('계절·뉴스·압력·날씨·바람·피로도·흥정이 열려요', () {
      final e = atLevel(2);
      expect(e.variableUnlocked(SailVariable.season), isTrue);
      expect(e.variableUnlocked(SailVariable.windDirection), isTrue);
      expect(e.variableUnlocked(SailVariable.fatigue), isTrue);
      expect(e.variableUnlocked(SailVariable.haggle), isTrue);
      final opts = e.routeOptions(
          'lisbon', 'london', const SailCrew(sailors: 6), 's1', t0);
      expect(opts.first.windLabel, isNotEmpty);
      // 약한 해적: 습격 확률이 Lv4보다 작아요.
      final e4 = atLevel(4);
      final o4 = e4.routeOptions(
          'lisbon', 'london', const SailCrew(sailors: 6), 's1', t0);
      expect(opts.first.raidChance, lessThan(o4.first.raidChance));
      expect(sailRaidRiskScale(2), 0.35);
      expect(sailRaidLossCap(2), 0.15);
    });

    test('프리미엄·대출·카라반·복수 선박은 Lv3까지 잠겨요', () {
      final e = atLevel(2);
      expect(e.borrow(t0).ok, isFalse);
      expect(e.buyShip('lisbon', 'caravel', t0).ok, isFalse);
      e.state.warehouses['lisbon'] = {'sugar': SailLot(10, 500)};
      expect(
          e
              .previewSale('lisbon', 'sugar', 5, SailPriceTier.premium30,
                  SailDiffStrategy.none, t0)
              .ok,
          isFalse);
    });
  });

  group('바람 방향·몬순', () {
    test('속도 배율은 0.75~1.25로 제한돼요', () {
      for (final route in kSailRoutes) {
        for (final season in SailSeason.values) {
          final w = sailWindForRoute(route, route.a, season: season, seed: 7);
          expect(w.speedMul, inInclusiveRange(0.75, 1.25));
          expect(w.daysMul, closeTo(1 / w.speedMul, 1e-9));
        }
      }
    });

    test('인도양 몬순은 계절에 따라 방향이 뒤집혀요', () {
      final summer = sailWindVector(SailRegion.indian, SailSeason.summer);
      final winter = sailWindVector(SailRegion.indian, SailSeason.winter);
      expect(summer.x, greaterThan(0));
      expect(winter.x, lessThan(0));
      final eaSummer = sailWindVector(SailRegion.eastAsia, SailSeason.summer);
      final eaWinter = sailWindVector(SailRegion.eastAsia, SailSeason.winter);
      expect(eaSummer.y, greaterThan(0));
      expect(eaWinter.y, lessThan(0));
    });

    test('같은 항로라도 방향이 반대면 순풍·역풍이 뒤집혀요', () {
      final route = sailRoute('cal-mal-safe');
      final east = sailWindForRoute(route, 'calicut',
          season: SailSeason.summer, seed: 3);
      final west = sailWindForRoute(route, 'malacca',
          season: SailSeason.summer, seed: 3);
      expect(east.dot, greaterThan(west.dot));
      expect(east.monsoon, isTrue);
    });

    test('아미나 유효 능력치가 높을수록 예보 신뢰도가 올라요', () {
      final low = sailWindForecastReliability(navigatorEffectiveStat: 1);
      final high = sailWindForecastReliability(navigatorEffectiveStat: 12);
      expect(high, greaterThan(low));
      expect(high, lessThanOrEqualTo(0.97));
    });
  });

  group('피로도 누적·회복 시간 흐름', () {
    test('항해 정산 때 쌓이고 정박·숙소 휴식으로 회복해요', () {
      final e = atLevel(2);
      e.state.hiredCompanions.add('navigator');
      e.state.companionFatigue['navigator'] = 80;
      e.state.crewFatigue['s1'] = 80;
      final r = e.launch(planTo(e, 'london'), t0);
      expect(r.ok, isTrue, reason: r.error);
      e.sync(r.voyage!.arriveMs);
      final afterVoyage = e.state.crewFatigue['s1'] ?? 0;
      expect(afterVoyage, greaterThan(0));
      expect(e.state.companionFatigue['navigator'], greaterThan(0));
      // 항구 정박 1게임일 = 12 회복.
      e.sync(r.voyage!.arriveMs + dayMs);
      final afterPort = e.state.crewFatigue['s1'] ?? 0;
      expect(afterPort, closeTo(afterVoyage - 12, 1.5));
      // 숙소 휴식 1게임일 = 25 회복(정상 성능까지만).
      expect(e.restAtLodging(r.voyage!.arriveMs + dayMs).ok, isTrue);
      e.sync(r.voyage!.arriveMs + 2 * dayMs);
      final afterLodging = e.state.crewFatigue['s1'] ?? 0;
      expect(afterLodging, lessThan(afterPort));
      expect(sailFatigueMultiplier(0), 1.0);
      expect(sailFatigueAfterRest(5, restDays: 10, lodging: true), 0);
    });

    test('빠른 재출항은 피로도를 더 쌓아요', () {
      final e = atLevel(2);
      final r1 = e.launch(planTo(e, 'london'), t0);
      e.sync(r1.voyage!.arriveMs);
      final plan2 = SailPlan(
        origin: 'london',
        dest: 'lisbon',
        routeId: sailRoutesBetween('london', 'lisbon').first.id,
        shipId: 's1',
        cargo: const {},
        crew: const SailCrew(sailors: 6),
      );
      final r2 = e.launch(plan2, r1.voyage!.arriveMs + 1000);
      expect(r2.ok, isTrue, reason: r2.error);
      expect(r2.voyage!.quickTurnaround, isTrue);
    });
  });

  group('동료 기여 표시', () {
    test('매입(이네스)·판매(마테오)·소문(바이올렛) 기여가 금액으로 나와요', () {
      final e = atLevel(4);
      e.state.hiredCompanions.addAll(['negotiator', 'accountant', 'secretary']);
      e.studyS = {'negotiator': 10, 'accountant': 10, 'secretary': 10};
      final buy = e.buy('lisbon', 'sugar', 10, t0);
      expect(buy.ok, isTrue);
      expect(buy.contributions.single.companionId, 'negotiator');
      expect(buy.contributions.single.amount, greaterThan(0));
      final sell = e.sell('lisbon', 'sugar', 10, t0);
      expect(sell.contributions.single.companionId, 'accountant');
      expect(sell.contributions.single.amount, greaterThan(0));
      final rumor = e.buyRumor('london', t0);
      expect(rumor.contributions.single.companionId, 'secretary');
      expect(rumor.contributions.single.amount, greaterThan(0));
    });

    test('출항 기여 스냅샷이 정산서까지 이어져요', () {
      final e = atLevel(4);
      e.state.hiredCompanions.addAll(['navigator', 'guard', 'secretary']);
      e.studyS = {'navigator': 5, 'guard': 5, 'secretary': 5};
      e.buy('lisbon', 'sugar', 5, t0);
      expect(e.buyRumor('london', t0).ok, isTrue);
      final plan = planTo(e, 'london', cargo: const {'sugar': 5});
      final est = e.estimate(plan, t0);
      expect(est.contributions.map((c) => c.companionId),
          containsAll(['navigator', 'guard', 'secretary']));
      expect(est.netLow, isNotNull);
      final r = e.launch(plan, t0);
      expect(r.voyage!.contributions, isNotEmpty);
      final voyage = r.voyage!;
      e.sync(voyage.arriveMs);
      if (voyage.encounterPending) e.resolvePendingEncountersAuto(voyage.arriveMs);
      e.sync(voyage.arriveMs + 1);
      expect(voyage.settlement!.contributions, isNotEmpty);
      // JSON 왕복에서도 기여가 남아요.
      final back = SailState.fromJson(
          jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>);
      expect(back.voyages.first.settlement!.contributions, isNotEmpty);
    });
  });

  group('바이올렛 정보 품질', () {
    test('C 할인, B 신선도·범위, A 뉴스 선행 확인', () {
      final e = atLevel(2);
      e.state.hiredCompanions.add('secretary');
      e.studyS = {'secretary': 0};
      expect(e.crewPerks.violetTier, 'C');
      e.buyRumor('london', t0);
      var q = e.quote('london', 'sugar', t0 + dayMs);
      expect(q.infoAgeDays, isNotNull);
      expect(q.sellLow, isNull);
      e.studyS = {'secretary': 4};
      expect(e.crewPerks.violetTier, 'B');
      q = e.quote('london', 'sugar', t0 + dayMs);
      expect(q.sellLow, isNotNull);
      expect(q.sellHigh, greaterThan(q.sellLow!));
      e.studyS = {'secretary': 8};
      expect(e.crewPerks.violetTier, 'A');
      // 다음 뉴스 구간 하루 전이면 선행 확인이 가능해요(없을 수도 있어요).
      final day = e.dayAt(t0);
      final nextEpoch =
          ((day / kSailNewsEpochDays).floor() + 1) * kSailNewsEpochDays;
      final previewAt = t0 + ((nextEpoch - day - 0.5) * dayMs).round();
      final preview = e.violetNextNewsPreview(previewAt);
      expect(preview?.type, sailNewsAt(e.state.seed, nextEpoch.toDouble())?.type);
      final actual = sailNewsAt(e.state.seed, nextEpoch.toDouble());
      expect(preview?.epoch, actual?.epoch);
      expect(preview?.portId, actual?.portId);
      expect(preview?.goodId, actual?.goodId);
      expect(preview?.region, actual?.region);
    });

    test('피로도가 높으면 정보 품질이 떨어져요', () {
      final e = atLevel(2);
      e.state.hiredCompanions.add('secretary');
      e.studyS = {'secretary': 8};
      final fresh = e.effectiveCrewPerks.violetInfoQuality;
      e.state.companionFatigue['secretary'] = 90;
      expect(e.effectiveCrewPerks.violetInfoQuality, lessThan(fresh));
    });
  });

  group('첫 왕복 튜토리얼 배속', () {
    test('첫 두 해상 항해만 압축되고 비용·게임 일은 그대로예요', () {
      final e = atLevel(1);
      e.startOnboarding();
      final plan = planTo(e, 'london');
      final est = e.estimate(plan, t0);
      final r1 = e.launch(plan, t0);
      expect(r1.ok, isTrue, reason: r1.error);
      final v1 = r1.voyage!;
      expect(v1.timeScale, lessThan(1));
      final realMinutes = (v1.arriveMs - v1.launchMs) / 60000;
      expect(realMinutes, lessThanOrEqualTo(7.5));
      expect(v1.plannedDays, est.plannedDays);
      expect(v1.prepaid, est.prepaid);
      e.sync(v1.arriveMs);
      final back = SailPlan(
        origin: 'london',
        dest: 'lisbon',
        routeId: sailRoutesBetween('london', 'lisbon').first.id,
        shipId: 's1',
        cargo: const {},
        crew: const SailCrew(sailors: 6),
      );
      final r2 = e.launch(back, v1.arriveMs + 1000);
      expect(r2.voyage!.timeScale, lessThan(1));
      e.sync(r2.voyage!.arriveMs);
      final r3 = e.launch(planTo(e, 'london'), r2.voyage!.arriveMs + 1000);
      expect(r3.voyage!.timeScale, 1.0);
    });
  });

  group('순자산 기준 레벨 평가', () {
    test('Lv1→2는 레벨 수익 500 + 정산 항해 3회가 모두 필요해요', () {
      final e = atLevel(1);
      e.state.voyageProgress = e.state.voyageProgress
          .copyWith(settledVoyagesInLevel: 3);
      e.devAddGold(1000); // 외부 투입금은 레벨 수익에서 빠져요.
      expect(e.level, 1);
      e.state.gold += 600; // 실제 순자산 증가분
      e.sync(t0 + 1000);
      expect(e.level, 2);
      // 손실이 나도 다시 잠기지 않아요.
      e.state.gold = 0;
      e.sync(t0 + 2000);
      expect(e.level, 2);
    });

    test('Lv2→3, Lv3→4도 순자산으로 열려요', () {
      final e2 = atLevel(2);
      e2.state.voyageProgress =
          e2.state.voyageProgress.copyWith(settledVoyagesInLevel: 6);
      e2.state.gold += 2600;
      e2.sync(t0 + 1000);
      expect(e2.level, 3);
      final e3 = atLevel(3);
      e3.state.voyageProgress =
          e3.state.voyageProgress.copyWith(settledVoyagesInLevel: 8);
      e3.state.gold += 7600;
      e3.sync(t0 + 1000);
      expect(e3.level, 4);
    });

    test('Patch 2 이전 저장에서 플레이하던 사용자는 기능을 유지해요', () {
      final legacy = SailEngine.newState(seed: 5, nowMs: t0);
      legacy.voyageProgress =
          const SailVoyageProgress(net: 100, rulesVersion: 1);
      legacy.trades = 3;
      legacy.debt = 1200;
      final e = SailEngine(legacy);
      expect(e.level, greaterThanOrEqualTo(3));
      expect(e.borrow(t0).ok, isTrue);
      expect(e.state.voyageProgress.rulesVersion, kSailLevelRulesVersion);
      expect(e.state.voyageProgress.levelStartNetAssets, isNotNull);
    });

    test('시즌이 바뀌어도 열린 레벨은 유지되고 기준점만 다시 잡혀요', () {
      final e = atLevel(3);
      e.startNextSeason(t0 + 1000);
      expect(e.level, 3);
      expect(e.state.voyageProgress.levelStartNetAssets, kSailStartAssets);
      expect(e.state.voyageProgress.externalInjections, 0);
    });
  });

  group('메인 기회 카드', () {
    test('기회·위험·정보·화물·기여 칩이 한 장에 압축돼요', () {
      final e = atLevel(2);
      e.state.hiredCompanions.add('navigator');
      e.buy('lisbon', 'sugar', 5, t0);
      e.buyRumor('london', t0);
      final card = e.opportunityCard('lisbon', t0);
      expect(card.headline, contains('기회'));
      expect(card.riskLabel, contains('위험'));
      expect(card.cargoLabel, contains('화물'));
      expect(card.infoLabel, isNotEmpty);
      if (card.netLow != null) {
        expect(card.netHigh, greaterThan(card.netLow!));
        expect(card.perDay, isNotNull);
      }
    });
  });

  group('기여 표시 모델', () {
    test('금액·시간·확률을 분리해 보여 줘요', () {
      const c = SailContribution(
        companionId: 'guard',
        label: '습격 확률 감소',
        probabilityDelta: -0.05,
      );
      expect(c.displayText, contains('라시드'));
      expect(c.displayText, contains('−5%p'));
      final back = SailContribution.fromJson(c.toJson());
      expect(back.probabilityDelta, -0.05);
    });
  });
}
