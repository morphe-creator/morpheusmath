import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_format.dart';

void main() {
  group('KoreanExamFormat', () {
    test('보기 번호는 ①부터 ⑤까지이다', () {
      expect(
        [for (var i = 0; i < 5; i++) KoreanExamFormat.optionLabel(i)],
        ['①', '②', '③', '④', '⑤'],
      );
    });

    test('세트 머리말은 [시작~끝] 형식이다', () {
      expect(
        KoreanExamFormat.setHeader(end: 4),
        '[1~4] 다음 글을 읽고 물음에 답하시오.',
      );
      expect(
        KoreanExamFormat.setHeader(start: 5, end: 8),
        '[5~8] 다음 글을 읽고 물음에 답하시오.',
      );
    });

    test('발문 앞에 문항 번호를 붙이고 기존 번호는 바꾼다', () {
      expect(
        KoreanExamFormat.numberedStem(1, '윗글의 내용과 일치하지 않는 것은?'),
        '1. 윗글의 내용과 일치하지 않는 것은?',
      );
      expect(
        KoreanExamFormat.numberedStem(3, '2. 추론할 수 있는 것은?'),
        '3. 추론할 수 있는 것은?',
      );
      expect(
        KoreanExamFormat.numberedStem(2, '① 문맥상 의미로 가장 적절한 것은?'),
        '2. 문맥상 의미로 가장 적절한 것은?',
      );
    });

    test('지문 길이와 (가)(나)에 따라 문항 수를 정한다', () {
      expect(KoreanExamFormat.charCount(' 가가  '), 2);
      expect(
        KoreanExamFormat.lengthClass(1499),
        KoreanPassageLengthClass.short,
      );
      expect(
        KoreanExamFormat.lengthClass(1500),
        KoreanPassageLengthClass.standard,
      );
      expect(
        KoreanExamFormat.recommendedQuestionCount(charCount: 800),
        4,
      );
      expect(
        KoreanExamFormat.recommendedQuestionCount(charCount: 2000),
        6,
      );
      expect(
        KoreanExamFormat.recommendedQuestionCount(charCount: 800, hasGaNa: true),
        6,
      );
      expect(KoreanExamFormat.hasGaNa('서론 (가) 본론 (나) 결론'), isTrue);
      expect(KoreanExamFormat.hasGaNa('서론만 있는 글'), isFalse);
    });

    test('적절하지 않은 것 발문 비율을 검사한다', () {
      expect(
        KoreanExamFormat.isNegativeStem('윗글의 내용과 일치하지 않는 것은?'),
        isTrue,
      );
      expect(
        KoreanExamFormat.isNegativeStem('윗글의 내용과 일치하는 것은?'),
        isFalse,
      );
      expect(
        KoreanExamFormat.hasNegativeStemBalanceWarning([
          '적절한 것은?',
          '적절한 것은?',
          '적절한 것은?',
          '적절하지 않은 것은?',
        ]),
        isTrue,
      );
      expect(
        KoreanExamFormat.hasNegativeStemBalanceWarning([
          '적절한 것은?',
          '적절하지 않은 것은?',
          '일치하지 않는 것은?',
          '적절한 것은?',
        ]),
        isFalse,
      );
    });

    test('경과 시간을 분·초로 보여 준다', () {
      expect(KoreanExamFormat.formatElapsed(const Duration(seconds: 5)), '0분 05초');
      expect(KoreanExamFormat.formatElapsed(const Duration(minutes: 8, seconds: 3)), '8분 03초');
    });
  });

  group('KoreanSharedPassageMarks', () {
    test('같은 지문에 ⓐ 표지를 한 번만 붙인다', () {
      const passage = '정의는 평등과 맞닿아 있고, 평등은 절차를 필요로 한다.';
      final marked = KoreanSharedPassageMarks.apply(
        passage: passage,
        words: ['평등', '절차'],
      );
      expect(marked, contains('ⓐ평등'));
      expect(marked, contains('ⓑ절차'));
      expect('평등'.allMatches(marked).length, 2);
      final again = KoreanSharedPassageMarks.apply(
        passage: marked,
        words: ['평등', '절차'],
      );
      expect(again, marked);
    });
  });
}
