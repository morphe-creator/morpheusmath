import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/coordinate_grid.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/inline_question_display.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// M-FN-04 기울기 순위 (객관식): 문제·보기만 왼쪽.
/// 그래프는 정답란 쪽 **그래프 탭**에 표시 ([showInlineGraph] = false 기본).
///
/// 태블릿: [scaledFont]이 2배이므로 보기 칸 높이도 같이 키워야 글자가 잘리지 않음.
class SlopeRankQuestionPanel extends StatelessWidget {
  const SlopeRankQuestionPanel({
    super.key,
    required this.stem,
    required this.graphLines,
    required this.enabled,
    required this.onSelected,
    this.selected,
    this.rawAnswer = '',
    this.answered = false,
    this.isCorrect = false,
    this.expectedIndex,
    this.showEquations = false,
    /// true면 예전처럼 문제 옆에 그래프를 붙임. 객관식 기본은 false.
    this.showInlineGraph = false,
  });

  final String stem;
  final List<GraphLineDescriptor> graphLines;
  final bool enabled;
  final ValueChanged<int> onSelected;
  final int? selected;
  final String rawAnswer;
  final bool answered;
  final bool isCorrect;
  final int? expectedIndex;
  /// 진단평가는 그래프 렌더링과 무관하게 함수식만으로도 풀 수 있게 한다.
  final bool showEquations;
  final bool showInlineGraph;

  double _optionHeight(BuildContext context) {
    final isTablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    // 폰트(태블릿 약 2×)에 맞춰 칸 높이 확보 — 예전 clamp(24~34)는 태블릿에서 잘림
    return responsiveScaled(
      context,
      phone: 36,
      tablet: 48,
    ).clamp(isTablet ? 44.0 : 32.0, isTablet ? 64.0 : 48.0).toDouble();
  }

  double _optionFont(BuildContext context) {
    // scaledFont는 태블릿에서 이미 큼 — 기본 base를 조금 낮춰 균형
    final isTablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    return scaledFont(context, isTablet ? 13 : 12);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final displayAnswer = selected != null
        ? '${selected!}'
        : rawAnswer.trim();
    final expected = expectedIndex ?? int.tryParse(rawAnswer);
    final optH = _optionHeight(context);
    final optFont = _optionFont(context);
    final gap = scaledSpacing(context, 6);

    final optionColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < graphLines.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i < graphLines.length - 1 ? gap : 0,
            ),
            child: SizedBox(
              height: optH,
              child: _SlopeRankOptionTile(
                label: showEquations
                    ? graphLineOptionLabel(graphLines[i])
                    : graphLineChoiceOnlyLabel(graphLines[i]),
                index: graphLines[i].index,
                lineColor: functionGraphLineColor(graphLines[i].index),
                fontSize: optFont,
                enabled: enabled,
                selected: selected == graphLines[i].index,
                showCorrect: answered &&
                    expected != null &&
                    graphLines[i].index == expected,
                showWrong: answered &&
                    !isCorrect &&
                    selected == graphLines[i].index,
                onTap: () => onSelected(graphLines[i].index),
              ),
            ),
          ),
      ],
    );

    final stemStyle = quizQuestionTextStyle(
      context,
      baseFontSize: deviceLayoutOf(context) == DeviceLayout.tablet ? 12 : 10,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(stem, style: stemStyle),
            if (displayAnswer.isNotEmpty) ...[
              SizedBox(height: scaledSpacing(context, 8)),
              TrailingAnswerPreview(
                answer: displayAnswer,
                answered: answered,
                isCorrect: isCorrect,
              ),
            ],
            SizedBox(height: scaledSpacing(context, 8)),
            Text(
              showInlineGraph
                  ? l10n.slopeRankTouchHint
                  : '${l10n.slopeRankTouchHint}  (그래프는 오른쪽 「그래프」탭)',
              style: TextStyle(
                color: Colors.amber.withValues(alpha: 0.92),
                fontSize: scaledFont(context, 11),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: scaledSpacing(context, 8)),
            if (showInlineGraph)
              SizedBox(
                height: responsiveScaled(context, phone: 168, tablet: 220)
                    .clamp(140.0, 280.0)
                    .toDouble(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(child: optionColumn),
                    ),
                    SizedBox(width: scaledSpacing(context, 10)),
                    Expanded(
                      flex: 6,
                      child: CoordinateGrid(
                        mode: CoordinateGridMode.slopeGraph,
                        minCoord: -kFunctionGridMax,
                        maxCoord: kFunctionGridMax,
                        enabled: false,
                        graphLines: graphLines,
                        feedbackCorrect: answered ? isCorrect : null,
                      ),
                    ),
                  ],
                ),
              )
            else
              // 보기가 화면 높이를 넘으면 스크롤 (태블릿 큰 글자 대응)
              optionColumn,
          ],
        );

        // 왼쪽 패널이 스크롤 가능하면 전체 스크롤
        if (constraints.maxHeight.isFinite &&
            constraints.maxHeight > 0 &&
            !showInlineGraph) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: content,
          );
        }
        return content;
      },
    );
  }
}

class _SlopeRankOptionTile extends StatelessWidget {
  const _SlopeRankOptionTile({
    required this.label,
    required this.index,
    required this.lineColor,
    required this.fontSize,
    required this.enabled,
    required this.selected,
    required this.showCorrect,
    required this.showWrong,
    required this.onTap,
  });

  final String label;
  final int index;
  final Color lineColor;
  final double fontSize;
  final bool enabled;
  final bool selected;
  final bool showCorrect;
  final bool showWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.white.withValues(alpha: 0.10);
    Color border = Colors.white.withValues(alpha: 0.32);
    if (showCorrect) {
      bg = Colors.lightGreenAccent.withValues(alpha: 0.28);
      border = Colors.lightGreenAccent;
    } else if (showWrong) {
      bg = Colors.redAccent.withValues(alpha: 0.22);
      border = Colors.redAccent;
    } else if (selected) {
      bg = Colors.lightGreenAccent.withValues(alpha: 0.20);
      border = Colors.lightGreenAccent.withValues(alpha: 0.85);
    }

    // StarBurstButton 고정 스케일 대신 InkWell — 높이·글자 크기 자유
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.4),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: scaledSpacing(context, 12),
              vertical: scaledSpacing(context, 6),
            ),
            child: Row(
              children: [
                Container(
                  width: fontSize * 1.8,
                  height: fontSize * 1.8,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: lineColor.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: lineColor, width: 1.6),
                  ),
                  child: Text(
                    graphChoiceMark(index) ?? '$index',
                    style: TextStyle(
                      color: lineColor,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(width: scaledSpacing(context, 10)),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: lineColor,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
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
