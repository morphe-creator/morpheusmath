import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

import 'elementary_upper_kit.dart';

/// 중1(grade 7) 과정 화면 검사: 과정 화면, 개념 화면(Step 칩), 그림, 숫자판(− 키 포함) 입력.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  upperScreenTests(
    7,
    figureKinds: const [
      ElemNumberLineFigure,
      ElemPlaneFigure,
      ElemLinesFigure,
      ElemAngleFigure,
      ElemCircleFigure,
      ElemPolyFigure,
      ElemTableFigure,
      ElemBarGraphFigure,
      ElemCuboidFigure,
      ElemSolidFigure,
      ElemNetFigure,
      ElemGeoFigure,
    ],
    keypadTreeIds: const ['중1-소인-03', '중1-정유-02', '중1-정유-03', '중1-일방-02', '중1-좌표-01', '중1-도형-02', '중1-평면-02', '중1-통계-03'],
  );
}