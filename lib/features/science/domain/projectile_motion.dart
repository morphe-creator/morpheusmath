import 'dart:math' as math;

/// 포물선 던지기. g=10. 각 30·45·60°, 속력 5 m/s 칸으로 50 m/s.
class ProjectileMotion {
  ProjectileMotion._();

  static const g = 10.0;
  static const anglesDeg = [30, 45, 60];
  static const speedMin = 5.0;
  static const speedMax = 50.0;
  static const speedStep = 5.0;
  static const slopeMin = -20;
  static const slopeMax = 20;
  static const slopeStep = 5;

  static double rad(int deg) => deg * math.pi / 180;

  static double snapSpeed(double speed) {
    final n = (speed / speedStep).round() * speedStep;
    return n.clamp(speedMin, speedMax);
  }

  static int snapSlope(int slopeDeg) {
    final n = ((slopeDeg / slopeStep).round() * slopeStep);
    return n.clamp(slopeMin, slopeMax);
  }

  static double vx0({required double speed, required int angleDeg}) {
    return speed * math.cos(rad(angleDeg));
  }

  static double vy0({required double speed, required int angleDeg}) {
    return speed * math.sin(rad(angleDeg));
  }

  static double vxAt({required double speed, required int angleDeg}) {
    return vx0(speed: speed, angleDeg: angleDeg);
  }

  static double vyAt(double t, {required double speed, required int angleDeg}) {
    return vy0(speed: speed, angleDeg: angleDeg) - g * t;
  }

  /// 지면 y = x tanβ. 착지 시각. 오르막이 너무 가파르면 0.
  static double flightS({
    required double speed,
    required int angleDeg,
    int slopeDeg = 0,
  }) {
    final th = rad(angleDeg);
    final b = rad(slopeDeg);
    final num = 2 * speed * (math.sin(th) - math.cos(th) * math.tan(b));
    if (num <= 1e-9) return 0;
    return num / g;
  }

  static double rangeM({
    required double speed,
    required int angleDeg,
    int slopeDeg = 0,
  }) {
    return vx0(speed: speed, angleDeg: angleDeg) *
        flightS(speed: speed, angleDeg: angleDeg, slopeDeg: slopeDeg);
  }

  static double peakT({
    required double speed,
    required int angleDeg,
    int slopeDeg = 0,
  }) {
    final tp = vy0(speed: speed, angleDeg: angleDeg) / g;
    final tf = flightS(speed: speed, angleDeg: angleDeg, slopeDeg: slopeDeg);
    if (tf <= 0) return 0;
    return math.min(tp, tf);
  }

  /// 발사점 기준 최고 높이. 착지가 꼭대기보다 빠르면 착지 y.
  static double peakHM({
    required double speed,
    required int angleDeg,
    int slopeDeg = 0,
  }) {
    final tp = peakT(speed: speed, angleDeg: angleDeg, slopeDeg: slopeDeg);
    return yAt(tp, speed: speed, angleDeg: angleDeg);
  }

  static double xAt(double t, {required double speed, required int angleDeg}) {
    return vx0(speed: speed, angleDeg: angleDeg) * t;
  }

  static double yAt(double t, {required double speed, required int angleDeg}) {
    final vy = vy0(speed: speed, angleDeg: angleDeg);
    return vy * t - 0.5 * g * t * t;
  }

  static double groundYAt(double x, {required int slopeDeg}) {
    return x * math.tan(rad(slopeDeg));
  }

  static double slopeDistance({
    required double speed,
    required int angleDeg,
    int slopeDeg = 0,
  }) {
    final rx = rangeM(speed: speed, angleDeg: angleDeg, slopeDeg: slopeDeg);
    return rx / math.cos(rad(slopeDeg));
  }

  /// 짧은 던지기는 더 느리게, 긴 던지기는 카메라가 따라갈 만큼만.
  static double visualScaleFor(double flight) {
    if (flight <= 0.05) return 4.0;
    return (6.4 / flight).clamp(1.7, 5.2);
  }

  /// 같은 속력에서 가장 먼 조건: 45°·50 m/s.
  static bool isGagShot({
    required double speed,
    required int angleDeg,
    int slopeDeg = 0,
  }) {
    return slopeDeg == 0 &&
        angleDeg == 45 &&
        (speed - speedMax).abs() < 0.01;
  }

  static String format(double v, {int maxDecimals = 1}) {
    if (v.isNaN || v.isInfinite) return '—';
    final r = v.roundToDouble();
    if ((v - r).abs() < 1e-9) return r.toInt().toString();
    var s = v.toStringAsFixed(maxDecimals);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    }
    return s;
  }
}

class ProjectileSample {
  const ProjectileSample({
    required this.t,
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
  });

  final double t;
  final double x;
  final double y;
  final double vx;
  final double vy;
}

enum ProjectilePhase { idle, flying, shatter, returning, surprise }

class ProjectileRun {
  var angleDeg = 45;
  var speed = 20.0;
  var slopeDeg = 0;
  var t = 0.0;
  var x = 0.0;
  var y = 0.0;
  var vx = 0.0;
  var vy = 0.0;
  var landed = false;
  var phase = ProjectilePhase.idle;
  var shatter = 0.0;
  var holdT = 0.0;
  var returnT = 0.0;
  var camX = 0.0;
  var camY = 0.0;
  /// Idle configuring: keep last fit so speed/angle sliders do not zoom or
  /// slide the ground under the standing character. Recomputed on run/reset.
  var fitFrozen = true;
  var fitWM = 22.0;
  var fitHM = 12.0;
  final samples = <ProjectileSample>[];

  double get range => ProjectileMotion.rangeM(
        speed: speed,
        angleDeg: angleDeg,
        slopeDeg: slopeDeg,
      );
  double get peakH => ProjectileMotion.peakHM(
        speed: speed,
        angleDeg: angleDeg,
        slopeDeg: slopeDeg,
      );
  double get flight => ProjectileMotion.flightS(
        speed: speed,
        angleDeg: angleDeg,
        slopeDeg: slopeDeg,
      );
  double get tPeak => ProjectileMotion.peakT(
        speed: speed,
        angleDeg: angleDeg,
        slopeDeg: slopeDeg,
      );
  double get slopeRange => ProjectileMotion.slopeDistance(
        speed: speed,
        angleDeg: angleDeg,
        slopeDeg: slopeDeg,
      );
  double get vxLaunch =>
      ProjectileMotion.vx0(speed: speed, angleDeg: angleDeg);
  double get vyLaunch =>
      ProjectileMotion.vy0(speed: speed, angleDeg: angleDeg);
  bool get gag => ProjectileMotion.isGagShot(
        speed: speed,
        angleDeg: angleDeg,
        slopeDeg: slopeDeg,
      );
  bool get canThrow => flight > 0.05;
  bool get inMotion =>
      phase == ProjectilePhase.flying ||
      phase == ProjectilePhase.shatter ||
      phase == ProjectilePhase.returning;
  bool get showOutcome =>
      landed || phase == ProjectilePhase.surprise;

  /// 유리창은 착지 직전, 높이 약 3 m.
  double get windowX => (range * 0.988).clamp(8.0, range);
  double get windowH => 3.2;

  /// 멀리 가면 공을 따라가는 좁은 창. 유리창 앞에서는 학교를 담는다.
  double get viewWM {
    if (gag &&
        (phase == ProjectilePhase.shatter ||
            phase == ProjectilePhase.returning ||
            x >= windowX - 22)) {
      return 26.0;
    }
    if (fitFrozen && phase == ProjectilePhase.idle) return fitWM;
    return _liveViewWM();
  }

  double _liveViewWM() {
    if (range < 18) return math.max(14.0, range * 1.35);
    return 22.0;
  }

  double get viewHM {
    if (fitFrozen && phase == ProjectilePhase.idle) return fitHM;
    return _liveViewHM();
  }

  double _liveViewHM() {
    final gy = ProjectileMotion.groundYAt(range, slopeDeg: slopeDeg);
    return math.max(8.0, math.max(peakH, -gy) * 1.38 + 2);
  }

  void _captureFit() {
    fitWM = _liveViewWM();
    fitHM = _liveViewHM();
    fitFrozen = true;
  }

  void apply({int? angleDeg, double? speed, int? slopeDeg}) {
    this.angleDeg = angleDeg ?? this.angleDeg;
    this.speed = ProjectileMotion.snapSpeed(speed ?? this.speed);
    this.slopeDeg = ProjectileMotion.snapSlope(slopeDeg ?? this.slopeDeg);
    // Keep frozen fit while idle configuring — do not re-zoom.
    _resetMotion(keepFit: true);
    fitFrozen = true;
  }

  ProjectileSample _sampleAt(double tt, {double? xx, double? yy}) {
    final vxNow = ProjectileMotion.vxAt(speed: speed, angleDeg: angleDeg);
    final vyNow =
        ProjectileMotion.vyAt(tt, speed: speed, angleDeg: angleDeg);
    return ProjectileSample(
      t: tt,
      x: xx ?? ProjectileMotion.xAt(tt, speed: speed, angleDeg: angleDeg),
      y: yy ?? ProjectileMotion.yAt(tt, speed: speed, angleDeg: angleDeg),
      vx: vxNow,
      vy: vyNow,
    );
  }

  void _resetMotion({bool keepFit = false}) {
    t = 0;
    x = 0;
    y = 0;
    vx = ProjectileMotion.vxAt(speed: speed, angleDeg: angleDeg);
    vy = ProjectileMotion.vyAt(0, speed: speed, angleDeg: angleDeg);
    landed = false;
    phase = ProjectilePhase.idle;
    shatter = 0;
    holdT = 0;
    returnT = 0;
    camX = 0;
    camY = 0;
    samples
      ..clear()
      ..add(_sampleAt(0, xx: 0, yy: 0));
    if (!keepFit) _captureFit();
  }

  void reset() {
    _resetMotion(keepFit: false);
  }

  void start() {
    // Recompute fit for this throw, then unlock camera follow for flight/gag.
    _captureFit();
    fitFrozen = false;
    _resetMotion(keepFit: true);
    fitFrozen = false;
    phase = ProjectilePhase.flying;
  }

  void step(double dt) {
    if (dt <= 0) return;
    dt = dt.clamp(0.0, 0.05);
    switch (phase) {
      case ProjectilePhase.idle:
      case ProjectilePhase.surprise:
        return;
      case ProjectilePhase.flying:
        _fly(dt);
      case ProjectilePhase.shatter:
        shatter = (shatter + dt * 1.15).clamp(0.0, 1.0);
        if (shatter >= 1) {
          holdT += dt;
          if (holdT >= 0.65) {
            phase = ProjectilePhase.returning;
            returnT = 0;
          }
        }
      case ProjectilePhase.returning:
        returnT = (returnT + dt * 0.72).clamp(0.0, 1.0);
        camX += (0 - camX) * 0.09;
        camY = 0;
        if (returnT >= 1 && camX.abs() < 1.4) {
          camX = 0;
          camY = 0;
          phase = ProjectilePhase.surprise;
        }
    }
  }

  void _fly(double dt) {
    t += dt;
    if (!canThrow) {
      t = 0;
      landed = true;
      phase = ProjectilePhase.idle;
      return;
    }
    if (gag && x >= windowX && y <= windowH + 1.4 && y >= 0 && t > tPeak) {
      x = windowX;
      y = ProjectileMotion.yAt(t, speed: speed, angleDeg: angleDeg);
      vx = ProjectileMotion.vxAt(speed: speed, angleDeg: angleDeg);
      vy = ProjectileMotion.vyAt(t, speed: speed, angleDeg: angleDeg);
      landed = true;
      samples.add(_sampleAt(t, xx: x, yy: y));
      phase = ProjectilePhase.shatter;
      shatter = 0;
      return;
    }
    if (t >= flight) {
      t = flight;
      x = range;
      y = ProjectileMotion.groundYAt(x, slopeDeg: slopeDeg);
      vx = ProjectileMotion.vxAt(speed: speed, angleDeg: angleDeg);
      vy = ProjectileMotion.vyAt(t, speed: speed, angleDeg: angleDeg);
      landed = true;
      samples.add(_sampleAt(t, xx: x, yy: y));
      if (gag) {
        phase = ProjectilePhase.shatter;
        shatter = 0;
      } else {
        phase = ProjectilePhase.idle;
      }
      return;
    }
    x = ProjectileMotion.xAt(t, speed: speed, angleDeg: angleDeg);
    y = ProjectileMotion.yAt(t, speed: speed, angleDeg: angleDeg);
    vx = ProjectileMotion.vxAt(speed: speed, angleDeg: angleDeg);
    vy = ProjectileMotion.vyAt(t, speed: speed, angleDeg: angleDeg);
    if (samples.isEmpty || t - samples.last.t >= 0.028) {
      samples.add(_sampleAt(t, xx: x, yy: y));
    }
  }

  void followCamera({double? viewWM}) {
    final vw = viewWM ?? this.viewWM;
    if (phase == ProjectilePhase.returning ||
        phase == ProjectilePhase.surprise) {
      return;
    }
    final targetX = phase == ProjectilePhase.shatter ? windowX : x;
    final lookX = targetX - vw * 0.40;
    final shouldFollow = range > vw * 0.82 ||
        phase == ProjectilePhase.flying ||
        phase == ProjectilePhase.shatter;
    final k = phase == ProjectilePhase.shatter ? 0.20 : 0.14;
    // 지평선(y=0)은 화면에 고정. 카메라는 수평으로만 공을 따라간다.
    if (shouldFollow) {
      camX += (lookX - camX) * k;
    } else {
      camX += (0 - camX) * 0.12;
    }
    camY = 0;
    final maxCam = math.max(0.0, math.max(range, windowX) - vw * 0.18);
    camX = camX.clamp(0.0, maxCam);
  }
}
