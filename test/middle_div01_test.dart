import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('M-DIV-01 괄호 2항 나눗셈', () {
    test('개념이 부호·칸 수 DualPane을 담는다', () {
      final pages = MiddleNumberTheoryPages.pagesFor('M-DIV-01');
      expect(pages.length, greaterThanOrEqualTo(6));
      final duals = pages.where((p) => !p.startsWith('__DIAGRAM:')).toList();
      expect(duals.length, greaterThanOrEqualTo(6));
      for (final p in duals) {
        expect(DualPaneText.tryParse(p), isNotNull);
      }
      final j = pages.join();
      expect(j.contains('같은 부호') || j.contains('부호가 같으면'), isTrue);
      expect(j.contains('칸 수') || j.contains('절댓값'), isTrue);
      expect(j.contains('0으로'), isTrue);
      expect(j.contains('한 줄'), isTrue);
      expect(
        MiddleNumberTheoryPages.headerTitle('M-DIV-01').contains('괄호 2항'),
        isTrue,
      );
    });

    test('문항은 나누어떨어지고 DualPane 해설이다', () {
      final gen = MiddleIntegerGenerator();
      final ps = gen.generate('M-DIV-01', 16);
      expect(ps.length, 16);
      var compute = 0;
      var mc = 0;
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        expect(p.question.contains('√'), isFalse);
        if (p.question.contains('\n1. ')) {
          mc++;
        } else {
          compute++;
          expect(p.question.contains('÷'), isTrue, reason: p.question);
          expect(int.tryParse(p.answer), isNotNull, reason: p.answer);
        }
      }
      expect(compute, greaterThan(0));
      expect(mc, greaterThan(0));
    });

    test('표준 생성기를 거쳐도 호도법이 끼지 않는다', () {
      final gen = MathProblemGenerator();
      final ps = gen.generate('M-DIV-01', 12);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.explanation.contains('라디안'), isFalse, reason: p.explanation);
        expect(p.explanation.contains('부채꼴'), isFalse, reason: p.explanation);
      }
    });
  });
}
