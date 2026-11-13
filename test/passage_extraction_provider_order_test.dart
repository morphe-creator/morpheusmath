import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/features/korean/data/korean_ai_client.dart';
import 'package:morpheusmath/features/korean/data/korean_passage_extraction_service.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

void main() {
  test('지문축출 순서는 Grok 다음 GPT이고 Gemini는 없다', () {
    expect(passageExtractionProviderOrder, [
      CloudAIProvider.grok,
      CloudAIProvider.openai,
    ]);
    expect(
      passageExtractionProviderOrder.contains(CloudAIProvider.gemini),
      isFalse,
    );
  });

  test('국어 지문 추출은 Gemini를 거절한다', () async {
    await expectLater(
      KoreanPassageExtractionService.instance.extractFromFiles(
        const [],
        'admin-gemini-key',
        KoreanPassageKind.nonfiction,
        provider: CloudAIProvider.gemini,
      ),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('Gemini'),
        ),
      ),
    );
  });

  test('국어 문제 생성은 Gemini를 거절한다', () {
    expect(
      () => KoreanAiClient.generate(
        provider: CloudAIProvider.gemini,
        apiKey: 'admin-gemini-key',
        prompt: 'dummy',
      ),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('Gemini'),
        ),
      ),
    );
  });

  test('수학 AI 분석은 GPT 다음 Grok이고 Gemini는 없다', () {
    expect(mathAnalysisProviderOrder, [
      CloudAIProvider.openai,
      CloudAIProvider.grok,
    ]);
    expect(
      mathAnalysisProviderOrder.contains(CloudAIProvider.gemini),
      isFalse,
    );
  });
}
