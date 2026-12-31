/// 휴게실 블록깨기 스킬 8종(통합 게이지 1~3단계 · 스킬 레벨 1~5 · 최대 3개 장착).
///
/// 화면과 분리된 순수 규칙: 이름·설명·해금/강화 비용, 그리고 스킬마다 어느 칸에
/// 닿는지(범위 계산). 실제 보드 변경은 [LoungeBlockEngine.castSkill]이 한다.
library;

import 'dart:math' as math;

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';

/// 스킬 종류. 저장 id는 [LoungeSkillInfo.id](enum 이름 그대로).
enum LoungeSkillKind { red, blue, yellow, green, pink, orange, blackHole, whiteHole }

/// 호롱 소용돌이 방향.
enum LoungeSkillDir { up, down, left, right }

/// 스킬을 쓰는 방법.
enum LoungeSkillTargeting {
  /// 보드 칸을 골라 발동.
  cell,

  /// 버튼을 누르면 바로 발동.
  instant,

  /// 칸을 고른 뒤 방향까지 골라 발동.
  cellAndDirection,
}

/// 게임에 들고 들어가는 스킬 하나(종류 + 레벨).
class LoungeEquippedSkill {
  const LoungeEquippedSkill(this.kind, this.level);
  final LoungeSkillKind kind;
  final int level;

  @override
  bool operator ==(Object other) =>
      other is LoungeEquippedSkill && other.kind == kind && other.level == level;

  @override
  int get hashCode => Object.hash(kind, level);
}

abstract final class LoungeSkillRules {
  static const int maxLevel = 5;
  static const int maxEquipped = 3;
  static const int maxStage = 3;

  /// 게이지 한 단계 크기.
  static const double stageSize = 100;

  /// 직접 놓아 깬 블록 1칸당 게이지(강화 배율을 곱한다). 스킬로 깬 칸은 0.
  static const double chargePerBlock = 8;

  /// 해금에 드는 별빛 파편(빨강은 기본 지급).
  static int unlockCost(LoungeSkillKind k) => switch (k) {
        LoungeSkillKind.red => 0,
        LoungeSkillKind.blue => 2,
        LoungeSkillKind.yellow => 3,
        LoungeSkillKind.green => 3,
        LoungeSkillKind.pink => 3,
        LoungeSkillKind.orange => 4,
        LoungeSkillKind.blackHole => 5,
        LoungeSkillKind.whiteHole => 5,
      };

  /// [level]에서 다음 레벨로 올리는 별빛 파편(Lv1→2: 2개 … Lv4→5: 5개).
  static int levelUpCost(int level) => level + 1;

  /// [level]에서 다음 레벨로 올릴 때 별빛 파편과 함께 드는 별빛 결정(고레벨 구간만).
  /// Lv 3→4: 1개, Lv 4→5: 2개, 그 아래(해금·Lv 1~3)는 0.
  static int levelUpCrystalCost(int level) => switch (level) {
        3 => 1,
        4 => 2,
        _ => 0,
      };

  /// 강철에 주는 피해(2면 한 방에 부서진다). 레벨·단계가 높을수록 관통.
  static int obstacleDamage(int level, int stage) => level + stage * 2 >= 7 ? 2 : 1;

  /// 강철 2피해가 시작되는 단계(1~3, 없으면 null).
  static int? heavyFromStage(int level) {
    for (var s = 1; s <= maxStage; s++) {
      if (obstacleDamage(level, s) >= 2) return s;
    }
    return null;
  }

  /// 단계별 점수 배율.
  static double stageRate(int stage) => 1 + 0.25 * (stage - 1);

  // ---- 스킬별 수치(설명·엔진이 같은 값을 쓴다) ----

  static int redRadius(int stage) => stage >= 3 ? 2 : 1;
  static int redArm(int level, int stage) =>
      redRadius(stage) + (stage >= 2 ? 1 : 0) + (level >= 3 ? 1 : 0) + (level >= 5 ? 1 : 0);

  static int blueBand(int level, int stage) => (stage >= 3 ? 1 : 0) + (level >= 4 ? 1 : 0);
  static bool blueCross(int level, int stage) => stage >= 2 || level >= 5;

  // ---- 번개 연쇄 ----
  // 시작 칸을 포함한 타격 횟수.
  static int yellowStrikes(int level, int stage) =>
      stage.clamp(1, maxStage) + 1 + (level.clamp(1, maxLevel) - 1);
  static int yellowBigChance(int level, int stage) =>
      (3 + 2 * (stage.clamp(1, maxStage) - 1) + 8 * (level.clamp(1, maxLevel) - 1))
          .clamp(0, 100);
  static int yellowSmallChance(int level, int stage) {
    final big = yellowBigChance(level, stage);
    final small = 30 + 5 * (stage.clamp(1, maxStage) - 1) + 8 * (level.clamp(1, maxLevel) - 1);
    return small.clamp(0, 100 - big);
  }
  static int yellowSingleChance(int level, int stage) =>
      100 - yellowBigChance(level, stage) - yellowSmallChance(level, stage);
  static int yellowMetalDamage(int level) => level >= 3 ? 2 : 1;
  static int yellowExtraBounces(int level) => level >= 5 ? 3 : 0;
  static bool yellowIsMetal(int v) =>
      v == LoungeBlockCell.steel || v == LoungeBlockCell.crackedSteel;

  /// roll은 0..99. 반환값은 십자 팔 길이(0, 1, 2).
  static int yellowArmForRoll(int level, int stage, int roll) {
    final big = yellowBigChance(level, stage);
    if (roll < big) return 2;
    if (roll < big + yellowSmallChance(level, stage)) return 1;
    return 0;
  }

  static List<LoungeBlockPos> yellowImpactCells(LoungeBlockPos c, int arm) {
    final out = <LoungeBlockPos>[c];
    for (var d = 1; d <= arm.clamp(0, 2); d++) {
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final x = c.x + dx * d, y = c.y + dy * d;
        if (x >= 0 && y >= 0 && x < LoungeBlockRules.boardSize && y < LoungeBlockRules.boardSize) {
          out.add(LoungeBlockPos(x, y));
        }
      }
    }
    return out;
  }

  /// 발동 전 보드로 경로를 정한다. 미리보기와 실제 기본 경로가 같다.
  static List<LoungeBlockPos> yellowPath(
    List<List<int>> board,
    LoungeBlockPos target,
    int count, [
    List<LoungeBlockPos> initial = const [],
  ]) {
    if (count <= 0) return <LoungeBlockPos>[];
    final path = initial.isEmpty ? <LoungeBlockPos>[target] : <LoungeBlockPos>[...initial];
    final visited = path.toSet();
    final n = LoungeBlockRules.boardSize;
    while (path.length < count) {
      final from = path.last;
      LoungeBlockPos? pick(int mode) {
        LoungeBlockPos? best;
        var bestDist = 1000000;
        for (var y = 0; y < n; y++) {
          for (var x = 0; x < n; x++) {
            final v = board[y][x];
            if (v == LoungeBlockCell.empty) continue;
            final p = LoungeBlockPos(x, y);
            if (mode < 2 && visited.contains(p)) continue;
            if (mode == 0 && !yellowIsMetal(v)) continue;
            if (mode == 2 && p == from) continue;
            final dx = x - from.x, dy = y - from.y;
            final dist = dx * dx + dy * dy;
            if (dist < bestDist) {
              best = p;
              bestDist = dist;
            }
          }
        }
        return best;
      }
      final next = pick(0) ?? pick(1) ?? pick(2);
      if (next == null) break;
      path.add(next);
      visited.add(next);
    }
    return path;
  }

  /// 다른 게임 난수를 소비하지 않는 번개 전용 난수.
  static const int yellowRngModulus = 2147483647;
  static int yellowSeedNormalize(int seed) => seed % (yellowRngModulus - 1) + 1;
  static int yellowNextSeed(int seed) =>
      (yellowSeedNormalize(seed) * 48271) % yellowRngModulus;

  static int greenRadius(int level, int stage) =>
      stage + (level >= 3 ? 1 : 0) + (level >= 5 ? 1 : 0);

  static int pinkLength(int level, int stage) => 1 + stage + level ~/ 2;

  static int orangeSparks(int level, int stage) => 2 + level + 2 * (stage - 1);
  static bool orangeCross(int level, int stage) => stage >= 2 || level >= 4;

  static int blackHoleReach(int level) => 2 + level;
  static int blackHoleBand(int level) => level >= 4 ? 1 : 0;

  static int whiteHoleRadius(int level, int stage) =>
      1 + (stage >= 2 ? 1 : 0) + (level >= 4 ? 1 : 0);
  static int whiteHoleBonus(int level) => 20 + 15 * level;
}

extension LoungeSkillInfo on LoungeSkillKind {
  String get id => name;

  static LoungeSkillKind? fromId(Object? id) {
    for (final k in LoungeSkillKind.values) {
      if (k.id == id) return k;
    }
    return null;
  }

  String get title => switch (this) {
        LoungeSkillKind.red => '별빛 폭발',
        LoungeSkillKind.blue => '파도 쓸기',
        LoungeSkillKind.yellow => '번개 연쇄',
        LoungeSkillKind.green => '숲빛 변환',
        LoungeSkillKind.pink => '꽃가루 확산',
        LoungeSkillKind.orange => '유성 스파크',
        LoungeSkillKind.blackHole => '호롱 소용돌이',
        LoungeSkillKind.whiteHole => '성광 정화',
      };

  String get colorName => switch (this) {
        LoungeSkillKind.red => '빨강',
        LoungeSkillKind.blue => '파랑',
        LoungeSkillKind.yellow => '노랑',
        LoungeSkillKind.green => '초록',
        LoungeSkillKind.pink => '핑크',
        LoungeSkillKind.orange => '주황',
        LoungeSkillKind.blackHole => '블랙홀',
        LoungeSkillKind.whiteHole => '화이트홀',
      };

  LoungeSkillTargeting get targeting => switch (this) {
        LoungeSkillKind.orange => LoungeSkillTargeting.instant,
        LoungeSkillKind.blackHole => LoungeSkillTargeting.cellAndDirection,
        _ => LoungeSkillTargeting.cell,
      };

  String get description => switch (this) {
        LoungeSkillKind.red => '고른 칸을 중심으로 별빛이 폭발해 주변을 한꺼번에 날려요.',
        LoungeSkillKind.blue => '고른 칸의 가로줄(단계가 오르면 세로줄까지)을 물결로 쓸어내요.',
        LoungeSkillKind.yellow =>
          '고른 칸에서 시작해 가까운 강철로 튀는 번개예요. 강철이 없으면 가까운 블록으로 튀고, '
          '닿을 때마다 9칸 십자 ${LoungeSkillRules.yellowBigChance(1, 1)}%, '
          '5칸 십자 ${LoungeSkillRules.yellowSmallChance(1, 1)}%, '
          '그 칸만 ${LoungeSkillRules.yellowSingleChance(1, 1)}%(Lv.1·1단계)의 충격파가 퍼져요. '
          '단계와 레벨이 오르면 십자 확률이 올라가요.',
        LoungeSkillKind.green => '고른 칸 주변을 같은 색으로 물들여 큰 콤보를 만들어요.',
        LoungeSkillKind.pink => '꽃가루가 상하좌우로 퍼지며 색을 바꾸고 장애물을 두드려요.',
        LoungeSkillKind.orange => '누르는 즉시 유성이 쏟아져 무작위 타일을 십자 스파크로 깨요.',
        LoungeSkillKind.blackHole => '칸과 방향을 고르면 그 방향 타일을 소용돌이로 끌어당겨 흡수해요.',
        LoungeSkillKind.whiteHole => '고른 구역의 바위·강철을 정화해 부수고 남은 타일에 보너스 점수를 줘요.',
      };

  /// 조작 안내 한 줄(장전했을 때 보드 위 배너).
  String get guide => switch (targeting) {
        LoungeSkillTargeting.cell => '보드 칸을 눌러 범위를 보고, 같은 칸을 한 번 더 누르면 발동해요.',
        LoungeSkillTargeting.instant => '누르면 바로 발동해요.',
        LoungeSkillTargeting.cellAndDirection => '중심 칸을 고른 뒤 화살표로 끌어당길 방향을 골라요.',
      };

  /// [level]에서 1/2/3단계 효과 요약.
  String levelSummary(int level) {
    final lv = level.clamp(1, LoungeSkillRules.maxLevel);
    String tri(int Function(int s) f) => '${f(1)}/${f(2)}/${f(3)}';
    final heavy = LoungeSkillRules.heavyFromStage(lv);
    final heavyText = heavy == null ? '' : ' · 강철 2피해 $heavy단계~';
    return switch (this) {
      LoungeSkillKind.red =>
        '폭발 십자 ${tri((s) => LoungeSkillRules.redArm(lv, s))}칸 · 3단계 5×5$heavyText',
      LoungeSkillKind.blue =>
        '줄 폭 ${tri((s) => 1 + 2 * LoungeSkillRules.blueBand(lv, s))}줄'
            '${LoungeSkillRules.blueCross(lv, 1) ? ' · 1단계부터 십자' : ' · 2단계부터 십자'}$heavyText',
      LoungeSkillKind.yellow =>
        '번개 ${tri((s) => LoungeSkillRules.yellowStrikes(lv, s))}회'
            ' · 9칸 십자 ${tri((s) => LoungeSkillRules.yellowBigChance(lv, s))}%'
            ' · 5칸 십자 ${tri((s) => LoungeSkillRules.yellowSmallChance(lv, s))}%'
            ' · 1칸 ${tri((s) => LoungeSkillRules.yellowSingleChance(lv, s))}%'
            ' · 강철 ${LoungeSkillRules.yellowMetalDamage(lv)}피해'
            '${LoungeSkillRules.yellowExtraBounces(lv) > 0 ? ' · 9칸 적중 시 추가 번개 +1(최대 ${LoungeSkillRules.yellowExtraBounces(lv)})' : ''} (1/2/3단계)',
      LoungeSkillKind.green => '물들이기 반경 ${tri((s) => LoungeSkillRules.greenRadius(lv, s))}칸'
          '${lv >= 5 ? ' · 바위도 물들임' : ''}',
      LoungeSkillKind.pink => '가루 길이 ${tri((s) => LoungeSkillRules.pinkLength(lv, s))}칸$heavyText',
      LoungeSkillKind.orange =>
        '유성 ${tri((s) => LoungeSkillRules.orangeSparks(lv, s))}개'
            '${LoungeSkillRules.orangeCross(lv, 1) ? ' · 1단계부터 십자' : ' · 2단계부터 십자'}$heavyText',
      LoungeSkillKind.blackHole =>
        '사거리 ${LoungeSkillRules.blackHoleReach(lv)}칸 · 폭 ${1 + 2 * LoungeSkillRules.blackHoleBand(lv)}줄'
            ' · 1단계 한쪽/2단계 직선/3단계 사방$heavyText',
      LoungeSkillKind.whiteHole =>
        '정화 ${tri((s) => 1 + 2 * LoungeSkillRules.whiteHoleRadius(lv, s))}칸 사방'
            ' · 보너스 +${LoungeSkillRules.whiteHoleBonus(lv)}점/칸',
    };
  }
}

/// 스킬이 닿는 칸(보드 상태와 무관한 기하 범위). 노랑·주황은 보드에 따라 달라
/// [LoungeBlockEngine.previewSkill]에서 따로 계산한다.
List<LoungeBlockPos> loungeSkillGeometry(
  LoungeSkillKind kind, {
  required LoungeBlockPos target,
  required int level,
  required int stage,
  LoungeSkillDir? dir,
  int boardSize = LoungeBlockRules.boardSize,
}) {
  final n = boardSize;
  final out = <LoungeBlockPos>{};
  void add(int x, int y) {
    if (x >= 0 && y >= 0 && x < n && y < n) out.add(LoungeBlockPos(x, y));
  }

  final tx = target.x;
  final ty = target.y;
  final lv = level.clamp(1, LoungeSkillRules.maxLevel);
  final st = stage.clamp(1, LoungeSkillRules.maxStage);
  switch (kind) {
    case LoungeSkillKind.red:
      final r = LoungeSkillRules.redRadius(st);
      for (var dy = -r; dy <= r; dy++) {
        for (var dx = -r; dx <= r; dx++) {
          add(tx + dx, ty + dy);
        }
      }
      final arm = LoungeSkillRules.redArm(lv, st);
      for (var d = 1; d <= arm; d++) {
        add(tx + d, ty);
        add(tx - d, ty);
        add(tx, ty + d);
        add(tx, ty - d);
      }
    case LoungeSkillKind.blue:
      final band = LoungeSkillRules.blueBand(lv, st);
      final cross = LoungeSkillRules.blueCross(lv, st);
      for (var b = -band; b <= band; b++) {
        for (var i = 0; i < n; i++) {
          add(i, ty + b);
          if (cross) add(tx + b, i);
        }
      }
    case LoungeSkillKind.green:
      final r = LoungeSkillRules.greenRadius(lv, st);
      for (var dy = -r; dy <= r; dy++) {
        for (var dx = -r; dx <= r; dx++) {
          if (dx.abs() + dy.abs() <= r) add(tx + dx, ty + dy);
        }
      }
    case LoungeSkillKind.pink:
      final len = LoungeSkillRules.pinkLength(lv, st);
      add(tx, ty);
      for (var d = 1; d <= len; d++) {
        add(tx + d, ty);
        add(tx - d, ty);
        add(tx, ty + d);
        add(tx, ty - d);
      }
    case LoungeSkillKind.blackHole:
      final reach = LoungeSkillRules.blackHoleReach(lv);
      final band = LoungeSkillRules.blackHoleBand(lv);
      final dirs = <LoungeSkillDir>[
        if (st >= 3)
          ...LoungeSkillDir.values
        else if (st == 2)
          ...(dir == LoungeSkillDir.left || dir == LoungeSkillDir.right
              ? const [LoungeSkillDir.left, LoungeSkillDir.right]
              : const [LoungeSkillDir.up, LoungeSkillDir.down])
        else
          dir ?? LoungeSkillDir.up,
      ];
      add(tx, ty);
      if (st >= 3) {
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            add(tx + dx, ty + dy);
          }
        }
      }
      for (final d in dirs) {
        final (vx, vy) = loungeSkillDirVector(d);
        for (var k = 1; k <= reach; k++) {
          for (var b = -band; b <= band; b++) {
            // 진행 방향에 수직으로 폭을 넓힌다.
            add(tx + vx * k + vy.abs() * b, ty + vy * k + vx.abs() * b);
          }
        }
      }
    case LoungeSkillKind.whiteHole:
      final r = LoungeSkillRules.whiteHoleRadius(lv, st);
      for (var dy = -r; dy <= r; dy++) {
        for (var dx = -r; dx <= r; dx++) {
          add(tx + dx, ty + dy);
        }
      }
    case LoungeSkillKind.yellow:
    case LoungeSkillKind.orange:
      add(tx, ty);
  }
  final list = out.toList()
    ..sort((a, b) {
      final da = math.max((a.x - tx).abs(), (a.y - ty).abs());
      final db = math.max((b.x - tx).abs(), (b.y - ty).abs());
      return da != db ? da - db : (a.y != b.y ? a.y - b.y : a.x - b.x);
    });
  return list;
}

(int, int) loungeSkillDirVector(LoungeSkillDir d) => switch (d) {
      LoungeSkillDir.up => (0, -1),
      LoungeSkillDir.down => (0, 1),
      LoungeSkillDir.left => (-1, 0),
      LoungeSkillDir.right => (1, 0),
    };
