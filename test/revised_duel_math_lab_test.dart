import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_math_question_factory.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/data/duel_math_distractors.dart';
import 'package:morpheusmath/features/duel/data/duel_online_bands.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

Iterable<HomeworkTreeNode> leaves(HomeworkTreeNode root) sync* {
  if (root.isLeaf) {
    yield root;
  } else {
    yield* root.children.expand(leaves);
  }
}

HomeworkTreeNode high(DuelMathScope scope) => DuelStageTrees.mathTree(
  scope: scope,
).singleWhere((node) => node.id == 'duel-elem:high');

void main() {
  test('actual async stage picker returns separately scoped trees', () async {
    final results = await Future.wait([
      DuelStageTrees.forSubject(HomeworkSubject.math),
      DuelStageTrees.forSubject(
        HomeworkSubject.math,
        mathScope: DuelMathScope.advanced,
      ),
    ]);
    final base = results[0].singleWhere((root) => root.id == 'duel-elem:high');
    final advanced = results[1].singleWhere(
      (root) => root.id == 'duel-elem:high',
    );
    expect(
      base.leafIds.toSet().intersection(advanced.leafIds.toSet()),
      isEmpty,
    );
    expect(base.leafIds, isNotEmpty);
    expect(advanced.leafIds, isNotEmpty);
  });

  test('new duel sampler isolates failed and unsupported sources', () {
    final paper = DuelMathQuestionFactory.buildModern(
      'elem:fixture',
      10,
      Random(21),
      [
        (_) => throw StateError('failed generator'),
        (_) => const ElemProblem(
          prompt: '아래 그래프를 보고 골라라.',
          answer: '1',
          choices: ['1', '2', '3', '4'],
          explanation: '',
        ),
        (_) => const ElemProblem(
          prompt: '정답이 같은 수인 두 보기를 거른다.',
          answer: '1/2',
          choices: ['1/2', '0.5', '2', '3'],
          explanation: '',
        ),
        (_) => const ElemProblem(
          prompt: '다항식의 성질을 증명하시오.',
          answer: 'x² + 1',
          explanation: '',
        ),
        (index) => ElemProblem(
          prompt: '다항식 x² + $index에서 상수항을 뺀 식은?',
          answer: 'x²',
          choices: const ['x²', 'x', '2x', '−x²', 'x² + 1'],
          explanation: '',
        ),
      ],
    );
    expect(paper, hasLength(10));
    expect(paper.every((q) => q.answerLabel == 'x²'), isTrue);
    expect(paper.every((q) => q.options.length == 5), isTrue);
  });

  test(
    'latest high subjects use curriculum trees and separate advanced scope',
    () {
      final basic = high(DuelMathScope.basic);
      final advanced = high(DuelMathScope.advanced);
      final mixed = high(DuelMathScope.mixed);
      for (final subject in ElemHighSubject.values) {
        final group = basic.children.singleWhere(
          (node) => node.titleKo == subject.label,
        );
        for (final leaf in leaves(group)) {
          final treeId = ElemHomework.treeIdOf(leaf.id)!;
          final found = ElemHomework.locate(treeId)!;
          expect(subject.unitIds, contains(found.unit.id));
          expect(found.grade, subject.grade);
          expect(found.tree.cycle, ElemCycle.foundation);
        }
      }
      final basicIds = leaves(basic).map((leaf) => leaf.id).toSet();
      final advancedIds = leaves(advanced).map((leaf) => leaf.id).toSet();
      expect(basicIds.intersection(advancedIds), isEmpty);
      expect(leaves(mixed).map((leaf) => leaf.id).toSet(), {
        ...basicIds,
        ...advancedIds,
      });
      expect(
        [...basicIds, ...advancedIds].where((id) => id.contains('h3-ai')),
        isEmpty,
      );
      final ladderIds = advancedIds.where(
        (id) => ElemAdvanced.parseStageId(ElemHomework.treeIdOf(id)!) != null,
      );
      expect(ladderIds, isNotEmpty);
      expect(
        DuelOnlineBand.values
            .expand(DuelOnlineBands.stageIds)
            .toSet()
            .intersection(advancedIds),
        isEmpty,
      );
    },
  );

  test(
    'all offered high math leaves produce a usable minimum custom paper',
    () {
      final offer = high(DuelMathScope.mixed);
      for (final leaf in leaves(offer)) {
        final id = leaf.id;
        for (final seed in [0, 31, 137]) {
          final paper = DuelQuestionFactory.build(
            subject: HomeworkSubject.math,
            stageIds: [id],
            count: DuelRepository.minQuestionCount,
            seed: seed,
          );
          expect(
            paper,
            hasLength(DuelRepository.minQuestionCount),
            reason: '$id seed=$seed',
          );
          expect(
            paper.map((q) => q.prompt).toSet(),
            hasLength(paper.length),
            reason: id,
          );
          for (final q in paper) {
            expect(q.options.length, inInclusiveRange(4, 5), reason: id);
            expect(
              q.options.toSet(),
              hasLength(q.options.length),
              reason: q.prompt,
            );
            final numbers = q.options
                .map(DuelMathDistractors.tryParseNumber)
                .whereType<double>();
            expect(
              numbers.toSet(),
              hasLength(numbers.length),
              reason: q.prompt,
            );
            expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
            expect(q.answerLabel, isNotEmpty);
            final restored = DuelQuestion.fromMap(q.toMap());
            expect(restored.answerLabel, q.answerLabel);
            expect(restored.options, q.options);
          }
        }
      }
    },
  );

  test(
    'advanced probability uses canonical separate ID and rejects bad level',
    () {
      final ladder = ElemAdvancedRegistry.forUnit('h3-prob')!;
      final probability = high(DuelMathScope.advanced).children.singleWhere(
        (n) => n.titleKo == ElemHighSubject.probability.label,
      );
      final valid = ElemHomework.stageIdOf(
        ElemAdvanced.stageId(ladder.treeId, 2),
      );
      expect(leaves(probability).map((n) => n.id), contains(valid));
      final invalid = ElemHomework.stageIdOf(
        ElemAdvanced.stageId(ladder.treeId, 6),
      );
      expect(
        DuelQuestionFactory.build(
          subject: HomeworkSubject.math,
          stageIds: [invalid],
        ),
        isEmpty,
      );
    },
  );
}
