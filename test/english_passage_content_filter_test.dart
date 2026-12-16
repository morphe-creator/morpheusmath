import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/passage_ai_extraction_service.dart';
import 'package:morpheusmath/features/english/domain/english_passage_content_filter.dart';
import 'package:morpheusmath/features/english/presentation/english_data_production_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_passage_production_screen.dart';

void main() {
  test('사진 추출 서비스와 두 제작 화면이 필터 변경 후 함께 컴파일된다', () {
    expect(PassageAiExtractionService.instance, isNotNull);
    expect(EnglishDataProductionScreen.new, isNotNull);
    expect(EnglishPassageProductionScreen.new, isNotNull);
  });

  group('영어 AI 지문 전용 필터', () {
    test('한국어 발문·보기·정답·해설을 제외한다', () {
      final cleaned = EnglishPassageContentFilter.cleanSentences([
        'People often remember stories better than isolated facts.',
        'Stories give information a meaningful structure.',
        '다음 글의 주제로 가장 적절한 것은?',
        '① 기억력은 나이가 들수록 나빠진다.',
        '② 이야기는 정보에 구조를 준다.',
        '정답: ②',
        '해설: 두 번째 문장이 중심 내용이다.',
      ]);

      expect(cleaned, [
        'People often remember stories better than isolated facts.',
        'Stories give information a meaningful structure.',
      ]);
    });

    test('영어로 적힌 기존 발문과 선택지도 제외한다', () {
      final cleaned = EnglishPassageContentFilter.cleanSentences([
        'Plants can communicate through chemical signals.',
        'These signals may warn nearby plants of danger.',
        'Which of the following is the best title for the passage?',
        'A. The Color of Flowers',
        'B. How Plants Share Warnings',
      ]);

      expect(cleaned, [
        'Plants can communicate through chemical signals.',
        'These signals may warn nearby plants of danger.',
      ]);
    });

    test('문장 뒤에 붙은 선택지·정답 영역을 잘라낸다', () {
      final cleaned = EnglishPassageContentFilter.cleanText(
        'Exercise improves blood flow. // It can also reduce stress. ① It is expensive. ② It needs no time. // 정답: ①',
      );

      expect(
        cleaned,
        'Exercise improves blood flow. It can also reduce stress.',
      );
    });

    test('본문 속 일반 의문문은 지우지 않는다', () {
      final cleaned = EnglishPassageContentFilter.cleanText(
        'Why do people enjoy music? // Researchers have proposed several answers.',
      );

      expect(
        cleaned,
        'Why do people enjoy music? Researchers have proposed several answers.',
      );
    });

    test('AI 추출의 문장 경계 표시는 요청할 때 보존한다', () {
      final cleaned = EnglishPassageContentFilter.cleanText(
        'Mr. Kim left early. // She stayed until noon. // 정답: ③',
        keepSentenceMarkers: true,
      );

      expect(cleaned, 'Mr. Kim left early. // She stayed until noon.');
    });
  });
}
