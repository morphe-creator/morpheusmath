import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

void main() {
  group('근호 √ 파싱', () {
    test('√10 → radicand 10', () {
      const s = '√10';
      final p = MathExpressionDisplay.debugParseRadicalAt(s, 0);
      expect(p, isNotNull);
      expect(p!.radicand, '10');
      expect(p.end, s.length);
    });

    test('반지름 √10인 — 한글 앞에서 멈춤', () {
      const s = '반지름 √10인 원';
      final idx = s.indexOf('√');
      final p = MathExpressionDisplay.debugParseRadicalAt(s, idx);
      expect(p, isNotNull);
      expect(p!.radicand, '10');
      expect(s.substring(p.end), startsWith('인'));
    });

    test('2√2 계수 + 근호', () {
      const s = '2√2';
      final idx = s.indexOf('√');
      final p = MathExpressionDisplay.debugParseRadicalAt(s, idx);
      expect(p!.radicand, '2');
    });

    test('(x+5)²+(y-2)²=√10', () {
      const s = '(x+5)²+(y-2)²=√10';
      final idx = s.indexOf('√');
      final p = MathExpressionDisplay.debugParseRadicalAt(s, idx);
      expect(p!.radicand, '10');
    });

    test('√(a²+b²) 괄호', () {
      const s = '√(a²+b²)';
      final p = MathExpressionDisplay.debugParseRadicalAt(s, 0);
      expect(p!.radicand, 'a²+b²');
    });

    test('√x 한 글자', () {
      final p = MathExpressionDisplay.debugParseRadicalAt('√x', 0);
      expect(p!.radicand, 'x');
    });

    test('√(x^2+1) 묶인 식', () {
      final p = MathExpressionDisplay.debugParseRadicalAt('√(x^2+1)', 0);
      expect(p!.radicand, 'x^2+1');
    });

    test('√[3]{8} n제곱근', () {
      final p = MathExpressionDisplay.debugParseRadicalAt('√[3]{8}', 0);
      expect(p, isNotNull);
      expect(p!.radicand, '8');
      expect(p.rootIndex, '3');
    });

    test('∛8 세제곱근 기호', () {
      final p = MathExpressionDisplay.debugParseRadicalAt('∛8', 0);
      expect(p!.radicand, '8');
      expect(p.rootIndex, '3');
    });

    test('normalize: 루트10 → √(10)', () {
      final n = MathExpressionDisplay.normalizeMathExpression('루트10');
      expect(n, '√(10)');
      expect(
        MathExpressionDisplay.normalizeMathExpression('루트 안이 0 이상'),
        '루트 안이 0 이상',
      );
      expect(
        MathExpressionDisplay.normalizeMathExpression('루트(x − p)'),
        '√(x − p)',
      );
    });

    test('normalize: 전각 √１０ → √(10)', () {
      final n = MathExpressionDisplay.normalizeMathExpression('√１０');
      expect(n, '√(10)');
    });

    test('normalize: √2 · √x 묶음', () {
      expect(MathExpressionDisplay.normalizeMathExpression('√2'), '√(2)');
      expect(MathExpressionDisplay.normalizeMathExpression('√x'), '√(x)');
      expect(MathExpressionDisplay.normalizeMathExpression('2√2'), '2√(2)');
    });

    test('normalize: 이미 묶인 √(x^2+1) 은 그대로', () {
      const s = '√(x^2+1)';
      expect(MathExpressionDisplay.normalizeMathExpression(s), s);
    });

    test('normalize: sqrt(2) → √(2)', () {
      expect(MathExpressionDisplay.normalizeMathExpression('sqrt(2)'), '√(2)');
    });

    test('normalize: ∛8 → √[3](8)', () {
      expect(MathExpressionDisplay.normalizeMathExpression('∛8'), '√[3](8)');
    });

    test('normalize: 멱등', () {
      const s = '√2 + √(x+1)';
      final n = MathExpressionDisplay.normalizeMathExpression(s);
      expect(n, '√(2) + √(x+1)');
      expect(MathExpressionDisplay.normalizeMathExpression(n), n);
    });

    test('√완전제곱수 — 한글은 피제곱근이 아님', () {
      const s = '√완전제곱수';
      expect(MathExpressionDisplay.debugParseRadicalAt(s, 0), isNull);
    });

    test('√12=√(4×3)=2√3 세 근호', () {
      const s = '√12=√(4×3)=2√3';
      final a = MathExpressionDisplay.debugParseRadicalAt(s, 0)!;
      expect(a.radicand, '12');
      final b = MathExpressionDisplay.debugParseRadicalAt(
        s,
        s.indexOf('√', 1),
      )!;
      expect(b.radicand, '4×3');
      final c = MathExpressionDisplay.debugParseRadicalAt(
        s,
        s.lastIndexOf('√'),
      )!;
      expect(c.radicand, '3');
    });
  });

  group('여사건 위첨자 c', () {
    test('A^c · B^c → A^{c}', () {
      expect(
        MathExpressionDisplay.normalizeMathExpression('P(A^c)=1-P(A)'),
        'P(A^{c})=1-P(A)',
      );
      expect(MathExpressionDisplay.normalizeMathExpression('B^c'), 'B^{c}');
    });

    test('유니코드 Aᶜ → A^{c}', () {
      expect(
        MathExpressionDisplay.normalizeMathExpression('P(Aᶜ)=1−P(A)'),
        'P(A^{c})=1−P(A)',
      );
    });

    test('(A∪B)^c → (A∪B)^{c}', () {
      expect(
        MathExpressionDisplay.normalizeMathExpression('(A∪B)^c'),
        '(A∪B)^{c}',
      );
    });

    test('숫자 밑 2^c 는 여사건이 아님 (그대로 지수)', () {
      expect(MathExpressionDisplay.normalizeMathExpression('2^c'), '2^c');
    });

    test('이미 A^{c} 이면 그대로', () {
      expect(MathExpressionDisplay.normalizeMathExpression('A^{c}'), 'A^{c}');
    });
  });
}
