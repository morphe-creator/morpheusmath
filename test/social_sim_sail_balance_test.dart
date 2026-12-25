// 밸런스 점검: 자동 상인 봇이 현실 1주일(한 시즌)을 접속 빈도별로 플레이해 봐요.
// 결과 표는 MANIFEST의 「게임 밸런스」 절과 등급 기준의 근거예요.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_core.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const int t0 = 1767225600000;
const int hour = 60 * 60 * 1000;

void botAct(SailEngine e, int now, {required bool smart}) {
  e.sync(now);
  // Patch 4B: 탐지된 조우는 자동전투(균형)로 해결해요.
  e.resolvePendingEncountersAuto(now);
  if (e.state.ended) return;
  if (e.state.debt > 0 && e.state.gold > e.state.debt + 2000) e.repay(now);
  if (e.state.gold < 400 && e.activeVoyages.isEmpty) e.borrow(now);
  // 배 늘리기
  const order = ['caravel', 'carrack', 'galleon'];
  for (final port in e.state.posts) {
    if (e.shipsAt(port).isEmpty || e.state.ships.length >= kSailMaxShips) continue;
    for (final t in order.reversed) {
      final price = e.shipPriceAt(port, t);
      if (e.state.gold > price + 2500) {
        e.buyShip(port, t, now);
        break;
      }
    }
  }
  for (final ship in [...e.state.ships.where((s) => s.portId != null)]) {
    final from = ship.portId!;
    final st = sailShipType(ship.typeId);
    // 창고에 남은 짐은 먼저 팔기
    for (final g in kSailGoods) {
      final q = e.state.lot(from, g.id).qty;
      if (q > 0) e.sell(from, g.id, q, now);
    }
    SailPlan? best;
    var bestScore = -1e9;
    for (final dest in sailNeighbors(from)) {
      for (final r in sailRoutesBetween(from, dest)) {
        if (r.kind != SailRouteKind.sea) continue;
        final crew = SailCrew(sailors: st.minCrew, guards: smart ? math.min(2, st.maxGuards) : 0, navigators: smart ? 1 : 0);
        final empty = SailPlan(origin: from, dest: dest, routeId: r.id, shipId: ship.id, cargo: const {}, crew: crew);
        final trip = e.estimate(empty, now);
        final transport = trip.ledger.totalCost;
        final days = math.max(1, trip.plannedDays);
        for (final g in kSailGoods) {
          final qb = e.quote(from, g.id, now).buy;
          if (qb == null) continue;
          final qsKnown = e.quote(dest, g.id, now).sell;
          final qs = qsKnown ?? (sailRawPrice(dest, g.id) * 0.9).round();
          final budget = e.state.gold - trip.prepaid - 100;
          final qty = math.min(st.capacity, budget ~/ math.max(1, (qb * 1.25).round()));
          if (qty <= 0) continue;
          final cost = e.previewTrade(from, g.id, qty, true, now).discounted;
          final rev = (qs * qty * (smart ? 0.8 : 0.9)).round();
          final score = (rev - cost - transport) / days;
          if (score > bestScore) {
            bestScore = score;
            best = SailPlan(origin: from, dest: dest, routeId: r.id, shipId: ship.id, cargo: {g.id: qty}, crew: crew);
          }
        }
        if (best == null && bestScore < -1e8) {
          bestScore = -transport / days;
          best = empty;
        }
      }
    }
    // 손해 보는 항해는 하지 않고 기다려요(정박 중엔 운항비가 들지 않아요).
    if (best == null || bestScore <= 5) continue;
    for (final c in best.cargo.entries) {
      if (!e.buy(from, c.key, c.value, now).ok) return;
    }
    e.launch(best, now);
  }
}

({int profit, String grade, int ships, int voyages, List<int> curve}) play(int seed, List<int> sessionHours,
    {bool smart = true}) {
  // 밸런스 봇은 대출·복수 선박을 쓰는 경험자(Lv4) 기준이에요.
  // Lv1~2 중립화와 바람·피로도 반영 뒤 등급 컷은 재시뮬레이션이 필요해요.
  final e = SailEngine(SailEngine.newState(seed: seed, nowMs: t0, unlockedLevel: 4));
  final curve = <int>[];
  for (var d = 0; d < 7; d++) {
    for (final h in sessionHours) {
      botAct(e, t0 + d * 24 * hour + h * hour, smart: smart);
    }
    e.sync(t0 + (d + 1) * 24 * hour - 1);
    curve.add(e.report().profit);
  }
  e.sync(t0 + kSailSeasonRealMs + 1);
  final r = e.report();
  return (profit: r.profit, grade: r.grade, ships: e.state.ships.length, voyages: r.voyages, curve: curve);
}

void main() {
  test('밸런스: 접속 빈도별 1주일 기대 수익 곡선', () {
    final patterns = <String, List<int>>{
      '하루 1번(저녁)': [19],
      '하루 2번(아침·저녁)': [7, 20],
      '하루 3번(아침·하교·저녁)': [7, 16, 20],
      '하루 6번(자주)': [7, 10, 13, 16, 19, 22],
      '매시간(깨어 있는 동안)': [for (var h = 7; h <= 22; h++) h],
    };
    final lines = <String>[];
    final meds = <int>[];
    for (final p in patterns.entries) {
      final results = [for (var s = 1; s <= 6; s++) play(s * 97, p.value)];
      results.sort((a, b) => a.profit.compareTo(b.profit));
      final med = results[results.length ~/ 2];
      lines.add('${p.key}: 중앙값 순이익 ${sailFmt(med.profit)} (${med.grade}), 범위 ${sailFmt(results.first.profit)} ~ '
          '${sailFmt(results.last.profit)}, 선박 ${med.ships}척, 항해 ${med.voyages}회, 일별 곡선 ${med.curve.map(sailFmt).join(' → ')}');
      meds.add(med.profit);
    }
    // ignore: avoid_print
    print('BALANCE\n${lines.join('\n')}');
    for (final m in meds) {
      expect(m, greaterThan(0));
    }
    int cut(String g) => kSailGradeCut.firstWhere((c) => c.$1 == g).$2;
    // P1 밸런스(7일 시즌): 하루 1번도 B 이상, 하루 2번이면 A, 자주 들어오면 S에 닿아요.
    expect(meds[0], greaterThanOrEqualTo(cut('B')), reason: '하루 1번 중앙값은 B 이상');
    expect(meds[1], greaterThanOrEqualTo(cut('A')), reason: '하루 2번 중앙값은 A 이상');
    expect(meds.last, greaterThanOrEqualTo(cut('S')), reason: '매시간 중앙값은 S');
    // 접속 빈도 격차(매시간 ÷ 하루 1번)는 예전 약 11배 → 6배 이하로 줄여요.
    expect(meds.last / meds[0], lessThanOrEqualTo(6.0));
  });
}
