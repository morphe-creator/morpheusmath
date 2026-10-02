import 'dart:math' as math;

/// 전하·회로·유도. 식은 화면에 쓰지 않는다.
enum ElectricMode { charge, circuit, magnet }

/// 회로 실험의 한 장면. 원인 하나만 만진다.
enum CircuitFocus { path, voltage, resistance }

enum ChargeSign { none, plus, minus }

enum InductionKind { drop, spin }

/// 도선 종류. 비저항이 클수록 같은 길이·면적에서 저항이 크다.
enum WireKind { copper, iron, nichrome }

class CircuitParticle {
  CircuitParticle(this.u);
  double u;
}

class InductionSample {
  const InductionSample({
    required this.t,
    required this.voltage,
    required this.current,
  });

  final double t;
  final double voltage;
  final double current;
}

class RpmAmp {
  const RpmAmp(this.rpm, this.amp);
  final double rpm;
  final double amp;
}

class ElectricLabRun {
  ElectricLabRun({this.mode = ElectricMode.charge});

  ElectricMode mode;
  var running = false;

  ChargeSign _left = ChargeSign.plus;
  ChargeSign _right = ChargeSign.plus;

  /// 화면·테스트에서 부호를 직접 바꾸어도 계산용 전하와 동기화한다.
  ChargeSign get left => _left;
  set left(ChargeSign value) {
    _left = value;
    qLeft = qOf(value);
  }

  ChargeSign get right => _right;
  set right(ChargeSign value) {
    _right = value;
    qRight = qOf(value);
  }

  /// Signed classroom charge. Equal magnitudes allowed (e.g. both +1).
  var qLeft = 1.0;
  var qRight = 1.0;
  var gap = 0.42;

  /// Charges stay fixed until [start] (실험시작) unlocks motion.
  var chargeUnlocked = false;

  /// After opposite charges touch, charge has been shared to equilibrium.
  var chargeContacted = false;

  var closed = false;
  var voltage = 1.0;
  var wireLength = 0.55;
  var wireArea = 0.80;
  var wireKind = WireKind.copper;
  CircuitFocus circuitFocus = CircuitFocus.path;
  final flow = <CircuitParticle>[];

  InductionKind induction = InductionKind.drop;
  var magnetY = 0.10;
  var magnetVy = 0.0;
  var magnetAngle = 0.0;
  var rpm = 240.0;
  var t = 0.0;
  var emf = 0.0;
  var inducedI = 0.0;
  var flux = 0.0;
  final traces = <InductionSample>[];
  final rpmCurve = <RpmAmp>[];

  static const voltMin = 0.35;
  static const voltMax = 1.7;
  static const lengthMin = 0.25;
  static const lengthMax = 1.35;
  static const areaMin = 0.28;
  static const areaMax = 1.15;
  static const rpmMin = 60.0;
  static const rpmMax = 720.0;
  static const coilY = 0.52;
  static const coilW = 0.11;
  static const dropG = 0.22;
  static const loopR = 0.85;
  static const flux0 = 0.42;

  static double qOf(ChargeSign v) => switch (v) {
    ChargeSign.none => 0.0,
    ChargeSign.plus => 1.0,
    ChargeSign.minus => -1.0,
  };

  static ChargeSign signOf(double q) {
    if (q > 0.05) return ChargeSign.plus;
    if (q < -0.05) return ChargeSign.minus;
    return ChargeSign.none;
  }

  double get chargeProduct => qLeft * qRight;

  bool get repel => chargeProduct > 0;
  bool get attract => chargeProduct < 0;

  /// Classroom Coulomb magnitude F = k|q1 q2|/r² (k folded into display units).
  static const kCoulomb = 9.0;
  static const contactGap = 0.13;
  static const idleGap = 0.42;
  static const repelGap = 0.68;
  static const neutralGap = 0.38;

  double get separation => gap.clamp(0.10, 1.0);

  double get coulombForce =>
      kCoulomb * chargeProduct.abs() / (separation * separation);

  String get forceLabel {
    if (qLeft.abs() < 0.05 || qRight.abs() < 0.05) {
      return '거의 없음';
    }
    return '${coulombForce.toStringAsFixed(1)}  (k|q₁q₂|/r²)';
  }

  void setLeftCharge(ChargeSign v) {
    if (chargeUnlocked) return;
    left = v;
    qLeft = qOf(v);
  }

  void setRightCharge(ChargeSign v) {
    if (chargeUnlocked) return;
    right = v;
    qRight = qOf(v);
  }

  /// Rest gap while unlocked, before/after contact model.
  double get ballGap {
    if (!chargeUnlocked) return idleGap;
    if (chargeProduct == 0) return neutralGap;
    if (repel) return repelGap;
    // Attract: close until contact, then after redistribute use new product.
    return contactGap;
  }

  /// 교실 단위 비저항. 구리 < 철 < 니크롬.
  double get resistivity => switch (wireKind) {
    WireKind.copper => 0.32,
    WireKind.iron => 0.90,
    WireKind.nichrome => 1.80,
  };

  String get wireKindKo => switch (wireKind) {
    WireKind.copper => '구리',
    WireKind.iron => '철',
    WireKind.nichrome => '니크롬',
  };

  /// R ∝ ρL/A. 전류 I = V/R.
  double get resistance {
    final a = wireArea.clamp(0.12, 2.0);
    return (resistivity * wireLength / a).clamp(0.12, 4.2);
  }

  double get current {
    if (!closed) return 0;
    return (voltage / resistance).clamp(0.0, 2.8);
  }

  double get brightness => (current / 1.6).clamp(0.0, 1.0);

  String get currentLabel => closed ? '${current.toStringAsFixed(2)} A' : '0 A';

  String get voltageLabel => '${voltage.toStringAsFixed(2)} V';

  String get resistanceLabel => '${resistance.toStringAsFixed(2)} Ω';

  String get bulbFeel {
    if (!closed || current < 0.04) return '꺼짐';
    if (brightness > 0.62) return '밝음';
    if (brightness > 0.28) return '희미';
    return '거의 꺼짐';
  }

  int get flowCount => closed ? (6 + (current * 8).round()).clamp(6, 24) : 8;

  double get omega => rpm * 2 * math.pi / 60;

  /// 회전에서 유도전류 진폭. rpm에 비례.
  double get spinAmp => flux0 * omega / loopR;

  bool get dropDone =>
      induction == InductionKind.drop && magnetY >= 0.96 && magnetVy >= 0;

  void start() {
    running = true;
    if (mode == ElectricMode.charge) {
      // Unlock Coulomb motion. Equal initial charges are allowed.
      chargeUnlocked = true;
      chargeContacted = false;
      return;
    }
    if (mode == ElectricMode.circuit) {
      _spawnFlow();
    }
    if (mode == ElectricMode.magnet) {
      _resetInductionMotion();
      running = true;
    }
  }

  void reset() {
    running = false;
    closed = false;
    gap = idleGap;
    chargeUnlocked = false;
    chargeContacted = false;
    qLeft = qOf(left);
    qRight = qOf(right);
    _spawnFlow();
    _resetInductionMotion();
  }

  void toggleSwitch() {
    if (mode != ElectricMode.circuit) return;
    closed = !closed;
    _spawnFlow();
  }

  void setCircuitFocus(CircuitFocus focus) {
    circuitFocus = focus;
  }

  void applyVoltage(double v) {
    voltage = v.clamp(voltMin, voltMax);
    _spawnFlow();
  }

  void applyLength(double v) {
    wireLength = v.clamp(lengthMin, lengthMax);
    _spawnFlow();
  }

  void applyArea(double v) {
    wireArea = v.clamp(areaMin, areaMax);
    _spawnFlow();
  }

  void applyKind(WireKind kind) {
    wireKind = kind;
    _spawnFlow();
  }

  void setRpm(double value) {
    rpm = value.clamp(rpmMin, rpmMax);
    _stampRpm();
  }

  void _resetInductionMotion() {
    magnetY = 0.10;
    magnetVy = 0;
    magnetAngle = 0;
    t = 0;
    emf = 0;
    inducedI = 0;
    flux = _dropFlux(magnetY);
    traces.clear();
    if (induction == InductionKind.spin) {
      _stampRpm();
    }
  }

  void _spawnFlow() {
    final n = flowCount;
    flow
      ..clear()
      ..addAll([for (var i = 0; i < n; i++) CircuitParticle(i / n)]);
  }

  double _dropFlux(double y) {
    final u = (y - coilY) / coilW;
    return flux0 * math.exp(-u * u);
  }

  void _stampRpm() {
    final amp = spinAmp;
    final i = rpmCurve.indexWhere((p) => (p.rpm - rpm).abs() < 8);
    final point = RpmAmp(rpm, amp);
    if (i >= 0) {
      rpmCurve[i] = point;
    } else {
      rpmCurve.add(point);
      rpmCurve.sort((a, b) => a.rpm.compareTo(b.rpm));
    }
  }

  void step(double dt) {
    if (dt <= 0) return;
    dt = dt.clamp(0.0, 0.05);
    if (mode == ElectricMode.charge) {
      _stepCharge(dt);
      return;
    }
    if (mode == ElectricMode.circuit && closed && current > 0.02) {
      // Slow electrons so the closed path is readable.
      final speed = 0.055 + current * 0.09;
      for (final p in flow) {
        p.u = (p.u + speed * dt) % 1.0;
      }
      return;
    }
    if (mode != ElectricMode.magnet || !running) return;
    if (induction == InductionKind.drop) {
      _stepDrop(dt);
    } else {
      _stepSpin(dt);
    }
  }

  /// Charge model (classroom):
  /// - Before 실험시작, spheres stay at [idleGap] (charges fixed in place).
  /// - Same-sign (including equal) charges: Coulomb repulsion → separate.
  /// - Opposite signs: attract until contact, then redistribute on identical
  ///   conductors: q1' = q2' = (q1+q2)/2 (charge conserved, equilibrium share).
  /// - Force readout uses F = k|q1 q2|/r² with classroom k.
  void _stepCharge(double dt) {
    if (!chargeUnlocked) {
      gap = idleGap;
      return;
    }
    // Contact + redistribute once for opposite charges.
    if (attract && !chargeContacted && gap <= contactGap + 0.02) {
      final total = qLeft + qRight;
      qLeft = total / 2;
      qRight = total / 2;
      left = signOf(qLeft);
      right = signOf(qRight);
      chargeContacted = true;
    }
    final target = ballGap;
    gap += (target - gap) * (1 - math.exp(-dt * 3.2));
  }

  void _stepDrop(double dt) {
    if (dropDone) {
      running = false;
      emf = 0;
      inducedI = 0;
      return;
    }
    magnetVy += dropG * dt;
    magnetY = (magnetY + magnetVy * dt).clamp(0.0, 0.98);
    final nextFlux = _dropFlux(magnetY);
    emf = -(nextFlux - flux) / dt.clamp(0.004, 0.05);
    flux = nextFlux;
    inducedI = emf / loopR;
    t += dt;
    if (traces.isEmpty || t - traces.last.t >= 0.018) {
      traces.add(InductionSample(t: t, voltage: emf, current: inducedI));
      if (traces.length > 240) traces.removeAt(0);
    }
    if (magnetY >= 0.96) {
      magnetVy = 0;
      running = false;
    }
  }

  void _stepSpin(double dt) {
    magnetAngle += omega * dt;
    emf = flux0 * omega * math.sin(magnetAngle);
    inducedI = emf / loopR;
    t += dt;
    if (traces.isEmpty || t - traces.last.t >= 0.012) {
      traces.add(InductionSample(t: t, voltage: emf, current: inducedI));
      if (traces.length > 280) traces.removeAt(0);
    }
    _stampRpm();
  }
}
