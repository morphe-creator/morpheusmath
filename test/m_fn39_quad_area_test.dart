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

  test('M-FN-39 스킬트리 표시 레벨은 M-FN-37 다음', () {
    expect(middleLinearFunctionLevelIds.contains('M-FN-39'), isTrue);
    // 표시 Lv 숫자는 레벨이 끼워지면 바뀌므로 ID 순서로 확인한다.
    const order = middleLinearFunctionLevelIds;
    expect(order.indexOf('M-FN-39'), order.indexOf('M-FN-37') + 1);
    expect(
      middleFunctionDisplayLevel('M-FN-39'),
      order.indexOf('M-FN-39') + 1,
    );
  });

  test('개념 DualPane 6페이지', () {
    expect(MiddleFunctionLinearTheoryPages.hasTheory('M-FN-39'), isTrue);
    final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-39');
    expect(
      pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
      greaterThanOrEqualTo(6),
    );
    expect(pages, contains('__DIAGRAM:mfn_oapb__'));
    expect(
      MiddleFunctionLinearTheoryPages.headerTitle('M-FN-39').contains('사각형'),
      isTrue,
    );
  });

  test('정수 직접입력·분수 객관식 DualPane', () {
    final ps = gen.generate('M-FN-39', 21);
    expect(ps.length, 21);
    expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
    for (final p in ps) {
      expect(p.functionExtras?.kind, FunctionQuizKind.twoLineQuadArea);
      expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(p.explanation.contains('신발끈'), isFalse);
      expect(p.explanation.contains('좌표 다각형'), isFalse);
    }
  });

  test('유형 집중학습 꼭짓점·경계·음수', () {
    expect(linearProblemTypesFor('M-FN-39'), isNotEmpty);
    final verts = gen.generate('M-FN-39', 8, typeId: 'vertices');
    expect(verts, isNotEmpty);
    for (final p in verts) {
      expect(p.question.contains('OAPB') || p.question.contains('OAPB'), isTrue);
    }
    final bound = gen.generate('M-FN-39', 4, typeId: 'boundary');
    for (final p in bound) {
      expect(p.question.contains('꼭짓점'), isTrue);
      expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
    }
    final abs = gen.generate('M-FN-39', 6, typeId: 'abs');
    expect(abs, isNotEmpty);
    for (final p in abs) {
      expect(p.explanation.contains('절댓값') || p.question.contains('절댓값'), isTrue);
    }
  });

  test('그래프는 주관식 아래·객관식 오른탭', () {
    final ints = gen.generate('M-FN-39', 8, typeId: 'vertices');
    final subjective = ints.where((p) => !p.question.contains('\n1.')).toList();
    expect(subjective, isNotEmpty);
    for (final p in subjective) {
      expect(functionGraphPrefersLeft(p), isTrue);
    }
    final frac = gen.generate('M-FN-39', 6, typeId: 'frac');
    for (final p in frac) {
      expect(p.question.contains('\n1.'), isTrue);
      expect(functionGraphShowsOnRightTab(p), isTrue);
    }
  });
}
