import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/data/concept_revised_ids.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/concept_revised_mark.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band_theme.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_export_policy.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';
import 'package:morpheusmath/features/math_training/services/worksheet_figure_renderer.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

Future<void> showLevelDetailDialog(
  BuildContext context,
  SkillLevelDefinition level,
) {
  final locale = Localizations.localeOf(context).languageCode;
  var problemCount = 20;
  var exporting = false;
  var exportStatus = '';
  var includeConcept = false;

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final theme = level.gradeBand;
      final l10n = AppLocalizations.of(context)!;
      final inset = responsiveScaled(context, phone: 20, tablet: 48);
      final maxW = responsiveScaled(context, phone: 320, tablet: 400);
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
              const SizedBox(height: 8),
              _CurriculumInfoButton(
                levelId: level.id,
                accent: theme.accentColor,
              ),
              const SizedBox(height: 10),
              StarBurstButton(
                scale: ButtonScale.medium,
                onPressed: () => Navigator.pop(dialogContext),
                backgroundColor: theme.accentColor.withValues(alpha: 0.25),
                borderColor: theme.accentColor,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  l10n.comingSoonOk,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> exportWorksheet() async {
            setState(() {
              exporting = true;
              exportStatus = '문제 생성 중…';
            });
            try {
              final problems = MathProblemGenerator().generate(
                level.id,
                problemCount,
              );
              final needFigs = problems
                  .where((p) => p.geometryExtras != null)
                  .length;
              if (dialogContext.mounted) {
                setState(() {
                  exportStatus = needFigs > 0
                      ? '도형 캡처 0/$needFigs…'
                      : 'Word 파일 작성 중…';
                });
              }
              final figures = await WorksheetFigureRenderer.renderAll(
                dialogContext,
                problems,
                onProgress: (done, total) {
                  if (!dialogContext.mounted || total == 0) return;
                  setState(() {
                    exportStatus = '도형 캡처 $done/$total…';
                  });
                },
              );
              if (dialogContext.mounted) {
                setState(() {
                  exportStatus = 'Word 파일 저장 중…';
                });
              }
              final file = await MathWorksheetExporter.export(
                level: level,
                problems: problems,
                locale: locale,
                includeAnswerKey: true,
                includeConcept:
                    includeConcept &&
                    MathTheoryPagesCatalog.hasTheory(level.id),
                saveToDevice: true,
                figureImages: figures,
              );
              if (!dialogContext.mounted) return;
              final figOk = figures.length;
              final figMiss = needFigs - figOk;
              await showDocumentSavedDialog(
                context: dialogContext,
                filePath: file.path,
                shareText:
                    '수학 연산 시험지: ${level.titleForLocale(locale)} ($problemCount문항)',
                shareSubject: '연산 시험지 — ${level.titleForLocale(locale)}',
                accentColor: theme.accentColor,
                bullets: [
                  '문제: 좌·우 2단 (가운데 선)',
                  if (includeConcept &&
                      MathTheoryPagesCatalog.hasTheory(level.id))
                    '개념정리: 문제 앞 전폭 페이지',
                  '정답·해설: 문제 다음 페이지',
                  '도형/그래프: 앱 화면 캡처 PNG '
                      '($figOk개${figMiss > 0 ? ', 폴백 $figMiss개' : ''})',
                ],
              );
            } catch (e) {
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('문서 저장 실패: $e')));
            } finally {
              if (dialogContext.mounted) {
                setState(() {
                  exporting = false;
                  exportStatus = '';
                });
              }
            }
          }

          return GradeBandDialogShell(
            gradeBand: theme,
            insetPadding: EdgeInsets.symmetric(horizontal: inset, vertical: 16),
            maxWidth: maxW,
            maxHeight: maxH,
            sideActions: _StartCancelSideColumn(
              gradeBand: theme,
              cancelLabel: l10n.cancel,
              startLabel: l10n.start,
              onCancel: () => Navigator.pop(dialogContext),
              onStart: () {
                Navigator.pop(dialogContext);
                context.push(
                  '${AppRoutes.mathQuiz}?levelId=${level.id}&count=$problemCount',
                );
              },
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _GradeBandBadge(gradeBand: theme, l10n: l10n),
                          if (level.highCourseScope != null) ...[
                            const SizedBox(height: 4),
                            _HighCourseScopeBadge(scope: level.highCourseScope!),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            level.titleForLocale(locale),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (ConceptRevisedIds.showsForLevel(level)) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                ConceptRevisedMark(levelId: level.id),
                                const SizedBox(width: 4),
                                const Flexible(
                                  child: Text(
                                    ConceptRevisedMark.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.2,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF8A6420),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (supportsWordWorksheetExport(level)) ...[
                      const SizedBox(width: 8),
                      _DocumentSaveButton(
                        gradeBand: theme,
                        exporting: exporting,
                        onPressed: exporting ? null : exportWorksheet,
                      ),
                    ],
                  ],
                ),
                if (supportsWordWorksheetExport(level)) ...[
                  const SizedBox(height: 6),
                  _ConceptIncludeToggle(
                    enabled: MathTheoryPagesCatalog.hasTheory(level.id),
                    value:
                        includeConcept &&
                        MathTheoryPagesCatalog.hasTheory(level.id),
                    accent: theme.accentColor,
                    onChanged:
                        exporting || !MathTheoryPagesCatalog.hasTheory(level.id)
                        ? null
                        : (v) => setState(() => includeConcept = v),
                  ),
                ],
                if (exporting && exportStatus.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    exportStatus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                _CurriculumInfoButton(
                  levelId: level.id,
                  accent: theme.accentColor,
                ),
                const SizedBox(height: 4),
                _LevelGradingInfo(level: level),
                const SizedBox(height: 10),
                Text(
                  l10n.problemCount,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: Colors.black87),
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
    super.key,
    required this.gradeBand,
    required this.child,
    required this.insetPadding,
    required this.maxWidth,
    required this.maxHeight,
    this.sideActions,
  });

  final GradeBand gradeBand;
  final Widget child;
  final EdgeInsets insetPadding;
  final double maxWidth;
  final double maxHeight;

  /// 팝업 오른쪽 아래(스크롤 밖)에 붙는 시작·취소 등.
  final Widget? sideActions;

  @override
  Widget build(BuildContext context) {
    final card = Material(
      color: gradeBand.dialogBackground,
      elevation: 8,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: gradeBand.dialogBorder, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: child,
        ),
      ),
    );

    return Dialog(
      insetPadding: insetPadding,
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: sideActions == null
          ? card
          : Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(child: card),
                const SizedBox(width: 8),
                sideActions!,
              ],
            ),
    );
  }
}

class _StartCancelSideColumn extends StatelessWidget {
  const _StartCancelSideColumn({
    required this.gradeBand,
    required this.cancelLabel,
    required this.startLabel,
    required this.onCancel,
    required this.onStart,
  });

  final GradeBand gradeBand;
  final String cancelLabel;
  final String startLabel;
  final VoidCallback onCancel;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 76, maxWidth: 104),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StarBurstButton(
            scale: ButtonScale.small,
            expandWidth: true,
            onPressed: onCancel,
            backgroundColor: Colors.white.withValues(alpha: 0.92),
            borderColor: gradeBand.accentColor.withValues(alpha: 0.4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Text(
              cancelLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 8),
          StarBurstButton(
            scale: ButtonScale.small,
            expandWidth: true,
            onPressed: onStart,
            backgroundColor: gradeBand.accentColor.withValues(alpha: 0.45),
            borderColor: gradeBand.accentColor,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Text(
              startLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConceptIncludeToggle extends StatelessWidget {
  const _ConceptIncludeToggle({
    required this.enabled,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  final bool enabled;
  final bool value;
  final Color accent;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onChanged == null ? null : () => onChanged!(!value),
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: value,
                    onChanged: onChanged == null
                        ? null
                        : (v) => onChanged!(v ?? false),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    activeColor: accent,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '개념도 같이',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: enabled
                        ? Colors.black87
                        : Colors.black.withValues(alpha: 0.38),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!enabled)
          Padding(
            padding: const EdgeInsets.only(left: 26, top: 1),
            child: Text(
              '이 단원은 개념 페이지가 없음',
              style: TextStyle(
                fontSize: 10,
                color: Colors.black.withValues(alpha: 0.42),
              ),
            ),
          ),
      ],
    );
  }
}

class _DocumentSaveButton extends StatelessWidget {
  const _DocumentSaveButton({
    required this.gradeBand,
    required this.exporting,
    required this.onPressed,
  });

  final GradeBand gradeBand;
  final bool exporting;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return StarBurstButton(
      scale: ButtonScale.small,
      onPressed: onPressed,
      backgroundColor: Colors.white.withValues(alpha: 0.78),
      borderColor: gradeBand.accentColor.withValues(alpha: 0.55),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: exporting
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: gradeBand.accentColor,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 14,
                  color: gradeBand.accentColor,
                ),
                const SizedBox(width: 4),
                const Text(
                  '문서로 저장',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
    );
  }
}

class _GradeBandBadge extends StatelessWidget {
  const _GradeBandBadge({required this.gradeBand, required this.l10n});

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

class _HighCourseScopeBadge extends StatelessWidget {
  const _HighCourseScopeBadge({required this.scope});

  final HighCourseScope scope;

  @override
  Widget build(BuildContext context) {
    final isHigh3 = scope == HighCourseScope.high3;
    final color = isHigh3 ? const Color(0xFF7B1FA2) : const Color(0xFF1565C0);
    return Text(
      scope.labelKo,
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w700,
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
    final stepSeconds = formatGradingSeconds(level.effectiveGradeStepSeconds);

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

/// 교육과정 위치 — 탭하면 단원 안내 팝업
class _CurriculumInfoButton extends StatelessWidget {
  const _CurriculumInfoButton({required this.levelId, required this.accent});

  final String levelId;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final placement = curriculumPlacementFor(levelId);
    if (placement == null) {
      return const SizedBox.shrink();
    }
    return Material(
      color: accent.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _showCurriculumPopup(context, placement),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.menu_book_outlined, size: 18, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  placement.badgeLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withValues(alpha: 0.78),
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.info_outline,
                size: 16,
                color: accent.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCurriculumPopup(BuildContext context, CurriculumPlacement p) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.school_outlined, color: accent, size: 22),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                '교육과정 위치',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                p.course,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: accent.withValues(alpha: 0.95),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                p.unit,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                  height: 1.35,
                ),
              ),
              if (p.topic != null && p.topic!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  '· ${p.topic}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black.withValues(alpha: 0.75),
                    height: 1.35,
                  ),
                ),
              ],
              if (p.note != null && p.note!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  p.note!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withValues(alpha: 0.55),
                    height: 1.4,
                  ),
                ),
              ],
              if (p.legacyCourse != null && p.legacyCourse!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  '2015 개정 대응: ${p.legacyCourse}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withValues(alpha: 0.55),
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                '※ 2022 개정 기준의 대략적 대응입니다. 학교·교과서 단원 번호는 다를 수 있습니다.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black.withValues(alpha: 0.42),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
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
