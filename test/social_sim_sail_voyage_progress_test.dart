import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_voyage_progress.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const t0 = 1798761600000;

SailEngine makeEngine() => SailEngine(SailEngine.newState(seed: 73, nowMs: t0));

Map<String, dynamic> serialized(SailEngine e) =>
    jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>;

void main() {
  test('realized profits minus losses unlock permanently, not based on gold', () {
    final e = makeEngine();
    expect(e.state.gold, greaterThan(SailVoyageProgress.level2Target));
    expect(e.state.voyageProgress.level, 1);
    // Patch 2: 대출은 Lv3부터 열려요. 빌린 돈으로 레벨을 열 수 없어요.
    expect(e.borrow(t0).ok, isFalse);
    e.devAddGold(2500);
    expect(e.state.voyageProgress.net, 0);

    // Unprofitable fixture: stocked crates carry acquisition cost.
    e.state.warehouses.putIfAbsent('lisbon', () => {})['sugar'] = SailLot(1, 5000);
    final loss = e.sell('lisbon', 'sugar', 1, t0);
    expect(loss.ok, isTrue);
    expect(loss.realizedProfit, lessThan(0));
    expect(e.state.voyageProgress.net, loss.realizedProfit);
    expect(e.state.voyageProgress.level, 1);
  });

  test('threshold latch survives later losses, round-trip and season change', () {
    final e = makeEngine();
    const target = SailVoyageProgress.level2Target;
    // 누적 거래 순이익 래치는 Patch 2 이전 기록에서만 유지돼요.
    e.state.voyageProgress =
        const SailVoyageProgress(rulesVersion: 1).record(target - 1);
    expect(e.state.voyageProgress.level, 1);
    e.state.voyageProgress = e.state.voyageProgress.record(1);
    expect(e.state.voyageProgress.level, 2);
    e.state.voyageProgress = e.state.voyageProgress.record(-target * 2);
    expect(e.state.voyageProgress.net, -target);
    e.state = SailState.fromJson(serialized(e));
    expect(e.state.voyageProgress.level, 2);
    e.startNextSeason(t0 + 1);
    expect(e.state.voyageProgress.level, 2);
    expect(e.state.voyageProgress.net, -target);
  });

  for (final autoSell in [true, false]) {
    test('settled voyage counted once and legacy save remains usable: autoSell=$autoSell', () {
      final e = makeEngine();
      final route = sailRoutesBetween('lisbon', 'london').first;
      final ship = e.state.ships.first;
      expect(e.buy('lisbon', 'sugar', 18, t0).ok, isTrue);
      final plan = SailPlan(
        origin: 'lisbon', dest: 'london',
        routeId: route.id, shipId: ship.id, cargo: const {'sugar': 18},
        crew: SailCrew(sailors: sailShipType(ship.typeId).minCrew), autoSell: autoSell,
      );
      final launch = e.launch(plan, t0);
      expect(launch.ok, isTrue, reason: launch.error);
      final voyage = launch.voyage!;
      expect(e.state.voyageProgress.net, 0);
      e.sync(voyage.arriveMs);
      final s = voyage.settlement!;
      final observed = e.state.voyageProgress.net;
      expect(observed, sailSettledTradeNet(voyage, s));
      if (autoSell) {
        expect(observed, s.net);
      } else {
        expect(observed, lessThanOrEqualTo(0));
        if (s.lost.isEmpty) expect(observed, 0);
      }
      e.sync(voyage.arriveMs + 1);
      expect(e.state.voyageProgress.net, observed);
      final legacy = serialized(e)..remove('voyageProgress');
      final migrated = SailState.fromJson(legacy);
      expect(migrated.gold, e.state.gold);
      expect(migrated.voyageProgress.net, observed);
      e.state = SailState.fromJson(serialized(e));
      expect(e.state.voyageProgress.net, observed);
    });
  }
}
