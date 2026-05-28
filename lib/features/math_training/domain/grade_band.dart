import 'package:flutter/material.dart';

enum GradeBand { elementary, middle, high }

enum MathGrade {
  s,
  a,
  b,
  c;

  static const skillTreeBorderWidth = 2.8;
}

extension MathGradeX on MathGrade {
  String get label => switch (this) {
    MathGrade.s => 'S',
    MathGrade.a => 'A',
    MathGrade.b => 'B',
    MathGrade.c => 'C',
  };

  /// 스킬트리 노드 테두리 색
  Color get skillTreeBorderColor => switch (this) {
    MathGrade.s => const Color(0xFFFFD700),
    MathGrade.a => const Color(0xFF42A5F5),
    MathGrade.b => const Color(0xFFFFEB3B),
    MathGrade.c => const Color(0xFF8D6E63),
  };
}

enum OperationCategory {
  addition,
  subtraction,
  multiplication,
  division,
  exponents,
  basicEquation,
  distributiveEquation,
  fractionEquation,
  systemEquation,
  countingPrinciple,
  permutation,
  coordinatePlane,
  linearFunction,
  arithmeticSequence,
  lineSegmentRay,
  segmentDistance,
  verticalAngles,
  pointLinePlane,
  parallelAngles,
  triangleCongruence,
}
