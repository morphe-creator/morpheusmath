import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

void main() {
  group('정적분 끝점·계산 막대 표기', () {
    test('중괄호 위끝 ∫_0^{2} 도 첨자로 바뀌고 중괄호가 남지 않는다', () {
      expect(MathExpressionDisplay.rewriteIntegralCarets('∫_0^{2} |x−1| dx'),
          '∫₀² |x−1| dx');
      expect(MathExpressionDisplay.rewriteIntegralCarets('∫_{−1}^{2} x dx'),
          '∫₋₁² x dx');
    });

    test('계산 막대 [F(x)]_{a}^{b} 도 첨자 덩어리로 바뀐다', () {
      expect(MathExpressionDisplay.rewriteIntegralCarets('[x²]_{1}^{3} = 8'),
          '[x²]₁³ = 8');
      expect(MathExpressionDisplay.rewriteIntegralCarets('[F(x)]_a^b.'),
          '[F(x)]ₐᵇ.');
      expect(MathExpressionDisplay.evalBarRegexForTest.hasMatch('[x²]₁³'),
          isTrue);
      // 괄호 제곱은 계산 막대가 아니다.
      expect(MathExpressionDisplay.evalBarRegexForTest.hasMatch('[x+1]²'),
          isFalse);
    });

    test('π·분수 끝점은 내부 표지로 감싸 분수·지수 파서가 건드리지 않는다', () {
      final pi = MathExpressionDisplay.rewriteIntegralCarets('∫_{0}^{π} f(x) dx');
      final m = MathExpressionDisplay.boundTokenRegexForTest.firstMatch(pi)!;
      expect(m.group(2), '0');
      expect(m.group(3), 'π');
      final half =
          MathExpressionDisplay.rewriteIntegralCarets('∫_{0}^{1/2} 2x dx');
      expect(half.contains('/'), isFalse);
      expect(half.contains('^'), isFalse);
      final bar = MathExpressionDisplay.rewriteIntegralCarets(
        '[x²]_{−1/2}^{π} = 1',
      );
      expect(MathExpressionDisplay.boundTokenRegexForTest.hasMatch(bar), isTrue);
      expect(bar.contains('/'), isFalse);
    });
  });

  group('정적분 끝점 렌더', () {
    Future<void> pump(WidgetTester tester, String expression) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(900, 400);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MathExpressionDisplay(
                expression: expression,
                style: const TextStyle(fontSize: 22, color: Colors.black),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    void expectAbove(WidgetTester tester, String upper, String lower) {
      final u = tester.getRect(find.text(upper));
      final l = tester.getRect(find.text(lower));
      expect((u.center.dx - l.center.dx).abs(), lessThan(2.5));
      expect(u.center.dy, lessThan(l.center.dy - 4));
    }

    testWidgets('[x²]₁³ 은 ] 뒤에 위 3, 아래 1을 같은 세로선에 쌓는다', (tester) async {
      await pump(tester, '[x²]₁³ = 8');
      expectAbove(tester, '3', '1');
      expect(find.text('∫'), findsNothing);
    });

    testWidgets('[F(x)]_{0}^{2} 표기도 쌓인다', (tester) async {
      await pump(tester, '[F(x)]_{0}^{2} = F(2)−F(0)');
      expectAbove(tester, '2', '0');
    });

    testWidgets('∫_{0}^{π} 는 위 π, 아래 0', (tester) async {
      await pump(tester, '∫_{0}^{π} f(x) dx');
      expect(find.text('∫'), findsOneWidget);
      expectAbove(tester, 'π', '0');
    });

    testWidgets('∫_{0}^{1/2} 위끝은 작은 가로 분수로 쌓인다', (tester) async {
      await pump(tester, '∫_{0}^{1/2} 2x dx');
      expectAbove(tester, '1', '2');
      expectAbove(tester, '2', '0');
    });

    testWidgets('음수 끝점은 U+2212 로 그린다', (tester) async {
      await pump(tester, '∫_{-1}^{2} x dx');
      expectAbove(tester, '2', '−1');
    });

    testWidgets('INT-07 꼴 ∫₀² |x−1| dx 에 중괄호가 보이지 않는다', (tester) async {
      await pump(tester, '∫_0^{2} |x−1| dx');
      expectAbove(tester, '2', '0');
      expect(find.textContaining('{', findRichText: true), findsNothing);
    });
  });
}
