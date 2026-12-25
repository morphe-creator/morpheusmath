import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_engine.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_level_rules.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_models.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_types.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_voyage_progress.dart';
import 'package:morpheusmath/features/social/sim_room/sail/domain/sail_world.dart';

const t0 = 1798761600000;

Map<String, dynamic> jsonRoundTrip(Map<String, dynamic> data) =>
    jsonDecode(jsonEncode(data)) as Map<String, dynamic>;

void main() {
  group('Lv2 save migration is version-aware', () {
    test('current saves never unlock based on cumulative trade alone', () {
      final cases = [
        (499, 3, 499),
        (500, 1, 500),
        (2000, 2, 2000),
        (2000, 3, 499),
        (500, 3, 500),
      ];
      for (final (net, settled, profit) in cases) {
        final progress = SailVoyageProgress(
          net: net,
          levelStartNetAssets: 1500,
          settledVoyagesInLevel: settled,
          rulesVersion: kSailLevelRulesVersion,
        );
        final state = SailEngine.newState(seed: 73, nowMs: t0)
          ..voyageProgress = progress;
        final engine = SailEngine(
          SailState.fromJson(jsonRoundTrip(state.toJson())),
        );
        expect(engine.state.voyageProgress.level, 1);
        expect(engine.state.voyageProgress.toJson(), progress.toJson());
        // A real rule evaluation, rather than deserialization, opens Lv2.
        final cleared = engine.state.voyageProgress.evaluateLevelClear(
          1500 + profit,
        );
        expect(cleared.level, settled >= 3 && profit >= 500 ? 2 : 1);
      }
    });

    test('all post-Patch-2 versions trust explicit unlocked level', () {
      for (var version = 2; version <= kSailLevelRulesVersion; version++) {
        expect(
          SailVoyageProgress.fromJson({
            'rv': version,
            'ul': 1,
            'lv2': true,
            'net': 5000,
            'svl': 1,
          }).level,
          1,
        );
        for (final level in [2, 3, 4]) {
          final progress = SailVoyageProgress.fromJson({
            'rv': version,
            'ul': level,
            'lv2': false,
            'net': -5000,
          });
          expect(progress.level, level);
          expect(
            SailVoyageProgress.fromJson(jsonRoundTrip(progress.toJson())).level,
            level,
          );
        }
      }
    });

    test('old saves preserve their legacy profit latch and unlocked flag', () {
      expect(SailVoyageProgress.fromJson({'net': 499}).level, 1);
      expect(SailVoyageProgress.fromJson({'net': 500}).level, 2);
      expect(
        SailVoyageProgress.fromJson({'rv': 1, 'net': -200, 'lv2': true}).level,
        2,
      );
      expect(
        SailVoyageProgress.fromJson({
          'rv': 1,
          'net': -200,
          'lv2': false,
          'ul': 3,
        }).level,
        3,
      );
    });
  });

  group('vacant battle positions use only real crew skills', () {
    const roles = [
      'negotiator',
      'navigator',
      'secretary',
      'accountant',
      'sailor',
      'guard',
    ];
    test('all grades expose real role skills; crew has exactly two', () {
      for (final grade in SailBattleGrade.values) {
        for (final role in roles) {
          final buttons = sailBattleSkillButtons(role, grade);
          expect(buttons.length, 3);
          expect(buttons.every((s) => s.companionId == role), isTrue);
          expect(
            sailBattleSkillUnlocked(buttons.last, grade, hired: true),
            grade != SailBattleGrade.c,
          );
        }
        for (final role in ['crew', 'legacy-unknown']) {
          final buttons = sailBattleSkillButtons(role, grade);
          expect(buttons.map((s) => s.id), ['crew_atk', 'crew_c']);
          for (final skill in buttons) {
            expect(sailBattleSkillUnlocked(skill, grade, hired: false), isTrue);
          }
        }
      }
    });

    test(
      'mixed and entirely vacant parties can finish manual and auto combat',
      () {
        for (final grade in SailBattleGrade.values) {
          for (var hired = 0; hired <= 4; hired++) {
            final party = [
              for (var i = 0; i < 4; i++)
                SailBattlePartyMember(
                  companionId: roles[i],
                  hired: i < hired,
                  grade: grade,
                  stat: 3,
                  fatigue: 0,
                ),
            ];
            final encounter = sailCreateEncounter(
              voyageId: 'regression-$hired-${grade.name}',
              level: 2,
              routeKind: SailRouteKind.sea,
              routeRisk: 0.3,
              patrolMul: 1,
              cargoValue: 2000,
              cargoCrates: 20,
              detectedAtMs: t0,
              detectedDayOffset: 1,
              detectedProgress: 0.4,
              seed: 7,
              party: party,
              guards: 1,
              shipDefense: 1,
              firstEncounter: true,
              regionKey: 'regression',
            );
            expect(encounter.applyChoice(SailEncounterChoice.fight), isTrue);
            final restored = SailPirateEncounter.fromJson(
              jsonRoundTrip(encounter.toJson()),
            );
            final actor = restored.currentUnit!;
            expect(actor.isAlly, isTrue);
            expect(
              restored.applyAllySkill(actor.skillButtons.first.id),
              isTrue,
            );
            restored.runAuto(SailAutoBattleMode.aggressive);
            expect(restored.resolved, isTrue, reason: '$hired hired / $grade');
            expect(restored.outcome, isNotNull);
          }
        }
      },
    );

    test('offline engine auto-resolves a real voyage with no hired party', () {
      SailEngine? engine;
      SailVoyage? voyage;
      for (var seed = 1; seed < 400; seed++) {
        final candidate = SailEngine(
          SailEngine.newState(
            seed: seed,
            nowMs: t0,
            conflicts: true,
            unlockedLevel: 2,
          ),
        );
        candidate.state.gold = 100000;
        candidate.state.warehouses['lisbon'] = {'sugar': SailLot(20, 2000)};
        final route = sailRoutesBetween(
          'lisbon',
          'alexandria',
        ).firstWhere((r) => r.kind == SailRouteKind.sea);
        final launch = candidate.launch(
          SailPlan(
            origin: 'lisbon',
            dest: 'alexandria',
            routeId: route.id,
            shipId: 's1',
            cargo: const {'sugar': 20},
            crew: const SailCrew(sailors: 6, guards: 1),
          ),
          t0,
        );
        if (launch.voyage?.encounter != null) {
          engine = candidate;
          voyage = launch.voyage;
          break;
        }
      }
      expect(engine, isNotNull);
      expect(voyage, isNotNull);
      final e = engine!;
      final v = voyage!;
      final detected = v.encounter!.detectedAtMs;
      e.sync(detected);
      final restored = SailEngine(
        SailState.fromJson(jsonRoundTrip(e.state.toJson())),
      );
      final restoredVoyage = restored.pendingEncounterVoyage(detected)!;
      expect(restoredVoyage.encounter!.allies.every((a) => !a.hired), isTrue);
      final result = restored.runAutoBattle(
        restoredVoyage.id,
        detected + 1000,
        mode: SailAutoBattleMode.aggressive,
      );
      expect(result.ok, isTrue, reason: result.message);
      restored.sync(restoredVoyage.arriveMs + 1);
      expect(restoredVoyage.settlement, isNotNull);
    });
  });
}
