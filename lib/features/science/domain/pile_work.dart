import 'dart:math' as math;

/// 말뚝 박기. 낙하 PE→KE, 충돌 후 KE→한 일 W=fd. 진공, g=10.
///
/// 낙하: PE = mg·h_남은, KE = ½mv², PE+KE = mgh.
/// 박힘: 일정한 땅의 버티는 힘 f. d = KE/f = mgh/f, W = f·d.
class PileWork {
  const PileWork._();

  static const double g = 10;
  static const double minHeightM = 2;
  static const double maxHeightM = 6;
  static const double defaultEunHeightM = 4;
  static const double defaultHeukHeightM = 2;
  static const double minMassKg = 1;
  static const double maxMassKg = 6;
  static const double defaultEunMassKg = 2;
  static const double defaultHeukMassKg = 5;
  static const double minFrictionN = 40;
  static const double maxFrictionN = 200;
  static const double defaultFrictionN = 80;
  static const double strainMassKg = 4;

  /// 클램프가 붙잡는 구간. 박힌 깊이가 이보다 크면 말뚝이 빠진다.
  static const double clampGripM = 2.2;

  static bool clampBreaks({
    required double heightM,
    required double massKg,
  }) {
    return heightM >= maxHeightM - 1e-6 && massKg >= maxMassKg - 1e-6;
  }

  static bool pileSlips({
    required double massKg,
    required double heightM,
    required double frictionN,
  }) {
    if (clampBreaks(heightM: heightM, massKg: massKg)) return false;
    return driveDepth(
          massKg: massKg,
          heightM: heightM,
          frictionN: frictionN,
        ) >
        clampGripM + 1e-9;
  }

  static PileOutcome outcomeOf({
    required double massKg,
    required double heightM,
    required double frictionN,
  }) {
    if (clampBreaks(heightM: heightM, massKg: massKg)) {
      return PileOutcome.broken;
    }
    if (pileSlips(
      massKg: massKg,
      heightM: heightM,
      frictionN: frictionN,
    )) {
      return PileOutcome.unmeasurable;
    }
    return PileOutcome.ok;
  }

  /// 벽시계 = 시뮬 시간 × 이 값.
  static const double visualScale = 2.5;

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

  static double pe({required double massKg, required double heightM}) =>
      massKg * g * heightM;

  static double ke({required double massKg, required double speed}) =>
      0.5 * massKg * speed * speed;

  static double hitKe({required double massKg, required double heightM}) =>
      pe(massKg: massKg, heightM: heightM);

  static double hitSpeed(double heightM) => math.sqrt(2 * g * heightM);

  /// 진공 낙하 시간. t=√(2h/g).
  static double fallTime(double heightM) {
    final h = heightM.clamp(minHeightM, maxHeightM);
    if (h <= 1e-12) return 0;
    return math.sqrt(2 * h / g);
  }

  /// 진공에서 박힌 깊이. d = mgh / f.
  static double driveDepth({
    required double massKg,
    required double heightM,
    required double frictionN,
  }) {
    final f = math.max(frictionN, 1e-9);
    return hitKe(massKg: massKg, heightM: heightM) / f;
  }

  /// 박힘 감속. a = f/m.
  static double driveAccel({
    required double massKg,
    required double frictionN,
  }) {
    return frictionN / math.max(massKg, 1e-9);
  }

  static double driveTime({
    required double massKg,
    required double heightM,
    required double frictionN,
  }) {
    final a = driveAccel(massKg: massKg, frictionN: frictionN);
    if (a <= 1e-12) return 0;
    return hitSpeed(heightM) / a;
  }
}

enum PilePhase { hold, fall, drive, done }

enum PileOutcome { ok, unmeasurable, broken }

class PileBodyState {
  const PileBodyState({
    required this.height,
    required this.speed,
    required this.depth,
    required this.work,
    required this.phase,
    this.phaseT = 0,
    this.hitTime,
    this.doneTime,
    this.hitKe = 0,
  });

  /// 말뚝 머리 위 남은 높이 (m). 박힘·종료는 0.
  final double height;
  final double speed;

  /// 땅에 박힌 깊이 (m).
  final double depth;

  /// 땅이 받은 한 일 W=f·d (J).
  final double work;
  final PilePhase phase;
  final double phaseT;
  final double? hitTime;
  final double? doneTime;
  final double hitKe;

  bool get holding => phase == PilePhase.hold;
  bool get falling => phase == PilePhase.fall;
  bool get driving => phase == PilePhase.drive;
  bool get done => phase == PilePhase.done;
  bool get moving => falling || driving;

  PileBodyState copyWith({
    double? height,
    double? speed,
    double? depth,
    double? work,
    PilePhase? phase,
    double? phaseT,
    double? hitTime,
    double? doneTime,
    double? hitKe,
    bool clearHitTime = false,
    bool clearDoneTime = false,
  }) {
    return PileBodyState(
      height: height ?? this.height,
      speed: speed ?? this.speed,
      depth: depth ?? this.depth,
      work: work ?? this.work,
      phase: phase ?? this.phase,
      phaseT: phaseT ?? this.phaseT,
      hitTime: clearHitTime ? null : (hitTime ?? this.hitTime),
      doneTime: clearDoneTime ? null : (doneTime ?? this.doneTime),
      hitKe: hitKe ?? this.hitKe,
    );
  }
}

class PileSample {
  const PileSample({
    required this.t,
    required this.eunPe,
    required this.eunKe,
    required this.eunW,
    required this.eunD,
    required this.heukPe,
    required this.heukKe,
    required this.heukW,
    required this.heukD,
  });

  final double t;
  final double eunPe;
  final double eunKe;
  final double eunW;
  final double eunD;
  final double heukPe;
  final double heukKe;
  final double heukW;
  final double heukD;
}

/// 은설·흑설 독립 낙하. 함께 또는 각자 놓을 수 있다.
class PileWorkRun {
  PileWorkRun({
    this.eunHeightM = PileWork.defaultEunHeightM,
    this.heukHeightM = PileWork.defaultHeukHeightM,
    this.eunMassKg = PileWork.defaultEunMassKg,
    this.heukMassKg = PileWork.defaultHeukMassKg,
    this.eunFrictionN = PileWork.defaultFrictionN,
    this.heukFrictionN = PileWork.defaultFrictionN,
    this.sharedFriction = true,
  });

  double eunHeightM;
  double heukHeightM;
  double eunMassKg;
  double heukMassKg;
  double eunFrictionN;
  double heukFrictionN;
  bool sharedFriction;

  double t = 0;
  PileBodyState eun = const PileBodyState(
    height: PileWork.defaultEunHeightM,
    speed: 0,
    depth: 0,
    work: 0,
    phase: PilePhase.hold,
  );
  PileBodyState heuk = const PileBodyState(
    height: PileWork.defaultHeukHeightM,
    speed: 0,
    depth: 0,
    work: 0,
    phase: PilePhase.hold,
  );
  final List<PileSample> samples = [];

  double get sharedF {
    return eunFrictionN;
  }

  set sharedF(double v) {
    eunFrictionN = v;
    heukFrictionN = v;
  }

  double get eunE0 =>
      PileWork.pe(massKg: eunMassKg, heightM: eunHeightM);

  double get heukE0 =>
      PileWork.pe(massKg: heukMassKg, heightM: heukHeightM);

  double get maxE0 => math.max(eunE0, heukE0);

  double get eunDMax => PileWork.driveDepth(
        massKg: eunMassKg,
        heightM: eunHeightM,
        frictionN: eunF,
      );

  double get heukDMax => PileWork.driveDepth(
        massKg: heukMassKg,
        heightM: heukHeightM,
        frictionN: heukF,
      );

  double get eunF => sharedFriction ? eunFrictionN : eunFrictionN;

  double get heukF => sharedFriction ? eunFrictionN : heukFrictionN;

  bool get bothDone => eun.done && heuk.done;

  bool get anyMoving => eun.moving || heuk.moving;

  bool get eunHeavy => eunMassKg >= PileWork.strainMassKg;

  bool get heukHeavy => heukMassKg >= PileWork.strainMassKg;

  PileOutcome get eunOutcome => PileWork.outcomeOf(
        massKg: eunMassKg,
        heightM: eunHeightM,
        frictionN: eunF,
      );

  PileOutcome get heukOutcome => PileWork.outcomeOf(
        massKg: heukMassKg,
        heightM: heukHeightM,
        frictionN: heukF,
      );

  bool get anyBroken =>
      ((eun.driving || eun.done) && eunOutcome == PileOutcome.broken) ||
      ((heuk.driving || heuk.done) && heukOutcome == PileOutcome.broken);

  double peOf(PileBodyState body, double massKg) =>
      PileWork.pe(massKg: massKg, heightM: body.height);

  double keOf(PileBodyState body, double massKg) =>
      PileWork.ke(massKg: massKg, speed: body.speed);

  void clampInputs() {
    eunHeightM =
        eunHeightM.clamp(PileWork.minHeightM, PileWork.maxHeightM);
    heukHeightM =
        heukHeightM.clamp(PileWork.minHeightM, PileWork.maxHeightM);
    eunMassKg = eunMassKg.clamp(PileWork.minMassKg, PileWork.maxMassKg);
    heukMassKg =
        heukMassKg.clamp(PileWork.minMassKg, PileWork.maxMassKg);
    eunFrictionN =
        eunFrictionN.clamp(PileWork.minFrictionN, PileWork.maxFrictionN);
    heukFrictionN =
        heukFrictionN.clamp(PileWork.minFrictionN, PileWork.maxFrictionN);
    if (sharedFriction) {
      heukFrictionN = eunFrictionN;
    }
  }

  void resetBodies() {
    t = 0;
    samples.clear();
    clampInputs();
    eun = PileBodyState(
      height: eunHeightM,
      speed: 0,
      depth: 0,
      work: 0,
      phase: PilePhase.hold,
    );
    heuk = PileBodyState(
      height: heukHeightM,
      speed: 0,
      depth: 0,
      work: 0,
      phase: PilePhase.hold,
    );
    _pushSample();
  }

  void startEun() {
    if (eun.holding) {
      eun = eun.copyWith(phase: PilePhase.fall, phaseT: 0);
    }
  }

  void startHeuk() {
    if (heuk.holding) {
      heuk = heuk.copyWith(phase: PilePhase.fall, phaseT: 0);
    }
  }

  void startBoth() {
    startEun();
    startHeuk();
  }

  void _pushSample() {
    samples.add(
      PileSample(
        t: t,
        eunPe: peOf(eun, eunMassKg),
        eunKe: keOf(eun, eunMassKg),
        eunW: eun.work,
        eunD: eun.depth,
        heukPe: peOf(heuk, heukMassKg),
        heukKe: keOf(heuk, heukMassKg),
        heukW: heuk.work,
        heukD: heuk.depth,
      ),
    );
  }

  PileBodyState _enterDrive({
    required PileBodyState body,
    required double massKg,
    required double height0,
    required double frictionN,
    required double hitTAbs,
    required double overshoot,
  }) {
    final keHit = PileWork.hitKe(massKg: massKg, heightM: height0);
    return _advanceDrive(
      PileBodyState(
        height: 0,
        speed: PileWork.hitSpeed(height0),
        depth: 0,
        work: 0,
        phase: PilePhase.drive,
        phaseT: 0,
        hitTime: hitTAbs,
        hitKe: keHit,
      ),
      massKg: massKg,
      height0: height0,
      frictionN: frictionN,
      dt: overshoot,
    );
  }

  PileBodyState _advanceDrive(
    PileBodyState body, {
    required double massKg,
    required double height0,
    required double frictionN,
    required double dt,
  }) {
    if (body.done || dt <= 0) return body;
    final dMax = PileWork.driveDepth(
      massKg: massKg,
      heightM: height0,
      frictionN: frictionN,
    );
    final a = PileWork.driveAccel(massKg: massKg, frictionN: frictionN);
    final v0 = PileWork.hitSpeed(height0);
    final tDrive = a <= 1e-12 ? 0.0 : v0 / a;
    final nextT = body.phaseT + dt;
    if (nextT >= tDrive - 1e-9 || dMax <= 1e-12) {
      return PileBodyState(
        height: 0,
        speed: 0,
        depth: dMax,
        work: frictionN * dMax,
        phase: PilePhase.done,
        phaseT: tDrive,
        hitTime: body.hitTime,
        doneTime: (body.hitTime ?? t) + tDrive,
        hitKe: body.hitKe,
      );
    }
    final d = (v0 * nextT - 0.5 * a * nextT * nextT).clamp(0.0, dMax).toDouble();
    final v = math.max(0.0, v0 - a * nextT);
    return PileBodyState(
      height: 0,
      speed: v,
      depth: d,
      work: frictionN * d,
      phase: PilePhase.drive,
      phaseT: nextT,
      hitTime: body.hitTime,
      hitKe: body.hitKe,
    );
  }

  PileBodyState _stepBody({
    required PileBodyState body,
    required double height0,
    required double massKg,
    required double frictionN,
    required double dt,
  }) {
    if (body.done || body.holding || dt <= 0) return body;
    if (body.driving) {
      return _advanceDrive(
        body,
        massKg: massKg,
        height0: height0,
        frictionN: frictionN,
        dt: dt,
      );
    }

    final tFall = PileWork.fallTime(height0);
    final nextT = body.phaseT + dt;
    if (nextT >= tFall - 1e-9) {
      final overshoot = math.max(0.0, nextT - tFall);
      return _enterDrive(
        body: body,
        massKg: massKg,
        height0: height0,
        frictionN: frictionN,
        hitTAbs: t + dt - overshoot,
        overshoot: overshoot,
      );
    }
    final h = (height0 - 0.5 * PileWork.g * nextT * nextT)
        .clamp(0.0, height0);
    final v = PileWork.g * nextT;
    return PileBodyState(
      height: h,
      speed: v,
      depth: 0,
      work: 0,
      phase: PilePhase.fall,
      phaseT: nextT,
    );
  }

  /// [dtSim] 시뮬 초.
  void step(double dtSim) {
    if (!anyMoving || dtSim <= 0) return;
    var remain = dtSim;
    while (remain > 1e-9 && anyMoving) {
      final dt = math.min(remain, 0.008);
      eun = _stepBody(
        body: eun,
        height0: eunHeightM,
        massKg: eunMassKg,
        frictionN: eunF,
        dt: dt,
      );
      heuk = _stepBody(
        body: heuk,
        height0: heukHeightM,
        massKg: heukMassKg,
        frictionN: heukF,
        dt: dt,
      );
      t += dt;
      remain -= dt;
    }
    _pushSample();
    if (samples.length > 480) {
      samples.removeRange(1, samples.length - 400);
    }
  }
}
