import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

class KoreanAiClient {
  static Future<String> generate({
    required CloudAIProvider provider,
    required String apiKey,
    required String prompt,
    int maxTokens = CloudAiClient.koreanProblemGenerationMaxTokens,
    List<VisionImageInput> images = const [],
  }) {
    if (provider == CloudAIProvider.gemini) {
      throw StateError('국어 AI는 Gemini를 사용하지 않습니다.');
    }
    final useServer =
        provider == CloudAIProvider.grok || provider == CloudAIProvider.openai;
    if (images.isNotEmpty) {
      return generateCloudWithImagesDirect(
        provider: provider,
        apiKey: apiKey,
        useServer: useServer,
        prompt: prompt,
        images: images,
        maxTokens: maxTokens,
      );
    }
    return generateCloudTextDirect(
      provider: provider,
      apiKey: apiKey,
      useServer: useServer,
      prompt: prompt,
      maxTokens: maxTokens,
      preferJsonObject: true,
    );
  }
}
