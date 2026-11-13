import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_continuity_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('고등 라우팅·카탈로그 보수', () {
    test('H-GEO-67~74 생성기가 문항을 낸다', () {
      final gen = MathProblemGenerator();
      for (final n in [67, 68, 69, 70, 71, 72, 73, 74]) {
        final id = 'H-GEO-${n.toString().padLeft(2, '0')}';
        final qs = gen.generate(id, 3);
        expect(qs.length, greaterThanOrEqualTo(2), reason: id);
        for (final q in qs) {
          expect(DualPaneText.tryParse(q.explanation), isNotNull, reason: id);
        }
      }
    });

    test('복소수·행렬 개념이 카탈로그에 있다', () {
      expect(MathTheoryPagesCatalog.hasTheory('H-CPX-01'), isTrue);
      expect(MathTheoryPagesCatalog.hasTheory('H-CPX-15'), isTrue);
      expect(MathTheoryPagesCatalog.hasTheory('H-MAT-01'), isTrue);
      expect(MathTheoryPagesCatalog.hasTheory('H-MAT-10'), isTrue);
      expect(MathTheoryPagesCatalog.pagesFor('H-CPX-01'), isNotEmpty);
      expect(MathTheoryPagesCatalog.pagesFor('H-MAT-03'), isNotEmpty);
    });

    test('연속 6~10 설명은 요점 복사가 아니고 반말', () {
      final kind = RegExp(r'(습니다|입니다|됩니다|합니다|세요|해요|예요)');
      for (final id in [
        'H-CONT-06',
        'H-CONT-07',
        'H-CONT-08',
        'H-CONT-09',
        'H-CONT-10',
      ]) {
        final pages = HighCalculusContinuityTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(4), reason: id);
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          final pane = DualPaneText.tryParse(p)!;
          final left = pane.left.replaceAll(RegExp(r'\s+'), '');
          final right = pane.right.replaceAll(RegExp(r'\s+'), '');
          expect(right.startsWith(left) && left.length > 40, isFalse, reason: id);
          expect(kind.hasMatch(pane.right), isFalse, reason: id);
        }
      }
    });

    test('다항식1 설명은 반말 DualPane', () {
      final pages = HighPolynomialTheoryPages.pagesFor('H-POLY-01');
      expect(pages.length, greaterThanOrEqualTo(4));
      for (final p in pages) {
        final pane = DualPaneText.tryParse(p);
        expect(pane, isNotNull);
        expect(
          RegExp(r'(습니다|입니다|됩니다|합니다|세요|해요|예요)').hasMatch(pane!.right),
          isFalse,
        );
      }
    });
  });
}
