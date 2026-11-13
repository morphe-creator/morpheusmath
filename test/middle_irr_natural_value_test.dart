import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_irrational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  test('M-IRR-12·13 레벨과 개념정리가 있다', () {
    final ids = middleNumberSkillLevels.map((l) => l.id).toList();
    expect(ids.contains('M-IRR-12'), isTrue);
    expect(ids.contains('M-IRR-13'), isTrue);
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-12'), isTrue);
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-13'), isTrue);
    final t12 = MiddleIrrationalTheoryPages.pagesFor('M-IRR-12').join();
    expect(t12.contains('k²'), isTrue);
    expect(t12.contains('c+a') || t12.contains('c−a') || t12.contains('c-a'), isTrue);
    expect(t12.contains('나열'), isTrue);
    final t13 = MiddleIrrationalTheoryPages.pagesFor('M-IRR-13').join();
    expect(t13.contains('A/x') || t13.contains('a/x'), isTrue);
    expect(t13.contains('개수'), isTrue);
  });

  test('M-IRR-12 는 √(·+a)·√(a−·) 자연수 a 문제', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-12', 16);
    expect(ps.length, 16);
    expect(ps.map((p) => p.question).toSet().length, 16);
    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.question.contains('√'), isTrue);
      expect(int.tryParse(p.answer), isNotNull, reason: p.question);
      expect(int.parse(p.answer), greaterThan(0));
    }
    final j = ps.map((p) => p.question).join();
    expect(j.contains('가장 작은') || j.contains('가장 큰'), isTrue);
    expect(j.contains('번째'), isTrue);
  });

  test('M-IRR-12 √(a+8) 최소 a는 1', () {
    final gen = MathProblemGenerator();
    final hit = gen.generate('M-IRR-12', 40).where(
          (p) => p.question.contains('a+8') && p.question.contains('가장 작은'),
        );
    if (hit.isNotEmpty) {
      expect(hit.first.answer, '1');
    }
  });

  test('M-IRR-13 는 √(a/x)·√(ax) 의 x 개수·순서', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-13', 16);
    expect(ps.length, 16);
    expect(ps.map((p) => p.question).toSet().length, 16);
    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.question.contains('√'), isTrue);
      expect(int.tryParse(p.answer), isNotNull, reason: p.question);
      expect(int.parse(p.answer), greaterThan(0));
    }
    final j = ps.map((p) => p.question).join();
    expect(j.contains('/x') || j.contains('x)'), isTrue);
    expect(j.contains('개수') || j.contains('번째'), isTrue);
  });

  test('M-IRR-13 √(36/x) 개수는 4', () {
    final gen = MathProblemGenerator();
    final hit = gen.generate('M-IRR-13', 50).where(
          (p) => p.question.contains('36/x') && p.question.contains('개수'),
        );
    if (hit.isNotEmpty) {
      expect(hit.first.answer, '4');
    }
  });
}
