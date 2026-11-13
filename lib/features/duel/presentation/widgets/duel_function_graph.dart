import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/coordinate_grid.dart';

/// 문제학습과 같은 좌표 그래프. 탭 입력은 끄고 보기만 한다.
/// 오른쪽 칸이나 고정 높이 안에서 정사각형으로 맞춘다.
class DuelFunctionGraph extends StatelessWidget {
  const DuelFunctionGraph({super.key, required this.extras});

  final FunctionProblemExtras extras;

  @override
  Widget build(BuildContext context) {
    if (!extras.showGraph) return const SizedBox.shrink();
    final twoPoint = extras.kind == FunctionQuizKind.linearFromTwoPoints;
    final hideSlopeLine = twoPoint;
    final mode = switch (extras.kind) {
      FunctionQuizKind.planeRegion => CoordinateGridMode.regionSelect,
      FunctionQuizKind.plotPoint => CoordinateGridMode.plotPoint,
      _ => CoordinateGridMode.slopeGraph,
    };
    final hintPoints = [
      if (extras.kind == FunctionQuizKind.plotPoint &&
          extras.targetPoint != null)
        extras.targetPoint!,
      if (extras.graphPoint1 != null) extras.graphPoint1!,
      if (extras.graphPoint2 != null) extras.graphPoint2!,
      if (extras.graphPoint1 == null && extras.hintPoint1 != null)
        extras.hintPoint1!,
      if (extras.graphPoint2 == null && extras.hintPoint2 != null)
        extras.hintPoint2!,
    ];
    final baseMax = extras.kind == FunctionQuizKind.plotPoint
        ? kFunctionPlotGridMax
        : kFunctionGridMax;
    final gridMax = extras.parabolas.isEmpty
        ? baseMax
        : functionGridExtentFor(
            parabolas: extras.parabolas,
            points: [
              ...hintPoints,
              ...extras.latticePoints,
              if (extras.targetPoint != null) extras.targetPoint!,
            ],
            fallback: baseMax,
          );
    final markRegion = extras.kind == FunctionQuizKind.planeRegion
        ? extras.region
        : null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      padding: const EdgeInsets.all(6),
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: CoordinateGrid(
            mode: mode,
            minCoord: -gridMax,
            maxCoord: gridMax,
            enabled: false,
            hintPoints: hintPoints,
            slopeNumerator: !hideSlopeLine && extras.graphLines.isEmpty
                ? extras.slopeNumerator
                : null,
            slopeDenominator: !hideSlopeLine && extras.graphLines.isEmpty
                ? extras.slopeDenominator
                : null,
            yIntercept: !twoPoint && extras.graphLines.isEmpty
                ? extras.yIntercept
                : null,
            graphLines: extras.graphLines,
            parabolas: extras.parabolas,
            latticePoints: extras.latticePoints,
            showLatticeDots: extras.showLatticeDots,
            showDeltaHints: extras.showDeltaHints,
            showPointCoordinates:
                extras.kind != FunctionQuizKind.plotPoint &&
                extras.showPointCoordinates,
            xIntercept: extras.xIntercept,
            workOverlayRegion: extras.workOverlayRegion,
            feedbackRegion: markRegion,
            feedbackCorrect: markRegion == null ? null : true,
          ),
        ),
      ),
    );
  }
}
