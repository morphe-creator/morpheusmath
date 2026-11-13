import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

void main() {
  group('유리함수 분수 분리 (f(x)= · 분자/분모 · +q)', () {
    test('f(x) = a/(x-p)+q  — 접두·분자·분모·접미 분리', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction(
        'f(x) = 2/(x-1)+3',
      );
      expect(s, isNotNull);
      expect(s!.prefix.trim(), 'f(x) =');
      expect(s.num, '2');
      expect(s.den, 'x-1');
      expect(s.suffix, '+3');
    });

    test('음수 a · 음수 q', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction(
        'f(x) = -1/(x+1)-1',
      );
      expect(s, isNotNull);
      expect(s!.prefix.contains('f(x)'), isTrue);
      expect(s.num, '-1');
      expect(s.den, 'x+1');
      expect(s.suffix, '-1');
    });

    test('q=0 이면 접미만 비움', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction('3/(x-2)');
      expect(s, isNotNull);
      expect(s!.prefix, isEmpty);
      expect(s.num, '3');
      expect(s.den, 'x-2');
      expect(s.suffix, isEmpty);
    });

    test('(ax-b)/(cx-d) 선형 유리', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction(
        '(2x-1)/(x+3)',
      );
      expect(s, isNotNull);
      expect(s!.prefix, isEmpty);
      expect(s.num, '2x-1');
      expect(s.den, 'x+3');
      expect(s.suffix, isEmpty);
    });

    test('분모 x 단독', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction('2/x+1');
      expect(s, isNotNull);
      expect(s!.num, '2');
      expect(s.den, 'x');
      expect(s.suffix, '+1');
    });

    test('분자에 f(x)= 이 흡수되지 않음', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction(
        'f(x) = 1/(x-0)+2',
      );
      expect(s, isNotNull);
      expect(s!.num.contains('f'), isFalse);
      expect(s.num, '1');
      expect(s.den, 'x-0');
      expect(s.suffix, '+2');
    });

    test('√2/2 — 근호는 분자 쪽', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction('√2/2');
      expect(s, isNotNull);
      expect(s!.num, '√(2)');
      expect(s.den, '2');
    });

    test('점-직선 거리 교과서형 √5/5 · 3√2/2 · 4√5/5', () {
      final a = MathExpressionDisplay.debugSplitFirstFraction('√5/5');
      expect(a, isNotNull);
      expect(a!.num, '√(5)');
      expect(a.den, '5');
      expect(a.prefix, isEmpty);
      expect(a.suffix, isEmpty);

      final b = MathExpressionDisplay.debugSplitFirstFraction('3√2/2');
      expect(b, isNotNull);
      expect(b!.num, '3√(2)');
      expect(b.den, '2');

      final c = MathExpressionDisplay.debugSplitFirstFraction('4√5/5');
      expect(c, isNotNull);
      expect(c!.num, '4√(5)');
      expect(c.den, '5');
    });

    test('|x-1|/(x-1) — 절댓값 분자 스택 분수', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction('|x-1|/(x-1)');
      expect(s, isNotNull);
      expect(s!.num, '|x-1|');
      expect(s.den, 'x-1');
      expect(s.prefix, isEmpty);
      expect(s.suffix, isEmpty);
    });

    test('(|x|)/(x) — 괄호 감싼 절댓값 분수', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction('(|x|)/(x)');
      expect(s, isNotNull);
      expect(s!.num, '|x|');
      expect(s.den, 'x');
    });

    test('|x|/x — 슬래시 인라인도 스택 분리', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction('|x|/x');
      expect(s, isNotNull);
      expect(s!.num, '|x|');
      expect(s.den, 'x');
    });

    test('미분계수 정의 — 중첩 괄호 분수', () {
      final s = MathExpressionDisplay.debugSplitFirstFraction(
        '(f(a+h)−f(a))/h',
      );
      expect(s, isNotNull);
      expect(s!.num, 'f(a+h)−f(a)');
      expect(s.den, 'h');
    });
  });

  testWidgets('한글 문장 안에서 분수 뒤의 문장이 다음 줄로 밀리지 않는다',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 220,
            child: MathExpressionDisplay(
              expression: '분수 (x)/(2) ≥ 3이야',
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final prefix = find.text('분수 ');
    final suffix = find.textContaining('3이야');
    expect(prefix, findsOneWidget);
    expect(suffix, findsOneWidget);
    expect(
      (tester.getTopLeft(prefix).dy - tester.getTopLeft(suffix).dy).abs(),
      lessThan(12),
    );
  });
}
