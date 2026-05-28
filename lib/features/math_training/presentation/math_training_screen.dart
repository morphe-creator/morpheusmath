import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/skill_tree_tab_panel.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

enum MathTrainingTab {
  numbersAndExpressions,
  equations,
  functions,
  probability,
  geometry,
  sequences,
}

extension on MathTrainingTab {
  MathSkillTab get skillTab => switch (this) {
    MathTrainingTab.numbersAndExpressions =>
      MathSkillTab.numbersAndExpressions,
    MathTrainingTab.equations => MathSkillTab.equations,
    MathTrainingTab.functions => MathSkillTab.functions,
    MathTrainingTab.probability => MathSkillTab.probability,
    MathTrainingTab.geometry => MathSkillTab.geometry,
    MathTrainingTab.sequences => MathSkillTab.sequences,
  };

  bool get hasSkillTree => switch (this) {
    MathTrainingTab.numbersAndExpressions => true,
    MathTrainingTab.equations => true,
    MathTrainingTab.functions => true,
    MathTrainingTab.probability => true,
    MathTrainingTab.geometry => true,
    MathTrainingTab.sequences => true,
  };

  String label(AppLocalizations l10n) => switch (this) {
    MathTrainingTab.numbersAndExpressions => l10n.tabNumbersAndExpressions,
    MathTrainingTab.equations => l10n.tabEquations,
    MathTrainingTab.functions => l10n.tabFunctions,
    MathTrainingTab.probability => l10n.tabProbability,
    MathTrainingTab.geometry => l10n.tabGeometry,
    MathTrainingTab.sequences => l10n.tabSequences,
  };
}

class MathTrainingScreen extends StatefulWidget {
  const MathTrainingScreen({super.key});

  @override
  State<MathTrainingScreen> createState() => _MathTrainingScreenState();
}

class _MathTrainingScreenState extends State<MathTrainingScreen> {
  MathTrainingTab _selected = MathTrainingTab.numbersAndExpressions;
  var _showGradeSelectionHint = true;

  void _dismissGradeSelectionHint() {
    if (!_showGradeSelectionHint) return;
    setState(() => _showGradeSelectionHint = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tabWidth = responsiveScaled(context, phone: 64, tablet: 84);

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.main);
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: StarBurstButton(
              scale: ButtonScale.small,
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.main);
                }
              },
              padding: const EdgeInsets.all(8),
              borderRadius: 10,
              child: const Icon(Icons.arrow_back, size: 18),
            ),
            title: Text(l10n.mathTrainingTitle),
          ),
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: tabWidth + scaledSpacing(context, 12),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: scaledSpacing(context, 6),
                        bottom: scaledSpacing(context, 8),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final tab in MathTrainingTab.values) ...[
                              _TabLabelButton(
                                label: tab.label(l10n),
                                selected: _selected == tab,
                                width: tabWidth,
                                onTap: () => setState(() => _selected = tab),
                              ),
                              SizedBox(height: scaledSpacing(context, 6)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _TabContentPanel(
                    tab: _selected,
                    l10n: l10n,
                    showGradeSelectionHint: _showGradeSelectionHint,
                    onGradeSelectionHintComplete: _dismissGradeSelectionHint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabLabelButton extends StatelessWidget {
  const _TabLabelButton({
    required this.label,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return StarBurstButton(
      onPressed: onTap,
      scale: ButtonScale.small,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      borderRadius: 12,
      backgroundColor: selected
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.45)
          : Colors.white.withValues(alpha: 0.08),
      child: SizedBox(
        width: width,
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.buttonLabel(context, scale: ButtonScale.small)
              .copyWith(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            height: 1.15,
          ),
        ),
      ),
    );
  }
}

class _TabContentPanel extends StatelessWidget {
  const _TabContentPanel({
    required this.tab,
    required this.l10n,
    required this.showGradeSelectionHint,
    required this.onGradeSelectionHintComplete,
  });

  final MathTrainingTab tab;
  final AppLocalizations l10n;
  final bool showGradeSelectionHint;
  final VoidCallback onGradeSelectionHintComplete;

  @override
  Widget build(BuildContext context) {
    if (tab.hasSkillTree) {
      return SkillTreeTabPanel(
        tab: tab.skillTab,
        l10n: l10n,
        showGradeSelectionHint: showGradeSelectionHint,
        onGradeSelectionHintComplete: onGradeSelectionHintComplete,
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Container(
        key: ValueKey(tab),
        margin: const EdgeInsets.fromLTRB(0, 8, 16, 16),
        padding: responsivePadding(context),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
        ),
        child: Center(
          child: Text(
            '${tab.label(l10n)}\n${l10n.tabComingSoon}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ),
      ),
    );
  }
}
