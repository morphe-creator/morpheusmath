import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_graph_question_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

/// 발문, 참고 그림, 도형, 좌표 그래프, 보기를 위에서 아래로 쌓는다.
///
/// 대결 풀이 화면은 이 위젯을 쓰지 않는다. 수학 대결은 연산 풀이처럼
/// 왼쪽과 오른쪽으로 나눈다. 도형 높이는 [GeometryDiagramPanel]이
/// 종류별로 잡고, 그래프 높이는 [FunctionGraphQuestionPanel]이 잡는다.
class MathPracticeStack extends StatelessWidget {
  const MathPracticeStack({
    super.key,
    required this.prompt,
    this.figure,
    this.geometry,
    this.graph,
    this.graphHeight,
    this.choices,
    this.footer,
  });

  final Widget prompt;
  final Widget? figure;
  final GeometryDiagramExtras? geometry;
  final Widget? graph;
  final double? graphHeight;
  final Widget? choices;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: quizSpacing(context, 10));
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        prompt,
        if (figure != null) ...[gap, figure!],
        if (geometry != null) ...[gap, GeometryDiagramPanel(extras: geometry!)],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (graph != null)
          FunctionGraphQuestionPanel(
            question: head,
            graph: graph!,
            graphHeight: graphHeight,
          )
        else
          head,
        if (choices != null) ...[gap, choices!],
        if (footer != null) ...[gap, footer!],
      ],
    );
  }
}
