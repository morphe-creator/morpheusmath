// Patch 5 기반: Lv4 클리어 + 서버 검증 게이트, 거점 도메인 모델,
// 잠금/준비 카드. 공개 매칭은 열리지 않아요.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_role_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';

const t0 = 1798761600000;

SailEngine engine({
  bool level4Cleared = false,
  String serverStatus = 'local',
  bool verifiedRecord = false,
  int gold = 10000,
}) {
  final e = SailEngine(SailEngine.newState(
      seed: 7, nowMs: t0, conflicts: true, unlockedLevel: 4));
  e.state.gold = gold;
  e.state.voyageProgress = e.state.voyageProgress.copyWith(
    level4Cleared: level4Cleared,
    serverStatus: serverStatus,
  );
  if (verifiedRecord) {
    e.state.levelRecords.add(const SailLevelRecord(
      attemptId: 'sail-lv4-test',
      clearedLevel: 4,
      unlockedLevel: 4,
      rulesVersion: kSailLevelRulesVersion,
      levelProfit: 15000,
      netAssets: 20000,
      debt: 0,
      settledVoyages: 8,
      usedVariables: [],
      createdMs: t0,
      status: SailLevelRecordStatus.verified,
    ));
  }
  return e;
}

void main() {
  group('Patch 5 게이트', () {
    test('Lv4 미클리어면 잠겨요', () {
      final e = engine();
      expect(e.roleGate, SailRoleGate.levelNotCleared);
      expect(e.startRoleBase(SailRole.baseKeeper, t0).ok, isFalse);
      expect(e.state.roleBase.started, isFalse);
    });

    test('로컬 클리어만으로는 열리지 않아요(서버 검증 대기)', () {
      final e = engine(level4Cleared: true, serverStatus: 'pending');
      expect(e.roleGate, SailRoleGate.awaitingVerification);
      expect(e.startRoleBase(SailRole.baseKeeper, t0).ok, isFalse);
    });

    test('verified 상태여도 검증된 Lv4 기록이 없으면 열리지 않아요', () {
      final e = engine(level4Cleared: true, serverStatus: 'verified');
      expect(e.roleGate, SailRoleGate.awaitingVerification);
    });

    test('반려되면 다시 도전 안내예요', () {
      final e = engine(level4Cleared: true, serverStatus: 'rejected');
      expect(e.roleGate, SailRoleGate.verificationRejected);
    });

    test('클리어 + 검증 기록이 있으면 거점을 시작할 수 있어요', () {
      final e = engine(
          level4Cleared: true,
          serverStatus: 'verified',
          verifiedRecord: true);
      expect(e.roleGate, SailRoleGate.open);
      final goldBefore = e.state.gold;
      final r = e.startRoleBase(SailRole.escort, t0);
      expect(r.ok, isTrue);
      expect(e.state.gold, goldBefore - kSailRoleBaseStartCost);
      expect(e.state.roleBase.started, isTrue);
      expect(e.state.roleBase.role, SailRole.escort);
      // 두 번 시작할 수 없어요.
      expect(e.startRoleBase(SailRole.merchant, t0).ok, isFalse);
    });

    test('시작 비용이 모자라면 시작하지 않아요', () {
      final e = engine(
          level4Cleared: true,
          serverStatus: 'verified',
          verifiedRecord: true,
          gold: 100);
      expect(e.startRoleBase(SailRole.baseKeeper, t0).ok, isFalse);
      expect(e.state.gold, 100);
    });

    test('공개 매칭은 게이트가 열려 있어도 닫혀 있어요', () {
      final e = engine(
          level4Cleared: true,
          serverStatus: 'verified',
          verifiedRecord: true);
      expect(kSailRolePublicMatchingEnabled, isFalse);
      expect(e.rolePublicMatchingAllowed, isFalse);
      expect(sailRolePublicMatchingAllowed(SailRoleGate.open), isFalse);
    });

    test('역할에 약탈 역할이 없어요', () {
      expect(SailRole.values.map((r) => r.label),
          containsAll(['상인', '호위대장', '검문관', '정보상', '협상가', '거점 운영자']));
      for (final role in SailRole.values) {
        expect(role.label.contains('해적'), isFalse);
        expect(role.detail.contains('빼앗'), isFalse);
      }
    });
  });

  group('Patch 5 거점 운영', () {
    SailRoleBaseState base() => sailRoleBaseInitial(SailRole.baseKeeper);

    test('하루 운영: 식량 소비·유지비·목재 채집', () {
      final r = sailRoleBaseTickDay(base());
      expect(r.ok, isTrue);
      // 식량 30 - 선원 6 = 24, 목재 10 + 채집 2명*2 = 14
      expect(r.state.food, 24);
      expect(r.state.timber, 14);
      // 자금 1500 - (10 + 6*3) = 1472
      expect(r.state.funds, 1472);
      expect(r.state.daysElapsed, 1);
      expect(r.state.crisis, SailRoleBaseCrisis.none);
    });

    test('밭은 5일 자라면 수확해요', () {
      var s = base();
      for (var i = 0; i < 5; i++) {
        s = sailRoleBaseTickDay(s).state;
      }
      // 식량 30 - 6*5 + 수확 12 = 12
      expect(s.food, 12);
      expect(s.farmGrowthDays, 0);
    });

    test('식량 부족이면 사기가 떨어지고 위기예요', () {
      final s = base().copyWith(food: 2);
      final r = sailRoleBaseTickDay(s);
      expect(r.state.food, 0);
      expect(r.state.crisis, SailRoleBaseCrisis.foodShortage);
      expect(r.state.morale, lessThan(s.morale));
    });

    test('자금이 음수가 되면 파산 위기예요(레벨·학습은 무관)', () {
      final s = base().copyWith(funds: 0);
      final r = sailRoleBaseTickDay(s);
      expect(r.state.funds, lessThan(0));
      expect(r.state.crisis, SailRoleBaseCrisis.bankrupt);
    });

    test('사기가 바닥이면 선원 일부가 떠나고 배정이 줄어요', () {
      final s = base().copyWith(food: 0, morale: 15, crew: 8);
      final r = sailRoleBaseTickDay(s);
      expect(r.state.crisis, SailRoleBaseCrisis.crewLeft);
      expect(r.state.crew, lessThan(8));
      expect(r.state.farmWorkers + r.state.timberWorkers,
          lessThanOrEqualTo(r.state.crew));
      expect(r.state.trust, lessThan(s.trust));
    });

    test('모집·밭 확장·배 제작은 비용과 자원을 지켜요', () {
      var s = base();
      final recruited = sailRoleRecruitCrew(s);
      expect(recruited.ok, isTrue);
      expect(recruited.state.crew, s.crew + 1);
      expect(recruited.state.funds, s.funds - kSailRoleBaseRecruitCost);
      s = recruited.state;

      final expanded = sailRoleExpandFarm(s);
      expect(expanded.ok, isTrue);
      expect(expanded.state.farmPlots, s.farmPlots + 1);
      expect(expanded.state.crewCapacity, s.crewCapacity + 2);
      s = expanded.state;

      final invested = sailRoleInvestTimberInShip(s);
      expect(invested.ok, isTrue);
      expect(invested.state.shipTimberInvested, 10);
      expect(invested.state.timber, s.timber - 10);
    });

    test('정원을 넘겨 모집하면 사기가 떨어져요', () {
      final s = base().copyWith(crew: base().crewCapacity);
      final r = sailRoleRecruitCrew(s);
      expect(r.ok, isTrue);
      expect(r.state.overcrowded, isTrue);
      expect(r.state.morale, lessThan(s.morale));
    });

    test('일 배정은 선원 수를 넘을 수 없어요', () {
      final r = sailRoleAssignWorkers(base(), farmWorkers: 5, timberWorkers: 5);
      expect(r.ok, isFalse);
    });

    test('시작 전에는 거점 행동이 실패해요', () {
      const s = SailRoleBaseState();
      expect(sailRoleBaseTickDay(s).ok, isFalse);
      expect(sailRoleRecruitCrew(s).ok, isFalse);
      expect(sailRoleExpandFarm(s).ok, isFalse);
      expect(sailRoleInvestTimberInShip(s).ok, isFalse);
    });
  });

  group('Patch 5 저장', () {
    test('거점 상태 JSON 왕복', () {
      final s = sailRoleBaseInitial(SailRole.negotiator)
          .copyWith(food: 41, morale: 55, daysElapsed: 3);
      final back = SailRoleBaseState.fromJson(
          jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>);
      expect(back.started, isTrue);
      expect(back.role, SailRole.negotiator);
      expect(back.food, 41);
      expect(back.morale, 55);
      expect(back.daysElapsed, 3);
    });

    test('옛 저장(role 키 없음)은 준비 상태로 읽히고 다시 쓰지 않아요', () {
      final e = engine();
      final json = e.state.toJson();
      expect(json.containsKey('role'), isFalse);
      final back = SailState.fromJson(
          jsonDecode(jsonEncode(json)) as Map<String, dynamic>);
      expect(back.roleBase.started, isFalse);
    });

    test('시작한 거점은 시즌이 바뀌어도 이어져요', () {
      final e = engine(
          level4Cleared: true,
          serverStatus: 'verified',
          verifiedRecord: true);
      expect(e.startRoleBase(SailRole.informant, t0).ok, isTrue);
      e.startNextSeason(t0 + 1000);
      expect(e.state.roleBase.started, isTrue);
      expect(e.state.roleBase.role, SailRole.informant);
    });
  });

  testWidgets('잠금 카드가 이유와 공개 매칭 닫힘을 보여 줘요', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = SailController(
      repo: SailRepository(prefs),
      notifier: SailInAppNotifier(),
      isDeveloper: false,
      clock: () => t0,
      initial: SailEngine.newState(seed: 7, nowMs: t0, unlockedLevel: 4),
      autoTick: false,
    );
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: SailRoleGateCard(c: c)),
    ));
    expect(find.byKey(const ValueKey('sail-role-gate-card')), findsOneWidget);
    expect(find.textContaining('Lv 4 클리어 뒤에 열려요'), findsOneWidget);
    expect(find.textContaining('공개 매칭'), findsWidgets);
    expect(find.textContaining('빼앗는 역할은 없고'), findsOneWidget);
  });
}
