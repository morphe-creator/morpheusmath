import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/math_training/data/practical_exam_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/skill_tree_tab_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/widgets/gamification_header.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 실전학습소. 유형 트리. 1단원부터.
class PracticalExamTrainingScreen extends ConsumerStatefulWidget {
  const PracticalExamTrainingScreen({super.key});

  @override
  ConsumerState<PracticalExamTrainingScreen> createState() =>
      _PracticalExamTrainingScreenState();
}

class _PracticalExamTrainingScreenState
    extends ConsumerState<PracticalExamTrainingScreen> {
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
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomMath);
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: const Color(0xFF1B3A4A),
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
            title: const Text('실전학습소 · 중1 1단원'),
            actions: const [WalletStarAppBarAction(focus: StarKind.blue)],
          ),
          body: SafeArea(
            child: Column(
              children: [
                const GamificationHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    '유형1~5 순서 · 소인수분해·최대공약수 · 1단원 종합',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFF6EED4),
                    ),
                  ),
                ),
                Expanded(
                  child: SkillTreeTabPanel(
                    tab: MathSkillTab.numbersAndExpressions,
                    l10n: l10n,
                    levelsOverride: practicalExamSkillLevels,
                    lockGradeBand: GradeBand.middle,
                    hideGradeSelect: true,
                    categoryOrderOverride: practicalExamCategoryOrder,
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
