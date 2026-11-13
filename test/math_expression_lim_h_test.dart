import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

void main() {
  group('lim 정규화 · h(x) 인식', () {
    test('lim (x→1) h(x) → lim_{x→1} h(x)', () {
      final n = MathExpressionDisplay.normalizeMathExpression(
        'lim (x→1) h(x) = 2',
      );
      expect(n, contains('lim_{x→1}'));
      expect(n, contains('h(x)'));
      expect(n.contains('f(x)h(x)'), isFalse);
    });

    test('lim_{x→a} h(x) 패턴이 정규식에 잡힘', () {
      const expr = 'lim_{x→2} h(x) = 3';
      final m = MathExpressionDisplay.limRegexForTest.allMatches(expr).toList();
      expect(m, isNotEmpty);
      expect(m.first.group(1), 'x→2');
      expect(m.first.group(2)?.trim(), 'h(x)');
    });

    test('두 조건 줄: f 와 h 가 각각 매칭', () {
      const expr =
          '조건 ①  lim_{x→1} f(x) = 0\n'
          '조건 ②  lim_{x→1} h(x) = 2';
      final matches =
          MathExpressionDisplay.limRegexForTest.allMatches(expr).toList();
      expect(matches.length, greaterThanOrEqualTo(2));
      final ofs = matches.map((m) => (m.group(2) ?? '').trim()).toList();
      expect(ofs, contains('f(x)'));
      expect(ofs, contains('h(x)'));
      expect(ofs.any((o) => o.contains('f(x)h')), isFalse);
    });

    test('미분계수 정의의 중첩 괄호 분수도 lim 아래첨자와 함께 매칭', () {
      const expr = 'lim_{h→0} (f(a+h)−f(a))/h';
      final matches =
          MathExpressionDisplay.limRegexForTest.allMatches(expr).toList();
      expect(matches, hasLength(1));
      expect(matches.single.group(1), 'h→0');
      expect(matches.single.group(2), '(f(a+h)−f(a))/h');
    });

    test('중괄호로 묶은 극한 대상도 lim 아래에 함께 매칭', () {
      const expr = 'lim_{x→a} {f(x)+g(x)}=A+B';
      final matches =
          MathExpressionDisplay.limRegexForTest.allMatches(expr).toList();
      expect(matches, hasLength(1));
      expect(matches.single.group(1), 'x→a');
      expect(matches.single.group(2), '{f(x)+g(x)}');
    });

    test('접근값 없는 설명용 lim은 극한값으로 읽히게 정규화', () {
      final n = MathExpressionDisplay.normalizeMathExpression('lim = f(a)');
      expect(n, '극한값 = f(a)');
    });
  });
}
