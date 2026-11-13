import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_quadratic_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

List<String> eqIds() => [
      for (var n = 1; n <= 18; n++) 'M-EQ-${n.toString().padLeft(2, '0')}',
    ];

List<String> ineqIds() => [
      for (var n = 1; n <= 19; n++) 'M-INEQ-${n.toString().padLeft(2, '0')}',
    ];

void main() {
  group('중등 일차방정식·부등식 개념 정리 dual', () {
    test('M-EQ-01..18 · M-INEQ-01..19 hasTheory · 5+ dual · 제목', () {
      for (final id in [...eqIds(), ...ineqIds()]) {
        expect(MiddleEquationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleEquationTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(5), reason: '$id page count');
        var dual = 0;
        for (final p in pages) {
          expect(p.trim(), isNotEmpty, reason: id);
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
          dual++;
        }
        expect(dual, greaterThanOrEqualTo(5), reason: '$id dual count');
        final title = MiddleEquationTheoryPages.headerTitle(id);
        expect(title, isNot(equals('개념 정리')), reason: id);
      }
      expect(MiddleEquationTheoryPages.hasTheory('M-EQ-19'), isFalse);
      expect(MiddleEquationTheoryPages.hasTheory('M-INEQ-20'), isFalse);
      expect(MiddleEquationTheoryPages.pagesFor('M-EQ-19'), isEmpty);
    });

    test('사용자 문구에 캐럿 ^ 없음', () {
      for (final id in [...eqIds(), ...ineqIds()]) {
        final j = MiddleEquationTheoryPages.pagesFor(id).join('\n');
        expect(j.contains('^'), isFalse, reason: id);
      }
    });

    test('INEQ-05는 뒤집 또는 음수를 말한다', () {
      final j = MiddleEquationTheoryPages.pagesFor('M-INEQ-05').join();
      expect(j.contains('뒤집') || j.contains('음수'), isTrue);
    });

    test('개념이해 OX 정답은 한쪽으로 몰리지 않는다', () {
      var trueCount = 0;
      var falseCount = 0;
      for (final id in [...eqIds(), ...ineqIds()]) {
        for (final raw in MiddleEquationTheoryPages.pagesFor(id)) {
          final page = TheoryMcPage.tryParse(raw);
          if (page?.badge != '개념이해 · OX') continue;
          if (page!.correctIndex == 0) {
            trueCount++;
          } else {
            falseCount++;
          }
        }
      }
      expect(trueCount, greaterThan(0));
      expect(falseCount, greaterThan(0));
      expect((trueCount - falseCount).abs(), lessThanOrEqualTo(5));
    });

    test('M-INEQ-11·18 OX는 유형별 예제 1번의 식을 반복하지 않는다', () {
      for (final id in ['M-INEQ-11', 'M-INEQ-18']) {
        final pages = MiddleEquationTheoryPages.pagesFor(id);
        final parsed = pages.map(TheoryMcPage.tryParse).whereType<TheoryMcPage>();
        final ox = parsed.firstWhere((page) => page.badge == '개념이해 · OX');
        final example = parsed.firstWhere(
          (page) => page.badge.startsWith('유형별 예제'),
        );
        expect(ox.stem, isNot(equals(example.stem)), reason: id);
      }
    });

    test('M-QUAD-01은 MiddleEquationTheoryPages가 위임한다', () {
      expect(MiddleEquationTheoryPages.hasTheory('M-QUAD-01'), isTrue);
      expect(MiddleQuadraticEquationTheoryPages.hasTheory('M-QUAD-01'), isTrue);
      final viaEq = MiddleEquationTheoryPages.pagesFor('M-QUAD-01');
      final viaQ = MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-01');
      expect(viaEq, isNotEmpty);
      expect(viaEq, equals(viaQ));
      expect(MiddleEquationTheoryPages.headerTitle('M-QUAD-01'),
          equals(MiddleQuadraticEquationTheoryPages.headerTitle('M-QUAD-01')));
    });
  });
}
