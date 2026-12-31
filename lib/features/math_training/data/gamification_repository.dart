import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/star_ledger_entry.dart';

final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  // 실제 앱(Firebase 준비됨)에서만 로그인 여부로 별 지급을 막는다. 테스트는 그대로 둔다.
  if (FirebaseBootstrap.isReady) {
    GamificationRepository.signedInCheck ??=
        () => FirebaseAuth.instance.currentUser != null;
  }
  return GamificationRepository(ref.watch(sharedPreferencesProvider));
});

/// App-wide gamification: XP, streak, gems, and 3-color stars.
class GamificationRepository {
  GamificationRepository(this._prefs) {
    _migrateStarsToUnifiedPool();
    _migrateToTriColorStars();
    _ensureStarterPackV2();
  }

  final SharedPreferences _prefs;

  static const int ledgerCap = 200;

  /// 기기에서 얻은 별(환급·교환·선물·테스트)을 서버 `claimStudyStars`에 보낼 대기열.
  static const starGrantEventsKey = 'star_grant_events_v1';

  /// 최근 별 사용 eventId 목록. 환급·교환을 어떤 사용에 묶을지 찾는 데 쓴다.
  static const starSpendRecentKey = 'star_spend_recent_v1';

  /// 로그인(서버 동기화 가능) 상태인지. CloudSyncService 가 연결한다.
  /// true 이면 노랑·만능 별 지급(환급·교환·선물·테스트)은 기기에 먼저 더하지 않고
  /// 서버가 확인한 뒤에만 반영한다. 테스트·비로그인은 null/false → 예전처럼 기기에 바로.
  static bool Function()? deferServerGrants;

  /// 로그인 여부. null 이면(테스트·Firebase 미초기화) 제한하지 않는다.
  static bool Function()? signedInCheck;

  /// 게스트(로그인 안 함)면 true. 14세 이상 일반 비로그인 게스트는 기기에서 별을 늘리지 않는다.
  static bool get isGuest => !(signedInCheck?.call() ?? true);

  /// 제한 연령(13세 이하/미응답)으로 보호자 동의 전 로컬 전용 모드인지.
  /// 13세 이하가 아직 로그인하지 않은 동안에는 동의 전후 모두 기기 안 별 적립을 허용한다.
  /// 동의 후라도 아직 로그인하지 않았으면 기기 안 별 적립을 허용한다.
  /// 동의 후 로그인하면 일반 로그인 학생과 같이 서버 대기열을 쓴다.
  static bool get isRestrictedAgeLocalMode {
    if (!FamilyAccessPolicy.hasSelection || !FamilyAccessPolicy.isRestrictedAge) {
      return false;
    }
    final signedIn = signedInCheck?.call() ?? false;
    return !(FamilyAccessPolicy.hasParentalConsent && signedIn);
  }

  /// 별 지급·교환이 차단되는지 (14세 이상 일반 비로그인 게스트만 차단; 13세 이하 로컬 모드는 허용).
  static bool get isStarGrantBlocked => isGuest && !isRestrictedAgeLocalMode;

  /// 사용 대기열 최대 길이. 넘치면 오래된 사용을 색별 합계 하나로 압축한다.
  static const int spendEventCap = 2000;

  void _migrateStarsToUnifiedPool() {
    if (_prefs.getBool(StorageKeys.starsUnifiedMigrated) == true) return;

    if (_prefs.containsKey(StorageKeys.lessonStars)) {
      final lesson = _prefs.getInt(StorageKeys.lessonStars) ?? 0;
      final wallet = _prefs.getInt(StorageKeys.walletStars) ??
          StarEconomy.initialWalletStars;
      _prefs.setInt(
        StorageKeys.walletStars,
        (wallet + lesson).clamp(0, 999999),
      );
      _prefs.remove(StorageKeys.lessonStars);
    }

    _prefs.setBool(StorageKeys.starsUnifiedMigrated, true);
  }

  /// 구 통합 별을 만능(공용 충전)으로 이관. 이후 하늘/노랑은 교환으로 확보.
  void _migrateToTriColorStars() {
    if (_prefs.getBool(StorageKeys.starsTriColorMigrated) == true) return;

    final oldWallet = _prefs.getInt(StorageKeys.walletStars);
    if (oldWallet != null) {
      final existingRed = _prefs.getInt(StorageKeys.redStars) ?? 0;
      _prefs.setInt(
        StorageKeys.redStars,
        (existingRed + oldWallet).clamp(0, 999999),
      );
      _prefs.remove(StorageKeys.walletStars);
    } else if (!_prefs.containsKey(StorageKeys.redStars)) {
      _prefs.setInt(StorageKeys.redStars, StarEconomy.initialRedStars);
    }

    if (!_prefs.containsKey(StorageKeys.blueStars)) {
      _prefs.setInt(StorageKeys.blueStars, StarEconomy.initialBlueStars);
    }
    if (!_prefs.containsKey(StorageKeys.yellowStars)) {
      _prefs.setInt(StorageKeys.yellowStars, StarEconomy.initialYellowStars);
    }

    _prefs.setBool(StorageKeys.starsTriColorMigrated, true);
  }

  /// 예전 시작(하늘 0 · 노랑 0) 계정에 하늘 5 · 노랑 10을 한 번 채운다.
  void _ensureStarterPackV2() {
    if (_prefs.getBool(StorageKeys.starsStarterPackV2) == true) return;
    if (!_prefs.containsKey(StorageKeys.blueStars) ||
        (_prefs.getInt(StorageKeys.blueStars) ?? 0) == 0) {
      _prefs.setInt(StorageKeys.blueStars, StarEconomy.legacyStarterPackBlueStars);
    }
    if (!_prefs.containsKey(StorageKeys.yellowStars) ||
        (_prefs.getInt(StorageKeys.yellowStars) ?? 0) == 0) {
      _prefs.setInt(
        StorageKeys.yellowStars,
        StarEconomy.legacyStarterPackYellowStars,
      );
    }
    _prefs.setBool(StorageKeys.starsStarterPackV2, true);
  }

  // --- XP ---
  int get totalXP => _prefs.getInt(StorageKeys.totalXP) ?? 0;

  Future<void> addXP(int amount) async {
    final current = totalXP;
    await _prefs.setInt(StorageKeys.totalXP, current + amount.clamp(0, 999999));
  }

  // --- Streak ---
  int get currentStreak => _prefs.getInt(StorageKeys.currentStreak) ?? 0;
  int get maxStreak => _prefs.getInt(StorageKeys.maxStreak) ?? 0;

  Future<void> updateStreakOnCompletion() async {
    final today = DateTime.now();
    final lastStr = _prefs.getString(StorageKeys.lastCompletionDate);
    DateTime? last;

    if (lastStr != null) {
      try {
        last = DateTime.parse(lastStr);
      } catch (_) {}
    }

    int newStreak = currentStreak;

    if (last == null) {
      newStreak = 1;
    } else {
      final diff = today.difference(last).inDays;
      if (diff == 1) {
        newStreak = currentStreak + 1;
      } else if (diff > 1) {
        newStreak = 1;
      } else {
        return;
      }
    }

    await _prefs.setInt(StorageKeys.currentStreak, newStreak);
    final currentMax = maxStreak;
    if (newStreak > currentMax) {
      await _prefs.setInt(StorageKeys.maxStreak, newStreak);
    }
    await _prefs.setString(
      StorageKeys.lastCompletionDate,
      '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
    );
  }

  // --- Gems ---
  int get gems => _prefs.getInt(StorageKeys.gems) ?? 0;

  Future<void> addGems(int amount) async {
    final current = gems;
    await _prefs.setInt(StorageKeys.gems, current + amount.clamp(0, 999999));
  }

  Future<bool> spendGems(int amount) async {
    final current = gems;
    if (current < amount) return false;
    await _prefs.setInt(StorageKeys.gems, current - amount);
    return true;
  }

  // --- 3색 별 ---
  int get redStars =>
      _prefs.getInt(StorageKeys.redStars) ?? StarEconomy.initialRedStars;
  int get blueStars =>
      _prefs.getInt(StorageKeys.blueStars) ?? StarEconomy.initialBlueStars;
  int get yellowStars =>
      _prefs.getInt(StorageKeys.yellowStars) ?? StarEconomy.initialYellowStars;

  int get duelTickets =>
      _prefs.getInt(StorageKeys.duelTickets) ?? StarEconomy.initialDuelTickets;

  Future<bool> spendDuelTicket({int amount = StarEconomy.duelReadyTicketCost}) async {
    final current = duelTickets;
    if (current < amount) return false;
    await _prefs.setInt(StorageKeys.duelTickets, current - amount);
    return true;
  }

  Future<void> addDuelTickets(int amount) async {
    await _prefs.setInt(
      StorageKeys.duelTickets,
      (duelTickets + amount).clamp(0, 999999),
    );
  }

  int starsOf(StarKind kind) => switch (kind) {
        StarKind.red => redStars,
        StarKind.blue => blueStars,
        StarKind.yellow => yellowStars,
      };

  /// 레거시: 공용 충전(만능 별) 잔액.
  int get walletStars => redStars;
  int get lessonStars => blueStars;

  Future<void> addStars(
    StarKind kind,
    int amount, {
    StarLedgerCategory category = StarLedgerCategory.other,
    String? labelKo,
    String? contentId,
    bool recordLedger = true,
    String? serverReason,
  }) async {
    if (amount <= 0) return;
    // 14세 이상 일반 비로그인 게스트는 별을 지급하지 않는다. 13세 이하 동의 전 로컬 모드는 기기 내 별 적립을 허용한다.
    if (isStarGrantBlocked) return;
    final key = switch (kind) {
      StarKind.red => StorageKeys.redStars,
      StarKind.blue => StorageKeys.blueStars,
      StarKind.yellow => StorageKeys.yellowStars,
    };
    // 서버가 확인해야 하는 지급은 대기열에 남긴다. 광고·로비·IAP 는 이미 서버가 준 것이라 제외.
    final reason = serverReason ??
        switch (category) {
          StarLedgerCategory.refund => 'refund',
          StarLedgerCategory.exchangeBlue => 'exchange',
          StarLedgerCategory.exchangeYellow => 'exchange',
          _ => null,
        };
    final localOnlyRestricted = isRestrictedAgeLocalMode;
    // 노랑·만능은 기기에서 늘리지 않는다(오프라인 증가 금지). 서버 확인 뒤 잔액을 받는다.
    // 단, 13세 이하 동의 전 로컬 전용 모드에서는 서버 대기열 없이 기기 내 잔액만 반영한다.
    final deferred = !localOnlyRestricted &&
        reason != null &&
        kind != StarKind.blue &&
        (deferServerGrants?.call() ?? false);
    if (!deferred) {
      final current = starsOf(kind);
      await _prefs.setInt(key, (current + amount).clamp(0, 999999));
    }
    if (!localOnlyRestricted && reason != null) {
      await _enqueueGrantEvent(
        reason: reason,
        kind: kind,
        amount: amount,
        category: category,
        contentId: contentId,
        deferred: deferred,
      );
    }
    if (recordLedger) {
      await _appendLedger(
        StarLedgerEntry(
          at: DateTime.now(),
          kind: kind,
          delta: amount,
          category: category,
          labelKo: deferred
              ? '${labelKo ?? category.labelKo} (서버 확인 후 반영)'
              : labelKo ?? category.labelKo,
          contentId: contentId,
        ),
      );
    }
  }

  /// 인앱 결제 지급. 로그아웃(게스트) 상태에서도 기기 잔액에 더하고, 서버 지급 대기열에는 넣지 않는다.
  Future<void> addPurchasedStars(
    int amount, {
    String? labelKo,
  }) async {
    if (amount <= 0) return;
    final current = redStars;
    await _prefs.setInt(
      StorageKeys.redStars,
      (current + amount).clamp(0, 999999),
    );
    await _appendLedger(
      StarLedgerEntry(
        at: DateTime.now(),
        kind: StarKind.red,
        delta: amount,
        category: StarLedgerCategory.iap,
        labelKo: labelKo ?? '별 충전',
      ),
    );
  }

  /// 서버가 확인한 보류 지급을, 서버에 그 색 잔액이 아직 없을 때만 기기에 더한다.
  /// (서버 잔액이 있으면 동기화가 서버 값을 그대로 받는다.)
  Future<void> applyConfirmedDeferredGrant(StarKind kind, int amount) async {
    if (amount <= 0) return;
    final key = switch (kind) {
      StarKind.red => StorageKeys.redStars,
      StarKind.blue => StorageKeys.blueStars,
      StarKind.yellow => StorageKeys.yellowStars,
    };
    await _prefs.setInt(key, (starsOf(kind) + amount).clamp(0, 999999));
  }

  /// 클라우드 병합 등 — 절대값으로 3색 별 설정.
  /// 원장에는 기록하지 않음 (노이즈 방지).
  Future<void> setStarsAbsolute({
    required int red,
    required int blue,
    required int yellow,
  }) async {
    await _prefs.setInt(StorageKeys.redStars, red.clamp(0, 999999));
    await _prefs.setInt(StorageKeys.blueStars, blue.clamp(0, 999999));
    await _prefs.setInt(StorageKeys.yellowStars, yellow.clamp(0, 999999));
  }

  /// 서버 잔액을 기기에 맞춘다. 아직 서버에 보내지 않은 사용·지급이 있으면 덮지 않는다
  /// (덮으면 쓴 별이 되살아나 같은 별을 두 번 쓸 수 있다). 적용했으면 true.
  /// null 인 색은 기기 값을 유지한다.
  Future<bool> applyServerBalances({int? red, int? blue, int? yellow}) async {
    if (pendingStarSyncEvents().isNotEmpty) return false;
    await setStarsAbsolute(
      red: red ?? redStars,
      blue: blue ?? blueStars,
      yellow: yellow ?? yellowStars,
    );
    return true;
  }

  /// 서버 users/{uid}.progress 맵(redStars·blueStars·yellowStars)을 그대로 적용한다.
  /// 오프라인 플레이에서는 별이 늘 수 없으므로, 대기열이 비어 있으면 기기 값이
  /// 서버보다 크더라도 서버 값으로 강제로 맞춘다. 숫자가 아닌 색은 기기 값 유지.
  Future<bool> applyServerProgressMap(Object? progress) {
    int? pick(String key) {
      if (progress is! Map) return null;
      final v = progress[key];
      return v is num ? v.toInt().clamp(0, 1 << 30) : null;
    }

    return applyServerBalances(
      red: pick('redStars'),
      blue: pick('blueStars'),
      yellow: pick('yellowStars'),
    );
  }

  Future<bool> spendStars(
    StarKind kind,
    int amount, {
    StarLedgerCategory category = StarLedgerCategory.other,
    String? labelKo,
    String? contentId,
    bool recordLedger = true,
  }) async {
    if (amount <= 0) return true;
    final current = starsOf(kind);
    if (current < amount) return false;
    final key = switch (kind) {
      StarKind.red => StorageKeys.redStars,
      StarKind.blue => StorageKeys.blueStars,
      StarKind.yellow => StorageKeys.yellowStars,
    };
    // 사용 기록(대기열)을 잔액보다 먼저 저장한다. 그 사이에 앱이 꺼져도
    // 서버에는 사용이 남아(서버 쪽으로 보수적) 별이 되살아나지 않는다.
    if (recordLedger) {
      await _appendLedger(
        StarLedgerEntry(
          at: DateTime.now(),
          kind: kind,
          delta: -amount,
          category: category,
          labelKo: labelKo ?? category.labelKo,
          contentId: contentId,
        ),
        balanceAfter: current - amount,
      );
    }
    await _prefs.setInt(key, current - amount);
    return true;
  }

  /// 아직 서버에 처리되지 않은 별 사용 이벤트.
  List<Map<String, dynamic>> pendingStarSpendEvents() {
    final raw = _prefs.getString(StorageKeys.starSpendEventsV1);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> markStarSpendEventsUploaded(Set<String> eventIds) async {
    if (eventIds.isEmpty) return;
    final remain = pendingStarSpendEvents()
        .where((e) => !eventIds.contains(e['eventId']?.toString()))
        .toList();
    if (remain.isEmpty) {
      await _prefs.remove(StorageKeys.starSpendEventsV1);
    } else {
      await _prefs.setString(StorageKeys.starSpendEventsV1, jsonEncode(remain));
    }
  }

  /// 아직 서버에 보내지 않은 별 지급 이벤트.
  List<Map<String, dynamic>> pendingStarGrantEvents() =>
      _readEventList(starGrantEventsKey);

  Future<void> markStarGrantEventsUploaded(Set<String> eventIds) async {
    if (eventIds.isEmpty) return;
    final remain = pendingStarGrantEvents()
        .where((e) => !eventIds.contains(e['eventId']?.toString()))
        .toList();
    if (remain.isEmpty) {
      await _prefs.remove(starGrantEventsKey);
    } else {
      await _prefs.setString(starGrantEventsKey, jsonEncode(remain));
    }
  }

  /// 사용·지급 대기열을 시간순으로 합친 것. 'type' 은 'spend' 또는 'grant'.
  List<Map<String, dynamic>> pendingStarSyncEvents() {
    final all = <Map<String, dynamic>>[
      for (final e in pendingStarSpendEvents()) {...e, 'type': 'spend'},
      for (final e in pendingStarGrantEvents()) {...e, 'type': 'grant'},
    ];
    all.sort((a, b) {
      final c = (a['at']?.toString() ?? '').compareTo(b['at']?.toString() ?? '');
      if (c != 0) return c;
      // 같은 시각이면 사용을 먼저 보낸다(환급이 사용 기록을 찾을 수 있게).
      return (a['type'] == 'spend' ? 0 : 1).compareTo(b['type'] == 'spend' ? 0 : 1);
    });
    return all;
  }

  List<Map<String, dynamic>> _readEventList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _enqueueGrantEvent({
    required String reason,
    required StarKind kind,
    required int amount,
    required StarLedgerCategory category,
    String? contentId,
    bool deferred = false,
  }) async {
    final now = DateTime.now();
    String? spendEventId;
    if (reason == 'refund' || reason == 'exchange') {
      final recent = _readEventList(starSpendRecentKey).toList();
      for (var i = recent.length - 1; i >= 0; i--) {
        final s = recent[i];
        if (s['linked'] == true) continue;
        final sAmount = s['amount'] is num ? (s['amount'] as num).toInt() : 0;
        final bool match;
        if (reason == 'refund') {
          match = s['kind'] == kind.name && sAmount >= amount;
        } else {
          final cat = kind == StarKind.blue ? 'exchange_blue' : 'exchange_yellow';
          final rate = kind == StarKind.blue
              ? StarEconomy.redToBlueRate
              : StarEconomy.redToYellowRate;
          match = s['kind'] == 'red' && s['category'] == cat && sAmount * rate == amount;
        }
        if (match) {
          spendEventId = s['eventId']?.toString();
          recent[i] = {...s, 'linked': true};
          await _prefs.setString(starSpendRecentKey, jsonEncode(recent));
          break;
        }
      }
    }
    final events = pendingStarGrantEvents().toList();
    events.add({
      'eventId': 'grant_${now.microsecondsSinceEpoch}_${events.length}',
      'reason': reason,
      'kind': kind.name,
      'amount': amount,
      'category': category.storageKey,
      'spendEventId': ?spendEventId,
      'contentId': ?contentId,
      if (deferred) 'deferred': true,
      'at': now.toIso8601String(),
    });
    final trimmed = events.length > 2000 ? events.sublist(events.length - 2000) : events;
    await _prefs.setString(starGrantEventsKey, jsonEncode(trimmed));
  }

  /// 레거시 호환 → 만능 별 지급 (IAP·테스트).
  Future<void> addWalletStars(int amount) => addStars(
        StarKind.red,
        amount,
        category: StarLedgerCategory.other,
        labelKo: '만능 별 지급',
      );

  /// 레거시 호환 → 노랑 별 소모 (기존 API 경로가 이 메서드 사용).
  /// 새 코드는 [spendStars]를 쓰세요.
  Future<bool> spendWalletStars(int amount) => spendStars(
        StarKind.yellow,
        amount,
        category: StarLedgerCategory.other,
      );

  /// 만능 → 하늘: 만능 [redAmount]개 소모, 하늘 redAmount×3 지급.
  Future<bool> exchangeRedToBlue(int redAmount) async {
    if (redAmount <= 0) return false;
    // 14세 이상 일반 비로그인 게스트는 교환할 수 없다. 13세 이하 동의 전 로컬 모드는 기기 내 교환을 허용한다.
    if (isStarGrantBlocked) return false;
    if (redStars < redAmount) return false;
    final yieldBlue = redAmount * StarEconomy.redToBlueRate;
    final ok = await spendStars(
      StarKind.red,
      redAmount,
      category: StarLedgerCategory.exchangeBlue,
      labelKo: '만능 $redAmount → 하늘 $yieldBlue',
      recordLedger: true,
    );
    if (!ok) return false;
    await addStars(
      StarKind.blue,
      yieldBlue,
      category: StarLedgerCategory.exchangeBlue,
      labelKo: '만능 $redAmount → 하늘 $yieldBlue',
      recordLedger: true,
    );
    return true;
  }

  /// 만능 → 노랑: 1:1
  Future<bool> exchangeRedToYellow(int redAmount) async {
    if (redAmount <= 0) return false;
    // 14세 이상 일반 비로그인 게스트는 교환할 수 없다. 13세 이하 동의 전 로컬 모드는 기기 내 교환을 허용한다.
    if (isStarGrantBlocked) return false;
    if (redStars < redAmount) return false;
    final yieldYellow = redAmount * StarEconomy.redToYellowRate;
    final ok = await spendStars(
      StarKind.red,
      redAmount,
      category: StarLedgerCategory.exchangeYellow,
      labelKo: '만능 $redAmount → 노랑 $yieldYellow',
    );
    if (!ok) return false;
    await addStars(
      StarKind.yellow,
      yieldYellow,
      category: StarLedgerCategory.exchangeYellow,
      labelKo: '만능 $redAmount → 노랑 $yieldYellow',
    );
    return true;
  }

  // 연산: 하늘 별
  Future<void> loseStar() async {
    await spendStars(
      StarKind.blue,
      StarEconomy.lessonAttemptCost,
      category: StarLedgerCategory.mathLesson,
      labelKo: '연산 레슨 도전',
    );
  }

  Future<void> gainStar() async {
    await addStars(
      StarKind.blue,
      StarEconomy.lessonAttemptCost,
      category: StarLedgerCategory.refund,
      labelKo: '연산 레슨 A/S 환급',
    );
  }

  Future<void> refillStars() async {
    await addStars(
      StarKind.red,
      StarEconomy.initialRedStars,
      category: StarLedgerCategory.initial,
      labelKo: '별 리필',
    );
  }

  Future<void> addTestStar() async {
    await addStars(
      StarKind.red,
      1,
      category: StarLedgerCategory.other,
      labelKo: '테스트 +1',
      serverReason: 'admin-test',
    );
  }

  bool get canEnterLesson => blueStars >= StarEconomy.lessonAttemptCost;

  Future<({int xpEarned, int gemsEarned, int newTotalXP})> awardLessonCompletion({
    required int accuracyScore,
    required int timeScore,
    required MathGrade? grade,
  }) async {
    int xp = accuracyScore + timeScore;
    if (grade != null) {
      xp += switch (grade) {
        MathGrade.s => 30,
        MathGrade.a => 20,
        MathGrade.b => 10,
        MathGrade.c => 0,
      };
    }
    xp = xp.clamp(10, 120);

    final gemsEarned = (xp / 10).floor().clamp(1, 12);

    await addXP(xp);
    await addGems(gemsEarned);
    await updateStreakOnCompletion();

    return (
      xpEarned: xp,
      gemsEarned: gemsEarned,
      newTotalXP: totalXP,
    );
  }

  // --- Star ledger ---

  List<StarLedgerEntry> readLedgerEntries() {
    final raw = _prefs.getString(StorageKeys.starLedgerV1);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => StarLedgerEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static const Duration starSpendUploadInterval = Duration(days: 7);

  /// 로컬 누적 소모 (전체 원장 기준).
  Map<String, int> spendTotalsByCategory() {
    final fromPrefs = _readIntMap(StorageKeys.starSpendTotalsV1);
    if (fromPrefs.isNotEmpty) return fromPrefs;
    return _computeSpendTotalsFromLedger();
  }

  /// 아직 클라우드에 올리지 않은 소모 합계 (주간 플러시용).
  Map<String, int> pendingSpendByCategory() =>
      _readIntMap(StorageKeys.starSpendPendingV1);

  DateTime? get lastStarSpendUploadAt {
    final raw = _prefs.getString(StorageKeys.lastStarSpendUploadAt);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  /// 광고 성공 시 호출: 마지막 업로드로부터 7일 이상이면 true.
  bool shouldFlushStarSpendWeekly({DateTime? now}) {
    final last = lastStarSpendUploadAt;
    if (last == null) return pendingSpendByCategory().isNotEmpty;
    final n = now ?? DateTime.now();
    if (n.difference(last) < starSpendUploadInterval) return false;
    return pendingSpendByCategory().isNotEmpty;
  }

  /// 플러시용 페이로드. 성공 후 [markStarSpendUploaded] 호출.
  ({Map<String, int> pending, List<Map<String, dynamic>> recentSample})
      buildStarSpendFlushPayload({int recentLimit = 8}) {
    final pending = Map<String, int>.from(pendingSpendByCategory());
    final entries = readLedgerEntries();
    final recent = entries.length <= recentLimit
        ? entries
        : entries.sublist(entries.length - recentLimit);
    return (
      pending: pending,
      recentSample: recent.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> markStarSpendUploaded({DateTime? at}) async {
    await _prefs.setString(
      StorageKeys.lastStarSpendUploadAt,
      (at ?? DateTime.now()).toIso8601String(),
    );
    await _prefs.setString(StorageKeys.starSpendPendingV1, jsonEncode({}));
  }

  /// 관리자 화면용: 마지막 클라우드 스냅샷 캐시.
  Map<String, int> cachedCloudStarSpend() =>
      _readIntMap(StorageKeys.starSpendCloudCacheV1);

  DateTime? get starSpendCloudCacheAt {
    final raw = _prefs.getString(StorageKeys.starSpendCloudCacheAt);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveCloudStarSpendCache(Map<String, int> spend) async {
    await _prefs.setString(
      StorageKeys.starSpendCloudCacheV1,
      jsonEncode(spend),
    );
    await _prefs.setString(
      StorageKeys.starSpendCloudCacheAt,
      DateTime.now().toIso8601String(),
    );
  }

  Map<String, int> _computeSpendTotalsFromLedger() {
    final totals = <String, int>{};
    for (final e in readLedgerEntries()) {
      if (e.delta >= 0) continue;
      final key = e.category.storageKey;
      totals[key] = (totals[key] ?? 0) + (-e.delta);
    }
    return totals;
  }

  Map<String, int> _readIntMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, int>{};
      for (final e in decoded.entries) {
        final v = e.value;
        final n = v is num ? v.toInt() : int.tryParse('$v') ?? 0;
        if (n > 0) out['${e.key}'] = n;
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> _persistIntMap(String key, Map<String, int> map) async {
    await _prefs.setString(key, jsonEncode(map));
  }

  Future<void> _appendLedger(StarLedgerEntry entry, {int? balanceAfter}) async {
    final list = List<StarLedgerEntry>.from(readLedgerEntries())..add(entry);
    while (list.length > ledgerCap) {
      list.removeAt(0);
    }
    await _prefs.setString(
      StorageKeys.starLedgerV1,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
    if (entry.delta < 0 && !isRestrictedAgeLocalMode) {
      final events = pendingStarSpendEvents().toList();
      final spendEventId =
          'spend_${entry.at.microsecondsSinceEpoch}_${events.length}';
      final recent = _readEventList(starSpendRecentKey).toList()
        ..add({
          'eventId': spendEventId,
          'kind': entry.kind.name,
          'amount': -entry.delta,
          'category': entry.category.storageKey,
        });
      await _prefs.setString(
        starSpendRecentKey,
        jsonEncode(recent.length > 300 ? recent.sublist(recent.length - 300) : recent),
      );
      events.add({
        'eventId': spendEventId,
        'kind': entry.kind.name,
        'amount': -entry.delta,
        'balanceAfter': balanceAfter ?? starsOf(entry.kind),
        'category': entry.category.storageKey,
        'contentId': entry.contentId,
        'at': entry.at.toIso8601String(),
      });
      // 오래 오프라인이어도 잃지 않게 넉넉히 보관한다.
      // 넘치면 버리지 않고 오래된 사용을 합계로 압축한다.
      final trimmed = await _compactSpendEvents(events);
      await _prefs.setString(StorageKeys.starSpendEventsV1, jsonEncode(trimmed));
      await _persistIntMap(
        StorageKeys.starSpendTotalsV1,
        _computeSpendTotalsFromLedger(),
      );
      final pending = Map<String, int>.from(pendingSpendByCategory());
      final k = entry.category.storageKey;
      pending[k] = (pending[k] ?? 0) + (-entry.delta);
      await _persistIntMap(StorageKeys.starSpendPendingV1, pending);
    }
  }

  /// 대기열이 [spendEventCap] 을 넘으면 가장 오래된 사용들을 색별 합계 이벤트로 합친다.
  /// 합쳐진 사용을 가리키던 환급·교환 지급은 합계 이벤트를 가리키게 바꾼다(대기열 막힘 방지).
  Future<List<Map<String, dynamic>>> _compactSpendEvents(
    List<Map<String, dynamic>> events,
  ) async {
    if (events.length <= spendEventCap) return events;
    // 색 3개분 합계 자리를 남기고 앞부분을 합친다.
    final headLen = events.length - (spendEventCap - StarKind.values.length);
    final head = events.sublist(0, headLen);
    final tail = events.sublist(headLen);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final aggregates = <String, Map<String, dynamic>>{};
    final remap = <String, String>{};
    for (final e in head) {
      final kind = e['kind']?.toString() ?? 'blue';
      final amount = e['amount'] is num ? (e['amount'] as num).toInt() : 0;
      final agg = aggregates.putIfAbsent(
        kind,
        () => {
          'eventId': 'spend_agg_${stamp}_$kind',
          'kind': kind,
          'amount': 0,
          'balanceAfter': 0,
          'category': 'compacted',
          'contentId': null,
          'at': e['at'],
        },
      );
      agg['amount'] = (agg['amount'] as int) + amount;
      if (e['balanceAfter'] is num) agg['balanceAfter'] = (e['balanceAfter'] as num).toInt();
      agg['at'] = e['at'];
      final id = e['eventId']?.toString();
      if (id != null) remap[id] = agg['eventId'] as String;
    }
    // 최근 사용 목록: 합쳐진 id 는 합계 id 로 바꾸고 이미 연결된 것으로 표시한다.
    final recent = _readEventList(starSpendRecentKey)
        .map((s) {
          final to = remap[s['eventId']?.toString()];
          return to == null ? s : {...s, 'eventId': to, 'linked': true};
        })
        .toList();
    await _prefs.setString(starSpendRecentKey, jsonEncode(recent));
    final grants = pendingStarGrantEvents();
    if (grants.any((g) => remap.containsKey(g['spendEventId']?.toString()))) {
      final fixed = [
        for (final g in grants)
          remap.containsKey(g['spendEventId']?.toString())
              ? {...g, 'spendEventId': remap[g['spendEventId']?.toString()]}
              : g,
      ];
      await _prefs.setString(starGrantEventsKey, jsonEncode(fixed));
    }
    return [...aggregates.values, ...tail];
  }

  Future<void> clearStarLedger() async {
    await _prefs.remove(starGrantEventsKey);
    await _prefs.remove(starSpendRecentKey);
    await _prefs.remove(StorageKeys.starLedgerV1);
    await _prefs.remove(StorageKeys.starSpendTotalsV1);
    await _prefs.remove(StorageKeys.starSpendPendingV1);
    await _prefs.remove(StorageKeys.starSpendEventsV1);
    await _prefs.remove(StorageKeys.lastStarSpendUploadAt);
    await _prefs.remove(StorageKeys.starSpendCloudCacheV1);
    await _prefs.remove(StorageKeys.starSpendCloudCacheAt);
  }

  Future<void> resetAllForTesting() async {
    await _prefs.remove(StorageKeys.totalXP);
    await _prefs.remove(StorageKeys.currentStreak);
    await _prefs.remove(StorageKeys.maxStreak);
    await _prefs.remove(StorageKeys.lastCompletionDate);
    await _prefs.remove(StorageKeys.gems);
    await _prefs.remove(StorageKeys.lessonStars);
    await _prefs.remove(StorageKeys.walletStars);
    await _prefs.remove(StorageKeys.starsUnifiedMigrated);
    await _prefs.remove(StorageKeys.redStars);
    await _prefs.remove(StorageKeys.blueStars);
    await _prefs.remove(StorageKeys.yellowStars);
    await _prefs.remove(StorageKeys.starsTriColorMigrated);
    await _prefs.remove(StorageKeys.starsStarterPackV2);
    await _prefs.remove(StorageKeys.adRewardDate);
    await _prefs.remove(StorageKeys.adRewardCount);
    await clearStarLedger();
    await _prefs.remove(StorageKeys.starSpendEventsV1);
  }
}
