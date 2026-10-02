import 'dart:math' as math;

/// 산·염기 중화 적정. 강/약, 비커↔뷰렛 반대 방향. 화면에는 식을 쓰지 않는다.
enum TitrationRole { acidFlask, baseFlask }

enum AcidKind { hcl, acetic }

enum BaseKind { naoh, ammonia }

enum SolutionIon {
  hydrogen,
  hydroxide,
  sodium,
  chloride,
  acetic,
  acetate,
  ammonia,
  ammonium,
}

enum TitrationDropPhase { idle, falling, reacting }

bool titrationPartners(SolutionIon a, SolutionIon b) {
  bool pair(SolutionIon x, SolutionIon y) =>
      (a == x && b == y) || (a == y && b == x);
  return pair(SolutionIon.hydrogen, SolutionIon.hydroxide) ||
      pair(SolutionIon.acetic, SolutionIon.hydroxide) ||
      pair(SolutionIon.ammonia, SolutionIon.hydrogen) ||
      pair(SolutionIon.acetic, SolutionIon.ammonia);
}

class TitrationConfig {
  const TitrationConfig({
    this.role = TitrationRole.acidFlask,
    this.acid = AcidKind.hcl,
    this.base = BaseKind.naoh,
    this.flaskMl = 50,
    this.flaskM = 0.10,
    this.titrantM = 0.10,
    this.dropMl = 1.0,
    this.intervalS = 1.0,
  });

  final TitrationRole role;
  final AcidKind acid;
  final BaseKind base;
  final double flaskMl;
  final double flaskM;
  final double titrantM;
  final double dropMl;
  final double intervalS;

  TitrationConfig copyWith({
    TitrationRole? role,
    AcidKind? acid,
    BaseKind? base,
    double? flaskMl,
    double? flaskM,
    double? titrantM,
    double? dropMl,
    double? intervalS,
  }) {
    return TitrationConfig(
      role: role ?? this.role,
      acid: acid ?? this.acid,
      base: base ?? this.base,
      flaskMl: flaskMl ?? this.flaskMl,
      flaskM: flaskM ?? this.flaskM,
      titrantM: titrantM ?? this.titrantM,
      dropMl: dropMl ?? this.dropMl,
      intervalS: intervalS ?? this.intervalS,
    );
  }

  TitrationConfig swapped() {
    return copyWith(
      role: role == TitrationRole.acidFlask
          ? TitrationRole.baseFlask
          : TitrationRole.acidFlask,
    );
  }
}

class TitrationSample {
  const TitrationSample({
    required this.addedMl,
    required this.conductivity,
    required this.temperatureC,
  });

  final double addedMl;
  final double conductivity;
  final double temperatureC;
}

class TitrationDrop {
  const TitrationDrop({
    required this.ion,
    required this.count,
    required this.reactedMmol,
  });

  final SolutionIon ion;
  final int count;
  final double reactedMmol;
}

/// H⁺ 이동도가 커서 산성에서 전도도가 크고, 중화점에서 꺾인 뒤 다시 오른다.
class TitrationRun {
  TitrationRun([TitrationConfig config = const TitrationConfig()]) {
    apply(config);
  }

  static const roomC = 25.0;
  static const buretteMl = 50.0;
  static const flaskMlMin = 20.0;
  static const flaskMlMax = 80.0;
  static const concMin = 0.05;
  static const concMax = 0.40;
  static const dropMlMin = 0.5;
  static const dropMlMax = 4.0;
  static const intervalMin = 0.4;
  static const intervalMax = 3.0;

  /// 교실에서 온도 변화가 보이게 살짝 키운 값. 1 mmol 중화 ≈ 1.6 ℃.
  static const heatPerMmol = 1.6;

  static const mobilityH = 1.00;
  static const mobilityOH = 0.57;
  static const mobilityNa = 0.14;
  static const mobilityCl = 0.22;
  static const mobilityAcetate = 0.12;
  static const mobilityAmmonium = 0.21;

  /// 약산·약염기가 교실에서 보이게 살짝 키운 쪼개짐.
  static const weakAlpha = 0.12;

  TitrationConfig config = const TitrationConfig();
  var mmolH = 0.0;
  var mmolOH = 0.0;
  var mmolNa = 0.0;
  var mmolCl = 0.0;
  var mmolHA = 0.0;
  var mmolA = 0.0;
  var mmolNH3 = 0.0;
  var mmolNH4 = 0.0;
  var addedMl = 0.0;
  var temperatureC = roomC;
  var running = false;
  var finished = false;
  var dropAnim = 0.0;
  var reactAnim = 0.0;
  var dropPhase = TitrationDropPhase.idle;
  final samples = <TitrationSample>[];

  double _wait = 0;
  double _pendingDropMl = 0;

  double get flaskMl => config.flaskMl;
  double get totalMl => flaskMl + addedMl;
  bool get acidInFlask => config.role == TitrationRole.acidFlask;
  bool get strongAcid => config.acid == AcidKind.hcl;
  bool get strongBase => config.base == BaseKind.naoh;
  bool get strongStrong => strongAcid && strongBase;

  String get acidFormula =>
      config.acid == AcidKind.hcl ? 'HCl' : 'CH₃COOH';
  String get baseFormula =>
      config.base == BaseKind.naoh ? 'NaOH' : 'NH₃';
  String get acidNameKo =>
      config.acid == AcidKind.hcl ? '염산' : '아세트산';
  String get baseNameKo =>
      config.base == BaseKind.naoh ? '수산화 나트륨' : '암모니아';
  String get flaskFormula => acidInFlask ? acidFormula : baseFormula;
  String get buretteFormula => acidInFlask ? baseFormula : acidFormula;

  double get leftoverAcid => mmolH + mmolHA;
  double get leftoverBase => mmolOH + mmolNH3;

  double get initialMmol => flaskMl * config.flaskM;

  /// 뷰렛에서 넣을 양이 이 부피에 이르면 중화점.
  double get equivalenceMl {
    if (config.titrantM <= 0) return buretteMl;
    return (initialMmol / config.titrantM).clamp(0.0, buretteMl * 1.4);
  }

  double get conductivity {
    final vol = totalMl.clamp(1.0, 400.0);
    final raw = (mmolH * mobilityH +
            mmolOH * mobilityOH +
            mmolNa * mobilityNa +
            mmolCl * mobilityCl +
            mmolA * mobilityAcetate +
            mmolNH4 * mobilityAmmonium) /
        vol;
    return raw * 100;
  }

  bool get nearEquivalence {
    return math.min(leftoverAcid, leftoverBase) < 0.12 &&
        leftoverAcid + leftoverBase < 0.55 &&
        addedMl > 0.2;
  }

  bool get passedEquivalence {
    if (acidInFlask) return leftoverBase > 0.25 && leftoverAcid < 0.12;
    return leftoverAcid > 0.25 && leftoverBase < 0.12;
  }

  /// 페놀프탈레인: 염기성에서 분홍.
  double get indicatorPink {
    final basic = mmolOH + 0.18 * mmolNH3;
    if (basic > 0.18 && leftoverBase > leftoverAcid) {
      return ((basic - 0.18) / 1.2).clamp(0.15, 1.0);
    }
    return 0;
  }

  SolutionIon get titrantIon {
    if (acidInFlask) {
      return strongBase ? SolutionIon.hydroxide : SolutionIon.ammonia;
    }
    return strongAcid ? SolutionIon.hydrogen : SolutionIon.acetic;
  }

  void apply(TitrationConfig next) {
    config = TitrationConfig(
      role: next.role,
      acid: next.acid,
      base: next.base,
      flaskMl: next.flaskMl.clamp(flaskMlMin, flaskMlMax),
      flaskM: next.flaskM.clamp(concMin, concMax),
      titrantM: next.titrantM.clamp(concMin, concMax),
      dropMl: next.dropMl.clamp(dropMlMin, dropMlMax),
      intervalS: next.intervalS.clamp(intervalMin, intervalMax),
    );
    _resetState();
  }

  void start() {
    if (finished) return;
    running = true;
    _wait = 0;
  }

  void reset() => apply(config);

  /// 한 틱. 방울이 액면에 닿아 반응이 시작되면 그 정보를 돌려 파티클을 심는다.
  TitrationDrop? step(double dt) {
    if (dt <= 0) return null;
    final coolDt = dt.clamp(0.0, 0.12);
    final cool = temperatureC - roomC;
    if (cool.abs() > 0.01) {
      temperatureC -= cool * (1 - math.exp(-coolDt * 0.045));
    }

    if (dropPhase == TitrationDropPhase.falling) {
      dropAnim = (dropAnim - coolDt / 0.36).clamp(0.0, 1.0);
      if (dropAnim <= 0) {
        dropAnim = 0;
        return _landDrop();
      }
      return null;
    }
    if (dropPhase == TitrationDropPhase.reacting) {
      reactAnim = (reactAnim + coolDt / 1.65).clamp(0.0, 1.0);
      if (reactAnim >= 1) {
        dropPhase = TitrationDropPhase.idle;
        reactAnim = 0;
      }
      return null;
    }

    if (!running || finished) return null;
    _wait += coolDt;
    if (_wait < config.intervalS) return null;
    _wait -= config.intervalS;
    _releaseDrop();
    return null;
  }

  double mmolOf(SolutionIon ion) => switch (ion) {
        SolutionIon.hydrogen => mmolH,
        SolutionIon.hydroxide => mmolOH,
        SolutionIon.sodium => mmolNa,
        SolutionIon.chloride => mmolCl,
        SolutionIon.acetic => mmolHA,
        SolutionIon.acetate => mmolA,
        SolutionIon.ammonia => mmolNH3,
        SolutionIon.ammonium => mmolNH4,
      };

  int particleTarget(SolutionIon ion) {
    return (mmolOf(ion) * 4.6).round().clamp(0, 22);
  }

  int spawnCountForDrop() {
    return (config.dropMl * config.titrantM * 12).round().clamp(5, 14);
  }

  void _releaseDrop() {
    if (addedMl + 0.001 >= buretteMl) {
      running = false;
      finished = true;
      dropPhase = TitrationDropPhase.idle;
      return;
    }
    _pendingDropMl = math.min(config.dropMl, buretteMl - addedMl);
    dropPhase = TitrationDropPhase.falling;
    dropAnim = 1;
    reactAnim = 0;
  }

  TitrationDrop? _landDrop() {
    final drop = _pendingDropMl;
    _pendingDropMl = 0;
    if (drop <= 0) {
      dropPhase = TitrationDropPhase.idle;
      return null;
    }
    final addedMmol = drop * config.titrantM;
    final reacted = acidInFlask
        ? (strongBase ? _addStrongBase(addedMmol) : _addAmmonia(addedMmol))
        : (strongAcid ? _addStrongAcid(addedMmol) : _addAcetic(addedMmol));
    temperatureC += reacted * heatPerMmol;
    addedMl += drop;
    dropPhase = TitrationDropPhase.reacting;
    reactAnim = 0;
    samples.add(
      TitrationSample(
        addedMl: addedMl,
        conductivity: conductivity,
        temperatureC: temperatureC,
      ),
    );
    if (addedMl + 0.001 >= buretteMl) {
      running = false;
      finished = true;
    }
    return TitrationDrop(
      ion: titrantIon,
      count: spawnCountForDrop(),
      reactedMmol: reacted,
    );
  }

  double _addStrongBase(double n) {
    mmolNa += n;
    var left = n;
    var reacted = 0.0;
    final withH = math.min(left, mmolH);
    mmolH -= withH;
    left -= withH;
    reacted += withH;
    final withHA = math.min(left, mmolHA);
    mmolHA -= withHA;
    mmolA += withHA;
    left -= withHA;
    reacted += withHA;
    mmolOH += left;
    return reacted;
  }

  double _addAmmonia(double n) {
    var left = n;
    var reacted = 0.0;
    final withH = math.min(left, mmolH);
    mmolH -= withH;
    mmolNH4 += withH;
    left -= withH;
    reacted += withH;
    final withHA = math.min(left, mmolHA);
    mmolHA -= withHA;
    mmolA += withHA;
    mmolNH4 += withHA;
    left -= withHA;
    reacted += withHA;
    mmolNH3 += left;
    return reacted;
  }

  double _addStrongAcid(double n) {
    mmolCl += n;
    var left = n;
    var reacted = 0.0;
    final withOH = math.min(left, mmolOH);
    mmolOH -= withOH;
    left -= withOH;
    reacted += withOH;
    final withNH3 = math.min(left, mmolNH3);
    mmolNH3 -= withNH3;
    mmolNH4 += withNH3;
    left -= withNH3;
    reacted += withNH3;
    mmolH += left;
    return reacted;
  }

  double _addAcetic(double n) {
    var left = n;
    var reacted = 0.0;
    final withOH = math.min(left, mmolOH);
    mmolOH -= withOH;
    mmolA += withOH;
    left -= withOH;
    reacted += withOH;
    final withNH3 = math.min(left, mmolNH3);
    mmolNH3 -= withNH3;
    mmolA += withNH3;
    mmolNH4 += withNH3;
    left -= withNH3;
    reacted += withNH3;
    mmolHA += left;
    return reacted;
  }

  void _resetState() {
    final start = initialMmol;
    mmolH = 0;
    mmolOH = 0;
    mmolNa = 0;
    mmolCl = 0;
    mmolHA = 0;
    mmolA = 0;
    mmolNH3 = 0;
    mmolNH4 = 0;
    final split = start * weakAlpha;
    if (acidInFlask) {
      if (strongAcid) {
        mmolH = start;
        mmolCl = start;
      } else {
        mmolHA = start - split;
        mmolH = split;
        mmolA = split;
      }
    } else {
      if (strongBase) {
        mmolOH = start;
        mmolNa = start;
      } else {
        mmolNH3 = start - split;
        mmolOH = split;
        mmolNH4 = split;
      }
    }
    addedMl = 0;
    temperatureC = roomC;
    running = false;
    finished = false;
    dropAnim = 0;
    reactAnim = 0;
    dropPhase = TitrationDropPhase.idle;
    _pendingDropMl = 0;
    _wait = 0;
    samples
      ..clear()
      ..add(
        TitrationSample(
          addedMl: 0,
          conductivity: conductivity,
          temperatureC: temperatureC,
        ),
      );
  }
}
