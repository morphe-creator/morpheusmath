import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({super.key, required this.result});

  final QuizSessionResult result;

  Color _gradeColor(String grade) => switch (grade) {
    'S' => const Color(0xFFFFD54F),
    'A' => const Color(0xFF81C784),
    'B' => const Color(0xFF64B5F6),
    _ => const Color(0xFFE57373),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = findSkillLevel(result.levelId);
    final locale = Localizations.localeOf(context).languageCode;
    final title = level?.titleForLocale(locale) ?? result.levelTitle;
    final totalSec = (result.totalElapsedMs / 1000).toStringAsFixed(1);
    final avgSec = (result.averageMsPerQuestion / 1000).toStringAsFixed(1);
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.quizResult, style: AppTypography.appBarTitle(context)),
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: ChalkboardFrame(
              padding: EdgeInsets.fromLTRB(
                compact ? 12 : 16,
                compact ? 10 : 14,
                compact ? 12 : 16,
                compact ? 10 : 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: compact ? 4 : 5,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l10n.gradeLabel,
                                    style: AppTypography.chalkLabel(context),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    result.grade.label,
                                    style: AppTypography.gradeLetter(
                                      context,
                                      color: _gradeColor(result.grade.label),
                                    ),
                                  ),
                                  SizedBox(height: compact ? 16 : 22),
                                  Text(
                                    l10n.totalScore,
                                    style: AppTypography.chalkLabel(context),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${result.totalScore}',
                                    style: AppTypography.gradeScore(context),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 1.5,
                          margin: EdgeInsets.symmetric(
                            vertical: compact ? 4 : 8,
                          ),
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                        Expanded(
                          flex: compact ? 5 : 6,
                          child: SingleChildScrollView(
                            padding: EdgeInsets.only(
                              left: compact ? 10 : 16,
                              right: compact ? 2 : 6,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: AppTypography.chalkTitle(context),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: compact ? 8 : 12),
                                _StatRow(
                                  label: l10n.timeScore,
                                  value: '${result.timeScore}',
                                ),
                                _StatRow(
                                  label: l10n.accuracyScore,
                                  value: '${result.accuracyScore}',
                                ),
                                _StatRow(
                                  label: l10n.problemCount,
                                  value: '${result.totalCount}',
                                ),
                                _StatRow(
                                  label: l10n.correctCount,
                                  value: '${result.correctCount}',
                                ),
                                _StatRow(
                                  label: l10n.wrongCount,
                                  value: '${result.wrongCount}',
                                ),
                                _StatRow(
                                  label: l10n.totalTime,
                                  value: '${totalSec}s',
                                ),
                                _StatRow(
                                  label: l10n.averageTime,
                                  value: '${avgSec}s',
                                  showDivider: false,
                                ),
                                if (result.wrongProblemNumbers.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.redAccent.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.redAccent.withValues(
                                          alpha: 0.35,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      '${l10n.wrongProblems}: ${result.wrongProblemNumbers.join(', ')}',
                                      style: AppTypography.statLabel(context)
                                          .copyWith(
                                        color: Colors.redAccent.shade100,
                                        fontSize: compact ? 11 : 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (result.wrongCount > 0) ...[
                          StarBurstButton(
                            scale: ButtonScale.medium,
                            onPressed: () {
                              final wrongProblems = [
                                for (final a in result.attempts)
                                  if (!a.isCorrect) a.problem,
                              ];
                              context.push(
                                '${AppRoutes.mathQuiz}?levelId=${result.levelId}&count=${wrongProblems.length}&retry=1',
                                extra: wrongProblems,
                              );
                            },
                            child: Text(l10n.retryWrong),
                          ),
                          const SizedBox(width: 8),
                        ],
                        StarBurstButton(
                          scale: ButtonScale.medium,
                          onPressed: () => context.go(AppRoutes.mathTraining),
                          child: Text(l10n.backToMap),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: AppTypography.statLabel(context)),
              ),
              Text(value, style: AppTypography.statValue(context)),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.white.withValues(alpha: 0.1),
          ),
      ],
    );
  }
}
