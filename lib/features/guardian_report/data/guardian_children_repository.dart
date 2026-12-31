import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/guardian_report/data/wrong_check_share_sync.dart';

final guardianChildrenRepositoryProvider =
    Provider<GuardianChildrenRepository>(
  (ref) => GuardianChildrenRepository(ref.watch(sharedPreferencesProvider)),
);

/// 최대 자녀 수(3명) 초과 시 도메인 레벨 예외.
class GuardianChildLimitException implements Exception {
  const GuardianChildLimitException([
    this.message = '자녀는 최대 3명까지 등록할 수 있어요.',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// 다음 자녀 슬롯이 아직 만능별로 해금되지 않았을 때 도메인 레벨 예외.
class GuardianSlotLockedException implements Exception {
  const GuardianSlotLockedException({
    required this.nextSlotIndex,
    required this.requiredUniversalStars,
  });

  /// 1-based 슬롯 번호(2 또는 3).
  final int nextSlotIndex;
  final int requiredUniversalStars;

  String get message =>
      '$nextSlotIndex번째 자녀 슬롯은 만능별 $requiredUniversalStars개로 해금해야 해요.';

  @override
  String toString() => message;
}

/// 추가 자녀의 모페스쿨 아이디코드가 비었거나 이미 등록된 코드일 때.
class GuardianInviteCodeException implements Exception {
  const GuardianInviteCodeException(this.message, {this.duplicate = false});

  final String message;
  final bool duplicate;

  @override
  String toString() => message;
}

/// 슬롯 해금 결과.
enum GuardianSlotUnlockResult {
  unlocked,
  alreadyUnlocked,
  insufficientStars,
  maxReached,
}

/// 보호자 자녀 프로필 저장소(최대 3명, 슬롯 만능별 해금).
class GuardianChildrenRepository {
  GuardianChildrenRepository(this._prefs);

  final SharedPreferences _prefs;

  static const int maxChildren = 3;

  /// 기본 무료 슬롯 수.
  static const int freeSlots = 1;

  /// 2번째 자녀 슬롯 해금 비용(만능별).
  static const int secondSlotUnlockCost = 500;

  /// 3번째 자녀 슬롯 해금 비용(만능별).
  static const int thirdSlotUnlockCost = 300;

  /// [slotIndex]번째(1-based) 슬롯 해금에 필요한 만능별.
  static int unlockCostForSlot(int slotIndex) => switch (slotIndex) {
        2 => secondSlotUnlockCost,
        3 => thirdSlotUnlockCost,
        _ => 0,
      };

  List<GuardianChildProfile> loadAll() {
    final raw = _prefs.getString(StorageKeys.guardianChildrenV1);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final out = <GuardianChildProfile>[];
      for (final item in decoded) {
        final parsed = GuardianChildProfile.fromJson(item);
        if (parsed != null) out.add(parsed);
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  /// 영구 해금된 슬롯 수(1~3). 이미 등록된 자녀 수보다 작게 줄지 않는다
  /// (해금 정책 이전에 등록한 자녀가 잠기지 않게).
  int get unlockedSlots {
    final stored = _prefs.getInt(StorageKeys.guardianUnlockedSlotsV1) ?? freeSlots;
    final registered = loadAll().length;
    var slots = stored < freeSlots ? freeSlots : stored;
    if (registered > slots) slots = registered;
    return slots > maxChildren ? maxChildren : slots;
  }

  /// 다음에 해금할 슬롯 번호(1-based). 모두 해금됐으면 null.
  int? get nextLockedSlotIndex {
    final slots = unlockedSlots;
    return slots >= maxChildren ? null : slots + 1;
  }

  /// 다음 슬롯 해금에 필요한 만능별. 모두 해금됐으면 null.
  int? get nextUnlockCost {
    final next = nextLockedSlotIndex;
    return next == null ? null : unlockCostForSlot(next);
  }

  /// 해금된 빈 슬롯이 있어 바로 자녀를 추가할 수 있는지.
  bool get hasFreeUnlockedSlot => loadAll().length < unlockedSlots;

  /// 3명 미만이면 추가 버튼 자체는 누를 수 있다(잠긴 슬롯이면 해금 흐름).
  bool get canAddMore => loadAll().length < maxChildren;

  int universalStarBalance() =>
      GamificationRepository(_prefs).starsOf(StarKind.red);

  Future<void> _saveAll(List<GuardianChildProfile> children) async {
    await _prefs.setString(
      StorageKeys.guardianChildrenV1,
      jsonEncode([for (final c in children) c.toJson()]),
    );
  }

  /// 다음 잠긴 슬롯을 만능별로 영구 해금한다. 잔액이 부족하면 차감하지 않는다.
  Future<GuardianSlotUnlockResult> unlockNextSlot(
    GamificationRepository wallet,
  ) async {
    final slots = unlockedSlots;
    if (slots >= maxChildren) return GuardianSlotUnlockResult.maxReached;
    final nextSlot = slots + 1;
    final cost = unlockCostForSlot(nextSlot);
    if (wallet.starsOf(StarKind.red) < cost) {
      return GuardianSlotUnlockResult.insufficientStars;
    }
    final ok = await wallet.spendStars(
      StarKind.red,
      cost,
      category: StarLedgerCategory.other,
      labelKo: '보호자 리포트 $nextSlot번째 자녀 슬롯 해금',
      contentId: 'GUARDIAN-CHILD-SLOT-$nextSlot',
    );
    if (!ok) return GuardianSlotUnlockResult.insufficientStars;
    await _prefs.setInt(StorageKeys.guardianUnlockedSlotsV1, nextSlot);
    return GuardianSlotUnlockResult.unlocked;
  }

  static String normalizeInviteCode(String? code) =>
      (code ?? '').trim().toLowerCase();

  bool isInviteCodeRegistered(String? code, {String? exceptChildId}) {
    final target = normalizeInviteCode(code);
    if (target.isEmpty) return false;
    return loadAll().any(
      (c) =>
          c.id != exceptChildId &&
          normalizeInviteCode(c.inviteCode) == target,
    );
  }

  /// 최초 열람 시 등록된 자녀가 없으면 현재 기기 학생을 1번 자녀로 자동 준비한다.
  Future<List<GuardianChildProfile>> ensureDefaultLocalChild({
    DateTime? now,
  }) async {
    final existing = loadAll();
    if (existing.isNotEmpty) return existing;

    final savedGrade = LearnerGradeRepository(_prefs).load();
    final effectiveGrade =
        (savedGrade == null || savedGrade == LearnerGradeChoice.none)
            ? LearnerGradeChoice.m1
            : savedGrade;
    final customName =
        _prefs.getString(StorageKeys.customDisplayName)?.trim() ?? '';
    final defaultName = customName.isNotEmpty ? customName : '우리 아이';

    final created = GuardianChildProfile(
      id: 'local-primary',
      name: defaultName,
      grade: effectiveGrade,
      isLocalDevice: true,
      memo: '현재 기기 학습 기록 연동',
      createdAt: now ?? DateTime.now(),
    );
    await _saveAll([created]);
    return [created];
  }

  /// 자녀 추가. 추가(2·3번째) 자녀는 모페스쿨 아이디코드가 필수이며 중복 코드를 막는다.
  /// 잠긴 슬롯이면 [GuardianSlotLockedException].
  Future<GuardianChildProfile> addChild({
    required String name,
    required LearnerGradeChoice grade,
    String? inviteCode,
    bool isLocalDevice = false,
    String memo = '',
    DateTime? now,
  }) async {
    final list = loadAll();
    if (list.length >= maxChildren) {
      throw const GuardianChildLimitException();
    }
    final slots = unlockedSlots;
    if (list.length >= slots) {
      final nextSlot = slots + 1;
      throw GuardianSlotLockedException(
        nextSlotIndex: nextSlot,
        requiredUniversalStars: unlockCostForSlot(nextSlot),
      );
    }
    final cleanCode = inviteCode?.trim() ?? '';
    final requiresCode = !isLocalDevice || list.isNotEmpty;
    if (requiresCode && cleanCode.isEmpty) {
      throw const GuardianInviteCodeException('자녀의 모페스쿨 아이디코드를 입력해 주세요.');
    }
    if (cleanCode.isNotEmpty && isInviteCodeRegistered(cleanCode)) {
      throw const GuardianInviteCodeException(
        '이미 등록된 아이디코드예요.',
        duplicate: true,
      );
    }
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('자녀 이름을 입력해 주세요.');
    }
    final ts = now ?? DateTime.now();
    final child = GuardianChildProfile(
      id: 'child-${ts.microsecondsSinceEpoch}-${list.length}',
      name: cleanName,
      grade: grade == LearnerGradeChoice.none ? LearnerGradeChoice.m1 : grade,
      inviteCode: cleanCode.isEmpty ? null : cleanCode,
      isLocalDevice: isLocalDevice,
      memo: memo.trim(),
      createdAt: ts,
    );
    await _saveAll([...list, child]);
    return child;
  }

  Future<void> _withdrawWrongCheckAccess(GuardianChildProfile child) async {
    try {
      final me = FirebaseAuth.instance.currentUser?.uid;
      if (me == null) return;
      final reader = WrongCheckShareReader(FirebaseFirestore.instance);
      var uid = child.remoteUid?.trim() ?? '';
      if (uid.isEmpty) {
        uid = await reader.uidForInviteCode(child.inviteCode ?? '') ?? '';
      }
      if (uid.isEmpty) return;
      await reader.withdrawGuardianAccess(studentUid: uid, guardianUid: me);
    } catch (_) {
      // 오프라인이거나 규칙이 아직 없으면 그대로 둔다.
    }
  }

  Future<void> updateChild(GuardianChildProfile updated) async {
    final list = loadAll();
    final next = [
      for (final c in list) c.id == updated.id ? updated : c,
    ];
    await _saveAll(next);
  }

  /// 자녀 프로필만 지운다. 해금된 슬롯 수는 그대로 유지된다(재결제 없음).
  Future<void> removeChild(String childId) async {
    // 원격 자녀를 지우면 그 자녀 오답에 대한 보호자 열람 허용·요청도 거둔다.
    final removing = loadAll().where((c) => c.id == childId).firstOrNull;
    if (removing != null && !removing.isLocalDevice) {
      unawaited(_withdrawWrongCheckAccess(removing));
    }
    final slots = unlockedSlots;
    if (_prefs.getInt(StorageKeys.guardianUnlockedSlotsV1) != slots) {
      await _prefs.setInt(StorageKeys.guardianUnlockedSlotsV1, slots);
    }
    final list = loadAll().where((c) => c.id != childId).toList();
    await _saveAll(list);
  }
}
