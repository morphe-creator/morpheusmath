import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_irrational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  test('M-IRR-14 개념이 √(n²)=|n| 과 구간 벗기기를 담는다', () {
    expect(middleNumberSkillLevels.any((l) => l.id == 'M-IRR-14'), isTrue);
    expect(MiddleIrrationalTheoryPages.hasTheory('M-IRR-14'), isTrue);
    final j = MiddleIrrationalTheoryPages.pagesFor('M-IRR-14').join();
    expect(j.contains('|n|') || j.contains('절댓값'), isTrue);
    expect(j.contains('a−5') || j.contains('a-5'), isTrue);
    expect(j.contains('덧셈') || j.contains('|x|'), isTrue);
  });

  test('M-IRR-14 문항에 구간 조건과 덧셈 객관식이 있다', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-IRR-14', 16);
    expect(ps.length, 16);
    expect(ps.map((p) => p.question).toSet().length, 16);
    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
    }
    final j = ps.map((p) => '${p.question}\n${p.explanation}').join();
    expect(j.contains('|n|') || j.contains('절댓값'), isTrue);
    expect(j.contains('일 때'), isTrue);
    expect(ps.any((p) => p.question.contains('\n1. ')), isTrue);
    expect(
      ps.any((p) => p.question.contains('√(a²)') || p.question.contains('√(a²)+')),
      isTrue,
    );
  });
}
