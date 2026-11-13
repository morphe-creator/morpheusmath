import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('M-DIV-02 괄호 3~5항 나눗셈', () {
    test('개념이 왼쪽부터 계산 DualPane을 담는다', () {
      final pages = MiddleNumberTheoryPages.pagesFor('M-DIV-02');
      expect(pages.length, greaterThanOrEqualTo(6));
      for (final p in pages.where((p) => !p.startsWith('__DIAGRAM:'))) {
        expect(DualPaneText.tryParse(p), isNotNull);
      }
      final j = pages.join();
      expect(j.contains('왼쪽부터'), isTrue);
      expect(j.contains('24÷(6÷2)') || j.contains('24÷3=8'), isTrue);
      expect(j.contains('÷1') || j.contains('1로 나누'), isTrue);
      expect(j.contains('0으로'), isTrue);
      expect(j.contains('음수') && (j.contains('홀수') || j.contains('짝수')), isTrue);
      expect(
        MiddleNumberTheoryPages.headerTitle('M-DIV-02').contains('왼쪽부터'),
        isTrue,
      );
    });

    test('문항은 3~5항이고 각 단계 몫이 정수이다', () {
      final gen = MiddleIntegerGenerator();
      final ps = gen.generate('M-DIV-02', 18);
      expect(ps.length, 18);
      var has3 = false;
      var has4 = false;
      var has5 = false;
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        expect(p.question.contains('√'), isFalse);
        expect(p.question.contains('÷'), isTrue);
        final n = '÷'.allMatches(p.question).length;
        expect(n, inInclusiveRange(2, 4), reason: p.question);
        if (n == 2) has3 = true;
        if (n == 3) has4 = true;
        if (n == 4) has5 = true;
        expect(int.tryParse(p.answer), isNotNull, reason: p.answer);
        expect(p.explanation.contains('왼쪽부터') || p.explanation.contains('÷'), isTrue);
      }
      expect(has3, isTrue);
      expect(has4, isTrue);
      expect(has5, isTrue);
    });

    test('표준 생성기를 거쳐도 호도법이 끼지 않는다', () {
      final gen = MathProblemGenerator();
      final ps = gen.generate('M-DIV-02', 10);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.explanation.contains('라디안'), isFalse, reason: p.explanation);
      }
    });

    test('스펙 예시의 답이 맞고 객관식이 아니다', () {
      final gen = MiddleIntegerGenerator();
      final ps = gen.generate('M-DIV-02', 80);
      final byQ = {for (final p in ps) p.question.replaceAll(' ', ''): p};
      const expected = {
        '(24)÷(-6)÷(2)=': '-2',
        '(-36)÷(6)÷(-2)=': '3',
        '(-48)÷(-4)÷(-3)=': '-4',
        '(-8)÷(1)÷(1)=': '-8',
        '(5)÷(-1)÷(1)=': '-5',
        '(-7)÷(-1)÷(-1)=': '-7',
        '(-72)÷(-6)÷(3)÷(-2)=': '-2',
        '(96)÷(-8)÷(-3)÷(2)=': '2',
        '(0)÷(-8)÷(7)÷(-5)=': '0',
        '(-120)÷(-5)÷(3)÷(-2)÷(2)=': '-2',
        '(-48)÷(-6)÷(4)÷(2)=': '1',
        '(60)÷(-5)÷(3)÷(4)=': '-1',
      };
      for (final e in expected.entries) {
        final p = byQ[e.key];
        expect(p, isNotNull, reason: '누락: ${e.key}');
        expect(p!.answer, e.value, reason: e.key);
        expect(p.question.contains('\n1. '), isFalse, reason: e.key);
      }
    });
  });
}
