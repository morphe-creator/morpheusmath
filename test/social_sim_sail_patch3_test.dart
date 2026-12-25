// Patch 3: Lv3 경영 변수 연결, 보험(5.5%/65%), 파산 처리 단계,
// 서버 레벨 기록 준비(로컬 개방과 서버 확정 분리).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_finance.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_level_record.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_level_rules.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_pricing.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const t0 = 1798761600000;

SailEngine atLevel(int level, {int seed = 73}) => SailEngine(
    SailEngine.newState(seed: seed, nowMs: t0, unlockedLevel: level));

SailPlan insuredPlan(SailEngine e) {
  final route = sailRoutesBetween('lisbon', 'london')
      .firstWhere((r) => r.kind == SailRouteKind.sea);
  return SailPlan(
    origin: 'lisbon',
    dest: 'london',
    routeId: route.id,
    shipId: e.state.ships.first.id,
    cargo: const {'sugar': 10},
    crew: const SailCrew(sailors: 6),
    insured: true,
  );
}

void main() {
  group('보험 규칙(순수 함수)', () {
    test('보험료 5.5% 올림, 보상 65% 내림', () {
      expect(sailInsurancePremium(1000), 55);
      expect(sailInsurancePremium(999), 55); // 54.945 → 55
      expect(sailInsurancePremium(0), 0);
      expect(sailInsurancePayout(400), 260);
      expect(sailInsurancePayout(101), 65); // 65.65 → 65
      expect(sailInsurancePayout(0), 0);
    });

    test('습격·폭풍만 보상하고 관세·날씨 지연은 제외해요', () {
      expect(sailInsuranceCovers(SailVoyageEventType.pirateAttack), isTrue);
      expect(sailInsuranceCovers(SailVoyageEventType.banditAttack), isTrue);
      expect(sailInsuranceCovers(SailVoyageEventType.storm), isTrue);
      expect(sailInsuranceCovers(SailVoyageEventType.customsCheck), isFalse);
      expect(sailInsuranceCovers(SailVoyageEventType.sandstorm), isFalse);
      expect(sailInsuranceCovers(SailVoyageEventType.snowstorm), isFalse);
      expect(sailInsuranceCovers(SailVoyageEventType.emergencySupplies),
          isFalse);
    });
  });

  group('보험 가입·정산', () {
    test('Lv2에서는 보험이 잠겨 있어요', () {
      final e = atLevel(2);
      e.state.warehouses['lisbon'] = {'sugar': SailLot(10, 1000)};
      final errs = e.validate(insuredPlan(e), nowMs: t0);
      expect(errs.join(), contains('보험'));
      expect(errs.join(), contains('Lv 3'));
    });

    test('Lv3 보험료가 예상 정산서와 출항 비용에 들어가요', () {
      final e = atLevel(3);
      e.state.gold = 10000;
      e.state.warehouses['lisbon'] = {'sugar': SailLot(10, 1000)};
      final plan = insuredPlan(e);
      final est = e.estimate(plan, t0);
      expect(est.ok, isTrue, reason: est.errors.join());
      expect(est.insurancePremium, 55);
      expect(est.ledger.costOf('insurance'), 55);
      final goldBefore = e.state.gold;
      final r = e.launch(plan, t0);
      expect(r.ok, isTrue, reason: r.error);
      expect(r.voyage!.insured, isTrue);
      expect(r.voyage!.insurancePremium, 55);
      expect(goldBefore - e.state.gold, est.prepaid);
      expect(e.state.voyageProgress.usedVariables, contains('insurance'));
    });

    test('습격 손실만 65% 보상하고 관세는 보상하지 않아요', () {
      final e = atLevel(3);
      e.state.gold = 10000;
      e.state.warehouses['lisbon'] = {'sugar': SailLot(10, 1000)};
      final r = e.launch(insuredPlan(e), t0);
      expect(r.ok, isTrue, reason: r.error);
      final v = r.voyage!;
      // Patch 4B 조우가 있으면 자동전투 손실이 섞이므로 옛 항해로 봐요.
      v.encounter = null;
      // 기존 사건의 손실을 지우고 검증용 사건만 남겨요.
      v.events.removeWhere((ev) => ev.lost.isNotEmpty);
      v.events.add(SailVoyageEvent(
        id: 'test-pirate',
        type: SailVoyageEventType.pirateAttack,
        dayOffset: 1,
        atMs: t0 + 1,
        lost: const {'sugar': 4},
        text: '해적 습격으로 설탕 4상자를 잃었어요.',
      ));
      v.events.add(SailVoyageEvent(
        id: 'test-customs',
        type: SailVoyageEventType.customsCheck,
        dayOffset: 1,
        atMs: t0 + 1,
        amount: 80,
        text: '관세 검문에 걸렸어요.',
      ));
      e.sync(v.arriveMs);
      final s = v.settlement!;
      expect(s.insurancePremium, 55);
      expect(s.insuranceVerifiedLoss, 400); // 원가 1,000 × 4/10
      expect(s.insurancePayout, 260); // 400 × 65%
      expect(s.ledger.costOf('insurance'), 55);
      expect(
          s.ledger.revenues
              .where((l) => l.key == 'insurancePayout')
              .fold<int>(0, (a, l) => a + l.amount),
          260);
      expect(s.reasons.join(), contains('보험 보상 260두캇'));
    });

    test('보험 JSON 왕복과 옛 저장 기본값', () {
      final e = atLevel(3);
      e.state.gold = 10000;
      e.state.warehouses['lisbon'] = {'sugar': SailLot(10, 1000)};
      final r = e.launch(insuredPlan(e), t0);
      expect(r.ok, isTrue, reason: r.error);
      final back = SailState.fromJson(
          jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>);
      expect(back.voyages.last.insured, isTrue);
      expect(back.voyages.last.insurancePremium, 55);
      // 옛 저장(보험 키 없음)은 미가입으로 읽혀요.
      final j = jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>;
      ((j['voy'] as List).last as Map).remove('ins');
      ((j['voy'] as List).last as Map).remove('ipr');
      final legacy = SailState.fromJson(j);
      expect(legacy.voyages.last.insured, isFalse);
      expect(legacy.voyages.last.insurancePremium, 0);
      expect(legacy.levelRecords, isEmpty);
      expect(legacy.bankruptcyCount, 0);
    });
  });

  group('Lv3 경영 변수 사용 기록', () {
    test('대출·프리미엄 판매가 usedVariables에 남아요', () {
      final e = atLevel(3);
      expect(e.borrow(t0).ok, isTrue);
      expect(e.state.voyageProgress.usedVariables, contains('loan'));
      e.state.warehouses['lisbon'] = {'sugar': SailLot(10, 500)};
      final r = e.sellPriced('lisbon', 'sugar', 5, SailPriceTier.premium15,
          SailDiffStrategy.packaging, t0);
      expect(r.sale.ok, isTrue, reason: r.sale.error);
      expect(e.state.voyageProgress.usedVariables, contains('premiumSale'));
    });
  });

  group('파산 처리 단계', () {
    test('Lv2는 긴급 대출까지만, 창고·선박을 건드리지 않아요', () {
      final e = atLevel(2);
      e.state.gold = 0;
      e.state.debt = 5000;
      e.state.warehouses['lisbon'] = {'sugar': SailLot(10, 2000)};
      expect(e.resolveInsolvency(t0), isEmpty);
      expect(e.state.warehouses['lisbon']!['sugar']!.qty, 10);
      expect(e.state.ships.length, 1);
      expect(e.state.debt, 5000);
    });

    test('Lv3은 창고 강제 매각 → 여분 선박 압류 순서로 갚아요', () {
      final e = atLevel(3);
      e.state.gold = 0;
      e.state.debt = 5000;
      e.state.hiredCompanions.add('navigator');
      e.state.warehouses['lisbon'] = {'sugar': SailLot(10, 2000)};
      e.state.ships.add(SailShip(
          id: 's9', typeId: 'caravel', name: '모페호', portId: 'lisbon'));
      final msgs = e.resolveInsolvency(t0);
      expect(msgs.length, 2);
      expect(msgs.first, contains('창고 재고'));
      expect(msgs.last, contains('압류'));
      // 강제 매각 2,000×70%=1,400, 압류 캐러벨 3,000×50%=1,500 상환.
      expect(e.state.debt, 5000 - 1400 - 1500);
      expect(e.state.warehouses['lisbon'], isEmpty);
      expect(e.state.ships.length, 1);
      expect(e.level, 3);
      expect(e.state.hiredCompanions, contains('navigator'));
      expect(e.state.bankruptcyCount, 0); // Lv3은 재시작까지 가지 않아요
    });

    test('Lv4는 파산 재시작하되 동료·열린 레벨을 유지해요', () {
      final e = atLevel(4);
      e.state.gold = 0;
      e.state.debt = 5000;
      e.state.hiredCompanions.add('guard');
      final msgs = e.resolveInsolvency(t0);
      expect(msgs.join(), contains('파산 재시작'));
      expect(e.state.debt, 0);
      expect(e.state.gold, kSailBankruptcyRestartGold);
      expect(e.state.ships.length, 1);
      expect(e.state.ships.first.portId, 'lisbon');
      expect(e.state.bankruptcyCount, 1);
      expect(e.level, 4);
      expect(e.state.hiredCompanions, contains('guard'));
    });

    test('정상 상태에서는 아무 단계도 적용하지 않아요', () {
      final e = atLevel(4);
      expect(e.resolveInsolvency(t0), isEmpty);
      expect(e.state.bankruptcyCount, 0);
    });
  });

  group('서버 레벨 기록 준비', () {
    test('로컬 개방 즉시 pending 기록이 남고 서버 확정은 분리돼요', () {
      final e = atLevel(3);
      e.state.gold = 7500;
      e.state.voyageProgress = e.state.voyageProgress.copyWith(
        levelStartNetAssets: 0,
        settledVoyagesInLevel: 8,
        usedVariables: {'insurance', 'loan'},
      );
      e.sync(t0);
      expect(e.level, 4); // 로컬 개방은 서버를 기다리지 않아요
      expect(e.state.levelRecords.length, 1);
      final rec = e.state.levelRecords.single;
      expect(rec.clearedLevel, 3);
      expect(rec.unlockedLevel, 4);
      expect(rec.status, SailLevelRecordStatus.pending);
      expect(rec.usedVariables, containsAll(['insurance', 'loan']));
      expect(e.state.voyageProgress.serverStatus, 'pending');
      // payload에 개인 식별 정보가 없어요.
      final payload = rec.toServerPayload();
      expect(payload.keys,
          isNot(contains(anyOf('email', 'name', 'school', 'deviceId'))));
      // 서버 확정 반영은 로컬 개방을 되돌리지 않아요.
      expect(e.applyServerVerdict(rec.attemptId, verified: true), isTrue);
      expect(e.state.levelRecords.single.status,
          SailLevelRecordStatus.verified);
      expect(e.level, 4);
      expect(e.applyServerVerdict('없는-id', verified: true), isFalse);
    });

    test('기록 JSON 왕복', () {
      final rec = SailLevelRecord(
        attemptId: sailLevelAttemptId(
            clearedLevel: 4,
            seasonNo: 1,
            settledVoyages: 8,
            netAssets: 20000,
            createdMs: t0),
        clearedLevel: 4,
        unlockedLevel: 4,
        rulesVersion: kSailLevelRulesVersion,
        levelProfit: 15000,
        netAssets: 20000,
        debt: 0,
        settledVoyages: 8,
        usedVariables: const ['insurance'],
        createdMs: t0,
      );
      final back = SailLevelRecord.fromJson(
          jsonDecode(jsonEncode(rec.toJson())) as Map<String, dynamic>);
      expect(back.attemptId, rec.attemptId);
      expect(back.status, SailLevelRecordStatus.pending);
      expect(back.levelProfit, 15000);
    });
  });
}
