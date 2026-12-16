/// 별빛 결정 지갑(상위 보상 재화).
///
/// - 초등 수학 심화 **Lv 3 최초 클리어 +1**, **Lv 4 최초 클리어 +2**,
///   **대단원 평가 난이도 중 최초 클리어 +1 · 상 +2**로만 받는다(내 학년 이상 정책 적용).
/// - 4층 휴게실 「타일 강화」의 **고레벨 강화(Lv 3→4: 1개, Lv 4→5: 2개)**에
///   호롱의 구슬과 함께 쓴다(방안 A: Lv 1~3은 구슬만, Lv 4~5는 구슬 + 별빛 결정).
/// - 개발자 계정([horongOrbAdminBypassProvider])은 별빛 결정도 무료로 우회한다.
///
/// 저장 키: [StorageKeys.starlightCrystalWalletV1] 하나(JSON). 호롱의 구슬 지갑·진도·별 키와 겹치지 않는다.
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';

/// 별빛 결정을 받는 기준. 값만 바꾸면 앱 전체 보상이 바뀐다.
abstract final class StarlightCrystalRewards {
  /// 소단원 심화 Lv 3 최초 클리어.
  static const int advancedLv3 = 1;

  /// 소단원 심화 Lv 4 최초 클리어.
  static const int advancedLv4 = 2;

  /// 심화 [level](1~4)을 처음 통과했을 때 받는 별빛 결정(없으면 0).
  static int forAdvancedLevel(int level) => switch (level) {
        3 => advancedLv3,
        4 => advancedLv4,
        _ => 0,
      };

  /// 같은 소단원·레벨 보상을 두 번 주지 않으려는 키. 예: `elem_adv_lv3::초5-혼합-01`.
  static String advancedDedupeKey(int level, String stageId) => 'elem_adv_lv$level::$stageId';

  static const String advancedReason = 'elem_advanced_clear';

  /// 대단원 평가 난이도별 첫 통과 보상(하 0 · 중 1 · 상 2). [difficultyId]는 `low` · `mid` · `high`.
  static int forUnitExam(String difficultyId) => switch (difficultyId) {
        'mid' => 1,
        'high' => 2,
        _ => 0,
      };

  /// 예: `elem_unit_exam_high::초5-혼합-01`.
  static String unitExamDedupeKey(String difficultyId, String treeId) => 'elem_unit_exam_$difficultyId::$treeId';

  static const String unitExamReason = 'elem_unit_exam_clear';
}

/// 별빛 결정을 쓰는 곳. 4층 타일 강화·스킬 강화가 같은 값을 쓴다.
abstract final class StarlightCrystalCosts {
  /// 현재 [level]에서 다음 레벨로 올릴 때 드는 별빛 결정.
  /// Lv 3→4: 1개, Lv 4→5: 2개, 그 아래는 0(구슬만).
  static int highLevelUpgrade(int level) => switch (level) {
        3 => 1,
        4 => 2,
        _ => 0,
      };

  /// 별빛 결정이 부족할 때 보여 줄 안내.
  static const String shortHint = '심화 Lv 3~4 클리어에서 별빛 결정을 모아오세요';
}

/// 지갑에 남기는 최근 기록 한 줄.
class StarlightCrystalEntry {
  const StarlightCrystalEntry({
    required this.delta,
    required this.reason,
    required this.at,
    this.contentId = '',
  });

  /// 받으면 +, 쓰면 -.
  final int delta;
  final String reason;
  final DateTime at;
  final String contentId;

  Map<String, Object?> toMap() => {
        'd': delta,
        'r': reason,
        'at': at.millisecondsSinceEpoch,
        if (contentId.isNotEmpty) 'c': contentId,
      };

  static StarlightCrystalEntry? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final d = raw['d'];
    final r = raw['r'];
    final at = raw['at'];
    if (d is! num || r is! String || at is! num) return null;
    return StarlightCrystalEntry(
      delta: d.toInt(),
      reason: r,
      at: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
      contentId: raw['c'] is String ? raw['c'] as String : '',
    );
  }
}

class StarlightCrystalWallet {
  const StarlightCrystalWallet({
    this.balance = 0,
    this.totalEarned = 0,
    this.totalSpent = 0,
    this.claimedKeys = const [],
    this.history = const [],
  });

  /// 지금 쓸 수 있는 별빛 결정.
  final int balance;
  final int totalEarned;
  final int totalSpent;

  /// 같은 보상을 두 번 주지 않으려고 남기는 키.
  /// 소단원마다 Lv 3·Lv 4 키가 생기므로 넉넉하게 [maxClaimedKeys]개까지 둔다.
  final List<String> claimedKeys;

  /// 최근 기록(최신이 앞, [maxHistory]개).
  final List<StarlightCrystalEntry> history;

  static const int maxClaimedKeys = 2000;
  static const int maxHistory = 40;

  bool hasClaimed(String key) => claimedKeys.contains(key);

  bool canSpend(int amount) => amount >= 0 && balance >= amount;

  StarlightCrystalWallet copyWith({
    int? balance,
    int? totalEarned,
    int? totalSpent,
    List<String>? claimedKeys,
    List<StarlightCrystalEntry>? history,
  }) {
    return StarlightCrystalWallet(
      balance: balance ?? this.balance,
      totalEarned: totalEarned ?? this.totalEarned,
      totalSpent: totalSpent ?? this.totalSpent,
      claimedKeys: claimedKeys ?? this.claimedKeys,
      history: history ?? this.history,
    );
  }

  List<StarlightCrystalEntry> _withEntry(StarlightCrystalEntry e) {
    final next = [e, ...history];
    return next.length > maxHistory ? next.sublist(0, maxHistory) : next;
  }

  /// 별빛 결정을 받는다. [dedupeKey]가 이미 있으면 그대로 돌려준다(두 번 주지 않음).
  StarlightCrystalWallet earn(
    int amount, {
    required String reason,
    String? dedupeKey,
    DateTime? now,
  }) {
    if (amount <= 0) return this;
    if (dedupeKey != null && hasClaimed(dedupeKey)) return this;
    final keys = dedupeKey == null ? claimedKeys : [...claimedKeys, dedupeKey];
    return copyWith(
      balance: balance + amount,
      totalEarned: totalEarned + amount,
      claimedKeys: keys.length > maxClaimedKeys ? keys.sublist(keys.length - maxClaimedKeys) : keys,
      history: _withEntry(
        StarlightCrystalEntry(
          delta: amount,
          reason: reason,
          at: now ?? DateTime.now(),
          contentId: dedupeKey ?? '',
        ),
      ),
    );
  }

  /// 별빛 결정을 쓴다. 모자라면 null.
  StarlightCrystalWallet? spend(
    int amount, {
    required String reason,
    String contentId = '',
    DateTime? now,
  }) {
    if (amount < 0) return null;
    if (amount == 0) return this;
    if (balance < amount) return null;
    return copyWith(
      balance: balance - amount,
      totalSpent: totalSpent + amount,
      history: _withEntry(
        StarlightCrystalEntry(
          delta: -amount,
          reason: reason,
          at: now ?? DateTime.now(),
          contentId: contentId,
        ),
      ),
    );
  }

  Map<String, Object?> toMap() => {
        'balance': balance,
        'earned': totalEarned,
        'spent': totalSpent,
        'claimed': claimedKeys,
        'history': [for (final e in history) e.toMap()],
      };

  static StarlightCrystalWallet fromMap(Object? raw) {
    if (raw is! Map) return const StarlightCrystalWallet();
    int n(String k) => (raw[k] is num) ? (raw[k] as num).toInt() : 0;
    return StarlightCrystalWallet(
      balance: n('balance').clamp(0, 1 << 30),
      totalEarned: n('earned'),
      totalSpent: n('spent'),
      claimedKeys: [
        if (raw['claimed'] is List)
          for (final k in raw['claimed'] as List)
            if (k is String) k,
      ],
      history: [
        if (raw['history'] is List)
          for (final e in raw['history'] as List) ?StarlightCrystalEntry.fromMap(e),
      ],
    );
  }
}

class StarlightCrystalRepository {
  StarlightCrystalRepository(this._prefs);

  final SharedPreferences _prefs;

  StarlightCrystalWallet load() {
    final raw = _prefs.getString(StorageKeys.starlightCrystalWalletV1);
    if (raw == null || raw.isEmpty) return const StarlightCrystalWallet();
    try {
      return StarlightCrystalWallet.fromMap(jsonDecode(raw));
    } on FormatException {
      return const StarlightCrystalWallet();
    }
  }

  Future<void> save(StarlightCrystalWallet wallet) =>
      _prefs.setString(StorageKeys.starlightCrystalWalletV1, jsonEncode(wallet.toMap()));
}

final starlightCrystalRepositoryProvider = Provider<StarlightCrystalRepository>((ref) {
  return StarlightCrystalRepository(ref.watch(sharedPreferencesProvider));
});

/// 화면에서 쓰는 별빛 결정 상태.
///
/// ```dart
/// final ok = await ref.read(starlightCrystalControllerProvider.notifier)
///     .spend(1, reason: 'lounge_block_upgrade', contentId: 'combo_boost:4');
/// ```
class StarlightCrystalController extends Notifier<StarlightCrystalWallet> {
  @override
  StarlightCrystalWallet build() => ref.watch(starlightCrystalRepositoryProvider).load();

  Future<void> _persist(StarlightCrystalWallet next) async {
    if (identical(next, state)) return;
    state = next;
    await ref.read(starlightCrystalRepositoryProvider).save(next);
  }

  int get balance => state.balance;

  bool get adminFree => ref.read(horongOrbAdminBypassProvider);

  /// 개발자 계정이면 별빛 결정이 없어도 쓸 수 있다.
  bool canSpend(int amount) => amount >= 0 && (adminFree || state.canSpend(amount));

  /// 받았으면 true. 같은 [dedupeKey]로 이미 받았으면 false.
  Future<bool> earn(int amount, {required String reason, String? dedupeKey}) async {
    final next = state.earn(amount, reason: reason, dedupeKey: dedupeKey);
    if (identical(next, state)) return false;
    await _persist(next);
    return true;
  }

  /// 썼으면 true. 모자라면 false(지갑은 그대로).
  /// 개발자 계정이면 별빛 결정을 쓰지 않고 true를 돌려준다.
  Future<bool> spend(int amount, {required String reason, String contentId = ''}) async {
    if (amount < 0) return false;
    if (adminFree) return true;
    final next = state.spend(amount, reason: reason, contentId: contentId);
    if (next == null) return false;
    await _persist(next);
    return true;
  }

  /// 소단원 심화 [level]을 통과했을 때 보상을 준다. 받은 개수(이미 받았거나 보상이 없으면 0).
  Future<int> claimAdvancedClear({required String stageId, required int level}) async {
    final amount = StarlightCrystalRewards.forAdvancedLevel(level);
    if (amount <= 0) return 0;
    final ok = await earn(
      amount,
      reason: StarlightCrystalRewards.advancedReason,
      dedupeKey: StarlightCrystalRewards.advancedDedupeKey(level, stageId),
    );
    return ok ? amount : 0;
  }

  /// 대단원 평가 난이도 [difficultyId] 첫 통과 보상. 받은 개수(이미 받았거나 하 난이도면 0).
  Future<int> claimUnitExamClear({required String treeId, required String difficultyId}) async {
    final amount = StarlightCrystalRewards.forUnitExam(difficultyId);
    if (amount <= 0) return 0;
    final ok = await earn(
      amount,
      reason: StarlightCrystalRewards.unitExamReason,
      dedupeKey: StarlightCrystalRewards.unitExamDedupeKey(difficultyId, treeId),
    );
    return ok ? amount : 0;
  }
}

final starlightCrystalControllerProvider =
    NotifierProvider<StarlightCrystalController, StarlightCrystalWallet>(
  StarlightCrystalController.new,
);
