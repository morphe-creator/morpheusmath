import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/correct_answer_circle_overlay.dart';

/// 퀴즈 왼쪽 패널: 진행·문제·(키패드)·피드백 — 정답확인·힌트는 문제 영역 오른쪽 아래
class QuizLeftPane extends StatelessWidget {
  const QuizLeftPane({
    super.key,
    required this.header,
    required this.question,
    this.keypad,
    this.footer,
    this.submitButton,
    this.hintButton,
    this.hintPopup,
    this.showCorrectCircle = false,
    this.questionFlex = 2,
    this.keypadFlex = 3,
  });

  final Widget header;
  final Widget question;
  final Widget? keypad;
  final Widget? footer;
  final Widget? submitButton;
  final Widget? hintButton;
  final Widget? hintPopup;
  final bool showCorrectCircle;
  final int questionFlex;
  final int keypadFlex;

  bool get _hasBottomActions => submitButton != null || hintButton != null;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            SizedBox(height: scaledSpacing(context, 8)),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final minQuestionH =
                      scaled(context, 48.0).clamp(32.0, 120.0).toDouble();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: questionFlex,
                        child: LayoutBuilder(
                          builder: (context, scrollConstraints) {
                            final reserveBottom = _hasBottomActions
                                ? scaled(context, 44.0)
                                : 0.0;
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                SingleChildScrollView(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight: math.max(
                                        minQuestionH,
                                        scrollConstraints.maxHeight,
                                      ),
                                      maxWidth: scrollConstraints.maxWidth,
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: _hasBottomActions
                                            ? scaledSpacing(context, 4)
                                            : 0,
                                        bottom: reserveBottom,
                                      ),
                                      child: question,
                                    ),
                                  ),
                                ),
                                if (showCorrectCircle)
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: CorrectAnswerCircleOverlay(
                                        visible: showCorrectCircle,
                                      ),
                                    ),
                                  ),
                                if (_hasBottomActions)
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        if (hintButton != null) hintButton!,
                                        if (hintButton != null &&
                                            submitButton != null)
                                          SizedBox(
                                            width: scaledSpacing(context, 6),
                                          ),
                                        if (submitButton != null)
                                          submitButton!,
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      if (keypad != null) ...[
                        SizedBox(height: scaledSpacing(context, 6)),
                        Expanded(
                          flex: keypadFlex,
                          child: keypad!,
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            if (footer != null) ...[
              SizedBox(height: scaledSpacing(context, 8)),
              footer!,
            ],
          ],
        ),
        if (hintPopup != null) hintPopup!,
      ],
    );
  }
}
