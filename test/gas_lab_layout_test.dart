import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/gas_laws.dart';
import 'package:morpheusmath/features/science/presentation/widgets/gas_lab_scene.dart';

void main() {
  test('최대 칸에서도 피스톤 위에 열린 대기 틈이 남는다', () {
    final layout = GasLabLayout(const Size(400, 360));
    final piston = layout.pistonFaceY(GasLaws.vMax, 0);
    expect(piston, greaterThan(layout.mouthY + 20));
    expect(
      layout.pistonFaceY(GasLaws.vMin, 0),
      greaterThan(layout.pistonFaceY(GasLaws.vMax, 0)),
    );
  });

  test('기체 칸 높이는 내부 부피에 비례한다', () {
    final layout = GasLabLayout(const Size(400, 360));
    final h1 = layout.gasHeight(0.5);
    final h2 = layout.gasHeight(1.0);
    expect(h2 / h1, closeTo(2.0, 0.08));
    expect(layout.gasHeight(GasLaws.vMax), greaterThan(h2));
  });
}
