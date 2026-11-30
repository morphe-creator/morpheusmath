import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

import 'elementary_upper_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  upperScreenTests(
    3,
    figureKinds: const [
      ElemPlaceValueFigure,
      ElemLinesFigure,
      ElemAngleFigure,
      ElemPolyFigure,
      ElemClockFigure,
      ElemFractionFigure,
      ElemCircleFigure,
      ElemGaugeFigure,
      ElemPictureGraphFigure,
      ElemGroupsFigure,
      ElemVerticalCalcFigure,
    ],
    keypadTreeIds: const ['초3-분소-03', '초3-분소-01', '초3-덧뺄-01'],
  );
}
