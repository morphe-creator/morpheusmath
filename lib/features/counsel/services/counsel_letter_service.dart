import 'dart:convert';

import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_letter.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';

const kCounselLetterSystem = '''
[공유 시스템 — 모르페스쿨 상담실]
장소: 모르페스쿨 3층 상담실. 학교 안전 공간이다.
규칙:
- 폭력·성적 내용·자해 조장을 하지 않는다. 의료·법률 조언은 하지 않는다.
- 위기 신호가 있으면 선생님·보호자에게 알리라고만 짧게 안내한다.
- 페르소나 카드의 말투를 유지한다. 한국어로 답한다.
- 출력은 JSON 한 객체만: {"letter":"편지 본문"}
- letter는 공백 포함 한글 200자 이상 500자 이하. 편지로 쓴다. 제목·서명 한 줄은 허용.
- 설문 선택지와 작성 내용만 사실로 안다. 없는 과거를 지어내지 않는다.
''';

class CounselLetterService {
  const CounselLetterService();

  static String buildPrompt(CounselLetterRequest req) {
    final who = CounselCharacter.of(req.characterId);
    return '$kCounselLetterSystem\n'
        '[characterId] ${req.characterId.wireId}\n'
        '[personaCard]\n${who.personaCard}\n'
        '[설문]\n${req.pathLine}\n'
        '[작성]\n${req.detail.trim()}\n'
        '[지시]\n위 내용에 답하는 편지를 letter 필드에만 담아라.\n';
  }

  Future<CounselLetter> writeLetter({
    required CloudAIProvider provider,
    required String apiKey,
    required CounselLetterRequest req,
  }) async {
    final raw = await generateCloudTextDirect(
      provider: provider,
      apiKey: apiKey,
      useServer: provider == CloudAIProvider.grok,
      prompt: buildPrompt(req),
      maxTokens: 900,
      preferJsonObject: true,
    );
    final body = parseLetter(raw);
    return CounselLetter(
      body: body,
      pathLine: req.pathLine,
      detail: req.detail.trim(),
    );
  }

  static String parseLetter(String raw) {
    final decoded = _tryDecodeJson(raw);
    final fromJson = (decoded?['letter'] as String?)?.trim();
    final text = (fromJson != null && fromJson.isNotEmpty)
        ? fromJson
        : raw.trim();
    if (text.isEmpty) {
      return '……조금만 기다려. 지금 마음을 읽고 편지를 고르고 있어.';
    }
    if (text.length <= CounselLetterBounds.maxChars) return text;
    return text.substring(0, CounselLetterBounds.maxChars).trim();
  }

  static Map<String, dynamic>? _tryDecodeJson(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start >= 0 && end > start) {
        text = text.substring(start, end + 1);
      }
    }
    try {
      final v = jsonDecode(text);
      if (v is Map<String, dynamic>) return v;
      if (v is Map) return Map<String, dynamic>.from(v);
    } catch (_) {
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start >= 0 && end > start) {
        try {
          final v = jsonDecode(text.substring(start, end + 1));
          if (v is Map<String, dynamic>) return v;
          if (v is Map) return Map<String, dynamic>.from(v);
        } catch (_) {}
      }
    }
    return null;
  }
}
