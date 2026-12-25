// Patch 4B: 해적 조우 전투(탐지 선택·4명 투입·스킬 3버튼·등급
// 개방·자동전투·조우 복원·정산 분리·보험·현상금).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_notifier.dart';
import 'package:morpheusmath/features/social/sim_room/sail/data/sail_repository.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_controller.dart';
import 'package:morpheusmath/features/social/sim_room/sail/presentation/sail_pirate_battle_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const t0 = 1798761600000;

List<SailBattlePartyMember> party({
  SailBattleGrade grade = SailBattleGrade.c,
  double fatigue = 0,
  int stat = 3,
}) =>
    [
      for (final id in ['negotiator', 'navigator', 'accountant', 'guard'])
        SailBattlePartyMember(
          companionId: id,
          hired: true,
          grade: grade,
          stat: stat,
          fatigue: fatigue,
        ),
    ];

SailPirateEncounter encounter({
  int seed = 7,
  int level = 4,
  double routeRisk = 0.3,
  double patrolMul = 1.0,
  SailBattleGrade grade = SailBattleGrade.c,
  double fatigue = 0,
  bool first = false,
}) =>
    sailCreateEncounter(
      voyageId: 'v-test-$seed-$level',
      level: level,
      routeKind: SailRouteKind.sea,
      routeRisk: routeRisk,
      patrolMul: patrolMul,
      cargoValue: 2000,
      cargoCrates: 20,
      detectedAtMs: t0,
      detectedDayOffset: 1,
      detectedProgress: 0.4,
      seed: seed,
      party: party(grade: grade, fatigue: fatigue),
      guards: 2,
      shipDefense: 1,
      firstEncounter: first,
      regionKey: 'test-route',
    );

SailPirateEncounter findTier(SailPirateTier tier, {int level = 4}) {
  for (var seed = 1; seed < 500; seed++) {
    final e = encounter(seed: seed, level: level);
    if (e.tier == tier) return e;
  }
  throw StateError('tier not found: $tier');
}

/// 조우가 생기는 항해를 시드 탐색으로 찾아요.
({SailEngine engine, SailVoyage voyage}) launchEncounter({
  int level = 2,
  bool insured = false,
  SailPirateTier? tier,
  bool? stormCargoLoss,
}) {
  for (var seed = 1; seed < 400; seed++) {
    final e = SailEngine(SailEngine.newState(
        seed: seed, nowMs: t0, conflicts: true, unlockedLevel: level));
    e.state.gold = 100000;
    e.state.warehouses['lisbon'] = {'sugar': SailLot(20, 2000)};
    final route = sailRoutesBetween('lisbon', 'alexandria')
        .firstWhere((r) => r.kind == SailRouteKind.sea);
    final r = e.launch(
      SailPlan(
        origin: 'lisbon',
        dest: 'alexandria',
        routeId: route.id,
        shipId: 's1',
        cargo: const {'sugar': 20},
        crew: const SailCrew(sailors: 6, guards: 1),
        insured: insured,
      ),
      t0,
    );
    final v = r.voyage;
    if (v == null || v.encounter == null) continue;
    if (tier != null && v.encounter!.tier != tier) continue;
    final hasStormLoss = v.events.any((event) =>
        event.type == SailVoyageEventType.storm && event.lostCrates > 0);
    if (stormCargoLoss != null && hasStormLoss != stormCargoLoss) continue;
    return (engine: e, voyage: v);
  }
  throw StateError('encounter voyage not found');
}

void main() {
  group('탐지 선택과 레벨별 해적', () {
    test('Lv2는 약한 해적만, 도주·전투 선택으로 배워요', () {
      for (var seed = 1; seed < 30; seed++) {
        final e = encounter(seed: seed, level: 2);
        expect(e.tier, SailPirateTier.weak);
        expect(e.pirates.length, 2);
        expect(e.choices,
            [SailEncounterChoice.flee, SailEncounterChoice.fight]);
      }
    });

    test('보통 해적은 양도, 큰 해적은 돈 협상과 정부군 신호가 열려요', () {
      final normal = findTier(SailPirateTier.normal, level: 3);
      expect(normal.choices, contains(SailEncounterChoice.surrenderCargo));
      expect(normal.choices,
          isNot(contains(SailEncounterChoice.negotiateMoney)));
      final notorious = findTier(SailPirateTier.notorious);
      expect(notorious.choices, contains(SailEncounterChoice.negotiateMoney));
      expect(notorious.choices, contains(SailEncounterChoice.signal));
      expect(notorious.pirates.length, 4);
      expect(notorious.pirates.first.isCaptain, isTrue);
      // 현상금이 큰 해적일수록 스탯이 강해요.
      final weak = encounter(level: 2);
      expect(notorious.pirates.first.maxMorale,
          greaterThan(weak.pirates.first.maxMorale));
      expect(notorious.pirates.first.attack,
          greaterThan(weak.pirates.first.attack));
    });

    test('양도는 기본 15%, 이네스 협상 성공 시 10% 또는 5%예요', () {
      final rates = <double>{};
      for (var seed = 1; seed < 120; seed++) {
        final e = encounter(seed: seed, level: 3);
        if (e.tier == SailPirateTier.weak) continue;
        expect(e.applyChoice(SailEncounterChoice.surrenderCargo), isTrue);
        expect(e.outcome, SailBattleOutcome.surrendered);
        rates.add(e.cargoLossRate);
      }
      expect(rates, isNotEmpty);
      for (final rate in rates) {
        expect(rate, anyOf(0.15, 0.10, 0.05));
      }
      expect(rates.length, greaterThan(1),
          reason: '협상 성공으로 비율이 낮아지는 경우가 있어야 해요');
    });

    test('큰 해적 돈 협상은 양도와 분리되고, 실패하면 사기 버프 전투예요', () {
      var negotiated = 0, failed = 0;
      for (var seed = 1; seed < 200 && (negotiated == 0 || failed == 0); seed++) {
        final e = encounter(seed: seed);
        if (!e.isBigPirate) continue;
        final offer = e.negotiateOffer;
        expect(offer, greaterThan(0));
        expect(offer / e.cargoValue, lessThan(0.15),
            reason: '협상 제시액은 양도 15%보다 싸요');
        e.applyChoice(SailEncounterChoice.negotiateMoney);
        if (e.outcome == SailBattleOutcome.negotiated) {
          negotiated++;
          expect(e.moneyPaid, offer);
          expect(e.cargoLossRate, 0);
        } else {
          failed++;
          expect(e.phase, SailEncounterPhase.battle);
          expect(e.negotiationFailed, isTrue);
          expect(e.log.join(), contains('기세'));
        }
      }
      expect(negotiated, greaterThan(0));
      expect(failed, greaterThan(0));
    });
  });

  group('전투 구조', () {
    test('아군 4명 왼쪽 고정, 해적 오른쪽, 스킬 버튼 3개예요', () {
      final e = findTier(SailPirateTier.normal, level: 3);
      expect(e.allies.length, 4);
      expect(e.allies.every((u) => u.isAlly), isTrue);
      expect(e.pirates.every((u) => !u.isAlly), isTrue);
      for (final u in e.allies) {
        expect(u.skillButtons.length, 3);
        expect(u.skillButtons[0].tier, SailSkillTier.basicAttack);
        expect(u.skillButtons[1].tier, SailSkillTier.basicSkill);
      }
      e.applyChoice(SailEncounterChoice.fight);
      expect(e.phase, SailEncounterPhase.battle);
      expect(e.turnOrderNames, isNotEmpty);
      expect(e.currentUnit, isNotNull);
    });

    test('등급 C/B/A/S 스킬 개방과 세 번째 버튼이 바뀌어요', () {
      expect(sailBattleGradeForSCount(0), SailBattleGrade.c);
      expect(sailBattleGradeForSCount(4), SailBattleGrade.b);
      expect(sailBattleGradeForSCount(8), SailBattleGrade.a);
      expect(sailBattleGradeForSCount(12), SailBattleGrade.s);
      final c = sailBattleSkillButtons('negotiator', SailBattleGrade.c);
      expect(c[2].tier, SailSkillTier.gradeB);
      expect(
          sailBattleSkillUnlocked(c[2], SailBattleGrade.c, hired: true),
          isFalse);
      final b = sailBattleSkillButtons('negotiator', SailBattleGrade.b);
      expect(sailBattleSkillUnlocked(b[2], SailBattleGrade.b, hired: true),
          isTrue);
      final a = sailBattleSkillButtons('negotiator', SailBattleGrade.a);
      expect(a[2].tier, SailSkillTier.gradeA);
      final s = sailBattleSkillButtons('negotiator', SailBattleGrade.s);
      expect(s[2].tier, SailSkillTier.gradeS);
      expect(s[2].oncePerBattle, isTrue);
    });

    test('혼합등급 지적 반영: 이네스 회복 상향, 라시드 광역 쿨타임 5, 역전 없음', () {
      final inesHeal = sailBattleSkillById('ines_c')!;
      expect(inesHeal.cooldown, 2);
      expect(sailBattleSkillById('rashid_b')!.cooldown, 5);
      // 이네스 B 스킬은 기본공격보다 약하지 않아 자동전투가 골라요.
      final e = encounter(level: 3, grade: SailBattleGrade.b);
      final ines = e.allies.firstWhere((u) => u.companionId == 'negotiator');
      final auto = e.autoSkillFor(ines, SailAutoBattleMode.balanced);
      expect(auto.id, 'ines_b');
      // 회복량은 피로도가 높으면 줄어요.
      double healAmount(double fatigue) {
        final enc = encounter(level: 3, fatigue: fatigue);
        enc.applyChoice(SailEncounterChoice.fight);
        final actor =
            enc.allies.firstWhere((u) => u.companionId == 'negotiator');
        actor.morale = 40;
        for (final p in enc.pirates) {
          p.morale = 0;
        }
        enc.turnQueue = [actor.id];
        enc.applyAllySkill('ines_c', targetId: actor.id);
        return actor.morale - 40;
      }

      expect(healAmount(0), greaterThan(healAmount(85)));
      expect(healAmount(0), greaterThan(20),
          reason: '이네스 회복 상향이 체감돼요');
    });

    test('자동전투 태도별 선택과 기록이 남고 끝까지 해결돼요', () {
      final weak = encounter(level: 2);
      expect(weak.autoChoice(SailAutoBattleMode.aggressive),
          SailEncounterChoice.fight);
      final notorious = findTier(SailPirateTier.notorious);
      expect(notorious.autoChoice(SailAutoBattleMode.negotiateFirst),
          SailEncounterChoice.negotiateMoney);
      expect(notorious.autoChoice(SailAutoBattleMode.safe),
          SailEncounterChoice.negotiateMoney);
      for (final mode in SailAutoBattleMode.values) {
        final e = encounter(seed: 11, level: 3);
        e.runAuto(mode);
        expect(e.resolved, isTrue, reason: mode.label);
        expect(e.log, isNotEmpty);
        expect(e.resultText, contains('선원은 모두 안전'));
      }
    });

    test('아동 대상 표현: 금지 표현이 없고 선원 안전을 명시해요', () {
      final texts = <String>[
        for (final s in kSailBattleSkills) '${s.name} ${s.description}',
      ];
      for (var seed = 1; seed < 20; seed++) {
        final e = encounter(seed: seed);
        e.runAuto(SailAutoBattleMode.balanced);
        texts.addAll(e.log);
        texts.add(e.resultText);
      }
      final joined = texts.join('\n');
      for (final word in ['피가', '사망', '부상', '침몰', '죽었', '시체']) {
        expect(joined, isNot(contains(word)), reason: word);
      }
      expect(joined, contains('선원은 모두 안전'));
    });
  });

  group('현상금', () {
    test('기본 5%, 악명 첫 승리 최대 8%, 반복 감소와 시즌 상한', () {
      expect(
          sailBountyFor(
              cargoValue: 2000,
              tier: SailPirateTier.strong,
              priorWins: 0,
              seasonBountySoFar: 0),
          100);
      expect(
          sailBountyFor(
              cargoValue: 2000,
              tier: SailPirateTier.notorious,
              priorWins: 0,
              seasonBountySoFar: 0),
          160);
      expect(
          sailBountyFor(
              cargoValue: 2000,
              tier: SailPirateTier.notorious,
              priorWins: 1,
              seasonBountySoFar: 0),
          60);
      expect(
          sailBountyFor(
              cargoValue: 2000,
              tier: SailPirateTier.notorious,
              priorWins: 2,
              seasonBountySoFar: 0),
          30);
      expect(
          sailBountyFor(
              cargoValue: 2000,
              tier: SailPirateTier.notorious,
              priorWins: 3,
              seasonBountySoFar: 0),
          0);
      expect(
          sailBountyFor(
              cargoValue: 0,
              tier: SailPirateTier.notorious,
              priorWins: 0,
              seasonBountySoFar: 0),
          0);
      expect(
          sailBountyFor(
              cargoValue: 100000,
              tier: SailPirateTier.notorious,
              priorWins: 0,
              seasonBountySoFar: kSailSeasonBountyCap - 10),
          10);
    });
  });

  group('엔진 연결·복원·정산', () {
    test('Lv1은 해적이 없고 Lv2 조우는 약한 해적이에요', () {
      final e = SailEngine(
          SailEngine.newState(seed: 3, nowMs: t0, unlockedLevel: 1));
      e.state.gold = 100000;
      e.state.warehouses['lisbon'] = {'sugar': SailLot(20, 2000)};
      final route = sailRoutesBetween('lisbon', 'alexandria')
          .firstWhere((r) => r.kind == SailRouteKind.sea);
      final r = e.launch(
        SailPlan(
          origin: 'lisbon',
          dest: 'alexandria',
          routeId: route.id,
          shipId: 's1',
          cargo: const {'sugar': 20},
          crew: const SailCrew(sailors: 6),
        ),
        t0,
      );
      expect(r.voyage!.encounter, isNull);
      final found = launchEncounter(level: 2);
      expect(found.voyage.encounter!.tier, SailPirateTier.weak);
    });

    test('탐지되면 멈추고, 저장·복원해도 같은 조우가 이어져요', () {
      final found = launchEncounter(level: 2);
      final e = found.engine;
      final v = found.voyage;
      final detected = v.encounter!.detectedAtMs;
      e.sync(detected);
      expect(e.pendingEncounterVoyage(detected), isNotNull);
      expect(v.encounter!.activated, isTrue);
      // 도착 시각이 지나도 해결 전에는 정산하지 않아요.
      e.sync(v.arriveMs + 100000);
      expect(v.settlement, isNull);
      // JSON 왕복 복원.
      final back = SailState.fromJson(
          jsonDecode(jsonEncode(e.state.toJson())) as Map<String, dynamic>);
      final restored = SailEngine(back);
      final rv = restored.pendingEncounterVoyage(detected);
      expect(rv, isNotNull);
      expect(rv!.encounter!.id, v.encounter!.id);
      expect(rv.encounter!.log, v.encounter!.log);
      // 자동전투로 해결하면 도착 정산이 이어져요.
      final result = restored.runAutoBattle(rv.id, detected + 1000);
      expect(result.ok, isTrue);
      restored.sync(rv.arriveMs + 1);
      expect(rv.settlement, isNotNull);
      expect(rv.settlement!.battleOutcome, isNotEmpty);
    });

    test('투입 파티 4명 선택과 빈자리 일반 선원', () {
      final e = SailEngine(
          SailEngine.newState(seed: 3, nowMs: t0, unlockedLevel: 4));
      e.state.gold = 100000;
      e.state.hiredCompanions.addAll(['guard', 'navigator']);
      e.setBattleParty(['guard', 'navigator', 'negotiator']);
      final members = e.battlePartyMembers();
      expect(members.length, 4);
      expect(members[0].companionId, 'guard');
      expect(members[1].companionId, 'navigator');
      expect(members.where((m) => !m.hired).length, 2);
      expect(e.state.battlePartyIds, ['guard', 'navigator'],
          reason: '고용하지 않은 동료는 선택에서 빠져요');
    });

    for (final stormLoss in [false, true]) {
      test('양도 손실은 보험 제외, 별도 폭풍 손실만 보상: storm=$stormLoss', () {
        final found = launchEncounter(
          level: 3, insured: true, tier: SailPirateTier.normal,
          stormCargoLoss: stormLoss,
        );
        final e = found.engine;
        final v = found.voyage;
        expect(v.insured, isTrue);
        final detected = v.encounter!.detectedAtMs;
        e.sync(detected);
        final r = e.chooseEncounter(
            v.id, SailEncounterChoice.surrenderCargo, detected);
        expect(r.ok, isTrue);
        e.sync(v.arriveMs + 1);
        final s = v.settlement!;
        expect(s.battleOutcome, '화물 양도');
        expect(s.surrenderValue, greaterThan(0));
        expect(s.battleCargoLossValue, s.surrenderValue);

        // 실제 독립 사건 손실만 검산해요. 양도 사건은 제외되어야 해요.
        final stormCost = v.events
            .where((event) => event.type == SailVoyageEventType.storm)
            .expand((event) => event.lost.entries)
            .fold<int>(0, (sum, lost) => sum +
                (v.cargoCost[lost.key]! * lost.value / v.cargo[lost.key]!).round());
        expect(stormCost > 0, stormLoss);
        expect(s.insuranceVerifiedLoss, stormCost);
        expect(s.insurancePayout, (stormCost * 0.65).floor(),
            reason: '양도 손실은 보상하지 않고 별도 폭풍 손실만 65% 보상해요');
        expect(s.reasons.join(), contains('무역 손익과 전투 손실'));
      });
    }

    test('오프라인 자동 해결과 옛 저장 기본값', () {
      final found = launchEncounter(level: 2);
      final e = found.engine;
      final v = found.voyage;
      // 예상 도착 뒤에 접속하면 균형 태도로 조우를 해결해요.
      final originalEta = v.arriveMs;
      e.sync(originalEta + 1);
      expect(v.encounter!.resolved, isTrue);
      // 전투의 지연시간은 실제 도착 시각에 반영되어야 해요.
      expect(v.arriveMs, originalEta +
          (v.encounter!.delayDays * kSailMsPerGameDay * v.timeScale).round());
      if (v.arriveMs > originalEta + 1) {
        expect(v.settlement, isNull, reason: '지연된 도착 전에는 정산하지 않아요');
      }
      e.sync(v.arriveMs + 1);
      expect(v.settlement, isNotNull);
      final settledGold = e.state.gold;
      final settledCount = e.state.voyageProgress.settledVoyagesInLevel;
      e.sync(v.arriveMs + 2);
      expect(e.state.gold, settledGold);
      expect(e.state.voyageProgress.settledVoyagesInLevel, settledCount);
      // 옛 저장(조우 키 없음)은 조우 없음으로 읽혀요.
      final j = jsonDecode(jsonEncode(e.state.toJson()))
          as Map<String, dynamic>;
      ((j['voy'] as List).last as Map).remove('enc');
      j.remove('abm');
      final legacy = SailState.fromJson(j);
      expect(legacy.voyages.last.encounter, isNull);
      expect(legacy.autoBattleMode, SailAutoBattleMode.balanced);
    });
  });

  testWidgets('전투 화면: 탐지 선택에서 전투 스킬 버튼까지', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final found = launchEncounter(level: 2);
    final detected = found.voyage.encounter!.detectedAtMs;
    final c = SailController(
      repo: SailRepository(prefs),
      notifier: SailInAppNotifier(),
      isDeveloper: true,
      clock: () => detected,
      initial: found.engine.state,
      autoTick: false,
    );
    t.view.physicalSize = const Size(960, 540);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Stack(children: [
          SailPirateBattleSheet(c: c, voyage: c.pendingEncounter!),
        ]),
      ),
    ));
    await t.pump();
    expect(find.byKey(const ValueKey('sail-encounter')), findsOneWidget);
    expect(find.textContaining('선원은 모두 안전'), findsWidgets);
    final fight =
        find.byKey(const ValueKey('sail-encounter-choice-fight'));
    expect(fight, findsOneWidget);
    await t.ensureVisible(fight);
    await t.tap(fight);
    await t.pump();
    expect(find.byKey(const ValueKey('sail-auto-battle')), findsOneWidget);
    expect(t.takeException(), isNull);
    c.dispose();
  });
}
