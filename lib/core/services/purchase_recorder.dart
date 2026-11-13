import 'dart:convert';
import 'dart:io' show Platform;

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 플레이 구매 토큰을 서버 `recordPurchase`에 남긴다.
/// 로그인이나 네트워크가 없으면 기기에 쌓아 두었다가 다음에 보낸다.
class PurchaseRecorder {
  PurchaseRecorder(this._prefs);

  final SharedPreferences _prefs;

  static const pendingKey = 'pending_purchase_records_v1';
  static const region = 'asia-northeast3';

  Future<void> enqueueAndFlush({
    required String productId,
    required String purchaseToken,
    String? orderId,
  }) async {
    final token = purchaseToken.trim();
    if (productId.trim().isEmpty || token.length < 8) return;
    final pending = _read();
    final exists = pending.any((item) => item['purchaseToken'] == token);
    if (!exists) {
      pending.add({
        'productId': productId.trim(),
        'purchaseToken': token,
        'orderId': orderId?.trim().isNotEmpty == true ? orderId!.trim() : null,
        'platform': !kIsWeb && Platform.isIOS ? 'ios' : 'android',
      });
      await _write(pending);
    }
    await flush();
  }

  /// 서버 만능 잔액. 서버에 아직 잔액이 없으면(시드 전) null — 앱이 기기에 더한다.
  Future<int?> grantStarsForPurchase({
    required String productId,
    required String purchaseToken,
    String? orderId,
  }) async {
    if (!FirebaseBootstrap.isReady || FirebaseAuth.instance.currentUser == null) {
      throw StateError('로그인과 Firebase 연결이 필요합니다.');
    }
    final result = await FirebaseFunctions.instanceFor(region: region)
        .httpsCallable('grantStarsForPurchase')
        .call({
      'productId': productId,
      'purchaseToken': purchaseToken,
      'orderId': orderId,
      'platform': !kIsWeb && Platform.isIOS ? 'ios' : 'android',
    });
    final data = result.data;
    if (data is! Map || data['status'] != 'granted') {
      throw StateError('서버가 별 지급을 확인하지 않았습니다.');
    }
    final balance = data['balance'];
    if (balance is num && balance.toInt() >= 0) return balance.toInt();
    return null;
  }

  /// 광고 보상 만능별을 서버(`claimAdReward`)가 지급한다. 하루 횟수·간격은 서버가 정한다.
  /// 로그인·Firebase 가 없으면 null.
  Future<Map<String, Object?>?> claimAdReward() async {
    if (!FirebaseBootstrap.isReady || FirebaseAuth.instance.currentUser == null) {
      return null;
    }
    final result = await FirebaseFunctions.instanceFor(region: region)
        .httpsCallable('claimAdReward')
        .call(<String, Object>{
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      'appVersion': const String.fromEnvironment('APP_VERSION'),
    });
    final data = result.data;
    if (data is! Map) throw StateError('광고 보상 응답이 비어 있습니다.');
    return Map<String, Object?>.from(data);
  }

  /// 서버에 그 색 잔액이 없을 때 한 번만 기기 잔액을 올린다(`seedStarBalance`).
  Future<Map<String, Object?>> seedStarBalance({
    required int redStars,
    required int blueStars,
    required int yellowStars,
  }) async {
    if (!FirebaseBootstrap.isReady || FirebaseAuth.instance.currentUser == null) {
      throw StateError('로그인과 Firebase 연결이 필요합니다.');
    }
    final result = await FirebaseFunctions.instanceFor(region: region)
        .httpsCallable('seedStarBalance')
        .call(<String, Object>{
      'redStars': redStars,
      'blueStars': blueStars,
      'yellowStars': yellowStars,
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      'appVersion': const String.fromEnvironment('APP_VERSION'),
    });
    final data = result.data;
    if (data is! Map) throw StateError('별 시드 응답이 비어 있습니다.');
    return Map<String, Object?>.from(data);
  }

  /// 기기에서 얻은 별을 서버(`claimStudyStars`)가 확인·지급한다. eventId 로 중복 없음.
  Future<Map<String, Object?>> claimStudyStars(Map<String, dynamic> event) async {
    if (!FirebaseBootstrap.isReady || FirebaseAuth.instance.currentUser == null) {
      throw StateError('로그인과 Firebase 연결이 필요합니다.');
    }
    final payload = Map<String, dynamic>.from(event)
      ..remove('type')
      ..remove('category')
      ..['platform'] = kIsWeb ? 'web' : defaultTargetPlatform.name
      ..['appVersion'] = const String.fromEnvironment('APP_VERSION');
    final result = await FirebaseFunctions.instanceFor(region: region)
        .httpsCallable('claimStudyStars')
        .call(payload);
    final data = result.data;
    if (data is! Map) throw StateError('별 지급 응답이 비어 있습니다.');
    return Map<String, Object?>.from(data);
  }

  /// 충전·광고 보상 직후 세 색상 별 잔액을 계정별 기록으로 남긴다.
  Future<void> recordStarBalanceSnapshot({
    required String eventId,
    required String reason,
    required int redStars,
    required int blueStars,
    required int yellowStars,
  }) async {
    if (!FirebaseBootstrap.isReady || FirebaseAuth.instance.currentUser == null) {
      return;
    }
    await FirebaseFunctions.instanceFor(region: region)
        .httpsCallable('recordStarBalanceSnapshot')
        .call({
      'eventId': eventId,
      'reason': reason,
      'redStars': redStars,
      'blueStars': blueStars,
      'yellowStars': yellowStars,
    });
  }

  Future<void> flush() async {
    if (!FirebaseBootstrap.isReady) return;
    if (FirebaseAuth.instance.currentUser == null) return;
    final pending = _read();
    if (pending.isEmpty) return;
    final callable = FirebaseFunctions.instanceFor(region: region)
        .httpsCallable('recordPurchase');
    final remain = <Map<String, dynamic>>[];
    for (final item in pending) {
      try {
        await callable.call(item);
      } catch (e, st) {
        debugPrint('PurchaseRecorder.flush: $e\n$st');
        remain.add(item);
      }
    }
    await _write(remain);
  }

  /// 숙제를 보낸 뒤 서버 기록. 실패해도 전송 자체는 유지한다.
  Future<void> recordHomeworkSend({
    required int studentCount,
    required int starsCharged,
  }) async {
    if (!FirebaseBootstrap.isReady) return;
    if (FirebaseAuth.instance.currentUser == null) return;
    if (studentCount < 1) return;
    try {
      await FirebaseFunctions.instanceFor(region: region)
          .httpsCallable('recordHomeworkSend')
          .call({
        'studentCount': studentCount,
        'starsCharged': starsCharged,
      });
    } catch (e, st) {
      debugPrint('PurchaseRecorder.recordHomeworkSend: $e\n$st');
    }
  }

  /// 오프라인 별 사용을 서버 잔액에 반영한다. eventId로 중복 처리를 막는다.
  Future<Map<String, Object?>> recordStarSpendEvent(Map<String, dynamic> event) async {
    if (!FirebaseBootstrap.isReady || FirebaseAuth.instance.currentUser == null) {
      throw StateError('로그인과 Firebase 연결이 필요합니다.');
    }
    final result = await FirebaseFunctions.instanceFor(region: region)
        .httpsCallable('recordStarSpend')
        .call(event);
    final data = result.data;
    return data is Map ? Map<String, Object?>.from(data) : const {};
  }

  List<Map<String, dynamic>> _read() {
    final raw = _prefs.getString(pendingKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _write(List<Map<String, dynamic>> items) async {
    final trimmed = items.length > 30 ? items.sublist(items.length - 30) : items;
    if (trimmed.isEmpty) {
      await _prefs.remove(pendingKey);
      return;
    }
    await _prefs.setString(pendingKey, jsonEncode(trimmed));
  }
}
