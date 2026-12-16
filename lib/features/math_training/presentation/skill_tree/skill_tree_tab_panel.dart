import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/equation_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart'
    show geometryOperationCategories;
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/skill_tree_map.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_math.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class SkillTreeTabPanel extends ConsumerStatefulWidget {
  const SkillTreeTabPanel({
    super.key,
    required this.tab,
    required this.l10n,
    this.levelsOverride,
    this.lockGradeBand,
    this.hideGradeSelect = false,
    this.categoryOrderOverride,
    this.lanes,
  });

  final MathSkillTab tab;
  final AppLocalizations l10n;
  /// 수학고등학습소처럼 별도 레벨 목록을 쓸 때.
  final List<SkillLevelDefinition>? levelsOverride;
  final GradeBand? lockGradeBand;
  final bool hideGradeSelect;
  final List<OperationCategory>? categoryOrderOverride;
  /// 진도별 보기 단원 행. 있으면 개념 카테고리·도형/방정식 분기를 쓰지 않는다.
  final List<SkillTreeLane>? lanes;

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
    MathSkillTab.sequences => GradeBand.high,
    MathSkillTab.geometry => GradeBand.middle,
    MathSkillTab.matrices => GradeBand.high,
    MathSkillTab.sets => GradeBand.high,
    _ => GradeBand.elementary,
  };

  @override
  void initState() {
    super.initState();
    _gradeBand = widget.lockGradeBand ?? _defaultBandForTab(widget.tab);
  }

  @override
  void didUpdateWidget(covariant SkillTreeTabPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 개념 트리를 바꾸어도 사용자가 선택한 학교급은 유지한다.
    // 진도별 보기처럼 학교급을 명시적으로 고정한 경우에만 갱신한다.
    if (oldWidget.lockGradeBand != widget.lockGradeBand &&
        widget.lockGradeBand != null) {
      _gradeBand = widget.lockGradeBand!;
    }
    if (oldWidget.tab != widget.tab ||
        oldWidget.lockGradeBand != widget.lockGradeBand) {
      _showScoresOnNodes = false;
    }
  }

  void _toggleScoreDisplay() {
    setState(() => _showScoresOnNodes = !_showScoresOnNodes);
  }

  Future<void> _onWrongPoolTap(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(mathWrongRepositoryProvider);
    final count = repo.loadAll().length;

    if (count == 0) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.mathWrongPoolEmpty)),
      );
      return;
    }

    if (!context.mounted) return;
    final action = await showDialog<_WrongPoolDialogAction>(
      context: context,
      builder: (ctx) {
        final canStart = count >= MathWrongRepository.minToStart;
        return AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          title: Text(
            l10n.mathWrongPoolTitle,
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.mathWrongPoolStartConfirm(count),
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.mathWrongPoolStreakHint,
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              if (!canStart) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.mathWrongPoolNeedMore(MathWrongRepository.minToStart),
                  style: const TextStyle(
                    color: Colors.orangeAccent,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(_WrongPoolDialogAction.cancel),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(ctx).pop(_WrongPoolDialogAction.clear),
              child: Text(
                l10n.mathWrongPoolClearAction,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
            FilledButton(
              onPressed: canStart
                  ? () => Navigator.of(ctx).pop(_WrongPoolDialogAction.start)
                  : null,
              child: Text(l10n.mathWrongPoolStartAction),
            ),
          ],
        );
      },
    );

    if (!context.mounted || action == null) return;

    if (action == _WrongPoolDialogAction.start) {
      final n = repo.loadAll().length;
      if (n < MathWrongRepository.minToStart) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.mathWrongPoolNeedMore(MathWrongRepository.minToStart),
            ),
          ),
        );
        return;
      }
      context.push('${AppRoutes.mathQuiz}?mode=wrong&count=$n');
      return;
    }

    if (action == _WrongPoolDialogAction.clear) {
      await _confirmClearWrongPool(context);
    }
  }

  Future<void> _confirmClearWrongPool(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        title: Text(
          l10n.clearWrongNoteTitle,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          l10n.mathWrongPoolClearConfirm,
          style: const TextStyle(color: Colors.white70, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.mathWrongPoolClearAction),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    await ref.read(mathWrongRepositoryProvider).clearAll();
    ref.read(mathWrongRefreshProvider.notifier).refresh();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.mathWrongPoolClearDone)),
    );
  }

  void _cycleGradeBand() {
    if (widget.lockGradeBand != null) return;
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
    if (widget.categoryOrderOverride != null) {
      return widget.categoryOrderOverride;
    }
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
    if (widget.tab == MathSkillTab.matrices) {
      return matricesOperationCategories;
    }
    if (widget.tab == MathSkillTab.sets) {
      return setsOperationCategories;
    }
    if (widget.tab == MathSkillTab.calculus) {
      return calculusOperationCategories; // 극한 → 미분 → 적분
    }
    if (widget.tab == MathSkillTab.geometry) {
      // 고등: 공수2 도형의 방정식 줄기 우선 / 중등: 기존 도형 줄기
      return _gradeBand == GradeBand.high
          ? highGeometryOperationCategories
          : geometryOperationCategories;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(skillTreeRefreshProvider);
    ref.watch(mathWrongRefreshProvider);
    final wrongCount = ref.read(mathWrongRepositoryProvider).loadAll().length;
    final levels = widget.lanes != null
        ? [
            for (final lane in widget.lanes!) ...lane.levels,
          ]
        : widget.levelsOverride ??
            levelsForTabAndBand(widget.tab, _gradeBand);
    final repo = ref.watch(trainingScoreRepositoryProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final unlockAll = ContentProgression.unlockAll(prefs);
    final levelIds = levels.map((l) => l.id);
    final bestGrades = repo.gradesForLevels(levelIds);
    final bestScores = repo.scoresForLevels(levelIds);
    final bestAvgTimes = repo.avgTimesForLevels(levelIds);

    final accent = _gradeBand == GradeBand.elementary
        ? const Color(0xFF4FC3F7)
        : _gradeBand == GradeBand.middle
            ? const Color(0xFF81C784)
            : const Color(0xFFCE93D8);

    return Container(
      key: ValueKey('${widget.tab.name}_$_gradeBand'),
      margin: const EdgeInsets.fromLTRB(0, 2, 8, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.hasBoundedHeight &&
                  constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : MediaQuery.sizeOf(context).height * 0.75;
          // 좁은 화면에서도 버튼 글자가 잘리지 않도록 최소 너비를 확보하고,
          // 트리맵 자체는 가로 스크롤로 계속 넓게 볼 수 있게 한다.
          final controlWidth = (MediaQuery.sizeOf(context).width * 0.16)
              .clamp(88.0, 176.0)
              .toDouble();

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 왼쪽 컨트롤은 세로 공간이 부족한 디바이스에서 자체 스크롤한다.
              SizedBox(
                width: controlWidth,
                height: availableHeight,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                const SizedBox(height: 4),
                // 학년 직접 선택 (초등 / 중등 / 고등) — 세로 공간이 있으므로 별도 버튼으로 분리
                // 더 이상 "학년을 탭해주세요" 힌트가 필요 없음
                if (!widget.hideGradeSelect) ...[
                  _GradeSelectButton(
                    label: '초등',
                    isSelected: _gradeBand == GradeBand.elementary,
                    onTap: () =>
                        setState(() => _gradeBand = GradeBand.elementary),
                  ),
                  const SizedBox(height: 4),
                  _GradeSelectButton(
                    label: '중등',
                    isSelected: _gradeBand == GradeBand.middle,
                    onTap: () => setState(() => _gradeBand = GradeBand.middle),
                  ),
                  const SizedBox(height: 4),
                  _GradeSelectButton(
                    label: '고등',
                    isSelected: _gradeBand == GradeBand.high,
                    onTap: () => setState(() => _gradeBand = GradeBand.high),
                  ),
                  const SizedBox(height: 8),
                ],
                // 점수확인
                _LeftControlButton(
                  label: '점수확인',
                  icon: Icons.emoji_events_outlined,
                  isSelected: _showScoresOnNodes,
                  color: accent,
                  onTap: _toggleScoreDisplay,
                ),
                const SizedBox(height: 8),
                // 오답노트
                _LeftControlButton(
                  label: '오답노트\n($wrongCount)',
                  isSelected: wrongCount > 0,
                  color: wrongCount > 0 ? Colors.redAccent : Colors.white54,
                  onTap: () => _onWrongPoolTap(context),
                ),
                // 모의시험 보기: 진도별 보기(단원 줄이 있을 때)에서만
                if (widget.lanes != null && levels.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _LeftControlButton(
                    key: const ValueKey('mathMockExamButton'),
                    label: '모의시험\n보기',
                    icon: Icons.quiz_outlined,
                    isSelected: false,
                    color: accent,
                    onTap: () => openMathRangeExam(context, ref, initialTab: CurriculumProgressTree.tabOf(levels.first.id)),
                  ),
                  // 학습지 만들기: 모의시험 보기 바로 아래 (소단원 선택 → 개념정리 + 문제 학습지)
                  const SizedBox(height: 8),
                  _LeftControlButton(
                    key: const ValueKey('mathWorksheetButton'),
                    label: '학습지\n만들기',
                    icon: Icons.description_outlined,
                    isSelected: false,
                    color: accent,
                    onTap: () => openMathRangeExam(context, ref, initialTab: CurriculumProgressTree.tabOf(levels.first.id), worksheet: true),
                  ),
                ],
                    ],
                  ),
                ),
              ),

              // 오른쪽: 실제 트리맵 (버튼은 이제 왼쪽에 있으므로 내부 헤더에서 제거됨)
              Expanded(
                child: SkillTreeMap(
              levels: levels,
              gradeBand: _gradeBand,
              bestGrades: bestGrades,
              bestScores: bestScores,
              bestAvgTimes: bestAvgTimes,
              unlockAll: unlockAll,
              showScoresOnNodes: _showScoresOnNodes,
              onGradeBandTap: _cycleGradeBand,
              onScoreCheckTap: _toggleScoreDisplay,
              categoryOrder: widget.lanes != null ? null : _categoryOrder,
              lanes: widget.lanes,
              geometrySections: widget.lanes != null
                  ? null
                  : widget.tab == MathSkillTab.geometry
                      ? switch (_gradeBand) {
                          GradeBand.elementary =>
                            elementaryGeometrySkillTreeSections,
                          GradeBand.middle => geometrySkillTreeSections,
                          GradeBand.high => highGeometrySkillTreeSections,
                        }
                      : null,
              equationSections: widget.lanes != null
                  ? null
                  : widget.tab == MathSkillTab.equations
                      ? (_gradeBand == GradeBand.elementary
                            ? elementaryEquationSkillTreeSections
                            : equationSkillTreeSections)
                      : null,
              wrongPoolCount: wrongCount,
                  onWrongPoolTap: () => _onWrongPoolTap(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

}

enum _WrongPoolDialogAction { cancel, start, clear }

// 왼쪽 컨트롤 버튼 (세로 스택용, 간단한 스타일)
class _LeftControlButton extends StatelessWidget {
  const _LeftControlButton({
    super.key,
    required this.label,
    this.icon,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF69B4) : Colors.white24,  // 외각선만 분홍색 (선택 시)
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF69B4).withValues(alpha: 0.35),
                    blurRadius: 5,
                    spreadRadius: 0.5,
                    offset: const Offset(0, 0),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, size: 16, color: isSelected ? Colors.white : color),
            if (icon != null) const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10 * (MediaQuery.sizeOf(context).width / 400).clamp(0.85, 1.15),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.white70,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 학년 직접 선택 버튼 (초등/중등/고등 분리)
class _GradeSelectButton extends StatelessWidget {
  const _GradeSelectButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF69B4) : Colors.white12,  // 외각선만 분홍색 (선택 시)
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF69B4).withValues(alpha: 0.3),
                    blurRadius: 4,
                    spreadRadius: 0.5,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : Colors.white70,
          ),
        ),
      ),
    );
  }
}
