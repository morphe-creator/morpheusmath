import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/korean/presentation/korean_child_dialog.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

Future<LearnerGradeChoice?> showLearnerGradePrompt(
  BuildContext context, {
  required Future<void> Function(LearnerGradeChoice choice) onSave,
  LearnerGradeChoice? current,
}) {
  return showDialog<LearnerGradeChoice>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return KoreanChildDialog(
        title: '학년을 알려 주세요',
        content: const Text(
          '진단을 맞추려면 학년을 고르세요. 보호자나 일반 학습자는 「학년 없음」을 고르면 진단을 건너뛰어요. 나중에 프로필에서 다시 바꿀 수 있어요.',
        ),
        actions: [
          for (final choice in LearnerGradeChoice.values)
            TextButton(
              style: choice == LearnerGradeChoice.none
                  ? KoreanChildDialog.outlinedButtonStyle()
                  : KoreanChildDialog.textButtonStyle(),
              onPressed: () async {
                await onSave(choice);
                if (ctx.mounted) Navigator.pop(ctx, choice);
              },
              child: Text(
                choice == current
                    ? '${choice.labelKo} (지금)'
                    : choice.labelKo,
              ),
            ),
        ],
      );
    },
  );
}

/// 프로필·로비에서 학년을 다시 고르는 학습지 화면.
class LearnerGradeSettingsScreen extends ConsumerWidget {
  const LearnerGradeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(learnerGradeRepositoryProvider).load();
    return MathDiagnosticPaperScaffold(
      title: '학년 설정',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          const Text(
            '진단평가에 쓰는 학년입니다. 보호자나 일반 학습자는 「학년 없음」을 고르면 됩니다.',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          for (final choice in LearnerGradeChoice.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MathDiagnosticPaperCard(
                onTap: () async {
                  await ref.read(learnerGradeRepositoryProvider).save(choice);
                  if (context.mounted) Navigator.pop(context, choice);
                },
                child: Row(
                  children: [
                    Icon(
                      current == choice
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: current == choice
                          ? KoreanChildDialog.primary
                          : SocialStudyChrome.line,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        choice.labelKo,
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
