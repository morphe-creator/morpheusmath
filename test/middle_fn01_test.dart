import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';

void main() {
  group('M-FN-01 좌표평면 구분', () {
    test('개념이 사분면·축·원점·반시계를 DualPane으로 담는다', () {
      final pages = MiddleFunctionTheoryPages.pagesFor('M-FN-01');
      expect(pages.length, greaterThanOrEqualTo(6));
      expect(pages, contains('__DIAGRAM:mfn_axes__'));
      expect(pages, contains('__DIAGRAM:mfn_quadrants__'));
      final duals = pages.where((p) => !p.startsWith('__DIAGRAM:')).toList();
      expect(duals.length, greaterThanOrEqualTo(6));
      for (final p in duals) {
        expect(DualPaneText.tryParse(p), isNotNull);
      }
      final j = pages.join();
      expect(j.contains('사분면'), isTrue);
      expect(j.contains('원점'), isTrue);
      expect(j.contains('x축'), isTrue);
      expect(j.contains('반시계'), isTrue);
      expect(j.contains('한 줄'), isTrue);
      expect(j.contains('√'), isFalse);
    });

    test('문항은 영역 선택과 점→구역이고 DualPane 해설이다', () {
      final gen = FunctionProblemGenerator();
      final ps = gen.generate('M-FN-01', 16);
      expect(ps.length, 16);
      var tap = 0;
      var mc = 0;
      for (final p in ps) {
        expect(p.question.contains('√'), isFalse, reason: p.question);
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        expect(
          p.explanation.contains('사분면') ||
              p.explanation.contains('축') ||
              p.explanation.contains('원점') ||
              p.explanation.contains('부호'),
          isTrue,
          reason: p.explanation,
        );
        expect(
          p.explanation.contains('라디안') || p.explanation.contains('부채꼴'),
          isFalse,
          reason: p.explanation,
        );
        if (p.functionExtras?.kind == FunctionQuizKind.planeRegion) {
          tap++;
        } else {
          mc++;
        }
      }
      expect(tap, greaterThan(0));
      expect(mc, greaterThan(0));
    });

    test('표준 해설 래핑 뒤에도 고등 호도법이 끼지 않는다', () {
      final gen = MathProblemGenerator();
      final ps = gen.generate('M-FN-01', 12);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.explanation.contains('라디안'), isFalse, reason: p.explanation);
        expect(p.explanation.contains('부채꼴'), isFalse, reason: p.explanation);
        expect(p.explanation.contains('ℓ = rθ'), isFalse, reason: p.explanation);
        expect(
          p.explanation.contains('사분면') ||
              p.explanation.contains('원점') ||
              p.explanation.contains('x축') ||
              p.explanation.contains('y축'),
          isTrue,
          reason: p.explanation,
        );
      }
    });
  });
}
