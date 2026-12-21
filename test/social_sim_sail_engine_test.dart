// 「대항해 모페 거상」 엔진 단위 테스트(순수 Dart 엔진, 위젯 없음).
// 가격·비용·신뢰도·흥정·계절·날씨·경로 위험·시간 경과·정산·알림·저장을 검증하고,
// 정산은 테스트 안에서 처음부터 다시 계산한 값과 한 푼까지 대조해요.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_core.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_voyage_sim.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const int t0 = 1767225600000; // 2026-01-01 00:00 UTC 근처 고정 시각
const int day = kSailMsPerGameDay;

SailEngine fresh({int seed = 42}) => SailEngine(SailEngine.newState(seed: seed, nowMs: t0));

// ── 독립 재계산(엔진 코드를 쓰지 않고 규칙만으로) ──
double refRole(SailGoodRole r) => switch (r) {
      SailGoodRole.producer => 0.55,
      SailGoodRole.consumer => 1.65,
      SailGoodRole.neutral => 1.1,
    };

int refUnit(int seed, String port, String good, double d, double p, {required bool buying}) {
  final g = kSailGoods.firstWhere((x) => x.id == good);
  final pt = kSailPorts.firstWhere((x) => x.id == port);
  final role = pt.produces.contains(good)
      ? SailGoodRole.producer
      : (pt.demands.contains(good) ? SailGoodRole.consumer : SailGoodRole.neutral);
  final season = SailSeason.values[(d.floor() % 360) ~/ 90];
  final eff = kSailSeasonTable[good]?[season];
  final prod = eff?.producer ?? 1.0, cons = eff?.consumer ?? 1.0;
  final sf = role == SailGoodRole.producer ? prod : (role == SailGoodRole.consumer ? cons : (prod + cons) / 2);
  final nf = sailNewsAt(seed, d)?.priceFactor(port, good) ?? 1.0;
  final pf = 1 + 0.5 * p.clamp(-0.6, 0.8);
  final v = g.basePrice * refRole(role) * sf * nf * pf;
  return math.max(1, (buying ? v : v * 0.9).round());
}

int refTradeTotal(int seed, String port, String good, double d, double p0, int qty, {required bool buying}) {
  final depth = kSailGoods.firstWhere((x) => x.id == good).depth;
  var p = p0, sum = 0;
  for (var i = 0; i < qty; i++) {
    sum += refUnit(seed, port, good, d, p, buying: buying);
    p += (buying ? 1 : -1) / depth;
  }
  return sum;
}

double refPressure(SailMarketCell c, double d) =>
    d <= c.day ? c.pressure : c.pressure * math.pow(0.5, (d - c.day) / 3).toDouble();

/// 비용 합계를 규칙만으로 다시 계산.
int refCosts(SailEngine e, SailVoyage v) {
  final ship = e.shipById(v.shipId);
  final caravan = ship == null;
  final route = kSailRoutes.firstWhere((r) => r.id == v.routeId);
  final billed = math.max(1, v.actualDays.ceil());
  final prepaidDays = v.plannedDays + v.marginDays;
  final c = v.crew;
  final persons = caravan ? c.guards + c.navigators : c.sailors + c.navigators + c.guards;
  final crates = v.cargo.values.fold(0, (a, b) => a + b);
  var sum = 0;
  if (v.autoSell) sum += v.cargoCost.values.fold(0, (a, b) => a + b);
  if (!v.freeDeparture) sum += c.sailors * 10 + c.navigators * 40 + c.guards * 20;
  sum += (c.sailors * 3 + c.navigators * 12 + c.guards * 6) * billed;
  if (!v.freeDeparture) sum += persons * 2 * prepaidDays;
  if (!caravan) sum += kSailShipTypes.firstWhere((t) => t.id == ship.typeId).upkeep * billed;
  if (caravan) sum += 30 + crates * billed;
  sum += route.tollPerCrate * crates;
  final taxBase = caravan ? 20 : kSailShipTypes.firstWhere((t) => t.id == ship.typeId).taxBase;
  sum += (taxBase * kSailPorts.firstWhere((p) => p.id == v.dest).taxMul).round();
  if (billed > prepaidDays) sum += (billed - prepaidDays) * persons * 2 * 2;
  for (final ev in v.events) {
    if (ev.type == SailVoyageEventType.customsCheck) sum += ev.amount;
    if (ev.type == SailVoyageEventType.guardsRepelled) sum += 5 * c.guards;
  }
  return sum;
}

SailPlan planFrom(SailEngine e, String from, String to, String routeId,
    {String? shipId, Map<String, int> cargo = const {}, SailCrew? crew, int margin = 1, bool autoSell = true}) {
  final ship = e.shipById(shipId);
  final minCrew = ship == null ? 0 : sailShipType(ship.typeId).minCrew;
  return SailPlan(
    origin: from,
    dest: to,
    routeId: routeId,
    shipId: shipId,
    cargo: cargo,
    crew: crew ?? SailCrew(sailors: minCrew),
    marginDays: margin,
    autoSell: autoSell,
  );
}

void main() {
  test('첫 출항 세 번 무료, 실패 제외, 정산과 재접속 및 시즌 전환 유지', () {
    var e = fresh();
    var now = t0;
    const go = 'lis-lon-safe';
    SailPlan next({int sailors = 8}) {
      final from = e.state.ships.single.portId!;
      return planFrom(e, from, from == 'lisbon' ? 'london' : 'lisbon', go,
          shipId: 's1', crew: SailCrew(sailors: sailors), autoSell: false);
    }
    expect(e.launch(next(sailors: 0), now).voyage, isNull);
    expect(e.state.seaDepartures, 0);
    for (var used = 0; used < 3; used++) {
      e.state.gold = 0;
      final plan = next();
      final estimate = e.estimate(plan, now);
      expect(estimate.ok, isTrue);
      expect(estimate.prepaid, 0);
      expect(estimate.freeDeparturesRemaining, 3 - used);
      final v = e.launch(plan, now).voyage!;
      expect(v.freeDeparture, isTrue);
      expect(e.state.gold, 0);
      final saved = e.state.toJson();
      e = SailEngine(SailState.fromJson(saved));
      final reloaded = e.state.voyages.last;
      expect(reloaded.freeDeparture, isTrue);
      expect(e.state.seaDepartures, used + 1);
      saved.remove('seaDepartures');
      expect(SailState.fromJson(saved).seaDepartures, used + 1);
      now = reloaded.arriveMs + 1;
      e.sync(now);
      final costs = reloaded.settlement!.ledger;
      expect(costs.costOf('hire'), 0);
      expect(costs.costOf('supplies'), 0);
      expect(costs.costOf('wages'), greaterThan(0));
      expect(costs.costOf('tax'), greaterThan(0));
    }
    e.startNextSeason(now);
    e.state.gold = 0;
    final plan = next();
    expect(e.estimate(plan, now).freeDeparturesRemaining, 0);
    expect(e.estimate(plan, now).prepaid, greaterThan(0));
    expect(e.launch(plan, now).voyage, isNull);
    e.state.gold = 5000;
    final due = e.estimate(plan, now).prepaid;
    expect(e.launch(plan, now).voyage!.freeDeparture, isFalse);
    expect(e.state.gold, 5000 - due);
  });

  group('시계·계절', () {
    test('현실 10분 = 게임 1일, 90일마다 계절이 바뀌고 1년은 360일', () {
      expect(SailClock.gameDay(t0, t0 + 10 * 60 * 1000), 1.0);
      expect(SailClock.seasonOf(0), SailSeason.spring);
      expect(SailClock.seasonOf(89.9), SailSeason.spring);
      expect(SailClock.seasonOf(90), SailSeason.summer);
      expect(SailClock.seasonOf(180), SailSeason.autumn);
      expect(SailClock.seasonOf(270), SailSeason.winter);
      expect(SailClock.seasonOf(360), SailSeason.spring);
      expect(SailClock.calendar(361.5).label, '2년차 봄 2일');
      // 한 시즌(현실 7일) = 게임 1008일 → 계절 변화 11번
      expect(kSailSeasonRealMs / kSailMsPerGameDay, 1008);
    });

    test('시계를 되감으면 무시하고 진행을 되돌리지 않아요', () {
      final e = fresh();
      e.sync(t0 + 5 * day);
      final r = e.sync(t0 + 2 * day);
      expect(r.clockRewound, isTrue);
      expect(e.state.lastSeenMs, t0 + 5 * day);
      expect(e.virtualNow(t0), t0 + 5 * day);
    });
  });

  group('시세·수요공급·계절', () {
    test('특산 항구는 싸고 수요 항구는 비싸요', () {
      expect(sailRawPrice('calicut', 'pepper'), 40 * 0.55);
      expect(sailRawPrice('lisbon', 'pepper'), 40 * 1.65);
      expect(sailRawPrice('venice', 'tea'), 45 * 1.1);
    });

    test('계절: 겨울엔 모직물·차 수요가 뛰고 봄 햇차·가을 설탕은 공급이 늘어 싸져요', () {
      expect(sailSeasonFactor('wool', SailSeason.winter, SailGoodRole.consumer), 1.3);
      expect(sailSeasonFactor('wool', SailSeason.summer, SailGoodRole.consumer), 0.85);
      expect(sailSeasonFactor('tea', SailSeason.winter, SailGoodRole.consumer), 1.25);
      expect(sailSeasonFactor('tea', SailSeason.spring, SailGoodRole.producer), 0.8);
      expect(sailSeasonFactor('sugar', SailSeason.autumn, SailGoodRole.producer), 0.8);
      expect(sailSeasonFactor('pepper', SailSeason.summer, SailGoodRole.producer), 1.15);
      expect(sailSeasonFactor('silver', SailSeason.winter, SailGoodRole.consumer), 1.0);
      // 실제 가격도 계절에 따라 달라져요(뉴스 영향이 없는 날을 골라 비교).
      const seed = 42;
      double? summerDay, winterDay;
      for (var d = 90; d < 3600; d++) {
        final n = sailNewsAt(seed, d.toDouble());
        final clean = n == null || n.priceFactor('lisbon', 'wool') == 1.0;
        if (!clean) continue;
        final s = SailClock.seasonOf(d.toDouble());
        if (s == SailSeason.summer) summerDay ??= d.toDouble();
        if (s == SailSeason.winter) winterDay ??= d.toDouble();
      }
      final summer = sailBuyUnit(seed, 'lisbon', 'wool', summerDay!, 0);
      final winter = sailBuyUnit(seed, 'lisbon', 'wool', winterDay!, 0);
      expect(winter, greaterThan(summer));
      expect(winter, refUnit(seed, 'lisbon', 'wool', winterDay, 0, buying: true));
    });

    test('나라 정보에 지금 계절 시세 힌트가 보여요', () {
      final e = fresh();
      final q = e.quote('london', 'tea', t0 + 280 * day); // 겨울
      expect(e.seasonAt(t0 + 280 * day), SailSeason.winter);
      expect(q.seasonHint, contains('겨울'));
      expect(q.seasonHint, contains('차'));
    });

    test('많이 사면 값이 오르고, 3일 지나면 압력이 절반으로 회복돼요', () {
      final e = fresh();
      final before = e.quote('lisbon', 'sugar', t0).buy!;
      expect(e.buy('lisbon', 'sugar', 30, t0).ok, isTrue);
      final after = e.quote('lisbon', 'sugar', t0).buy!;
      expect(after, greaterThan(before));
      final c = e.state.cell('lisbon', 'sugar');
      expect(c.pressureAt(c.day + 3), closeTo(c.pressure / 2, 1e-9));
      final later = e.quote('lisbon', 'sugar', t0 + 30 * day).buy!;
      expect(later, lessThan(after));
    });

    test('파는 값 = 사는 값의 90%(상인 몫), 많이 팔수록 값이 떨어져요', () {
      expect(sailSellUnit(1, 'london', 'tea', 0, 0), (45 * 1.65 * 0.9).round());
      final a = sailTradeTotal(seed: 1, portId: 'london', goodId: 'tea', gameDay: 0, startPressure: 0, qty: 10, buying: false);
      expect(a.total, lessThan(10 * sailSellUnit(1, 'london', 'tea', 0, 0)));
      expect(a.endPressure, closeTo(-10 / 45, 1e-9));
    });

    test('뉴스(풍년·유행·전쟁·해적·폭풍 경보)는 기간마다 결정론적으로 정해져요', () {
      expect(sailNewsForEpoch(7, 0), isNull);
      final types = <SailNewsType>{};
      for (var ep = 1; ep < 200; ep++) {
        final n = sailNewsForEpoch(7, ep)!;
        expect(sailNewsForEpoch(7, ep)!.headline, n.headline);
        types.add(n.type);
        if (n.type == SailNewsType.bumper) expect(sailPort(n.portId!).produces, contains(n.goodId));
        if (n.type == SailNewsType.fad) expect(sailPort(n.portId!).demands, contains(n.goodId));
      }
      expect(types, SailNewsType.values.toSet());
    });
  });

  group('거래·신뢰도·흥정', () {
    test('사면 창고·원가가 늘고 금화가 그만큼 줄어요, 팔면 이윤이 계산돼요', () {
      final e = fresh();
      final g0 = e.state.gold;
      final r = e.buy('lisbon', 'sugar', 20, t0);
      expect(r.total, refTradeTotal(42, 'lisbon', 'sugar', 0, 0, 20, buying: true));
      expect(e.state.gold, g0 - r.total);
      expect(e.state.lot('lisbon', 'sugar').qty, 20);
      expect(e.state.lot('lisbon', 'sugar').cost, r.total);
      final s = e.sell('lisbon', 'sugar', 5, t0);
      expect(s.realizedProfit, s.total - (r.total * 5 / 20).round());
    });

    test('상관이 없는 항구에서는 거래할 수 없어요', () {
      final e = fresh();
      expect(e.buy('london', 'wool', 1, t0).ok, isFalse);
      expect(e.quote('london', 'wool', t0).buy, isNull);
      expect(e.buyRumor('london', t0).ok, isTrue);
      expect(e.quote('london', 'wool', t0).buy, isNotNull);
    });

    test('꾸준히 거래하면 신뢰도↑, 같은 품목을 경쟁 항구와 거래하면 기존 거래국 신뢰도↓', () {
      final e = fresh();
      e.state.posts.addAll(['alexandria']);
      final lis0 = e.trustOf('lisbon');
      e.buy('lisbon', 'sugar', 10, t0);
      expect(e.trustOf('lisbon'), greaterThan(lis0));
      final lis1 = e.trustOf('lisbon');
      final r = e.buy('alexandria', 'sugar', 10, t0); // 둘 다 설탕 특산 항구
      expect(r.rivalsHurt, ['리스본']);
      expect(e.trustOf('lisbon'), lis1 - 1);
    });

    test('구매 신뢰도는 상자 수와 기본 단가를 반영하고 분할 결제와 무관하다', () {
      final bulk = fresh();
      final split = fresh();
      final costly = fresh(seed: 900);
      final before = bulk.trustOf('lisbon');
      final result = bulk.buy('lisbon', 'sugar', 8, t0);
      expect(result.ok, isTrue);
      expect(result.trustGain, 0.8);

      num splitGain = 0;
      for (final quantity in [1, 2, 5]) {
        final item = split.buy('lisbon', 'sugar', quantity, t0);
        expect(item.ok, isTrue);
        splitGain += item.trustGain;
      }
      expect(splitGain, closeTo(0.8, 0.00000001));
      expect(split.trustScoreOf('lisbon'), before + 0.8);
      expect(bulk.trustScoreOf('lisbon'), split.trustScoreOf('lisbon'));
      expect(SailState.fromJson(bulk.state.toJson()).trust['lisbon'], before + 0.8);

      final otherGoods = costly.buy('lisbon', 'silk', 8, t0);
      expect(otherGoods.ok, isTrue);
      expect(otherGoods.total, isNot(result.total));
      expect(otherGoods.trustGain, 1.2);
    });

    test('구매 신뢰도는 100 상한을 지키고 실패한 구매는 반영하지 않는다', () {
      final e = fresh();
      e.state.trust['lisbon'] = 99.8;
      final capped = e.buy('lisbon', 'sugar', 8, t0);
      expect(capped.ok, isTrue);
      expect(capped.trustGain, 0.2);
      expect(e.trustOf('lisbon'), 100);
      expect(e.buy('lisbon', 'sugar', 1, t0).trustGain, 0);

      e.state.trust['lisbon'] = 72;
      e.state.gold = 0;
      final failed = e.buy('lisbon', 'sugar', 8, t0);
      expect(failed.ok, isFalse);
      expect(failed.trustGain, 0);
      expect(e.trustOf('lisbon'), 72);
    });

    test('흥정: 신뢰도가 높을수록 성공 확률↑, 단계가 높을수록 신뢰도가 더 필요해요', () {
      final e = fresh();
      e.state.trust['lisbon'] = 20;
      final low5 = e.haggleChance('lisbon', 5);
      expect(e.haggleChance('lisbon', 10), 0.05);
      expect(e.haggleChance('lisbon', 15), 0.03);
      e.state.trust['lisbon'] = 80;
      expect(e.haggleChance('lisbon', 5), greaterThan(low5));
      expect(e.haggleChance('lisbon', 15), closeTo(0.35, 1e-9));
    });

    test('흥정 성공 → 다음 거래만 할인, 거절 → 신뢰도 −3·하루 잠김', () {
      final e = fresh();
      e.state.trust['lisbon'] = 100;
      var h = SailHaggleState.none;
      for (var i = 0; i < 30 && h.status != SailHaggleStatus.success; i++) {
        h = e.haggle('lisbon', 5, t0);
        e.state.haggleLocks.clear();
      }
      expect(h.status, SailHaggleStatus.success);
      final pv = e.previewTrade('lisbon', 'timber', 10, true, t0);
      final r = e.buy('lisbon', 'timber', 10, t0);
      expect(r.discountPct, 5);
      expect(r.total, (pv.total * 0.95).round());
      expect(e.pendingDiscount('lisbon', t0), 0); // 한 번 쓰면 사라져요

      final e2 = fresh();
      e2.state.trust['lisbon'] = 10;
      final t = e2.trustOf('lisbon');
      SailHaggleState h2 = SailHaggleState.none;
      for (var i = 0; i < 50; i++) {
        e2.state.haggleLocks.clear();
        e2.state.trust['lisbon'] = 10;
        h2 = e2.haggle('lisbon', 15, t0);
        if (h2.status == SailHaggleStatus.refused) break;
      }
      expect(h2.status, SailHaggleStatus.refused);
      expect(e2.trustOf('lisbon'), t - 3);
      expect(e2.haggle('lisbon', 5, t0).status, SailHaggleStatus.locked);
      expect(e2.haggle('lisbon', 5, t0 + 2 * day).status, isNot(SailHaggleStatus.locked));
    });
  });

  group('날씨', () {
    test('항해사는 나쁜 날씨 페널티를 1명당 30%씩 줄여요', () {
      expect(sailEffectiveSpeed(SailWeather.storm, 0), closeTo(0.45, 1e-9));
      expect(sailEffectiveSpeed(SailWeather.storm, 1), closeTo(1 - 0.55 * 0.7, 1e-9));
      expect(sailEffectiveSpeed(SailWeather.storm, 2), closeTo(1 - 0.55 * 0.4, 1e-9));
      expect(sailEffectiveSpeed(SailWeather.tailwind, 2), 1.3);
      expect(sailStormDamageRate(0), 0.06);
      expect(sailStormDamageRate(2), closeTo(0.024, 1e-9));
      expect(sailForecastAccuracy(0), 0.65);
      expect(sailForecastAccuracy(2), closeTo(0.89, 1e-9));
    });

    test('여름 인도양은 몬순 폭풍, 겨울 알프스는 눈보라, 여름 사막은 모래폭풍이 잦아요', () {
      int count(SailRegion r, SailSeason s, SailWeather w) {
        var n = 0;
        for (var d = 0; d < 3600; d++) {
          if (SailClock.seasonOf(d.toDouble()) != s) continue;
          if (sailWeatherAt(3, r, d) == w) n++;
        }
        return n;
      }

      expect(count(SailRegion.indian, SailSeason.summer, SailWeather.storm),
          greaterThan(count(SailRegion.indian, SailSeason.winter, SailWeather.storm) * 3));
      expect(count(SailRegion.alps, SailSeason.winter, SailWeather.snowstorm),
          greaterThan(count(SailRegion.alps, SailSeason.spring, SailWeather.snowstorm) * 2));
      expect(count(SailRegion.alps, SailSeason.summer, SailWeather.snowstorm), 0);
      expect(count(SailRegion.desert, SailSeason.summer, SailWeather.sandstorm),
          greaterThan(count(SailRegion.desert, SailSeason.winter, SailWeather.sandstorm) * 2));
    });

    test('예보는 항해사가 많을수록 실제 날씨와 더 자주 맞아요', () {
      double hit(int nav) {
        var ok = 0;
        for (var d = 0; d < 2000; d++) {
          if (sailForecastAt(5, SailRegion.atlantic, d, nav) == sailWeatherAt(5, SailRegion.atlantic, d)) ok++;
        }
        return ok / 2000;
      }

      expect(hit(0), closeTo(0.65, 0.05));
      expect(hit(2), greaterThan(hit(0) + 0.15));
    });

    test('폭풍이 잦은 지름길은 항해 기간이 들쭉날쭉하고, 항해사가 있으면 덜 늦어요', () {
      final route = sailRoute('lis-lon-short');
      final t = SailTransport.ship(SailShip(id: 'x', typeId: 'sloop', name: 'x'));
      double avg(int nav) {
        var sum = 0.0;
        for (var i = 0; i < 300; i++) {
          final s = sailSimulateVoyage(
            seed: 11,
            voyageId: 'w$i',
            route: route,
            from: 'lisbon',
            to: 'london',
            launchDay: 270.0 + i, // 겨울~봄
            launchMs: t0,
            t: t,
            crew: SailCrew(sailors: 6, navigators: nav),
            cargo: const {'sugar': 40},
            cargoCostTotal: 800,
            marginDays: 1,
          );
          sum += s.actualDays;
        }
        return sum / 300;
      }

      final base = sailBaseDays(route, t, const SailCrew(sailors: 6));
      expect(avg(0), greaterThan(base));
      expect(avg(2), lessThan(avg(0)));
    });
  });

  group('경로·위험도', () {
    test('해로 vs 육로: 알프스 카라반은 빠르지만 통행세·검문이 있고, 바닷길은 멀어요', () {
      final land = sailRoute('ven-lon-land');
      final sea = sailRoute('ven-lon-sea');
      final sloop = SailTransport.ship(SailShip(id: 'x', typeId: 'sloop', name: 'x'));
      const crew = SailCrew(sailors: 6);
      expect(sailBaseDays(land, SailTransport.caravanSpec, const SailCrew()),
          lessThan(sailBaseDays(sea, sloop, crew)));
      expect(land.tollPerCrate, greaterThan(0));
      expect(land.customsRisk, greaterThan(0));
      expect(sea.tollPerCrate, 0);
      // 안전 항로 vs 지름길
      final safe = sailRoute('cal-mal-safe'), short = sailRoute('cal-mal-short');
      expect(short.length, lessThan(safe.length));
      expect(short.raidRisk, greaterThan(safe.raidRisk));
    });

    test('호위병은 습격 확률·피해를 줄이고 방어 확률을 높여요', () {
      final r = sailRoute('cal-mal-short');
      final t = SailTransport.ship(SailShip(id: 'x', typeId: 'sloop', name: 'x'));
      expect(sailRaidChance(r, const SailCrew(guards: 0), t, null), closeTo(0.3, 1e-9));
      expect(sailRaidChance(r, const SailCrew(guards: 4), t, null), closeTo(0.3 * 0.6, 1e-9));
      expect(sailDefendChance(const SailCrew(guards: 4), t), closeTo(0.58, 1e-9));
      expect(sailRaidLossRate(const SailCrew(guards: 4), t), closeTo(0.28, 1e-9));
      expect(sailRaidLossRate(const SailCrew(guards: 0), t), 0.4);
    });

    test('실제 발현: 호위병 0명보다 4명일 때 화물 손실이 확 줄고, 방어 성공 이벤트가 나와요', () {
      final route = sailRoute('cal-mal-short');
      final t = SailTransport.ship(SailShip(id: 'x', typeId: 'sloop', name: 'x'));
      ({int attacks, int lostCrates, int repelled}) run(int guards) {
        var attacks = 0, lost = 0, rep = 0;
        for (var i = 0; i < 1500; i++) {
          final s = sailSimulateVoyage(
            seed: 9,
            voyageId: 'r$i',
            route: route,
            from: 'calicut',
            to: 'malacca',
            launchDay: 300, // 겨울(폭풍 적음)
            launchMs: t0,
            t: t,
            crew: SailCrew(sailors: 6, guards: guards),
            cargo: const {'pepper': 40},
            cargoCostTotal: 900,
            marginDays: 1,
          );
          for (final e in s.events) {
            if (e.type == SailVoyageEventType.pirateAttack) {
              attacks++;
              lost += e.lostCrates;
              expect(e.text, contains('해적 습격'));
              expect(e.delayDays, 0.5);
            }
            if (e.type == SailVoyageEventType.guardsRepelled) {
              rep++;
              expect(e.amount, 5 * guards);
            }
          }
        }
        return (attacks: attacks, lostCrates: lost, repelled: rep);
      }

      final g0 = run(0), g4 = run(4);
      expect(g0.repelled, 0);
      expect(g0.attacks / 1500, closeTo(0.3, 0.04));
      expect(g4.attacks + g4.repelled, lessThan(g0.attacks));
      expect(g4.repelled, greaterThan(0));
      expect(g4.lostCrates, lessThan(g0.lostCrates / 3));
    });

    test('육로에서는 산적·관세 검문이 사유와 함께 기록돼요', () {
      final route = sailRoute('alx-cal-land');
      var bandit = 0, customs = 0, sand = 0;
      for (var i = 0; i < 400; i++) {
        final s = sailSimulateVoyage(
          seed: 4,
          voyageId: 'c$i',
          route: route,
          from: 'alexandria',
          to: 'calicut',
          launchDay: 100.0 + i % 60,
          launchMs: t0,
          t: SailTransport.caravanSpec,
          crew: const SailCrew(guards: 2),
          cargo: const {'sugar': 50},
          cargoCostTotal: 1000,
          marginDays: 1,
        );
        for (final e in s.events) {
          if (e.type == SailVoyageEventType.banditAttack) bandit++;
          if (e.type == SailVoyageEventType.customsCheck) {
            customs++;
            expect(e.amount, 80); // 화물 값 1,000 × 8%
            expect(e.text, contains('관세 검문'));
          }
          if (e.type == SailVoyageEventType.sandstorm) sand++;
        }
      }
      expect(bandit, greaterThan(0));
      expect(customs / 400, closeTo(0.4, 0.07));
      expect(sand, greaterThan(0));
    });

    test('진행 키프레임: 시간 순서대로 0 → 1, 도착 시각 = 출발 + 실제 소요', () {
      final e = fresh();
      e.buy('lisbon', 'sugar', 30, t0);
      final r = e.launch(planFrom(e, 'lisbon', 'london', 'lis-lon-safe', shipId: 's1', cargo: {'sugar': 30}), t0);
      final v = r.voyage!;
      expect(v.keyframes.first.progress, 0);
      expect(v.keyframes.last.progress, 1);
      for (var i = 1; i < v.keyframes.length; i++) {
        expect(v.keyframes[i].day, greaterThanOrEqualTo(v.keyframes[i - 1].day));
        expect(v.keyframes[i].progress, greaterThanOrEqualTo(v.keyframes[i - 1].progress));
      }
      expect(v.arriveMs, t0 + (v.actualDays * day).round());
      final mid = e.view(v, t0 + (v.arriveMs - t0) ~/ 2);
      expect(mid.progress, inExclusiveRange(0, 1));
      expect(mid.path.first.x, sailPort('lisbon').mapXY.x);
      expect(SailWeather.values, contains(mid.weather));
      expect(e.view(v, v.arriveMs).progress, 1.0);
    });
  });

  group('정산(독립 재계산 대조)', () {
    test('무작위 항해 400번: 비용·판매액·금화 변화가 독립 계산과 한 푼도 다르지 않아요', () {
      final rnd = math.Random(2026);
      var checked = 0, mismatches = 0;
      final lisRoutes = [
        for (final r in kSailRoutes)
          if (r.kind == SailRouteKind.sea && (r.a == 'lisbon' || r.b == 'lisbon')) r,
      ];
      for (var i = 0; i < 400; i++) {
        final e = fresh(seed: 1000 + i);
        final start = t0 + rnd.nextInt(900) * day;
        e.sync(start);
        e.devAddGold(5000);
        final shipType = kSailShipTypes[rnd.nextInt(4)].id;
        e.state.ships.first = SailShip(id: 's1', typeId: shipType, name: '호롱호', portId: 'lisbon');
        final st = sailShipType(shipType);
        final goods = [for (final g in kSailGoods) g.id]..shuffle(rnd);
        final cargo = <String, int>{};
        var cap = st.capacity;
        for (final g in goods.take(1 + rnd.nextInt(3))) {
          final q = 1 + rnd.nextInt(math.max(1, cap ~/ 2));
          if (q > cap) break;
          if (!e.buy('lisbon', g, q, start).ok) continue;
          cargo[g] = q;
          cap -= q;
        }
        e.devAddGold(4000); // 출발 비용(선불)도 낼 수 있게
        final route = lisRoutes[rnd.nextInt(lisRoutes.length)];
        final dest = route.a == 'lisbon' ? route.b : route.a;
        final crew = SailCrew(
          sailors: st.minCrew + rnd.nextInt(st.maxCrew - st.minCrew + 1),
          navigators: rnd.nextInt(3),
          guards: rnd.nextInt(st.maxGuards + 1),
        );
        final plan = planFrom(e, 'lisbon', dest, route.id,
            shipId: 's1', cargo: cargo, crew: crew, margin: rnd.nextInt(4), autoSell: rnd.nextInt(5) != 0);
        final goldBefore = e.state.gold;
        final res = e.launch(plan, start);
        if (!res.ok) fail('launch: ${res.error} ship=$shipType crew=${crew.persons} gold=${e.state.gold}');
        final v = res.voyage!;
        expect(e.state.gold, goldBefore - v.prepaid);
        // 도착 직전 시장 상태로 판매액 독립 계산
        final arriveDay = SailClock.gameDay(e.state.seasonStartMs, v.arriveMs);
        final rem = e.remainingCargo(v);
        var revenue = 0;
        if (v.autoSell) {
          for (final g in rem.entries) {
            final p0 = refPressure(e.state.cell(dest, g.key), arriveDay);
            revenue += refTradeTotal(e.state.seed, dest, g.key, arriveDay, p0, g.value, buying: false);
          }
        }
        // P1 푹 쉰 선원 보너스(독립 계산): 시즌 시작 뒤 처음 떠나는 배라 시즌 시작부터 쉰 시간으로 정해요.
        final restPct = (((start - e.state.seasonStartMs) / (60 * 60 * 1000) - kSailRestFreeHours) * kSailRestPctPerHour)
            .floor()
            .clamp(0, kSailRestMaxPct)
            .toInt();
        if (restPct > 0 && v.crates > 0) {
          var kept = 0;
          for (final g in rem.entries) {
            kept += ((v.cargoCost[g.key] ?? 0) * g.value / (v.cargo[g.key] ?? g.value)).round();
          }
          final bonus = (kept * restPct / 100).round();
          revenue += bonus;
        }
        final costs = refCosts(e, v);
        final goldPre = e.state.gold;
        if (v.arriveMs > e.state.seasonEndMs) continue;
        e.sync(v.arriveMs);
        final s = v.settlement!;
        final cargoCost = v.autoSell ? v.cargoCost.values.fold(0, (a, b) => a + b) : 0;
        final okCost = s.ledger.totalCost == costs;
        final okRev = s.ledger.totalRevenue == revenue;
        final okGold = e.state.gold == goldPre + revenue - (costs - cargoCost - v.prepaid);
        final okNet = s.net == revenue - costs;
        if (!(okCost && okRev && okGold && okNet)) mismatches++;
        // 잃은 화물 + 판 화물(또는 창고) = 실은 화물
        final lost = s.lost.values.fold(0, (a, b) => a + b);
        expect(lost + rem.values.fold(0, (a, b) => a + b), v.crates);
        if (!v.autoSell) {
          final wh = rem.keys.fold(0, (a, k) => a + e.state.lot(dest, k).qty);
          expect(wh, rem.values.fold(0, (a, b) => a + b));
        }
        checked++;
      }
      expect(mismatches, 0);
      expect(checked, greaterThan(350));
    });

    test('예상 정산서: 비용 줄 합계·수입 줄 합계가 따로 더한 값과 같고, 퀴즈 정답은 하나예요', () {
      final e = fresh();
      e.buy('lisbon', 'sugar', 30, t0);
      final plan = planFrom(e, 'lisbon', 'london', 'lis-lon-safe',
          shipId: 's1', cargo: {'sugar': 30}, crew: const SailCrew(sailors: 7, navigators: 1, guards: 2));
      e.buyRumor('london', t0);
      final est = e.estimate(plan, t0);
      expect(est.ok, isTrue, reason: est.errors.join());
      expect(est.revenueKnown, isTrue);
      final l = est.ledger;
      final wages = (7 * 3 + 12 + 2 * 6) * est.plannedDays;
      expect(l.costOf('wages'), wages);
      expect(l.costOf('hire'), 0);
      expect(l.costOf('supplies'), 0);
      expect(l.costOf('upkeep'), 8 * est.plannedDays);
      expect(l.costOf('tax'), (30 * 1.2).round());
      expect(l.totalRevenue, e.quote('london', 'sugar', t0).sell! * 30);
      final choices = e.quizChoices(est);
      expect(choices.length, 4);
      expect(choices.where((c) => c.correct).length, 1);
      expect(choices.firstWhere((c) => c.correct).value, l.net);
      expect(choices.map((c) => c.value).toSet().length, 4);
      final q0 = e.state.quizRight;
      final trust0 = e.trustOf('london');
      final r = e.launch(plan, t0, quizAnswer: l.net);
      expect(r.quizCorrect, isTrue);
      expect(e.state.quizRight, q0 + 1);
      expect(e.trustOf('london'), trust0 + 2);
    });

    test('보급품 여유가 모자라면 2배 값 비상 보급이 붙어요', () {
      var found = false;
      for (var i = 0; i < 300 && !found; i++) {
        final s = sailSimulateVoyage(
          seed: 21,
          voyageId: 'm$i',
          route: sailRoute('mal-nag-short'),
          from: 'malacca',
          to: 'nagasaki',
          launchDay: 100.0 + i,
          launchMs: t0,
          t: SailTransport.ship(SailShip(id: 'x', typeId: 'sloop', name: 'x')),
          crew: const SailCrew(sailors: 6),
          cargo: const {'silver': 10},
          cargoCostTotal: 400,
          marginDays: 0,
        );
        if (s.emergency > 0) {
          found = true;
          final short = s.billedDays - s.plannedDays;
          expect(s.emergency, short * 6 * 2 * 2);
          expect(s.events.any((e) => e.type == SailVoyageEventType.emergencySupplies), isTrue);
        }
      }
      expect(found, isTrue);
    });

    test('잘못된 계획은 막아요(선원 부족·적재 초과·육로에 배·창고 부족)', () {
      final e = fresh();
      e.buy('lisbon', 'timber', 45, t0);
      expect(e.validate(planFrom(e, 'lisbon', 'london', 'lis-lon-safe', shipId: 's1', crew: const SailCrew(sailors: 3))),
          contains(contains('선원이 모자라요')));
      expect(e.validate(planFrom(e, 'lisbon', 'london', 'lis-lon-safe', shipId: 's1', cargo: {'timber': 45})),
          contains(contains('적재량')));
      expect(e.validate(planFrom(e, 'lisbon', 'london', 'lis-lon-safe', shipId: 's1', cargo: {'sugar': 5})),
          contains(contains('창고')));
      expect(e.validate(planFrom(e, 'lisbon', 'calicut', 'alx-cal-land', shipId: 's1')), isNotEmpty);
    });
  });

  group('현실 시간 진행·알림·저장', () {
    test('앱을 꺼 둔 사이 도착한 배들이 다시 켜면 순서대로 정산돼요', () {
      final e = fresh();
      e.devAddGold(10000);
      e.buyShip('lisbon', 'caravel', t0);
      e.buy('lisbon', 'sugar', 30, t0);
      e.buy('lisbon', 'timber', 30, t0);
      final a = e.launch(planFrom(e, 'lisbon', 'london', 'lis-lon-safe', shipId: 's1', cargo: {'sugar': 30}), t0).voyage!;
      final ship2 = e.state.ships.last.id;
      final b = e.launch(planFrom(e, 'lisbon', 'venice', 'lis-ven', shipId: ship2, cargo: {'timber': 30}), t0).voyage!;
      final r = e.sync(t0 + 40 * day);
      expect(r.settled.length, 2);
      expect(r.settled.first.arriveMs, lessThanOrEqualTo(r.settled.last.arriveMs));
      expect(a.settlement, isNotNull);
      expect(b.settlement, isNotNull);
      expect(e.state.posts, containsAll(['london', 'venice']));
      expect(e.shipById('s1')!.portId, 'london');
      expect(r.revealed.where((x) => x.event.type == SailVoyageEventType.arrive).length, 2);
    });

    test('알림 예약: 도착 알림의 순이익이 실제 정산과 같고, 하루 보고·시즌 종료 알림이 있어요', () {
      final e = fresh();
      e.buy('lisbon', 'sugar', 35, t0);
      final v = e.launch(planFrom(e, 'lisbon', 'london', 'lis-lon-safe', shipId: 's1', cargo: {'sugar': 35}), t0).voyage!;
      final notices = e.projectNotices(t0);
      final arr = notices.where((n) => n.kind == SailNoticeKind.arrival).toList();
      expect(arr.length, 1);
      expect(arr.single.atMs, v.arriveMs);
      expect(arr.single.title, contains('런던에 도착했어요'));
      expect(notices.where((n) => n.kind == SailNoticeKind.dailyReport).length, inInclusiveRange(6, 8));
      expect(notices.last.kind, SailNoticeKind.seasonEnd);
      expect(v.settlement, isNull); // 예측은 실제 상태를 바꾸지 않아요
      e.sync(v.arriveMs);
      final net = v.settlement!.net;
      expect(arr.single.body, contains('${net >= 0 ? '+' : ''}${sailFmt(net)}두캇'));
      // 하루 보고를 끄면 빠져요
      e.state.dailyReport = false;
      expect(e.projectNotices(v.arriveMs).where((n) => n.kind == SailNoticeKind.dailyReport), isEmpty);
    });

    test('저장(JSON) 왕복 뒤에도 상태가 같아요', () {
      final e = fresh();
      e.buy('lisbon', 'sugar', 10, t0);
      e.haggle('lisbon', 5, t0);
      e.launch(planFrom(e, 'lisbon', 'london', 'lis-lon-short', shipId: 's1', cargo: {'sugar': 10}), t0);
      final j1 = jsonEncode(e.state.toJson());
      final back = SailState.fromJson(jsonDecode(j1) as Map<String, dynamic>);
      expect(jsonEncode(back.toJson()), j1);
    });

    test('시즌 종료(현실 7일) → 리포트·등급, 다음 시즌은 새로 시작해요', () {
      final e = fresh();
      final r = e.sync(t0 + kSailSeasonRealMs + 1);
      expect(r.seasonEnded, isTrue);
      expect(e.buy('lisbon', 'sugar', 1, t0 + kSailSeasonRealMs + 2).ok, isFalse);
      final rep = e.report();
      expect(rep.startAssets, 2100);
      expect(rep.profit, 0);
      expect(rep.grade, 'D');
      expect(sailGradeOf(1000), 'C');
      expect(sailGradeOf(999), 'D');
      expect(sailGradeOf(-1), 'D');
      expect(sailGradeOf(30000), 'S');
      expect(rep.feedback.first, contains('수입 − 비용'));
      e.startNextSeason(t0 + kSailSeasonRealMs + 5);
      expect(e.state.seasonNo, 2);
      expect(e.state.ended, isFalse);
      expect(e.state.gold, kSailStartGold);
    });

    test('개발자 도구: 즉시 도착·시간 가속·금화 추가', () {
      final e = fresh();
      e.buy('lisbon', 'sugar', 10, t0);
      final v = e.launch(planFrom(e, 'lisbon', 'london', 'lis-lon-safe', shipId: 's1', cargo: {'sugar': 10}), t0).voyage!;
      e.devArriveNext(t0);
      final now = e.virtualNow(t0);
      expect(now, v.arriveMs);
      e.sync(now);
      expect(v.settlement, isNotNull);
      e.devWarp(60 * 60 * 1000);
      expect(e.virtualNow(t0), greaterThan(now));
      final g = e.state.gold;
      e.devAddGold(1000);
      expect(e.state.gold, g + 1000);
    });
  });
}
