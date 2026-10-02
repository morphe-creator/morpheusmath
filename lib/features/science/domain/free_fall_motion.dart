import 'dart:math' as math;

/// 자유낙하·수평 던지기. g=10. 연직 아래가 +.
///
/// 공기 없으면 a=(0,g) 이라 질량이 도착 시간에 안 들어간다.
/// 공기 있으면 선형 항력 F_d=-c v, a=(0,g)-(c/m)v.
/// 종단속력 v_term = m g / c (연직).
class FreeFallMotion {
  const FreeFallMotion._();

  static const double g = 10;
  static const double minHeightM = 4;
  static const double maxHeightM = 20;
  static const double defaultHeightM = 10;
  static const double minMassKg = 1;
  static const double maxMassKg = 6;
  static const double defaultEunMassKg = 2;
  static const double defaultHeukMassKg = 5;
  static const double minV0x = 0;
  static const double maxV0x = 12;
  static const double defaultEunV0x = 4;
  static const double defaultHeukV0x = 4;
  static const double minV0y = 0;
  static const double maxV0y = 8;
  static const double defaultEunV0y = 0;
  static const double defaultHeukV0y = 0;

  /// 은설 이륙점 x=0, 흑설 이륙점 x=gapM. 은설 +x, 흑설 −x.
  static const double gapM = 8;
  static const double ballRadiusM = 0.22;

  static const double minHeukV0x = minV0x;
  static const double maxHeukV0x = maxV0x;
  static const double minEunV0y = minV0y;
  static const double maxEunV0y = maxV0y;

  /// 벽시계 = 시뮬 시간 × 이 값. 1–2초 낙하가 3–6초로 보인다.
  static const double visualScale = 3;

  /// 착지 후 슬로우 다시보기: 시각 배속의 0.35배 (더 느림).
  static const double slowReplayOfVisual = 0.35;

  static const double dragMild = 0.8;
  static const double dragStrong = 2.2;

  /// 같은 도착으로 볼 허용 (s).
  static const double sameTimeEps = 0.04;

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

  /// y = v0 t + ½ g t² = h.
  static double vacuumTime({
    required double heightM,
    double v0y = 0,
  }) {
    final h = heightM.clamp(minHeightM, maxHeightM);
    final disc = v0y * v0y + 2 * g * h;
    return (-v0y + math.sqrt(disc)) / g;
  }

  static double terminalSpeed({
    required double massKg,
    required double dragC,
  }) {
    if (dragC <= 1e-9) return double.infinity;
    return massKg * g / dragC;
  }
}

class FreeFallBodyState {
  const FreeFallBodyState({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.landed,
    this.landTime,
  });

  final double x;
  final double y;
  final double vx;
  final double vy;
  final bool landed;
  final double? landTime;

  FreeFallBodyState copyWith({
    double? x,
    double? y,
    double? vx,
    double? vy,
    bool? landed,
    double? landTime,
    bool clearLandTime = false,
  }) {
    return FreeFallBodyState(
      x: x ?? this.x,
      y: y ?? this.y,
      vx: vx ?? this.vx,
      vy: vy ?? this.vy,
      landed: landed ?? this.landed,
      landTime: clearLandTime ? null : (landTime ?? this.landTime),
    );
  }
}

class FreeFallSample {
  const FreeFallSample({
    required this.t,
    required this.eunVx,
    required this.eunVy,
    required this.heukVx,
    required this.heukVy,
    required this.eunX,
    required this.eunY,
    required this.heukX,
    required this.heukY,
  });

  final double t;
  final double eunVx;
  final double eunVy;
  final double heukVx;
  final double heukVy;
  final double eunX;
  final double eunY;
  final double heukX;
  final double heukY;

  static FreeFallSample lerp(FreeFallSample a, FreeFallSample b, double u) {
    double mix(double x, double y) => x + (y - x) * u;
    return FreeFallSample(
      t: mix(a.t, b.t),
      eunVx: mix(a.eunVx, b.eunVx),
      eunVy: mix(a.eunVy, b.eunVy),
      heukVx: mix(a.heukVx, b.heukVx),
      heukVy: mix(a.heukVy, b.heukVy),
      eunX: mix(a.eunX, b.eunX),
      eunY: mix(a.eunY, b.eunY),
      heukX: mix(a.heukX, b.heukX),
      heukY: mix(a.heukY, b.heukY),
    );
  }
}

/// 한 번의 낙하 조건과 궤적.
class FreeFallRun {
  FreeFallRun({
    this.heightM = FreeFallMotion.defaultHeightM,
    this.eunMassKg = FreeFallMotion.defaultEunMassKg,
    this.heukMassKg = FreeFallMotion.defaultHeukMassKg,
    this.eunV0x = FreeFallMotion.defaultEunV0x,
    this.heukV0x = FreeFallMotion.defaultHeukV0x,
    this.eunV0y = FreeFallMotion.defaultEunV0y,
    this.heukV0y = FreeFallMotion.defaultHeukV0y,
    this.airOn = false,
    this.strongDrag = false,
  });

  double heightM;
  double eunMassKg;
  double heukMassKg;
  double eunV0x;
  double heukV0x;
  double eunV0y;
  double heukV0y;
  bool airOn;
  bool strongDrag;

  double t = 0;
  int collideCount = 0;
  double? collideT;
  double? collideX;
  double? collideY;
  FreeFallBodyState eun = const FreeFallBodyState(
    x: 0,
    y: 0,
    vx: 0,
    vy: 0,
    landed: false,
  );
  FreeFallBodyState heuk = const FreeFallBodyState(
    x: 0,
    y: 0,
    vx: 0,
    vy: 0,
    landed: false,
  );
  final List<FreeFallSample> samples = [];

  double get dragC {
    if (!airOn) return 0;
    return strongDrag ? FreeFallMotion.dragStrong : FreeFallMotion.dragMild;
  }

  bool get bothLanded => eun.landed && heuk.landed;

  bool get timesMatch {
    final a = eun.landTime;
    final b = heuk.landTime;
    if (a == null || b == null) return false;
    return (a - b).abs() <= FreeFallMotion.sameTimeEps;
  }

  double get vacuumEun => FreeFallMotion.vacuumTime(
        heightM: heightM,
        v0y: eunV0y,
      );

  double get vacuumHeuk => FreeFallMotion.vacuumTime(
        heightM: heightM,
        v0y: heukV0y,
      );

  bool get collided => collideCount > 0;

  void resetBodies() {
    t = 0;
    collideCount = 0;
    collideT = null;
    collideX = null;
    collideY = null;
    samples.clear();
    eunV0x = eunV0x.clamp(FreeFallMotion.minV0x, FreeFallMotion.maxV0x);
    heukV0x = heukV0x.clamp(FreeFallMotion.minV0x, FreeFallMotion.maxV0x);
    eunV0y = eunV0y.clamp(FreeFallMotion.minV0y, FreeFallMotion.maxV0y);
    heukV0y = heukV0y.clamp(FreeFallMotion.minV0y, FreeFallMotion.maxV0y);
    eun = FreeFallBodyState(
      x: 0,
      y: 0,
      vx: eunV0x,
      vy: eunV0y,
      landed: false,
    );
    heuk = FreeFallBodyState(
      x: FreeFallMotion.gapM,
      y: 0,
      vx: -heukV0x,
      vy: heukV0y,
      landed: false,
    );
    _pushSample();
  }

  void _pushSample() {
    samples.add(
      FreeFallSample(
        t: t,
        eunVx: eun.vx,
        eunVy: eun.vy,
        heukVx: heuk.vx,
        heukVy: heuk.vy,
        eunX: eun.x,
        eunY: eun.y,
        heukX: heuk.x,
        heukY: heuk.y,
      ),
    );
  }

  FreeFallBodyState _stepBody({
    required FreeFallBodyState body,
    required double massKg,
    required double dt,
  }) {
    if (body.landed) return body;
    final c = dragC;
    final k = massKg <= 0 ? 0.0 : c / massKg;
    final ax = -k * body.vx;
    final ay = FreeFallMotion.g - k * body.vy;
    var vx = body.vx + ax * dt;
    var vy = body.vy + ay * dt;
    var x = body.x + vx * dt;
    var y = body.y + vy * dt;
    if (y >= heightM) {
      final prevY = body.y;
      final dy = y - prevY;
      var frac = 1.0;
      if (dy.abs() > 1e-9) {
        frac = ((heightM - prevY) / dy).clamp(0.0, 1.0);
      }
      return FreeFallBodyState(
        x: body.x + (x - body.x) * frac,
        y: heightM,
        vx: vx,
        vy: vy,
        landed: true,
        landTime: t + dt * frac,
      );
    }
    return FreeFallBodyState(x: x, y: y, vx: vx, vy: vy, landed: false);
  }

  void _collideIfNeeded() {
    if (eun.landed || heuk.landed) return;
    final dx = heuk.x - eun.x;
    final dy = heuk.y - eun.y;
    final dist = math.sqrt(dx * dx + dy * dy);
    final minDist = FreeFallMotion.ballRadiusM * 2;
    if (dist >= minDist || dist < 1e-9) return;
    final nx = dx / dist;
    final ny = dy / dist;
    final relVn = (heuk.vx - eun.vx) * nx + (heuk.vy - eun.vy) * ny;
    if (relVn >= 0) return;
    final m1 = math.max(eunMassKg, 1e-9);
    final m2 = math.max(heukMassKg, 1e-9);
    final un1 = eun.vx * nx + eun.vy * ny;
    final un2 = heuk.vx * nx + heuk.vy * ny;
    final vn1 = (un1 * (m1 - m2) + 2 * m2 * un2) / (m1 + m2);
    final vn2 = (un2 * (m2 - m1) + 2 * m1 * un1) / (m1 + m2);
    eun = eun.copyWith(
      vx: eun.vx + (vn1 - un1) * nx,
      vy: eun.vy + (vn1 - un1) * ny,
    );
    heuk = heuk.copyWith(
      vx: heuk.vx + (vn2 - un2) * nx,
      vy: heuk.vy + (vn2 - un2) * ny,
    );
    final corr = (minDist - dist) / 2 + 1e-4;
    eun = eun.copyWith(x: eun.x - nx * corr, y: (eun.y - ny * corr).clamp(0.0, heightM));
    heuk = heuk.copyWith(
      x: heuk.x + nx * corr,
      y: (heuk.y + ny * corr).clamp(0.0, heightM),
    );
    collideCount += 1;
    collideT ??= t;
    collideX ??= (eun.x + heuk.x) / 2;
    collideY ??= (eun.y + heuk.y) / 2;
  }

  /// [dtSim] 시뮬 초. 서브스텝으로 안정화.
  void step(double dtSim) {
    if (bothLanded || dtSim <= 0) return;
    var remain = dtSim;
    while (remain > 1e-9 && !bothLanded) {
      final dt = math.min(remain, 0.008);
      eun = _stepBody(body: eun, massKg: eunMassKg, dt: dt);
      heuk = _stepBody(body: heuk, massKg: heukMassKg, dt: dt);
      _collideIfNeeded();
      t += dt;
      remain -= dt;
    }
    _pushSample();
    if (samples.length > 480) {
      samples.removeRange(1, samples.length - 400);
    }
  }

  double get recordedT => samples.isEmpty ? 0 : samples.last.t;

  FreeFallSample sampleAt(double time) {
    if (samples.isEmpty) {
      return FreeFallSample(
        t: 0,
        eunVx: eun.vx,
        eunVy: eun.vy,
        heukVx: heuk.vx,
        heukVy: heuk.vy,
        eunX: eun.x,
        eunY: eun.y,
        heukX: heuk.x,
        heukY: heuk.y,
      );
    }
    final t0 = samples.first.t;
    final t1 = samples.last.t;
    final want = time.clamp(t0, t1);
    if (want <= t0) return samples.first;
    if (want >= t1) return samples.last;
    var lo = 0;
    var hi = samples.length - 1;
    while (lo + 1 < hi) {
      final mid = (lo + hi) >> 1;
      if (samples[mid].t <= want) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final a = samples[lo];
    final b = samples[hi];
    final span = b.t - a.t;
    final u = span.abs() < 1e-12 ? 0.0 : ((want - a.t) / span).clamp(0.0, 1.0);
    return FreeFallSample.lerp(a, b, u);
  }

  /// 샘플을 보간해 몸 위치만 맞춘다. 궤적은 다시 시뮬하지 않는다.
  void seek(double time) {
    if (samples.isEmpty) return;
    final eunLand = eun.landTime;
    final heukLand = heuk.landTime;
    final s = sampleAt(time);
    t = s.t;
    eun = FreeFallBodyState(
      x: s.eunX,
      y: s.eunY,
      vx: s.eunVx,
      vy: s.eunVy,
      landed: eunLand != null && s.t + 1e-9 >= eunLand,
      landTime: eunLand,
    );
    heuk = FreeFallBodyState(
      x: s.heukX,
      y: s.heukY,
      vx: s.heukVx,
      vy: s.heukVy,
      landed: heukLand != null && s.t + 1e-9 >= heukLand,
      landTime: heukLand,
    );
  }
}
