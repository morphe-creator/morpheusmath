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

/// 줄을 합치거나 순서를 바꾼 트리에서, 예전 줄 순서로 이미 열려 있던 칸은
/// 계속 열어 둔다. [legacySegments]는 바꾸기 전의 줄(레벨 순서)들이다.
bool isMathLevelUnlockedByLegacyOrder({
  required String levelId,
  required List<List<SkillLevelDefinition>> legacySegments,
  required bool Function(String levelId) isCleared,
}) {
  for (final segment in legacySegments) {
    final index = segment.indexWhere((level) => level.id == levelId);
    if (index < 0) continue;
    if (isMathLevelUnlocked(
      levels: segment,
      index: index,
      unlockAll: false,
      isCleared: isCleared,
    )) {
      return true;
    }
  }
  return false;
}
