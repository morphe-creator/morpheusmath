/// Cumulative realized trade performance and Lv1~4 progress (Patch 1A).
///
/// Cash is not evidence of trade profit: [net] only grows from realized
/// trade results, so borrowing or dev gold never unlocks a level. The
/// legacy Lv2 latch (cumulative [net] >= [level2Target]) is preserved for
/// existing players. Lv3/Lv4 clearing is judged by level profit
/// (net assets minus the level-start baseline and external injections)
/// plus settled voyages; Patch 2 wires [evaluateLevelClear] into trade
/// settlement so net assets, not cash alone, open the next level.
library;

import 'sail_level_rules.dart';

class SailVoyageProgress {
  const SailVoyageProgress({
    this.net = 0,
    this.unlockedLevel = 1,
    this.levelStartNetAssets,
    this.settledVoyagesInLevel = 0,
    this.usedVariables = const {},
    this.externalInjections = 0,
    this.serverStatus = 'local',
    this.rulesVersion = kSailLevelRulesVersion,
    this.level4Cleared = false,
  });

  // Initial balancing value; the same target is displayed in the voyage panel.
  static const level2Target = 500;

  /// Cumulative realized trade profit (dukat).
  final int net;

  /// Highest unlocked level, 1~4. Once opened, a level never re-locks
  /// because of later losses.
  final int unlockedLevel;

  /// Net assets when the current level started. Null means the baseline
  /// was not captured (legacy save), so level-profit evaluation waits
  /// until a baseline is recorded instead of guessing one.
  final int? levelStartNetAssets;

  /// Voyages settled since the current level started.
  final int settledVoyagesInLevel;

  /// Variables the player actually used in the current level
  /// ([SailVariable] names). Recorded for later server reports.
  final Set<String> usedVariables;

  /// Money injected from outside trade during the current level
  /// (excluded from level profit).
  final int externalInjections;

  /// Server verification state: 'local', 'pending', 'verified', 'rejected'.
  /// Local unlocking never waits for the server; official records do.
  final String serverStatus;

  /// [kSailLevelRulesVersion] at the time this progress was recorded.
  final int rulesVersion;

  /// Lv4 clear judged locally; official role-content entry still needs
  /// server verification ([serverStatus]).
  final bool level4Cleared;

  int get level => unlockedLevel.clamp(1, 4).toInt();

  bool get level2Unlocked => unlockedLevel >= 2;

  /// Level profit for a given current net-asset figure, or null when the
  /// level-start baseline is unknown.
  int? levelProfit(int netAssets) {
    final start = levelStartNetAssets;
    if (start == null) return null;
    return netAssets - start - externalInjections;
  }

  SailVoyageProgress copyWith({
    int? net,
    int? unlockedLevel,
    int? levelStartNetAssets,
    bool clearLevelStartNetAssets = false,
    int? settledVoyagesInLevel,
    Set<String>? usedVariables,
    int? externalInjections,
    String? serverStatus,
    int? rulesVersion,
    bool? level4Cleared,
  }) =>
      SailVoyageProgress(
        net: net ?? this.net,
        unlockedLevel: (unlockedLevel ?? this.unlockedLevel).clamp(1, 4).toInt(),
        levelStartNetAssets:
            clearLevelStartNetAssets ? null : (levelStartNetAssets ?? this.levelStartNetAssets),
        settledVoyagesInLevel: settledVoyagesInLevel ?? this.settledVoyagesInLevel,
        usedVariables: usedVariables ?? this.usedVariables,
        externalInjections: externalInjections ?? this.externalInjections,
        serverStatus: serverStatus ?? this.serverStatus,
        rulesVersion: rulesVersion ?? this.rulesVersion,
        level4Cleared: level4Cleared ?? this.level4Cleared,
      );

  /// Records a realized trade result. Keeps the legacy Lv2 latch; when Lv2
  /// newly opens and [netAssets] is known, that figure becomes the Lv2
  /// baseline and per-level counters restart.
  SailVoyageProgress record(int change, {int? netAssets}) {
    final sum = net + change;
    // Patch 2 규칙에서는 Lv1→2도 순자산 레벨 수익 + 정산 항해 수로
    // 평가해요(evaluateLevelClear). 누적 거래 순이익 latch는 Patch 2
    // 이전 기록(rulesVersion < 2)의 기존 사용자 보호용으로만 남겨요.
    final opensLevel2 =
        rulesVersion < 2 && unlockedLevel < 2 && sum >= level2Target;
    if (!opensLevel2) return copyWith(net: sum);
    return copyWith(
      net: sum,
      unlockedLevel: 2,
      levelStartNetAssets: netAssets,
      clearLevelStartNetAssets: netAssets == null,
      settledVoyagesInLevel: 0,
      usedVariables: const {},
      externalInjections: 0,
    );
  }

  /// Captures the level-start baseline when it was unknown (legacy save
  /// migration, season rollover). Past profit is not guessed: only profit
  /// earned after this baseline counts toward the next level.
  SailVoyageProgress ensureBaseline(int netAssets) =>
      levelStartNetAssets != null
          ? this
          : copyWith(levelStartNetAssets: netAssets);

  /// Re-bases level profit at a season boundary while keeping the unlocked
  /// level and settled-voyage count (progress survives seasons).
  SailVoyageProgress rebaseForSeason(int netAssets) => copyWith(
        levelStartNetAssets: netAssets,
        externalInjections: 0,
        usedVariables: const {},
        rulesVersion: kSailLevelRulesVersion,
      );

  /// Counts one settled voyage toward the current level.
  SailVoyageProgress recordSettledVoyage() =>
      copyWith(settledVoyagesInLevel: settledVoyagesInLevel + 1);

  /// Notes that [variable] was used in the current level.
  SailVoyageProgress markVariableUsed(SailVariable variable) =>
      usedVariables.contains(variable.name)
          ? this
          : copyWith(usedVariables: {...usedVariables, variable.name});

  /// Records money injected from outside trade (excluded from level profit).
  SailVoyageProgress recordExternalInjection(int amount) =>
      amount <= 0 ? this : copyWith(externalInjections: externalInjections + amount);

  /// Judges whether the current level clears at [netAssets]. Pure: the
  /// caller decides when to apply the result. Unknown baseline, unmet
  /// profit, or too few settled voyages return this progress unchanged.
  SailVoyageProgress evaluateLevelClear(int netAssets) {
    if (level4Cleared) return this;
    final profit = levelProfit(netAssets);
    if (profit == null) return this;
    final rule = sailLevelRule(level);
    if (profit < rule.targetLevelProfit) return this;
    if (settledVoyagesInLevel < rule.requiredSettledVoyages) return this;
    if (level >= 4) {
      return copyWith(level4Cleared: true, serverStatus: 'pending');
    }
    // 로컬 개방은 즉시 하되, 공식 기록은 서버 확정 전까지 pending이에요.
    return copyWith(
      unlockedLevel: level + 1,
      levelStartNetAssets: netAssets,
      settledVoyagesInLevel: 0,
      usedVariables: const {},
      externalInjections: 0,
      serverStatus: 'pending',
    );
  }

  Map<String, dynamic> toJson() => {
        'net': net,
        'lv2': level2Unlocked,
        'ul': unlockedLevel,
        if (levelStartNetAssets != null) 'lsna': levelStartNetAssets,
        if (settledVoyagesInLevel != 0) 'svl': settledVoyagesInLevel,
        if (usedVariables.isNotEmpty) 'uv': usedVariables.toList(),
        if (externalInjections != 0) 'ext': externalInjections,
        if (serverStatus != 'local') 'srv': serverStatus,
        'rv': rulesVersion,
        if (level4Cleared) 'lv4c': true,
      };

  factory SailVoyageProgress.fromJson(Map<String, dynamic> json) {
    final net = (json['net'] as num?)?.toInt() ?? 0;
    var unlocked = (json['ul'] as num?)?.toInt() ?? 1;
    final rulesVersion = (json['rv'] as num?)?.toInt() ?? 1;
    // Only pre-Patch-2 saves use the cumulative-trade latch. For newer
    // saves, ul is authoritative; do not unlock on reload or JSON cloning.
    if (rulesVersion < 2 && (json['lv2'] == true || net >= level2Target)) {
      if (unlocked < 2) unlocked = 2;
    }
    final server = json['srv'];
    return SailVoyageProgress(
      net: net,
      unlockedLevel: unlocked.clamp(1, 4).toInt(),
      levelStartNetAssets: (json['lsna'] as num?)?.toInt(),
      settledVoyagesInLevel: ((json['svl'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
      usedVariables: {
        for (final v in ((json['uv'] as List?) ?? const []))
          if (v is String && SailVariable.values.any((e) => e.name == v)) v,
      },
      externalInjections: ((json['ext'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
      serverStatus: server is String &&
              const {'local', 'pending', 'verified', 'rejected'}.contains(server)
          ? server
          : 'local',
      // rv가 없는 저장은 Patch 1 이전 기록이에요.
      rulesVersion: rulesVersion,
      level4Cleared: json['lv4c'] == true,
    );
  }
}
