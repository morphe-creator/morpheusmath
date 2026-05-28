import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band_theme.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

Future<void> showLevelDetailDialog(
  BuildContext context,
  SkillLevelDefinition level,
) {
  final locale = Localizations.localeOf(context).languageCode;
  var problemCount = 20;

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final theme = level.gradeBand;
      final l10n = AppLocalizations.of(context)!;
      final inset = responsiveScaled(context, phone: 20, tablet: 48);
      final maxW = responsiveScaled(context, phone: 300, tablet: 380);
      final maxH = MediaQuery.sizeOf(context).height * 0.72;

      if (!level.implemented) {
        return GradeBandDialogShell(
          gradeBand: theme,
          insetPadding: EdgeInsets.symmetric(horizontal: inset, vertical: 16),
          maxWidth: maxW,
          maxHeight: maxH,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _GradeBandBadge(gradeBand: theme, l10n: l10n),
              const SizedBox(height: 8),
              Text(
                level.titleForLocale(locale),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              StarBurstButton(
                scale: ButtonScale.medium,
                onPressed: () => Navigator.pop(dialogContext),
                backgroundColor: theme.accentColor.withValues(alpha: 0.25),
                borderColor: theme.accentColor,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(l10n.comingSoonOk),
              ),
            ],
          ),
        );
      }

      return StatefulBuilder(
        builder: (context, setState) {
          return GradeBandDialogShell(
            gradeBand: theme,
            insetPadding: EdgeInsets.symmetric(horizontal: inset, vertical: 16),
            maxWidth: maxW,
            maxHeight: maxH,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _GradeBandBadge(gradeBand: theme, l10n: l10n),
                const SizedBox(height: 6),
                Text(
                  level.titleForLocale(locale),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                _LevelGradingInfo(level: level),
                const SizedBox(height: 10),
                Text(
                  l10n.problemCount,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final count in [20, 30, 40, 50])
                      _CountChip(
                        count: count,
                        selected: problemCount == count,
                        gradeBand: theme,
                        onTap: () => setState(() => problemCount = count),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StarBurstButton(
                        scale: ButtonScale.medium,
                        onPressed: () => Navigator.pop(dialogContext),
                        backgroundColor: Colors.black.withValues(alpha: 0.06),
                        borderColor: theme.accentColor.withValues(alpha: 0.35),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: StarBurstButton(
                        scale: ButtonScale.medium,
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          context.push(
                            '${AppRoutes.mathQuiz}?levelId=${level.id}&count=$problemCount',
                          );
                        },
                        backgroundColor: theme.accentColor.withValues(alpha: 0.35),
                        borderColor: theme.accentColor,
                        child: Text(l10n.start),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class GradeBandDialogShell extends StatelessWidget {
  const GradeBandDialogShell({
    required this.gradeBand,
    required this.child,
    required this.insetPadding,
    required this.maxWidth,
    required this.maxHeight,
  });

  final GradeBand gradeBand;
  final Widget child;
  final EdgeInsets insetPadding;
  final double maxWidth;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: insetPadding,
      backgroundColor: gradeBand.dialogBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: gradeBand.dialogBorder, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: child,
        ),
      ),
    );
  }
}

class _GradeBandBadge extends StatelessWidget {
  const _GradeBandBadge({
    required this.gradeBand,
    required this.l10n,
  });

  final GradeBand gradeBand;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final label = switch (gradeBand) {
      GradeBand.elementary => l10n.elementary,
      GradeBand.middle => l10n.middle,
      GradeBand.high => l10n.high,
    };

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: gradeBand.accentColor.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: gradeBand.accentColor.withValues(alpha: 0.4),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: gradeBand.accentColor,
          ),
        ),
      ),
    );
  }
}

class _LevelGradingInfo extends StatelessWidget {
  const _LevelGradingInfo({required this.level});

  final SkillLevelDefinition level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sSeconds = formatGradingSeconds(level.effectiveSGradeSeconds);
    final stepSeconds =
        formatGradingSeconds(level.effectiveGradeStepSeconds);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.levelGradingStandard(sSeconds),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.sGradeTime(sSeconds, stepSeconds),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.black.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.levelGradingNextStep,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.black.withValues(alpha: 0.45),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.count,
    required this.selected,
    required this.gradeBand,
    required this.onTap,
  });

  final int count;
  final bool selected;
  final GradeBand gradeBand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? gradeBand.chipSelectedColor
          : Colors.white.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? gradeBand.accentColor : gradeBand.chipBorderColor,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? gradeBand.accentColor
                  : Colors.black.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }
}
