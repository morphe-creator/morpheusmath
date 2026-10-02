import 'dart:math' as math;

/// 중1 압력. 같은 힘으로 못을 찌르고, 기체는 입자 충돌.
enum PressureMode { area, gas }

class PressureParticle {
  PressureParticle(this.x, this.y, this.vx, this.vy);
  double x;
  double y;
  double vx;
  double vy;
}

class PressureLabRun {
  PressureLabRun();

  PressureMode mode = PressureMode.area;
  var force = 1.0;
  var n = 1.0;
  var running = false;
  final particles = <PressureParticle>[];
  var hits = 0;
  var hitWindow = 0.0;
  var hitsPerSec = 0;

  static const forceMin = 0.4;
  static const forceMax = 1.8;
  static const nMin = 0.4;
  static const nMax = 2.0;

  /// 교실 단위. 못 끝은 좁다.
  static const nailArea = 0.16;

  double pressureOf(double area) => force / area.clamp(0.08, 2.0);

  double get nailPressure => pressureOf(nailArea);

  /// 나무가 들어가는 깊이. 압력에 비례.
  double dentOf(double pressure) =>
      ((pressure - 0.5) / 8.5).clamp(0.02, 1.0);

  double get nailDent => dentOf(nailPressure);

  int get particleCount => (18 * n).round().clamp(6, 42);

  void start() {
    running = true;
    _spawn();
  }

  void reset() {
    running = false;
    hits = 0;
    hitWindow = 0;
    hitsPerSec = 0;
    _spawn();
  }

  void applyForce(double v) => force = v.clamp(forceMin, forceMax);

  void applyMoles(double v) {
    n = v.clamp(nMin, nMax);
    _spawn();
  }

  void _spawn() {
    final rng = math.Random(5);
    final count = particleCount;
    particles
      ..clear()
      ..addAll([
        for (var i = 0; i < count; i++)
          PressureParticle(
            rng.nextDouble(),
            rng.nextDouble(),
            rng.nextDouble() * 2 - 1,
            rng.nextDouble() * 2 - 1,
          ),
      ]);
  }

  void step(double dt) {
    if (dt <= 0) return;
    dt = dt.clamp(0.0, 0.05);
    if (mode != PressureMode.gas || !running) return;
    var wall = 0;
    final speed = 0.55 + n * 0.15;
    for (final p in particles) {
      p.x += p.vx * speed * dt;
      p.y += p.vy * speed * dt;
      if (p.x < 0) {
        p.x = 0;
        p.vx = p.vx.abs();
        wall++;
      } else if (p.x > 1) {
        p.x = 1;
        p.vx = -p.vx.abs();
        wall++;
      }
      if (p.y < 0) {
        p.y = 0;
        p.vy = p.vy.abs();
        wall++;
      } else if (p.y > 1) {
        p.y = 1;
        p.vy = -p.vy.abs();
        wall++;
      }
    }
    hits += wall;
    hitWindow += dt;
    if (hitWindow >= 1) {
      hitsPerSec = (hits / hitWindow).round();
      hits = 0;
      hitWindow = 0;
    }
  }
}
