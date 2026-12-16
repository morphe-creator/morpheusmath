/// 소단원평가 공용 보상 규칙(2026-12-10 결정).
///
/// - **기본 난이도**에서 S 등급 → **별빛 파편**(기존 추첨 그대로).
/// - **응용 이상 난이도**에서 S 등급 → **호롱의 구슬**([SubunitAssessmentRewards.orbAmount]개).
/// - 같은 소단원평가 세트의 보상은 한 번만(소비 키) · 「내 학년 이상 보상」 규칙([GradeRewardPolicy])은 그대로 따른다.
///
/// 새 소단원평가를 만들 때는 난이도([SubunitAssessmentTier])만 고르면 보상 종류 · 안내 글 · 받은 글이 모두 여기서 정해진다.
library;

/// 소단원평가 난이도. 기본 / 응용 / 심화(수능형 · 상위권).
enum SubunitAssessmentTier { basic, applied, advanced }

/// 보상 종류.
enum SubunitAssessmentRewardKind { shard, orb }

abstract final class SubunitAssessmentRewards {
  /// S 등급 구슬 보상 개수.
  static const int orbAmount = 1;

  /// 구슬 지급 기록 사유.
  static const String orbReason = 'subunit_assessment_s';

  /// 난이도 → 보상 종류. 기본은 파편, 응용 이상은 구슬.
  static SubunitAssessmentRewardKind kindOf(SubunitAssessmentTier tier) =>
      tier == SubunitAssessmentTier.basic
      ? SubunitAssessmentRewardKind.shard
      : SubunitAssessmentRewardKind.orb;

  /// 평가 시작 전에 보여 줄 안내 글.
  static String availableNote(SubunitAssessmentTier tier) =>
      kindOf(tier) == SubunitAssessmentRewardKind.shard
      ? '첫 S 등급에서 별빛 파편 추첨 1회'
      : '첫 S 등급에서 호롱의 구슬 $orbAmount개';

  /// 결과 화면에 보여 줄 받은 글. [amount]가 0 이하이면 빈 글.
  static String earnedText(SubunitAssessmentTier tier, int amount) {
    if (amount <= 0) return '';
    return kindOf(tier) == SubunitAssessmentRewardKind.shard
        ? 'S 등급 · 별빛파편 $amount개 획득'
        : 'S 등급 · 호롱의 구슬 $amount개 획득';
  }
}
