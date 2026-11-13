import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_theory_pages.dart';

void main() {
  group('중등 방정식 개념정리 커버리지·연관', () {
    test('M-EQ-01~13 전부 이론 있음', () {
      for (var n = 1; n <= 13; n++) {
        final id = 'M-EQ-${n.toString().padLeft(2, '0')}';
        expect(MiddleEquationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleEquationTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(3), reason: id);
        expect(
          MiddleEquationTheoryPages.headerTitle(id),
          isNot(equals('개념 정리')),
          reason: id,
        );
      }
    });

    test('M-INEQ-01~12 전부 이론 있음', () {
      for (var n = 1; n <= 12; n++) {
        final id = 'M-INEQ-${n.toString().padLeft(2, '0')}';
        expect(MiddleEquationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleEquationTheoryPages.pagesFor(id);
        expect(pages, isNotEmpty, reason: id);
      }
    });

    test('각 방정식 이론에 연결·예제 표현', () {
      for (var n = 1; n <= 13; n++) {
        final id = 'M-EQ-${n.toString().padLeft(2, '0')}';
        final j = MiddleEquationTheoryPages.pagesFor(id).join('\n');
        expect(
          j.contains('연결') || j.contains('앞에서') || j.contains('지금'),
          isTrue,
          reason: '$id needs organic link',
        );
        expect(j.contains('예제'), isTrue, reason: id);
        expect(
          j.contains('다음에') || j.contains('쓰이나'),
          isTrue,
          reason: '$id needs next link',
        );
      }
    });

    test('Lv2는 마무리 엔진으로 여러 레벨에 재등장', () {
      // 분배·양변x·분수·연립 이론이 Lv2(또는 계수 나누기)를 언급
      for (final id in ['M-EQ-04', 'M-EQ-03', 'M-EQ-05', 'M-EQ-08']) {
        final j = MiddleEquationTheoryPages.pagesFor(id).join();
        expect(
          j.contains('Lv2') || j.contains('계수'),
          isTrue,
          reason: id,
        );
      }
    });

    test('부등식은 방정식 루틴과의 대응을 명시', () {
      final scale = MiddleEquationTheoryPages.pagesFor('M-INEQ-05').join();
      expect(scale.contains('반전') || scale.contains('음수'), isTrue);
      final solve = MiddleEquationTheoryPages.pagesFor('M-INEQ-08').join();
      expect(
        solve.contains('방정식') || solve.contains('등식'),
        isTrue,
      );
    });
  });
}
