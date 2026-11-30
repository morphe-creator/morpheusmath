import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

void main() {
  group('numericAnswersEqual 나열법 집합', () {
    test('{2, 3} 과 {3, 2} 는 같다', () {
      expect(numericAnswersEqual('{2, 3}', '{3, 2}'), isTrue);
      expect(numericAnswersEqual('{2, 3}', '{3,2}'), isTrue);
      expect(numericAnswersEqual('{2,3}', '{2, 3}'), isTrue);
    });

    test('원소가 다르면 다르다', () {
      expect(numericAnswersEqual('{2, 3}', '{2}'), isFalse);
      expect(numericAnswersEqual('{2, 3}', '{2, 4}'), isFalse);
      expect(numericAnswersEqual('{2, 3}', '2, 3'), isFalse);
    });

    test('조건제시법은 문자열로 둔다', () {
      expect(numericAnswersEqual('{x | x>0}', '{x | x>0}'), isTrue);
      expect(numericAnswersEqual('{x | x>0}', '{x | x≥0}'), isFalse);
    });
  });

  group('numericAnswersEqual 등식 전체 검증', () {
    test('오른쪽 일부만 정답과 같은 잘못된 식은 정답이 아니다', () {
      expect(numericAnswersEqual('0', 'x-225-10-4=0'), isFalse);
      expect(numericAnswersEqual('0', '알수없는식=0'), isFalse);
    });

    test('양변 계산이 실제로 같은 산술 등식은 허용한다', () {
      expect(numericAnswersEqual('0', '1-1=0'), isTrue);
      expect(numericAnswersEqual('3', '1+2=3'), isTrue);
    });
  });

  group('numericAnswersEqual 대분수·쉼표·기약', () {
    test('공백을 지운 대분수와 가분수는 다르다', () {
      expect(numericAnswersEqual('6 2/3', '62/3'), isFalse);
      expect(numericAnswersEqual('6 2/3', '20/3'), isTrue);
      expect(numericAnswersEqual('16/3', '5 1/3'), isTrue);
    });

    test('형식 요구가 없으면 값이 같은 가분수·대분수는 같다', () {
      expect(numericAnswersEqual('16/3', '5 1/3'), isTrue);
      expect(numericAnswersEqual('5 1/3', '16/3'), isTrue);
    });

    test('대분수로 요구하면 가분수는 오답', () {
      const fmt = NumericAnswerFormat(requireMixed: true);
      expect(numericAnswersEqual('11 2/3', '11 2/3', format: fmt), isTrue);
      expect(numericAnswersEqual('11 2/3', '35/3', format: fmt), isFalse);
    });

    test('기약분수 요구하면 약분하지 않은 답은 오답', () {
      const fmt = NumericAnswerFormat(requireReduced: true);
      expect(numericAnswersEqual('1/2', '1/2', format: fmt), isTrue);
      expect(numericAnswersEqual('1/2', '2/4', format: fmt), isFalse);
      expect(numericAnswersEqual('1/2', '2/4'), isTrue);
    });

    test('올바른 천 단위 쉼표만 같다', () {
      expect(numericAnswersEqual('16000', '16,000'), isTrue);
      expect(numericAnswersEqual('16,000', '16000'), isTrue);
      expect(numericAnswersEqual('16000', '1,60,00'), isFalse);
    });

    test('나머지 표기 동치', () {
      expect(numericAnswersEqual('17R3', '17r3'), isTrue);
      expect(numericAnswersEqual('17R3', '17 ... 3'), isTrue);
      expect(numericAnswersEqual('17R3', '17 나머지 3'), isTrue);
    });

    test('문제 문장에서 형식 요구를 읽는다', () {
      final mixed = numericAnswerFormatFromQuestion('7/3 × 5 = ? (대분수로)');
      expect(mixed?.requireMixed, isTrue);
      final reduced = numericAnswerFormatFromQuestion(
        '3/4 ÷ 1/6을 계산하여 기약분수로 나타내세요.',
      );
      expect(reduced?.requireReduced, isTrue);
      final process = numericAnswerFormatFromQuestion('약분하기 전 분자는 얼마인가요?');
      expect(process, isNull);
    });
  });
}
