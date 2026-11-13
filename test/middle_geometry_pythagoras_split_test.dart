import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_math_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

String _simplifiedRadical(int n) {
  var outside = 1;
  var inside = n;
  var factor = 2;
  while (factor * factor <= inside) {
    if (inside % (factor * factor) == 0) {
      outside *= factor;
      inside ~/= factor * factor;
    } else {
      factor++;
    }
  }
  return outside == 1 ? '√$inside' : '$outside√$inside';
}

String _correctOption(String question, String answer) {
  final options = RegExp(
    r'^\d+\. (.+)$',
    multiLine: true,
  ).allMatches(question).map((m) => m.group(1)!.trim()).toList();
  return options[int.parse(answer) - 1];
}

List<String> _optionsOf(String question) {
  return RegExp(
    r'^\d+\. (.+)$',
    multiLine: true,
  ).allMatches(question).map((m) => m.group(1)!.trim()).toList();
}

/// 보기 문자열의 제곱값. 2√5와 √20은 둘 다 20이다.
int? _squareValue(String text) {
  final plain = RegExp(r'^(\d+)$').firstMatch(text);
  if (plain != null) {
    final n = int.parse(plain.group(1)!);
    return n * n;
  }
  final bare = RegExp(r'^√(\d+)$').firstMatch(text);
  if (bare != null) return int.parse(bare.group(1)!);
  final coef = RegExp(r'^(\d+)√(\d+)$').firstMatch(text);
  if (coef != null) {
    final outside = int.parse(coef.group(1)!);
    final inside = int.parse(coef.group(2)!);
    return outside * outside * inside;
  }
  return null;
}

bool _treeHas(List<HomeworkTreeNode> nodes, String id) {
  for (final node in nodes) {
    if (node.id == id) return true;
    if (_treeHas(node.children, id)) return true;
  }
  return false;
}

HomeworkTreeNode? _parentOf(List<HomeworkTreeNode> nodes, String id) {
  for (final node in nodes) {
    if (node.children.any((child) => child.id == id)) return node;
    final nested = _parentOf(node.children, id);
    if (nested != null) return nested;
  }
  return null;
}

void main() {
  test('피타고라스1은 중2, 피타고라스2는 중3 2학기', () {
    final m2 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle2Term2,
    );
    final pyth1 = m2.firstWhere((lane) => lane.title == '피타고라스1');
    expect(pyth1.levelIds, ['M-GEO-34', 'M-GEO-35']);
    expect(m2.expand((lane) => lane.levelIds), isNot(contains('M-GEO-36')));
    expect(m2.expand((lane) => lane.levelIds), isNot(contains('M-GEO-67')));

    final m3 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle3Term2,
    );
    expect(m3.first.title, '피타고라스2');
    // M-GEO-82(피타고라스 심화)는 2026-11-12 잠금 칸으로 줄 끝에 붙였다.
    expect(m3.first.levelIds, ['M-GEO-67', 'M-GEO-36', 'M-GEO-82']);
    expect(m3.map((lane) => lane.title), contains('삼각비'));

    expect(curriculumPlacementFor('M-GEO-34')?.course, '중2 수학');
    expect(curriculumPlacementFor('M-GEO-35')?.unit, '피타고라스1');
    expect(curriculumPlacementFor('M-GEO-67')?.course, '중3 수학');
    expect(curriculumPlacementFor('M-GEO-36')?.unit, '피타고라스2');
  });

  test('피타고라스1 개념과 문항에는 제곱근 기호가 없다', () {
    for (final id in ['M-GEO-34', 'M-GEO-35']) {
      final theory = MiddleGeometryTheoryPages.pagesFor(id).join('\n');
      expect(theory, isNot(contains('√')), reason: id);
      final problems = MiddleGeometryProblemGenerator().generate(id, 40);
      for (final problem in problems) {
        expect(
          problem.question,
          isNot(contains('√')),
          reason: problem.question,
        );
        expect(
          problem.explanation,
          isNot(contains('√')),
          reason: problem.explanation,
        );
      }
    }
    expect(
      MiddleGeometryTheoryPages.pagesFor('M-GEO-34').join('\n'),
      contains('자연수'),
    );
  });

  test('피타고라스2 길이는 간단히 한 제곱근이고 자연수 세 변이 아니다', () {
    final problems = MiddleGeometryProblemGenerator().generate('M-GEO-67', 80);
    final types = <String>{};
    for (final problem in problems) {
      final extras = problem.geometryExtras!;
      final type = extras.labels.last;
      types.add(type);
      final correct = _correctOption(problem.question, problem.answer);
      final sides = extras.markedSides;
      final expected = switch (type) {
        't1' => _simplifiedRadical(
          int.parse(sides[2]) * int.parse(sides[2]) -
              int.parse(sides[0]) * int.parse(sides[0]),
        ),
        _ => _simplifiedRadical(
          int.parse(sides[0]) * int.parse(sides[0]) +
              int.parse(sides[1]) * int.parse(sides[1]),
        ),
      };
      expect(correct, expected, reason: problem.question);
      expect(correct, contains('√'), reason: problem.question);
      expect(problem.question, contains('간단히'), reason: problem.question);
      final correctSquare = _squareValue(correct);
      expect(correctSquare, isNotNull, reason: problem.question);
      final sameValue = _optionsOf(problem.question)
          .where((option) => _squareValue(option) == correctSquare)
          .toList();
      expect(sameValue, contains(correct), reason: problem.question);
      for (final option in sameValue) {
        if (option == correct) continue;
        expect(
          option,
          '√$correctSquare',
          reason: '간단히 하지 않은 꼴만 같은 값으로 둘 수 있습니다. ${problem.question}',
        );
      }
      expect(DuelMathQuestionFactory.isUsable(problem), isTrue);
    }
    expect(types, {'t0', 't1', 't2', 't3'});
    final theory = MiddleGeometryTheoryPages.pagesFor('M-GEO-67').join('\n');
    expect(theory, contains('√13'));
    expect(theory, contains('2√5'));
    expect(theory, contains('예제'));
  });

  test('숙제 트리와 대결 트리가 피타고라스1·2를 같은 폴더에서 연다', () {
    final homework = HomeworkCurriculumTrees.mathTree();
    final duel = DuelStageTrees.mathTree();
    for (final id in ['M-GEO-34', 'M-GEO-35', 'M-GEO-67', 'M-GEO-36']) {
      expect(_treeHas(homework, id), isTrue, reason: '숙제 $id');
      expect(_treeHas(duel, id), isTrue, reason: '대결 $id');
      expect(middleGeometrySkillLevels.any((level) => level.id == id), isTrue);
    }
    expect(_parentOf(homework, 'M-GEO-34')?.titleKo, '피타고라스');
    expect(
      _parentOf(homework, 'M-GEO-67')?.id,
      _parentOf(homework, 'M-GEO-34')?.id,
    );
    expect(
      _parentOf(homework, 'M-GEO-36')?.id,
      _parentOf(homework, 'M-GEO-34')?.id,
    );

    for (final id in ['M-GEO-34', 'M-GEO-35', 'M-GEO-67', 'M-GEO-36']) {
      final questions = DuelMathQuestionFactory.build(id, generateCount: 16);
      expect(questions, isNotEmpty, reason: id);
    }
    final integerDuel = DuelMathQuestionFactory.build(
      'M-GEO-34',
      generateCount: 16,
    );
    for (final question in integerDuel) {
      expect(question.prompt, isNot(contains('√')), reason: question.prompt);
    }
    final rootDuel = DuelMathQuestionFactory.build(
      'M-GEO-67',
      generateCount: 16,
    );
    expect(rootDuel.any((question) => question.prompt.contains('√')), isTrue);
  });
}
