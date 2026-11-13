import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';

void main() {
  group('M-FN-03 정비례·반비례', () {
    test('개념이 비·곱·제곱 DualPane과 정·반비례 그림을 담는다', () {
      // M-FN-03(뜻)과 M-FN-47(그래프 비교)로 나뉘었다. 두 레벨을 합쳐 6쪽 이상.
      final pages = MiddleFunctionTheoryPages.pagesFor('M-FN-03');
      final graphPages = MiddleFunctionTheoryPages.pagesFor('M-FN-47');
      expect(pages, contains('__DIAGRAM:mfn_proportional__'));
      expect(pages, contains('__DIAGRAM:mfn_inverse__'));
      final duals = pages.where((p) => !p.startsWith('__DIAGRAM:')).toList();
      expect(duals.length, greaterThanOrEqualTo(4));
      expect(
        duals.length +
            graphPages.where((p) => !p.startsWith('__DIAGRAM:')).length,
        greaterThanOrEqualTo(6),
      );
      for (final p in duals) {
        expect(DualPaneText.tryParse(p), isNotNull);
      }
      final j = pages.join();
      expect(j.contains('정비례'), isTrue);
      expect(j.contains('반비례'), isTrue);
      // '한 줄' 요약은 분리 후 M-FN-47(그래프 비교) 쪽에 있다.
      expect((j + graphPages.join()).contains('한 줄'), isTrue);
      expect(j.contains('y/x'), isTrue);
      expect(j.contains('xy') || j.contains('x y'), isTrue);
    });

    test('문항은 개념 객관식이고 DualPane 해설이다', () {
      final gen = FunctionProblemGenerator();
      final ps = gen.generate('M-FN-03', 16);
      expect(ps.length, 16);
      for (final p in ps) {
        expect(p.functionExtras?.kind, isNot(FunctionQuizKind.slopeProportional));
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        expect(
          p.explanation.contains('정비례') ||
              p.explanation.contains('반비례') ||
              p.explanation.contains('제곱'),
          isTrue,
          reason: p.explanation,
        );
      }
    });

    test('표준 해설 래핑 뒤에도 고등 호도법이 끼지 않는다', () {
      final gen = MathProblemGenerator();
      final ps = gen.generate('M-FN-03', 12);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.explanation.contains('라디안'), isFalse, reason: p.explanation);
        expect(p.explanation.contains('부채꼴'), isFalse, reason: p.explanation);
        expect(p.explanation.contains('ℓ = rθ'), isFalse, reason: p.explanation);
      }
    });
  });
}
