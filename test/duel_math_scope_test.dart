import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

void main() {
  Set<String> leaves(List<HomeworkTreeNode> roots) => {
    for (final root in roots) ...root.leafIds,
  };

  test('math duel scopes filter basic and advanced levels explicitly', () {
    final basic = leaves(DuelStageTrees.mathTree());
    final advanced = leaves(
      DuelStageTrees.mathTree(scope: DuelMathScope.advanced),
    );
    final mixed = leaves(DuelStageTrees.mathTree(scope: DuelMathScope.mixed));

    final expectedBasic = {
      for (final level in allSkillLevels)
        if (level.implemented &&
            !level.isAdvanced &&
            !highRationalDuelHoldIds.contains(level.id))
          level.id,
    };
    final expectedAdvanced = {
      for (final level in allSkillLevels)
        if (level.implemented &&
            level.isAdvanced &&
            !highRationalDuelHoldIds.contains(level.id))
          level.id,
    };

    expect(basic, expectedBasic);
    expect(advanced, expectedAdvanced);
    expect(mixed, expectedBasic.union(expectedAdvanced));
    expect(basic.intersection(advanced), isEmpty);
    for (final heldId in highRationalDuelHoldIds) {
      expect(mixed, isNot(contains(heldId)));
    }
  });
}
