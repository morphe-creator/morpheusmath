import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';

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
            !highRationalDuelHoldIds.contains(level.id) &&
            !DuelStageTrees.noQuestionHoldIds.contains(level.id))
          level.id,
    };
    final expectedAdvanced = {
      for (final level in allSkillLevels)
        if (level.implemented &&
            level.isAdvanced &&
            !highRationalDuelHoldIds.contains(level.id) &&
            !DuelStageTrees.noQuestionHoldIds.contains(level.id))
          level.id,
    };

    Set<String> legacyOnly(Set<String> ids) =>
        ids.where((id) => !ElemHomework.isElemStage(id)).toSet();
    expect(legacyOnly(basic), expectedBasic);
    expect(legacyOnly(advanced), expectedAdvanced);
    expect(legacyOnly(mixed), expectedBasic.union(expectedAdvanced));
    expect(basic.where(ElemHomework.isElemStage), isNotEmpty);
    expect(advanced.where(ElemHomework.isElemStage), isNotEmpty);
    expect(basic.intersection(advanced), isEmpty);
    final previousLabIds = {
      for (final row in ElemHomework.unlinkedTrees())
        ElemHomework.stageIdOf(row.tree.id),
    };
    expect(previousLabIds, hasLength(60));
    expect(mixed, containsAll(previousLabIds));
    expect(mixed, unorderedEquals({...basic, ...advanced}));
    for (final id in basic.where(ElemHomework.isElemStage)) {
      expect(ElemHomework.treeOf(id)!.cycle, ElemCycle.foundation, reason: id);
    }
    for (final id in advanced.where(ElemHomework.isElemStage)) {
      final parsed = ElemAdvanced.parseStageId(ElemHomework.treeIdOf(id)!);
      if (parsed == null) {
        expect(ElemHomework.treeOf(id)!.cycle, ElemCycle.applied, reason: id);
      } else {
        final (anchor, level) = parsed;
        final ladder = ElemAdvancedRegistry.forTree(anchor);
        expect(
          ladder?.steps.any((step) => step.level.number == level),
          isTrue,
          reason: id,
        );
      }
    }
    for (final heldId in {
      ...highRationalDuelHoldIds,
      ...DuelStageTrees.noQuestionHoldIds,
    }) {
      expect(mixed, isNot(contains(heldId)));
    }
  });
}
