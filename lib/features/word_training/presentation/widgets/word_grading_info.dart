import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/word_training/domain/word_grading_policy.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 단어 테스트 등급 기준 안내 (다이얼로그용)
class WordGradingInfo extends StatelessWidget {
  const WordGradingInfo({
    super.key,
    this.testFormat = WordTestFormat.subjective,
  });

  /// 선택 중인 테스트 형식에 맞는 시간 기준을 표시.
  final WordTestFormat testFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sSeconds = formatGradingSeconds(
      WordGradingPolicy.sGradeSecondsFor(testFormat),
    );
    final stepSeconds = formatGradingSeconds(
      WordGradingPolicy.gradeStepSecondsFor(testFormat),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.levelGradingStandard(sSeconds),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.sGradeTime(sSeconds, stepSeconds),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.levelGradingNextStep,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white54,
                  fontSize: 11,
                ),
          ),
        ],
      ),
    );
  }
}
