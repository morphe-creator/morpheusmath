import 'dart:convert';

import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_models.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';

/// 학교 로어·안전·기억 포맷. 모든 상담 요청이 공유한다.
///
/// 이후 [kCounselSharedSystem] 을 백엔드로 옮기고, 프로바이더 prompt-cache /
/// cached content 를 쓰면 이 공유 블록 토큰을 매 턴 재전송·재과금하지 않아도 된다.
/// 지금은 CloudAiClient.generateText 가 히스토리 API 없이 프롬프트 전체를 보내므로
/// 여기서 조립하되, **클라가 매 턴 새로 넣는 것은 id + 최근 6턴 + 기억 + 유저 한 줄** 만이다.
const kCounselSharedSystem = '''
[공유 시스템 — 모르페스쿨 상담]
장소: 모르페스쿨(Morpheschool) 3층 상담실. 학교 안전 공간이다.
규칙:
- 폭력·성적 내용·자해 조장을 하지 않는다. 의료·법률 조언은 하지 않는다.
- 은설·흑설·아빠냥·학습 서포터(미르·소라·리안·하온)는 서로의 비밀을 모른다. 플레이어가 직접 말한 것만 안다.
- 기억(memories) 목록만 사실로 쓴다. 목록에 없는 과거는 지어내지 않는다.
- 삭제된 기억은 절대 언급하거나 암시하지 않는다.
- 페르소나 카드의 말투를 유지한다. 한국어로 답한다.
- 출력은 JSON 한 객체만: {"reply":"대사","memoriesToAdd":["짧은 한글 불릿"]}
- memoriesToAdd 는 이번 턴에서 새로 알게 된 사실만. 없거나 중복이면 []
- 불릿은 한 줄, 짧게. 한 캐릭터 기억은 최대 12개.
''';

/// 상담 요청 조립. 공유 블록과 턴 페이로드를 분리해 둔다.
class CounselChatService {
  const CounselChatService();

  /// 클라가 매 턴 보내는 가변 페이로드 (공유 시스템 제외).
  static String buildTurnPayload({
    required CounselCharacterId characterId,
    required List<CounselChatTurn> recentTurns,
    required List<String> memories,
    required String userLine,
  }) {
    final character = CounselCharacter.of(characterId);
    final last6 = recentTurns.length <= 6
        ? recentTurns
        : recentTurns.sublist(recentTurns.length - 6);

    final buf = StringBuffer()
      ..writeln('[characterId] ${characterId.wireId}')
      ..writeln('[personaCard]')
      ..writeln(character.personaCard)
      ..writeln('[memories]');
    if (memories.isEmpty) {
      buf.writeln('(없음)');
    } else {
      for (final m in memories) {
        buf.writeln('- $m');
      }
    }
    buf.writeln('[recentTurns last6]');
    if (last6.isEmpty) {
      buf.writeln('(없음)');
    } else {
      for (final t in last6) {
        final who = t.isUser ? 'USER' : 'ASSISTANT';
        buf.writeln('$who: ${t.text}');
      }
    }
    buf
      ..writeln('[user]')
      ..writeln(userLine.trim());
    return buf.toString();
  }

  /// CloudAiClient 는 채팅 히스토리 API가 없으므로 역할을 붙인 한 프롬프트로 합친다.
  static String composePrompt(String turnPayload) {
    return '$kCounselSharedSystem\n$turnPayload';
  }

  Future<CounselReply> generateReply({
    required CloudAIProvider provider,
    required String apiKey,
    required CounselCharacterId characterId,
    required List<CounselChatTurn> recentTurns,
    required List<String> memories,
    required String userLine,
  }) async {
    final turn = buildTurnPayload(
      characterId: characterId,
      recentTurns: recentTurns,
      memories: memories,
      userLine: userLine,
    );
    final raw = await generateCloudTextDirect(
      provider: provider,
      apiKey: apiKey,
      useServer: provider == CloudAIProvider.grok,
      prompt: composePrompt(turn),
      maxTokens: 700,
      preferJsonObject: true,
    );
    return parseReply(raw);
  }

  static CounselReply parseReply(String raw) {
    final decoded = _tryDecodeJson(raw);
    if (decoded != null) {
      final reply = (decoded['reply'] as String?)?.trim() ?? '';
      final add = <String>[];
      final mem = decoded['memoriesToAdd'];
      if (mem is List) {
        for (final item in mem) {
          if (item is String && item.trim().isNotEmpty) {
            add.add(item.trim());
          }
        }
      }
      if (reply.isNotEmpty) {
        return CounselReply(reply: reply, memoriesToAdd: add);
      }
    }
    final fallback = raw.trim();
    return CounselReply(
      reply: fallback.isEmpty ? '……잠깐, 말을 고르고 있어.' : fallback,
      memoriesToAdd: const [],
    );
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
