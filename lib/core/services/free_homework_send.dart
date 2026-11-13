import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 숙제 보내기 권한 상태.
enum HomeworkSendAccess {
  /// 구독 선생님 · 관리자: 횟수 제한 없음.
  unlimited,

  /// 미구독: 무료 횟수가 남아 있음.
  free,

  /// 미구독: 무료 횟수를 모두 사용함 → 구독 안내.
  exhausted,
}

/// 미구독 선생님의 무료 숙제 보내기 규칙 (Firebase 없이 테스트 가능한 순수 로직).
///
/// 1회 = 숙제 보내기 시트에서 전송 버튼을 눌러 성공한 1번
/// (단원·학생 수와 무관).
abstract final class FreeHomeworkSendPolicy {
  static int get limit => IapConfig.freeHomeworkSendLimit;

  /// 음수·null 방어.
  static int normalizeUsed(int? used) =>
      used == null || used < 0 ? 0 : used;

  static int remaining(int used) =>
      math.max(0, limit - normalizeUsed(used));

  static bool isExhausted(int used) => normalizeUsed(used) >= limit;

  static HomeworkSendAccess access({
    required bool unlimited,
    required int used,
  }) {
    if (unlimited) return HomeworkSendAccess.unlimited;
    return isExhausted(used)
        ? HomeworkSendAccess.exhausted
        : HomeworkSendAccess.free;
  }

  static bool canSend({required bool unlimited, required int used}) =>
      access(unlimited: unlimited, used: used) != HomeworkSendAccess.exhausted;

  /// 서버 값과 로컬 캐시가 다르면 큰 값을 믿는다.
  static int merge(int? server, int? local) =>
      math.max(normalizeUsed(server), normalizeUsed(local));

  /// 서버 문서 필드 → int (없거나 이상하면 0).
  static int parseServerValue(Object? raw) {
    if (raw is num) return normalizeUsed(raw.toInt());
    if (raw is String) return normalizeUsed(int.tryParse(raw));
    return 0;
  }

  /// 예: 「무료 숙제 보내기 7/10번 남음」
  static String remainingLabelKo(int used) =>
      '무료 숙제 보내기 ${remaining(used)}/$limit번 남음';

  /// 전송 성공 후 안내. 예: 「숙제를 보냈습니다. (무료 숙제 보내기 7번 남음)」
  static String sentMessageKo(int usedAfterSend) =>
      '숙제를 보냈습니다. (무료 숙제 보내기 ${remaining(usedAfterSend)}번 남음)';

  static String get exhaustedMessageKo =>
      '무료 숙제 보내기 $limit번을 모두 사용했습니다.';
}

/// 무료 숙제 보내기 횟수 저장소.
///
/// 서버: `users/{uid}.freeHomeworkSendsUsed` (Google 계정별, 재설치해도 유지).
/// 로컬: SharedPreferences 캐시 (오프라인 표시용, 계정 이메일별 키).
/// Firebase 로그인이 없으면 로컬 카운터만 사용.
class FreeHomeworkSendCounter {
  FreeHomeworkSendCounter({
    required SharedPreferences prefs,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _prefs = prefs,
       _firestoreOverride = firestore,
       _authOverride = auth;

  /// Firestore `users/{uid}` 문서의 필드 이름.
  static const serverField = 'freeHomeworkSendsUsed';

  static const _serverTimeout = Duration(seconds: 6);

  final SharedPreferences _prefs;
  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;

  FirebaseFirestore? get _db =>
      _firestoreOverride ??
      (FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null);

  User? get _user => _authOverride != null
      ? _authOverride.currentUser
      : (FirebaseBootstrap.isReady ? FirebaseAuth.instance.currentUser : null);

  /// 계정별 로컬 캐시 키. 이메일이 없으면 기본 키.
  static String cacheKeyFor(String? email) {
    final e = email?.trim().toLowerCase() ?? '';
    if (e.isEmpty) return StorageKeys.freeHomeworkSendsUsed;
    return '${StorageKeys.freeHomeworkSendsUsed}:$e';
  }

  String _cacheKey(String? email) => cacheKeyFor(_user?.email ?? email);

  /// 로컬 캐시 값 (네트워크 없이 즉시).
  int cachedUsed({String? email}) =>
      FreeHomeworkSendPolicy.normalizeUsed(_prefs.getInt(_cacheKey(email)));

  Future<void> _saveCache(String? email, int used) async {
    await _prefs.setInt(_cacheKey(email), used);
  }

  /// 서버 값을 읽어 로컬과 병합(큰 값). 로컬이 더 크면 서버도 올려 둔다.
  /// 오프라인·미로그인이면 로컬 값을 그대로 돌려준다.
  Future<int> refresh({String? email}) async {
    final local = cachedUsed(email: email);
    final user = _user;
    final db = _db;
    if (user == null || db == null) return local;
    try {
      final ref = db.collection('users').doc(user.uid);
      final snap = await ref.get().timeout(_serverTimeout);
      final server =
          FreeHomeworkSendPolicy.parseServerValue(snap.data()?[serverField]);
      final merged = FreeHomeworkSendPolicy.merge(server, local);
      if (merged != local) await _saveCache(email, merged);
      if (merged > server) {
        await ref
            .set({serverField: merged}, SetOptions(merge: true))
            .timeout(_serverTimeout);
      }
      return merged;
    } catch (e, st) {
      debugPrint('FreeHomeworkSendCounter.refresh: $e\n$st');
      return local;
    }
  }

  /// 숙제 전송 성공 1번 기록 (+1). 기록 후 사용 횟수를 돌려준다.
  Future<int> recordSuccessfulSend({String? email}) async {
    final localNext = cachedUsed(email: email) + 1;
    await _saveCache(email, localNext);
    final user = _user;
    final db = _db;
    if (user == null || db == null) return localNext;
    try {
      final ref = db.collection('users').doc(user.uid);
      await ref
          .set({serverField: FieldValue.increment(1)}, SetOptions(merge: true))
          .timeout(_serverTimeout);
      final snap = await ref.get().timeout(_serverTimeout);
      final server =
          FreeHomeworkSendPolicy.parseServerValue(snap.data()?[serverField]);
      final merged = FreeHomeworkSendPolicy.merge(server, localNext);
      if (merged != localNext) await _saveCache(email, merged);
      return merged;
    } catch (e, st) {
      // 서버 반영 실패: 로컬 +1은 유지, 다음 refresh 때 서버로 올린다.
      debugPrint('FreeHomeworkSendCounter.recordSuccessfulSend: $e\n$st');
      return localNext;
    }
  }
}

final freeHomeworkSendCounterProvider = Provider<FreeHomeworkSendCounter>((
  ref,
) {
  return FreeHomeworkSendCounter(prefs: ref.watch(sharedPreferencesProvider));
});

/// 현재 계정의 무료 숙제 보내기 사용 횟수 (로컬 캐시). 변경 후 invalidate.
final freeHomeworkSendsUsedProvider = Provider<int>((ref) {
  final email = ref.watch(googleAccountProvider)?.email ??
      ref.watch(googleAuthServiceProvider).currentAccount?.email;
  return ref.watch(freeHomeworkSendCounterProvider).cachedUsed(email: email);
});
