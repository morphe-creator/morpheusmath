/// 블록게임 「능력치 강화」(예전 「타일 강화」). **별빛 파편**으로 단계를 올리고, 기기에 저장한다.
///
/// 재화 역할: 호롱의 구슬 = 플레이 입장 전용, 별빛 파편 = 능력치·스킬 강화 재료([StarlightShardWallet]),
/// 별빛 결정 = 상위 단계 돌파용.
/// 능력치 강화 Lv 0~3 · 스킬 해금 · 스킬 Lv 1~3은 **별빛 파편만** 쓴다.
/// 고레벨 강화(Lv 3→4, Lv 4→5)는 **별빛 파편 + 별빛 결정(1개 · 2개)**이 함께 필요하다.
/// 별빛 파편은 각 과목 기본 문제를 풀 때 랜덤으로(좋은 등급일수록 잘 나옴),
/// 별빛 결정은 초등 수학 소단원 심화 Lv 3·4 최초 클리어로 받는다([StarlightCrystalRewards]).
/// 개발자 계정은 별빛 파편·별빛 결정 모두 무료다.
///
/// 저장 키:
/// - [StorageKeys.loungeBlockUpgradesV1] (JSON `{id: level}`) — 타일 강화 6종.
///   예전 '구슬 강화' 4종과 같은 id라 기존 기록이 그대로 이어진다.
/// - [StorageKeys.loungeBlockSkillsV1] (JSON `{levels: {id: level}, equipped: [id]}`)
///   — 스킬 해금·레벨·장착(최대 3개).
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_crystal_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';

/// 타일 강화 항목(화면 순서).
enum LoungeBlockUpgrade {
  /// 점수 배율: 콤보 점수 배율(+25%/단계).
  comboBoost,

  /// 콤보 효과 강화: 2콤보 이상일 때 스킬 게이지 충전(+20%/단계).
  comboGauge,

  /// 호롱 등불 확률(+3%p/단계).
  lantern,

  /// 장애물 저항: 바위·강철이 늦게 생긴다(간격 +1턴/단계).
  stoneDelay,

  /// 손패 교체권: 손패 바꾸기·힌트 횟수(+1회/단계).
  helper,

  /// 스킬 게이지 충전 속도(+15%/단계).
  gaugeCharge,
}

extension LoungeBlockUpgradeInfo on LoungeBlockUpgrade {
  String get id => switch (this) {
        LoungeBlockUpgrade.stoneDelay => 'stone_delay',
        LoungeBlockUpgrade.comboBoost => 'combo_boost',
        LoungeBlockUpgrade.comboGauge => 'combo_gauge',
        LoungeBlockUpgrade.lantern => 'lantern',
        LoungeBlockUpgrade.helper => 'helper',
        LoungeBlockUpgrade.gaugeCharge => 'gauge_charge',
      };

  String get title => switch (this) {
        LoungeBlockUpgrade.comboBoost => '점수 배율',
        LoungeBlockUpgrade.comboGauge => '콤보 효과 강화',
        LoungeBlockUpgrade.lantern => '호롱 등불 확률',
        LoungeBlockUpgrade.stoneDelay => '장애물 저항',
        LoungeBlockUpgrade.helper => '손패 교체권',
        LoungeBlockUpgrade.gaugeCharge => '스킬 게이지 충전',
      };

  String get description => switch (this) {
        LoungeBlockUpgrade.comboBoost => '연속으로 깰 때 붙는 콤보 점수가 25%씩 커져요.',
        LoungeBlockUpgrade.comboGauge => '2콤보 이상일 때 스킬 게이지 충전량이 20%씩 늘어나요.',
        LoungeBlockUpgrade.lantern => '주변 3×3을 함께 깨는 호롱 등불 블록이 더 자주 나와요.',
        LoungeBlockUpgrade.stoneDelay => '바위·강철 타일이 생기는 간격이 1턴씩 길어져요.',
        LoungeBlockUpgrade.helper => '한 판에 쓰는 손패 바꾸기와 힌트가 1회씩 늘어요.',
        LoungeBlockUpgrade.gaugeCharge => '블록을 깰 때 스킬 게이지가 15%씩 더 빨리 차요.',
      };

  /// [level]에서 받는 효과를 짧게.
  String effectLabel(int level) => switch (this) {
        LoungeBlockUpgrade.stoneDelay =>
          '${LoungeBlockRules.baseStoneInterval + level}턴마다 장애물',
        LoungeBlockUpgrade.comboBoost => '콤보 ×${(1 + 0.25 * level).toStringAsFixed(2)}',
        LoungeBlockUpgrade.comboGauge => '콤보 충전 ×${(1 + 0.20 * level).toStringAsFixed(2)}',
        LoungeBlockUpgrade.lantern =>
          '등불 ${((LoungeBlockRules.baseLanternChance + 0.03 * level) * 100).round()}%',
        LoungeBlockUpgrade.helper => '바꾸기·힌트 각 ${1 + level}회',
        LoungeBlockUpgrade.gaugeCharge => '충전 ×${(1 + 0.15 * level).toStringAsFixed(2)}',
      };
}

abstract final class LoungeBlockUpgradeRules {
  static const int maxLevel = 5;

  /// [level]에서 다음 단계로 올리는 데 드는 별빛 파편(1, 2, 3, 4, 5개).
  static int costFor(int level) => level + 1;

  /// [level]에서 다음 단계로 올릴 때 별빛 파편과 함께 드는 별빛 결정(Lv 3→4: 1개, Lv 4→5: 2개, 그 아래 0).
  static int crystalCostFor(int level) => StarlightCrystalCosts.highLevelUpgrade(level);
}

class LoungeBlockUpgradeLevels {
  const LoungeBlockUpgradeLevels([this.levels = const {}]);

  final Map<LoungeBlockUpgrade, int> levels;

  int of(LoungeBlockUpgrade u) =>
      (levels[u] ?? 0).clamp(0, LoungeBlockUpgradeRules.maxLevel);

  bool isMax(LoungeBlockUpgrade u) => of(u) >= LoungeBlockUpgradeRules.maxLevel;

  LoungeBlockUpgradeLevels bumped(LoungeBlockUpgrade u) =>
      LoungeBlockUpgradeLevels({...levels, u: of(u) + 1});

  /// 실제 플레이에 넣을 값.
  LoungeBlockBoosts toBoosts({bool skillsEnabled = true}) => LoungeBlockBoosts(
        stoneIntervalBonus: of(LoungeBlockUpgrade.stoneDelay),
        comboBoost: 1 + 0.25 * of(LoungeBlockUpgrade.comboBoost),
        lanternChance:
            LoungeBlockRules.baseLanternChance + 0.03 * of(LoungeBlockUpgrade.lantern),
        shuffles: 1 + of(LoungeBlockUpgrade.helper),
        hints: 1 + of(LoungeBlockUpgrade.helper),
        skillChargeRate: 1 + 0.15 * of(LoungeBlockUpgrade.gaugeCharge),
        comboSkillChargeBoost: 1 + 0.20 * of(LoungeBlockUpgrade.comboGauge),
        skillsEnabled: skillsEnabled,
      );

  Map<String, int> toMap() => {
        for (final u in LoungeBlockUpgrade.values)
          if (of(u) > 0) u.id: of(u),
      };

  static LoungeBlockUpgradeLevels fromMap(Object? raw) {
    if (raw is! Map) return const LoungeBlockUpgradeLevels();
    return LoungeBlockUpgradeLevels({
      for (final u in LoungeBlockUpgrade.values)
        if (raw[u.id] is num)
          u: (raw[u.id] as num).toInt().clamp(0, LoungeBlockUpgradeRules.maxLevel),
    });
  }
}

class LoungeBlockUpgradeRepository {
  LoungeBlockUpgradeRepository(this._prefs);
  final SharedPreferences _prefs;

  LoungeBlockUpgradeLevels load() {
    final raw = _prefs.getString(StorageKeys.loungeBlockUpgradesV1);
    if (raw == null || raw.isEmpty) return const LoungeBlockUpgradeLevels();
    try {
      return LoungeBlockUpgradeLevels.fromMap(jsonDecode(raw));
    } on FormatException {
      return const LoungeBlockUpgradeLevels();
    }
  }

  Future<void> save(LoungeBlockUpgradeLevels v) => _prefs.setString(
        StorageKeys.loungeBlockUpgradesV1,
        jsonEncode(v.toMap()),
      );

  LoungeSkillLoadout loadSkills() {
    final raw = _prefs.getString(StorageKeys.loungeBlockSkillsV1);
    if (raw == null || raw.isEmpty) return LoungeSkillLoadout.initial;
    try {
      return LoungeSkillLoadout.fromMap(jsonDecode(raw));
    } on FormatException {
      return LoungeSkillLoadout.initial;
    }
  }

  Future<void> saveSkills(LoungeSkillLoadout v) => _prefs.setString(
        StorageKeys.loungeBlockSkillsV1,
        jsonEncode(v.toMap()),
      );
}

final loungeBlockUpgradeRepositoryProvider =
    Provider<LoungeBlockUpgradeRepository>((ref) {
  return LoungeBlockUpgradeRepository(ref.watch(sharedPreferencesProvider));
});

/// [notEnoughShards] = 별빛 파편 부족. [notEnoughOrbs]는 예전 이름으로만 남겨 두며 더 이상 나오지 않는다.
enum LoungeBlockUpgradeOutcome { upgraded, notEnoughShards, notEnoughOrbs, notEnoughCrystals, maxed }

/// 별빛 파편 + 별빛 결정을 함께 쓴다. 둘 다 충분한지 먼저 확인하고, 하나라도 모자라면 아무것도 쓰지 않는다.
/// 결과: null = 성공, false = 별빛 파편 부족, true = 별빛 결정 부족.
Future<bool?> _spendShardsAndCrystals(
  Ref ref, {
  required int shards,
  required int crystals,
  required String reason,
  required String contentId,
}) async {
  final shardCtl = ref.read(starlightShardControllerProvider.notifier);
  final crystalCtl = ref.read(starlightCrystalControllerProvider.notifier);
  if (!shardCtl.canSpend(shards)) return false;
  if (crystals > 0 && !crystalCtl.canSpend(crystals)) return true;
  if (!await shardCtl.spend(shards, reason: reason, contentId: contentId)) return false;
  if (crystals > 0 && !await crystalCtl.spend(crystals, reason: reason, contentId: contentId)) {
    // 드문 경합으로 결정 차감이 실패하면 쓴 별빛 파편을 돌려준다.
    if (!ref.read(horongOrbAdminBypassProvider)) {
      await shardCtl.earn(shards, reason: '${reason}_refund');
    }
    return true;
  }
  return null;
}

class LoungeBlockUpgradeController extends Notifier<LoungeBlockUpgradeLevels> {
  @override
  LoungeBlockUpgradeLevels build() =>
      ref.watch(loungeBlockUpgradeRepositoryProvider).load();

  /// 별빛 파편(고레벨이면 + 별빛 결정)을 써서 한 단계 올린다. 모자라거나 이미 최고면 아무것도 쓰지 않는다.
  Future<LoungeBlockUpgradeOutcome> upgrade(LoungeBlockUpgrade u) async {
    if (state.isMax(u)) return LoungeBlockUpgradeOutcome.maxed;
    final level = state.of(u);
    final short = await _spendShardsAndCrystals(
      ref,
      shards: LoungeBlockUpgradeRules.costFor(level),
      crystals: LoungeBlockUpgradeRules.crystalCostFor(level),
      reason: 'lounge_block_upgrade',
      contentId: '${u.id}:${level + 1}',
    );
    if (short == false) return LoungeBlockUpgradeOutcome.notEnoughShards;
    if (short == true) return LoungeBlockUpgradeOutcome.notEnoughCrystals;
    final next = state.bumped(u);
    state = next;
    await ref.read(loungeBlockUpgradeRepositoryProvider).save(next);
    return LoungeBlockUpgradeOutcome.upgraded;
  }
}

final loungeBlockUpgradeControllerProvider =
    NotifierProvider<LoungeBlockUpgradeController, LoungeBlockUpgradeLevels>(
  LoungeBlockUpgradeController.new,
);

// ---------------------------------------------------------------------------
// 스킬 해금·레벨·장착
// ---------------------------------------------------------------------------

/// 스킬 해금 상태(레벨 0 = 잠김)와 장착 슬롯(최대 3개).
class LoungeSkillLoadout {
  const LoungeSkillLoadout({required this.levels, required this.equipped});

  /// 처음: 빨강(별빛 폭발) Lv1 지급·장착.
  static const LoungeSkillLoadout initial = LoungeSkillLoadout(
    levels: {LoungeSkillKind.red: 1},
    equipped: [LoungeSkillKind.red],
  );

  final Map<LoungeSkillKind, int> levels;
  final List<LoungeSkillKind> equipped;

  int levelOf(LoungeSkillKind k) {
    final v = (levels[k] ?? 0).clamp(0, LoungeSkillRules.maxLevel);
    return k == LoungeSkillKind.red && v < 1 ? 1 : v;
  }

  bool isUnlocked(LoungeSkillKind k) => levelOf(k) >= 1;
  bool isMax(LoungeSkillKind k) => levelOf(k) >= LoungeSkillRules.maxLevel;
  bool isEquipped(LoungeSkillKind k) => equipped.contains(k);
  bool get slotsFull => equipped.length >= LoungeSkillRules.maxEquipped;

  /// 게임에 들고 들어갈 스킬(슬롯 순서).
  List<LoungeEquippedSkill> get equippedSkills => [
        for (final k in equipped)
          if (isUnlocked(k)) LoungeEquippedSkill(k, levelOf(k)),
      ];

  LoungeSkillLoadout withLevel(LoungeSkillKind k, int level) =>
      LoungeSkillLoadout(levels: {...levels, k: level}, equipped: equipped);

  LoungeSkillLoadout withEquipped(List<LoungeSkillKind> e) =>
      LoungeSkillLoadout(levels: levels, equipped: List.unmodifiable(e));

  Map<String, Object> toMap() => {
        'levels': {
          for (final k in LoungeSkillKind.values)
            if (levelOf(k) > 0) k.id: levelOf(k),
        },
        'equipped': [for (final k in equipped) k.id],
      };

  static LoungeSkillLoadout fromMap(Object? raw) {
    if (raw is! Map) return initial;
    final lv = raw['levels'];
    final levels = <LoungeSkillKind, int>{LoungeSkillKind.red: 1};
    if (lv is Map) {
      for (final k in LoungeSkillKind.values) {
        final v = lv[k.id];
        if (v is num) levels[k] = v.toInt().clamp(0, LoungeSkillRules.maxLevel);
      }
    }
    final eq = <LoungeSkillKind>[];
    final rawEq = raw['equipped'];
    if (rawEq is List) {
      for (final id in rawEq) {
        final k = LoungeSkillInfo.fromId(id);
        if (k == null || eq.contains(k)) continue;
        if ((levels[k] ?? 0) < 1) continue;
        if (eq.length >= LoungeSkillRules.maxEquipped) break;
        eq.add(k);
      }
    } else {
      eq.add(LoungeSkillKind.red);
    }
    return LoungeSkillLoadout(levels: levels, equipped: List.unmodifiable(eq));
  }
}

enum LoungeSkillOutcome {
  unlocked,
  leveledUp,
  notEnoughShards,
  notEnoughOrbs, // 예전 이름. 스킬 해금·강화는 [notEnoughShards]를 쓴다.
  notEnoughCrystals,
  maxed,
  locked,
  alreadyUnlocked,
  equipped,
  unequipped,
  slotsFull,
}

class LoungeSkillController extends Notifier<LoungeSkillLoadout> {
  @override
  LoungeSkillLoadout build() =>
      ref.watch(loungeBlockUpgradeRepositoryProvider).loadSkills();

  Future<void> _save(LoungeSkillLoadout next) async {
    state = next;
    await ref.read(loungeBlockUpgradeRepositoryProvider).saveSkills(next);
  }

  /// 별빛 파편으로 해금(Lv1). 슬롯이 남으면 바로 장착한다.
  Future<LoungeSkillOutcome> unlock(LoungeSkillKind k) async {
    if (state.isUnlocked(k)) return LoungeSkillOutcome.alreadyUnlocked;
    final short = await _spendShardsAndCrystals(
      ref,
      shards: LoungeSkillRules.unlockCost(k),
      crystals: 0,
      reason: 'lounge_block_skill_unlock',
      contentId: k.id,
    );
    if (short == false) return LoungeSkillOutcome.notEnoughShards;
    var next = state.withLevel(k, 1);
    if (!next.slotsFull) next = next.withEquipped([...next.equipped, k]);
    await _save(next);
    return LoungeSkillOutcome.unlocked;
  }

  /// 별빛 파편으로 스킬 레벨을 하나 올린다(최대 Lv5). Lv 3→4 · Lv 4→5는 별빛 결정도 함께 쓴다.
  Future<LoungeSkillOutcome> levelUp(LoungeSkillKind k) async {
    if (!state.isUnlocked(k)) return LoungeSkillOutcome.locked;
    if (state.isMax(k)) return LoungeSkillOutcome.maxed;
    final level = state.levelOf(k);
    final short = await _spendShardsAndCrystals(
      ref,
      shards: LoungeSkillRules.levelUpCost(level),
      crystals: LoungeSkillRules.levelUpCrystalCost(level),
      reason: 'lounge_block_skill_level',
      contentId: '${k.id}:${level + 1}',
    );
    if (short == false) return LoungeSkillOutcome.notEnoughShards;
    if (short == true) return LoungeSkillOutcome.notEnoughCrystals;
    await _save(state.withLevel(k, level + 1));
    return LoungeSkillOutcome.leveledUp;
  }

  /// 장착/해제(재화는 쓰지 않는다).
  Future<LoungeSkillOutcome> toggleEquip(LoungeSkillKind k) async {
    if (!state.isUnlocked(k)) return LoungeSkillOutcome.locked;
    if (state.isEquipped(k)) {
      await _save(state.withEquipped([...state.equipped]..remove(k)));
      return LoungeSkillOutcome.unequipped;
    }
    if (state.slotsFull) return LoungeSkillOutcome.slotsFull;
    await _save(state.withEquipped([...state.equipped, k]));
    return LoungeSkillOutcome.equipped;
  }
}

final loungeSkillControllerProvider =
    NotifierProvider<LoungeSkillController, LoungeSkillLoadout>(
  LoungeSkillController.new,
);
