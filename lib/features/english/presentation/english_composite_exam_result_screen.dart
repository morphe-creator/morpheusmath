import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';

import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/retry_question_utils.dart';
import 'package:morpheusmath/features/english/presentation/english_ai_question_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 종합 유형·실전 시험 결과 + 오답만 다시 풀기.
class EnglishCompositeExamResultScreen extends ConsumerStatefulWidget {
  const EnglishCompositeExamResultScreen({
    super.key,
    required this.result,
  });

  final EnglishCompositeSessionResult result;

  @override
  ConsumerState<EnglishCompositeExamResultScreen> createState() =>
      _EnglishCompositeExamResultScreenState();
}

class _EnglishCompositeExamResultScreenState
    extends ConsumerState<EnglishCompositeExamResultScreen> {
  /// 첫 프레임 후 오답 팝업을 한 번만 자동 표시.
  bool _autoWrongDialogShown = false;

  EnglishCompositeSessionResult get result => widget.result;

  Color _gradeColor(String g) => switch (g) {
        'S' => const Color(0xFFFFD54F),
        'A' => const Color(0xFF81C784),
        'B' => const Color(0xFF64B5F6),
        _ => const Color(0xFFE57373),
      };

  /// wrongAttempts와 동일: earnedPoints < maxPoints 이면 오답.
  bool _isAttemptCorrect(CompositeQuestionAttempt a) =>
      a.earnedPoints >= a.maxPoints;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _autoWrongDialogShown) return;
      if (result.wrongAttempts.isEmpty) return;
      _autoWrongDialogShown = true;
      _showWrongRetryDialog();
    });
  }

  Future<void> _retryWrongs() async {
    final l10n = AppLocalizations.of(context)!;
    final wrongQs = RetryQuestionUtils.prepareForRetry(result.wrongQuestions);
    if (wrongQs.isEmpty) return;

    if (!await WalletStarGate.spendForExam(
      context: context,
      ref: ref,
      actionLabel: l10n.retryWrongOnly,
    )) {
      return;
    }

    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => EnglishAIQuestionScreen(
          title: l10n.retryWrongOnly,
          passage: result.fallbackPassage,
          questions: wrongQs,
          questionType: result.sessionMode,
          trackWrongAnswers: true,
          examStarCharged: true,
        ),
      ),
    );
  }

  Future<void> _showWrongRetryDialog() async {
    final wrongs = result.wrongAttempts;
    if (wrongs.isEmpty || !mounted) return;

    final l10n = AppLocalizations.of(context)!;
    const accent = Color(0xFFE57373);

    final start = await showDialog<bool>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: l10n.retryWrongOnly,
        accentColor: accent,
        maxWidth: 420,
        actions: [
          TextButton(
            style: CosmicDialogShell.cancelButtonStyle,
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.back),
          ),
          FilledButton(
            style: CosmicDialogShell.primaryButtonStyle(accent),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.retryWrongOnly),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '틀린 문제 ${wrongs.length}개',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in wrongs)
                  _NumberChip(
                    number: a.questionIndex + 1,
                    correct: false,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '아래 버튼으로 오답만 다시 풀 수 있습니다.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );

    if (start == true && mounted) {
      await _retryWrongs();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final usePointScore = result.usesPointScoring;
    final acc = result.accuracyPercent;
    final grade = result.gradeLabel;
    final showsGrade = result.showsGrade;
    final totalSec = (result.totalElapsedMs / 1000).toStringAsFixed(1);
    final wrongs = result.wrongAttempts;
    final attempts = result.attempts;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.examResultTitle(result.subtitle)),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: ChalkboardFrame(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 4,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    result.sessionTitle,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (showsGrade && grade != null) ...[
                                    Text(
                                      l10n.gradeLabel,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      grade,
                                      style: TextStyle(
                                        color: _gradeColor(grade),
                                        fontSize: 72,
                                        fontWeight: FontWeight.w900,
                                        height: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ] else ...[
                                    Text(
                                      '10문제 이상 풀면 등급이 표시됩니다',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.55),
                                        fontSize: 12,
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  Text(
                                    l10n.scorePoints(acc),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 1.2,
                          color: Colors.white24,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        Expanded(
                          flex: 6,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  result.subtitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _StatRow(
                                  label: l10n.totalProblems,
                                  value: '${result.totalCount}',
                                ),
                                _StatRow(
                                  label: l10n.correctProblems,
                                  value: usePointScore
                                      ? '${result.totalEarnedPoints.round()}/${result.totalMaxPoints.round()}'
                                      : '${result.correctCount}',
                                ),
                                _StatRow(
                                  label: l10n.wrongProblems,
                                  value: '${result.wrongAttempts.length}',
                                ),
                                _StatRow(
                                  label: usePointScore ? '점수' : l10n.accuracy,
                                  value: '$acc${usePointScore ? '점' : '%'}',
                                ),
                                _StatRow(
                                  label: l10n.elapsedTime,
                                  value: '${totalSec}s',
                                  showDivider: false,
                                ),
                                if (attempts.isNotEmpty) ...[
                                  const SizedBox(height: 14),
                                  Text(
                                    '문제 번호',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const _CorrectWrongLegend(),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final a in attempts)
                                        _NumberChip(
                                          number: a.questionIndex + 1,
                                          correct: _isAttemptCorrect(a),
                                        ),
                                    ],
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
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (wrongs.isNotEmpty)
                        StarBurstButton(
                          scale: ButtonScale.medium,
                          onPressed: _showWrongRetryDialog,
                          child: Text(l10n.retryWrongOnly),
                        ),
                      StarBurstButton(
                        scale: ButtonScale.medium,
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.back),
                      ),
                    ],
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

class _CorrectWrongLegend extends StatelessWidget {
  const _CorrectWrongLegend();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _legendDot(const Color(0xFF81C784)),
        const SizedBox(width: 4),
        const Text(
          '정답',
          style: TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(width: 12),
        _legendDot(const Color(0xFFE57373)),
        const SizedBox(width: 4),
        const Text(
          '오답',
          style: TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }

  Widget _legendDot(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        shape: BoxShape.circle,
        border: Border.all(color: color),
      ),
    );
  }
}

class _NumberChip extends StatelessWidget {
  const _NumberChip({
    required this.number,
    required this.correct,
  });

  final int number;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final color = correct ? const Color(0xFF81C784) : const Color(0xFFE57373);
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.85), width: 1.2),
      ),
      child: Text(
        '$number',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 14,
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70)),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (showDivider) const Divider(color: Colors.white24, height: 6),
        ],
      ),
    );
  }
}
