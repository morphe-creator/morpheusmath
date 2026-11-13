import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/gas_laws.dart';

void main() {
  test('온도를 붙잡으면 칸이 줄 때 압력이 커진다', () {
    final wide = GasLaws.pressure(t: 1.0, v: 1.4);
    final tight = GasLaws.pressure(t: 1.0, v: 0.7);
    expect(tight, greaterThan(wide));
    expect(
      GasLaws.collisionsPerSec(t: 1.0, v: 0.7),
      greaterThan(GasLaws.collisionsPerSec(t: 1.0, v: 1.4)),
    );
  });

  test('압력이 대기와 같으면 온도가 오를 때 칸이 넓어진다', () {
    final cold = GasLaws.volumeAtAtm(0.8);
    final hot = GasLaws.volumeAtAtm(1.4);
    expect(hot, greaterThan(cold));
    expect(GasLaws.pressure(t: 1.4, v: hot), closeTo(GasLaws.pAtm, 0.02));
  });

  test('너무 뜨거우면 대기와 맞출 칸이 용기보다 크다', () {
    expect(GasLaws.lidWouldFlyOff(GasLaws.tRoom), isFalse);
    expect(GasLaws.lidWouldFlyOff(GasLaws.tMax), isTrue);
  });

  test('입자 속력은 예전 최솟값의 절반에서 최댓값의 두 배까지', () {
    const oldK = 0.55;
    expect(
      GasLaws.particleSpeed(GasLaws.tMin),
      closeTo(oldK * math.sqrt(GasLaws.tMin) / 2, 0.002),
    );
    expect(
      GasLaws.particleSpeed(GasLaws.tMax),
      closeTo(oldK * math.sqrt(GasLaws.tMax) * 2, 0.002),
    );
    expect(
      GasLaws.particleSpeed(GasLaws.tMax),
      greaterThan(GasLaws.particleSpeed(GasLaws.tMin)),
    );
  });

  test('5초 평균 충돌은 초당의 다섯 배', () {
    expect(
      GasLaws.collisionsPer5Sec(t: 1.0, v: 1.0),
      GasLaws.collisionsPerSec(t: 1.0, v: 1.0) * 5,
    );
  });

  test('대기압은 1이고 샤를에서 부피는 온도를 따른다', () {
    expect(GasLaws.pAtm, 1);
    expect(GasLaws.volumeAtAtm(1.2), closeTo(1.2, 0.001));
    expect(GasLaws.pressure(t: 1.2, v: 1.2), closeTo(GasLaws.pAtm, 0.02));
  });

  test('절대 0도에서 입자는 멈추고 압력은 0이다', () {
    expect(GasLaws.tMin, 0);
    expect(GasLaws.particleSpeed(0), 0);
    expect(GasLaws.pressure(t: 0, v: 1.0), 0);
    expect(GasLaws.celsius(0), closeTo(-273.15, 0.2));
    expect(GasLaws.kelvin(0), 0);
  });

  test('칸을 붙잡고 기체를 더 넣으면 압력이 커진다', () {
    final thin = GasLaws.pressure(t: 1.0, v: 1.0, n: 0.6);
    final thick = GasLaws.pressure(t: 1.0, v: 1.0, n: 1.6);
    expect(thick, greaterThan(thin));
    expect(
      GasLaws.collisionsPerSec(t: 1.0, v: 1.0, n: 1.6),
      greaterThan(GasLaws.collisionsPerSec(t: 1.0, v: 1.0, n: 0.6)),
    );
  });

  test('압력을 대기에 맞추면 기체를 더 넣을수록 칸이 넓어진다', () {
    final few = GasLaws.volumeAtAtm(1.0, n: 0.7);
    final many = GasLaws.volumeAtAtm(1.0, n: 1.3);
    expect(many, greaterThan(few));
    expect(
      GasLaws.pressure(t: 1.0, v: many, n: 1.3),
      closeTo(GasLaws.pAtm, 0.02),
    );
  });

  test('교실 부피 칸은 리터로 읽는다', () {
    expect(GasLaws.formatVolumeL(1), '1.00 L');
    expect(GasLaws.formatVolumeL(0.5), '0.50 L');
  });
}
