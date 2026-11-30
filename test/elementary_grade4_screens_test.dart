import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

import 'elementary_upper_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  upperScreenTests(
    4,
    figureKinds: const [
      ElemAngleFigure,
      ElemGridMoveFigure,
      ElemTileFigure,
      ElemBarGraphFigure,
      ElemLineGraphFigure,
      ElemPolyFigure,
      ElemFractionFigure,
      ElemLinesFigure,
      ElemTableFigure,
      ElemVerticalCalcFigure,
    ],
    keypadTreeIds: const ['초4-소수덧뺄-02', '초4-분수덧뺄-01', '초4-큰수-01'],
  );
}
