import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

void main() {
  group('정적분 끝점 읽기', () {
    test('아래첨자 다음 위첨자는 아래·위 끝이다', () {
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('ₐᵇ'), (
        lower: 'a',
        upper: 'b',
      ));
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('₀²'), (
        lower: '0',
        upper: '2',
      ));
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('₋₂²'), (
        lower: '−2',
        upper: '2',
      ));
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('₋ₐᵃ'), (
        lower: '−a',
        upper: 'a',
      ));
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('ₜ₀ᵗ'), (
        lower: 't0',
        upper: 't',
      ));
    });

    test('아래첨자가 없는 b·c는 적힌 순서대로 아래·위다', () {
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('ᵇₐ'), (
        lower: 'b',
        upper: 'a',
      ));
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('ᶜᵇ'), (
        lower: 'c',
        upper: 'b',
      ));
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('ᵇᶜ'), (
        lower: 'b',
        upper: 'c',
      ));
    });

    test('지수 첨자와 끝점 하나짜리는 구간으로 쪼개지 않는다', () {
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('ⁿ⁺¹'), isNull);
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits('₀'), isNull);
      expect(
        MathExpressionDisplay.definiteIntegralRegexForTest.hasMatch(
          '∫ f(x) dx',
        ),
        isFalse,
      );
      expect(
        MathExpressionDisplay.definiteIntegralRegexForTest.hasMatch('∫ xⁿ⁺¹'),
        isFalse,
      );
    });

    test('∫_0^2 는 지수로 읽히지 않게 첨자로 바뀐다', () {
      final rewritten = MathExpressionDisplay.rewriteIntegralCarets(
        '∫_0^2 x^2 dx',
      );
      expect(rewritten.contains('^2 x'), isFalse);
      expect(rewritten.contains('x^2'), isTrue);
      final limits = MathExpressionDisplay.definiteIntegralRegexForTest
          .firstMatch(rewritten)!
          .group(1)!;
      expect(MathExpressionDisplay.splitUnicodeIntegralLimits(limits), (
        lower: '0',
        upper: '2',
      ));
      expect(
        MathExpressionDisplay.rewriteIntegralCarets('∫_{-2}^{2} x dx'),
        MathExpressionDisplay.rewriteIntegralCarets('∫_-2^2 x dx'),
      );
    });

    test('밑줄 표기도 같은 패턴에 잡힌다', () {
      final braced = MathExpressionDisplay.definiteIntegralRegexForTest
          .firstMatch('∫_{0}^{2} 2x dx');
      expect(braced?.group(2), '0');
      expect(braced?.group(3), '2');
      final plain = MathExpressionDisplay.definiteIntegralRegexForTest
          .firstMatch('∫_0^2 2x dx');
      expect(plain?.group(4), '0');
      expect(plain?.group(5), '2');
    });
  });

  group('정적분 끝점 세로선', () {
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

    List<Rect> rectsOf(WidgetTester tester, String text) {
      return [
        for (final box in tester.renderObjectList<RenderBox>(find.text(text)))
          box.localToGlobal(Offset.zero) & box.size,
      ];
    }

    void expectSameColumn(Rect upper, Rect lower) {
      expect((upper.center.dx - lower.center.dx).abs(), lessThan(1.5));
      expect(upper.center.dy, lessThan(lower.center.dy - 4));
    }

    testWidgets('∫ₐᵇ 의 위 b와 아래 a가 같은 세로선에 있다', (tester) async {
      await pump(tester, '∫ₐᵇ f(x) dx');
      expect(find.text('a'), findsOneWidget);
      expect(find.text('b'), findsOneWidget);
      expectSameColumn(
        tester.getRect(find.text('b')),
        tester.getRect(find.text('a')),
      );
      expect(
        find.textContaining('f(x) dx', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('∫₀² 의 위 2와 아래 0이 같은 세로선에 있다', (tester) async {
      await pump(tester, '∫₀² 2x dx');
      expectSameColumn(
        tester.getRect(find.text('2')),
        tester.getRect(find.text('0')),
      );
      expect(find.textContaining('2x dx', findRichText: true), findsOneWidget);
    });

    testWidgets('아래끝이 더 넓은 ∫₋₂² 도 가운데가 같다', (tester) async {
      await pump(tester, '∫₋₂² x³ dx');
      expect(find.text('−2'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expectSameColumn(
        tester.getRect(find.text('2')),
        tester.getRect(find.text('−2')),
      );
    });

    testWidgets('∫_0^2 와 분수 앞의 적분도 같은 세로선이다', (tester) async {
      await pump(tester, '∫_0^2 x dx');
      expectSameColumn(
        tester.getRect(find.text('2')),
        tester.getRect(find.text('0')),
      );

      await pump(tester, '∫₀¹ x dx = 3/4');
      expectSameColumn(
        tester.getRect(find.text('1')),
        tester.getRect(find.text('0')),
      );
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('뒤집힌 구간 ∫ᵇₐ 는 아래 b, 위 a로 맞춰진다', (tester) async {
      await pump(tester, '∫ₐᵇ f(x) dx = −∫ᵇₐ f(x) dx');
      final as = rectsOf(tester, 'a')..sort((p, q) => p.left.compareTo(q.left));
      final bs = rectsOf(tester, 'b')..sort((p, q) => p.left.compareTo(q.left));
      expect(as, hasLength(2));
      expect(bs, hasLength(2));
      expectSameColumn(bs[0], as[0]);
      expectSameColumn(as[1], bs[1]);
    });

    testWidgets('∫ᶜᵇ 는 아래 c, 위 b다', (tester) async {
      await pump(tester, '∫ₐᶜ f + ∫ᶜᵇ f');
      final as = rectsOf(tester, 'a');
      final bs = rectsOf(tester, 'b');
      final cs = rectsOf(tester, 'c')..sort((p, q) => p.left.compareTo(q.left));
      expect(as, hasLength(1));
      expect(bs, hasLength(1));
      expect(cs, hasLength(2));
      expectSameColumn(cs[0], as.single);
      expectSameColumn(bs.single, cs[1]);
    });

    testWidgets('부정적분은 끝점으로 쪼개지 않는다', (tester) async {
      await pump(tester, '∫ f(x) dx');
      expect(find.text('∫ f(x) dx'), findsOneWidget);
      expect(find.text('∫'), findsNothing);

      await pump(tester, '∫ xⁿ⁺¹ dx');
      expect(find.text('∫ xⁿ⁺¹ dx'), findsOneWidget);
      expect(find.text('n'), findsNothing);
      expect(find.text('∫'), findsNothing);
    });
  });
}
