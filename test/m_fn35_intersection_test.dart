import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_linear_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/linear_problem_types.dart';

void main() {
  final gen = FunctionProblemGenerator();

  test('M-FN-35 표시 레벨은 M-FN-34 다음', () {
    // 표시 Lv 숫자는 레벨이 끼워지면 바뀌므로 ID 순서로 확인한다.
    const order = middleLinearFunctionLevelIds;
    expect(order.indexOf('M-FN-35'), order.indexOf('M-FN-34') + 1);
    expect(
      middleFunctionDisplayLevel('M-FN-35'),
      order.indexOf('M-FN-35') + 1,
    );
  });

  test('개념 DualPane 6페이지', () {
    final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-35');
    expect(
      pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
      greaterThanOrEqualTo(6),
    );
    expect(pages, contains('__DIAGRAM:mfn_meet__'));
    expect(
      MiddleFunctionLinearTheoryPages.headerTitle('M-FN-35').contains('교점'),
      isTrue,
    );
  });

  test('객관식 DualPane · 고등 용어 없음', () {
    final ps = gen.generate('M-FN-35', 18);
    expect(ps.length, 18);
    expect(ps.any((p) => p.question.contains('교점')), isTrue);
    expect(ps.any((p) => p.question.contains('만나지 않는')), isTrue);
    for (final p in ps) {
      expect(p.functionExtras?.kind, FunctionQuizKind.lineIntersection);
      expect(p.question.contains('\n1.'), isTrue);
      expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(p.explanation.contains('신발끈'), isFalse);
    }
  });

  test('유형 집중학습 평행·음수·검산', () {
    expect(linearProblemTypesFor('M-FN-35').length, greaterThanOrEqualTo(6));
    final par = gen.generate('M-FN-35', 6, typeId: 'parallel');
    expect(par, isNotEmpty);
    for (final p in par) {
      expect(p.question.contains('만나지 않는'), isTrue);
    }
    final neg = gen.generate('M-FN-35', 8, typeId: 'neg');
    expect(neg, isNotEmpty);
    for (final p in neg) {
      expect(p.functionExtras!.graphPoint1, isNotNull);
      final pt = p.functionExtras!.graphPoint1!;
      expect(pt.x < 0 || pt.y < 0, isTrue, reason: p.question);
    }
    final same = gen.generate('M-FN-35', 4, typeId: 'same');
    for (final p in same) {
      expect(p.question.contains('무수히') || p.question.contains('같은 직선'), isTrue);
    }
  });

  test('그래프는 객관식 오른탭', () {
    final ps = gen.generate('M-FN-35', 8, typeId: 'equal');
    for (final p in ps) {
      expect(functionGraphShowsOnRightTab(p), isTrue);
      expect(p.functionExtras!.graphLines.length, 2);
    }
  });
}
