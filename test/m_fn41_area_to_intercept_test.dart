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

  test('M-FN-41 스킬트리 표시 레벨은 M-FN-40 다음', () {
    expect(middleLinearFunctionLevelIds.contains('M-FN-41'), isTrue);
    // 표시 Lv 숫자는 레벨이 끼워지면 바뀌므로 ID 순서로 확인한다.
    const order = middleLinearFunctionLevelIds;
    expect(order.indexOf('M-FN-41'), order.indexOf('M-FN-40') + 1);
    expect(
      middleFunctionDisplayLevel('M-FN-41'),
      order.indexOf('M-FN-41') + 1,
    );
  });

  test('개념 DualPane 5페이지', () {
    expect(MiddleFunctionLinearTheoryPages.hasTheory('M-FN-41'), isTrue);
    final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-41');
    expect(
      pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
      greaterThanOrEqualTo(5),
    );
    expect(pages, contains('__DIAGRAM:mfn_tri_int__'));
    expect(
      MiddleFunctionLinearTheoryPages.headerTitle('M-FN-41').contains('절편'),
      isTrue,
    );
  });

  test('정수 직접입력·부호 객관식 DualPane', () {
    final ps = gen.generate('M-FN-41', 15);
    expect(ps.length, 15);
    expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
    expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
    for (final p in ps) {
      expect(p.functionExtras?.kind, FunctionQuizKind.areaToIntercept);
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('라디안'), isFalse);
      expect(p.explanation.contains('신발끈'), isFalse);
      expect(p.explanation.contains('원–직선'), isFalse);
    }
  });

  test('유형 집중학습 크기·방향·부호부족·분수', () {
    expect(linearProblemTypesFor('M-FN-41'), isNotEmpty);
    final mag = gen.generate('M-FN-41', 6, typeId: 'mag');
    expect(mag, isNotEmpty);
    for (final p in mag) {
      expect(p.question.contains('\n1.'), isFalse);
      expect(int.tryParse(p.answer), isNotNull);
      expect(multipleChoiceOptionCount(p), isNull);
    }
    final signX = gen.generate('M-FN-41', 6, typeId: 'sign_x');
    expect(signX, isNotEmpty);
    for (final p in signX) {
      expect(p.question.contains('x절편'), isTrue);
      expect(p.question.contains('\n1.'), isTrue);
      expect(
        p.question.contains('우상향') || p.question.contains('우하향'),
        isTrue,
      );
    }
    final missing = gen.generate('M-FN-41', 4, typeId: 'missing');
    expect(missing, isNotEmpty);
    for (final p in missing) {
      expect(p.question.contains('\n1.'), isTrue);
      expect(p.explanation.contains('부호'), isTrue);
    }
    final frac = gen.generate('M-FN-41', 6, typeId: 'frac');
    expect(frac, isNotEmpty);
    for (final p in frac) {
      expect(p.question.contains('\n1.'), isTrue);
      expect(p.question.contains('/'), isTrue);
    }
  });

  test('부호 객관식 그래프는 오른쪽 탭', () {
    final signed = gen.generate('M-FN-41', 8, typeId: 'sign_x');
    for (final p in signed) {
      expect(functionGraphPrefersLeft(p), isFalse);
      if (p.functionExtras?.showGraph == true) {
        expect(functionGraphShowsOnRightTab(p), isTrue);
      }
    }
    final mag = gen.generate('M-FN-41', 6, typeId: 'mag');
    for (final p in mag) {
      expect(functionGraphPrefersLeft(p), isFalse);
    }
  });
}
