import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/cloud_ai_client.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_appeal.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_models.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';

/// 이의 제기 한 번을 끝까지 처리한다. 취소·실패면 null.
typedef ComboAppealRunner =
    Future<ComboAppealReview?> Function(
      BuildContext context,
      WidgetRef ref,
      ComboWritingItem item,
      String learnerAnswer,
    );

/// 영어 지문생산소·AI 문제 이의제기와 같은 AI 경로(generateCloudText →
/// 서버 aiComplete 또는 관리자 로컬 키)를 그대로 쓴다. 새 서버·키 없음.
///
/// 1. 노랑별 1개를 쓴다(확인 창).
/// 2. 문제·모범답안·학습자 답안을 보내 세 가지 판정을 받는다.
/// 3. AI가 정답으로 인정하면 노랑별 1개를 돌려준다.
///    응답을 못 받거나 해석하지 못하면 판정이 없었으니 역시 돌려준다.
Future<ComboAppealReview?> runComboAppealWithCloudAi(
  BuildContext context,
  WidgetRef ref,
  ComboWritingItem item,
  String learnerAnswer,
) async {
  final provider = resolveActiveCloudProvider(ref);
  if (!await ensureCloudApiKeyFor(context, ref, provider)) return null;
  if (!context.mounted) return null;

  final paid = await WalletStarGate.trySpend(
    context: context,
    ref: ref,
    cost: ComboWritingAppeal.yellowCost,
    actionLabel: '실전영작훈련 이의 제기 AI 판정',
    kind: StarKind.yellow,
    category: StarLedgerCategory.enGrammar,
    contentId: item.id,
    requireConfirm: true,
  );
  if (!paid || !context.mounted) return null;

  Future<void> refund(String label) async {
    await ref
        .read(gamificationRepositoryProvider)
        .addStars(
          StarKind.yellow,
          ComboWritingAppeal.yellowCost,
          category: StarLedgerCategory.refund,
          labelKo: label,
          contentId: item.id,
        );
    ref.invalidate(gamificationRepositoryProvider);
  }

  try {
    final raw = await generateCloudText(
      ref,
      provider: provider,
      prompt: ComboWritingAppeal.buildPrompt(
        item: item,
        learnerAnswer: learnerAnswer,
      ),
      maxTokens: CloudAiClient.problemGenerationMaxTokens,
      preferJsonObject: true,
    );
    final review = ComboWritingAppeal.parse(raw);
    if (review == null) {
      throw Exception('AI 판정 응답을 해석하지 못했습니다.');
    }
    if (review.verdict == ComboAppealVerdict.accepted) {
      await refund('실전영작훈련 이의 제기 인정 환급');
    }
    return review;
  } catch (e) {
    await refund('실전영작훈련 이의 제기 판정 실패 환급');
    if (context.mounted) {
      await showCloudAiErrorDialog(
        context,
        e,
        provider: provider,
        actionLabel: '실전영작훈련 이의 제기 AI 판정',
      );
    }
    return null;
  }
}
