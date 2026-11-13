import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/presentation/widgets/pile_lab_scene.dart';

void main() {
  test('은설·흑설이 가운데로 모이고, 읽기 칸과 다이빙대가 겹치지 않는다', () {
    final layout = PileLabLayout(const Size(400, 320));
    expect(layout.heukX - layout.eunX, lessThan(400 * 0.35));
    expect(layout.eunX, greaterThan(400 * 0.34));
    expect(layout.heukX, lessThan(400 * 0.66));

    final eunBoard = layout.boardLeft(eun: true);
    expect(eunBoard, greaterThanOrEqualTo(layout.readoutW + 4));

    final heukBoard = layout.boardLeft(eun: false);
    expect(
      heukBoard + layout.boardW,
      lessThanOrEqualTo(400 - layout.readoutW),
    );
  });
}
