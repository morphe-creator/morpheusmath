import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

import 'package:morpheusmath/l10n/app_localizations.dart';



extension OperationCategoryL10n on OperationCategory {

  String label(AppLocalizations l10n) => switch (this) {

    OperationCategory.addition => l10n.categoryAddition,

    OperationCategory.subtraction => l10n.categorySubtraction,

    OperationCategory.multiplication => l10n.categoryMultiplication,

    OperationCategory.division => l10n.categoryDivision,

    OperationCategory.exponents => l10n.categoryExponents,

    OperationCategory.basicEquation => l10n.categoryBasicEquation,

    OperationCategory.distributiveEquation => l10n.categoryDistributiveEquation,

    OperationCategory.fractionEquation => l10n.categoryFractionEquation,

    OperationCategory.systemEquation => l10n.categorySystemEquation,

    OperationCategory.countingPrinciple => l10n.categoryCountingPrinciple,

    OperationCategory.permutation => l10n.categoryPermutation,

    OperationCategory.coordinatePlane => l10n.categoryCoordinatePlane,

    OperationCategory.linearFunction => l10n.categoryLinearFunction,
    OperationCategory.arithmeticSequence => l10n.categoryArithmeticSequence,
    OperationCategory.lineSegmentRay => l10n.categoryLineSegmentRay,
    OperationCategory.segmentDistance => l10n.categorySegmentDistance,
    OperationCategory.verticalAngles => l10n.categoryVerticalAngles,
    OperationCategory.pointLinePlane => l10n.categoryPointLinePlane,
    OperationCategory.parallelAngles => l10n.categoryParallelAngles,
    OperationCategory.triangleCongruence => l10n.categoryTriangleCongruence,
  };

}

