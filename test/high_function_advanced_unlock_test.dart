import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_level_progression.dart';

void main() {
  final general = highFunctionSkillLevels
      .where((level) => level.category == OperationCategory.functionGeneral)
      .toList();

  test('advanced levels never block the next basic level', () {
    final cleared = <String>{};
    for (var index = 0; index < general.length; index++) {
      final level = general[index];
      if (level.isAdvanced) continue;
      expect(
        isMathLevelUnlocked(
          levels: general,
          index: index,
          unlockAll: false,
          isCleared: cleared.contains,
        ),
        isTrue,
        reason: level.id,
      );
      cleared.add(level.id);
    }
  });

  test('advanced level opens only after its explicit parent is cleared', () {
    for (var index = 0; index < general.length; index++) {
      final level = general[index];
      if (!level.isAdvanced || level.id == 'H-FN-27-1') continue;
      expect(
        isMathLevelUnlocked(
          levels: general,
          index: index,
          unlockAll: false,
          isCleared: (_) => false,
        ),
        isFalse,
        reason: level.id,
      );
      expect(
        isMathLevelUnlocked(
          levels: general,
          index: index,
          unlockAll: false,
          isCleared: (id) => id == level.advancedOf,
        ),
        isTrue,
        reason: level.id,
      );
    }
  });

  test('H-FN-27-1 requires both constant and identity function levels', () {
    final index = general.indexWhere((level) => level.id == 'H-FN-27-1');
    bool unlocked(Set<String> cleared) => isMathLevelUnlocked(
      levels: general,
      index: index,
      unlockAll: false,
      isCleared: cleared.contains,
    );

    expect(unlocked({'H-FN-27'}), isFalse);
    expect(unlocked({'H-FN-26'}), isFalse);
    expect(unlocked({'H-FN-26', 'H-FN-27'}), isTrue);
  });

  test('flat function lane skips H-FN-53 when opening H-FN-01', () {
    final firstRational = highFunctionSkillLevels.singleWhere(
      (level) => level.id == 'H-FN-01',
    );
    final lane = <SkillLevelDefinition>[...general, firstRational];
    final rationalIndex = lane.length - 1;

    expect(
      isMathLevelUnlocked(
        levels: lane,
        index: rationalIndex,
        unlockAll: false,
        isCleared: (id) => id == 'H-FN-30',
      ),
      isTrue,
    );
    expect(
      isMathLevelUnlocked(
        levels: lane,
        index: rationalIndex,
        unlockAll: false,
        isCleared: (id) => id == 'H-FN-53',
      ),
      isFalse,
    );
  });
}
