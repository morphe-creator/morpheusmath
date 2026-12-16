/// 「내 학년 이상 보상」 공용 판정: 호롱의 구슬 · 별빛 결정 모두에 같이 쓴다.
///
/// - 학습·복습은 어느 학년 콘텐츠든 자유롭게 할 수 있다.
/// - 다만 **콘텐츠 학년 < 내 학년**(예: 중1 학생이 초5 콘텐츠)이면 구슬·별빛 결정 보상을 주지 않고
///   「복습 전용 · 내 학년 이상에서 보상 획득」 안내만 보여 준다.
/// - 학년 미설정(또는 「학년 없음」) · 선생님 · 개발자 계정은 막지 않는다(기존과 같다).
///
/// 학년 번호: 초1~초6 → 1~6, 중1~중3 → 7~9, 고1~고3 → 10~12.
/// 내 학년은 프로필의 [StorageKeys.learnerSchoolGrade]([LearnerGradeChoice])에서 읽는다.
library;

import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 콘텐츠 학년이 내 학년 이상이면(또는 둘 중 하나라도 모르면) 보상을 받을 수 있다.
bool isEligibleForGradeReward(int? contentGrade, int? userGrade) =>
    contentGrade == null || userGrade == null || contentGrade >= userGrade;

abstract final class GradeRewardPolicy {
  /// 보상이 없는 아래 학년 콘텐츠에 보여 줄 짧은 안내.
  static const String reviewOnlyNote = '복습 전용 · 내 학년 이상에서 보상 획득';

  /// 프로필 학년 → 번호(학년 없음 · 미설정은 null).
  static int? gradeNumberOf(LearnerGradeChoice? c) {
    if (c == null || c == LearnerGradeChoice.none) return null;
    // 저장 id(e1..e6, m1..m3, h1..h3)로 읽는다 — enum 순서가 바뀌어도 안전하다.
    final id = c.id;
    final n = id.length == 2 ? int.tryParse(id.substring(1)) : null;
    if (n == null) return null;
    return switch (id[0]) {
      'e' => n,
      'm' => 6 + n,
      'h' => 9 + n,
      _ => null,
    };
  }

  /// 학습소 트리·단계 id(`초5-혼합-01`, `초5-혼합-01/adv3`, `중1-…`, `고1-…`)의 학년 번호. 모르면 null.
  static int? contentGradeOfId(String id) {
    final m = _idGrade.firstMatch(id);
    if (m == null) return null;
    final n = int.parse(m[2]!);
    return switch (m[1]) {
      '초' => (n >= 1 && n <= 6) ? n : null,
      '중' => (n >= 1 && n <= 3) ? 6 + n : null,
      '고' => (n >= 1 && n <= 3) ? 9 + n : null,
      _ => null,
    };
  }

  static final _idGrade = RegExp(r'^(초|중|고)(\d)');

  /// 내 학년 번호(미설정 · 학년 없음이면 null).
  static int? userGradeFromPrefs(SharedPreferences prefs) =>
      gradeNumberOf(LearnerGradeChoice.tryParse(prefs.getString(StorageKeys.learnerSchoolGrade)));

  /// 선생님 · 개발자 계정은 학년 제한 없이 보상을 받는다(기존 동작 유지).
  static bool bypassFromPrefs(SharedPreferences prefs) {
    if (AdminConfig.isAdminFromPrefs(prefs)) return true;
    try {
      return TeacherEntitlement.canUseTeacherTools(AdminConfig.emailFromPrefs(prefs), prefs);
    } catch (_) {
      return false;
    }
  }

  /// [contentGrade] 콘텐츠를 끝냈을 때 구슬 · 별빛 결정을 받을 수 있는지. prefs를 모르면 막지 않는다.
  static bool eligible(SharedPreferences? prefs, int? contentGrade) {
    if (prefs == null || bypassFromPrefs(prefs)) return true;
    return isEligibleForGradeReward(contentGrade, userGradeFromPrefs(prefs));
  }

  /// 영어 단어 S등급 보상 안내(내 학년보다 낮은 단계 단어장).
  static const String wordTierNote = '내 학년 이상 단어에서 호롱의 구슬을 받을 수 있어요';

  /// 영어 단어 S등급 구슬을 단어장(단계 + id)마다 한 번만 주기 위한 키.
  static String wordSOrbDedupeKey(GradeBand tier, String themeId) => 'word_s_${tier.name}_$themeId';

  /// 영어 단어장 단계(초급=초등 · 중급=중등 · 고급=고등)별 구슬 보상 판정(순수 함수).
  ///
  /// - 학년 미설정(null) · 선생님 · 개발자(호출 쪽에서 처리): 모두 가능.
  /// - 초1~초6: 초급 · 중급 · 고급.
  /// - 중1~중3: 중급 · 고급(초급 제외).
  /// - 고1~고3: 중급(중등 필수어휘는 양이 많아 포함) · 고급(초급 제외).
  static bool isWordTierEligible({required int? userGrade, required GradeBand tier}) {
    if (userGrade == null) return true;
    if (userGrade <= 6) return true;
    return tier != GradeBand.elementary;
  }

  /// prefs 기준 영어 단어 S등급 구슬 판정. 선생님 · 개발자 · prefs 없음 · 학년 미설정은 막지 않는다.
  static bool wordTierEligible(SharedPreferences? prefs, GradeBand tier) {
    if (prefs == null || bypassFromPrefs(prefs)) return true;
    return isWordTierEligible(userGrade: userGradeFromPrefs(prefs), tier: tier);
  }

  /// 학습소 트리·단계 id 기준 판정.
  static bool eligibleForId(SharedPreferences? prefs, String id) => eligible(prefs, contentGradeOfId(id));
}
