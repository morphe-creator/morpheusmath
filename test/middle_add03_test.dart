import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_add_sub_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/number_line_movement_hint.dart';

(int, int) _pair(String q) {
  final m = RegExp(
    r'^\(?(-?\d+)\)? \+ \(?(-?\d+)\)?',
  ).firstMatch(q.trim());
  expect(m, isNotNull, reason: q);
  return (int.parse(m!.group(1)!), int.parse(m.group(2)!));
}

void main() {
  test('M-ADD-03 개념이 부호 먼저·같은/다른 부호·0·다이어그램을 담는다', () {
    final pages = MiddleAddSubTheoryPages.pagesFor('M-ADD-03');
    expect(pages.length, greaterThanOrEqualTo(6));
    final j = pages.join();
    expect(j.contains('부호'), isTrue);
    expect(j.contains('절댓값'), isTrue);
    expect(j.contains('같은 부호'), isTrue);
    expect(j.contains('다른 부호'), isTrue);
    expect(j.contains('a+(−a)=0') || j.contains('반대수'), isTrue);
    expect(j.contains('__DIAGRAM:madd03_same__'), isTrue);
    expect(j.contains('__DIAGRAM:madd03_opp__'), isTrue);
    expect(j.contains('문제 시작'), isTrue);
    expect(
      MiddleAddSubTheoryPages.headerTitle('M-ADD-03').contains('바로 계산'),
      isTrue,
    );
  });

  test('20문항이 모두 계산형이고 질문이 고유하며 정답이 a+b이다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-03', 20);
    expect(ps.length, 20);
    expect(ps.map((p) => p.question).toSet().length, 20);
    expect(ps.every((p) => !p.question.contains('\n1. ')), isTrue);
    for (final p in ps) {
      final pair = _pair(p.question);
      expect(int.parse(p.answer), pair.$1 + pair.$2, reason: p.question);
      expect(
        p.explanation.contains('절댓값') ||
            p.explanation.contains('부호') ||
            p.explanation.contains('상쇄') ||
            p.explanation.contains('0을 더해도'),
        isTrue,
        reason: p.explanation,
      );
    }
  });

  test('부호·위치 유형이 한 세션에 고르게 섞인다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-03', 30);
    final pairs = ps.map((p) => _pair(p.question)).toList();
    expect(pairs.any((e) => e.$1 > 0 && e.$2 > 0), isTrue, reason: '양수+양수');
    expect(pairs.any((e) => e.$1 < 0 && e.$2 < 0), isTrue, reason: '음수+음수');
    expect(
      pairs.any((e) => e.$1 > 0 && e.$2 < 0 && e.$1.abs() > e.$2.abs()),
      isTrue,
      reason: '양수 절댓값이 큰 +음수',
    );
    expect(
      pairs.any((e) => e.$1 > 0 && e.$2 < 0 && e.$1.abs() < e.$2.abs()),
      isTrue,
      reason: '음수 절댓값이 큰 양수+음수',
    );
    expect(
      pairs.any((e) => e.$1 < 0 && e.$2 > 0 && e.$1.abs() > e.$2.abs()),
      isTrue,
      reason: '음수 절댓값이 큰 음수+양수',
    );
    expect(
      pairs.any((e) => e.$1 < 0 && e.$2 > 0 && e.$1.abs() < e.$2.abs()),
      isTrue,
      reason: '양수 절댓값이 큰 음수+양수',
    );
    expect(pairs.any((e) => e.$1 + e.$2 == 0 && e.$1 != 0), isTrue, reason: '반대수');
    expect(pairs.any((e) => e.$1 == 0 || e.$2 == 0), isTrue, reason: '0 포함');
  });

  test('계산 문항 수직선이 첫 수→합과 일치한다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-03', 12);
    for (final p in ps) {
      final pair = _pair(p.question);
      final line = parseMiddleIntegerNumberLine(
        question: p.question,
        answer: p.answer,
        levelId: 'M-ADD-03',
      );
      expect(line, isNotNull, reason: p.question);
      expect(line!.start, pair.$1);
      expect(line.end, pair.$1 + pair.$2);
      expect(line.move, pair.$2.abs());
      expect(line.isRight, pair.$2 >= 0);
    }
  });
}
