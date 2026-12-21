import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

final userProfileRoleRepositoryProvider = Provider<UserProfileRoleRepository>(
  (ref) => UserProfileRoleRepository(ref.watch(sharedPreferencesProvider)),
);

/// 프로필에서 고르는 사용자 역할(학생 / 부모 / 선생님).
enum UserProfileRole {
  student,
  guardian,
  teacher;

  String get id => name;

  String get labelKo => switch (this) {
        UserProfileRole.student => '학생',
        UserProfileRole.guardian => '부모',
        UserProfileRole.teacher => '선생님',
      };

  String get descriptionKo => switch (this) {
        UserProfileRole.student => '초1~고3 학년에 맞춰 학습·진단·생활기록부를 이용해요',
        UserProfileRole.guardian => '자녀(최대 3명)의 성적표와 학습 분석 리포트를 확인해요',
        UserProfileRole.teacher => '등록된 선생님·개발자 계정으로 학생관리와 숙제를 운영해요',
      };

  static UserProfileRole? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final r in values) {
      if (r.name == raw) return r;
    }
    return null;
  }
}

/// 7일 변경 쿨다운 적용 결과.
class ProfileRoleChangeResult {
  const ProfileRoleChangeResult({
    required this.applied,
    required this.blockedByCooldown,
    required this.remainingCooldown,
    required this.nextAllowedAt,
    required this.syncedDiagnostics,
  });

  final bool applied;
  final bool blockedByCooldown;
  final Duration remainingCooldown;
  final DateTime? nextAllowedAt;
  final bool syncedDiagnostics;
}

/// 프로필 역할(학생·부모·선생님) 및 학년 변경 + 7일 쿨다운 + 진단평가 연동 저장소.
class UserProfileRoleRepository {
  UserProfileRoleRepository(this._prefs);

  final SharedPreferences _prefs;

  /// 한 번 변경하면 7일 동안 재변경을 제한한다.
  static const Duration changeCooldown = Duration(days: 7);

  UserProfileRole? loadSavedRole() {
    return UserProfileRole.tryParse(
      _prefs.getString(StorageKeys.userProfileRoleV1),
    );
  }

  UserProfileRole loadRole() => loadSavedRole() ?? UserProfileRole.student;

  DateTime? lastChangedAt() {
    final raw = _prefs.getString(StorageKeys.userProfileRoleChangedAtV1);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  DateTime? nextAllowedAt() {
    final last = lastChangedAt();
    if (last == null) return null;
    return last.add(changeCooldown);
  }

  Duration remainingCooldown({DateTime? now}) {
    final next = nextAllowedAt();
    if (next == null) return Duration.zero;
    final clock = now ?? DateTime.now();
    final diff = next.difference(clock);
    return diff.isNegative ? Duration.zero : diff;
  }

  bool canChange({DateTime? now}) =>
      remainingCooldown(now: now) == Duration.zero;

  /// 로비·프로필 배지에 띄울 짧은 표시 문자열.
  /// 아무 역할·학년도 저장되지 않았으면 기존과 동일하게 '프로필'을 돌려준다.
  String displayBadgeKo() {
    final savedRole = loadSavedRole();
    final grade = LearnerGradeRepository(_prefs).load();
    if (savedRole == UserProfileRole.guardian) return '부모';
    if (savedRole == UserProfileRole.teacher) return '선생님';
    if (grade != null && grade != LearnerGradeChoice.none) {
      return grade.labelKo;
    }
    if (savedRole == UserProfileRole.student) return '학생';
    return '프로필';
  }

  /// 역할/학년을 저장한다.
  /// - 최초 1회 설정(기존 역할·학년 모두 없음)은 쿨다운을 걸지 않는다.
  /// - 기존 설정에서 실제로 역할 또는 학년이 바뀌면 7일 쿨다운을 기록한다.
  /// - 학생 학년이 새 학년으로 바뀌면 기존 과목 학습 점수는 보존한 채
  ///   진단평가 재응시·배치 키만 초기화해 새 학년에 맞춰 다시 볼 수 있게 한다.
  Future<ProfileRoleChangeResult> applySelection({
    required UserProfileRole role,
    LearnerGradeChoice? studentGrade,
    DateTime? now,
  }) async {
    final clock = now ?? DateTime.now();
    final gradeRepo = LearnerGradeRepository(_prefs);
    final prevRole = loadSavedRole();
    final prevGrade = gradeRepo.load();
    final hasExisting = prevRole != null || prevGrade != null;

    final nextGrade = role == UserProfileRole.student
        ? (studentGrade ?? prevGrade ?? LearnerGradeChoice.m1)
        : LearnerGradeChoice.none;

    final changed = prevRole != role || prevGrade != nextGrade;
    if (hasExisting && changed && !canChange(now: clock)) {
      return ProfileRoleChangeResult(
        applied: false,
        blockedByCooldown: true,
        remainingCooldown: remainingCooldown(now: clock),
        nextAllowedAt: nextAllowedAt(),
        syncedDiagnostics: false,
      );
    }

    await _prefs.setString(StorageKeys.userProfileRoleV1, role.id);
    await gradeRepo.save(nextGrade, now: clock);

    var syncedDiagnostics = false;
    if (role == UserProfileRole.student &&
        prevGrade != null &&
        prevGrade != nextGrade) {
      // 과목 학습 점수·오답노트는 유지하고 학년 귀속 진단평가 재응시·배치 키만 연동한다.
      await _prefs.remove(StorageKeys.entranceExamRetakeUsedV1);
      await _prefs.remove(StorageKeys.mathDiagnostic);
      await _prefs.remove(StorageKeys.studyPlanUnitDiagnosticFreeUsed);
      await _prefs.remove(StorageKeys.stagedReadingPlacementV1);
      syncedDiagnostics = true;
    }

    if (hasExisting && changed) {
      await _prefs.setString(
        StorageKeys.userProfileRoleChangedAtV1,
        clock.toIso8601String(),
      );
    }

    return ProfileRoleChangeResult(
      applied: true,
      blockedByCooldown: false,
      remainingCooldown: remainingCooldown(now: clock),
      nextAllowedAt: nextAllowedAt(),
      syncedDiagnostics: syncedDiagnostics,
    );
  }
}
