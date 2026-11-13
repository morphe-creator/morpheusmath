import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// 스킬트리 4행 그리드 배치 정보
class SkillTreeLayout {
  SkillTreeLayout({
    required this.sections,
    required this.totalWidth,
    required this.totalHeight,
    required this.positions,
    required this.connections,
  });

  final List<SkillTreeSectionLayout> sections;
  final double totalWidth;
  final double totalHeight;
  final List<SkillTreeNodeLayout> positions;
  final List<(int, int)> connections;

  static SkillTreeLayout build(List<SkillLevelDefinition> levels) {
    const rows = 4;
    const nodeW = 92.0;
    const nodeH = 52.0;
    const hGap = 12.0;
    const vGap = 10.0;
    const sectionPadH = 20.0;
    const sectionPadTop = 28.0;
    const sectionGap = 24.0;

    final sections = <SkillTreeSectionLayout>[];
    final positions = <SkillTreeNodeLayout>[];
    final connections = <(int, int)>[];

    var offsetX = sectionPadH;
    var globalIndex = 0;
    OperationCategory? lastCat;

    for (final cat in OperationCategory.values) {
      final catLevels = levels.where((l) => l.category == cat).toList();
      if (catLevels.isEmpty) continue;

      if (lastCat != null) {
        offsetX += sectionGap;
        connections.add((globalIndex - 1, globalIndex));
      }
      lastCat = cat;

      final cols = (catLevels.length + rows - 1) ~/ rows;
      final sectionW = cols * nodeW + (cols - 1) * hGap + sectionPadH * 2;
      final sectionH = rows * nodeH + (rows - 1) * vGap + sectionPadTop + 12;

      final sectionStartIndex = globalIndex;

      for (var i = 0; i < catLevels.length; i++) {
        final row = i ~/ cols;
        final col = i % cols;
        final cx = offsetX + sectionPadH + col * (nodeW + hGap) + nodeW / 2;
        final cy = sectionPadTop + row * (nodeH + vGap) + nodeH / 2;

        positions.add(
          SkillTreeNodeLayout(
            level: catLevels[i],
            center: Offset(cx, cy),
            size: Size(nodeW, nodeH),
            globalIndex: globalIndex,
          ),
        );

        if (i > 0) {
          connections.add((globalIndex - 1, globalIndex));
        }
        globalIndex++;
      }

      sections.add(
        SkillTreeSectionLayout(
          category: cat,
          offsetX: offsetX,
          width: sectionW,
          height: sectionH,
          startIndex: sectionStartIndex,
          count: catLevels.length,
        ),
      );

      offsetX += sectionW;
    }

    final totalHeight = sections.fold<double>(
      0,
      (max, s) => max > s.height ? max : s.height,
    );

    return SkillTreeLayout(
      sections: sections,
      totalWidth: offsetX + sectionPadH,
      totalHeight: totalHeight,
      positions: positions,
      connections: connections,
    );
  }
}

class SkillTreeSectionLayout {
  const SkillTreeSectionLayout({
    required this.category,
    required this.offsetX,
    required this.width,
    required this.height,
    required this.startIndex,
    required this.count,
  });

  final OperationCategory category;
  final double offsetX;
  final double width;
  final double height;
  final int startIndex;
  final int count;
}

class SkillTreeNodeLayout {
  const SkillTreeNodeLayout({
    required this.level,
    required this.center,
    required this.size,
    required this.globalIndex,
  });

  final SkillLevelDefinition level;
  final Offset center;
  final Size size;
  final int globalIndex;
}

Color categoryColor(OperationCategory category) => switch (category) {
  OperationCategory.addition => const Color(0xFFC8E6C9),
  OperationCategory.subtraction => const Color(0xFFB3E5FC),
  OperationCategory.multiplication => const Color(0xFFFFF9C4),
  OperationCategory.division => const Color(0xFFF8BBD0),
  OperationCategory.exponents => const Color(0xFF4DB6AC),
  OperationCategory.monomialCalculation => const Color(0xFF80CBC4),
  OperationCategory.polynomialCalculation => const Color(0xFFFFCC80),
  OperationCategory.basicEquation => const Color(0xFF7986CB),
  OperationCategory.distributiveEquation => const Color(0xFF9575CD),
  OperationCategory.fractionEquation => const Color(0xFF4FC3F7),
  OperationCategory.systemEquation => const Color(0xFFF06292),
  OperationCategory.linearInequality => const Color(0xFF4DB6AC),
  OperationCategory.quadraticEquation => const Color(0xFF4FC3F7),
  OperationCategory.countingPrinciple => const Color(0xFFCE93D8),
  OperationCategory.statistics => const Color(0xFF4DB6AC),
  OperationCategory.probability => const Color(0xFF66BB6A),
  OperationCategory.permutation => const Color(0xFFAB47BC),
  OperationCategory.combination => const Color(0xFFEC407A),
  OperationCategory.polynomial => const Color(0xFFFFB74D),
  OperationCategory.coordinatePlane => const Color(0xFF80DEEA),
  OperationCategory.linearFunction => const Color(0xFF90CAF9),
  OperationCategory.quadraticFunction => const Color(0xFF4FC3F7),
  OperationCategory.arithmeticSequence => const Color(0xFFAED581),
  OperationCategory.geometricSequence => const Color(0xFFFFCC80),
  OperationCategory.sigma => const Color(0xFF80CBC4),
  OperationCategory.lineSegmentRay => const Color(0xFF4DD0E1),
  OperationCategory.segmentDistance => const Color(0xFF81D4FA),
  OperationCategory.planeCoordinate => const Color(0xFF4FC3F7),
  OperationCategory.lineEquation => const Color(0xFF29B6F6),
  OperationCategory.figureMotion => const Color(0xFF26C6DA),
  OperationCategory.proposition => const Color(0xFFCE93D8),
  OperationCategory.verticalAngles => const Color(0xFFFFCC80),
  OperationCategory.pointLinePlane => const Color(0xFFCE93D8),
  OperationCategory.parallelAngles => const Color(0xFFA5D6A7),
  OperationCategory.triangleCongruence => const Color(0xFF90CAF9),
  OperationCategory.rightTriangleCongruence => const Color(0xFF81D4FA),
  OperationCategory.isoscelesTriangle => const Color(0xFFFFCC80),
  OperationCategory.circumcenterProof => const Color(0xFFCE93D8),
  OperationCategory.circumcenterAngle => const Color(0xFFBA68C8),
  OperationCategory.triangleCenters => const Color(0xFFAED581),
  OperationCategory.pythagoreanTheorem => const Color(0xFF4FC3F7),
  OperationCategory.specialRightTriangle => const Color(0xFF4DD0E1),
  OperationCategory.trigonometry => const Color(0xFFFFB74D),
  OperationCategory.triangleSimilarity => const Color(0xFF9575CD),
  OperationCategory.placeValue => const Color(0xFFECEFF1),
  OperationCategory.negativeNumber => const Color(0xFFCFD8DC),
  OperationCategory.fractionConcept => const Color(0xFFD1C4E9),
  OperationCategory.ratio => const Color(0xFFB2DFDB),
  OperationCategory.pattern => const Color(0xFFC8E6C9),
  OperationCategory.measurement => const Color(0xFFFFCCBC),
  OperationCategory.divisorMultiple => const Color(0xFFC5CAE9),
  OperationCategory.greatestCommonDivisor => const Color(0xFF9FA8DA),
  OperationCategory.leastCommonMultiple => const Color(0xFFB39DDB),
  OperationCategory.elementaryTriangle => const Color(0xFFFFE0B2),
  OperationCategory.additionSubtraction => const Color(0xFFA5D6A7),
  OperationCategory.multiplicationDivision => const Color(0xFFFFF59D),
  OperationCategory.multiplicationFormulas => const Color(0xFFFFCC80),
  OperationCategory.factorization => const Color(0xFFFFAB91),
  OperationCategory.expressionCalculation => const Color(0xFF80CBC4),
  OperationCategory.sets => const Color(0xFFE1BEE7),
  OperationCategory.percent => const Color(0xFFB2DFDB),
  OperationCategory.complexNumber => const Color(0xFFC5CAE9),
  OperationCategory.matrices => const Color(0xFFCFD8DC),
  OperationCategory.functionGeneral => const Color(0xFF9FA8DA),
  OperationCategory.rationalExpression => const Color(0xFFB39DDB),
  OperationCategory.rationalFunction => const Color(0xFF7E57C2),
  OperationCategory.radicalExpression => const Color(0xFF80CBC4),
  OperationCategory.radicalFunction => const Color(0xFF00897B),
  OperationCategory.exponentialLog => const Color(0xFFEF5350),
  OperationCategory.limit => const Color(0xFF81D4FA),
  OperationCategory.continuity => const Color(0xFF80CBC4),
  OperationCategory.derivative => const Color(0xFFFFCC80),
  OperationCategory.integral => const Color(0xFFA5D6A7),
  _ => const Color(0xFFB0BEC5),
};
