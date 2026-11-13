import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('M-DIV-04 정수 3~5항 나눗셈', () {
    test('S등급 정의 7초', () {
      final level =
          middleNumberSkillLevels.firstWhere((e) => e.id == 'M-DIV-04');
      expect(level.sGradeSeconds, 7.0);
      expect(level.effectiveSGradeSeconds, 7.0);
    });

    test('개념이 왼쪽부터 DualPane 6페이지이다', () {
      final pages = MiddleNumberTheoryPages.pagesFor('M-DIV-04');
      expect(pages.length, greaterThanOrEqualTo(6));
      for (final p in pages.where((p) => !p.startsWith('__DIAGRAM:'))) {
        expect(DualPaneText.tryParse(p), isNotNull);
      }
      final j = pages.join();
      expect(j.contains('왼쪽부터'), isTrue);
      expect(j.contains('음수') && (j.contains('홀수') || j.contains('짝수')), isTrue);
      expect(j.contains('0으로'), isTrue);
      expect(
        MiddleNumberTheoryPages.headerTitle('M-DIV-04').contains('왼쪽부터'),
        isTrue,
      );
    });

    test('문항은 3~5항이고 DualPane 해설이다', () {
      final gen = MiddleIntegerGenerator();
      final ps = gen.generate('M-DIV-04', 18);
      expect(ps.length, 18);
      var has3 = false;
      var has4 = false;
      var has5 = false;
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        expect(p.question.contains('√'), isFalse);
        expect(p.question.contains('÷'), isTrue);
        expect(p.question.contains('\n1. '), isFalse, reason: p.question);
        final n = '÷'.allMatches(p.question).length;
        expect(n, inInclusiveRange(2, 4), reason: p.question);
        if (n == 2) has3 = true;
        if (n == 3) has4 = true;
        if (n == 4) has5 = true;
        expect(int.tryParse(p.answer), isNotNull, reason: p.answer);
      }
      expect(has3, isTrue);
      expect(has4, isTrue);
      expect(has5, isTrue);
    });

    test('스펙 예시의 답이 맞다', () {
      final gen = MiddleIntegerGenerator();
      final ps = gen.generate('M-DIV-04', 40);
      final byQ = {for (final p in ps) p.question.replaceAll(' ', ''): p};
      const expected = {
        '24÷6÷2=': '2',
        '24÷(−6)÷2=': '-2',
        '−36÷6÷(−2)=': '3',
        '−48÷(−4)÷(−3)=': '-4',
        '3÷(−1)÷(−1)=': '3',
        '6÷3÷1=': '2',
        '96÷(−8)÷(−3)÷2=': '2',
        '−72÷6÷(−3)÷(−2)=': '-2',
        '0÷(−2)÷(−4)=': '0',
        '−120÷(−5)÷3÷(−2)÷2=': '-2',
        '48÷(−6)÷(−4)÷2=': '1',
        '60÷(−5)÷3÷4=': '-1',
      };
      for (final e in expected.entries) {
        final p = byQ[e.key];
        expect(p, isNotNull, reason: '누락: ${e.key}');
        expect(p!.answer, e.value, reason: e.key);
      }
    });

    test('표준 생성기를 거쳐도 호도법이 끼지 않는다', () {
      final gen = MathProblemGenerator();
      final ps = gen.generate('M-DIV-04', 10);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.explanation.contains('라디안'), isFalse, reason: p.explanation);
        expect(p.explanation.contains('부채꼴'), isFalse, reason: p.explanation);
      }
    });
  });
}
