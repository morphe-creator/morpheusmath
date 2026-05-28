import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 함수 퀴즈: 문제 본문 아래에 좌표 그래프를 배치
class FunctionGraphQuestionPanel extends StatelessWidget {
  const FunctionGraphQuestionPanel({
    super.key,
    required this.question,
    required this.graph,
    this.graphHeight,
  });

  final Widget question;
  final Widget graph;
  final double? graphHeight;

  @override
  Widget build(BuildContext context) {
    final height = graphHeight ??
        scaled(context, 200).clamp(140.0, 280.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        question,
        SizedBox(height: scaledSpacing(context, 8)),
        SizedBox(
          height: height,
          child: graph,
        ),
      ],
    );
  }
}
