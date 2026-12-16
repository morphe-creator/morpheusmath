/// 심화 · 대단원 평가 클리어 보상(별빛 결정) 지급 + 「내 학년 이상」 판정.
///
/// - 심화 Lv 3 최초 클리어 +1, Lv 4 최초 클리어 +2([StarlightCrystalRewards]).
/// - 대단원 평가 난이도 중 최초 클리어 +1, 상 +2(하는 보상 없음).
/// - 콘텐츠 학년 < 내 학년이면 지급하지 않고 [GradeRewardPolicy.reviewOnlyNote]를 돌려준다(복습은 자유).
/// - 학년 미설정 · 선생님 · 개발자 계정은 막지 않는다.
library;

import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_crystal_wallet.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';

abstract final class ElemAdvancedRewards {
  /// 심화 한 회가 끝났을 때 부른다. 결과 화면에 보여 줄 글(받은 보상 또는 복습 전용 안내), 없으면 null.
  static Future<String?> claim({
    required SharedPreferences? prefs,
    required StarlightCrystalController crystals,
    required String treeId,
    required int level,
    required bool passed,
  }) async {
    if (!passed) return null;
    if (!GradeRewardPolicy.eligibleForId(prefs, treeId)) return GradeRewardPolicy.reviewOnlyNote;
    final reward = ElemAdvancedLevel.of(level)?.crystalReward ?? 0;
    if (reward <= 0) return null;
    final n = await crystals.claimAdvancedClear(stageId: treeId, level: level);
    return n > 0 ? '별빛 결정 +$n 획득!' : null;
  }

  /// 대단원 평가 한 회가 끝났을 때 부른다. 결과 화면 배지 글(난이도 · 보상 여부).
  static Future<String?> claimExam({
    required SharedPreferences? prefs,
    required StarlightCrystalController crystals,
    required String treeId,
    required ElemExamDifficulty difficulty,
    required bool passed,
  }) async {
    final head = '난이도 ${difficulty.labelKo}';
    if (!passed) return null;
    if (!GradeRewardPolicy.eligibleForId(prefs, treeId)) return GradeRewardPolicy.reviewOnlyNote;
    if (difficulty.crystalReward <= 0) return '$head 통과! (별빛 결정은 중 · 상에서)';
    final n = await crystals.claimUnitExamClear(treeId: treeId, difficultyId: difficulty.id);
    return n > 0 ? '$head 통과 · 별빛 결정 +$n 획득!' : '$head 통과 · 별빛 결정은 이미 받았어요';
  }
}
