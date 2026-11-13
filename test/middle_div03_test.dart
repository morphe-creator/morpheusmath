import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('M-DIV-03 정수 2항 나눗셈', () {
    test('S등급 3초, 채점 간격 1초', () {
      final level = middleNumberSkillLevels.firstWhere((e) => e.id == 'M-DIV-03');
      expect(level.sGradeSeconds, 3.0);
      expect(level.effectiveSGradeSeconds, 3.0);
      expect(level.gradeStepSeconds, 1.0);
      expect(level.effectiveGradeStepSeconds, 1.0);
    });

    test('개념이 부호 먼저 DualPane 6페이지이다', () {
      final pages = MiddleNumberTheoryPages.pagesFor('M-DIV-03');
      expect(pages.length, greaterThanOrEqualTo(6));
      for (final p in pages.where((p) => !p.startsWith('__DIAGRAM:'))) {
        expect(DualPaneText.tryParse(p), isNotNull);
      }
      final j = pages.join();
      expect(j.contains('같은 부호'), isTrue);
      expect(j.contains('절댓값'), isTrue);
      expect(j.contains('0÷') || j.contains('0으로'), isTrue);
      expect(
        MiddleNumberTheoryPages.headerTitle('M-DIV-03').contains('부호를 보고'),
        isTrue,
      );
    });

    test('문항은 괄호 없는 2항이고 DualPane 해설이다', () {
      final gen = MiddleIntegerGenerator();
      final ps = gen.generate('M-DIV-03', 16);
      expect(ps.length, 16);
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        expect(p.question.contains('√'), isFalse);
        expect(p.question.contains('÷'), isTrue);
        expect('÷'.allMatches(p.question).length, 1, reason: p.question);
        expect(p.question.contains('\n1. '), isFalse, reason: p.question);
        expect(int.tryParse(p.answer), isNotNull, reason: p.answer);
        expect(p.question.contains('('), isFalse, reason: p.question);
      }
    });

    test('스펙 예시의 답이 맞다', () {
      final gen = MiddleIntegerGenerator();
      final ps = gen.generate('M-DIV-03', 40);
      final byQ = {for (final p in ps) p.question.replaceAll(' ', ''): p};
      const expected = {
        '−4÷4=': '-1',
        '18÷−3=': '-6',
        '−5÷−5=': '1',
        '42÷7=': '6',
        '−9÷1=': '-9',
        '7÷−1=': '-7',
        '−12÷−1=': '12',
        '−15÷15=': '-1',
        '−13÷−13=': '1',
        '0÷−6=': '0',
        '−72÷8=': '-9',
        '56÷−7=': '-8',
      };
      for (final e in expected.entries) {
        final p = byQ[e.key];
        expect(p, isNotNull, reason: '누락: ${e.key}');
        expect(p!.answer, e.value, reason: e.key);
      }
    });

    test('표준 생성기를 거쳐도 호도법이 끼지 않는다', () {
      final gen = MathProblemGenerator();
      final ps = gen.generate('M-DIV-03', 10);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.explanation.contains('라디안'), isFalse, reason: p.explanation);
        expect(p.explanation.contains('부채꼴'), isFalse, reason: p.explanation);
      }
    });
  });
}
