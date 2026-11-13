import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';

void main() {
  final g = MathProblemGenerator();

  test('H-CPX-01 실수부·허수부 중심', () {
    final ps = g.generate('H-CPX-01', 20);
    expect(ps.length, 20);
    for (final p in ps) {
      expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      expect(p.explanation, isNotEmpty);
      // 곱셈·나눗셈 문제는 이 레벨에 없어야 함
      expect(p.question.contains('×'), isFalse, reason: p.question);
      expect(p.question.contains('÷'), isFalse);
    }
    expect(
      ps.any((p) => p.question.contains('실수부') || p.question.contains('허수부')),
      isTrue,
    );
  });

  test('H-CPX-02 덧셈·뺄셈', () {
    final ps = g.generate('H-CPX-02', 16);
    expect(ps.length, 16);
    // 허수부 계수 ±1 은 1 생략 (+i, −i / i, −i). +1i·−1i 금지
    final badOneI = RegExp(r'[+\-]1i|(?<![0-9])1i');
    for (final p in ps) {
      expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      expect(
        p.question.contains('+') || p.question.contains('−') || p.question.contains('-'),
        isTrue,
        reason: p.question,
      );
      expect(p.question.contains('켤레'), isFalse);
      expect(p.question.contains('|'), isFalse);
      expect(
        badOneI.hasMatch(p.question),
        isFalse,
        reason: '문제·보기에 1i 표기 금지: ${p.question}',
      );
        expect(
          badOneI.hasMatch(p.explanation),
          isFalse,
          reason: p.explanation,
        );
    }
  });

  test('H-CPX-03 a,b 방정식', () {
    final ps = g.generate('H-CPX-03', 16);
    expect(ps.length, 16);
    for (final p in ps) {
      expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      expect(
        p.question.contains('a') || p.question.contains('b'),
        isTrue,
        reason: p.question,
      );
      expect(p.question.contains('x²'), isFalse);
    }
  });
}
