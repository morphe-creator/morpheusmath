import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/graph_lab_models.dart';
import 'package:morpheusmath/features/math_training/domain/graph_practice_layout.dart';
import 'package:morpheusmath/features/math_training/domain/graph_practice_models.dart';

void main() {
  test('태블릿 가로 레이아웃은 설계 기준값을 따른다', () {
    final layout1280 = graphPracticeLayout(const Size(1280, 800));
    final layout1366 = graphPracticeLayout(const Size(1366, 1024));
    final layout2000 = graphPracticeLayout(const Size(2000, 1200));

    expect(layout1280.graphSize, closeTo(419, 2));
    expect(layout1280.choiceSize, closeTo(319, 2));
    expect(layout1366.choiceSize, closeTo(365, 2));
    expect(layout2000.choiceSize, closeTo(480, 2));
    expect(layout1280.choiceColumns, 2);
  });

  test('폰 가로 레이아웃은 작은 화면에서 선택지를 한 열로 전환한다', () {
    final wide = graphPracticeLayout(const Size(915, 412));
    final narrow = graphPracticeLayout(const Size(640, 360));

    expect(wide.graphSize, closeTo(232, 2));
    expect(wide.choiceSize, closeTo(158, 2));
    expect(wide.choiceColumns, 2);
    expect(narrow.graphSize, closeTo(162, 2));
    expect(narrow.choiceSize, closeTo(139, 2));
    expect(narrow.choiceColumns, 2);
  });

  test('기준선은 기본 그래프와 이동 문제를 구분한다', () {
    const before = GraphLabParams(
      a: 1,
      p: 2,
      q: -1,
      quadShape: QuadraticShape.vertex,
    );
    final base = graphPracticeReference(
      GraphLabKind.quadratic,
      GraphPracticeType.graphChoice,
      before,
    );
    final moved = graphPracticeReference(
      GraphLabKind.quadratic,
      GraphPracticeType.graphChoice,
      before,
      isMovement: true,
    );

    expect(base, const GraphLabParams(a: 1, quadShape: QuadraticShape.vertex));
    expect(moved, before);
  });
}
