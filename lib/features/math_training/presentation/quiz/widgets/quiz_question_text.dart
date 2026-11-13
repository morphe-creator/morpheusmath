import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';

/// 퀴즈 문제 본문 — 해상도·80% 폰트, 필요 시 스크롤.
/// MathExpressionDisplay 를 사용해 행렬(2x2 표 + 괄호), 분수, 지수 등 일반 수학적 표현 지원.
/// (a  b )\n( c  d ) 같은 행렬이 있으면 _Matrix2x 테이블 위젯으로 자동 변환.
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
    final effectiveStyle = quizQuestionTextStyle(
      context,
      baseFontSize: baseFontSize,
      height: height,
    );

    final body = Align(
      alignment: Alignment.topLeft,
      child: BoxAwareMathText(
        text: text,
        style: effectiveStyle,
        textAlign: TextAlign.start,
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
