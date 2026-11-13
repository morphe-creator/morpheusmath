import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/free_fall_motion.dart';

void main() {
  group('FreeFallMotion', () {
    test('vacuum drop h=20, v0=0 → t=2 (g=10)', () {
      expect(FreeFallMotion.vacuumTime(heightM: 20), 2);
    });

    test('mass does not enter vacuum time', () {
      final a = FreeFallRun(
        heightM: 10,
        eunMassKg: 1,
        heukMassKg: 6,
        eunV0y: 0,
        airOn: false,
      )..resetBodies();
      while (!a.bothLanded) {
        a.step(0.01);
        if (a.t > 5) fail('did not land');
      }
      expect(a.timesMatch, isTrue);
      expect(a.eun.landTime!, closeTo(a.vacuumEun, 0.05));
      expect(a.heuk.landTime!, closeTo(a.vacuumHeuk, 0.05));
    });

    test('air delays landing vs vacuum', () {
      final vac = FreeFallRun(heightM: 12, airOn: false)..resetBodies();
      final air = FreeFallRun(heightM: 12, airOn: true, strongDrag: true)
        ..resetBodies();
      while (!vac.bothLanded) {
        vac.step(0.01);
      }
      while (!air.bothLanded) {
        air.step(0.01);
        if (air.t > 8) fail('air did not land');
      }
      expect(air.eun.landTime!, greaterThan(vac.eun.landTime! + 0.02));
    });

    test('heuk vx stays constant without air if they miss', () {
      final r = FreeFallRun(
        heightM: 8,
        eunV0x: 0,
        heukV0x: 6,
        airOn: false,
      )..resetBodies();
      while (!r.heuk.landed) {
        r.step(0.01);
      }
      expect(r.heuk.vx, closeTo(-6, 0.05));
      expect(r.collided, isFalse);
    });

    test('sampleAt interpolates and seek restores bodies without resim', () {
      final r = FreeFallRun(
        heightM: 10,
        eunV0x: 0,
        heukV0x: 6,
        eunV0y: 0,
        airOn: false,
      )..resetBodies();
      while (!r.bothLanded) {
        r.step(0.01);
      }
      final end = r.recordedT;
      final mid = end * 0.5;
      final s = r.sampleAt(mid);
      expect(s.t, closeTo(mid, 0.02));
      expect(s.heukX, lessThan(FreeFallMotion.gapM));
      expect(s.eunY, greaterThan(0));
      expect(s.eunY, lessThan(10));
      final landTimes = (r.eun.landTime, r.heuk.landTime);
      r.seek(0);
      expect(r.t, closeTo(0, 1e-9));
      expect(r.eun.y, closeTo(0, 0.05));
      expect(r.heuk.x, closeTo(FreeFallMotion.gapM, 0.05));
      expect(r.eun.landed, isFalse);
      expect(r.eun.landTime, landTimes.$1);
      expect(r.samples.length, greaterThan(2));
      r.seek(mid);
      expect(r.t, closeTo(mid, 0.02));
      expect(r.heuk.x, closeTo(s.heukX, 0.05));
      expect(r.eun.y, closeTo(s.eunY, 0.05));
      r.seek(end);
      expect(r.eun.landed, isTrue);
      expect(r.heuk.landed, isTrue);
    });

    test('opposing throws collide and swap vx when masses equal', () {
      final r = FreeFallRun(
        heightM: 20,
        eunMassKg: 3,
        heukMassKg: 3,
        eunV0x: 4,
        heukV0x: 4,
        eunV0y: 0,
        heukV0y: 0,
        airOn: false,
      )..resetBodies();
      while (!r.bothLanded) {
        r.step(0.005);
        if (r.t > 8) fail('did not land');
      }
      expect(r.collided, isTrue);
      expect(r.eun.vx, closeTo(-4, 0.45));
      expect(r.heuk.vx, closeTo(4, 0.45));
    });

    test('straight drops from both boards do not collide', () {
      final r = FreeFallRun(
        heightM: 10,
        eunV0x: 0,
        heukV0x: 0,
        airOn: false,
      )..resetBodies();
      while (!r.bothLanded) {
        r.step(0.01);
      }
      expect(r.collided, isFalse);
      expect(r.timesMatch, isTrue);
    });
  });
}
