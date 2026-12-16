import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/passage_ocr_service.dart';
import 'package:morpheusmath/features/english/domain/english_ai_json_utils.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

/// 사진 속 글자를 AI가 읽을 수 없을 때(흐림 · 어두움 · 글자 식별 불가).
class QuickAiUnreadableImageException implements Exception {
  const QuickAiUnreadableImageException([this.reason = '']);
  final String reason;

  @override
  String toString() => QuickAiPhotoReader.unreadableMessage;
}

class QuickAiPhotoPassage {
  const QuickAiPhotoPassage({required this.title, required this.passage});
  final String title;
  final String passage;
}

/// 빠른 분석소 사진 입력: 카메라 · 갤러리 → 크기를 줄여 앱이 이미 쓰는 비전 AI 호출
/// ([generateCloudWithImages])로 보내 지문을 옮겨 적게 한 뒤 같은 분석 흐름을 탄다.
/// 별도 OCR 패키지는 쓰지 않는다.
abstract final class QuickAiPhotoReader {
  static const unreadableMessage =
      '사진 화질이 낮아 글자를 읽을 수 없어요. 밝은 곳에서 글자가 또렷하게 보이도록 다시 찍어 주세요.';

  /// 올리기 전에 줄이는 크기(긴 변 px)와 JPEG 품질. 글자가 또렷하게 남는 정도.
  static const maxSide = 1600.0;
  static const jpegQuality = 80;
  static const maxBytes = 4 * 1024 * 1024;

  static String prompt(QuickAiSubject subject) {
    final isEn = subject == QuickAiSubject.english;
    final kind = isEn ? '영어 지문' : '한국어 비문학 지문';
    final paragraphRule = isEn
        ? '문장은 원문 그대로 옮기고 문단이 나뉘어 있으면 빈 줄로 나눈다.'
        : '문단이 나뉘어 있으면 문단 사이에 빈 줄을 넣는다. 문단 안에서 줄이 바뀐 곳은 이어 붙인다.';
    return '''사진 속 $kind 본문을 정확히 옮겨 적는다(OCR).
- 지문 본문만 옮긴다. 문제 번호, 발문, 보기(①~⑤), 해설, 쪽 번호, 머리말·꼬리말은 뺀다.
- $paragraphRule
- 글자를 추측해 지어내지 않는다. 사진이 흐리거나 너무 어둡거나 초점이 안 맞거나 반사로 가려져 본문을 믿을 만하게 읽을 수 없으면 status를 "unreadable"로 하고 reason에 이유를 쓴다.
- 지문이 아닌 사진(글자 없음 등)도 "unreadable"로 한다.
JSON 객체 하나만 출력한다(마크다운·설명 금지):
{"status":"ok|unreadable","reason":"","title":"지문 제목(없으면 빈 문자열)","passage":"옮겨 적은 본문"}''';
  }

  /// 응답 JSON 해석. 못 읽은 경우는 [QuickAiUnreadableImageException],
  /// 응답 형식 자체가 이상하면 [StateError].
  static QuickAiPhotoPassage parse(String raw) {
    final decoded = EnglishAiJsonUtils.decode(raw);
    if (decoded is! Map) {
      throw StateError('사진 분석 응답을 해석하지 못했어요. 잠시 뒤 다시 시도해 주세요.');
    }
    final status = '${decoded['status'] ?? ''}'.trim().toLowerCase();
    final passage = '${decoded['passage'] ?? ''}'.trim();
    if (status == 'unreadable' || passage.length < 15) {
      throw QuickAiUnreadableImageException('${decoded['reason'] ?? ''}'.trim());
    }
    return QuickAiPhotoPassage(
      title: '${decoded['title'] ?? ''}'.trim(),
      passage: passage,
    );
  }

  static String mimeOf(String path) {
    final l = path.toLowerCase();
    if (l.endsWith('.png')) return 'image/png';
    if (l.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  /// 카메라 / 갤러리에서 한 장 고른다(취소하면 null). 선택 단계에서 크기를 줄인다.
  static Future<XFile?> pick(ImageSource source) => PassageOcrService.instance.pickImage(
        source,
        maxWidth: maxSide,
        maxHeight: maxSide,
        imageQuality: jpegQuality,
      );

  /// 사진 → 지문 본문. [complete]는 테스트에서 가짜 AI를 넣는 자리.
  static Future<QuickAiPhotoPassage> read(
    WidgetRef ref,
    XFile file, {
    required QuickAiSubject subject,
    required CloudAIProvider provider,
  }) async {
    final bytes = await File(file.path).readAsBytes();
    if (bytes.length > maxBytes) {
      throw StateError('사진 용량이 너무 커요. 사진을 다시 찍어 주세요.');
    }
    final raw = await generateCloudWithImages(
      ref,
      provider: provider,
      prompt: prompt(subject),
      images: [VisionImageInput(bytes: Uint8List.fromList(bytes), mimeType: mimeOf(file.path))],
      maxTokens: 4096,
    );
    return parse(raw);
  }
}
