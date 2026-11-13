import 'dart:ui';

import 'graph_lab_models.dart';
import 'graph_practice_models.dart';

class GraphPracticeLayout {
  const GraphPracticeLayout({
    required this.size,
    required this.isLandscapePhone,
    required this.outerPadding,
    required this.topBarHeight,
    required this.progressRailHeight,
    required this.panelGap,
    required this.choiceGap,
    required this.panelInset,
    required this.questionFontSize,
    required this.questionHeight,
    required this.bottomHeight,
    required this.bodyHeight,
    required this.leftPanelWidth,
    required this.choiceSize,
    required this.graphSize,
    required this.choiceColumns,
  });

  final Size size;
  final bool isLandscapePhone;
  final double outerPadding;
  final double topBarHeight;
  final double progressRailHeight;
  final double panelGap;
  final double choiceGap;
  final double panelInset;
  final double questionFontSize;
  final double questionHeight;
  final double bottomHeight;
  final double bodyHeight;
  final double leftPanelWidth;
  final double choiceSize;
  final double graphSize;
  final int choiceColumns;

  bool get useScrollableChoices => choiceSize < 120;
}

GraphPracticeLayout graphPracticeLayout(Size size, [double textScale = 1]) {
  final phone = size.width < 1000 && size.width > size.height;
  final outerPadding = _clamp(size.width * 0.02, 12, 32);
  final topBarHeight = phone ? 44.0 : 64.0;
  final progressRailHeight = phone ? 4.0 : 6.0;
  final panelGap = _clamp(size.width * 0.016, 10, 28);
  final choiceGap = _clamp(size.width * 0.0125, 8, 20);
  final panelInset = phone ? 8.0 : 16.0;
  final questionFontSize = phone
      ? 16.0 * textScale
      : _clamp(size.height * 0.028, 16, 28) * textScale;
  final questionHeight =
      questionFontSize * 1.35 * (textScale > 1.2 ? 3 : 2) + 16;
  final bottomHeight = phone ? 72.0 : 112.0;
  final bodyHeight =
      size.height -
      (phone ? 0 : 24) -
      topBarHeight -
      progressRailHeight -
      outerPadding * 2;
  final availableWidth = size.width - outerPadding * 2 - panelGap;

  if (phone) {
    final choiceSize = ((bodyHeight - choiceGap) / 2).clamp(0.0, 480.0);
    final rightPanelWidth = 2 * choiceSize + choiceGap;
    final leftPanelWidth = availableWidth - rightPanelWidth;
    final graphSize = [
      bodyHeight - panelInset * 2 - bottomHeight - 8,
      leftPanelWidth - panelInset * 2 - 140,
    ].reduce((a, b) => a < b ? a : b).clamp(0.0, double.infinity);
    return GraphPracticeLayout(
      size: size,
      isLandscapePhone: true,
      outerPadding: outerPadding,
      topBarHeight: topBarHeight,
      progressRailHeight: progressRailHeight,
      panelGap: panelGap,
      choiceGap: choiceGap,
      panelInset: panelInset,
      questionFontSize: questionFontSize,
      questionHeight: questionHeight,
      bottomHeight: bottomHeight,
      bodyHeight: bodyHeight,
      leftPanelWidth: leftPanelWidth,
      choiceSize: choiceSize,
      graphSize: graphSize,
      choiceColumns: choiceSize < 120 ? 1 : 2,
    );
  }

  final graphMax =
      bodyHeight - panelInset * 2 - questionHeight - bottomHeight - 16;
  final initialGraph = _clamp(
    (0.7 * (availableWidth - choiceGap) + panelInset * 2) / 1.7 -
        panelInset * 2,
    0,
    graphMax,
  );
  final initialChoice =
      ((availableWidth - (initialGraph + panelInset * 2) - choiceGap) / 2)
          .clamp(0.0, 480.0);
  final leftPanelWidth = availableWidth - (2 * initialChoice + choiceGap);
  final graphSize = (leftPanelWidth - panelInset * 2).clamp(0.0, graphMax);
  final choiceSize = ((bodyHeight - choiceGap) / 2)
      .clamp(0.0, 480.0)
      .clamp(
        0.0,
        (availableWidth - graphSize - panelInset * 2 - choiceGap) / 2,
      );
  return GraphPracticeLayout(
    size: size,
    isLandscapePhone: false,
    outerPadding: outerPadding,
    topBarHeight: topBarHeight,
    progressRailHeight: progressRailHeight,
    panelGap: panelGap,
    choiceGap: choiceGap,
    panelInset: panelInset,
    questionFontSize: questionFontSize,
    questionHeight: questionHeight,
    bottomHeight: bottomHeight,
    bodyHeight: bodyHeight,
    leftPanelWidth: leftPanelWidth,
    choiceSize: choiceSize,
    graphSize: graphSize,
    choiceColumns: 2,
  );
}

GraphLabParams graphPracticeReference(
  GraphLabKind kind,
  GraphPracticeType type,
  GraphLabParams before, {
  bool isMovement = false,
}) {
  if (isMovement) return before;
  return switch (kind) {
    GraphLabKind.linear => const GraphLabParams(a: 1, b: 0),
    GraphLabKind.quadratic => const GraphLabParams(
      a: 1,
      p: 0,
      q: 0,
      quadShape: QuadraticShape.vertex,
    ),
    GraphLabKind.cubic => const GraphLabParams(a: 1),
    GraphLabKind.quartic => const GraphLabParams(a: 1),
    GraphLabKind.absolute => const GraphLabParams(a: 1, p: 0, q: 0),
    GraphLabKind.rational => const GraphLabParams(
      a: 1,
      rationalShape: RationalShape.basic,
    ),
    GraphLabKind.radical => const GraphLabParams(
      a: 1,
      p: 0,
      q: 0,
      radicalShape: RadicalShape.start,
    ),
    GraphLabKind.exponential => const GraphLabParams(
      a: 2,
      shiftShape: ExpLogShape.basic,
    ),
    GraphLabKind.log => const GraphLabParams(
      a: 2,
      shiftShape: ExpLogShape.basic,
    ),
    GraphLabKind.trig => GraphLabParams(
      a: 1,
      b: 1,
      trigKind: before.trigKind,
      trigShape: TrigShape.phase,
    ),
    GraphLabKind.circle => const GraphLabParams(
      a: 1,
      circleShape: CircleShape.standard,
    ),
  };
}

double _clamp(num value, num min, num max) => value.clamp(min, max).toDouble();
