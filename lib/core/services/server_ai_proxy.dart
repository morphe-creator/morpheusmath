import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';

class ServerAiDiagnostic {
  const ServerAiDiagnostic({
    required this.requestedProvider,
    required this.providerUsed,
    required this.mode,
    this.operation,
    this.requestId,
    this.attempt,
    this.fallbackFrom,
    this.openaiError,
    this.grokError,
    this.failure,
  });

  final String requestedProvider;
  final String? providerUsed;
  final String mode;
  final String? operation;
  final String? requestId;
  final int? attempt;
  final String? fallbackFrom;
  final String? openaiError;
  final String? grokError;
  final String? failure;

  String get summary {
    final prefix = operation == null ? '' : '$operation · ';
    if (providerUsed == 'grok' && fallbackFrom == 'openai') {
      return '${prefix}GPT 실패 후 Grok 성공'
          '${openaiError == null ? '' : ' · GPT 원인: ${_short(openaiError!)}'}';
    }
    if (providerUsed == 'openai') return '${prefix}GPT 성공';
    if (providerUsed == 'grok') return '${prefix}Grok 성공';
    return '${prefix}AI 서버 실패${failure == null ? '' : ' · ${_short(failure!)}'}';
  }

  static String _short(String value) {
    final clean = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    return clean.length <= 220 ? clean : '${clean.substring(0, 220)}…';
  }
}

/// Firebase Callable `aiComplete` 프록시 (서버: OPENAI_API_KEY → XAI_API_KEY 폴백).
///
/// 리전은 Cloud Functions 배포 리전(`asia-northeast3`)과 동일해야 합니다.
class ServerAiProxy {
  ServerAiProxy._();

  static const region = 'asia-northeast3';
  static const callableName = 'aiComplete';

  static FirebaseFunctions get _functions =>
      FirebaseFunctions.instanceFor(region: region);

  static ServerAiDiagnostic? _lastDiagnostic;
  static ServerAiDiagnostic? get lastDiagnostic => _lastDiagnostic;

  static bool _openaiToGrokFallbackOccurred = false;

  /// 다단계 분석 시작 전에 호출해, 이전 작업의 폴백 여부를 지웁니다.
  static void beginFallbackWatch() {
    _openaiToGrokFallbackOccurred = false;
  }

  /// 이번 구간에서 GPT→Grok 폴백이 한 번이라도 있었으면 true를 반환하고 표시를 지웁니다.
  static bool consumeOpenaiToGrokFallback() {
    final occurred = _openaiToGrokFallbackOccurred;
    _openaiToGrokFallbackOccurred = false;
    return occurred;
  }

  static bool _isOpenaiToGrokFallback(ServerAiDiagnostic diagnostic) =>
      diagnostic.providerUsed == 'grok' && diagnostic.fallbackFrom == 'openai';

  static bool get _developerDiagnosticsEnabled =>
      FamilyAccessPolicy.externalAiAndMediaAllowed &&
      AdminConfig.isAdminEmail(FirebaseAuth.instance.currentUser?.email);

  static void _record(ServerAiDiagnostic diagnostic) {
    _lastDiagnostic = diagnostic;
    if (_isOpenaiToGrokFallback(diagnostic)) {
      _openaiToGrokFallbackOccurred = true;
    }
    if (_developerDiagnosticsEnabled) {
      final request = diagnostic.requestId == null
          ? ''
          : ' [요청ID=${diagnostic.requestId}]';
      final attempt = diagnostic.attempt == null
          ? ''
          : ' [시도=${diagnostic.attempt}]';
      debugPrint('[AI 개발자 진단]$request$attempt ${diagnostic.summary}');
      if (diagnostic.grokError != null) {
        debugPrint('[AI 개발자 진단] Grok 원인: ${diagnostic.grokError}');
      }
    }
  }

  /// 서버 호출은 성공했지만 후속 결과 검증에서 탈락한 경우의 개발자 로그.
  /// 일반 사용자에게는 절대 노출하지 않습니다.
  static void developerLog(String message, {String? requestId, int? attempt}) {
    if (!_developerDiagnosticsEnabled) return;
    final request = requestId == null ? '' : ' [요청ID=$requestId]';
    final retry = attempt == null ? '' : ' [시도=$attempt]';
    debugPrint('[AI 개발자 진단]$request$retry $message');
  }

  /// 텍스트 또는 비전 완료. 로컬 API 키 경로가 아닐 때만 호출하세요.
  static Future<String> complete({
    required String provider,
    required String prompt,
    int maxTokens = 800,
    bool preferJsonObject = false,
    List<VisionImageInput>? images,
    String? model,
    String? operation,
    String? requestId,
    int? attempt,
  }) async {
    FamilyAccessPolicy.requireExternalAi();
    if (FirebaseAuth.instance.currentUser == null) {
      throw StateError('서버 AI를 쓰려면 Firebase 로그인이 필요합니다.');
    }

    final hasImages = images != null && images.isNotEmpty;
    _lastDiagnostic = null;
    final payload = <String, dynamic>{
      'provider': provider,
      'mode': hasImages ? 'vision' : 'text',
      'prompt': prompt,
      'maxTokens': maxTokens,
      'preferJsonObject': preferJsonObject,
      if (model != null && model.trim().isNotEmpty) 'model': model.trim(),
      if (hasImages)
        'images': [
          for (final img in images)
            {'mimeType': img.mimeType, 'base64': base64Encode(img.bytes)},
        ],
    };

    try {
      final callable = _functions.httpsCallable(
        callableName,
        options: HttpsCallableOptions(timeout: const Duration(seconds: 120)),
      );
      final result = await callable.call(payload);
      final data = result.data;
      if (data is Map) {
        final providerUsed = data['providerUsed']?.toString();
        final fallbackFrom = data['fallbackFrom']?.toString();
        _record(
          ServerAiDiagnostic(
            requestedProvider: provider,
            providerUsed: providerUsed,
            mode: hasImages ? 'vision' : 'text',
            operation: operation,
            requestId: requestId,
            attempt: attempt,
            fallbackFrom: fallbackFrom,
            openaiError: data['openaiError']?.toString(),
            grokError: data['grokError']?.toString(),
          ),
        );
        final text = data['text'];
        if (text is String && text.trim().isNotEmpty) {
          return text.trim();
        }
      }
      throw StateError('서버 AI가 빈 응답을 반환했습니다.');
    } on FirebaseFunctionsException catch (e) {
      _record(
        ServerAiDiagnostic(
          requestedProvider: provider,
          providerUsed: null,
          mode: hasImages ? 'vision' : 'text',
          operation: operation,
          requestId: requestId,
          attempt: attempt,
          failure: '${e.code}: ${e.message ?? e}',
        ),
      );
      switch (e.code) {
        case 'unauthenticated':
          throw StateError('서버 AI: 로그인이 필요합니다. (${e.message ?? e.code})');
        case 'not-found':
          throw StateError('서버 AI 함수를 찾을 수 없습니다. 배포·리전($region)을 확인하세요.');
        case 'resource-exhausted':
          throw StateError('서버 AI 요청이 너무 많습니다. 잠시 후 다시 시도하세요.');
        case 'failed-precondition':
          throw StateError('서버 AI 준비 안 됨: ${e.message ?? e.code}');
        case 'invalid-argument':
          throw StateError('서버 AI 요청 오류: ${e.message ?? e.code}');
        default:
          throw StateError('서버 AI 오류 (${e.code}): ${e.message ?? e}');
      }
    }
  }
}
