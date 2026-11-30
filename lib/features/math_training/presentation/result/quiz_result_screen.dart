import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_progress.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class QuizResultScreen extends ConsumerStatefulWidget {
  const QuizResultScreen({super.key, required this.result});

  final QuizSessionResult result;

  @override
  ConsumerState<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends ConsumerState<QuizResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_syncStudyPlan());
    });
  }

  Future<void> _syncStudyPlan() async {
    try {
      final repo = ref.read(studyPlanRepositoryProvider);
      final plan = repo.load();
      if (plan == null) return;
      final update = applyQuizSessionToStudyPlan(
        plan: plan,
        now: DateTime.now(),
        levelId: widget.result.levelId,
        passed: studyPlanQuizSessionPassed(widget.result.grade),
      );
      if (!update.changed) return;
      await repo.save(update.plan);
      ref.read(studyPlanRefreshProvider.notifier).refresh();
    } catch (_) {
      // 학습 계획이 없거나, prefs를 못 읽는 테스트에서는 건너뛴다.
    }
  }

  Color _gradeColor(String grade) => switch (grade) {
    'S' => const Color(0xFFFFD54F),
    'A' => const Color(0xFF81C784),
    'B' => const Color(0xFF64B5F6),
    _ => const Color(0xFFE57373),
  };

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final l10n = AppLocalizations.of(context)!;
    final level = findSkillLevel(result.levelId);
    final locale = Localizations.localeOf(context).languageCode;
    final title = level?.titleForLocale(locale) ?? result.levelTitle;
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: const Color(0xFF1B3A22),
          foregroundColor: const Color(0xFFF6EED4),
          title: Text(
            l10n.quizResult,
            style: AppTypography.appBarTitle(context),
          ),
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
                                  _GradeResultBadge(
                                    grade: result.grade.label,
                                    color: _gradeColor(result.grade.label),
                                  ),
                                  SizedBox(height: compact ? 16 : 22),
                                  Text(
                                    l10n.totalScore,
                                    style: AppTypography.chalkLabel(context),
                                  ),
                                  const SizedBox(height: 4),
                                  _AnimatedResultValue(
                                    value: result.totalScore,
                                    order: 7,
                                    style: AppTypography.gradeScore(context)
                                        .copyWith(
                                          color: _gradeColor(
                                            result.grade.label,
                                          ),
                                        ),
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
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                padding: EdgeInsets.only(
                                  left: compact ? 10 : 16,
                                  right: compact ? 2 : 6,
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight,
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        title,
                                        style: AppTypography.chalkTitle(
                                          context,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: compact ? 8 : 12),
                                      _StatRow(
                                        label: l10n.timeScore,
                                        value: result.timeScore,
                                        order: 0,
                                        icon: Icons.timer_outlined,
                                      ),
                                      _StatRow(
                                        label: l10n.accuracyScore,
                                        value: result.accuracyScore,
                                        order: 1,
                                        icon: Icons.verified_outlined,
                                      ),
                                      _StatRow(
                                        label: l10n.problemCount,
                                        value: result.totalCount,
                                        order: 2,
                                        icon:
                                            Icons.format_list_numbered_rounded,
                                      ),
                                      _StatRow(
                                        label: l10n.correctCount,
                                        value: result.correctCount,
                                        order: 3,
                                        icon:
                                            Icons.check_circle_outline_rounded,
                                        color: const Color(0xFFB8E6BD),
                                      ),
                                      _StatRow(
                                        label: l10n.wrongCount,
                                        value: result.wrongCount,
                                        order: 4,
                                        icon: Icons.highlight_off_rounded,
                                        color: const Color(0xFFFFC2AE),
                                      ),
                                      _StatRow(
                                        label: l10n.totalTime,
                                        value: result.totalElapsedMs / 1000,
                                        order: 5,
                                        icon: Icons.schedule_rounded,
                                        decimals: 1,
                                        suffix: 's',
                                      ),
                                      _StatRow(
                                        label: l10n.averageTime,
                                        value:
                                            result.averageMsPerQuestion / 1000,
                                        order: 6,
                                        icon: Icons.speed_rounded,
                                        decimals: 1,
                                        suffix: 's',
                                      ),
                                      if (result
                                          .wrongProblemNumbers
                                          .isNotEmpty) ...[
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
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: Colors.redAccent
                                                  .withValues(alpha: 0.35),
                                            ),
                                          ),
                                          child: Text(
                                            '${l10n.wrongProblems}: ${result.wrongProblemNumbers.join(', ')}',
                                            style:
                                                AppTypography.statLabel(
                                                  context,
                                                ).copyWith(
                                                  color:
                                                      Colors.redAccent.shade100,
                                                  fontSize: compact ? 11 : 12,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 별 소모 안내 + 맵으로 버튼을 같은 행에 배치
                  Builder(
                    builder: (context) {
                      final g = result.grade.label;
                      final isHigh = g == 'S' || g == 'A';
                      final starMsg = isHigh
                          ? '등급이 A또는 S임으로 하늘 별이 소진되지 않습니다!'
                          : '등급이 B이하임으로 하늘 별이 1개 소모됩니다...';
                      final starChip = Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isHigh
                              ? Colors.green.withValues(alpha: 0.15)
                              : Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isHigh
                                ? Colors.greenAccent
                                : Colors.orangeAccent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              color: isHigh
                                  ? const Color(0xFF38BDF8)
                                  : Colors.orange,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                starMsg,
                                style: AppTypography.statLabel(context)
                                    .copyWith(
                                      color: isHigh
                                          ? Colors.greenAccent.shade100
                                          : Colors.orange.shade100,
                                      fontWeight: FontWeight.w600,
                                      fontSize: compact ? 11 : 12,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      );
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: starChip),
                          const SizedBox(width: 8),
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
                      );
                    },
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

class _AnimatedResultValue extends StatelessWidget {
  const _AnimatedResultValue({
    required this.value,
    required this.order,
    required this.style,
    this.decimals = 0,
    this.suffix = '',
    this.builder,
  });
  final num value;
  final int order;
  final TextStyle style;
  final int decimals;
  final String suffix;
  final Widget Function(BuildContext, Widget, double)? builder;

  String _format(num number) => '${number.toStringAsFixed(decimals)}$suffix';

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 1600),
      builder: (context, progress, _) {
        final start = order * 0.065;
        final t = reduceMotion
            ? 1.0
            : Curves.easeOutCubic.transform(
                ((progress - start) / 0.5).clamp(0.0, 1.0),
              );
        final text = Semantics(
          label: _format(value),
          child: ExcludeSemantics(
            child: Text(_format(value * t), style: style, maxLines: 1),
          ),
        );
        return builder?.call(context, text, t) ?? text;
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    required this.order,
    required this.icon,
    this.decimals = 0,
    this.suffix = '',
    this.color = const Color(0xFFF6EED4),
  });
  final String label;
  final num value;
  final int order;
  final IconData icon;
  final int decimals;
  final String suffix;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;
    return _AnimatedResultValue(
      value: value,
      order: order,
      decimals: decimals,
      suffix: suffix,
      style: AppTypography.statValue(context).copyWith(color: color),
      builder: (context, number, progress) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - progress)),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 16,
              vertical: compact ? 10 : 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.045),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: compact ? 16 : 22,
                  color: color.withValues(alpha: 0.75),
                ),
                SizedBox(width: compact ? 6 : 12),
                Expanded(
                  child: Text(label, style: AppTypography.statLabel(context)),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(fit: BoxFit.scaleDown, child: number),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GradeResultBadge extends StatefulWidget {
  const _GradeResultBadge({required this.grade, required this.color});

  final String grade;
  final Color color;

  @override
  State<_GradeResultBadge> createState() => _GradeResultBadgeState();
}

class _GradeResultBadgeState extends State<_GradeResultBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _isCelebrating => widget.grade == 'S';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  void _syncAnimation() {
    if (_isCelebrating && !MediaQuery.disableAnimationsOf(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _GradeResultBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradeText = Text(
      widget.grade,
      style: AppTypography.gradeLetter(context, color: widget.color),
    );
    if (!_isCelebrating) return gradeText;

    return SizedBox(
      width: scaled(context, 170).clamp(120.0, 220.0).toDouble(),
      height: scaled(context, 130).clamp(96.0, 170.0).toDouble(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _SGradePartyPowderPainter(progress: _controller.value),
            child: Center(child: gradeText),
          );
        },
      ),
    );
  }
}

class _SGradePartyPowderPainter extends CustomPainter {
  const _SGradePartyPowderPainter({required this.progress});

  final double progress;

  static const _colors = [
    Color(0xFFFFD54F),
    Color(0xFFFF8A65),
    Color(0xFF81C784),
    Color(0xFF64B5F6),
    Color(0xFFBA68C8),
    Color(0xFFFFFFFF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.fill;
    const count = 42;

    for (var i = 0; i < count; i++) {
      final seed = i * 37.0;
      final phase = (progress + (i % 11) / 11) % 1.0;
      final angle = seed * 0.017 + phase * math.pi * 2;
      final radius = size.shortestSide * (0.32 + 0.24 * phase);
      final wobble = math.sin(progress * math.pi * 2 + i) * 7;
      final p =
          center +
          Offset(
            math.cos(angle) * (radius + wobble),
            math.sin(angle) * (radius * 0.62 + wobble * 0.45),
          );
      final alpha = (1 - (phase - 0.45).abs()).clamp(0.35, 1.0).toDouble();
      paint.color = _colors[i % _colors.length].withValues(alpha: alpha);

      final particleSize = 2.4 + (i % 4) * 0.9;
      if (i.isEven) {
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(angle + progress * math.pi);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: particleSize * 1.8,
              height: particleSize,
            ),
            const Radius.circular(1.2),
          ),
          paint,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(p, particleSize, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SGradePartyPowderPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
