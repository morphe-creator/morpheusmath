import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 선생님 도구(숙제 내기·내 학생 숙제 관리·「내가 선생님」 요청) 권한.
///
/// 미구독 선생님은 학생 [IapConfig.teacherFreeSeatCount]명까지 연결하고 숙제를 보낸다.
/// 구독·관리자는 연결 인원을 막지 않는다(좌석 수는 표시용).
/// 이미 연결된 학생은 끊지 않는다. 새로 연결하거나 더 많은 학생에게 보내는 것만 막는다.
/// 관리자이거나 선생님 구독이 있으면 숙제를 보낼 때 노란별을 빼지 않는다.
/// 실제 결제 검증은 Play/App Store restore + 구매 스트림에 의존 (클라이언트 best-effort).
abstract final class TeacherEntitlement {
  static bool isTestOverrideActive(SharedPreferences prefs) {
    if (!IapConfig.showTestStarCharge) return false;
    return prefs.getBool(StorageKeys.teacherSubTestActive) == true;
  }

  static bool isLocalSubActive(SharedPreferences prefs) {
    if (isTestOverrideActive(prefs)) return true;
    return prefs.getBool(StorageKeys.teacherSubActive) == true;
  }

  static String? activeProductId(SharedPreferences prefs) {
    if (isTestOverrideActive(prefs)) {
      return IapConfig.teacherMonthlyProductId;
    }
    if (prefs.getBool(StorageKeys.teacherSubActive) != true) return null;
    return prefs.getString(StorageKeys.teacherSubProductId) ??
        IapConfig.teacherMonthlyProductId;
  }

  /// 관리자 계정은 구독 없이 무료.
  static bool canUseTeacherTools(String? email, SharedPreferences prefs) {
    return FamilyAccessPolicy.onlineAllowed &&
        (AdminConfig.isAdminEmail(email) || isLocalSubActive(prefs));
  }

  /// 스토어(또는 테스트 오버라이드) 기준 추가 좌석 팩 개수. 관리자는 무시해도 됨.
  static int extraSeatPacks(SharedPreferences prefs) {
    if (IapConfig.showTestStarCharge &&
        prefs.containsKey(StorageKeys.teacherSeatPacksTest)) {
      final t = prefs.getInt(StorageKeys.teacherSeatPacksTest) ?? 0;
      return t.clamp(0, IapConfig.teacherMaxSeatPacks);
    }
    final n = prefs.getInt(StorageKeys.teacherSeatPacks) ?? 0;
    return n.clamp(0, IapConfig.teacherMaxSeatPacks);
  }

  /// 좌석 팩을 더 살 수 있는지 (최대 [IapConfig.teacherMaxSeatPacks]개).
  static bool canBuySeatPack(SharedPreferences prefs) =>
      extraSeatPacks(prefs) < IapConfig.teacherMaxSeatPacks;

  /// 구독 기본 좌석은 10명, 미구독 무료 좌석은 3명. 관리자는 [seatLimit] null.
  static int baseSeats(String? email, SharedPreferences prefs) {
    if (AdminConfig.isAdminEmail(email)) return IapConfig.teacherBaseSeatCount;
    return isLocalSubActive(prefs)
        ? IapConfig.teacherBaseSeatCount
        : IapConfig.teacherFreeSeatCount;
  }

  /// 총 좌석 한도. 관리자 = null(무제한). 미구독 = 기본 10. 구독 = 10 + 팩(최대 20).
  static int? seatLimit(String? email, SharedPreferences prefs) {
    if (AdminConfig.isAdminEmail(email)) return null;
    // 미구독 = 학생 3명까지 (좌석 팩은 구독이 있어야 적용).
    if (!isLocalSubActive(prefs)) return IapConfig.teacherFreeSeatCount;
    return IapConfig.teacherBaseSeatCount +
        extraSeatPacks(prefs) * IapConfig.teacherSeatsPerPack;
  }

  /// 미구독이면 학생 [IapConfig.teacherFreeSeatCount]명까지만 새로 연결한다.
  /// 구독·관리자는 막지 않는다.
  static bool canAddStudent(
    String? email,
    SharedPreferences prefs, {
    required int currentStudentCount,
  }) {
    if (canUseTeacherTools(email, prefs)) return true;
    return currentStudentCount < IapConfig.teacherFreeSeatCount;
  }

  /// 한 번에 숙제를 보낼 수 있는 학생 수. 구독·관리자는 null(제한 없음).
  static int? maxHomeworkRecipients(String? email, SharedPreferences prefs) =>
      canUseTeacherTools(email, prefs) ? null : IapConfig.teacherFreeSeatCount;

  static bool canSendHomeworkTo(
    String? email,
    SharedPreferences prefs, {
    required int recipientCount,
  }) {
    final max = maxHomeworkRecipients(email, prefs);
    return max == null || recipientCount <= max;
  }

  /// 숙제 보내기 무제한 여부 (구독·관리자). 아니면 무료 횟수 제한.
  static bool hasUnlimitedHomeworkSends(String? email, SharedPreferences prefs) =>
      canUseTeacherTools(email, prefs);

  /// 선생님 구독 또는 관리자면 숙제 전송 때 노란별을 빼지 않는다.
  static bool homeworkSendSkipsStars(String? email, SharedPreferences prefs) =>
      canUseTeacherTools(email, prefs);

  /// 좌석이 한도 이상인지 (레거시 초과 포함). 관리자 false.
  static bool isAtOrOverSeatLimit(
    String? email,
    SharedPreferences prefs, {
    required int currentStudentCount,
  }) {
    if (AdminConfig.isAdminEmail(email)) return false;
    final limit = seatLimit(email, prefs);
    if (limit == null) return false;
    return currentStudentCount >= limit;
  }

  static String seatUsageLabelKo({
    required String? email,
    required SharedPreferences prefs,
    required int currentStudentCount,
  }) {
    if (AdminConfig.isAdminEmail(email)) {
      return '좌석 $currentStudentCount/무제한';
    }
    final limit = seatLimit(email, prefs);
    if (limit == null) {
      return '좌석 $currentStudentCount/무제한';
    }
    return '좌석 $currentStudentCount/$limit';
  }

  static Future<void> setStoreEntitlement(
    SharedPreferences prefs, {
    required bool active,
    String productId = IapConfig.teacherMonthlyProductId,
  }) async {
    await prefs.setBool(StorageKeys.teacherSubActive, active);
    if (active) {
      await prefs.setString(StorageKeys.teacherSubProductId, productId);
    } else {
      await prefs.remove(StorageKeys.teacherSubProductId);
    }
    await prefs.setString(
      StorageKeys.teacherSubUpdatedAt,
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  static Future<void> setTestOverride(
    SharedPreferences prefs, {
    required bool active,
  }) async {
    await prefs.setBool(StorageKeys.teacherSubTestActive, active);
    await prefs.setString(
      StorageKeys.teacherSubUpdatedAt,
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  /// 스토어 구매로 좌석 팩 +1 (최대 [IapConfig.teacherMaxSeatPacks]개).
  static Future<int> incrementSeatPacks(SharedPreferences prefs) async {
    final next = ((prefs.getInt(StorageKeys.teacherSeatPacks) ?? 0) + 1)
        .clamp(0, IapConfig.teacherMaxSeatPacks);
    await prefs.setInt(StorageKeys.teacherSeatPacks, next);
    await prefs.setString(
      StorageKeys.teacherSubUpdatedAt,
      DateTime.now().toUtc().toIso8601String(),
    );
    return next;
  }

  /// restore 시 최소 1팩 보장 (이미 더 많으면 유지).
  static Future<void> ensureAtLeastOneSeatPack(SharedPreferences prefs) async {
    final cur = prefs.getInt(StorageKeys.teacherSeatPacks) ?? 0;
    if (cur < 1) {
      await prefs.setInt(StorageKeys.teacherSeatPacks, 1);
      await prefs.setString(
        StorageKeys.teacherSubUpdatedAt,
        DateTime.now().toUtc().toIso8601String(),
      );
    }
  }

  static Future<void> setStoreSeatPacks(
    SharedPreferences prefs,
    int packs,
  ) async {
    final n = packs < 0 ? 0 : packs;
    await prefs.setInt(StorageKeys.teacherSeatPacks, n);
    await prefs.setString(
      StorageKeys.teacherSubUpdatedAt,
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  /// 테스트용 좌석 팩 수 설정. null이면 테스트 키 제거(스토어 값 사용).
  static Future<void> setTestSeatPacks(
    SharedPreferences prefs,
    int? packs,
  ) async {
    if (packs == null) {
      await prefs.remove(StorageKeys.teacherSeatPacksTest);
    } else {
      await prefs.setInt(
        StorageKeys.teacherSeatPacksTest,
        packs < 0 ? 0 : packs,
      );
    }
    await prefs.setString(
      StorageKeys.teacherSubUpdatedAt,
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  static bool hasTestSeatPacksOverride(SharedPreferences prefs) {
    return IapConfig.showTestStarCharge &&
        prefs.containsKey(StorageKeys.teacherSeatPacksTest);
  }

  static String statusLabelKo({
    required String? email,
    required SharedPreferences prefs,
  }) {
    if (AdminConfig.isAdminEmail(email)) {
      return '관리자 · 숙제를 보내도 노란별이 빠지지 않습니다';
    }
    if (isTestOverrideActive(prefs)) {
      return '테스트 선생 등록 활성';
    }
    if (isLocalSubActive(prefs)) {
      return '구독 중 (${activeProductId(prefs) ?? IapConfig.teacherMonthlyProductId})';
    }
    return '미구독';
  }
}

/// 현재 Google 계정 + 로컬 prefs 기준 선생님 도구 사용 가능 여부.
final teacherToolsUnlockedProvider = Provider<bool>((ref) {
  final email = ref.watch(googleAccountProvider)?.email ??
      ref.watch(googleAuthServiceProvider).currentAccount?.email;
  final prefs = ref.watch(sharedPreferencesProvider);
  return TeacherEntitlement.canUseTeacherTools(email, prefs);
});

/// 추가 좌석 팩 개수 (UI invalidate용).
final teacherExtraSeatPacksProvider = Provider<int>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return TeacherEntitlement.extraSeatPacks(prefs);
});
