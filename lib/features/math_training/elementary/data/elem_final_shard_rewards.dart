import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Only the math subunit assessment grants one roll, including a miss.
abstract final class ElemFinalShardRewards {
  static const availableNote = '첫 S 등급에서 별빛 파편 추첨 1회';
  static const consumedNote = '별빛 파편 추첨 완료';

  static String _key(String stageId) => 'elem-final-shard::$stageId';
  static String _consumedKey(String stageId) => '${_key(stageId)}::consumed';

  static String mapNote(SharedPreferences? prefs, int grade, String stageId) {
    if (!GradeRewardPolicy.eligible(prefs, grade)) {
      return GradeRewardPolicy.reviewOnlyNote;
    }
    return prefs?.getBool(_consumedKey(stageId)) == true
        ? consumedNote
        : availableNote;
  }

  /// null = not eligible/already consumed; zero = a real roll that missed.
  static Future<int?> claim({
    required SharedPreferences prefs,
    required int contentGrade,
    required String stageId,
    required bool isS,
    required int submitted,
    required int questionCount,
    required Future<int> Function(String key) roll,
  }) async {
    if (!stageId.endsWith(ElemFinalAssessment.idSuffix) ||
        !isS ||
        questionCount <= 0 ||
        submitted != questionCount ||
        !GradeRewardPolicy.eligible(prefs, contentGrade)) {
      return null;
    }
    final consumed = _consumedKey(stageId);
    if (prefs.getBool(consumed) == true) return null;
    // SharedPreferences updates its local cache before the async write, which
    // also blocks simultaneous attempts on the same provider instance.
    if (!await prefs.setBool(consumed, true)) return null;
    return roll(_key(stageId));
  }
}
