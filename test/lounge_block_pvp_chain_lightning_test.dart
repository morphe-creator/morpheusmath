import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';

List<List<int>> blank() => List.generate(8, (_) => List<int>.filled(8, 0));
List<LoungeBlockPiece> hand() => [
  for (var i = 1; i <= 3; i++)
    LoungeBlockPiece(cells: const [LoungeBlockPos(0, 0)], colors: [i]),
];
LoungeBlockEngine engine(List<List<int>> g, {int stage = 1, int seed = 7}) =>
    LoungeBlockEngine.fromState(
      board: g,
      hand: hand(),
      skillCharge: stage * 100.0,
      random: math.Random(seed),
    )..lightningSeed = seed;

List<List<int>> patterned() => List.generate(
  8,
  (y) => List.generate(8, (x) => (x + 2 * y) % 3 + 1),
);

void main() {
  test('번개 연쇄: 모든 레벨·단계에서 확률 합과 상한', () {
    for (var lv = 1; lv <= 5; lv++) {
      for (var st = 1; st <= 3; st++) {
        final big = LoungeSkillRules.yellowBigChance(lv, st);
        final small = LoungeSkillRules.yellowSmallChance(lv, st);
        final single = LoungeSkillRules.yellowSingleChance(lv, st);
        expect(big, greaterThanOrEqualTo(0));
        expect(small, greaterThanOrEqualTo(0));
        expect(single, greaterThanOrEqualTo(0));
        expect(big + small + single, 100);
        final counts = [0, 0, 0];
        for (var roll = 0; roll < 100; roll++) {
          counts[LoungeSkillRules.yellowArmForRoll(lv, st, roll)]++;
        }
        expect(counts, [single, small, big]);
      }
    }
    expect([for (var s = 1; s <= 3; s++) LoungeSkillRules.yellowStrikes(1, s)], [2, 3, 4]);
    expect([for (var s = 1; s <= 3; s++) LoungeSkillRules.yellowStrikes(5, s)], [6, 7, 8]);
    for (var arm = 0; arm <= 5; arm++) {
      final cells = LoungeSkillRules.yellowImpactCells(const LoungeBlockPos(3, 3), arm);
      expect(cells.length, 1 + 4 * arm.clamp(0, 2));
      expect(cells.length, lessThanOrEqualTo(9));
    }
    expect(LoungeSkillKind.yellow.levelSummary(5), contains('%'));
    expect(LoungeSkillKind.yellow.description, contains('%'));
  });

  test('번개 연쇄: 레벨·단계별 타격 수와 강철 우선 경로', () {
    for (var lv = 1; lv <= 5; lv++) {
      for (var st = 1; st <= 3; st++) {
        final g = patterned();
        g[0][7] = LoungeBlockCell.stone;
        g[0][1] = LoungeBlockCell.steel;
        g[7][0] = LoungeBlockCell.crackedSteel;
        g[4][4] = LoungeBlockCell.steel;
        final e = engine(g, stage: st);
        const start = LoungeBlockPos(0, 0);
        final preview = e.previewSkill(LoungeSkillKind.yellow, level: lv, stage: st, target: start);
        final count = LoungeSkillRules.yellowStrikes(lv, st);
        expect(preview.length, count);
        expect(preview.first, start);
        expect(preview[1], const LoungeBlockPos(1, 0));
        if (count > 2) expect(preview[2], const LoungeBlockPos(4, 4));
        if (count > 3) expect(preview[3], const LoungeBlockPos(0, 7));
        expect(preview.toSet().length, preview.length);
        final r = e.castSkill(LoungeSkillKind.yellow, level: lv, target: start)!;
        expect(r.sparkCenters.take(preview.length).toList(), preview);
        expect(r.chainArms.length, r.sparkCenters.length);
        if (lv < 5) {
          expect(r.sparkCenters.length, count);
        } else {
          expect(r.sparkCenters.length, inInclusiveRange(count, count + LoungeSkillRules.yellowExtraBounces(lv)));
        }
        final expected = <LoungeBlockPos>{};
        for (var i = 0; i < r.sparkCenters.length; i++) {
          expected.addAll(LoungeSkillRules.yellowImpactCells(r.sparkCenters[i], r.chainArms[i]));
        }
        expect(r.area.toSet(), expected);
      }
    }
  });

  test('번개 연쇄: 강철이 없으면 가까운 점유 블록으로 전환', () {
    final g = blank();
    g[0][0] = 1;
    g[0][2] = LoungeBlockCell.stone;
    g[0][3] = 2;
    g[6][6] = 3;
    final e = engine(g, stage: 2);
    final r = e.castSkill(LoungeSkillKind.yellow, target: const LoungeBlockPos(0, 0))!;
    expect(r.sparkCenters, [
      const LoungeBlockPos(0, 0),
      const LoungeBlockPos(2, 0),
      const LoungeBlockPos(3, 0),
    ]);
  });

  test('번개 연쇄: 레벨 1~2는 강철 1피해, 레벨 3부터 파괴', () {
    for (var lv = 1; lv <= 5; lv++) {
      final g = patterned();
      // 시작 강철 외에는 금속이 없게 하여 첫 타격만 확인한다.
      // 다른 타격이 시작점에 다시 닿더라도 기본 피해는 공통 규칙으로 확인한다.
      g[0][0] = LoungeBlockCell.steel;
      expect(LoungeSkillRules.yellowMetalDamage(lv), lv <= 2 ? 1 : 2);

      // 1칸 충격파만 나온 경우를 포함해 겹치지 않는 결과를 확인한다.
      var checked = false;
      for (var seed = 1; seed <= 100 && !checked; seed++) {
        final e = engine(g, seed: seed);
        final r = e.castSkill(LoungeSkillKind.yellow, level: lv, target: const LoungeBlockPos(0, 0))!;
        var hits = 0;
        for (var i = 0; i < r.sparkCenters.length; i++) {
          if (LoungeSkillRules.yellowImpactCells(r.sparkCenters[i], r.chainArms[i])
              .contains(const LoungeBlockPos(0, 0))) {
            hits++;
          }
        }
        if (hits != 1) continue;
        expect(
          e.cellAt(0, 0),
          lv <= 2 ? LoungeBlockCell.crackedSteel : LoungeBlockCell.empty,
          reason: 'Lv.$lv',
        );
        checked = true;
      }
      expect(checked, isTrue);
    }
  });

  test('번개 연쇄: 같은 씨앗이면 개인·대전 결과가 같다', () {
    final g = patterned();
    g[1][1] = LoungeBlockCell.steel;
    g[5][6] = LoungeBlockCell.steel;
    String sig(LoungeSkillResult r) =>
        '${r.sparkCenters}|${r.chainArms}|${r.destroyed}|${r.cracked}';
    final outcomes = <String>{};
    for (var seed = 1; seed <= 12; seed++) {
      final a = engine(g, stage: 3, seed: seed)
          .castSkill(LoungeSkillKind.yellow, level: 5, target: const LoungeBlockPos(3, 3))!;
      final b = engine(g, stage: 3, seed: seed)
          .castSkill(LoungeSkillKind.yellow, level: 5, target: const LoungeBlockPos(3, 3))!;
      final p = LoungePvpBoard.fromState(
        colorCount: 3,
        board: g,
        hand: hand(),
        equippedSkills: const [LoungeEquippedSkill(LoungeSkillKind.yellow, 5)],
        skillCharge: 300,
      )..lightningSeed = seed;
      final preview = p.previewSkill(0, const LoungeBlockPos(3, 3));
      final c = p.castSkill(0, target: const LoungeBlockPos(3, 3))!;
      expect(sig(a), sig(b));
      expect(sig(c), sig(a));
      expect(c.sparkCenters.take(preview.length).toList(), preview);
      expect(p.lightningCasts, 1);
      outcomes.add(sig(a));
    }
    expect(outcomes.length, greaterThan(1));

    // 번개는 기존 공용 난수를 소비하지 않는다.
    final ra = math.Random(42), rb = math.Random(42);
    final a = LoungeBlockEngine.fromState(board: g, hand: hand(), skillCharge: 100, random: ra);
    final before = [for (var i = 0; i < 1; i++) rb.nextInt(1000)];
    ra.nextInt(1000);
    a.previewSkill(LoungeSkillKind.yellow, level: 1, stage: 1, target: const LoungeBlockPos(0, 0));
    a.castSkill(LoungeSkillKind.yellow, target: const LoungeBlockPos(0, 0));
    expect(before.single, greaterThanOrEqualTo(0));
    expect(ra.nextInt(100000), rb.nextInt(100000));
  });

  test('번개 연쇄: 칸이 적어도 끝나며 빈 보드에서도 반복하지 않는다', () {
    final g = blank();
    g[2][2] = 1;
    final e = engine(g, stage: 3);
    final r = e.castSkill(LoungeSkillKind.yellow, level: 5, target: const LoungeBlockPos(2, 2))!;
    expect(r.sparkCenters, [const LoungeBlockPos(2, 2)]);
    expect(e.cellAt(2, 2), LoungeBlockCell.empty);

    final two = blank();
    two[0][0] = LoungeBlockCell.steel;
    two[7][7] = LoungeBlockCell.steel;
    final r2 = engine(two, stage: 3).castSkill(
      LoungeSkillKind.yellow,
      target: const LoungeBlockPos(0, 0),
    )!;
    expect(r2.sparkCenters.length, 4);

    final empty = engine(blank(), stage: 3);
    final r3 = empty.castSkill(LoungeSkillKind.yellow, target: const LoungeBlockPos(1, 1))!;
    expect(r3.sparkCenters.length, 1);
    expect(
      engine(blank(), stage: 3).previewSkill(
        LoungeSkillKind.yellow,
        level: 1,
        stage: 3,
        target: const LoungeBlockPos(-1, 0),
      ),
      isEmpty,
    );
  });

  test('스킬 8종 몬테카를로 균형 비교', () {
    const out = String.fromEnvironment('SKILL_BALANCE_OUT');
    if (out.isEmpty) return;
    const boards = 400;
    final rows = <Map<String, Object>>[];
    for (final lv in [1, 5]) {
      for (var st = 1; st <= 3; st++) {
        for (final kind in LoungeSkillKind.values) {
          var broken = 0, direct = 0, metal = 0, obstacles = 0, cracked = 0, converted = 0;
          for (var n = 0; n < boards; n++) {
            final rng = math.Random(10000 + n);
            final density = 0.45 + rng.nextDouble() * 0.35;
            final g = blank();
            final occupied = <LoungeBlockPos>[];
            for (var y = 0; y < 8; y++) {
              for (var x = 0; x < 8; x++) {
                if (rng.nextDouble() >= density) continue;
                final v = rng.nextDouble();
                g[y][x] = v < 0.07
                    ? LoungeBlockCell.steel
                    : v < 0.10
                    ? LoungeBlockCell.crackedSteel
                    : v < 0.15
                    ? LoungeBlockCell.stone
                    : 1 + rng.nextInt(3);
                occupied.add(LoungeBlockPos(x, y));
              }
            }
            if (occupied.isEmpty) {
              g[3][3] = 1;
              occupied.add(const LoungeBlockPos(3, 3));
            }
            final target = occupied[rng.nextInt(occupied.length)];
            final dir = LoungeSkillDir.values[rng.nextInt(LoungeSkillDir.values.length)];
            final p = LoungePvpBoard.fromState(
              colorCount: 3,
              board: g,
              hand: hand(),
              equippedSkills: [LoungeEquippedSkill(kind, lv)],
              skillCharge: st * 100.0,
              skillRandom: math.Random(20000 + n),
            )..lightningSeed = 30000 + n;
            final r = p.castSkill(0, target: target, dir: dir)!;
            bool isMetal(int v) => v == LoungeBlockCell.steel || v == LoungeBlockCell.crackedSteel;
            direct += r.destroyed.length;
            broken += r.destroyed.length;
            metal += r.destroyedCodes.where(isMetal).length;
            obstacles += r.destroyedCodes.where(LoungeBlockCell.isObstacle).length;
            cracked += r.cracked.length;
            converted += r.converted.length;
            for (final step in r.chain) {
              broken += step.cleared.length;
              metal += step.colors.where(isMetal).length;
              obstacles += step.colors.where(LoungeBlockCell.isObstacle).length;
            }
          }
          rows.add({
            'skill': kind.name,
            'level': lv,
            'stage': st,
            'broken': broken / boards,
            'direct': direct / boards,
            'metal': metal / boards,
            'obstacles': obstacles / boards,
            'cracked': cracked / boards,
            'converted': converted / boards,
          });
        }
      }
    }
    File(out).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(rows));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
