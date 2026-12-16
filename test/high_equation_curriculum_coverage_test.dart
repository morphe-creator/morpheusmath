import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/equation_skill_tree.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';

void main() {
  test('고등 방정식·부등식 23개 유형이 레벨·트리·이론·생성기에 연결된다', () {
    final expected = [
      for (var n = 1; n <= 23; n++) 'H-EQ-${n.toString().padLeft(2, '0')}',
    ];
    final levelIds = highEquationSkillLevels.map((level) => level.id).toList();
    final tree = equationSkillTreeSections
        .firstWhere((section) => section.branch == EquationSkillBranch.systemEquation)
        .levelIds;
    final generator = MathProblemGenerator();

    expect(levelIds, expected);
    expect(tree, expected);

    final requiredTokens = <String, String>{
      'H-EQ-01': 'x²',
      'H-EQ-02': '조립제법',
      'H-EQ-03': '부등식',
      'H-EQ-04': '행렬',
      'H-EQ-05': 'x²',
      'H-EQ-06': '|',
      'H-EQ-07': '|',
      'H-EQ-08': '|',
      'H-EQ-09': '|',
      'H-EQ-10': '|',
      'H-EQ-11': '/',
      'H-EQ-12': '/',
      'H-EQ-13': '/',
      'H-EQ-14': 'x',
      'H-EQ-15': 'x',
      'H-EQ-16': '조립제법',
      'H-EQ-17': '조립제법',
      'H-EQ-18': 'D',
      'H-EQ-19': 'α',
      'H-EQ-20': 'x축',
      'H-EQ-21': '접',
      'H-EQ-22': '꼭짓점',
      'H-EQ-23': '≤',
    };

    for (final id in expected) {
      expect(HighEquationTheoryPages.hasTheory(id), isTrue, reason: id);
      expect(curriculumPlacementFor(id), isNotNull, reason: id);
      final problems = generator.generate(id, 12);
      expect(problems.length, 12, reason: id);
      expect(
        problems.any((problem) => problem.question.contains(requiredTokens[id]!)),
        isTrue,
        reason: '$id에 교과과정 핵심 유형 표기가 없음',
      );
    }

    for (final id in expected.where((id) => id.compareTo('H-EQ-18') >= 0)) {
      for (final problem in generator.generate(id, 20)) {
        final options = RegExp(r'^\s*[1-4]\.\s*(.+)$', multiLine: true)
            .allMatches(problem.question)
            .map((match) => match.group(1)!.trim())
            .toList();
        expect(options.length, 4, reason: id);
        expect(options.toSet().length, 4, reason: id);
        final answer = int.tryParse(problem.answer);
        expect(answer, inInclusiveRange(1, 4), reason: id);
      }
    }
  });

  test('행렬 연립은 2022 공통수학1 범위 밖 심화로 안내한다', () {
    final placement = curriculumPlacementFor('H-EQ-04');
    expect(placement, isNotNull);
    expect(placement!.course, contains('교육과정 밖'));
    expect(placement.unit, contains('행렬'));
    expect(placement.note, contains('2022 개정'));
  });

  test('새 고등 방정식 레벨이 숙제와 대결 트리에 모두 노출된다', () {
    final expected = [for (var n = 18; n <= 23; n++) 'H-EQ-${n.toString().padLeft(2, '0')}'];
    final homeworkIds = [
      for (final node in MathHomeworkCatalog.byGrade()) ...node.leafIds,
    ];
    final duelIds = [
      for (final node in DuelStageTrees.mathTree()) ...node.leafIds,
    ];

    for (final id in expected) {
      expect(homeworkIds, contains(id), reason: '숙제 트리 누락: $id');
      expect(duelIds, contains(id), reason: '대결 트리 누락: $id');
    }
  });
}
