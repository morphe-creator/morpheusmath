import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/geometric_optics.dart';
import 'package:morpheusmath/features/science/presentation/widgets/optics_lab_scene.dart';

void main() {
  test('볼록렌즈·오목거울은 물체가 멀리 있으면 실상이 작게 거꾸로', () {
    final img = GeometricOptics.image(
      converging: true,
      objectDistance: 3.0,
    );
    expect(img.real, isTrue);
    expect(img.atInfinity, isFalse);
    expect(img.distance, greaterThan(0));
    expect(img.distance, lessThan(GeometricOptics.fAbs * 1.6));
    expect(img.magnification, lessThan(0));
    expect(img.magnification.abs(), lessThan(1));
  });

  test('볼록렌즈에서 물체가 초점 안이면 허상이 바로 서고 더 크다', () {
    final img = GeometricOptics.image(
      converging: true,
      objectDistance: 0.55,
    );
    expect(img.real, isFalse);
    expect(img.magnification, greaterThan(1));
  });

  test('오목렌즈·볼록거울은 허상이 바로 서고 더 작다', () {
    final img = GeometricOptics.image(
      converging: false,
      objectDistance: 2.0,
    );
    expect(img.real, isFalse);
    expect(img.magnification, greaterThan(0));
    expect(img.magnification, lessThan(1));
  });

  test('스크린 거리가 상 거리와 같으면 또렷하다', () {
    final img = GeometricOptics.image(
      converging: true,
      objectDistance: 2.0,
    );
    expect(img.real, isTrue);
    expect(
      GeometricOptics.screenSharpness(
        image: img,
        screenDistance: img.distance,
      ),
      closeTo(1, 0.001),
    );
    expect(
      GeometricOptics.screenSharpness(
        image: img,
        screenDistance: img.distance + 1.8,
      ),
      lessThan(0.2),
    );
  });

  test('촛불 끝과 렌즈 상단 높이가 같다', () {
    final img = GeometricOptics.image(
      converging: true,
      objectDistance: 2.2,
    );
    final layout = OpticsBenchLayout(
      size: const Size(800, 400),
      kind: OpticsKind.lens,
      converging: true,
      objectDistance: 2.2,
      screenDistance: 2.0,
      image: img,
    );
    expect(layout.objectTip.dy, closeTo(layout.axisY - layout.opticHalfH, 0.01));
  });

  test('볼록렌즈 초점 안 허상은 평행광선 보조선 위에 있다', () {
    final img = GeometricOptics.image(
      converging: true,
      objectDistance: 0.55,
    );
    expect(img.real, isFalse);
    final layout = OpticsBenchLayout(
      size: const Size(800, 400),
      kind: OpticsKind.lens,
      converging: true,
      objectDistance: 0.55,
      screenDistance: 2.0,
      image: img,
    );
    expect(layout.imageX, lessThan(layout.objectX));
    final hit = Offset(layout.elemX, layout.objectTip.dy);
    final a = layout.focusBack - hit;
    final b = layout.imageTip - hit;
    final cross = a.dx * b.dy - a.dy * b.dx;
    expect(cross.abs(), lessThan(2.0));
  });

  test('허상은 스크린에 안 맺힌다', () {
    final img = GeometricOptics.image(
      converging: false,
      objectDistance: 1.6,
    );
    expect(img.real, isFalse);
    expect(
      GeometricOptics.onScreen(img, img.distance.abs()),
      isFalse,
    );
  });
}
