import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

import 'elementary_upper_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  upperScreenTests(
    5,
    figureKinds: const [
      ElemArrayFigure,
      ElemPolyFigure,
      ElemFractionFigure,
      ElemTableFigure,
      ElemBarGraphFigure,
      ElemNumberLineFigure,
      ElemCuboidFigure,
      ElemExprCompareFigure,
      ElemOrderFlowFigure,
    ],
    keypadTreeIds: const ['초5-분덧-01', '초5-소곱-02', '초5-넓이-01'],
  );
}
