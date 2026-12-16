/// 호롱의 구슬 지갑(공용).
///
/// - 오늘의 미션(매일학습하기·오답복습하기)을 끝내면 구슬을 받는다.
/// - 4층 호롱이 이야기(배경이 바뀌는 장면마다 1개)·휴게실 블록깨기(한 판 1개, 강화)에서 쓴다.
/// - 예전 미션함의 「기억의 구슬」 개수([HorongDailyMissionBox.orbCount])는 지우지 않고,
///   늘어난 만큼만 이 지갑으로 한 번씩 옮긴다([HorongOrbWallet.syncLegacy]).
///
/// 저장 키: [StorageKeys.horongOrbWallet] 하나(JSON). 기존 진도·별·스테이지 키는 건드리지 않는다.
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

/// 구슬을 받는 기준. 값만 바꾸면 앱 전체 보상이 바뀐다.
abstract final class HorongOrbRewards {
  /// 오늘의 매일학습하기 3회를 모두 끝냈을 때.
  static const int dailyStudyComplete = 2;

  /// 오늘의 오답복습하기를 끝냈을 때.
  static const int wrongReviewComplete = 1;

  /// 영어 단어 테스트에서 S등급을 처음 받았을 때(단어장 하나당 한 번).
  static const int wordSGrade = 1;

  /// 영어 단어 S등급 보상의 기록 사유.
  static const String wordSGradeReason = 'word_s_grade';

  /// 매점에서 광고 1회 시청 시.
  static const int shopAdWatch = 1;

  /// 매점 광고 보상의 기록 사유.
  static const String shopAdWatchReason = 'shop_ad_orb';

  /// 예전 미션함(기억의 구슬)에서 옮겨 온 구슬.
  static const String legacyReason = 'legacy_memory_orb';
}

/// 구슬을 쓰는 곳. 2단계(이야기)·3단계(휴게실)가 같은 값을 쓴다.
abstract final class HorongOrbCosts {
  /// 호롱이 이야기에서 배경 그림이 바뀌는 장면 하나를 열 때.
  static const int storyScene = 1;

  /// 4층 휴게실 블록깨기 한 판.
  static const int loungePlay = 1;
}

/// 개발자(관리자) Google 계정은 호롱의 구슬 없이 이야기·휴게실에 들어갈 수 있다.
/// 판별은 앱의 기존 규칙([AdminConfig.isAdminFromPrefs])과 같다.
/// 테스트에서는 이 Provider만 덮어쓰면 된다.
final horongOrbAdminBypassProvider = Provider<bool>((ref) {
  return AdminConfig.isAdminFromPrefs(ref.watch(sharedPreferencesProvider));
});

/// 지갑에 남기는 최근 기록 한 줄.
class HorongOrbEntry {
  const HorongOrbEntry({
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

  static HorongOrbEntry? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final d = raw['d'];
    final r = raw['r'];
    final at = raw['at'];
    if (d is! num || r is! String || at is! num) return null;
    return HorongOrbEntry(
      delta: d.toInt(),
      reason: r,
      at: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
      contentId: raw['c'] is String ? raw['c'] as String : '',
    );
  }
}

class HorongOrbWallet {
  const HorongOrbWallet({
    this.balance = 0,
    this.totalEarned = 0,
    this.totalSpent = 0,
    this.legacyImported = 0,
    this.claimedKeys = const [],
    this.history = const [],
  });

  /// 지금 쓸 수 있는 구슬.
  final int balance;
  final int totalEarned;
  final int totalSpent;

  /// 예전 기억의 구슬 중 이미 옮긴 개수.
  final int legacyImported;

  /// 같은 보상을 두 번 주지 않으려고 남기는 키(최근 [maxClaimedKeys]개).
  final List<String> claimedKeys;

  /// 최근 기록(최신이 앞, [maxHistory]개).
  final List<HorongOrbEntry> history;

  static const int maxClaimedKeys = 120;
  static const int maxHistory = 40;

  bool hasClaimed(String key) => claimedKeys.contains(key);

  bool canSpend(int amount) => amount >= 0 && balance >= amount;

  HorongOrbWallet copyWith({
    int? balance,
    int? totalEarned,
    int? totalSpent,
    int? legacyImported,
    List<String>? claimedKeys,
    List<HorongOrbEntry>? history,
  }) {
    return HorongOrbWallet(
      balance: balance ?? this.balance,
      totalEarned: totalEarned ?? this.totalEarned,
      totalSpent: totalSpent ?? this.totalSpent,
      legacyImported: legacyImported ?? this.legacyImported,
      claimedKeys: claimedKeys ?? this.claimedKeys,
      history: history ?? this.history,
    );
  }

  List<HorongOrbEntry> _withEntry(HorongOrbEntry e) {
    final next = [e, ...history];
    return next.length > maxHistory ? next.sublist(0, maxHistory) : next;
  }

  /// 구슬을 받는다. [dedupeKey]가 이미 있으면 그대로 돌려준다(두 번 주지 않음).
  HorongOrbWallet earn(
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
        HorongOrbEntry(
          delta: amount,
          reason: reason,
          at: now ?? DateTime.now(),
          contentId: dedupeKey ?? '',
        ),
      ),
    );
  }

  /// 구슬을 쓴다. 모자라면 null.
  HorongOrbWallet? spend(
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
        HorongOrbEntry(
          delta: -amount,
          reason: reason,
          at: now ?? DateTime.now(),
          contentId: contentId,
        ),
      ),
    );
  }

  /// 예전 기억의 구슬이 늘어난 만큼만 옮긴다. 줄어든 경우는 무시한다.
  HorongOrbWallet syncLegacy(int legacyCount, {DateTime? now}) {
    if (legacyCount <= legacyImported) return this;
    final diff = legacyCount - legacyImported;
    return earn(
      diff,
      reason: HorongOrbRewards.legacyReason,
      now: now,
    ).copyWith(legacyImported: legacyCount);
  }

  Map<String, Object?> toMap() => {
    'balance': balance,
    'earned': totalEarned,
    'spent': totalSpent,
    'legacy': legacyImported,
    'claimed': claimedKeys,
    'history': [for (final e in history) e.toMap()],
  };

  static HorongOrbWallet fromMap(Object? raw) {
    if (raw is! Map) return const HorongOrbWallet();
    int n(String k) => (raw[k] is num) ? (raw[k] as num).toInt() : 0;
    return HorongOrbWallet(
      balance: n('balance').clamp(0, 1 << 30),
      totalEarned: n('earned'),
      totalSpent: n('spent'),
      legacyImported: n('legacy'),
      claimedKeys: [
        if (raw['claimed'] is List)
          for (final k in raw['claimed'] as List)
            if (k is String) k,
      ],
      history: [
        if (raw['history'] is List)
          for (final e in raw['history'] as List) ?HorongOrbEntry.fromMap(e),
      ],
    );
  }
}

class HorongOrbRepository {
  HorongOrbRepository(this._prefs);

  final SharedPreferences _prefs;

  HorongOrbWallet load() {
    final raw = _prefs.getString(StorageKeys.horongOrbWallet);
    if (raw == null || raw.isEmpty) return const HorongOrbWallet();
    try {
      return HorongOrbWallet.fromMap(jsonDecode(raw));
    } on FormatException {
      return const HorongOrbWallet();
    }
  }

  Future<void> save(HorongOrbWallet wallet) async {
    if (!await _prefs.setString(
      StorageKeys.horongOrbWallet,
      jsonEncode(wallet.toMap()),
    )) {
      throw StateError('Wallet save failed.');
    }
  }
}

final horongOrbRepositoryProvider = Provider<HorongOrbRepository>((ref) {
  return HorongOrbRepository(ref.watch(sharedPreferencesProvider));
});

/// 화면에서 쓰는 지갑 상태. 2단계(이야기)·3단계(휴게실)도 이 컨트롤러만 쓰면 된다.
///
/// ```dart
/// final ok = await ref.read(horongOrbControllerProvider.notifier)
///     .spend(HorongOrbCosts.storyScene, reason: 'story_scene', contentId: 'ep1:scene3');
/// ```
class HorongOrbController extends Notifier<HorongOrbWallet> {
  @override
  HorongOrbWallet build() => ref.watch(horongOrbRepositoryProvider).load();

  Future<void> _persist(HorongOrbWallet next) async {
    if (identical(next, state)) return;
    state = next;
    await ref.read(horongOrbRepositoryProvider).save(next);
  }

  int get balance => state.balance;

  /// 개발자 계정이면 구슬이 없어도 쓸 수 있다.
  bool canSpend(int amount) =>
      amount >= 0 &&
      (ref.read(horongOrbAdminBypassProvider) || state.canSpend(amount));

  Future<void> creditReferral(int amount, String receipt) async {
    final next = state.earn(
      amount,
      reason: 'referral',
      dedupeKey: 'referral-v1:$receipt',
    );
    // Retrying after a local save failure must persist even if state has the receipt.
    if (!identical(next, state)) state = next;
    await ref.read(horongOrbRepositoryProvider).save(state);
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

  /// 썼으면 true. 모자라면 false(지갑은 그대로).
  /// 개발자 계정이면 구슬을 쓰지 않고 true를 돌려준다.
  Future<bool> spend(
    int amount, {
    required String reason,
    String contentId = '',
  }) async {
    if (amount < 0) return false;
    if (ref.read(horongOrbAdminBypassProvider)) return true;
    final next = state.spend(amount, reason: reason, contentId: contentId);
    if (next == null) return false;
    await _persist(next);
    return true;
  }

  /// 예전 기억의 구슬이 늘어난 만큼 옮긴다. 옮긴 개수를 돌려준다.
  Future<int> syncLegacyMemoryOrbs(int legacyCount) async {
    final before = state.balance;
    final next = state.syncLegacy(legacyCount);
    await _persist(next);
    return next.balance - before;
  }
}

final horongOrbControllerProvider =
    NotifierProvider<HorongOrbController, HorongOrbWallet>(
      HorongOrbController.new,
    );
