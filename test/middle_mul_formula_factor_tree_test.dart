import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_divisor_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  group('중등 수와 연산 · 곱셈공식&인수분해', () {
    test('약수·배수 행 뒤에 이어서 한 줄로 붙는다', () {
      expect(
        numbersOperationCategories,
        isNot(contains(OperationCategory.multiplicationFormulas)),
        reason: '별도 행이 아니라 약수·배수 행에 병합',
      );
      expect(
        numbersOperationCategories,
        contains(OperationCategory.divisorMultiple),
      );
      final row = middleLevelsForTab(MathSkillTab.numbersAndExpressions)
          .where(
            (l) =>
                l.category == OperationCategory.divisorMultiple ||
                l.category == OperationCategory.multiplicationFormulas,
          )
          .toList();
      final ordered = orderMiddleDivisorThenFormulas(row);
      expect(ordered.first.id, startsWith('M-DIVM-'));
      expect(
        ordered.last.category,
        OperationCategory.multiplicationFormulas,
      );
      final lastDivm = ordered.lastIndexWhere((l) => l.id.startsWith('M-DIVM-'));
      final firstFormula = ordered.indexWhere(
        (l) => l.category == OperationCategory.multiplicationFormulas,
      );
      expect(firstFormula, lastDivm + 1);
    });

    test('한 카테고리 · Lv1~12 연속 (교과순서·변형·ax²+bx+c·종합)', () {
      final levels = middleLevelsForTab(MathSkillTab.numbersAndExpressions)
          .where((l) => l.category == OperationCategory.multiplicationFormulas)
          .toList()
        ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));

      expect(levels.length, 12);
      expect(levels.map((l) => l.levelNumber).toList(),
          [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
      expect(levels.map((l) => l.id).toList(), [
        'M-POLY-12', // 1 공식
        'M-POLY-18', // 2 (x+a)(x+b)
        'M-POLY-13', // 3 활용 수 계산
        'M-POLY-19', // 4 활용 식 간단히
        'M-POLY-23', // 5 활용 곱셈공식의 변형(식의 값)
        'M-POLY-20', // 6 활용 두 근 제곱 합·차
        'M-POLY-14', // 7 공통인수
        'M-POLY-16', // 8 완전제곱 (합차보다 앞)
        'M-POLY-15', // 9 합차
        'M-POLY-17', // 10 (x±a)(x±b)
        'M-POLY-21', // 11 ax²+bx+c
        'M-POLY-22', // 12 인수분해 종합
      ]);
      for (final l in levels) {
        expect(l.tab, MathSkillTab.numbersAndExpressions);
        expect(l.gradeBand, GradeBand.middle);
        expect(l.implemented, isTrue);
      }
    });

    test('카테고리 라벨', () {
      expect(
        categoryLabelKo(OperationCategory.multiplicationFormulas),
        '곱셈공식&인수분해',
      );
    });

    test('각 레벨 문제 생성', () {
      final gen = MiddleIntegerGenerator();
      for (final id in [
        'M-POLY-12',
        'M-POLY-18',
        'M-POLY-13',
        'M-POLY-19',
        'M-POLY-23',
        'M-POLY-20',
        'M-POLY-14',
        'M-POLY-15',
        'M-POLY-16',
        'M-POLY-17',
        'M-POLY-21',
        'M-POLY-22',
      ]) {
        final ps = gen.generate(id, 6);
        expect(ps.length, 6, reason: id);
        for (final p in ps) {
          expect(multipleChoiceOptionCount(p), 4, reason: p.question);
          expect(p.explanation, isNotEmpty);
        }
      }
    });

    test('22 해설은 DualPane · 공통인수O/X 순서 요약', () {
      final gen = MiddleIntegerGenerator();
      final ps = gen.generate('M-POLY-22', 10);
      expect(ps.length, 10);
      for (final p in ps) {
        final dual = DualPaneText.tryParse(p.explanation);
        expect(dual, isNotNull, reason: p.question);
        expect(
          dual!.left.contains('공통인수O') || dual.left.contains('공통인수X'),
          isTrue,
          reason: dual.left,
        );
      }
      final joined = ps.map((p) => p.explanation).join('\n');
      expect(joined.contains('합차') || joined.contains('ac'), isTrue);
    });

    test('진도별 중3 1학기에 M-POLY-22가 들어간다', () {
      final ids = CurriculumProgressTree.lanesFor(
        CurriculumProgressTab.middle3Term1,
      ).expand((l) => l.levelIds).toList();
      expect(ids, contains('M-POLY-22'));
      expect(ids, contains('M-POLY-21'));
      expect(ids, contains('M-POLY-23'));
    });
  });
}
