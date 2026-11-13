import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/heat_flow.dart';
import 'package:morpheusmath/features/science/domain/pressure_lab.dart';
import 'package:morpheusmath/features/science/domain/electric_lab.dart';

void main() {
  test('금속은 나무보다 전도가 빠르다', () {
    final run = HeatLabRun()..start();
    for (var i = 0; i < 80; i++) {
      run.step(0.05);
    }
    expect(run.metal.last, greaterThan(run.wood.last));
    expect(run.metal[8], greaterThan(run.wood[8]));
    expect(HeatLabRun.celsiusOf(run.metal[0]), greaterThan(HeatLabRun.celsiusOf(run.metal.last)));
  });

  test('대류에서 뜨거운 공기는 올라간다', () {
    final run = HeatLabRun()
      ..path = HeatPath.convection
      ..start();
    expect(run.fluid.length, HeatLabRun.fluidCount);
    for (var i = 0; i < 100; i++) {
      run.step(0.05);
    }
    final rising = run.fluid.where((p) => p.t > 0.35 && p.y > 0.3).toList();
    expect(rising, isNotEmpty);
    final vy = rising.map((p) => p.vy).reduce((a, b) => a + b) / rising.length;
    expect(vy, lessThan(0));
  });

  test('대류 온도는 불꽃에서 멀수록 낮고 세면 더 뜨겁다', () {
    final mild = HeatLabRun()
      ..path = HeatPath.convection
      ..applyHeaterPower(0.3);
    final strong = HeatLabRun()
      ..path = HeatPath.convection
      ..applyHeaterPower(1.0);
    final flame = strong.convectionFieldAt(HeatLabRun.flameX, HeatLabRun.flameY);
    final above = strong.convectionFieldAt(HeatLabRun.flameX, 0.42);
    final side = strong.convectionFieldAt(0.18, HeatLabRun.flameY);
    expect(flame, greaterThan(above));
    expect(flame, greaterThan(side));
    expect(above, greaterThan(HeatLabRun.ambientT + 0.02));
    expect(
      strong.convectionFieldAt(HeatLabRun.flameX, HeatLabRun.flameY),
      greaterThan(mild.convectionFieldAt(HeatLabRun.flameX, HeatLabRun.flameY)),
    );
    expect(strong.heaterCelsius, greaterThan(mild.heaterCelsius));
  });

  test('대류 입자는 양옆에 쌓이지 않고 불꽃 근처가 더 뜨겁다', () {
    final run = HeatLabRun()
      ..path = HeatPath.convection
      ..applyHeaterPower(0.85)
      ..start();
    for (var i = 0; i < 160; i++) {
      run.step(0.05);
    }
    final parked = run.fluid.where((p) => p.x < 0.12 || p.x > 0.88).length;
    expect(parked / run.fluid.length, lessThan(0.42));
    double nearT = 0;
    var nearN = 0;
    double farT = 0;
    var farN = 0;
    for (final p in run.fluid) {
      final dx = p.x - HeatLabRun.flameX;
      final dy = p.y - HeatLabRun.flameY;
      final d2 = dx * dx + dy * dy;
      if (d2 < 0.04) {
        nearT += p.t;
        nearN += 1;
      } else if (d2 > 0.18) {
        farT += p.t;
        farN += 1;
      }
    }
    expect(nearN, greaterThan(0));
    expect(farN, greaterThan(0));
    expect(nearT / nearN, greaterThan(farT / farN));
  });

  test('복사 태양복사는 100 W/m²에서 시작하고 60℃부터 기절이다', () {
    expect(HeatLabRun().solarWm2, 100);
    expect(HeatLabRun.solarMin, 100);
    expect(HeatLabRun.moodOfCelsius(24), HeatCastMood.cool);
    expect(HeatLabRun.moodOfCelsius(26), HeatCastMood.mild);
    expect(HeatLabRun.moodOfCelsius(40), HeatCastMood.hot);
    expect(HeatLabRun.moodOfCelsius(59), HeatCastMood.hot);
    expect(HeatLabRun.moodOfCelsius(60), HeatCastMood.faint);
    final run = HeatLabRun()..path = HeatPath.radiation;
    expect(run.equatorMood, HeatCastMood.mild);
    expect(run.northPoleMood, HeatCastMood.mild);
  });

  test('복사는 적도가 극보다 빨리 더워진다', () {
    final run = HeatLabRun()
      ..path = HeatPath.radiation
      ..applySolar(1360)
      ..start();
    for (var i = 0; i < 80; i++) {
      run.step(0.05);
    }
    expect(run.equatorT, greaterThan(run.poleT));
    expect(run.earthBand[4], greaterThan(run.earthBand.first));
  });

  test('태양복사가 세면 지구복사도 커지고 평형에 가까워진다', () {
    final mild = HeatLabRun()
      ..path = HeatPath.radiation
      ..applySolar(700)
      ..start();
    final strong = HeatLabRun()
      ..path = HeatPath.radiation
      ..applySolar(1500)
      ..start();
    for (var i = 0; i < 360; i++) {
      mild.step(0.05);
      strong.step(0.05);
    }
    expect(strong.meanEarthEmittedWm2, greaterThan(mild.meanEarthEmittedWm2));
    expect(strong.equatorT, greaterThan(mild.equatorT));
    expect(
      (strong.meanSolarAbsorbedWm2 - strong.meanEarthEmittedWm2).abs() /
          strong.meanSolarAbsorbedWm2,
      lessThan(0.2),
    );
  });

  test('바이메탈은 더우면 잘 늘어나는 쪽으로 휜다', () {
    final run = HeatLabRun(mode: HeatLabMode.expand)
      ..expandKind = HeatExpandKind.bimetal
      ..start();
    for (var i = 0; i < 40; i++) {
      run.step(0.05);
    }
    expect(run.bimetalBend, greaterThan(0.15));
  });

  test('철길 틈은 더우면 줄어든다', () {
    final run = HeatLabRun(mode: HeatLabMode.expand)
      ..expandKind = HeatExpandKind.rail
      ..start();
    final gap0 = run.railGap;
    for (var i = 0; i < 40; i++) {
      run.step(0.05);
    }
    expect(run.railGap, lessThan(gap0));
    expect(run.railGap, lessThan(0.22));
  });

  test('같은 불에서 물은 기름보다 온도가 느리다', () {
    final run = HeatLabRun(mode: HeatLabMode.expand)
      ..expandKind = HeatExpandKind.cups
      ..start();
    for (var i = 0; i < 40; i++) {
      run.step(0.05);
    }
    expect(run.oilT, greaterThan(run.waterT));
  });

  test('같은 힘이면 면적이 좁을수록 압력이 크다', () {
    final run = PressureLabRun();
    run.applyForce(1);
    expect(run.nailPressure, closeTo(1 / PressureLabRun.nailArea, 0.01));
    expect(
      run.pressureOf(0.16),
      greaterThan(run.pressureOf(0.96)),
    );
    final p0 = run.nailPressure;
    final d0 = run.nailDent;
    run.applyForce(1.6);
    expect(run.nailPressure, greaterThan(p0));
    expect(run.nailDent, greaterThan(d0));
  });

  test('같은 부호는 밀고 다른 부호는 당긴다', () {
    final run = ElectricLabRun();
    run.left = ChargeSign.plus;
    run.right = ChargeSign.plus;
    expect(run.repel, isTrue);
    run.right = ChargeSign.minus;
    expect(run.attract, isTrue);
  });

  test('회로가 끊기면 전류가 없다', () {
    final run = ElectricLabRun(mode: ElectricMode.circuit)..start();
    run.closed = true;
    expect(run.current, greaterThan(0));
    expect(run.currentLabel, contains('A'));
    run.closed = false;
    expect(run.current, 0);
    expect(run.currentLabel, '0 A');
  });

  test('같은 전압에서 저항이 크면 전류가 작다', () {
    final run = ElectricLabRun(mode: ElectricMode.circuit);
    run.closed = true;
    run.applyVoltage(1);
    run.applyLength(0.3);
    run.applyArea(1.0);
    run.applyKind(WireKind.copper);
    final lowR = run.current;
    run.applyLength(1.2);
    expect(lowR, greaterThan(run.current));
    run.applyLength(0.5);
    run.applyKind(WireKind.nichrome);
    expect(lowR, greaterThan(run.current));
    run.applyKind(WireKind.copper);
    run.applyArea(0.3);
    expect(lowR, greaterThan(run.current));
  });

  test('전압이 세면 전류가 크다', () {
    final run = ElectricLabRun(mode: ElectricMode.circuit);
    run.closed = true;
    run.applyVoltage(0.5);
    final weak = run.current;
    run.applyVoltage(1.5);
    expect(run.current, greaterThan(weak));
  });

  test('떨어뜨리면 코일을 지날 때 유도전압이 생겼다가 부호가 뒤집힌다', () {
    final run = ElectricLabRun(mode: ElectricMode.magnet)..start();
    var sawPos = false;
    var sawNeg = false;
    for (var i = 0; i < 400; i++) {
      run.step(0.02);
      if (run.emf > 0.05) sawPos = true;
      if (run.emf < -0.05) sawNeg = true;
      if (run.dropDone) break;
    }
    expect(sawPos, isTrue);
    expect(sawNeg, isTrue);
    expect(run.traces.length, greaterThan(8));
  });

  test('회전 rpm이 클수록 유도전류 진폭이 크다', () {
    final slow = ElectricLabRun(mode: ElectricMode.magnet);
    slow.induction = InductionKind.spin;
    slow.setRpm(120);
    final fast = ElectricLabRun(mode: ElectricMode.magnet);
    fast.induction = InductionKind.spin;
    fast.setRpm(480);
    expect(fast.spinAmp, greaterThan(slow.spinAmp * 2));
  });
}
