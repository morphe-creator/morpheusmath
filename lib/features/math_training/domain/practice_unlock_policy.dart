import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 유형 선택형 연습에서 다음 칸 해금 기록을 남길지 공통으로 판단한다.
abstract final class PracticeUnlockPolicy {
  static bool recordsLevelUnlock({
    required String? typeId,
    required int questionCount,
    required MathGrade grade,
    bool perfectAccuracy = false,
    int minCount = 20,
  }) {
    if (typeId != null && typeId.trim().isNotEmpty) return false;
    if (questionCount < minCount) return false;
    return perfectAccuracy || grade == MathGrade.a || grade == MathGrade.s;
  }
}
