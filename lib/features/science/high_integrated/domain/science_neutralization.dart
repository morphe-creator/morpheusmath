import 'dart:math' as math;

/// Half-N integer units avoid floating point rounding in the particle count.
typedef IonAmounts = ({
  int hydrogen,
  int hydroxide,
  int sodium,
  int chloride,
  int water,
});

IonAmounts neutralize(int acid, int base) {
  if (acid < 0 || base < 0) {
    throw ArgumentError('Particle counts cannot be negative.');
  }
  final pairs = math.min(acid, base);
  return (
    hydrogen: acid - pairs,
    hydroxide: base - pairs,
    sodium: base,
    chloride: acid,
    water: pairs,
  );
}

String formatHalfN(int ticks) => ticks == 0
    ? '0'
    : ticks.isEven
    ? '${ticks ~/ 2}N'
    : '${ticks ~/ 2}.5N';
