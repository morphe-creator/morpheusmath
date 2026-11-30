import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

import 'elementary_upper_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  upperScreenTests(
    6,
    figureKinds: const [
      ElemFractionFigure,
      ElemSolidFigure,
      ElemCuboidFigure,
      ElemRatioGraphFigure,
      ElemCircleFigure,
      ElemTableFigure,
      ElemPolyFigure,
    ],
    keypadTreeIds: const ['초6-분나2-02', '초6-소나2-02', '초6-원-01'],
  );
}
