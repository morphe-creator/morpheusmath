// 「대항해 모페 거상」 판매가·차별화 전략 단위 테스트.
// 총원가(매입 + 운송·인력·보급비 배분), 판매가 선택, 전략별 판매율, 순이익을
// 엔진 코드를 쓰지 않고 규칙만으로 다시 계산한 값과 한 푼까지 대조해요.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_core.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_pricing.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const int t0 = 1767225600000;
const int day = kSailMsPerGameDay;

// Patch 2: 프리미엄·신뢰도·브랜드 테스트는 경험자(Lv4) 기준이에요.
SailEngine fresh({int seed = 42}) =>
    SailEngine(SailEngine.newState(seed: seed, nowMs: t0, unlockedLevel: 4));

// ── 독립 재계산 ──
int refSellUnit(int seed, String port, String good, double d, double p) {
  final g = kSailGoods.firstWhere((x) => x.id == good);
  final pt = kSailPorts.firstWhere((x) => x.id == port);
  final role = pt.produces.contains(good)
      ? SailGoodRole.producer
      : (pt.demands.contains(good) ? SailGoodRole.consumer : SailGoodRole.neutral);
  final roleMul = switch (role) { SailGoodRole.producer => 0.55, SailGoodRole.consumer => 1.65, SailGoodRole.neutral => 1.1 };
  final season = SailSeason.values[(d.floor() % 360) ~/ 90];
  final eff = kSailSeasonTable[good]?[season];
  final prod = eff?.producer ?? 1.0, cons = eff?.consumer ?? 1.0;
  final sf = role == SailGoodRole.producer ? prod : (role == SailGoodRole.consumer ? cons : (prod + cons) / 2);
  final nf = sailNewsAt(seed, d)?.priceFactor(port, good) ?? 1.0;
  final pf = 1 + 0.5 * p.clamp(-0.6, 0.8);
  return math.max(1, (g.basePrice * roleMul * sf * nf * pf * 0.9).round());
}

/// 표(판매율 규칙)를 그대로 옮긴 독립 계산.
double refRate(SailPriceTier tier, SailDiffStrategy diff, int trust, bool demand, bool surge, int heat) {
  if (tier == SailPriceTier.dump || tier == SailPriceTier.market) return 1.0;
  final p15 = tier == SailPriceTier.premium15;
  var r = p15 ? 0.50 : 0.20;
  switch (diff) {
    case SailDiffStrategy.none:
      break;
    case SailDiffStrategy.packaging:
      r += p15 ? 0.30 : 0.45;
    case SailDiffStrategy.quality:
      if (trust >= 70) {
        r += p15 ? 0.35 : 0.25;
      } else if (trust >= 50) {
        r += p15 ? 0.20 : 0.12;
      }
    case SailDiffStrategy.scarcity:
      if (demand && surge) {
        r += p15 ? 0.40 : 0.30;
      } else if (demand || surge) {
        r += p15 ? 0.30 : 0.20;
      } else {
        r += 0.05;
      }
  }
  r -= 0.2 * heat;
  return r.clamp(0.0, 1.0);
}

void _stock(SailEngine e, String port, String good, int qty, int cost, {int freight = 0}) {
  e.state.warehouses.putIfAbsent(port, () => {})[good] = SailLot(qty, cost, freight);
}

void main() {
  group('내 총원가(매입 + 운송·인력·보급비 배분)', () {
    test('창고 총원가 = 매입 + 운송비 배분, 단가 = 총원가 ÷ 상자 수', () {
      final e = fresh();
      _stock(e, 'lisbon', 'sugar', 20, 1000, freight: 300);
      final pv = e.previewSale('lisbon', 'sugar', 10, SailPriceTier.market, SailDiffStrategy.none, t0);
      expect(pv.unitCost, 50);
      expect(pv.unitFreight, 15);
      expect(pv.unitPurchase, 35);
      expect(pv.unitPurchase + pv.unitFreight, pv.unitCost);
    });

    test('도착 항구 창고에 넣으면 정산서의 운송·인력·보급비가 그대로 배분돼요', () {
      final e = fresh();
      final b = e.buy('lisbon', 'sugar', 10, t0);
      final ship = e.state.ships.first;
      final plan = SailPlan(
        origin: 'lisbon',
        dest: 'london',
        routeId: 'lis-lon-safe',
        shipId: ship.id,
        cargo: const {'sugar': 10},
        crew: SailCrew(sailors: sailShipType(ship.typeId).minCrew, guards: 1),
        autoSell: false,
      );
      final r = e.launch(plan, t0);
      expect(r.ok, isTrue, reason: r.error);
      final v = e.state.voyages.first;
      final res = e.sync(v.arriveMs + 1000);
      expect(res.settled, hasLength(1));
      final s = res.settled.first;
      final lot = e.state.lot('london', 'sugar');
      expect(lot.qty, 10);
      expect(lot.freight, s.ledger.totalCost);
      expect(lot.cost, b.total + s.ledger.totalCost);
      expect(lot.avgCost, ((b.total + s.ledger.totalCost) / 10).round());
    });

    test('팔면 총원가와 운송비 몫이 같은 비율로 줄고, 다 팔면 0이 돼요', () {
      final l = SailLot(10, 1000, 200);
      final t = l.take(4);
      expect(t.cost, 400);
      expect(t.freight, 80);
      expect(l.qty, 6);
      expect(l.cost, 600);
      expect(l.freight, 120);
      l.take(6);
      expect(l.cost, 0);
      expect(l.freight, 0);
    });
  });

  group('판매가 선택', () {
    test('시장가·박리다매(−10%)·프리미엄(+15%·+30%) 판매가', () {
      final e = fresh();
      _stock(e, 'lisbon', 'sugar', 20, 400);
      final m = refSellUnit(42, 'lisbon', 'sugar', 0, 0);
      final want = {
        SailPriceTier.dump: (m * 0.90).round(),
        SailPriceTier.market: m,
        SailPriceTier.premium15: (m * 1.15).round(),
        SailPriceTier.premium30: (m * 1.30).round(),
      };
      for (final t in SailPriceTier.values) {
        final pv = e.previewSale('lisbon', 'sugar', 10, t, SailDiffStrategy.none, t0);
        expect(pv.marketUnit, m, reason: '${t.name} 시장가');
        expect(pv.listUnit, want[t], reason: '${t.name} 판매가');
        expect(pv.unitMargin, want[t]! - pv.unitCost);
      }
    });

    test('박리다매·시장가는 전부 팔리고, 박리다매는 신뢰도 +1 보너스', () {
      for (final t in [SailPriceTier.dump, SailPriceTier.market]) {
        final e = fresh();
        _stock(e, 'lisbon', 'sugar', 20, 400);
        final tr0 = e.trustOf('lisbon');
        final r = e.sellPriced('lisbon', 'sugar', 20, t, SailDiffStrategy.none, t0);
        expect(r.sale.sold, 20);
        expect(r.sale.unsold, 0);
        expect(e.state.lot('lisbon', 'sugar').qty, 0);
        final bonus = t == SailPriceTier.dump ? 1 : 0;
        expect(e.trustOf('lisbon') - tr0, r.trustGain + bonus, reason: t.name);
      }
    });

    test('시장가 이하는 차별화를 골라도 무시돼요(비용 0)', () {
      final e = fresh();
      _stock(e, 'lisbon', 'sugar', 20, 400);
      final pv = e.previewSale('lisbon', 'sugar', 20, SailPriceTier.market, SailDiffStrategy.packaging, t0);
      expect(pv.diff, SailDiffStrategy.none);
      expect(pv.diffCost, 0);
    });
  });

  group('차별화 전략별 판매율', () {
    SailSalePreview pv(SailPriceTier t, SailDiffStrategy d, {int trust = 40, String port = 'lisbon', String good = 'sugar', int qty = 20}) {
      final e = fresh();
      _stock(e, port, good, 40, 800);
      e.state.trust[port] = trust;
      return e.previewSale(port, good, qty, t, d, t0);
    }

    test('차별화 없음: 비쌀수록 판매율 급감', () {
      expect(pv(SailPriceTier.premium15, SailDiffStrategy.none).sold, 10);
      expect(pv(SailPriceTier.premium30, SailDiffStrategy.none).sold, 4);
      expect(pv(SailPriceTier.premium30, SailDiffStrategy.none).diffCost, 0);
    });

    test('고급 포장·진열: 상자당 포장비가 들고 판매율이 크게 올라요', () {
      final a = pv(SailPriceTier.premium15, SailDiffStrategy.packaging);
      final b = pv(SailPriceTier.premium30, SailDiffStrategy.packaging);
      expect(a.sold, 16);
      expect(b.sold, 13);
      final m = refSellUnit(42, 'lisbon', 'sugar', 0, 0);
      final fee = math.max(2, (m * 0.05).round());
      expect(a.packagingFee, fee);
      expect(a.diffCost, fee * 20);
      expect(b.diffCost, fee * 20);
      expect(a.sold, greaterThan(pv(SailPriceTier.premium15, SailDiffStrategy.none).sold));
    });

    test('품질 보증: 신뢰도 50+/70+에서 비용 없이 판매율↑, 50 미만은 효과 없음', () {
      expect(pv(SailPriceTier.premium15, SailDiffStrategy.quality, trust: 49).sold, 10);
      expect(pv(SailPriceTier.premium15, SailDiffStrategy.quality, trust: 50).sold, 14);
      expect(pv(SailPriceTier.premium15, SailDiffStrategy.quality, trust: 70).sold, 17);
      expect(pv(SailPriceTier.premium30, SailDiffStrategy.quality, trust: 49).sold, 4);
      expect(pv(SailPriceTier.premium30, SailDiffStrategy.quality, trust: 50).sold, 6);
      expect(pv(SailPriceTier.premium30, SailDiffStrategy.quality, trust: 70).sold, 9);
      expect(pv(SailPriceTier.premium30, SailDiffStrategy.quality, trust: 90).diffCost, 0);
    });

    test('희소성·계절 어필: 수요품·계절 수요 급등일 때만 효과가 커요', () {
      final e = fresh();
      // 리스본: 설탕은 특산(수요품 아님) → 계절 급등도 없는 날은 효과 미미.
      expect(refRole(e, 'lisbon', 'sugar'), SailGoodRole.producer);
      final none = pv(SailPriceTier.premium15, SailDiffStrategy.scarcity);
      expect(none.isDemand, isFalse);
      expect(none.seasonSurge, isFalse);
      expect(none.sold, 11); // 기본 50% + 5%
      // 수요품(리스본 수요품)
      final lis = kSailPorts.firstWhere((p) => p.id == 'lisbon');
      final demandGood = lis.demands.first;
      final dem = pv(SailPriceTier.premium15, SailDiffStrategy.scarcity, good: demandGood);
      expect(dem.isDemand, isTrue);
      expect(dem.parts.diffBonus, closeTo(dem.seasonSurge ? 0.40 : 0.30, 1e-9));
      expect(dem.sold, greaterThan(none.sold));
      expect(dem.diffCost, 0);
    });

    test('계절 수요 급등(차·겨울)이면 수요품이 아니어도 효과가 올라요', () {
      // 겨울(게임일 270~359)에 차 수요 ×1.25(소비항구). 보통 항구는 (생산+소비)/2 라서 급등 기준에 못 미쳐요.
      final e = fresh();
      final winterMs = t0 + 280 * day;
      var found = false;
      for (final p in kSailPorts) {
        if (p.roleOf('tea') != SailGoodRole.consumer) continue;
        _stock(e, p.id, 'tea', 40, 800);
        e.state.posts.add(p.id);
        final v = e.previewSale(p.id, 'tea', 20, SailPriceTier.premium15, SailDiffStrategy.scarcity, winterMs);
        expect(v.seasonSurge, isTrue, reason: p.id);
        expect(v.isDemand, isTrue);
        expect(v.parts.diffBonus, closeTo(0.40, 1e-9));
        found = true;
        break;
      }
      expect(found, isTrue);
    });

    test('판매율 표를 독립 계산과 전부 대조(전략 × 가격대 × 신뢰도 × 수요/계절 × 연속 시도)', () {
      for (final t in SailPriceTier.values) {
        for (final d in SailDiffStrategy.values) {
          for (final trust in [0, 49, 50, 69, 70, 100]) {
            for (final demand in [false, true]) {
              for (final surge in [false, true]) {
                for (final heat in [0, 1, 2, 5]) {
                  final got = sailSaleRate(tier: t, diff: d, trust: trust, isDemand: demand, seasonSurge: surge, heatCount: heat).rate;
                  expect(got, closeTo(refRate(t, d, trust, demand, surge, heat), 1e-9), reason: '$t $d $trust $demand $surge $heat');
                  expect(got, inInclusiveRange(0.0, 1.0));
                }
              }
            }
          }
        }
      }
    });
  });

  group('정산: 판매 수량·미판매 재고·단위 마진·차별화 비용·순이익', () {
    test('안 팔린 상자는 창고에 남고, 원가는 팔린 만큼만 빠져요', () {
      final e = fresh();
      _stock(e, 'lisbon', 'sugar', 30, 900, freight: 90);
      final g0 = e.state.gold;
      final r = e.sellPriced('lisbon', 'sugar', 20, SailPriceTier.premium30, SailDiffStrategy.none, t0);
      final s = r.sale;
      expect(s.sold, 4);
      expect(s.unsold, 16);
      final lot = e.state.lot('lisbon', 'sugar');
      expect(lot.qty, 26);
      expect(lot.cost, 900 - (900 * 4 / 30).round());
      expect(s.costOfSold, (900 * 4 / 30).round());
      expect(e.state.gold, g0 + s.revenue);
      expect(s.netProfit, s.revenue - s.costOfSold - s.diffCost);
    });

    test('실제 순이익 = 판매액 − 팔린 상자 원가 − 차별화 비용(포장비 전략)', () {
      final e = fresh();
      _stock(e, 'lisbon', 'sugar', 40, 1200);
      final g0 = e.state.gold;
      final r = e.sellPriced('lisbon', 'sugar', 40, SailPriceTier.premium15, SailDiffStrategy.packaging, t0);
      final s = r.sale;
      // 독립 계산
      final sold = (40 * 0.80).round();
      var p = 0.0, rev = 0;
      final depth = sailGood('sugar').depth;
      for (var i = 0; i < sold; i++) {
        rev += (refSellUnit(42, 'lisbon', 'sugar', 0, p) * 1.15).round();
        p -= 1 / depth;
      }
      final fee = math.max(2, (refSellUnit(42, 'lisbon', 'sugar', 0, 0) * 0.05).round());
      expect(s.sold, sold);
      expect(s.revenue, rev);
      expect(s.diffCost, fee * 40);
      expect(s.costOfSold, (1200 * sold / 40).round());
      expect(s.netProfit, rev - (1200 * sold / 40).round() - fee * 40);
      expect(e.state.gold, g0 + rev - fee * 40);
      expect(s.unitMargin, s.listUnit - 30);
    });

    test('비싸게 내놓아 절반 이상 안 팔리면 신뢰도 하락(+15% −1, +30% −3), 팔린 건 거래 보너스', () {
      final e = fresh();
      _stock(e, 'lisbon', 'sugar', 40, 800);
      final tr0 = e.trustOf('lisbon');
      final r = e.sellPriced('lisbon', 'sugar', 20, SailPriceTier.premium30, SailDiffStrategy.none, t0);
      expect(r.sale.trustDelta, -3);
      expect(e.trustOf('lisbon'), tr0 + r.trustGain - 3);
      final e2 = fresh();
      _stock(e2, 'lisbon', 'sugar', 40, 800);
      final tr1 = e2.trustOf('lisbon');
      final r2 = e2.sellPriced('lisbon', 'sugar', 20, SailPriceTier.premium15, SailDiffStrategy.none, t0);
      expect(r2.sale.trustDelta, -1);
      expect(e2.trustOf('lisbon'), tr1 + r2.trustGain - 1);
      // 포장으로 80% 팔면 하락 없음
      final e3 = fresh();
      _stock(e3, 'lisbon', 'sugar', 40, 800);
      final r3 = e3.sellPriced('lisbon', 'sugar', 20, SailPriceTier.premium15, SailDiffStrategy.packaging, t0);
      expect(r3.sale.trustDelta, 0);
    });

    test('원가보다 싸게 팔면 마진·순이익이 음수로 정직하게 나와요', () {
      final e = fresh();
      _stock(e, 'lisbon', 'sugar', 10, 10 * 500); // 상자당 원가 500
      final r = e.sellPriced('lisbon', 'sugar', 10, SailPriceTier.dump, SailDiffStrategy.none, t0);
      expect(r.sale.unitMargin, lessThan(0));
      expect(r.sale.netProfit, lessThan(0));
      expect(r.sale.netProfit, r.sale.revenue - 5000);
    });

    test('같은 물건을 연속으로 비싸게 내놓으면 판매율이 줄고, 3일이 지나면 되돌아와요', () {
      final e = fresh();
      _stock(e, 'lisbon', 'sugar', 200, 4000);
      final a = e.sellPriced('lisbon', 'sugar', 20, SailPriceTier.premium15, SailDiffStrategy.packaging, t0);
      expect(a.sale.heatCount, 0);
      final b = e.previewSale('lisbon', 'sugar', 20, SailPriceTier.premium15, SailDiffStrategy.packaging, t0);
      expect(b.heatCount, 1);
      expect(b.parts.rate, closeTo(0.6, 1e-9));
      expect(b.parts.heatPenalty, closeTo(0.2, 1e-9));
      final later = e.previewSale('lisbon', 'sugar', 20, SailPriceTier.premium15, SailDiffStrategy.packaging, t0 + 4 * day);
      expect(later.heatCount, 0);
      // 시장가로 파는 건 연속 시도에 영향이 없어요
      e.sellPriced('lisbon', 'sugar', 5, SailPriceTier.market, SailDiffStrategy.none, t0);
      expect(e.previewSale('lisbon', 'sugar', 20, SailPriceTier.premium15, SailDiffStrategy.packaging, t0).heatCount, 1);
    });

    test('프리미엄 + 포장을 반복해도 시장가보다 크게 이득 보지 못해요(연속 시도 감점)', () {
      // 원가 0 가정: 같은 날 40상자를 +30% 포장으로 계속 내놓는 경우 vs 시장가로 한 번에 40상자.
      for (final good in ['sugar', 'silver', 'tea']) {
        final base = fresh();
        _stock(base, 'lisbon', good, 40, 0);
        final mk = base.sellPriced('lisbon', good, 40, SailPriceTier.market, SailDiffStrategy.none, t0).sale;

        final e = fresh();
        _stock(e, 'lisbon', good, 40, 0);
        var net = 0;
        for (var i = 0; i < 10 && e.state.lot('lisbon', good).qty > 0; i++) {
          final left = e.state.lot('lisbon', good).qty;
          net += e.sellPriced('lisbon', good, left, SailPriceTier.premium30, SailDiffStrategy.packaging, t0).sale.netProfit;
        }
        // 못 판 재고는 이익에 넣지 않아요. 시장가 대비 +15%를 넘지 못해요.
        expect(net, lessThan(mk.netProfit * 1.15), reason: '$good: premium=$net market=${mk.netProfit}');
      }
    });

    test('무작위 300건: 금화·재고·원가·신뢰도가 독립 계산과 정확히 일치', () {
      final rnd = math.Random(20261203);
      final goods = kSailGoods.map((g) => g.id).toList();
      for (var i = 0; i < 300; i++) {
        final seed = 1 + rnd.nextInt(5000);
        final e = fresh(seed: seed);
        final port = ['lisbon', 'venice', 'alexandria', 'calicut', 'london'][rnd.nextInt(5)];
        e.state.posts.add(port);
        final good = goods[rnd.nextInt(goods.length)];
        final qty0 = 1 + rnd.nextInt(60);
        final cost0 = qty0 * (5 + rnd.nextInt(400)) + rnd.nextInt(50);
        final fr0 = rnd.nextInt(cost0 ~/ 3 + 1);
        _stock(e, port, good, qty0, cost0, freight: fr0);
        final trust = rnd.nextInt(101);
        e.state.trust[port] = trust;
        final gameDay = rnd.nextInt(340);
        final now = t0 + gameDay * day + rnd.nextInt(day);
        final d = e.dayAt(now);
        final tier = SailPriceTier.values[rnd.nextInt(4)];
        final diff = SailDiffStrategy.values[rnd.nextInt(4)];
        final offered = 1 + rnd.nextInt(qty0);
        final gold0 = e.state.gold;
        final tr0 = e.trustOf(port);

        // 독립 계산
        final pt = kSailPorts.firstWhere((p) => p.id == port);
        final demand = pt.demands.contains(good);
        final season = SailSeason.values[(d.floor() % 360) ~/ 90];
        final ef = kSailSeasonTable[good]?[season];
        final role = pt.produces.contains(good)
            ? SailGoodRole.producer
            : (demand ? SailGoodRole.consumer : SailGoodRole.neutral);
        final prod = ef?.producer ?? 1.0, cons = ef?.consumer ?? 1.0;
        final seasonFactor = role == SailGoodRole.producer ? prod : (role == SailGoodRole.consumer ? cons : (prod + cons) / 2);
        final surge = seasonFactor >= 1.1;
        final eff = tier.pct > 0 ? diff : SailDiffStrategy.none;
        final rate = refRate(tier, eff, trust, demand, surge, 0);
        // Patch 1B: 프리미엄은 수요 잔량 누적(첫 판매 잔량 0이라 내림), 시장가 이하는 전부 팔려요.
        final sold = (offered * rate + 1e-9).floor().clamp(0, offered);
        final depth = sailGood(good).depth;
        var p = 0.0, rev = 0;
        for (var k = 0; k < sold; k++) {
          rev += math.max(1, (refSellUnit(seed, port, good, d, p) * (100 + tier.pct) / 100).round());
          p -= 1 / depth;
        }
        final m0 = refSellUnit(seed, port, good, d, 0);
        final diffCost = eff == SailDiffStrategy.packaging ? math.max(2, (m0 * 0.05).round()) * offered : 0;
        final costSold = sold == 0 ? 0 : (cost0 * sold / qty0).round();

        final r = e.sellPriced(port, good, offered, tier, diff, now);
        final s = r.sale;
        expect(s.ok, isTrue, reason: s.error);
        expect(s.sold, sold, reason: 'i=$i');
        expect(s.revenue, rev, reason: 'i=$i');
        expect(s.diffCost, diffCost, reason: 'i=$i');
        expect(s.costOfSold, costSold, reason: 'i=$i');
        expect(s.netProfit, rev - costSold - diffCost, reason: 'i=$i');
        expect(e.state.gold, gold0 + rev - diffCost, reason: 'i=$i');
        final lot = e.state.lot(port, good);
        expect(lot.qty, qty0 - sold, reason: 'i=$i');
        expect(lot.cost, cost0 - costSold, reason: 'i=$i');
        expect(s.unsold, offered - sold);
        // 신뢰도
        var dTrust = 0;
        if (sold > 0) dTrust += r.trustGain;
        if (tier == SailPriceTier.dump && sold > 0) dTrust += 1;
        if (tier.pct > 0 && (offered - sold) / offered >= 0.5) dTrust -= tier == SailPriceTier.premium15 ? 1 : 3;
        final want = (tr0 + (sold > 0 ? r.trustGain : 0) + (tier == SailPriceTier.dump && sold > 0 ? 1 : 0) +
                (tier.pct > 0 && (offered - sold) / offered >= 0.5 ? -(tier == SailPriceTier.premium15 ? 1 : 3) : 0))
            .clamp(0, 100);
        // 거래 때 같은 품목을 가진 경쟁 항구가 없으니 이 항구 신뢰도만 보면 돼요.
        expect(e.trustOf(port), want, reason: 'i=$i dTrust=$dTrust');
      }
    });
  });

  test('저장·불러오기: 운송비 몫과 연속 시도 기록이 보존돼요', () {
    final e = fresh();
    _stock(e, 'lisbon', 'sugar', 40, 1200, freight: 200);
    e.sellPriced('lisbon', 'sugar', 10, SailPriceTier.premium15, SailDiffStrategy.packaging, t0);
    final json = jsonEncode(e.state.toJson());
    final back = SailState.fromJson(jsonDecode(json) as Map<String, dynamic>);
    final lot = back.lot('lisbon', 'sugar');
    expect(lot.qty, e.state.lot('lisbon', 'sugar').qty);
    expect(lot.freight, e.state.lot('lisbon', 'sugar').freight);
    expect(back.saleHeat, e.state.saleHeat);
    // 예전 저장본(운송비 몫·연속 시도 없음)도 읽혀요.
    final old = SailLot.fromJson({'q': 3, 'c': 30});
    expect(old.freight, 0);
  });
}

SailGoodRole refRole(SailEngine e, String port, String good) => sailPort(port).roleOf(good);
