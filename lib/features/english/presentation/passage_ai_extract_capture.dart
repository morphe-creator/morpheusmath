import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/ai_request_runner.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/passage_ai_extraction_service.dart';
import 'package:morpheusmath/core/services/server_ai_proxy.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

/// 지문생산·데이터생산에서 쓰는 AI 지문 추출 한 사이클.
///
/// 사진을 고른 직후, AI 호출 직전에 노랑 별 [StarEconomy.passageAiExtract]개를
/// 사용한다 (추출 실패 시 환급 없음).
class PassageAiExtractCapture {
  PassageAiExtractCapture._();

  static const _extractionMinWords = 20;

  static int _passageWordCount(PassageAiExtractionResult? result) {
    if (result == null) return 0;
    return EnglishPassage.toDisplayText(
      result.passage,
    ).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }

  static bool isValidExtraction(PassageAiExtractionResult? result) {
    if (result == null) return false;
    if (result.isProblemItem) {
      return result.passage.replaceAll(RegExp(r'\s'), '').length >= 8;
    }
    return _passageWordCount(result) >= _extractionMinWords;
  }

  static Future<PassageAiExtractionResult?> extract(
    BuildContext context,
    WidgetRef ref, {
    required ImageSource source,
    StarLedgerCategory category = StarLedgerCategory.enExtract,
  }) async {
    await syncPreferredProviderFromConfiguredKeys(ref);
    if (!context.mounted) return null;
    final providers = await ensurePassageExtractionProviders(context, ref);
    if (!context.mounted || providers.isEmpty) return null;

    final service = PassageAiExtractionService.instance;
    CloudAIProvider? lastProvider = providers.last;
    Object? lastError;

    try {
      final pickedFile = await service.pickImage(source);
      if (!context.mounted || pickedFile == null) return null;
      final hasCallableProvider = providers.any(
        (p) => callableCloudApiKey(ref, p) != null,
      );
      if (hasCallableProvider) {
        final paid = await WalletStarGate.trySpend(
          context: context,
          ref: ref,
          cost: StarEconomy.passageAiExtract,
          actionLabel: 'AI 지문 추출',
          category: category,
        );
        if (!paid || !context.mounted) return null;
      }
      final diagnosticRequestId =
          'passage-${DateTime.now().millisecondsSinceEpoch}';

      PassageAiExtractionResult? result;

      for (var i = 0; i < providers.length; i++) {
        if (!context.mounted) return null;
        final provider = providers[i];
        lastProvider = provider;
        final apiKey = callableCloudApiKey(ref, provider);
        if (apiKey == null) continue;

        try {
          final extracted = await _extractWithProvider(
            context,
            pickedFile: pickedFile,
            provider: provider,
            apiKey: apiKey,
            isFallback: i > 0,
            diagnosticRequestId: diagnosticRequestId,
            fallbackFromLabel: i > 0
                ? cloudAiProviderLabel(providers[i - 1])
                : null,
          );
          if (isValidExtraction(extracted)) {
            result = extracted;
            break;
          }
        } catch (e) {
          lastError = e;
          if (i < providers.length - 1) continue;
          rethrow;
        }
      }

      if (!context.mounted) return null;
      if (!isValidExtraction(result)) {
        final error = lastError;
        if (error != null) {
          await showCloudAiErrorDialog(
            context,
            error,
            provider: lastProvider,
            actionLabel: 'AI 지문 추출',
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('지문 추출에 실패했습니다. 더 선명한 사진으로 다시 시도해 주세요.'),
            ),
          );
        }
        return null;
      }
      _showDeveloperServerDiagnostic(context);
      return result;
    } catch (e) {
      if (context.mounted) {
        await showCloudAiErrorDialog(
          context,
          e,
          provider: lastProvider,
          actionLabel: 'AI 지문 추출',
        );
      }
      return null;
    }
  }

  static void _showDeveloperServerDiagnostic(BuildContext context) {
    if (!isCloudAiKeyUiAllowedIn(context)) return;
    final diagnostic = ServerAiProxy.lastDiagnostic;
    if (diagnostic == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        backgroundColor: const Color(0xFF263238),
        content: Text(
          '개발자 진단: ${diagnostic.summary}',
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  static Future<PassageAiExtractionResult?> _extractWithProvider(
    BuildContext context, {
    required XFile pickedFile,
    required CloudAIProvider provider,
    required String apiKey,
    required bool isFallback,
    required String diagnosticRequestId,
    required String? fallbackFromLabel,
  }) {
    final providerLabel = cloudAiProviderLabel(provider);

    return AiRequestRunner.runWithProgress<PassageAiExtractionResult?>(
      context: context,
      taskTitle: 'AI 지문 추출 ($providerLabel)',
      accentColor: Colors.greenAccent,
      onStep: (step) async {
        step.report(
          AiRequestProgressSnapshot(
            taskTitle: 'AI 지문 추출 ($providerLabel)',
            attempt: step.attempt,
            maxAttempts: step.maxAttempts,
            statusMessage: isFallback && step.attempt == 1
                ? '${fallbackFromLabel ?? '이전 AI'} 처리 실패 — $providerLabel으로 재시도...'
                : step.attempt == 1
                ? '$providerLabel에 이미지 전송 중...'
                : '$providerLabel ${step.attempt}차 재분석 — 지문 인식 재시도...',
            gaps: const [AiRequestGap(label: '지문 추출', current: 0, target: 1)],
          ),
        );

        final extracted = await PassageAiExtractionService.instance
            .extractFromFile(
              pickedFile,
              apiKey,
              provider: provider,
              diagnosticRequestId: diagnosticRequestId,
              diagnosticAttempt: step.attempt,
            );
        final wordCount = _passageWordCount(extracted);
        final ok = isValidExtraction(extracted);
        if (!ok) {
          ServerAiProxy.developerLog(
            '지문 응답 검증 탈락 · contentKind=${extracted?.contentKind ?? 'unknown'} · '
            '단어수=$wordCount · 글자수=${extracted?.passage.length ?? 0} · '
            '기준=${extracted?.isProblemItem == true ? '8자' : '20단어'}',
            requestId: diagnosticRequestId,
            attempt: step.attempt,
          );
        }

        return AiRequestStepResult(
          value: extracted,
          isComplete: ok || step.attempt >= step.maxAttempts,
          shouldRetry: !ok && step.attempt < step.maxAttempts,
          gaps: [
            AiRequestGap(label: '지문 추출', current: ok ? 1 : 0, target: 1),
            if (!ok)
              AiRequestGap(
                label: '단어 수',
                current: wordCount,
                target: _extractionMinWords,
              ),
          ],
          statusMessage: ok
              ? '$providerLabel 지문 추출 완료 ($wordCount단어)'
              : '$providerLabel ${step.attempt}차 — AI 응답은 받았지만 지문 조건이 부족해 재분석합니다.',
        );
      },
    );
  }
}
