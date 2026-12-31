import 'dart:convert';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'dart:typed_data';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:openai_dart/openai_dart.dart' as openai;

/// 비전 API에 전달할 이미지 1장.
class VisionImageInput {
  const VisionImageInput({
    required this.bytes,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String mimeType;
}

/// Gemini / OpenAI / xAI(Grok) 통합 클라우드 AI 클라이언트.
/// 번역, 지문 생성, 문제 생성, 이미지 지문 추출 등 앱 전역에서 사용합니다.
class CloudAiClient {
  CloudAiClient._();

  static const grokBaseUrl = 'https://api.x.ai/v1';

  /// xAI 공식 모델 ID (하이픈 구분: grok-4-1-fast). grok-4.1-fast 는 유효하지 않음.
  static const grokTextModel = 'grok-4-1-fast-non-reasoning';
  static const grokVisionModel = 'grok-4-1-fast';

  /// 지문 분석 등 단문 응답
  static const defaultMaxTokens = 800;

  /// 문제 유형 AI 생성 — 제목·문법·내용일치 등 대량 JSON
  static const problemGenerationMaxTokens = 4096;

  /// 국어 문제 생성 — 근거·오답 이유를 포함한 5문항 JSON.
  static const koreanProblemGenerationMaxTokens = 8192;

  /// 지문 번역 등 중간 길이 응답
  static const translationMaxTokens = 2048;

  static String textModelFor(CloudAIProvider provider) => switch (provider) {
        CloudAIProvider.gemini => 'gemini-2.5-flash',
        CloudAIProvider.grok => grokTextModel,
        CloudAIProvider.openai => 'gpt-4o-mini',
      };

  static String visionModelFor(CloudAIProvider provider) => switch (provider) {
        CloudAIProvider.gemini => 'gemini-2.5-flash',
        CloudAIProvider.grok => grokVisionModel,
        CloudAIProvider.openai => 'gpt-4o-mini',
      };

  static Future<String> generateText({
    required CloudAIProvider provider,
    required String apiKey,
    required String prompt,
    int maxTokens = defaultMaxTokens,
    bool preferJsonObject = false,
  }) async {
    FamilyAccessPolicy.requireExternalAi();
    if (apiKey.trim().isEmpty) {
      throw StateError('${provider.name} API 키가 비어 있습니다.');
    }

    if (provider == CloudAIProvider.gemini) {
      final model = GenerativeModel(
        model: textModelFor(provider),
        apiKey: apiKey,
      );
      final resp = await model.generateContent([Content.text(prompt)]);
      final text = resp.text?.trim() ?? '';
      if (text.isEmpty) {
        throw StateError('Gemini API가 빈 응답을 반환했습니다.');
      }
      return text;
    }

    final client = openai.OpenAIClient(
      apiKey: apiKey,
      baseUrl: provider == CloudAIProvider.grok ? grokBaseUrl : null,
    );
    final messages = [
      openai.ChatCompletionMessage.user(
        content: openai.ChatCompletionUserMessageContent.string(prompt),
      ),
    ];

    Future<openai.CreateChatCompletionResponse> create({required bool jsonMode}) =>
        client.createChatCompletion(
          request: _chatCompletionRequest(
            provider: provider,
            modelId: textModelFor(provider),
            messages: messages,
            maxTokens: maxTokens,
            preferJsonObject: jsonMode,
          ),
        );

    openai.CreateChatCompletionResponse res;
    try {
      res = await create(jsonMode: preferJsonObject);
    } catch (e) {
      if (!preferJsonObject || !_isJsonFormatUnsupported(e)) rethrow;
      res = await create(jsonMode: false);
    }

    final text = res.choices.first.message.content?.trim() ?? '';
    if (text.isEmpty) {
      throw StateError(
        '${provider.name} API가 빈 응답을 반환했습니다. (model: ${textModelFor(provider)})',
      );
    }
    return text;
  }

  static bool _isJsonFormatUnsupported(Object error) {
    final msg = error.toString().toLowerCase();
    return msg.contains('response_format') ||
        msg.contains('json_object') ||
        msg.contains('json mode');
  }

  static Future<String> generateWithImage({
    required CloudAIProvider provider,
    required String apiKey,
    required String prompt,
    required Uint8List imageBytes,
    required String mimeType,
    int maxTokens = 2000,
  }) =>
      generateWithImages(
        provider: provider,
        apiKey: apiKey,
        prompt: prompt,
        images: [
          VisionImageInput(bytes: imageBytes, mimeType: mimeType),
        ],
        maxTokens: maxTokens,
      );

  /// 여러 장의 사진을 순서대로 첨부해 비전 AI에 요청합니다.
  static Future<String> generateWithImages({
    required CloudAIProvider provider,
    required String apiKey,
    required String prompt,
    required List<VisionImageInput> images,
    int maxTokens = 2000,
  }) async {
    FamilyAccessPolicy.requireExternalAi();
    if (apiKey.trim().isEmpty) {
      throw StateError('${provider.name} API 키가 비어 있습니다.');
    }
    if (images.isEmpty) {
      return generateText(
        provider: provider,
        apiKey: apiKey,
        prompt: prompt,
        maxTokens: maxTokens,
      );
    }

    if (provider == CloudAIProvider.gemini) {
      final model = GenerativeModel(
        model: visionModelFor(provider),
        apiKey: apiKey,
      );
      final resp = await model.generateContent([
        Content.multi([
          TextPart(prompt),
          for (final image in images) DataPart(image.mimeType, image.bytes),
        ]),
      ]);
      final text = resp.text?.trim() ?? '';
      if (text.isEmpty) {
        throw StateError('Gemini API가 빈 응답을 반환했습니다.');
      }
      return text;
    }

    final client = openai.OpenAIClient(
      apiKey: apiKey,
      baseUrl: provider == CloudAIProvider.grok ? grokBaseUrl : null,
    );
    final parts = <openai.ChatCompletionMessageContentPart>[
      openai.ChatCompletionMessageContentPart.text(text: prompt),
      for (final image in images)
        openai.ChatCompletionMessageContentPart.image(
          imageUrl: openai.ChatCompletionMessageImageUrl(
            url: 'data:${image.mimeType};base64,${base64Encode(image.bytes)}',
          ),
        ),
    ];
    final res = await client.createChatCompletion(
      request: _chatCompletionRequest(
        provider: provider,
        modelId: visionModelFor(provider),
        messages: [
          openai.ChatCompletionMessage.user(
            content: openai.ChatCompletionUserMessageContent.parts(parts),
          ),
        ],
        maxTokens: maxTokens,
      ),
    );
    final text = res.choices.first.message.content?.trim() ?? '';
    if (text.isEmpty) {
      throw StateError(
        '${provider.name} API가 빈 응답을 반환했습니다. (model: ${visionModelFor(provider)})',
      );
    }
    return text;
  }

  /// openai_dart 기본값이 presence/frequency_penalty=0.0 으로 직렬화되는데,
  /// xAI Grok 모델은 해당 파라미터를 지원하지 않아 400 invalid-argument 가 납니다.
  static openai.CreateChatCompletionRequest _chatCompletionRequest({
    required CloudAIProvider provider,
    required String modelId,
    required List<openai.ChatCompletionMessage> messages,
    int? maxTokens,
    bool preferJsonObject = false,
  }) {
    var request = openai.CreateChatCompletionRequest(
      model: openai.ChatCompletionModel.modelId(modelId),
      messages: messages,
      maxTokens: maxTokens,
      responseFormat: preferJsonObject
          ? const openai.ResponseFormat.jsonObject()
          : null,
    );
    if (provider != CloudAIProvider.grok) {
      return request;
    }
    return request.copyWith(
      presencePenalty: null,
      frequencyPenalty: null,
    );
  }
}
