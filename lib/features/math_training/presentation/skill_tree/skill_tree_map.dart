import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band_theme.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/operation_category_l10n.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/grade_selection_hint.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/level_detail_dialog.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 4행(덧셈·뺄셈·곱셈·나눗셈) × 가로(Lv1→Lv2→…) 슬라이드 스킬트리
class SkillTreeMap extends StatefulWidget {
  const SkillTreeMap({
    super.key,
    required this.levels,
    required this.gradeBand,
    required this.onGradeBandTap,
    this.bestGrades = const {},
    this.bestScores = const {},
    this.showScoresOnNodes = false,
    this.onScoreCheckTap,
    this.categoryOrder,
    this.geometrySections,
    this.showGradeSelectionHint = false,
    this.onGradeSelectionHintComplete,
    this.wrongPoolCount = 0,
    this.onWrongPoolTap,
  });

  final List<SkillLevelDefinition> levels;
  final GradeBand gradeBand;
  final VoidCallback onGradeBandTap;
  final Map<String, MathGrade?> bestGrades;
  final Map<String, int?> bestScores;
  final bool showScoresOnNodes;
  final VoidCallback? onScoreCheckTap;
  final List<OperationCategory>? categoryOrder;
  final List<GeometrySkillTreeSection>? geometrySections;
  final bool showGradeSelectionHint;
  final VoidCallback? onGradeSelectionHintComplete;
  final int wrongPoolCount;
  final VoidCallback? onWrongPoolTap;

  @override
  State<SkillTreeMap> createState() => _SkillTreeMapState();
}

class _SkillTreeMapState extends State<SkillTreeMap> {
  static const _nodeGapX = 6.0;
  static const _connectorWidth = 14.0;
  static const _treeVerticalPadding = 4.0;

  final _scrollController = ScrollController();

  List<OperationCategory> get _categories {
    if (widget.categoryOrder != null) {
      return widget.categoryOrder!
          .where((cat) => widget.levels.any((l) => l.category == cat))
          .toList();
    }
    final seen = <OperationCategory>{};
    final result = <OperationCategory>[];
    for (final level in widget.levels) {
      if (seen.add(level.category)) {
        result.add(level.category);
      }
    }
    return result;
  }

  int get _rowCount {
    if (widget.geometrySections != null) return 1;
    return _categories.length.clamp(1, 8);
  }

  Color _geometryBranchTint(GeometrySkillBranch branch) => switch (branch) {
        GeometrySkillBranch.point => const Color(0xFFCE93D8),
        GeometrySkillBranch.line => const Color(0xFF4DD0E1),
        GeometrySkillBranch.plane => const Color(0xFF90CAF9),
      };

  Color _categoryTint(OperationCategory category) => switch (category) {
    OperationCategory.addition => const Color(0xFF81C784),
    OperationCategory.subtraction => const Color(0xFF64B5F6),
    OperationCategory.multiplication => const Color(0xFFFFB74D),
    OperationCategory.division => const Color(0xFFBA68C8),
    OperationCategory.exponents => const Color(0xFF4DB6AC),
    OperationCategory.basicEquation => const Color(0xFF7986CB),
    OperationCategory.distributiveEquation => const Color(0xFF9575CD),
    OperationCategory.fractionEquation => const Color(0xFF4FC3F7),
    OperationCategory.systemEquation => const Color(0xFFF06292),
    OperationCategory.countingPrinciple => const Color(0xFFCE93D8),
    OperationCategory.permutation => const Color(0xFFAB47BC),
    OperationCategory.coordinatePlane => const Color(0xFF80DEEA),
    OperationCategory.linearFunction => const Color(0xFF90CAF9),
    OperationCategory.arithmeticSequence => const Color(0xFFAED581),
    OperationCategory.lineSegmentRay => const Color(0xFF4DD0E1),
    OperationCategory.segmentDistance => const Color(0xFF81D4FA),
    OperationCategory.verticalAngles => const Color(0xFFFFCC80),
    OperationCategory.pointLinePlane => const Color(0xFFCE93D8),
    OperationCategory.parallelAngles => const Color(0xFFA5D6A7),
    OperationCategory.triangleCongruence => const Color(0xFF90CAF9),
  };

  void _handleGradeBandTap() {
    widget.onGradeSelectionHintComplete?.call();
    widget.onGradeBandTap();
  }

  String _nodeLabel(SkillLevelDefinition level) {
    if (level.category == OperationCategory.multiplication &&
        level.id.startsWith('mul_')) {
      final table = level.id.replaceFirst('mul_', '');
      return '×${int.parse(table)}';
    }
    if (level.id.startsWith('M-') ||
        level.id.startsWith('H-') ||
        level.id.startsWith('SEQ-')) {
      final parts = level.id.split('-');
      return parts.length >= 3 ? parts.last : 'Lv${level.levelNumber}';
    }
    return 'Lv${level.levelNumber}';
  }

  String _gradeBandLabel(AppLocalizations l10n) => switch (widget.gradeBand) {
    GradeBand.elementary => l10n.elementary,
    GradeBand.middle => l10n.middle,
    GradeBand.high => l10n.high,
  };

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;
    final categories = _categories;
    final bandTheme = widget.gradeBand;
    final labelWidth =
        responsiveScaled(context, phone: 52, tablet: 68);
    final nodeWidth =
        responsiveScaled(context, phone: 58, tablet: 76);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            StarBurstButton(
              scale: ButtonScale.small,
              onPressed: _handleGradeBandTap,
              backgroundColor: bandTheme.zoneColor.withValues(alpha: 0.45),
              borderColor: bandTheme.accentColor,
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: compact ? 5 : 6,
              ),
              child: Text(
                _gradeBandLabel(l10n),
                style: TextStyle(
                  fontSize: compact ? 12 : 13,
                  fontWeight: FontWeight.bold,
                  color: bandTheme.accentColor,
                ),
              ),
            ),
            if (widget.onScoreCheckTap != null) ...[
              SizedBox(width: scaledSpacing(context, 8)),
              StarBurstButton(
                scale: ButtonScale.small,
                onPressed: widget.onScoreCheckTap,
                backgroundColor: widget.showScoresOnNodes
                    ? bandTheme.accentColor.withValues(alpha: 0.35)
                    : Colors.white.withValues(alpha: 0.1),
                borderColor: widget.showScoresOnNodes
                    ? bandTheme.accentColor
                    : bandTheme.accentColor.withValues(alpha: 0.65),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 12,
                  vertical: compact ? 5 : 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      size: compact ? 14 : 16,
                      color: bandTheme.accentColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.scoreCheck,
                      style: TextStyle(
                        fontSize: compact ? 11 : 12,
                        fontWeight: FontWeight.bold,
                        color: bandTheme.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (widget.showGradeSelectionHint) ...[
              SizedBox(width: scaledSpacing(context, 8)),
              Expanded(
                child: GradeSelectionHint(
                  text: l10n.gradeSelectionHint,
                  color: bandTheme.accentColor,
                  onComplete: () =>
                      widget.onGradeSelectionHintComplete?.call(),
                ),
              ),
            ] else ...[
              const Spacer(),
            ],
            if (widget.onWrongPoolTap != null) ...[
              SizedBox(width: scaledSpacing(context, 8)),
              StarBurstButton(
                scale: ButtonScale.small,
                onPressed: widget.onWrongPoolTap,
                backgroundColor: widget.wrongPoolCount > 0
                    ? Colors.redAccent.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.08),
                borderColor: widget.wrongPoolCount > 0
                    ? Colors.redAccent.withValues(alpha: 0.7)
                    : Colors.white24,
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 12,
                  vertical: compact ? 5 : 6,
                ),
                child: Text(
                  l10n.mathWrongPoolButton(widget.wrongPoolCount),
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.bold,
                    color: widget.wrongPoolCount > 0
                        ? Colors.redAccent.shade100
                        : Colors.white54,
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: scaledSpacing(context, 6)),
        Expanded(
          child: widget.levels.isEmpty
              ? Center(
                  child: Text(
                    l10n.tabComingSoon,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: compact ? 13 : 15,
                    ),
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: bandTheme.zoneColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: bandTheme.accentColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final availableHeight =
                            constraints.maxHeight - _treeVerticalPadding * 2;
                        final rowHeight = availableHeight / _rowCount;
                        final nodeOuterPad = scaledSpacing(context, compact ? 4 : 6);
                        final nodeHeight = (rowHeight - nodeOuterPad).clamp(
                          scaled(context, 24),
                          scaled(context, 46),
                        );

                        return SingleChildScrollView(
                          controller: _scrollController,
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: _treeVerticalPadding,
                          ),
                          child: widget.geometrySections != null
                              ? _GeometryTreeRow(
                                  sections: widget.geometrySections!,
                                  levels: widget.levels,
                                  bestGrades: widget.bestGrades,
                                  bestScores: widget.bestScores,
                                  showScoresOnNodes: widget.showScoresOnNodes,
                                  rowHeight: availableHeight,
                                  labelWidth: labelWidth,
                                  nodeWidth: nodeWidth,
                                  nodeHeight: nodeHeight,
                                  nodeGapX: _nodeGapX,
                                  connectorWidth: _connectorWidth,
                                  compact: compact,
                                  locale: locale,
                                  l10n: l10n,
                                  nodeLabel: _nodeLabel,
                                  branchTint: _geometryBranchTint,
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (var i = 0; i < categories.length; i++)
                                      _OperationRow(
                                        key: ValueKey(categories[i]),
                                        category: categories[i],
                                        levels: widget.levels
                                            .where(
                                              (l) =>
                                                  l.category == categories[i],
                                            )
                                            .toList(),
                                        bestGrades: widget.bestGrades,
                                        bestScores: widget.bestScores,
                                        showScoresOnNodes:
                                            widget.showScoresOnNodes,
                                        color: _categoryTint(categories[i]),
                                        rowHeight: i == categories.length - 1
                                            ? availableHeight -
                                                rowHeight.floorToDouble() *
                                                    (categories.length - 1)
                                            : rowHeight.floorToDouble(),
                                        labelWidth: labelWidth,
                                        nodeWidth: nodeWidth,
                                        nodeHeight: nodeHeight,
                                        nodeGapX: _nodeGapX,
                                        connectorWidth: _connectorWidth,
                                        compact: compact,
                                        locale: locale,
                                        l10n: l10n,
                                        nodeLabel: _nodeLabel,
                                      ),
                                  ],
                                ),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _GeometryTreeRow extends StatelessWidget {
  const _GeometryTreeRow({
    required this.sections,
    required this.levels,
    required this.bestGrades,
    required this.bestScores,
    required this.showScoresOnNodes,
    required this.rowHeight,
    required this.labelWidth,
    required this.nodeWidth,
    required this.nodeHeight,
    required this.nodeGapX,
    required this.connectorWidth,
    required this.compact,
    required this.locale,
    required this.l10n,
    required this.nodeLabel,
    required this.branchTint,
  });

  final List<GeometrySkillTreeSection> sections;
  final List<SkillLevelDefinition> levels;
  final Map<String, MathGrade?> bestGrades;
  final Map<String, int?> bestScores;
  final bool showScoresOnNodes;
  final double rowHeight;
  final double labelWidth;
  final double nodeWidth;
  final double nodeHeight;
  final double nodeGapX;
  final double connectorWidth;
  final bool compact;
  final String locale;
  final AppLocalizations l10n;
  final String Function(SkillLevelDefinition level) nodeLabel;
  final Color Function(GeometrySkillBranch branch) branchTint;

  SkillLevelDefinition? _levelById(String id) {
    for (final level in levels) {
      if (level.id == id) return level;
    }
    return null;
  }

  Widget _connector() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: connectorWidth,
          child: Center(
            child: Container(
              height: 2,
              color: Colors.white30,
            ),
          ),
        ),
        SizedBox(width: nodeGapX),
      ],
    );
  }

  Widget _branchLabel(GeometrySkillBranch branch, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: labelWidth,
          child: Center(
            child: Text(
              branch.label(l10n),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 12 : 13,
                height: 1.1,
              ),
            ),
          ),
        ),
        Container(
          width: 1,
          height: rowHeight * 0.55,
          color: color.withValues(alpha: 0.35),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var needsConnector = false;

    for (final section in sections) {
      final color = branchTint(section.branch);
      if (needsConnector) {
        children.add(_connector());
      }
      children.add(_branchLabel(section.branch, color));
      needsConnector = true;

      for (final levelId in section.levelIds) {
        final level = _levelById(levelId);
        if (level == null) continue;
        children.add(_connector());
        children.add(
          _LevelNode(
            label: nodeLabel(level),
            subtitle: level.titleForLocale(locale),
            color: color,
            bestGrade: bestGrades[level.id],
            bestScore: bestScores[level.id],
            showScore: showScoresOnNodes,
            compact: compact,
            width: nodeWidth,
            height: nodeHeight,
            implemented: level.implemented,
            onTap: () => showLevelDetailDialog(context, level),
          ),
        );
      }
    }

    return SizedBox(
      height: rowHeight,
      child: ClipRect(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width: 4),
              ...children,
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _OperationRow extends StatelessWidget {
  const _OperationRow({
    super.key,
    required this.category,
    required this.levels,
    required this.bestGrades,
    required this.bestScores,
    required this.showScoresOnNodes,
    required this.color,
    required this.rowHeight,
    required this.labelWidth,
    required this.nodeWidth,
    required this.nodeHeight,
    required this.nodeGapX,
    required this.connectorWidth,
    required this.compact,
    required this.locale,
    required this.l10n,
    required this.nodeLabel,
  });

  final OperationCategory category;
  final List<SkillLevelDefinition> levels;
  final Map<String, MathGrade?> bestGrades;
  final Map<String, int?> bestScores;
  final bool showScoresOnNodes;
  final Color color;
  final double rowHeight;
  final double labelWidth;
  final double nodeWidth;
  final double nodeHeight;
  final double nodeGapX;
  final double connectorWidth;
  final bool compact;
  final String locale;
  final AppLocalizations l10n;
  final String Function(SkillLevelDefinition level) nodeLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: rowHeight,
      child: ClipRect(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            border: Border(
              bottom: BorderSide(color: color.withValues(alpha: 0.2)),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
            SizedBox(
              width: labelWidth,
              child: Center(
                child: Text(
                  category.label(l10n),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: compact ? 11 : 12,
                    height: 1.1,
                  ),
                ),
              ),
            ),
            Container(
              width: 1,
              height: rowHeight * 0.55,
              color: color.withValues(alpha: 0.35),
            ),
            const SizedBox(width: 4),
            for (var i = 0; i < levels.length; i++) ...[
              if (i > 0) ...[
                SizedBox(
                  width: connectorWidth,
                  child: Center(
                    child: Container(
                      height: 2,
                      color: Colors.white30,
                    ),
                  ),
                ),
                SizedBox(width: nodeGapX),
              ],
              _LevelNode(
                label: nodeLabel(levels[i]),
                subtitle: levels[i].titleForLocale(locale),
                color: color,
                bestGrade: bestGrades[levels[i].id],
                bestScore: bestScores[levels[i].id],
                showScore: showScoresOnNodes,
                compact: compact,
                width: nodeWidth,
                height: nodeHeight,
                implemented: levels[i].implemented,
                onTap: () => showLevelDetailDialog(context, levels[i]),
              ),
              if (i < levels.length - 1) SizedBox(width: nodeGapX),
            ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.width,
    required this.height,
    required this.implemented,
    this.bestGrade,
    this.bestScore,
    this.showScore = false,
    this.compact = false,
  });

  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final double width;
  final double height;
  final bool implemented;
  final MathGrade? bestGrade;
  final int? bestScore;
  final bool showScore;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final gradeBorder = bestGrade != null;
    final borderColor = gradeBorder
        ? bestGrade!.skillTreeBorderColor
        : color.withValues(alpha: implemented ? 0.9 : 0.5);
    final borderWidth =
        gradeBorder ? MathGrade.skillTreeBorderWidth : null;
    final scoreHighlight = showScore && bestScore != null;

    return Opacity(
      opacity: implemented ? 1 : 0.55,
      child: StarBurstButton(
        scale: ButtonScale.small,
        onPressed: onTap,
        backgroundColor: showScore
            ? (scoreHighlight
                ? bestGrade?.skillTreeBorderColor.withValues(alpha: 0.22) ??
                    color.withValues(alpha: 0.45)
                : color.withValues(alpha: implemented ? 0.4 : 0.22))
            : color.withValues(alpha: implemented ? 0.55 : 0.25),
        borderColor: borderColor,
        borderWidth: borderWidth,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 3 : 5,
          vertical: compact ? 1 : 2,
        ),
        borderRadius: 10,
        child: SizedBox(
          width: width,
          height: height,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: showScore ? _scoreModeContent() : _titleModeContent(),
          ),
        ),
      ),
    );
  }

  Widget _titleModeContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: compact ? 11 : 12,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: compact ? 7 : 8),
        ),
      ],
    );
  }

  Widget _scoreModeContent() {
    final hasScore = bestScore != null;
    final scoreText = hasScore ? '${bestScore!}' : '—';
    final scoreColor = hasScore
        ? (bestGrade?.skillTreeBorderColor ?? Colors.white)
        : Colors.white38;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: compact ? 9 : 10,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          scoreText,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: compact ? 15 : 17,
            color: scoreColor,
            height: 1,
          ),
        ),
        if (bestGrade != null) ...[
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: bestGrade!.skillTreeBorderColor.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: bestGrade!.skillTreeBorderColor.withValues(alpha: 0.7),
              ),
            ),
            child: Text(
              bestGrade!.label,
              style: TextStyle(
                fontSize: compact ? 8 : 9,
                fontWeight: FontWeight.w800,
                color: bestGrade!.skillTreeBorderColor,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
