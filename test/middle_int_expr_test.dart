import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/number_line_movement_hint.dart';

void main() {
  test('M-INT-01 이 절댓값보다 앞에 배치', () {
    final ids = middleNumberSkillLevels.map((l) => l.id).toList();
    expect(ids.indexOf('M-INT-01'), greaterThanOrEqualTo(0));
    expect(ids.indexOf('M-ABS-01'), greaterThanOrEqualTo(0));
    expect(
      ids.indexOf('M-INT-01'),
      lessThan(ids.indexOf('M-ABS-01')),
    );
    expect(
      ids.indexOf('M-ABS-01'),
      lessThan(ids.indexOf('M-ADD-01')),
    );
  });

  test('M-INT-01 개념 dual 다페이지', () {
    final pages = MiddleNumberTheoryPages.pagesFor('M-INT-01');
    expect(pages.length, greaterThanOrEqualTo(6));
    final j = pages.join();
    expect(j.contains('해발') && j.contains('해저'), isTrue);
    expect(j.contains('이익') && j.contains('손해'), isTrue);
    expect(j.contains('앞') && j.contains('뒤'), isTrue);
    expect(j.contains('수직선'), isTrue);
    expect(j.contains('영하') && j.contains('지하'), isTrue);
    expect(j.contains('절댓값'), isTrue);
    expect(pages.any((p) => p.contains('__DIAGRAM:mint01_')), isTrue);
    expect(
      MiddleNumberTheoryPages.headerTitle('M-INT-01').contains('기준'),
      isTrue,
    );
  });

  test('M-INT-01 주관식 문제 생성 (음수 답 포함)', () {
    final gen = MathProblemGenerator();
    final ps = gen.generate('M-INT-01', 16);
    expect(ps.length, 16);
    var neg = 0;
    for (final p in ps) {
      expect(p.question.trim(), isNotEmpty);
      expect(p.answer.trim(), isNotEmpty);
      expect(p.explanation.length, greaterThan(10));
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      // 주관식: 객관식 번호 보기 없음
      expect(p.question.contains('\n1. '), isFalse);
      expect(p.multipleChoiceGridLayout, isFalse);
      if (p.answer.startsWith('-')) neg++;
    }
    expect(neg, greaterThan(3));
  });

  test('M-INT-01 작은 정수 자리는 0에서 출발하는 수직선', () {
    final back = parseMiddleIntegerNumberLine(
      question: '출발 위치를 0, 앞 방향을 양수로 할 때,\n뒤로 4 걸음 간 위치를 정수로 나타내면?',
      answer: '-4',
      levelId: 'M-INT-01',
    );
    expect(back, isNotNull);
    expect(back!.start, 0);
    expect(back.end, -4);
    expect(back.isRight, isFalse);

    final money = parseMiddleIntegerNumberLine(
      question: '손익이 없을 때를 0 으로 할 때,\n12000원 손해인 경우를 정수로 나타내면?',
      answer: '-12000',
      levelId: 'M-INT-01',
    );
    expect(money, isNull);
  });
}
