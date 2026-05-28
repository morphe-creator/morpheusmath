import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 퀴즈 문제 본문 — 해상도·80% 폰트, 필요 시 스크롤
class QuizQuestionText extends StatelessWidget {
  const QuizQuestionText({
    super.key,
    required this.text,
    this.baseFontSize = 10,
    this.height = 1.4,
    this.scrollable = true,
  });

  final String text;
  final double baseFontSize;
  final double height;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final body = Align(
      alignment: Alignment.topLeft,
      child: Text(
        text,
        style: quizQuestionTextStyle(
          context,
          baseFontSize: baseFontSize,
          height: height,
        ),
      ),
    );

    if (!scrollable) return body;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : 0,
              minWidth: constraints.maxWidth,
            ),
            child: body,
          ),
        );
      },
    );
  }
}
