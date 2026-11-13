import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/math_training/data/advanced_academy_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/skill_tree_tab_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/widgets/gamification_header.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 수학고등학습소. 고난도 대단원 트리.
class MathAdvancedTrainingScreen extends ConsumerStatefulWidget {
  const MathAdvancedTrainingScreen({super.key});

  @override
  ConsumerState<MathAdvancedTrainingScreen> createState() =>
      _MathAdvancedTrainingScreenState();
}

class _MathAdvancedTrainingScreenState
    extends ConsumerState<MathAdvancedTrainingScreen> {
  MathSkillTab _tab = MathSkillTab.numbersAndExpressions;

  static const _tabs = <(MathSkillTab, String)>[
    (MathSkillTab.numbersAndExpressions, '수와 식'),
    (MathSkillTab.equations, '방정식'),
    (MathSkillTab.functions, '함수'),
    (MathSkillTab.geometry, '도형'),
    (MathSkillTab.probability, '확률·통계'),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted && ref.read(backgroundMusicEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).startBackground());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levels =
        advancedAcademySkillLevels.where((l) => l.tab == _tab).toList();
    final categoryOrder =
        levels.map((l) => l.category).toSet().toList(growable: false);

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomMath);
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: const Color(0xFF3A1B4A),
            foregroundColor: const Color(0xFFF6EED4),
            leading: StarBurstButton(
              scale: ButtonScale.small,
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.classroomMath);
                }
              },
              padding: const EdgeInsets.all(8),
              borderRadius: 10,
              child: const Icon(Icons.arrow_back, size: 18),
            ),
            title: Text(
              l10n.mathAdvancedTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: const [
              WalletStarAppBarAction(focus: StarKind.blue),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                GamificationHeader(
                  middle: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final t in _tabs)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: _AdvTab(
                              label: t.$2,
                              selected: _tab == t.$1,
                              onTap: () => setState(() => _tab = t.$1),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: SkillTreeTabPanel(
                    tab: _tab,
                    l10n: l10n,
                    levelsOverride: levels,
                    lockGradeBand: GradeBand.high,
                    hideGradeSelect: true,
                    categoryOrderOverride: categoryOrder,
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

class _AdvTab extends StatelessWidget {
  const _AdvTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: selected ? Colors.white : Colors.white70,
        backgroundColor: selected
            ? const Color(0xFF7B1FA2).withValues(alpha: 0.55)
            : Colors.white.withValues(alpha: 0.08),
        padding: EdgeInsets.symmetric(
          horizontal: scaled(context, 10),
          vertical: scaled(context, 6),
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          fontSize: scaledFont(context, 12),
        ),
      ),
    );
  }
}
