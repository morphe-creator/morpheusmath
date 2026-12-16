import 'dart:math' as math;

/// Quasistatic classroom model: horizontal track, negligible friction and
/// coil self-inductance, one resistive load. Values are normalized, not SI.
class InductionEnergyRun {
  InductionEnergyRun({required this.closed, required this.driven});
  final bool closed;
  final bool driven;
  static const startSpeed = .60;
  static const initialK = .5 * startSpeed * startSpeed;
  double position = 0;
  double speed = startSpeed;
  double heat = 0;
  double work = 0;
  double kinetic = initialK;
  double get gradient => .30 + .50 * position;
  double get emf => gradient * speed;
  double get current => closed ? emf : 0; // R=1, magnitude.
  bool get finished => position >= 1;

  void advance(double seconds) {
    while (seconds > 1e-9 && !finished) {
      // Bound each update, including the final observational frame.
      final dt = math.min(math.min(seconds, .012), (1 - position) / speed);
      if (dt <= 1e-9) {
        position = 1;
        break;
      }
      final oldSpeed = speed;
      final oldK = kinetic;
      final g = gradient;
      if (closed && !driven) speed *= math.exp(-g * g * dt);
      kinetic = .5 * speed * speed;
      final produced = !closed
          ? 0.0
          : driven
          ? g * g * speed * speed * dt
          : oldK - kinetic;
      heat += produced;
      if (driven) work += produced;
      position = math.min(1.0, position + oldSpeed * dt);
      seconds -= dt;
    }
  }
}
