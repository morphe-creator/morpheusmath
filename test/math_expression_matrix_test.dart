import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

void main() {
  group('2×2 행렬 정규화·감지', () {
    test(r'리터럴 \n 이 실제 줄바꿈으로 변환', () {
      final s = MathExpressionDisplay.normalizeMathExpression(
        r'A=( 1  2 )\n( 3  4 ) 일 때',
      );
      expect(s.contains('\n'), isTrue);
      expect(s.contains(r'\n'), isFalse);
    });

    test('단일 행렬 파싱 (음수 성분)', () {
      final mats = MathExpressionDisplay.debugParseMatrices(
        r'A=( 1  -4 )\n( -3  -1 ) 일 때 a22의 값은?',
      );
      expect(mats.length, 1);
      expect(mats[0].tl, '1');
      expect(mats[0].tr, '-4');
      expect(mats[0].bl, '-3');
      expect(mats[0].br, '-1');
    });

    test('H-MAT-02 형식: 두 행렬 A,B 모두 파싱', () {
      final mats = MathExpressionDisplay.debugParseMatrices(
        r'A=( 3  1 )\n( -1  -1 ), B=( 3  -2 )\n( 3  -2 ) 일 때 (A - B)의 (2,1) 성분은?',
      );
      expect(mats.length, 2, reason: 'A와 B 두 행렬');
      expect(mats[0].tl, '3');
      expect(mats[0].tr, '1');
      expect(mats[0].bl, '-1');
      expect(mats[0].br, '-1');
      expect(mats[1].tl, '3');
      expect(mats[1].tr, '-2');
      expect(mats[1].bl, '3');
      expect(mats[1].br, '-2');
    });

    test('H-MAT-03 형식: 곱셈 두 행렬', () {
      final mats = MathExpressionDisplay.debugParseMatrices(
        r'A=( 2  0 )\n( 0  -2 ), B=( 3  0 )\n( 1  3 ) 일 때 AB의 (1,2) 성분은?',
      );
      expect(mats.length, 2);
      expect(mats[0].br, '-2');
      expect(mats[1].bl, '1');
    });

    test('같은 줄 두 괄호는 행렬로 보지 않음 (오인식 방지)', () {
      final mats = MathExpressionDisplay.debugParseMatrices(
        'A=( 1  2 ) B=( 5  6 )',
      );
      expect(mats, isEmpty);
    });

    test('쉼표 표기 + 줄바꿈', () {
      final mats = MathExpressionDisplay.debugParseMatrices('(1, 2)\n(3, 4)');
      expect(mats.length, 1);
      expect(mats[0].tl, '1');
      expect(mats[0].tr, '2');
      expect(mats[0].bl, '3');
      expect(mats[0].br, '4');
    });

    test('이론 스타일: 들여쓴 둘째 행', () {
      final mats = MathExpressionDisplay.debugParseMatrices(
        'A = ( 1  2 )\n    ( 3  4 )\n\nB = ( 5  6 )\n    ( 7  8 )',
      );
      expect(mats.length, 2);
      expect(mats[0].br, '4');
      expect(mats[1].tl, '5');
    });

    test('aij / a_ij → aᵢⱼ 첨자 정규화', () {
      expect(
        MathExpressionDisplay.normalizeMatrixEntryNotation('a_ij = i+j'),
        contains('aᵢⱼ'),
      );
      expect(
        MathExpressionDisplay.normalizeMatrixEntryNotation('aij = i+j'),
        contains('aᵢⱼ'),
      );
      expect(
        MathExpressionDisplay.normalizeMatrixEntryNotation('a11+a22'),
        'a₁₁+a₂₂',
      );
      expect(
        MathExpressionDisplay.normalizeMathExpression('a_ij와 a21'),
        allOf(contains('aᵢⱼ'), contains('a₂₁')),
      );
    });
  });
}
