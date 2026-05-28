import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/coordinate_grid.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/inline_question_display.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// H-FN-04 기울기 순위: 보기(왼쪽) + 그래프(오른쪽), 보기 터치로 답 선택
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final displayAnswer = selected != null
        ? '${selected!}'
        : rawAnswer.trim();
    final expected = expectedIndex ?? int.tryParse(rawAnswer);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                stem,
                style: quizQuestionTextStyle(context, baseFontSize: 9.5),
              ),
            ),
            if (displayAnswer.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(left: scaledSpacing(context, 8)),
                child: TrailingAnswerPreview(
                  answer: displayAnswer,
                  answered: answered,
                  isCorrect: isCorrect,
                ),
              ),
          ],
        ),
        SizedBox(height: scaledSpacing(context, 6)),
        Text(
          l10n.slopeRankTouchHint,
          style: TextStyle(
            color: Colors.amber.withValues(alpha: 0.9),
            fontSize: scaledFont(context, 10),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 6)),
        SizedBox(
          height: scaled(context, 168).clamp(128.0, 196.0).toDouble(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < graphLines.length; i++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: i < graphLines.length - 1 ? 3 : 0,
                          ),
                          child: _SlopeRankOptionTile(
                            label: graphLineOptionLabel(graphLines[i]),
                            index: graphLines[i].index,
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
                ),
              ),
              SizedBox(width: scaledSpacing(context, 8)),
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
        ),
      ],
    );
  }
}

class _SlopeRankOptionTile extends StatelessWidget {
  const _SlopeRankOptionTile({
    required this.label,
    required this.index,
    required this.enabled,
    required this.selected,
    required this.showCorrect,
    required this.showWrong,
    required this.onTap,
  });

  final String label;
  final int index;
  final bool enabled;
  final bool selected;
  final bool showCorrect;
  final bool showWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.white.withValues(alpha: 0.08);
    Color border = Colors.white24;
    if (showCorrect) {
      bg = Colors.lightGreenAccent.withValues(alpha: 0.25);
      border = Colors.lightGreenAccent;
    } else if (showWrong) {
      bg = Colors.redAccent.withValues(alpha: 0.2);
      border = Colors.redAccent;
    } else if (selected) {
      bg = Colors.lightGreenAccent.withValues(alpha: 0.18);
      border = Colors.lightGreenAccent.withValues(alpha: 0.8);
    }

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: StarBurstButton(
        scale: ButtonScale.small,
        onPressed: enabled ? onTap : null,
        backgroundColor: bg,
        borderColor: border,
        padding: EdgeInsets.symmetric(
          horizontal: scaledSpacing(context, 8),
          vertical: scaledSpacing(context, 2),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: scaledFont(context, 11),
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
        ),
      ),
    );
  }
}
