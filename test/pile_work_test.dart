import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/pile_work.dart';

void main() {
  group('PileWork', () {
    test('d = mgh / f vacuum', () {
      expect(
        PileWork.driveDepth(massKg: 2, heightM: 4, frictionN: 80),
        1,
      );
      expect(
        PileWork.driveDepth(massKg: 5, heightM: 2, frictionN: 80),
        1.25,
      );
      expect(
        PileWork.hitKe(massKg: 2, heightM: 4),
        80,
      );
      expect(PileWork.hitSpeed(5), 10);
    });

    test('fall conserves PE+KE = mgh then drive W=fd, KE→0', () {
      final r = PileWorkRun(
        eunHeightM: 4,
        heukHeightM: 2,
        eunMassKg: 2,
        heukMassKg: 5,
        eunFrictionN: 80,
        heukFrictionN: 80,
      )..resetBodies();
      expect(r.eunE0, 80);
      expect(r.heukE0, 100);
      expect(r.eunDMax, 1);
      expect(r.heukDMax, 1.25);

      r.startBoth();
      var sawFall = false;
      var sawDrive = false;
      while (!r.bothDone) {
        r.step(0.01);
        if (r.eun.falling || r.heuk.falling) sawFall = true;
        if (r.eun.driving || r.heuk.driving) sawDrive = true;
        if (r.eun.falling) {
          expect(
            r.peOf(r.eun, r.eunMassKg) + r.keOf(r.eun, r.eunMassKg),
            closeTo(r.eunE0, 1.5),
          );
          expect(r.eun.work, 0);
        }
        if (r.eun.driving) {
          expect(r.eun.height, 0);
          expect(
            r.keOf(r.eun, r.eunMassKg) + r.eun.work,
            closeTo(r.eunE0, 2),
          );
        }
        if (r.t > 8) fail('did not finish');
      }
      expect(sawFall, isTrue);
      expect(sawDrive, isTrue);
      expect(r.eun.depth, closeTo(1, 0.02));
      expect(r.heuk.depth, closeTo(1.25, 0.03));
      expect(r.eun.work, closeTo(80, 1.5));
      expect(r.heuk.work, closeTo(100, 2));
      expect(r.eun.speed, closeTo(0, 0.05));
      expect(r.eun.hitKe, closeTo(80, 1e-9));
    });

    test('independent start leaves the other holding', () {
      final r = PileWorkRun()..resetBodies();
      r.startEun();
      while (!r.eun.done) {
        r.step(0.01);
        if (r.t > 8) fail('eun stuck');
      }
      expect(r.heuk.holding, isTrue);
      expect(r.heuk.depth, 0);
      r.startHeuk();
      while (!r.bothDone) {
        r.step(0.01);
        if (r.t > 16) fail('heuk stuck');
      }
      expect(r.heuk.done, isTrue);
      expect(r.heuk.depth, closeTo(r.heukDMax, 0.03));
    });

    test('heavier mass strains at threshold 4', () {
      expect(PileWork.strainMassKg, 4);
      final r = PileWorkRun(eunMassKg: 2, heukMassKg: 5)..resetBodies();
      expect(r.eunHeavy, isFalse);
      expect(r.heukHeavy, isTrue);
    });

    test('최대 높이·무게면 클램프가 파손된다', () {
      expect(
        PileWork.clampBreaks(
          heightM: PileWork.maxHeightM,
          massKg: PileWork.maxMassKg,
        ),
        isTrue,
      );
      expect(
        PileWork.outcomeOf(
          massKg: PileWork.maxMassKg,
          heightM: PileWork.maxHeightM,
          frictionN: 80,
        ),
        PileOutcome.broken,
      );
    });

    test('박힌 깊이가 클램프 구간을 넘으면 말뚝이 빠져 측정 불가', () {
      expect(
        PileWork.pileSlips(massKg: 5, heightM: 6, frictionN: 80),
        isTrue,
      );
      expect(
        PileWork.outcomeOf(massKg: 2, heightM: 4, frictionN: 80),
        PileOutcome.ok,
      );
    });
  });
}
