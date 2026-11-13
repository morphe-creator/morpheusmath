import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/neutralization.dart';
import 'package:morpheusmath/features/science/presentation/widgets/titration_lab_scene.dart';

void main() {
  test('비커는 왼쪽에, 확대 원은 오른쪽에 있고 겹치지 않는다', () {
    final layout = TitrationLabLayout(const Size(420, 360), TitrationRun());
    expect(layout.showMagnifier, isTrue);
    expect(layout.beaker.center.dx, lessThan(420 * 0.42));
    expect(layout.magnifierCenter.dx, greaterThan(420 * 0.62));
    expect(layout.beaker.right + 8, lessThan(layout.magnifierRect.left));
  });

  test('반응 구간은 액면에 닿는 자리부터 용액 윗층까지다', () {
    final layout = TitrationLabLayout(const Size(420, 360), TitrationRun());
    expect(layout.dropZone.center.dx, closeTo(layout.burette.center.dx, 1));
    expect(layout.dropZone.top, greaterThan(layout.burette.bottom));
    expect(layout.dropZone.top, lessThan(layout.liquid.top));
    expect(layout.dropZone.bottom, greaterThan(layout.liquid.top));
    expect(layout.dropZone.bottom, lessThan(layout.liquid.bottom));
  });

  test('확대 배율은 1보다 크고, 떨어지는 방울은 확대 원 안으로 옮긴다', () {
    final run = TitrationRun();
    run.dropAnim = 0.6;
    final layout = TitrationLabLayout(const Size(420, 360), run);
    expect(layout.zoomScale, greaterThan(1.8));
    final drop = layout.zoomDropOffset;
    expect(drop, isNotNull);
    expect(
      (drop! - layout.magnifierCenter).distance,
      lessThan(layout.magnifierRadius),
    );
    expect(drop.dy, lessThan(layout.zoomSurfaceY + 12));
    expect(drop.dy, greaterThan(layout.zoomTip.dy));
  });

  test('액면 근처 이온은 확대 원 아래쪽 용액에 놓인다', () {
    final layout = TitrationLabLayout(const Size(420, 360), TitrationRun());
    final ion = layout.zoomParticleOffset(0.5, 0.08);
    expect(ion.dy, greaterThan(layout.zoomSurfaceY));
    expect((ion - layout.magnifierCenter).distance, lessThan(layout.magnifierRadius));
  });
}
