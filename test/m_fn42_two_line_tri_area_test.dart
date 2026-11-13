import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_linear_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/linear_problem_types.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  final gen = FunctionProblemGenerator();

  test('M-FN-42 스킬트리 표시 레벨은 M-FN-41 다음', () {
    expect(middleLinearFunctionLevelIds.contains('M-FN-42'), isTrue);
    // 표시 Lv 숫자는 레벨이 끼워지면 바뀌므로 ID 순서로 확인한다.
    const order = middleLinearFunctionLevelIds;
    expect(order.indexOf('M-FN-42'), order.indexOf('M-FN-41') + 1);
    expect(
      middleFunctionDisplayLevel('M-FN-42'),
      order.indexOf('M-FN-42') + 1,
    );
  });

  test('개념 DualPane 5페이지', () {
    expect(MiddleFunctionLinearTheoryPages.hasTheory('M-FN-42'), isTrue);
    final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-42');
    expect(
      pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
      greaterThanOrEqualTo(5),
    );
    expect(pages, contains('__DIAGRAM:mfn_two_tri__'));
    expect(
      MiddleFunctionLinearTheoryPages.headerTitle('M-FN-42').contains('삼각형'),
      isTrue,
    );
  });

  test('정수 직접입력·분수 객관식 DualPane', () {
    final ps = gen.generate('M-FN-42', 18);
    expect(ps.length, 18);
    expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
    for (final p in ps) {
      expect(p.functionExtras?.kind, FunctionQuizKind.twoLineTriArea);
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(p.explanation.contains('신발끈'), isFalse);
      expect(p.explanation.contains('원–직선'), isFalse);
    }
  });

  test('유형 집중학습 y축·x축·음수·분수', () {
    expect(linearProblemTypesFor('M-FN-42'), isNotEmpty);
    final yAxis = gen.generate('M-FN-42', 6, typeId: 'y_axis');
    expect(yAxis, isNotEmpty);
    for (final p in yAxis) {
      expect(p.question.contains('y축'), isTrue);
      expect(p.question.contains('y='), isTrue);
      expect(multipleChoiceOptionCount(p), isNull);
    }
    final xAxis = gen.generate('M-FN-42', 6, typeId: 'x_axis');
    expect(xAxis, isNotEmpty);
    for (final p in xAxis) {
      expect(p.question.contains('x축'), isTrue);
    }
    final abs = gen.generate('M-FN-42', 6, typeId: 'abs');
    expect(abs, isNotEmpty);
    for (final p in abs) {
      expect(p.question.contains('\n1.'), isTrue);
    }
    final frac = gen.generate('M-FN-42', 6, typeId: 'frac');
    expect(frac, isNotEmpty);
    for (final p in frac) {
      expect(p.question.contains('\n1.'), isTrue);
    }
  });

  test('주관식 그래프는 문제 아래, 객관식은 오른쪽 탭', () {
    final ints = gen.generate('M-FN-42', 8, typeId: 'y_axis');
    for (final p in ints) {
      expect(functionGraphPrefersLeft(p), isTrue);
    }
    final frac = gen.generate('M-FN-42', 6, typeId: 'frac');
    for (final p in frac) {
      expect(p.question.contains('\n1.'), isTrue);
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    }
  });
}
