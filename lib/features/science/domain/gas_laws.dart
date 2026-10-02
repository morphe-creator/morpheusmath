import 'dart:math' as math;

/// 보일·샤를·아보가드로 모의실험. PV=nRT 식은 화면에 쓰지 않는다.
/// 줄어든 단위: 교실 온도 t=1 → 293 K, 교실 몰수 n=1, 대기압=1.
class GasLaws {
  GasLaws._();

  static const pAtm = 1.0;
  static const tMin = 0.0;
  static const tMax = 1.72;
  static const vMin = 0.08;
  static const vMax = 1.42;
  static const tRoom = 1.0;
  static const vRoom = 1.0;
  static const nMin = 0.35;
  static const nMax = 2.0;
  static const nRoom = 1.0;
  static const kelvinRoom = 293.15;

  /// 예전 `0.55√T` 의 최솟값·최댓값. 화면 속력은 최솟값 ½, 최댓값 2배.
  static const _speedRef = 0.55;
  static final speedMin = _speedRef * math.sqrt(tMin) / 2;
  static final speedMax = _speedRef * math.sqrt(tMax) * 2;

  static double kelvin(double t) => (t * kelvinRoom).clamp(0.0, kelvinRoom * tMax);

  static double celsius(double t) => kelvin(t) - 273.15;

  /// 온도에 따른 입자 속력. 빠르기 ∝ √T. 절대 0도에서는 멈춘다.
  static double particleSpeed(double t) {
    final tt = t.clamp(tMin, tMax);
    if (tt <= 0) return 0;
    final lo = math.sqrt(tMin);
    final hi = math.sqrt(tMax);
    final u = hi <= lo ? 1.0 : ((math.sqrt(tt) - lo) / (hi - lo)).clamp(0.0, 1.0);
    return speedMin + (speedMax - speedMin) * u;
  }

  /// P ∝ nT / V. 대기압은 1.
  static double pressure({
    required double t,
    required double v,
    double n = nRoom,
  }) {
    final tt = t.clamp(tMin, tMax);
    final vv = v.clamp(vMin, vMax);
    final nn = n.clamp(nMin, nMax);
    return nn * tt / vv;
  }

  /// 샤를·아보가드로: 압력이 대기와 같을 때의 칸.
  static double volumeAtAtm(double t, {double n = nRoom}) {
    final tt = t.clamp(tMin, tMax);
    final nn = n.clamp(nMin, nMax);
    return (nn * tt / pAtm).clamp(vMin, vMax);
  }

  /// 벽에 부딪히는 잦기. 밀도 × 빠르기, 빠르기 ∝ √T.
  static double collisionRate({
    required double t,
    required double v,
    double n = nRoom,
  }) {
    final tt = t.clamp(tMin, tMax);
    final vv = v.clamp(vMin, vMax);
    final nn = n.clamp(nMin, nMax);
    if (tt <= 0) return 0;
    return nn * math.sqrt(tt) / vv;
  }

  static int collisionsPerSec({
    required double t,
    required double v,
    double n = nRoom,
  }) {
    return (collisionRate(t: t, v: v, n: n) * 42).round().clamp(0, 240);
  }

  static int collisionsPer5Sec({
    required double t,
    required double v,
    double n = nRoom,
  }) {
    return collisionsPerSec(t: t, v: v, n: n) * 5;
  }

  static int particleCount(double n) {
    return (26 * n.clamp(nMin, nMax)).round().clamp(6, 52);
  }

  static bool nearAtm(double p) => (p - pAtm).abs() < 0.04;

  /// 핀을 빼면 대기에 맞추려는 칸이 용기 한도를 넘는다.
  static bool lidWouldFlyOff(double t, {double n = nRoom}) {
    final tt = t.clamp(tMin, tMax);
    final nn = n.clamp(nMin, nMax);
    return nn * tt / pAtm > vMax + 0.01;
  }

  /// 교실 단위. v=1 이 1 L. 실린더 내부 부피.
  static String formatVolumeL(double v) {
    final vv = v.clamp(vMin, vMax);
    return '${vv.toStringAsFixed(2)} L';
  }
}
