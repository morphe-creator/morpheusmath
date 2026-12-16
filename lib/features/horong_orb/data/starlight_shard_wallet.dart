/// 별빛 파편 지갑(공용 강화 재료).
///
/// 재화 역할(2026-12-03 확정):
/// - **호롱의 구슬**([HorongOrbWallet]): 블록게임·시뮬레이션 등 **플레이 입장 전용**.
/// - **별빛 파편**(이 파일): 각 과목 **기본 문제를 풀고 나면 랜덤으로 획득**하고,
///   블록게임 「능력치 강화」와 시뮬레이션 게임 강화에 **공용**으로 쓴다.
///   **더 좋은 등급**을 받을수록 잘 나온다([StarlightShardRewards]).
/// - **별빛 결정**([StarlightCrystalWallet]): 심화 Lv 3~4 상위 단계 돌파용(그대로 유지).
///
/// 저장 키: [StorageKeys.starlightShardWalletV1] 하나(JSON). 구슬·별빛 결정·진도·별 키와 겹치지 않는다.
///
/// 다른 기능에서 쓰는 법:
/// ```dart
/// // 기본 문제 한 세트를 끝냈을 때(등급 S~F로 드롭 확률이 달라진다). 받은 개수를 돌려준다.
/// final got = await ref.read(starlightShardControllerProvider.notifier)
///     .claimDropForScore(correct: 9, total: 10, dedupeKey: 'math::초5-혼합-01::2026-12-03');
/// // 시뮬레이션 강화 등에서 쓰기
/// final ok = await ref.read(starlightShardControllerProvider.notifier)
///     .spend(3, reason: 'sim_upgrade', contentId: 'sail_speed:2');
/// // 잔액 읽기
/// final shards = ref.watch(starlightShardControllerProvider).balance;
/// ```
library;

import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_letter_grade.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';

/// 별빛 파편을 받는 기준. 값만 바꾸면 앱 전체 드롭이 바뀐다.
abstract final class StarlightShardRewards {
  /// 기본 문제 드롭의 기록 사유.
  static const String dropReason = 'basic_problem_drop';

  /// 등급(`S` `A` `B` `C` `D` `F`)별 드롭 확률. 좋은 등급일수록 높다.
  static const Map<String, double> dropChance = {
    'S': 0.85,
    'A': 0.60,
    'B': 0.35,
    'C': 0.15,
    'D': 0.05,
    'F': 0.0,
  };

  /// 드롭이 났을 때 1개 대신 2개가 나올 확률(좋은 등급일수록 높다).
  static const Map<String, double> doubleChance = {
    'S': 0.40,
    'A': 0.25,
    'B': 0.10,
    'C': 0.0,
    'D': 0.0,
    'F': 0.0,
  };

  static const int maxPerDrop = 2;

  /// 알 수 없는 등급 글자는 0%로 본다. 소문자·공백은 허용.
  static String _norm(String grade) => grade.trim().toUpperCase();

  /// [grade]의 드롭 확률(0~1).
  static double chanceOf(String grade) => dropChance[_norm(grade)] ?? 0.0;

  /// 드롭 났을 때 2개가 될 확률(0~1).
  static double doubleChanceOf(String grade) =>
      doubleChance[_norm(grade)] ?? 0.0;

  /// 한 번 굴려서 받을 개수(0 · 1 · 2).
  static int roll(String grade, Random random) {
    if (random.nextDouble() >= chanceOf(grade)) return 0;
    return random.nextDouble() < doubleChanceOf(grade) ? 2 : 1;
  }

  /// 정답 수로 등급을 구한다(역사·사회 학습소와 같은 규칙: 오답 0 = S, 1 = A, …).
  static String gradeOfScore({required int correct, required int total}) =>
      LessonLetterGrade.fromScore(correct: correct, total: total);

  /// 화면에 보여 줄 확률 문구. 예: `S 85% · A 60% · B 35% · C 15%`.
  static String chanceSummary() => [
    'S',
    'A',
    'B',
    'C',
  ].map((g) => '$g ${(chanceOf(g) * 100).round()}%').join(' · ');
}

/// 별빛 파편을 쓰는 곳. 블록게임 능력치 강화·시뮬레이션 강화가 같은 지갑을 쓴다.
abstract final class StarlightShardCosts {
  /// 별빛 파편이 모자랄 때 보여 줄 안내.
  static const String shortHint = '기본 문제를 풀면 별빛 파편이 나와요. 높은 등급일수록 더 잘 나와요';
}

/// 지갑에 남기는 최근 기록 한 줄.
class StarlightShardEntry {
  const StarlightShardEntry({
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

  static StarlightShardEntry? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final d = raw['d'];
    final r = raw['r'];
    final at = raw['at'];
    if (d is! num || r is! String || at is! num) return null;
    return StarlightShardEntry(
      delta: d.toInt(),
      reason: r,
      at: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
      contentId: raw['c'] is String ? raw['c'] as String : '',
    );
  }
}

class StarlightShardWallet {
  const StarlightShardWallet({
    this.balance = 0,
    this.totalEarned = 0,
    this.totalSpent = 0,
    this.claimedKeys = const [],
    this.history = const [],
  });

  /// 지금 쓸 수 있는 별빛 파편.
  final int balance;
  final int totalEarned;
  final int totalSpent;

  /// 같은 문제 세트에서 두 번 드롭하지 않으려고 남기는 키.
  final List<String> claimedKeys;

  /// 최근 기록(최신이 앞, [maxHistory]개).
  final List<StarlightShardEntry> history;

  static const int maxClaimedKeys = 1000;
  static const int maxHistory = 40;

  bool hasClaimed(String key) => claimedKeys.contains(key);

  bool canSpend(int amount) => amount >= 0 && balance >= amount;

  StarlightShardWallet copyWith({
    int? balance,
    int? totalEarned,
    int? totalSpent,
    List<String>? claimedKeys,
    List<StarlightShardEntry>? history,
  }) {
    return StarlightShardWallet(
      balance: balance ?? this.balance,
      totalEarned: totalEarned ?? this.totalEarned,
      totalSpent: totalSpent ?? this.totalSpent,
      claimedKeys: claimedKeys ?? this.claimedKeys,
      history: history ?? this.history,
    );
  }

  List<StarlightShardEntry> _withEntry(StarlightShardEntry e) {
    final next = [e, ...history];
    return next.length > maxHistory ? next.sublist(0, maxHistory) : next;
  }

  /// 별빛 파편을 받는다. [dedupeKey]가 이미 있으면 그대로 돌려준다(두 번 주지 않음).
  StarlightShardWallet earn(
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
      claimedKeys: [
        ...keys.where((key) => key.startsWith('referral-v1:')),
        ...keys
            .where((key) => !key.startsWith('referral-v1:'))
            .toList()
            .reversed
            .take(maxClaimedKeys)
            .toList()
            .reversed,
      ],
      history: _withEntry(
        StarlightShardEntry(
          delta: amount,
          reason: reason,
          at: now ?? DateTime.now(),
          contentId: dedupeKey ?? '',
        ),
      ),
    );
  }

  /// 별빛 파편을 쓴다. 모자라면 null.
  StarlightShardWallet? spend(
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
        StarlightShardEntry(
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

  static StarlightShardWallet fromMap(Object? raw) {
    if (raw is! Map) return const StarlightShardWallet();
    int n(String k) => (raw[k] is num) ? (raw[k] as num).toInt() : 0;
    return StarlightShardWallet(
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
          for (final e in raw['history'] as List)
            ?StarlightShardEntry.fromMap(e),
      ],
    );
  }
}

class StarlightShardRepository {
  StarlightShardRepository(this._prefs);

  final SharedPreferences _prefs;

  StarlightShardWallet load() {
    final raw = _prefs.getString(StorageKeys.starlightShardWalletV1);
    if (raw == null || raw.isEmpty) return const StarlightShardWallet();
    try {
      return StarlightShardWallet.fromMap(jsonDecode(raw));
    } on FormatException {
      return const StarlightShardWallet();
    }
  }

  Future<void> save(StarlightShardWallet wallet) async {
    if (!await _prefs.setString(
      StorageKeys.starlightShardWalletV1,
      jsonEncode(wallet.toMap()),
    )) {
      throw StateError('Wallet save failed.');
    }
  }
}

final starlightShardRepositoryProvider = Provider<StarlightShardRepository>((
  ref,
) {
  return StarlightShardRepository(ref.watch(sharedPreferencesProvider));
});

/// 드롭 굴림에 쓰는 난수. 테스트에서는 이 Provider를 덮어쓰면 된다.
final starlightShardRandomProvider = Provider<Random>((ref) => Random());

/// 화면·게임에서 쓰는 별빛 파편 상태.
class StarlightShardController extends Notifier<StarlightShardWallet> {
  @override
  StarlightShardWallet build() =>
      ref.watch(starlightShardRepositoryProvider).load();

  Future<void> _persist(StarlightShardWallet next) async {
    if (identical(next, state)) return;
    state = next;
    await ref.read(starlightShardRepositoryProvider).save(next);
  }

  int get balance => state.balance;

  bool get adminFree => ref.read(horongOrbAdminBypassProvider);

  /// 개발자 계정이면 별빛 파편이 없어도 쓸 수 있다.
  bool canSpend(int amount) =>
      amount >= 0 && (adminFree || state.canSpend(amount));

  Future<void> creditReferral(int amount, String receipt) async {
    final next = state.earn(
      amount,
      reason: 'referral',
      dedupeKey: 'referral-v1:$receipt',
    );
    // Retrying after a local save failure must persist even if state has the receipt.
    if (!identical(next, state)) state = next;
    await ref.read(starlightShardRepositoryProvider).save(state);
  }

  /// 받았으면 true. 같은 [dedupeKey]로 이미 받았으면 false.
  Future<bool> earn(
    int amount, {
    required String reason,
    String? dedupeKey,
  }) async {
    final next = state.earn(amount, reason: reason, dedupeKey: dedupeKey);
    if (identical(next, state)) return false;
    await _persist(next);
    return true;
  }

  /// 썼으면 true. 모자라면 false(지갑은 그대로). 개발자 계정이면 쓰지 않고 true.
  Future<bool> spend(
    int amount, {
    required String reason,
    String contentId = '',
  }) async {
    if (amount < 0) return false;
    if (adminFree) return true;
    final next = state.spend(amount, reason: reason, contentId: contentId);
    if (next == null) return false;
    await _persist(next);
    return true;
  }

  /// 기본 문제 한 세트를 끝냈을 때 부르는 드롭. 받은 개수(0 · 1 · 2)를 돌려준다.
  ///
  /// - [grade]: 결과 등급 글자(`S`~`F`). 좋을수록 확률이 높다([StarlightShardRewards.dropChance]).
  /// - [dedupeKey]: 같은 세트에서 두 번 굴리지 않게 하는 키(없으면 매번 굴림).
  /// - [contentGrade]: 콘텐츠 학년 번호. 내 학년보다 낮으면 보상이 없다(구슬·별빛 결정과 같은 규칙).
  Future<int> claimDrop({
    required String grade,
    String reason = StarlightShardRewards.dropReason,
    String? dedupeKey,
    int? contentGrade,
    Random? random,
  }) async {
    if (dedupeKey != null && state.hasClaimed(dedupeKey)) return 0;
    if (contentGrade != null &&
        !GradeRewardPolicy.eligible(
          ref.read(sharedPreferencesProvider),
          contentGrade,
        )) {
      return 0;
    }
    final amount = StarlightShardRewards.roll(
      grade,
      random ?? ref.read(starlightShardRandomProvider),
    );
    if (amount <= 0) return 0;
    final ok = await earn(amount, reason: reason, dedupeKey: dedupeKey);
    return ok ? amount : 0;
  }

  /// [claimDrop]과 같지만 맞은 문항 수로 등급을 직접 구한다.
  Future<int> claimDropForScore({
    required int correct,
    required int total,
    String reason = StarlightShardRewards.dropReason,
    String? dedupeKey,
    int? contentGrade,
    Random? random,
  }) {
    return claimDrop(
      grade: StarlightShardRewards.gradeOfScore(correct: correct, total: total),
      reason: reason,
      dedupeKey: dedupeKey,
      contentGrade: contentGrade,
      random: random,
    );
  }
}

final starlightShardControllerProvider =
    NotifierProvider<StarlightShardController, StarlightShardWallet>(
      StarlightShardController.new,
    );
