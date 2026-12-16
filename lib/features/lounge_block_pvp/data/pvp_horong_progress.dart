/// 「호롱이와 대결」 진행도: 최고 클리어 단계 · 단계별 최고 점수 · 최초 클리어 보상 수령 기록.
///
/// - 순차 해금: Lv.1은 늘 열려 있고, Lv.N을 이기면 Lv.N+1이 열린다.
/// - 최초 클리어 보상은 단계마다 정확히 1회. 진행도 기록과 지갑 dedupeKey 두 겹으로 막는다.
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_ai_levels.dart';

/// SharedPreferences 키.
const String pvpHorongProgressPrefsKey = 'lounge_block_pvp_horong_progress_v1';

/// 지갑에 남기는 이유 문자열.
const String pvpHorongRewardReason = 'lounge_pvp_horong_clear';

/// 단계별 최초 보상 dedupeKey.
String pvpHorongRewardKey(int level) => 'lounge_pvp_horong_lv$level';

class PvpHorongProgress {
  const PvpHorongProgress({
    this.highestClearedLevel = 0,
    this.bestScores = const {},
    this.claimedRewardLevels = const {},
  });

  /// 0~10. 이긴 단계 중 가장 높은 것.
  final int highestClearedLevel;

  /// 단계 → 최고 점수.
  final Map<int, int> bestScores;

  /// 최초 클리어 보상을 받은 단계.
  final Set<int> claimedRewardLevels;

  bool isUnlocked(int level) => level == 1 || level <= highestClearedLevel + 1;

  bool isCleared(int level) => level <= highestClearedLevel;

  bool isRewardClaimed(int level) => claimedRewardLevels.contains(level);

  int bestScoreOf(int level) => bestScores[level] ?? 0;

  /// 지금 도전할 만한 단계(가장 높은 열린 단계).
  int get nextChallengeLevel =>
      (highestClearedLevel + 1).clamp(1, pvpHorongMaxLevel);

  PvpHorongProgress copyWith({
    int? highestClearedLevel,
    Map<int, int>? bestScores,
    Set<int>? claimedRewardLevels,
  }) => PvpHorongProgress(
    highestClearedLevel: highestClearedLevel ?? this.highestClearedLevel,
    bestScores: bestScores ?? this.bestScores,
    claimedRewardLevels: claimedRewardLevels ?? this.claimedRewardLevels,
  );

  Map<String, Object?> toMap() => {
    'highest': highestClearedLevel,
    'best': {for (final e in bestScores.entries) '${e.key}': e.value},
    'claimed': (claimedRewardLevels.toList()..sort()),
  };

  static PvpHorongProgress fromMap(Object? raw) {
    if (raw is! Map) return const PvpHorongProgress();
    final highest = raw['highest'] is num ? (raw['highest'] as num).toInt() : 0;
    final best = <int, int>{};
    final rawBest = raw['best'];
    if (rawBest is Map) {
      for (final e in rawBest.entries) {
        final k = int.tryParse('${e.key}');
        final v = e.value;
        if (k != null && k >= 1 && k <= pvpHorongMaxLevel && v is num) best[k] = v.toInt();
      }
    }
    final claimed = <int>{
      if (raw['claimed'] is List)
        for (final v in raw['claimed'] as List)
          if (v is num && v >= 1 && v <= pvpHorongMaxLevel) v.toInt(),
    };
    return PvpHorongProgress(
      highestClearedLevel: highest.clamp(0, pvpHorongMaxLevel),
      bestScores: best,
      claimedRewardLevels: claimed,
    );
  }
}

/// 한 판 기록 결과(결과 화면 안내용).
class PvpHorongMatchRecord {
  const PvpHorongMatchRecord({
    required this.level,
    required this.won,
    required this.firstClear,
    required this.newBest,
    this.unlockedLevel,
    this.rewardKind,
    this.rewardAmount = 0,
    this.rewardAlreadyClaimed = false,
  });

  final int level;
  final bool won;

  /// 이번에 처음 이긴 단계인지.
  final bool firstClear;

  /// 이번 점수가 그 단계 최고 점수인지.
  final bool newBest;

  /// 이번 승리로 새로 열린 단계(없으면 null).
  final int? unlockedLevel;

  /// 이번에 실제로 지급한 보상(없으면 null · 0).
  final PvpHorongRewardKind? rewardKind;
  final int rewardAmount;

  /// 이겼지만 보상은 이미 받았던 단계.
  final bool rewardAlreadyClaimed;

  bool get rewardGranted => rewardKind != null && rewardAmount > 0;
}

class PvpHorongProgressRepository {
  PvpHorongProgressRepository(this._prefs);
  final SharedPreferences _prefs;

  PvpHorongProgress load() {
    final raw = _prefs.getString(pvpHorongProgressPrefsKey);
    if (raw == null || raw.isEmpty) return const PvpHorongProgress();
    try {
      return PvpHorongProgress.fromMap(jsonDecode(raw));
    } on FormatException {
      return const PvpHorongProgress();
    }
  }

  Future<void> save(PvpHorongProgress p) =>
      _prefs.setString(pvpHorongProgressPrefsKey, jsonEncode(p.toMap()));
}

final pvpHorongProgressRepositoryProvider = Provider<PvpHorongProgressRepository>((ref) {
  return PvpHorongProgressRepository(ref.watch(sharedPreferencesProvider));
});

class PvpHorongProgressController extends Notifier<PvpHorongProgress> {
  @override
  PvpHorongProgress build() => ref.watch(pvpHorongProgressRepositoryProvider).load();

  /// 한 판이 끝나면 부른다. 최고 점수는 승패와 상관없이 남기고,
  /// 이기면 해금 + (처음이면) 보상을 정확히 1회 지급한다.
  Future<PvpHorongMatchRecord> recordMatch({
    required int level,
    required bool won,
    required int score,
  }) async {
    final lv = level.clamp(1, pvpHorongMaxLevel);
    final def = pvpHorongLevel(lv);
    final before = state;
    final newBest = score > before.bestScoreOf(lv);
    final firstClear = won && !before.isCleared(lv);
    final grant = won && !before.isRewardClaimed(lv);
    final highest = won && lv > before.highestClearedLevel ? lv : before.highestClearedLevel;
    final unlocked = won && lv < pvpHorongMaxLevel && !before.isUnlocked(lv + 1) ? lv + 1 : null;

    // 지갑을 부르기 전에 진행도(수령 표시)를 먼저 동기적으로 바꿔 같은 판 중복 호출을 막는다.
    final next = before.copyWith(
      highestClearedLevel: highest,
      bestScores: newBest ? {...before.bestScores, lv: score} : null,
      claimedRewardLevels: grant ? {...before.claimedRewardLevels, lv} : null,
    );
    if (!identical(next, before)) {
      state = next;
      await ref.read(pvpHorongProgressRepositoryProvider).save(next);
    }

    var paid = false;
    if (grant) {
      final key = pvpHorongRewardKey(lv);
      paid = switch (def.rewardKind) {
        PvpHorongRewardKind.shard => await ref
            .read(starlightShardControllerProvider.notifier)
            .earn(def.rewardAmount, reason: pvpHorongRewardReason, dedupeKey: key),
        PvpHorongRewardKind.orb => await ref
            .read(horongOrbControllerProvider.notifier)
            .earn(def.rewardAmount, reason: pvpHorongRewardReason, dedupeKey: key),
      };
    }
    return PvpHorongMatchRecord(
      level: lv,
      won: won,
      firstClear: firstClear,
      newBest: newBest,
      unlockedLevel: unlocked,
      rewardKind: paid ? def.rewardKind : null,
      rewardAmount: paid ? def.rewardAmount : 0,
      rewardAlreadyClaimed: won && !paid,
    );
  }
}

final pvpHorongProgressProvider =
    NotifierProvider<PvpHorongProgressController, PvpHorongProgress>(
  PvpHorongProgressController.new,
);
