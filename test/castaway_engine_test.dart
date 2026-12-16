import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_engine.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_script.dart';
import 'dart:io';

CastawayMap map() => CastawayMap(
  width: 8,
  height: 6,
  blocked: {for (var y = 0; y < 6; y++) (x: 4, y: y)},
  hotspots: const [
    CastawayHotspot('apple', 'apple', (x: 2.4, y: 2.5)),
    CastawayHotspot('other-bank', 'bag', (x: 5.2, y: 2.5), radius: 2),
  ],
);

void main() {
  test(
    'painted beach keeps water off limits while the route to the glade is open',
    () {
      final sea = (x: 3.25, y: 1.28);
      final bank = (x: 8.3, y: 3.5);
      final creek = (x: CastawayShore.creekX(4), y: 4.0);
      expect(CastawayShore.dry(sea), isFalse);
      expect(CastawayShore.dry(creek), isFalse);
      expect(CastawayShore.dry(bank), isTrue);
      final world = CastawayMap(
        width: 10,
        height: 7,
        blocked: {},
        hotspots: const [],
        ground: CastawayShore.dry,
      );
      final player = CastawayEngine(world, bank);
      for (var i = 0; i < 30; i++) {
        player.advance(1, 0, .05);
      }
      expect(player.position.x, lessThan(CastawayShore.creekX(3.5) - .27));
      expect(player.position.x, greaterThan(8.8));
    },
  );
  test(
    'turning blends the head angle and releasing input keeps final facing',
    () {
      final m = CastawayBeachMotion((x: 1.0, y: 1.0));
      for (var i = 0; i < 12; i++) {
        m.advance((x: 1 + i * .06, y: 1), (x: 1 + (i + 1) * .06, y: 1), .02);
      }
      final east = m.heading;
      expect(east.abs(), lessThan(.08));
      final bird = m.wingPhase;
      m.advance((x: 1.72, y: 1), (x: 1.76, y: .96), .02);
      expect(m.heading, lessThan(east));
      expect(m.heading, greaterThan(-.65));
      expect(m.wingPhase - bird, closeTo(.28, 1e-8));
      for (var i = 0; i < 20; i++) {
        m.advance((x: 1.76, y: .96), (x: 1.76, y: .96), .02);
      }
      expect(m.heading, closeTo(-.785398, .025));
    },
  );
  test(
    'step location and cadence agree at 24, 60 and 120 frames per second',
    () {
      List<CastawayStep> walk(int fps) {
        final m = CastawayBeachMotion((x: 1.5, y: 1.5));
        for (var i = 0; i < fps; i++) {
          m.advance(
            (x: 1.5 + 2.4 * i / fps, y: 1.5),
            (x: 1.5 + 2.4 * (i + 1) / fps, y: 1.5),
            1 / fps,
          );
        }
        return m.steps.toList();
      }

      final baseline = walk(60);
      expect(baseline, hasLength(8));
      for (final fps in [24, 120]) {
        final result = walk(fps);
        expect(result, hasLength(baseline.length), reason: '$fps fps cadence');
        for (var i = 0; i < result.length; i++) {
          expect(result[i].left, baseline[i].left);
          expect(result[i].point.x, closeTo(baseline[i].point.x, 1e-9));
          expect(result[i].point.y, closeTo(baseline[i].point.y, 1e-9));
          expect(result[i].born, closeTo(baseline[i].born, 1e-9));
        }
      }
    },
  );
  test(
    'plant stays fixed through a turn; stop does not translate either foot',
    () {
      const spawn = (x: 1.5, y: 1.5);
      final motion = CastawayBeachMotion(spawn);
      final planted = motion.leftFoot.point;
      motion.advance(spawn, (x: 1.65, y: 1.5), .05);
      expect(motion.leftFoot.point, planted);
      expect(motion.rightFoot.lift, greaterThan(0));
      motion.advance((x: 1.65, y: 1.5), (x: 1.65, y: 1.61), .04);
      expect(motion.leftFoot.point, planted);
      final raised = motion.rightFoot.point;
      motion.advance((x: 1.65, y: 1.61), (x: 1.65, y: 1.61), .02);
      expect(motion.rightFoot.point, raised);
      expect(motion.leftFoot.point, planted);
      expect(motion.rightFoot.lift, greaterThan(0));
      for (var i = 0; i < 8; i++) {
        motion.advance((x: 1.65, y: 1.61), (x: 1.65, y: 1.61), .025);
      }
      expect(motion.rightFoot.lift, 0);
      expect(motion.rightFoot.point, raised);
      expect(motion.steps, isEmpty);
    },
  );

  test(
    'landings respect solid tiles and vertical travel trails the ribbon',
    () {
      const spawn = (x: 2.5, y: 1.5);
      final motion = CastawayBeachMotion(spawn);
      motion.advance(spawn, (x: 2.5, y: 1.65), .05, canPlace: (_) => false);
      motion.advance(
        (x: 2.5, y: 1.65),
        (x: 2.5, y: 1.8),
        .05,
        canPlace: (_) => false,
      );
      expect(motion.steps.single.point.x, 2.5);
      expect(motion.steps.single.point.y, closeTo(1.78, 1e-9));
      expect(motion.ribbonY, lessThan(0));
      final spread = motion.ribbonY.abs();
      motion.advance((x: 2.5, y: 1.8), (x: 2.5, y: 1.8), .01);
      expect(motion.ribbonY.abs(), greaterThan(spread * .8));
    },
  );
  test(
    'scarf momentum and sand tracks use actual path and fade after stopping',
    () {
      final motion = CastawayBeachMotion((x: 2.0, y: 2.5));
      var p = (x: 2.0, y: 2.5);
      for (var i = 0; i < 12; i++) {
        final next = (x: p.x + .15, y: p.y);
        motion.advance(p, next, .05);
        p = next;
      }
      expect(motion.steps.length, greaterThan(3));
      expect(motion.steps.first.left, isNot(motion.steps.skip(1).first.left));
      expect(motion.companion.x, lessThan(p.x - .55));
      final trail = motion.ribbon;
      expect(trail, lessThan(-.5));
      motion.advance(p, p, .02);
      expect(motion.ribbon.abs(), greaterThan(.3));
      final count = motion.steps.length;
      for (var i = 0; i < 15; i++) {
        motion.advance(p, p, .05);
      }
      expect(motion.steps.length, count);
      expect(motion.ribbon.abs(), lessThan(.1));
      for (var i = 0; i < 65; i++) {
        motion.advance(p, p, .05);
      }
      expect(motion.steps, isEmpty);
      motion.advance(p, (x: p.x + 1, y: p.y), .05, reduced: true);
      expect(motion.ribbon, 0);
      expect(motion.steps, isEmpty);
    },
  );

  test('island breeze loops smoothly, varies by tree and stays bounded', () {
    expect(castawayBreeze(0), closeTo(castawayBreeze(1), .00000001));
    expect(
      castawayBreeze(.21),
      isNot(closeTo(castawayBreeze(.21, phase: 1), .01)),
    );
    expect(castawayBreeze(double.nan), 0);
    for (var i = 0; i < 100; i++) {
      expect(castawayBreeze(i / 100).abs(), lessThanOrEqualTo(1));
    }
  });
  test('diagonal pace is normalized; facing and 20fps motion update', () {
    final straight = CastawayEngine(map(), (x: 1.5, y: 1.5));
    final diagonal = CastawayEngine(map(), (x: 1.5, y: 1.5));
    straight.advance(1, 0, 0.05);
    diagonal.advance(1, 1, 0.05);
    final dx = diagonal.position.x - 1.5;
    final dy = diagonal.position.y - 1.5;
    expect(dx * dx + dy * dy, closeTo(0.15 * 0.15, 0.000001));
    expect(straight.position.x, closeTo(1.65, 0.000001));
    expect(diagonal.facing, CastawayFacing.southEast);
    expect(diagonal.frame, 1);
    diagonal.advance(0, 0, 0.05);
    expect(diagonal.frame, 0);
  });

  test('blocked shoreline cannot be crossed or interacted through', () {
    final e = CastawayEngine(map(), (x: 3.6, y: 2.5));
    for (var i = 0; i < 20; i++) {
      e.advance(1, 0, 1.5);
    }
    expect(e.position.x, lessThan(4));
    expect(e.interact(), isNull);
  });

  test(
    'an actual story scene pauses walking and grants once upon completion',
    () {
      final script = CastawayScript.parse(
        File('assets/story/castaway/episode_01.txt').readAsStringSync(),
      );
      final e = CastawayEngine(map(), (x: 2, y: 2.5));
      final scene = e.interact();
      expect(scene, 'apple');
      expect(script[scene!], isNotNull);
      e.advance(0, 1, 0.1);
      expect(e.position, (x: 2.0, y: 2.5));
      e.closeScene(completed: false);
      expect(e.interact(), 'apple');
      e.closeScene(completed: true);
      expect(e.interact(), isNull);
    },
  );
}
