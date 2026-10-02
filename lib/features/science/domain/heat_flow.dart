import 'dart:math' as math;

/// 중1 열 실험. 식 Q=cmΔT 는 화면에 쓰지 않는다.
enum HeatLabMode { paths, expand }

enum HeatPath { conduction, convection, radiation }

enum HeatExpandKind { bimetal, rail, cups }

enum HeatCastMood { cool, mild, hot, faint }

class HeatParticle {
  HeatParticle(this.x, this.y, this.vx, this.vy, [this.t = 0.08]);
  double x;
  double y;
  double vx;
  double vy;

  /// 공기 알갱이 온도. 0=찬 교실, 1=뜨거움.
  double t;
}

class HeatLabRun {
  HeatLabRun({this.mode = HeatLabMode.paths});

  HeatLabMode mode;
  HeatPath path = HeatPath.conduction;
  HeatExpandKind expandKind = HeatExpandKind.bimetal;
  var heating = false;

  /// 막대 칸. 0=찬 교실, 1=뜨거운 끝.
  final metal = List<double>.filled(18, 0.08);
  final wood = List<double>.filled(18, 0.08);

  final fluid = <HeatParticle>[];
  var potWarm = 0.08;

  /// 대류 열원(아래 불꽃) 세기. 0.25=약함, 1=강함.
  var heaterPower = 0.7;

  var lamp = 0.0;
  var faceT = 0.08;
  var vacuum = true;
  var rayPhase = 0.0;
  var flamePhase = 0.0;

  /// 태양복사. 교실 단위 W/m². 가열 시작 때 이 값으로 들어온다.
  var solarWm2 = solarStart;

  /// 북극 → 적도 → 남극. 햇빛이 적도에 모인다.
  final earthBand = List<double>.filled(9, 0.08);

  var bimetalT = 0.08;
  var railT = 0.08;
  var waterT = 0.08;
  var oilT = 0.08;

  static const metalK = 0.55;
  static const woodK = 0.055;
  static const copperAlpha = 1.0;
  static const ironAlpha = 0.58;

  static const probeIndex = [0, 4, 8, 12, 16];
  static const probeCm = [0, 10, 20, 30, 40];
  static const fluidCount = 150;
  /// 방 좌표. y=0 위, y=1 아래. 열원은 아래 불꽃이지 붉은 원이 아니다.
  static const flameX = 0.50;
  static const flameY = 0.70;
  static const ambientT = 0.08;
  static const heaterPowerMin = 0.25;
  static const heaterPowerMax = 1.0;
  static const solarMin = 100.0;
  static const solarMax = 1600.0;
  static const solarStart = 100.0;
  static const solarRoom = 1360.0;
  static const albedo = 0.30;
  static const emitK = 780.0;

  static int celsiusOf(double t) => (20 + 80 * t.clamp(0.0, 1.0)).round();

  static HeatCastMood moodOfCelsius(int celsius) {
    if (celsius >= 60) return HeatCastMood.faint;
    if (celsius >= 40) return HeatCastMood.hot;
    if (celsius >= 25) return HeatCastMood.mild;
    return HeatCastMood.cool;
  }

  HeatCastMood get equatorMood => moodOfCelsius(celsiusOf(equatorT));
  HeatCastMood get northPoleMood => moodOfCelsius(celsiusOf(earthBand.first));
  HeatCastMood get southPoleMood => moodOfCelsius(celsiusOf(earthBand.last));
  /// 중위도 band (북반구 쪽 index 2).
  double get midLatitudeT => earthBand[2];
  HeatCastMood get midLatitudeMood => moodOfCelsius(celsiusOf(midLatitudeT));
  /// 고위도 = 극 평균.
  double get highLatitudeT => poleT;
  HeatCastMood get highLatitudeMood => moodOfCelsius(celsiusOf(highLatitudeT));

  /// 불꽃 세기 → 열원 ℃. 약 80–220℃.
  static int heaterCelsiusOf(double power) =>
      (80 + 140 * power.clamp(heaterPowerMin, heaterPowerMax)).round();

  int get heaterCelsius => heaterCelsiusOf(heaterPower);

  void applyHeaterPower(double v) {
    heaterPower = v.clamp(heaterPowerMin, heaterPowerMax);
  }

  /// 불꽃에서 거리로 감쇄한 목표 온도. 가까운 곳이 뜨겁고, 멀면 교실 온도.
  double convectionFieldAt(double x, double y) {
    final dx = x - flameX;
    final dy = y - flameY;
    final near = math.exp(-(dx * dx + dy * dy) / (2 * 0.13 * 0.13));
    return (ambientT + heaterPower * near).clamp(0.0, 1.0);
  }

  double get equatorT => earthBand[4];
  double get poleT => (earthBand.first + earthBand.last) / 2;

  double get meanEarthT {
    var s = 0.0;
    for (final t in earthBand) {
      s += t;
    }
    return s / earthBand.length;
  }

  /// 위도대 i 의 일사 비율. 적도=1, 극≈0.16.
  double insolationOf(int i) {
    final mid = (earthBand.length - 1) / 2;
    final lat = ((i - mid) / mid).abs() * math.pi / 2;
    return (0.16 + 0.84 * math.cos(lat)).clamp(0.16, 1.0);
  }

  /// 그 위도대가 받는 태양복사. W/m².
  double solarAbsorbedOf(int i) {
    return solarWm2 * insolationOf(i) * 0.25 * (1 - albedo);
  }

  /// 그 위도대가 내보내는 지구복사. W/m².
  double earthEmittedOf(int i) {
    final t = earthBand[i].clamp(0.02, 1.0);
    return emitK * t * t;
  }

  double get solarInWm2 => heating ? solarWm2 : 0;

  double get meanSolarAbsorbedWm2 {
    var s = 0.0;
    for (var i = 0; i < earthBand.length; i++) {
      s += solarAbsorbedOf(i);
    }
    return s / earthBand.length;
  }

  double get meanEarthEmittedWm2 {
    var s = 0.0;
    for (var i = 0; i < earthBand.length; i++) {
      s += earthEmittedOf(i);
    }
    return s / earthBand.length;
  }

  bool get radiationBalanced {
    if (!heating) return false;
    final a = meanSolarAbsorbedWm2;
    final e = meanEarthEmittedWm2;
    if (a < 8) return false;
    return (a - e).abs() / a < 0.08;
  }

  void applySolar(double v) {
    solarWm2 = v.clamp(solarMin, solarMax);
  }

  void spawnFluid() {
    final rng = math.Random(4);
    fluid
      ..clear()
      ..addAll([
        for (var i = 0; i < fluidCount; i++)
          HeatParticle(
            rng.nextDouble(),
            rng.nextDouble(),
            0,
            0,
            ambientT,
          ),
      ]);
  }

  void start() {
    heating = true;
    if (fluid.isEmpty) spawnFluid();
  }

  void reset() {
    heating = false;
    for (var i = 0; i < metal.length; i++) {
      metal[i] = 0.08;
      wood[i] = 0.08;
    }
    potWarm = ambientT;
    lamp = 0;
    faceT = 0.08;
    rayPhase = 0;
    flamePhase = 0;
    for (var i = 0; i < earthBand.length; i++) {
      earthBand[i] = 0.08;
    }
    bimetalT = 0.08;
    railT = 0.08;
    waterT = 0.08;
    oilT = 0.08;
    spawnFluid();
  }

  /// 잘 늘어나는 구리가 위. 더우면 아래(철) 쪽으로 휜다. 0=곧음, 1=많이 휨.
  double get bimetalBend {
    return ((copperAlpha - ironAlpha) * (bimetalT - 0.08) * 1.8).clamp(0.0, 1.0);
  }

  /// 철길 틈. 더우면 줄어든다.
  double get railGap => (0.22 - (railT - 0.08) * 0.18).clamp(0.02, 0.22);

  void step(double dt) {
    if (dt <= 0) return;
    dt = dt.clamp(0.0, 0.05);
    final flickerFlame = mode == HeatLabMode.expand ||
        (mode == HeatLabMode.paths && path == HeatPath.convection);
    if (flickerFlame) {
      flamePhase = (flamePhase + dt * (heating ? 10 : 2.2)) % 4.0;
    }
    if (!heating) {
      _cool(dt);
      if (mode == HeatLabMode.paths && path == HeatPath.convection) {
        _moveFluid(dt, heat: false);
      }
      return;
    }

    switch (mode) {
      case HeatLabMode.paths:
        _stepPaths(dt);
      case HeatLabMode.expand:
        _stepExpand(dt);
    }
  }

  void _stepPaths(double dt) {
    switch (path) {
      case HeatPath.conduction:
        _stepConduction(dt);
      case HeatPath.convection:
        _stepConvection(dt);
      case HeatPath.radiation:
        _stepRadiation(dt);
    }
  }

  void _stepConduction(double dt) {
    metal[0] = (metal[0] + dt * 1.6).clamp(0.0, 1.0);
    wood[0] = (wood[0] + dt * 1.6).clamp(0.0, 1.0);
    _diffuse(metal, metalK, dt);
    _diffuse(wood, woodK, dt);
  }

  void _stepConvection(double dt) {
    potWarm = convectionFieldAt(flameX, flameY);
    _moveFluid(dt, heat: true);
  }

  void _stepRadiation(double dt) {
    lamp = (lamp + (solarWm2 / solarRoom - lamp) * dt * 3.2).clamp(0.0, 1.6);
    rayPhase = (rayPhase + dt * 0.55) % 1.0;
    var meanT = 0.0;
    for (var i = 0; i < earthBand.length; i++) {
      final absorbed = solarAbsorbedOf(i);
      final emitted = earthEmittedOf(i);
      final next = (earthBand[i] + dt * 0.00035 * (absorbed - emitted))
          .clamp(0.02, 1.0);
      earthBand[i] = next;
      meanT += next;
    }
    meanT /= earthBand.length;
    faceT = meanT;
  }

  void _stepExpand(double dt) {
    switch (expandKind) {
      case HeatExpandKind.bimetal:
        bimetalT = (bimetalT + dt * 0.32).clamp(0.0, 1.0);
      case HeatExpandKind.rail:
        railT = (railT + dt * 0.28).clamp(0.0, 1.0);
      case HeatExpandKind.cups:
        waterT = (waterT + dt * 0.12).clamp(0.0, 1.0);
        oilT = (oilT + dt * 0.34).clamp(0.0, 1.0);
    }
  }

  void _cool(double dt) {
    for (var i = 0; i < metal.length; i++) {
      metal[i] += (0.08 - metal[i]) * dt * 0.25;
      wood[i] += (0.08 - wood[i]) * dt * 0.25;
    }
    potWarm += (0.08 - potWarm) * dt * 0.2;
    faceT += (0.08 - faceT) * dt * 0.2;
    lamp += (0 - lamp) * dt * 0.8;
    for (var i = 0; i < earthBand.length; i++) {
      earthBand[i] += (0.08 - earthBand[i]) * dt * 0.18;
    }
    bimetalT += (0.08 - bimetalT) * dt * 0.2;
    railT += (0.08 - railT) * dt * 0.2;
    waterT += (0.08 - waterT) * dt * 0.15;
    oilT += (0.08 - oilT) * dt * 0.15;
  }

  void _diffuse(List<double> rod, double k, double dt) {
    final next = List<double>.from(rod);
    for (var i = 1; i < rod.length; i++) {
      final flow = (rod[i - 1] - rod[i]) * k * dt * 8;
      next[i] = (rod[i] + flow).clamp(0.0, 1.0);
    }
    for (var i = 0; i < rod.length; i++) {
      rod[i] = next[i];
    }
  }

  void _moveFluid(double dt, {required bool heat}) {
    if (fluid.isEmpty) spawnFluid();
    final jitter = math.Random(7);
    for (final p in fluid) {
      if (heat) {
        final target = convectionFieldAt(p.x, p.y);
        p.t += (target - p.t) * dt * 3.4;
        if (p.y < 0.20) {
          p.t += (ambientT - p.t) * dt * 2.2;
        }
        final buoy = p.t - ambientT;
        p.vy -= buoy * 3.6 * dt;
        p.vy += 0.20 * dt;
        final cx = p.x < flameX ? 0.30 : 0.70;
        final rx = p.x - cx;
        final ry = p.y - 0.50;
        if (p.x >= flameX) {
          p.vx += -ry * 2.2 * dt;
          p.vy += rx * 1.5 * dt;
        } else {
          p.vx += ry * 2.2 * dt;
          p.vy += -rx * 1.5 * dt;
        }
        p.vx += (flameX - p.x) * 0.28 * dt;
        if (p.x < 0.18) p.vx += 1.6 * dt;
        if (p.x > 0.82) p.vx -= 1.6 * dt;
      } else {
        p.t += (ambientT - p.t) * dt * 0.5;
        p.vy += 0.18 * dt;
      }
      p.vx += (jitter.nextDouble() - 0.5) * 0.28 * dt;
      p.vx *= 0.965;
      p.vy *= 0.965;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      if (p.x < 0.08) {
        p.x = 0.10;
        p.vx = 0.22;
      } else if (p.x > 0.92) {
        p.x = 0.90;
        p.vx = -0.22;
      }
      if (p.y < 0.07) {
        p.y = 0.07;
        p.vy = p.vy.abs() * 0.28;
        p.t += (ambientT - p.t) * 0.4;
        p.vx += (p.x < flameX ? -0.18 : 0.18);
      } else if (p.y > 0.93) {
        p.y = 0.93;
        p.vy = -p.vy.abs() * 0.18;
        p.vx += (flameX - p.x) * 0.4;
      }
    }
  }
}
