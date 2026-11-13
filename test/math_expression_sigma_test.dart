import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

void main() {
  group('시그마 표준 표기', () {
    test('∑와 Σ 모두 하한·상한·일반항을 한 단위로 읽는다', () {
      for (final expression in [
        '∑_{k=1}^{n} k',
        'Σ_{k=1}^{n} k',
      ]) {
        final match = MathExpressionDisplay.sigmaRegexForTest.firstMatch(
          expression,
        );
        expect(match, isNotNull, reason: expression);
        expect(match!.group(1), 'k=1');
        expect(match.group(2), 'n');
        expect(match.group(3), 'k');
      }
    });

    test('범위를 생략한 비표준 형태는 정식 시그마로 오인하지 않는다', () {
      expect(
        MathExpressionDisplay.sigmaRegexForTest.hasMatch('∑_1^n k'),
        isFalse,
      );
      expect(
        MathExpressionDisplay.sigmaRegexForTest.hasMatch('∑(ak+b)'),
        isFalse,
      );
    });
  });
}
