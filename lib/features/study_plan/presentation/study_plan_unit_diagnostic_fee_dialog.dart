import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_unit_diagnostic_fee_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_unit_diagnostic_fee.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_theme.dart';

/// 안내를 띄운 뒤, 유료면 노랑별을 차감하고 무료 사용을 기록한다.
/// 차감 시점: 진단 화면을 열기 전. 중단·완료 때 다시 차감하지 않는다.
Future<bool> confirmAndChargeStudyPlanUnitDiagnostic({
  required BuildContext context,
  required WidgetRef ref,
  required String subjectId,
}) {
  final repo = ref.read(studyPlanUnitDiagnosticFeeRepositoryProvider);
  return runStudyPlanUnitDiagnosticFeeStart(
    subjectId: subjectId,
    repo: repo,
    confirm: ({required bool isFirstFree, required int yellowCost}) async {
      if (!context.mounted) return false;
      return showStudyPlanUnitDiagnosticFeeDialog(
        context: context,
        isFirstFree: isFirstFree,
        yellowCost: yellowCost,
      );
    },
    spendYellow: (int cost) async {
      if (!context.mounted) return false;
      return WalletStarGate.trySpend(
        context: context,
        ref: ref,
        cost: cost,
        actionLabel: '단원 진단',
        kind: StarKind.yellow,
        requireConfirm: false,
        category: StarLedgerCategory.studyPlanDiagnostic,
        contentId: 'study_plan_unit_diagnostic:$subjectId',
      );
    },
  );
}

Future<bool> showStudyPlanUnitDiagnosticFeeDialog({
  required BuildContext context,
  required bool isFirstFree,
  required int yellowCost,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StudyPlanUnitDiagnosticFeeDialog(
      isFirstFree: isFirstFree,
      yellowCost: yellowCost,
    ),
  );
  return result == true;
}

class StudyPlanUnitDiagnosticFeeDialog extends StatelessWidget {
  const StudyPlanUnitDiagnosticFeeDialog({
    super.key,
    required this.isFirstFree,
    required this.yellowCost,
  });

  final bool isFirstFree;
  final int yellowCost;

  @override
  Widget build(BuildContext context) {
    final body = isFirstFree
        ? '이 과목의 단원 진단은 처음 1회만 무료예요.'
        : '노랑별 $yellowCost개를 사용해요.\n'
            '진단을 끝까지 하지 않고 나가도 별은 다시 빠지지 않아요.';
    final confirmLabel = isFirstFree ? '무료로 시작' : '노랑별 $yellowCost개 사용';

    return Dialog(
      backgroundColor: StudyPlanTheme.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '단원 진단을 시작할까요?',
              style: TextStyle(
                color: StudyPlanTheme.text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              body,
              style: TextStyle(
                color: StudyPlanTheme.muted,
                fontSize: 15,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: StudyPlanTheme.text,
                      backgroundColor: StudyPlanTheme.card,
                      side: const BorderSide(color: StudyPlanTheme.text),
                      minimumSize: const Size(0, 48),
                    ),
                    child: const Text('취소'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: StudyPlanTheme.accent,
                      foregroundColor: StudyPlanTheme.onAccent,
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
