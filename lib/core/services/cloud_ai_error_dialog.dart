import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// Cloud AI (Gemini / OpenAI / Grok) 오류를 사용자 친화 메시지로 해석합니다.
class CloudAiErrorInfo {
  const CloudAiErrorInfo({
    required this.title,
    required this.message,
    this.hint,
    this.accentColor = const Color(0xFFFFB74D),
  });

  final String title;
  final String message;
  final String? hint;
  final Color accentColor;
}

String _providerLabel(CloudAIProvider? provider) => switch (provider) {
  CloudAIProvider.gemini => 'Gemini',
  CloudAIProvider.openai => 'OpenAI (GPT)',
  CloudAIProvider.grok => 'xAI (Grok)',
  null => 'AI',
};

enum _CloudAiErrorKind {
  rateLimit,
  quotaExceeded,
  auth,
  modelNotFound,
  network,
  emptyResponse,
  server,
  generic,
}

bool _msgContainsAny(String msg, List<String> needles) =>
    needles.any(msg.contains);

_CloudAiErrorKind _classifyError(String msg) {
  if (_msgContainsAny(msg, [
    '429',
    'rate limit',
    'rate_limit',
    'too many requests',
    'requests per minute',
    'rpm exceeded',
    'retry after',
  ])) {
    return _CloudAiErrorKind.rateLimit;
  }
  if (_msgContainsAny(msg, [
    'quota',
    'resource_exhausted',
    'resource exhausted',
    'exceeded your',
    'insufficient_quota',
    'billing',
    'usage limit',
    'limit reached',
    '허용치',
    '할당량',
  ])) {
    return _CloudAiErrorKind.quotaExceeded;
  }
  if (_msgContainsAny(msg, [
    'api key',
    'invalid api',
    'permission',
    'unauthorized',
    'authentication',
    'oauth',
    '401',
    '403',
    'forbidden',
    'credentials',
  ])) {
    return _CloudAiErrorKind.auth;
  }
  if (_msgContainsAny(msg, [
    'not found for api version',
    'is not generatecontent',
    'model not found',
    'models/',
    'invalid argument',
    'could not find model',
    'does not exist',
    '찾을 수 없',
    'no such model',
  ])) {
    return _CloudAiErrorKind.modelNotFound;
  }
  if (_msgContainsAny(msg, [
    'socket',
    'connection',
    'network',
    'timeout',
    'timed out',
    'failed host lookup',
    'internet',
    'offline',
    'host lookup',
  ])) {
    return _CloudAiErrorKind.network;
  }
  if (_msgContainsAny(msg, [
    '비어',
    'empty response',
    'empty result',
    'no content',
    '충분한',
    '생성하지 못했',
    '주지 못했',
    '추출하지 못했',
  ])) {
    return _CloudAiErrorKind.emptyResponse;
  }
  if (_msgContainsAny(msg, [
    '500',
    '502',
    '503',
    '504',
    'internal server',
    'service unavailable',
    'bad gateway',
  ])) {
    return _CloudAiErrorKind.server;
  }
  return _CloudAiErrorKind.generic;
}

String _actionPrefix(AppLocalizations l10n, String? actionLabel) {
  final action = actionLabel?.trim();
  if (action == null || action.isEmpty) return '';
  return '$action ';
}

/// 원시 API 오류를 로케일별 안내 문구로 변환합니다.
CloudAiErrorInfo interpretCloudAiError(
  Object error, {
  required AppLocalizations l10n,
  CloudAIProvider? provider,
  String? actionLabel,
}) {
  final providerName = _providerLabel(provider);
  final actionPrefix = _actionPrefix(l10n, actionLabel);
  final msg = error.toString().toLowerCase();
  final kind = _classifyError(msg);

  switch (kind) {
    case _CloudAiErrorKind.rateLimit:
      return CloudAiErrorInfo(
        title: l10n.cloudAiErrorRateLimitTitle,
        accentColor: const Color(0xFFFFB74D),
        message: l10n.cloudAiErrorRateLimitMessage(actionPrefix, providerName),
        hint: l10n.cloudAiErrorRateLimitHint,
      );
    case _CloudAiErrorKind.quotaExceeded:
      return CloudAiErrorInfo(
        title: l10n.cloudAiErrorQuotaTitle,
        accentColor: const Color(0xFFFF8A65),
        message: l10n.cloudAiErrorQuotaMessage(actionPrefix, providerName),
        hint: provider == CloudAIProvider.gemini
            ? l10n.cloudAiErrorQuotaHintGemini
            : l10n.cloudAiErrorQuotaHintOther,
      );
    case _CloudAiErrorKind.auth:
      return CloudAiErrorInfo(
        title: l10n.cloudAiErrorAuthTitle,
        accentColor: const Color(0xFFEF5350),
        message: l10n.cloudAiErrorAuthMessage(actionPrefix, providerName),
        hint: switch (provider) {
          CloudAIProvider.gemini => l10n.cloudAiErrorAuthHintGemini,
          CloudAIProvider.grok =>
            'console.grok.x.ai 에서 xai- 로 시작하는 API 키를 확인하세요.',
          _ => null,
        },
      );
    case _CloudAiErrorKind.modelNotFound:
      return CloudAiErrorInfo(
        title: l10n.cloudAiErrorModelNotFoundTitle,
        accentColor: const Color(0xFFFFB74D),
        message: l10n.cloudAiErrorModelNotFoundMessage(
          actionPrefix,
          providerName,
        ),
        hint: l10n.cloudAiErrorModelNotFoundHint,
      );
    case _CloudAiErrorKind.network:
      return CloudAiErrorInfo(
        title: l10n.cloudAiErrorNetworkTitle,
        accentColor: const Color(0xFF4FC3F7),
        message: l10n.cloudAiErrorNetworkMessage(actionPrefix, providerName),
      );
    case _CloudAiErrorKind.emptyResponse:
      return CloudAiErrorInfo(
        title: l10n.cloudAiErrorEmptyResponseTitle,
        accentColor: const Color(0xFFFFB74D),
        message: l10n.cloudAiErrorEmptyResponseMessage(
          actionPrefix,
          providerName,
        ),
        hint: provider == CloudAIProvider.grok
            ? 'Grok은 문제 유형 생성 시 JSON 응답이 길어질 수 있습니다. '
                  '앱을 최신 버전으로 업데이트한 뒤 다시 시도하거나, '
                  '잠시 후 재시도해 보세요.'
            : null,
      );
    case _CloudAiErrorKind.server:
      return CloudAiErrorInfo(
        title: l10n.cloudAiErrorServerTitle,
        accentColor: const Color(0xFFFFB74D),
        message: l10n.cloudAiErrorServerMessage(actionPrefix, providerName),
      );
    case _CloudAiErrorKind.generic:
      return CloudAiErrorInfo(
        title: l10n.cloudAiErrorGenericTitle,
        accentColor: const Color(0xFFFFB74D),
        message: l10n.cloudAiErrorGenericMessage(actionPrefix, providerName),
        hint: l10n.cloudAiErrorGenericHint,
      );
  }
}

/// SnackBar 대신 우주 테마 팝업으로 Cloud AI 오류를 표시합니다.
Future<void> showCloudAiErrorDialog(
  BuildContext context,
  Object error, {
  CloudAIProvider? provider,
  String? actionLabel,
  bool mentionWifi = false,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final info = interpretCloudAiError(
    error,
    l10n: l10n,
    provider: provider,
    actionLabel: actionLabel,
  );
  final hideApiKeyHints = !isCloudAiKeyUiAllowedIn(context);
  final showDeveloperDetails = isCloudAiKeyUiAllowedIn(context);
  final developerDetails = showDeveloperDetails
      ? error.toString().replaceFirst('Exception: ', '')
      : null;
  final hint =
      hideApiKeyHints &&
          info.hint != null &&
          (info.hint!.contains('API') ||
              info.hint!.contains('키') ||
              info.hint!.toLowerCase().contains('key'))
      ? '잠시 후 다시 시도해 주세요. 문제가 계속되면 인터넷 연결과 로그인을 확인해 주세요.'
      : info.hint;
  final message = mentionWifi && !info.message.contains('Wi-Fi')
      ? '${info.message}\n\nWi-Fi 연결을 확인한 뒤 다시 시도해 주세요.'
      : info.message;

  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => CosmicDialogShell(
      title: info.title,
      accentColor: info.accentColor,
      maxWidth: 420,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(
            l10n.confirm,
            style: TextStyle(
              color: info.accentColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.55,
              ),
            ),
            if (hint != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: info.accentColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 16,
                      color: info.accentColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hint,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (developerDetails != null &&
                developerDetails.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF5350).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFEF5350).withValues(alpha: 0.45),
                  ),
                ),
                child: SelectableText(
                  '개발자 원문 오류\n$developerDetails',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
