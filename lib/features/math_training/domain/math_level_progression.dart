import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// 수학 트리의 기본·심화 칸을 구분해 순차 해금을 계산한다.
bool isMathLevelUnlocked({
  required List<SkillLevelDefinition> levels,
  required int index,
  required bool unlockAll,
  required bool Function(String levelId) isCleared,
}) {
  if (unlockAll) return true;
  if (index < 0 || index >= levels.length) return false;

  final current = levels[index];
  // 이미 기록이 있는 칸은 지도 순서가 바뀌어도 다시 잠그지 않는다.
  if (isCleared(current.id)) return true;

  if (current.isAdvanced) {
    final parentId = current.advancedOf;
    if (parentId == null || !isCleared(parentId)) return false;

    // 상수함수와 항등함수를 함께 다루는 심화 칸은 두 기본 칸이 모두 선수다.
    if (current.id == 'H-FN-27-1') {
      return isCleared('H-FN-26') && isCleared('H-FN-27');
    }
    return true;
  }

  for (var previous = index - 1; previous >= 0; previous--) {
    final prerequisite = levels[previous];
    if (!prerequisite.implemented || prerequisite.isAdvanced) continue;
    return isCleared(prerequisite.id);
  }
  return true;
}
