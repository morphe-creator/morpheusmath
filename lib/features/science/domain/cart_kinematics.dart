/// 1차원 등가속 운동 (초기속도 v0 포함).
///
/// a = max(0, (F − f) / m),  v = v0 + a·t,  x = v0·t + ½·a·t²
/// a = 0 이고 v0 > 0 이면 등속 — 가로수는 일정한 박자로 스친다.
class CartKinematics {
  const CartKinematics._();

  static const double defaultForceN = 6;
  static const double defaultMassKg = 2;
  static const double defaultFrictionN = 0;
  static const double defaultInitialVelocity = 2;
  static const double defaultDurationS = 5;
  static const double minDurationS = 5;
  static const double maxDurationS = 10;
  static const double minForceN = 0;
  static const double maxForceN = 12;
  static const double minFrictionN = 0;
  static const double treeSpacingM = 4;

  /// 마찰은 미는 힘보다 클 수 없다. f ≤ F.
  static double clampFriction({
    required double forceN,
    required double frictionN,
  }) {
    final cap = forceN < minFrictionN ? minFrictionN : forceN;
    if (frictionN < minFrictionN) return minFrictionN;
    if (frictionN > cap) return cap;
    return frictionN;
  }

  /// 알짜힘이 0 이하면 가속도는 0.
  /// 정지(v0 = 0)면 계속 정지, 이미 달리고 있으면(v0 > 0) 등속.
  static double acceleration({
    required double forceN,
    required double massKg,
    required double frictionN,
  }) {
    if (massKg <= 0) {
      throw ArgumentError.value(massKg, 'massKg', '질량은 0보다 커야 합니다.');
    }
    final net = forceN - frictionN;
    if (net <= 0) return 0;
    return net / massKg;
  }

  static double velocity({
    required double acceleration,
    required double timeS,
    double initialVelocity = 0,
  }) =>
      initialVelocity + acceleration * timeS;

  static double position({
    required double acceleration,
    required double timeS,
    double initialVelocity = 0,
  }) =>
      initialVelocity * timeS + 0.5 * acceleration * timeS * timeS;

  /// 평균속력 v_avg = x/t. t=0 이면 v0.
  static double averageSpeed({
    required double positionM,
    required double timeS,
    double initialVelocity = 0,
  }) {
    if (timeS <= 0) return initialVelocity;
    return positionM / timeS;
  }

  /// UI용 깨끗한 숫자 (정수면 정수, 아니면 불필요한 0 제거).
  static String formatNumber(double value, {int maxDecimals = 2}) {
    if (value.isNaN || value.isInfinite) return '—';
    final rounded = value.roundToDouble();
    if ((value - rounded).abs() < 1e-9) {
      return rounded.toInt().toString();
    }
    var s = value.toStringAsFixed(maxDecimals);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    }
    return s;
  }
}
