import 'dart:convert';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/social/data/progress_ownership.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 로그아웃 상태에서 산 만능별 구매 기록. 계정 진도·별과 따로 둔다.
class GuestIapRecord {
  const GuestIapRecord({
    required this.productId,
    required this.purchaseToken,
    required this.stars,
    this.orderId,
  });

  final String productId;
  final String purchaseToken;
  final int stars;
  final String? orderId;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'purchaseToken': purchaseToken,
    'stars': stars,
    if (orderId != null && orderId!.isNotEmpty) 'orderId': orderId,
  };

  static GuestIapRecord? fromJson(Map<String, dynamic> json) {
    final token = (json['purchaseToken'] as String?)?.trim() ?? '';
    final stars = (json['stars'] as num?)?.toInt() ?? 0;
    final productId = (json['productId'] as String?)?.trim() ?? '';
    if (token.isEmpty || stars <= 0 || productId.isEmpty) return null;
    final order = (json['orderId'] as String?)?.trim();
    return GuestIapRecord(
      productId: productId,
      purchaseToken: token,
      stars: stars,
      orderId: (order == null || order.isEmpty) ? null : order,
    );
  }
}

class GuestIapVault {
  GuestIapVault(this._prefs);

  final SharedPreferences _prefs;

  List<GuestIapRecord> records() {
    final raw = _prefs.getString(StorageKeys.guestIapStarRecords);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => GuestIapRecord.fromJson(Map<String, dynamic>.from(e)))
          .whereType<GuestIapRecord>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  int get pendingStars =>
      records().fold<int>(0, (sum, r) => sum + r.stars);

  bool get hasPendingStars => pendingStars > 0;

  bool get transferAsked =>
      _prefs.getBool(StorageKeys.guestStarTransferAsked) ?? false;

  bool shouldAskTransfer() => hasPendingStars && !transferAsked;

  Future<void> markTransferAsked() async {
    await _prefs.setBool(StorageKeys.guestStarTransferAsked, true);
  }

  bool isTokenProcessed(String token) {
    final t = token.trim();
    if (t.isEmpty) return false;
    return _processedTokens().contains(t);
  }

  bool hasRecord(String token) {
    final t = token.trim();
    return records().any((r) => r.purchaseToken == t);
  }

  Future<void> markTokenProcessed(String token) async {
    final t = token.trim();
    if (t.isEmpty) return;
    final tokens = _processedTokens();
    if (!tokens.add(t)) return;
    await _prefs.setStringList(
      StorageKeys.processedIapTokens,
      tokens.toList(),
    );
  }

  /// 기기 지급이 끝나면 기록한다. 같은 토큰은 한 번만.
  /// 새 구매가 생기면 다음 로그인에서 다시 옮길지 묻는다.
  Future<bool> recordGuestGrant(GuestIapRecord record) async {
    if (isTokenProcessed(record.purchaseToken) ||
        hasRecord(record.purchaseToken)) {
      return false;
    }
    final next = [...records(), record];
    await _write(next);
    await markTokenProcessed(record.purchaseToken);
    await _prefs.setBool(StorageKeys.guestStarTransferAsked, false);
    return true;
  }

  Future<void> replaceRecords(List<GuestIapRecord> items) => _write(items);

  Future<void> clearRecordsAfterTransfer() async {
    await _prefs.remove(StorageKeys.guestIapStarRecords);
    await markTransferAsked();
  }

  Future<void> _write(List<GuestIapRecord> items) async {
    if (items.isEmpty) {
      await _prefs.remove(StorageKeys.guestIapStarRecords);
      return;
    }
    await _prefs.setString(
      StorageKeys.guestIapStarRecords,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Set<String> _processedTokens() {
    final list = _prefs.getStringList(StorageKeys.processedIapTokens) ?? const [];
    return list.where((t) => t.trim().isNotEmpty).toSet();
  }
}

/// 게스트 만능별 구매를 계정 서버 잔액에 더하고 게스트 보관분에서 뺀다.
/// [grantToServer]가 서버 잔액을 주지 않거나 실패하면 그 기록은 남긴다.
Future<int> transferGuestStars({
  required GuestIapVault vault,
  required ProgressOwnership ownership,
  required Future<int?> Function(GuestIapRecord record) grantToServer,
  required Future<void> Function(int serverBalance, int stars) applyToAccount,
}) async {
  final remaining = <GuestIapRecord>[];
  var granted = 0;
  for (final record in vault.records()) {
    try {
      final serverBalance = await grantToServer(record);
      if (serverBalance == null) {
        remaining.add(record);
        continue;
      }
      await applyToAccount(serverBalance, record.stars);
      granted += record.stars;
    } catch (_) {
      remaining.add(record);
    }
  }
  if (granted > 0) {
    await ownership.subtractRedStarsFromSlot(
      ProgressOwnership.guestSlot,
      granted,
    );
  }
  if (remaining.isEmpty) {
    await vault.clearRecordsAfterTransfer();
  } else {
    await vault.replaceRecords(remaining);
  }
  return granted;
}