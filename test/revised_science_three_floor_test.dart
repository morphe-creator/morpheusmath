import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_science_selection.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

void main() {
  test('과학 대결·숙제는 같은 개정 단원을 제공하고 독립 문항만 쓴다', () {
    final duel = DuelStageTrees.scienceTree()
        .where((zone) => !zone.id.startsWith('duel-elective:'))
        .toList();
    final homework = HomeworkCurriculumTrees.scienceTree();
    Iterable<String> ids(List<HomeworkTreeNode> tree) =>
        tree.expand((group) => group.children.map((leaf) => leaf.id));
    expect(ids(duel), ids(homework));
    expect(ids(duel).toSet().length, 130); // 중등 23 + 고등 107
    for (final id in ids(duel)) {
      final items = DuelQuestionFactory.scienceItemsFor(id);
      expect(items, isNotEmpty, reason: id);
      expect(items.map((q) => q.id).toSet().length, items.length, reason: id);
      for (final item in items) {
        expect(item.choices.length, greaterThanOrEqualTo(2));
        expect(item.correctIndex, inInclusiveRange(0, item.choices.length - 1));
        expect(item.why, isNotEmpty, reason: item.id);
      }
    }
  });

  test('개정 물리와 화학을 섞은 대결이 문항/선택지 정보를 유지한다', () {
    const stages = ['PHY22-01', 'CHEM22-01'];
    final generated = DuelQuestionFactory.build(
      subject: HomeworkSubject.science,
      stageIds: stages,
      count: 10,
      seed: 315,
    );
    expect(generated, hasLength(10));
    for (final id in stages) {
      expect(generated.any((q) => q.id.startsWith(id)), isTrue);
    }
  });

  test('고등 과학 진단은 통합과학 공통만 출제하고 정확한 복습 ID를 준다', () {
    for (final grade in [
      LearnerGradeChoice.h1,
      LearnerGradeChoice.h2,
      LearnerGradeChoice.h3,
    ]) {
      final items = selectEntranceScienceItems(
        grade: grade,
        questionCount: 12,
        random: Random(40),
      );
      expect(items, hasLength(12));
      expect(items.where((q) => q.levelId.startsWith('SCI1-')), isNotEmpty);
      expect(items.where((q) => q.levelId.startsWith('SCI2-')), isNotEmpty);
      expect(items.map((q) => q.levelId).toSet(), hasLength(12));
      for (final q in items) {
        expect(q.openId, q.levelId);
        expect(RevisedScience3F.owns(q.levelId), isTrue);
      }
    }
  });
}
