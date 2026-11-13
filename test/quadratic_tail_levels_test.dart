import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_quadratic_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';

void main() {
  final gen = FunctionProblemGenerator();

  test('이차 뒷부분 표시 Lv: 43=12, 23=13, 45=19, 28=21, 38=22', () {
    expect(middleFunctionDisplayLevel('M-FN-43'), 12);
    expect(middleFunctionDisplayLevel('M-FN-23'), 13);
    expect(middleFunctionDisplayLevel('M-FN-44'), 15);
    expect(middleFunctionDisplayLevel('M-FN-45'), 19);
    expect(middleFunctionDisplayLevel('M-FN-46'), 20);
    expect(middleFunctionDisplayLevel('M-FN-28'), 21);
    expect(middleFunctionDisplayLevel('M-FN-38'), 22);
  });

  test('M-FN-43~46 이론 DualPane·문항 DualPane, 치역 단어 없음', () {
    for (final id in ['M-FN-43', 'M-FN-44', 'M-FN-45', 'M-FN-46']) {
      expect(MiddleFunctionQuadraticTheoryPages.hasTheory(id), isTrue);
      final pages = MiddleFunctionQuadraticTheoryPages.pagesFor(id);
      expect(pages.length, greaterThanOrEqualTo(3), reason: id);
      expect(pages.join().contains('치역'), isFalse, reason: id);
      final ps = gen.generate(id, 20);
      expect(ps.length, 20, reason: id);
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        expect(p.question.contains('치역'), isFalse, reason: p.question);
        expect(p.explanation.contains('치역'), isFalse);
      }
    }
  });

  test('M-FN-43 함숫값의 범위와 증가·감소', () {
    final ps = gen.generate('M-FN-43', 24);
    expect(ps.any((p) => p.question.contains('함숫값의 범위')), isTrue);
    expect(ps.any((p) => p.question.contains('감소')), isTrue);
  });

  test('M-FN-45 수평선·일차식 교점, 원 없음', () {
    final ps = gen.generate('M-FN-45', 20);
    expect(ps.any((p) => p.question.contains('y=') && p.question.contains('교점')), isTrue);
    for (final p in ps) {
      expect(p.question.contains('원'), isFalse);
    }
  });
}
