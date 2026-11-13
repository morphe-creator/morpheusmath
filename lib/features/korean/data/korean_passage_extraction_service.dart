import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/passage_ocr_service.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/korean/domain/korean_prompts.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';

class KoreanPassageExtractionResult {
  const KoreanPassageExtractionResult({
    required this.passage,
    required this.passageKind,
    this.titleHint,
    this.sourceType,
    this.transcriptionMode,
  });

  final String passage;
  final KoreanPassageKind passageKind;
  final String? titleHint;
  final String? sourceType;
  /// AI가 원문 전사 모드를 명시했는지 기록합니다. 요약 응답은 저장하지 않습니다.
  final String? transcriptionMode;
}

class KoreanPassageExtractionService {
  KoreanPassageExtractionService._();
  static final instance = KoreanPassageExtractionService._();

  bool get isSupported => PassageOcrService.instance.isImagePickSupported;

  Future<XFile?> pickImage(ImageSource source) =>
      PassageOcrService.instance.pickImage(source);

  Future<KoreanPassageExtractionResult?> extractFromFile(
    XFile file,
    String apiKey,
    KoreanPassageKind kind, {
    CloudAIProvider provider = CloudAIProvider.grok,
  }) async {
    return extractFromFiles([file], apiKey, kind, provider: provider);
  }

  Future<KoreanPassageExtractionResult?> extractFromFiles(
    List<XFile> files,
    String apiKey,
    KoreanPassageKind kind, {
    CloudAIProvider provider = CloudAIProvider.grok,
  }) async {
    if (provider == CloudAIProvider.gemini) {
      throw StateError('국어 지문 추출은 Gemini를 사용하지 않습니다.');
    }
    final serverOk =
        (provider == CloudAIProvider.grok ||
            provider == CloudAIProvider.openai) &&
        isServerAiAvailable();
    if (apiKey.trim().isEmpty && !serverOk) {
      throw StateError('Cloud AI API 키가 필요합니다.');
    }
    if (files.isEmpty) return null;

    final images = <VisionImageInput>[];
    for (final file in files) {
      final bytes = await File(file.path).readAsBytes();
      images.add(
        VisionImageInput(
          bytes: Uint8List.fromList(bytes),
          mimeType: _mimeTypeFromPath(file.path),
        ),
      );
    }

    final prompt = files.length > 1
        ? KoreanPrompts.extractionPromptMulti(kind, files.length)
        : KoreanPrompts.extractionPrompt(kind);

    final raw = await generateCloudWithImagesDirect(
      provider: provider,
      apiKey: apiKey,
      useServer: true,
      prompt: prompt,
      images: images,
    );
    if (raw.isEmpty) throw StateError('AI가 지문을 추출하지 못했습니다.');
    return _parse(raw, kind);
  }

  Future<List<XFile>> pickMultipleImages({int limit = 10}) =>
      PassageOcrService.instance.pickMultipleImages(limit: limit);

  KoreanPassageExtractionResult? _parse(String raw, KoreanPassageKind fallbackKind) {
    var text = raw.replaceAll('```json', '').replaceAll('```', '').trim();
    try {
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start == -1 || end <= start) return null;
      final decoded = jsonDecode(text.substring(start, end + 1));
      if (decoded is! Map) return null;
      final rawPassage = (decoded['passage'] ?? '').toString().trim();
      if (rawPassage.isEmpty) return null;
      final passage = fallbackKind == KoreanPassageKind.nonfiction
          ? KoreanSentenceUtils.joinParagraphs(rawPassage)
          : rawPassage;
      final mode = decoded['transcription_mode']?.toString().trim();
      if (mode != null && mode.isNotEmpty && mode != 'verbatim') return null;
      final kindRaw = decoded['passage_kind'] as String?;
      return KoreanPassageExtractionResult(
        passage: passage,
        passageKind: kindRaw != null
            ? KoreanPassageKind.fromStorage(kindRaw)
            : fallbackKind,
        titleHint: decoded['title_hint']?.toString(),
        sourceType: decoded['source_type']?.toString(),
        transcriptionMode: mode ?? 'verbatim',
      );
    } catch (_) {
      return null;
    }
  }

  String _mimeTypeFromPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
