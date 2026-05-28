import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/skill_tree_map.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class SkillTreeTabPanel extends ConsumerStatefulWidget {
  const SkillTreeTabPanel({
    super.key,
    required this.tab,
    required this.l10n,
    this.showGradeSelectionHint = false,
    this.onGradeSelectionHintComplete,
  });

  final MathSkillTab tab;
  final AppLocalizations l10n;
  final bool showGradeSelectionHint;
  final VoidCallback? onGradeSelectionHintComplete;

  @override
  ConsumerState<SkillTreeTabPanel> createState() => _SkillTreeTabPanelState();
}

class _SkillTreeTabPanelState extends ConsumerState<SkillTreeTabPanel> {
  late GradeBand _gradeBand;
  bool _showScoresOnNodes = false;

  GradeBand _defaultBandForTab(MathSkillTab tab) => switch (tab) {
    MathSkillTab.equations => GradeBand.middle,
    MathSkillTab.probability => GradeBand.high,
    MathSkillTab.functions => GradeBand.middle,
    MathSkillTab.sequences => GradeBand.middle,
    MathSkillTab.geometry => GradeBand.middle,
    _ => GradeBand.elementary,
  };

  @override
  void initState() {
    super.initState();
    _gradeBand = _defaultBandForTab(widget.tab);
  }

  @override
  void didUpdateWidget(covariant SkillTreeTabPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tab != widget.tab) {
      _gradeBand = _defaultBandForTab(widget.tab);
      _showScoresOnNodes = false;
    }
  }

  void _toggleScoreDisplay() {
    setState(() => _showScoresOnNodes = !_showScoresOnNodes);
  }

  void _startWrongPool(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = ref.read(mathWrongRepositoryProvider).loadAll().length;
    if (count < MathWrongRepository.minToStart) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.mathWrongPoolNeedMore(MathWrongRepository.minToStart)),
        ),
      );
      return;
    }
    context.push('${AppRoutes.mathQuiz}?mode=wrong&count=$count');
  }

  void _cycleGradeBand() {
    setState(() {
      _showScoresOnNodes = false;
      _gradeBand = switch (_gradeBand) {
        GradeBand.elementary => GradeBand.middle,
        GradeBand.middle => GradeBand.high,
        GradeBand.high => GradeBand.elementary,
      };
    });
  }

  List<OperationCategory>? get _categoryOrder {
    if (widget.tab == MathSkillTab.numbersAndExpressions) {
      return numbersOperationCategories;
    }
    if (widget.tab == MathSkillTab.probability) {
      return probabilityOperationCategories;
    }
    if (widget.tab == MathSkillTab.functions) {
      return functionOperationCategories;
    }
    if (widget.tab == MathSkillTab.sequences) {
      return sequenceOperationCategories;
    }
    if (widget.tab == MathSkillTab.geometry) {
      return null;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(skillTreeRefreshProvider);
    ref.watch(mathWrongRefreshProvider);
    final wrongCount = ref.read(mathWrongRepositoryProvider).loadAll().length;
    final levels = levelsForTabAndBand(widget.tab, _gradeBand);
    final repo = ref.watch(trainingScoreRepositoryProvider);
    final levelIds = levels.map((l) => l.id);
    final bestGrades = repo.gradesForLevels(levelIds);
    final bestScores = repo.scoresForLevels(levelIds);

    return Container(
      key: ValueKey('${widget.tab.name}_$_gradeBand'),
      margin: EdgeInsets.fromLTRB(
        0,
        scaledSpacing(context, 8),
        scaledSpacing(context, 16),
        scaledSpacing(context, 16),
      ),
      child: SkillTreeMap(
        levels: levels,
        gradeBand: _gradeBand,
        bestGrades: bestGrades,
        bestScores: bestScores,
        showScoresOnNodes: _showScoresOnNodes,
        onGradeBandTap: _cycleGradeBand,
        onScoreCheckTap: _toggleScoreDisplay,
        categoryOrder: _categoryOrder,
        geometrySections: widget.tab == MathSkillTab.geometry
            ? geometrySkillTreeSections
            : null,
        showGradeSelectionHint: widget.showGradeSelectionHint,
        onGradeSelectionHintComplete: widget.onGradeSelectionHintComplete,
        wrongPoolCount: wrongCount,
        onWrongPoolTap: () => _startWrongPool(context),
      ),
    );
  }
}
