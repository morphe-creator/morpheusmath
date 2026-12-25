import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const t0 = 1798761600000;
SailEngine make({int level = 3}) => SailEngine(SailEngine.newState(
    seed: 21, nowMs: t0, unlockedLevel: level));

void main() {
  test('tutorial keeps game economics but first two voyages take 3.5 and 5.5 minutes', () {
    final e=make(level:1)..startOnboarding();
    final route=sailRoutesBetween('lisbon','london').firstWhere((r)=>r.kind==SailRouteKind.sea);
    final p=SailPlan(origin:'lisbon',dest:'london',routeId:route.id,shipId:'s1',
      cargo:{},crew:const SailCrew(sailors:6));
    const days=3.0;
    final normalMinutes=days*kSailMsPerGameDay/60000;
    expect(e.tutorialTimeScale(p,days)*normalMinutes,closeTo(3.5,0.001));
    e.state.seaDepartures=1;
    expect(e.tutorialTimeScale(p,days)*normalMinutes,closeTo(5.5,0.001));
    e.state.seaDepartures=2;
    expect(e.tutorialTimeScale(p,days),1);
  });


  test('warehouse trade profit excludes battle cash and charges full cargo loss only once', () {
    final e = make(level:1);
    e.state.gold=100000;
    e.state.warehouses['lisbon']={'sugar':SailLot(20,2000)};
    final route=sailRoutesBetween('lisbon','london').firstWhere((r)=>r.kind==SailRouteKind.sea);
    final v=e.launch(SailPlan(origin:'lisbon',dest:'london',routeId:route.id,shipId:'s1',
        cargo:{'sugar':20},crew:const SailCrew(sailors:6),autoSell:false),t0).voyage!;
    SailSettlement result(int lost) => SailSettlement(voyageId:v.id,arriveMs:v.arriveMs,
      ledger:const SailLedger(costs:[
        SailLedgerLine('cargo','cargo',2000), SailLedgerLine('wages','wages',200),
        SailLedgerLine('insurance','insurance',50), SailLedgerLine('negotiation','negotiation',30),
      ],revenues:[SailLedgerLine('bounty','bounty',100),SailLedgerLine('insurancePayout','insurance',65)]),
      sold:{},lost:{'sugar':lost},reasons:[],autoSold:false,
      insurancePremium:50,insurancePayout:65,negotiationPaid:30,bounty:100);
    expect(sailSettledTradeNet(v,result(3)), -285);
    expect(sailSettledTradeNet(v,result(20)), -2185);
  });


  test('two concurrent wins share the live season cap and saved result', () {
    final e = make();
    e.state.gold = 100000;
    e.state.warehouses['lisbon'] = {'sugar': SailLot(40, 4000)};
    expect(e.buyShip('lisbon','sloop',t0).ok,isTrue);
    final route = sailRoutesBetween('lisbon','alexandria').firstWhere((r)=>r.kind==SailRouteKind.sea);
    final ships = e.shipsAt('lisbon').map((s)=>s.id).toList();
    final voyages = <SailVoyage>[];
    for(final id in ships) {
      final v=e.launch(SailPlan(origin:'lisbon',dest:'alexandria',
          routeId:route.id, shipId:id,cargo:{'sugar':20},
          crew: const SailCrew(sailors:6)),t0).voyage!;
      v.encounter=sailCreateEncounter(voyageId:v.id,level:3,
          routeKind:SailRouteKind.sea,routeRisk:.3,patrolMul:1,
          cargoValue:4000,cargoCrates:20,detectedAtMs:t0+1,
          detectedDayOffset:.01,detectedProgress:.1,seed:12,
          party:e.battlePartyMembers(),guards:1,shipDefense:1,
          regionKey:'same-group');
      // A deterministic final-hit state exercises the actual engine victory path.
      for(final pirate in v.encounter!.pirates) { pirate.morale=1; }
      voyages.add(v);
    }
    e.state.seasonBountyTotal=2900;
    for(final v in voyages) {
      expect(e.runAutoBattle(v.id,t0+2,mode:SailAutoBattleMode.aggressive).ok,isTrue);
      expect(v.encounter!.outcome,SailBattleOutcome.pirateRetreat);
    }
    expect(e.state.seasonBountyTotal,3000);
    expect(voyages.first.encounter!.bounty,100);
    expect(voyages.last.encounter!.bounty,0);
    final restored=SailEngine(SailState.fromJson(jsonDecode(jsonEncode(e.state.toJson())) as Map<String,dynamic>));
    expect(restored.state.seasonBountyTotal,3000);
    expect(restored.runAutoBattle(voyages.first.id,t0+3).ok,isFalse);
    expect(restored.state.seasonBountyTotal,3000);
  });


  test('in-transit cargo counts at cost, future losses do not; no duplicate after settlement', () {
    final e = make(level: 1);
    e.state.gold = 100000;
    e.state.warehouses['lisbon'] = {'sugar': SailLot(20, 2000)};
    final route = sailRoutesBetween('lisbon', 'london').firstWhere((r) => r.kind == SailRouteKind.sea);
    final before = e.netAssets;
    final launch = e.launch(SailPlan(origin: 'lisbon', dest: 'london',
        routeId: route.id, shipId: 's1', cargo: {'sugar': 20},
        crew: const SailCrew(sailors: 6), autoSell: false), t0);
    expect(launch.ok, isTrue);
    final v = launch.voyage!;
    expect(e.goodsValueAt(t0), 2000);
    expect(e.netAssets, before - v.prepaid);
    expect(e.report().totalAssets, e.netAssets);
    final future = t0 + 1;
    v.events.add(SailVoyageEvent(id: 'test-future-loss',
        type: SailVoyageEventType.storm, dayOffset: 0.1,
        atMs: future, lost: {'sugar': 3}, text: 'future loss'));
    expect(e.goodsValueAt(t0), 2000);
    expect(e.goodsValueAt(future), 1700);
    e.sync(v.arriveMs + 1);
    expect(v.settlement, isNotNull);
    final warehouseCost = e.state.warehouses.values.expand((p) => p.values)
        .fold<int>(0, (sum, lot) => sum + lot.cost);
    expect(e.goodsValueAt(v.arriveMs + 1), warehouseCost);
    expect(e.report().totalAssets, e.netAssets);
  });

  test('ended season rejects economy and freezes report across ticks and reload', () {
    final e = make();
    e.state.gold = 10000;
    e.state.debt = 300;
    final end = e.state.seasonEndMs;
    expect(e.buy('lisbon', 'sugar', 1, end).ok, isFalse);
    expect(e.sync(end + 1000).seasonEnded, isTrue);
    final before = jsonEncode(e.state.toJson());
    final assets = e.report().totalAssets;
    expect(e.hireCompanion('secretary', end + 2000).ok, isFalse);
    expect(e.repay(end + 2000).ok, isFalse);
    expect(e.sellShip('s1', end + 2000).ok, isFalse);
    expect(e.buyRumor('london', end + 2000).ok, isFalse);
    expect(e.restAtLodging(end + 2000).ok, isFalse);
    expect(e.sync(end + 1000000).isEmpty, isTrue);
    expect(jsonEncode(e.state.toJson()), before);
    final restored = SailEngine(SailState.fromJson(jsonDecode(before) as Map<String,dynamic>));
    expect(restored.report().totalAssets, assets);
    expect(restored.sync(end + 2000000).isEmpty, isTrue);
    expect(restored.report().totalAssets, assets);
  });

  test('multi-line town cart uses hired crew discount on every line and cloned study stats', () {
    final e = make();
    e.state.gold = 100000;
    e.state.hiredCompanions.add('negotiator');
    e.studyS = {'negotiator': 100};
    const items = {'sugar': 12, 'pepper': 8};
    final preview = e.previewTownCart('lisbon','lisbon_grocery',items,t0);
    final gold = e.state.gold;
    final r = e.checkoutTownCart('lisbon','lisbon_grocery',items,t0,
        expectedOrder: 0, expectedPaid: preview.paid);
    expect(r.ok, isTrue, reason: r.message);
    expect(gold - e.state.gold, preview.paid);
    expect(e.state.lot('lisbon','sugar').qty, 12);
    expect(e.state.lot('lisbon','pepper').qty, 8);
  });
}
