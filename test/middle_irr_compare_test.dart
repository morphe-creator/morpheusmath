import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_irrational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

void main() {
  test('무리수 대소비교는 수와 식 탭에서 응용 레벨 뒤에 온다', () {
    final irr = middleNumberSkillLevels
        .where((l) => l.id.startsWith('M-IRR-'))
        .toList();
    expect(irr.every((l) => l.tab == MathSkillTab.numbersAndExpressions), isTrue);
    final ids = irr.map((l) => l.id).toList();
    expect(ids.indexOf('M-IRR-14'), lessThan(ids.indexOf('M-IRR-08')));
    expect(ids.indexOf('M-IRR-08'), lessThan(ids.indexOf('M-IRR-11')));
  });

  test('M-IRR-08~11 개념이 DualPane이고 풀이 순서를 담는다', () {
    for (final id in ['M-IRR-08', 'M-IRR-09', 'M-IRR-10', 'M-IRR-11']) {
      expect(MiddleIrrationalTheoryPages.hasTheory(id), isTrue, reason: id);
      final pages = MiddleIrrationalTheoryPages.pagesFor(id);
      expect(pages.length, greaterThanOrEqualTo(6), reason: id);
      final j = pages.join();
      expect(j.contains('한 줄'), isTrue, reason: id);
      expect(RegExp(r'√[가-힣]').hasMatch(j), isFalse, reason: id);
    }
    expect(
      MiddleIrrationalTheoryPages.pagesFor('M-IRR-08').join().contains('1.4'),
      isTrue,
    );
    expect(
      MiddleIrrationalTheoryPages.pagesFor('M-IRR-09').join().contains('부호'),
      isTrue,
    );
    expect(
      MiddleIrrationalTheoryPages.pagesFor('M-IRR-10').join().contains('범위'),
      isTrue,
    );
    expect(
      MiddleIrrationalTheoryPages.pagesFor('M-IRR-11').join().contains('A−B') ||
          MiddleIrrationalTheoryPages.pagesFor('M-IRR-11').join().contains('차이'),
      isTrue,
    );
  });

  test('M-IRR-08~11 문항은 중복 보기 없이 dual 해설이다', () {
    final gen = MathProblemGenerator();
    for (final id in ['M-IRR-08', 'M-IRR-09', 'M-IRR-10', 'M-IRR-11']) {
      final n = 8;
      final ps = gen.generate(id, n);
      expect(ps.length, n, reason: id);
      expect(ps.map((p) => p.question).toSet().length, n, reason: id);
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        final q = p.question;
        if (q.contains('\n1. ')) {
          final lines = q.split('\n').where((l) => RegExp(r'^\d+\. ').hasMatch(l));
          expect(lines.length, 4, reason: q);
          expect(lines.toSet().length, 4, reason: '보기 중복: $q');
        }
      }
    }
  });
}
