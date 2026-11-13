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

  test('M-FN-40 스킬트리 표시 레벨은 M-FN-39 다음', () {
    expect(middleLinearFunctionLevelIds.contains('M-FN-40'), isTrue);
    // 표시 Lv 숫자는 레벨이 끼워지면 바뀌므로 ID 순서로 확인한다.
    const order = middleLinearFunctionLevelIds;
    expect(order.indexOf('M-FN-40'), order.indexOf('M-FN-39') + 1);
    expect(
      middleFunctionDisplayLevel('M-FN-40'),
      order.indexOf('M-FN-40') + 1,
    );
  });

  test('개념 DualPane 5페이지', () {
    expect(MiddleFunctionLinearTheoryPages.hasTheory('M-FN-40'), isTrue);
    final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-40');
    expect(
      pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
      greaterThanOrEqualTo(5),
    );
    expect(pages, contains('__DIAGRAM:mfn_tri_int__'));
    expect(
      MiddleFunctionLinearTheoryPages.headerTitle('M-FN-40').contains('삼각형'),
      isTrue,
    );
  });

  test('정수 직접입력·분수 객관식 DualPane', () {
    final ps = gen.generate('M-FN-40', 15);
    expect(ps.length, 15);
    expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
    for (final p in ps) {
      expect(p.functionExtras?.kind, FunctionQuizKind.interceptTriangleArea);
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(p.explanation.contains('신발끈'), isFalse);
    }
  });

  test('유형 집중학습 절편·식·음수', () {
    expect(linearProblemTypesFor('M-FN-40'), isNotEmpty);
    final given = gen.generate('M-FN-40', 6, typeId: 'given');
    expect(given, isNotEmpty);
    for (final p in given) {
      expect(p.question.contains('x절편'), isTrue);
      expect(p.question.contains('\n1.'), isFalse);
    }
    final eq = gen.generate('M-FN-40', 6, typeId: 'equation');
    expect(eq, isNotEmpty);
    for (final p in eq) {
      expect(p.question.contains('y='), isTrue);
    }
    final abs = gen.generate('M-FN-40', 6, typeId: 'abs');
    for (final p in abs) {
      expect(p.explanation.contains('절댓값') || p.question.contains('절댓값'), isTrue);
    }
  });

  test('주관식 그래프는 문제 아래', () {
    final ps = gen.generate('M-FN-40', 8, typeId: 'given');
    for (final p in ps) {
      expect(functionGraphPrefersLeft(p), isTrue);
    }
    final frac = gen.generate('M-FN-40', 6, typeId: 'frac');
    for (final p in frac) {
      expect(p.question.contains('\n1.'), isTrue);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    }
  });
}
