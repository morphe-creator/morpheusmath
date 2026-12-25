// Patch 4A: Lv4 세율 사건, 민란(세금·물건값·신뢰도·순찰·해적
// 출몰), 마을 상인·행인 말풍선, 정부 세금/순찰 연결.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_government.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_level_rules.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_voyage_progress.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_voyage_sim.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const t0 = 1798761600000;

int atDay(double day) => t0 + (day * kSailMsPerGameDay).round();

SailEngine engine({
  int level = 4,
  int seed = 73,
  bool conflicts = true,
}) =>
    SailEngine(SailEngine.newState(
      seed: seed,
      nowMs: t0,
      conflicts: conflicts,
      unlockedLevel: level,
    ));

/// 원하는 종류의 사건을 가진 시드를 찾아요(결정론적 탐색).
({int seed, SailGovernmentEvent event}) findEvent(
    SailGovernmentEventKind kind) {
  for (var seed = 1; seed < 200; seed++) {
    for (final e in sailGovernmentEventsForSeason(seed, 1)) {
      if (e.kind == kind) return (seed: seed, event: e);
    }
  }
  throw StateError('event not found: $kind');
}

/// 사건 항구로 가는 해로 계획(중립 엔진과 같은 조건으로 비교해요).
SailPlan planTo(SailEngine e, SailGovernmentEvent event) {
  for (final origin in event.nearPorts) {
    final routes = sailRoutesBetween(origin, event.portId)
        .where((r) => r.kind == SailRouteKind.sea)
        .toList();
    if (routes.isEmpty) continue;
    e.state.ships.first.portId = origin;
    e.state.gold = 100000;
    e.state.warehouses[origin] = {'sugar': SailLot(10, 300)};
    e.state.posts.addAll([origin, event.portId]);
    return SailPlan(
      origin: origin,
      dest: event.portId,
      routeId: routes.first.id,
      shipId: e.state.ships.first.id,
      cargo: const {'sugar': 10},
      crew: const SailCrew(sailors: 6),
    );
  }
  throw StateError('no sea route to ${event.portId}');
}

void main() {
  group('정부 사건 일정(순수 함수)', () {
    test('시즌마다 인상·감세·민란·소탕이 한 번씩, 겹치지 않아요', () {
      for (final seed in [1, 73, 4242]) {
        final events = sailGovernmentEventsForSeason(seed, 1);
        expect(events, hasLength(4));
        expect(events.map((e) => e.kind).toSet(),
            SailGovernmentEventKind.values.toSet());
        for (var i = 0; i < events.length; i++) {
          final e = events[i];
          expect(e.signalStartDay, e.startDay - 10);
          expect(e.endDay, greaterThan(e.startDay));
          if (i > 0) {
            expect(e.signalStartDay,
                greaterThanOrEqualTo(events[i - 1].endDay));
          }
        }
        // 같은 시드·시즌이면 언제나 같은 일정이에요.
        final again = sailGovernmentEventsForSeason(seed, 1);
        expect(again.map((e) => e.id), events.map((e) => e.id));
        expect(again.map((e) => e.portId), events.map((e) => e.portId));
      }
    });

    test('세율·물건값·순찰·해적·관세·신뢰도 배율표', () {
      SailGovernmentEvent ev(SailGovernmentEventKind kind) =>
          SailGovernmentEvent(
            id: 'x',
            seasonNo: 1,
            index: 0,
            kind: kind,
            portId: 'lisbon',
            startDay: 100,
            endDay: 140,
          );
      final levy = ev(SailGovernmentEventKind.levy);
      expect(levy.taxFactorFor('lisbon'), 1.5);
      expect(levy.raidMul, lessThan(1));
      expect(levy.customsMul, greaterThan(1));
      expect(levy.priceFactor('lisbon', 'sugar'), greaterThan(1));

      final relief = ev(SailGovernmentEventKind.relief);
      expect(relief.taxFactorFor('lisbon'), 0.6);
      expect(relief.raidMul, greaterThan(1));
      expect(relief.priceFactor('lisbon', 'sugar'), lessThan(1));

      final rebellion = ev(SailGovernmentEventKind.rebellion);
      // 징수 마비로 세금은 줄지만 이웃 항구는 진압 비용을 전가해요.
      expect(rebellion.taxFactorFor('lisbon'), 0.7);
      expect(rebellion.taxFactorFor(rebellion.nearPorts.first), 1.2);
      expect(rebellion.priceFactor('lisbon', 'sugar'), 1.30);
      expect(rebellion.priceFactor('lisbon', 'silk'), 0.90);
      expect(rebellion.patrolStrength, lessThan(1));
      expect(rebellion.raidMul, 1.8);
      expect(rebellion.customsMul, lessThan(1));
      expect(rebellion.trustDeltaFor('lisbon'), -6);
      expect(rebellion.trustDeltaFor(rebellion.nearPorts.first), -2);
      expect(rebellion.trustDeltaFor('busan'), 0);

      final crackdown = ev(SailGovernmentEventKind.crackdown);
      expect(crackdown.taxFactorFor('lisbon'), 1.3);
      expect(crackdown.patrolStrength, greaterThan(1));
      expect(crackdown.raidMul, lessThan(levy.raidMul));

      // 항로가 사건 항구에 닿으면 전체, 이웃에만 닿으면 절반만 번져요.
      final direct = sailRoutesBetween('lisbon', 'london').first;
      expect(rebellion.raidMulForRoute(direct), 1.8);
      final far = sailRoutesBetween('malacca', 'nagasaki').first;
      expect(rebellion.raidMulForRoute(far), 1.0);
    });

    test('관세 검문 확률은 순찰 배율을 따라요', () {
      final land = sailRoutesBetween('alexandria', 'calicut')
          .firstWhere((r) => r.customsRisk > 0);
      final base = sailCustomsChance(land, null);
      expect(sailCustomsChance(land, null, patrolMul: 1.4),
          greaterThan(base));
      expect(
          sailCustomsChance(land, null, patrolMul: 0.4), lessThan(base));
      expect(sailCustomsChance(land, null, customsOn: false), 0);
    });
  });

  group('Lv4 중립화와 연결', () {
    test('Lv3에서는 세율·민란·말풍선이 모두 중립이에요', () {
      final found = findEvent(SailGovernmentEventKind.rebellion);
      final day = found.event.startDay + 1;
      final lv3 = engine(level: 3, seed: found.seed);
      final neutral = engine(level: 3, seed: found.seed, conflicts: false);
      expect(lv3.activeGovernmentEvent(atDay(day)), isNull);
      expect(lv3.townSignals(found.event.portId, atDay(day)), isEmpty);
      expect(lv3.governmentBrief(found.event.portId, atDay(day)), '');
      lv3.state.posts.add(found.event.portId);
      neutral.state.posts.add(found.event.portId);
      expect(
        lv3.quote(found.event.portId, 'sugar', atDay(day)).buy,
        neutral.quote(found.event.portId, 'sugar', atDay(day)).buy,
      );
    });

    test('민란이면 필수품 값이 뛰고 세율·순찰이 항로에 반영돼요', () {
      // 분쟁 가격 효과가 겹치지 않는 민란을 골라요.
      late int seed;
      late SailGovernmentEvent event;
      outer:
      for (var s = 1; s < 200; s++) {
        for (final e in sailGovernmentEventsForSeason(s, 1)) {
          if (e.kind != SailGovernmentEventKind.rebellion) continue;
          final probe = engine(seed: s);
          final c = probe.conflictAtDay(e.startDay + 1);
          if (c == null || c.priceFactor(e.portId, 'sugar') == 1.0) {
            seed = s;
            event = e;
            break outer;
          }
        }
      }
      final day = event.startDay + 1;
      final e = engine(seed: seed);
      final neutral = engine(seed: seed, conflicts: false);
      expect(e.activeGovernmentEvent(atDay(day))?.id, event.id);
      e.state.posts.add(event.portId);
      neutral.state.posts.add(event.portId);
      final buy = e.quote(event.portId, 'sugar', atDay(day)).buy!;
      final baseBuy = neutral.quote(event.portId, 'sugar', atDay(day)).buy!;
      expect(buy, greaterThan(baseBuy));

      final plan = planTo(e, event);
      final neutralPlan = planTo(neutral, event);
      final est = e.estimate(plan, atDay(day));
      final baseEst = neutral.estimate(neutralPlan, atDay(day));
      // 민란 항구 입항세는 징수 마비로 줄어요(세율 ×0.7).
      expect(est.ledger.costOf('tax'),
          lessThan(baseEst.ledger.costOf('tax')));
      expect(est.governmentNote, contains('민란'));

      final opts = e.routeOptions(
          plan.origin, plan.dest, plan.crew, plan.shipId, atDay(day));
      final baseOpts = neutral.routeOptions(neutralPlan.origin,
          neutralPlan.dest, neutralPlan.crew, neutralPlan.shipId, atDay(day));
      final opt = opts.firstWhere((o) => o.route.id == plan.routeId);
      final baseOpt =
          baseOpts.firstWhere((o) => o.route.id == plan.routeId);
      expect(opt.pirateActivityMul, 1.8);
      expect(opt.patrolStrength, lessThan(1));
      expect(opt.raidChance, greaterThan(baseOpt.raidChance));
      expect(opt.governmentNote, contains('해적 출몰'));
    });

    test('세율 인상이면 입항세가 오르고 해적 출몰은 줄어요', () {
      final found = findEvent(SailGovernmentEventKind.levy);
      final day = found.event.startDay + 1;
      final e = engine(seed: found.seed);
      final neutral = engine(seed: found.seed, conflicts: false);
      final plan = planTo(e, found.event);
      final neutralPlan = planTo(neutral, found.event);
      final est = e.estimate(plan, atDay(day));
      final baseEst = neutral.estimate(neutralPlan, atDay(day));
      expect(est.ledger.costOf('tax'),
          greaterThan(baseEst.ledger.costOf('tax')));
      final opt = e
          .routeOptions(
              plan.origin, plan.dest, plan.crew, plan.shipId, atDay(day))
          .firstWhere((o) => o.route.id == plan.routeId);
      expect(opt.pirateActivityMul, lessThan(1));
      expect(opt.patrolStrength, greaterThan(1));
    });

    test('출항 스냅샷에 순찰·세율이 남고 사용 변수가 기록돼요', () {
      final found = findEvent(SailGovernmentEventKind.rebellion);
      final day = found.event.startDay + 1;
      final e = engine(seed: found.seed);
      final plan = planTo(e, found.event);
      final r = e.launch(plan, atDay(day));
      expect(r.ok, isTrue, reason: r.error);
      expect(r.voyage!.patrolMul, 1.8);
      expect(r.voyage!.govTaxMul, 0.7);
      expect(r.voyage!.governmentNote, contains('민란'));
      expect(e.state.voyageProgress.usedVariables,
          containsAll(['governmentTax', 'governmentPatrol', 'rebellion']));
      // JSON 왕복에서도 스냅샷이 유지돼요(Patch 4B 전제).
      final back = SailState.fromJson(
          jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>);
      expect(back.voyages.first.patrolMul, 1.8);
      expect(back.voyages.first.govTaxMul, 0.7);
      expect(back.voyages.first.governmentNote, contains('민란'));
    });
  });

  group('마을 말풍선과 민란 신뢰도', () {
    test('전조 기간에 상인·행인 말풍선으로 위험을 예고해요', () {
      final found = findEvent(SailGovernmentEventKind.rebellion);
      final e = engine(seed: found.seed);
      final day = found.event.startDay - 5;
      // 전조에는 아직 숫자 효과가 없어요.
      expect(e.activeGovernmentEvent(atDay(day)), isNull);
      final signals = e.townSignals(found.event.portId, atDay(day));
      expect(signals, hasLength(3));
      expect(signals.every((s) => s.isWarning), isTrue);
      expect(signals.map((s) => s.speaker),
          containsAll(['시장 상인', '선술집 항해자', '행인']));
      expect(e.governmentBrief(found.event.portId, atDay(day)),
          contains('전조'));
      // 먼 항구에서는 소문 한마디만 들려요.
      final far = kSailPorts
          .map((p) => p.id)
          .firstWhere((id) => !found.event.touchesPort(id));
      expect(e.townSignals(far, atDay(day)), hasLength(1));
    });

    test('바이올렛 정보 품질이 높으면 말풍선 신뢰도를 정확히 읽어요', () {
      final found = findEvent(SailGovernmentEventKind.levy);
      final day = found.event.startDay - 3;
      final low = sailTownSignalsFor(found.event,
          currentPort: found.event.portId, day: day, infoQuality: 0);
      final high = sailTownSignalsFor(found.event,
          currentPort: found.event.portId, day: day, infoQuality: 1);
      for (var i = 0; i < low.length; i++) {
        expect(high[i].reliability, greaterThan(low[i].reliability));
        expect(high[i].text, low[i].text);
      }
    });

    test('민란 시작 때 신뢰도가 한 번만 떨어지고 저장에 남아요', () {
      final found = findEvent(SailGovernmentEventKind.rebellion);
      final e = engine(seed: found.seed);
      final port = found.event.portId;
      final before = e.trustOf(port);
      final tick = e.sync(atDay(found.event.startDay + 1));
      expect(tick.governmentStarted.map((g) => g.id),
          contains(found.event.id));
      expect(e.trustOf(port), before - 6);
      // 다시 동기화해도 중복 적용되지 않아요.
      final tick2 = e.sync(atDay(found.event.startDay + 2));
      expect(tick2.governmentStarted, isEmpty);
      expect(e.trustOf(port), before - 6);
      final back = SailState.fromJson(
          jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>);
      expect(back.governmentApplied, contains(found.event.id));
    });

    test('규칙 버전 4: Patch 3 저장은 레벨을 유지하고 버전만 올라요', () {
      expect(kSailLevelRulesVersion, 6); // Patch 5에서 6으로 올랐어요
      final state = SailEngine.newState(seed: 73, nowMs: t0);
      state.voyageProgress = const SailVoyageProgress(
        unlockedLevel: 3,
        levelStartNetAssets: 2100,
        rulesVersion: 3,
      );
      final e = SailEngine(state);
      expect(e.level, 3);
      expect(e.state.voyageProgress.rulesVersion, 6);
    });
  });
}
