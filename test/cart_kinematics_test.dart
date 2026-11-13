import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/cart_concept_pages.dart';
import 'package:morpheusmath/features/science/data/cart_practice_items.dart';
import 'package:morpheusmath/features/science/domain/cart_kinematics.dart';

void main() {
  group('CartKinematics', () {
    test('a = (6-0)/2 == 3', () {
      expect(
        CartKinematics.acceleration(forceN: 6, massKg: 2, frictionN: 0),
        3,
      );
    });

    test('x(t=2) = 6 when a=3', () {
      expect(CartKinematics.position(acceleration: 3, timeS: 2), 6);
    });

    test('v(t=2) = 6 when a=3', () {
      expect(CartKinematics.velocity(acceleration: 3, timeS: 2), 6);
    });

    test('f >= F → a = 0', () {
      expect(
        CartKinematics.acceleration(forceN: 6, massKg: 2, frictionN: 6),
        0,
      );
      expect(
        CartKinematics.acceleration(forceN: 4, massKg: 2, frictionN: 5),
        0,
      );
    });

    test('clampFriction never exceeds force', () {
      expect(CartKinematics.clampFriction(forceN: 4, frictionN: 6), 4);
      expect(CartKinematics.clampFriction(forceN: 0, frictionN: 3), 0);
      expect(CartKinematics.clampFriction(forceN: 8, frictionN: 3), 3);
      expect(CartKinematics.clampFriction(forceN: 5, frictionN: -1), 0);
    });

    test('defaults match F=6, m=2, f=0', () {
      expect(
        CartKinematics.acceleration(
          forceN: CartKinematics.defaultForceN,
          massKg: CartKinematics.defaultMassKg,
          frictionN: CartKinematics.defaultFrictionN,
        ),
        3,
      );
    });

    test('v0=2, a=0 → v=2, x(t=5)=10', () {
      expect(
        CartKinematics.velocity(acceleration: 0, timeS: 5, initialVelocity: 2),
        2,
      );
      expect(
        CartKinematics.position(acceleration: 0, timeS: 5, initialVelocity: 2),
        10,
      );
    });

    test('v0=2, a=3, t=2 → v=8, x=10', () {
      expect(
        CartKinematics.velocity(acceleration: 3, timeS: 2, initialVelocity: 2),
        8,
      );
      expect(
        CartKinematics.position(acceleration: 3, timeS: 2, initialVelocity: 2),
        10,
      );
    });

    test('new defaults v0=2, duration=5', () {
      expect(CartKinematics.defaultInitialVelocity, 2);
      expect(CartKinematics.defaultDurationS, 5);
      expect(CartKinematics.minDurationS, 5);
      expect(CartKinematics.maxDurationS, 10);
    });

    test('averageSpeed is x/t, or v0 when t=0', () {
      expect(
        CartKinematics.averageSpeed(
          positionM: 10,
          timeS: 5,
          initialVelocity: 2,
        ),
        2,
      );
      expect(
        CartKinematics.averageSpeed(
          positionM: 10,
          timeS: 0,
          initialVelocity: 2,
        ),
        2,
      );
    });

    test('formatNumber uses no caret', () {
      expect(CartKinematics.formatNumber(3), '3');
      expect(CartKinematics.formatNumber(2.5), '2.5');
    });
  });

  group('concept and practice copy', () {
    test('at least eight dual pages and no caret in UI strings', () {
      final pages = CartConceptPages.pages(
        forceN: 6,
        massKg: 2,
        frictionN: 0,
        acceleration: 3,
        initialVelocity: 2,
      );
      expect(pages.length, greaterThanOrEqualTo(8));
      for (final page in pages) {
        expect(page.points.contains('^'), isFalse, reason: page.title);
        expect(page.story.contains('^'), isFalse, reason: page.title);
        expect(page.title.contains('^'), isFalse, reason: page.title);
      }
    });

    test('predict items with valid answers', () {
      expect(CartPracticeItems.all.length, greaterThanOrEqualTo(3));
      for (final item in CartPracticeItems.all) {
        expect(item.choices.length, greaterThanOrEqualTo(3));
        expect(item.correctIndex, inInclusiveRange(0, item.choices.length - 1));
        expect(item.why.contains('^'), isFalse);
        expect(item.question.contains('^'), isFalse);
      }
    });
  });
}
