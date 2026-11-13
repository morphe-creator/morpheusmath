import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/projectile_motion.dart';
import 'package:morpheusmath/features/science/presentation/projectile_lab_screen.dart';

void main() {
  test('같은 속력이면 45°가 가장 멀고, 30°와 60°의 수평거리는 같다', () {
    const v = 20.0;
    final r30 = ProjectileMotion.rangeM(speed: v, angleDeg: 30);
    final r45 = ProjectileMotion.rangeM(speed: v, angleDeg: 45);
    final r60 = ProjectileMotion.rangeM(speed: v, angleDeg: 60);
    expect(r45, greaterThan(r30));
    expect(r45, greaterThan(r60));
    expect(r30, closeTo(r60, 0.01));
    expect(r45, closeTo(v * v / ProjectileMotion.g, 0.01));
  });

  test('60°가 30°보다 꼭대기가 높다', () {
    const v = 30.0;
    expect(
      ProjectileMotion.peakHM(speed: v, angleDeg: 60),
      greaterThan(ProjectileMotion.peakHM(speed: v, angleDeg: 30)),
    );
  });

  test('속력은 5 m/s 칸으로 50까지', () {
    expect(ProjectileMotion.snapSpeed(17), 15);
    expect(ProjectileMotion.snapSpeed(18), 20);
    expect(ProjectileMotion.snapSpeed(3), 5);
    expect(ProjectileMotion.snapSpeed(99), 50);
    final run = ProjectileRun()..apply(speed: 47);
    expect(run.speed, 45);
  });

  test('50 m/s 45°만 유리창 개그 조건이다', () {
    expect(
      ProjectileMotion.isGagShot(speed: 50, angleDeg: 45),
      isTrue,
    );
    expect(
      ProjectileMotion.isGagShot(speed: 50, angleDeg: 30),
      isFalse,
    );
    expect(
      ProjectileMotion.isGagShot(speed: 45, angleDeg: 45),
      isFalse,
    );
    expect(
      ProjectileMotion.rangeM(speed: 50, angleDeg: 45),
      closeTo(250, 0.01),
    );
  });

  test('슬로우로 날리면 높이 꼭대기 뒤에 착지한다', () {
    final run = ProjectileRun()..apply(angleDeg: 45, speed: 20);
    run.start();
    var sawPeak = false;
    for (var i = 0; i < 400; i++) {
      run.step(0.02);
      if ((run.y - run.peakH).abs() < 0.4) sawPeak = true;
      if (run.landed) break;
    }
    expect(sawPeak, isTrue);
    expect(run.x, closeTo(run.range, 0.6));
    expect(run.samples.length, greaterThan(8));
    expect(run.phase, ProjectilePhase.idle);
  });

  test('멀리 가면 카메라가 공을 따라간다', () {
    final run = ProjectileRun()..apply(angleDeg: 45, speed: 50);
    run.start();
    for (var i = 0; i < 120; i++) {
      run.step(0.02);
      run.followCamera();
    }
    expect(run.x, greaterThan(20));
    expect(run.camX, greaterThan(8));
    expect(run.camY, 0);
  });

  test('50 m/s 45°는 유리창을 깨고 시점이 은설에게 돌아온다', () {
    final run = ProjectileRun()..apply(angleDeg: 45, speed: 50);
    run.start();
    expect(run.gag, isTrue);
    var sawShatter = false;
    var sawReturn = false;
    var camAtWindow = false;
    for (var i = 0; i < 8000; i++) {
      run.step(0.02);
      run.followCamera();
      if (run.phase == ProjectilePhase.shatter) {
        sawShatter = true;
        if ((run.camX - (run.windowX - run.viewWM * 0.40)).abs() < 18) {
          camAtWindow = true;
        }
      }
      if (run.phase == ProjectilePhase.returning) sawReturn = true;
      if (run.phase == ProjectilePhase.surprise) break;
    }
    expect(sawShatter, isTrue);
    expect(sawReturn, isTrue);
    expect(camAtWindow, isTrue);
    expect(run.phase, ProjectilePhase.surprise);
    expect(run.camX, closeTo(0, 1.4));
    expect(run.x, closeTo(run.windowX, 1.5));
  });

  test('짧은 비행은 더 느린 슬로우 배율', () {
    final short = ProjectileMotion.flightS(speed: 5, angleDeg: 30);
    final long = ProjectileMotion.flightS(speed: 50, angleDeg: 45);
    expect(
      ProjectileMotion.visualScaleFor(short),
      greaterThan(ProjectileMotion.visualScaleFor(long)),
    );
  });

  test('경사가 0이면 예전 수평거리·시간과 같다', () {
    const v = 20.0;
    expect(
      ProjectileMotion.flightS(speed: v, angleDeg: 45, slopeDeg: 0),
      closeTo(ProjectileMotion.flightS(speed: v, angleDeg: 45), 1e-9),
    );
    expect(
      ProjectileMotion.rangeM(speed: v, angleDeg: 45, slopeDeg: 0),
      closeTo(v * v / ProjectileMotion.g, 0.01),
    );
  });

  test('오르막은 수평거리가 짧고 내리막은 길다', () {
    const v = 20.0;
    const th = 45;
    final flat = ProjectileMotion.rangeM(speed: v, angleDeg: th, slopeDeg: 0);
    final up = ProjectileMotion.rangeM(speed: v, angleDeg: th, slopeDeg: 10);
    final down = ProjectileMotion.rangeM(speed: v, angleDeg: th, slopeDeg: -10);
    expect(up, lessThan(flat));
    expect(down, greaterThan(flat));
    expect(ProjectileMotion.vx0(speed: v, angleDeg: th), closeTo(v * 0.7071, 0.02));
  });

  test('발사각보다 가파른 오르막은 착지 시간이 0이다', () {
    expect(
      ProjectileMotion.flightS(speed: 20, angleDeg: 30, slopeDeg: 40),
      0,
    );
  });

  testWidgets('처음에는 설정만 보이고 예측하기·던지기가 있다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProjectileLabScreen()));
    await tester.pump();
    expect(find.text('실험 · 포물선'), findsOneWidget);
    expect(find.text('던지기'), findsOneWidget);
    expect(find.text('예측하기'), findsOneWidget);
    expect(find.text('설정'), findsOneWidget);
    expect(find.textContaining('지평선 경사'), findsWidgets);
    expect(find.text('수평속력  vx-t'), findsNothing);
  });
}
