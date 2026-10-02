import 'dart:ui';

/// 중학 금속 반응성. 마그네슘 > 아연 > 철 > 구리 > 은 > 금.
enum LabMetal { magnesium, zinc, iron, copper, silver, gold }

class LabMetalSpec {
  const LabMetalSpec({
    required this.metal,
    required this.symbol,
    required this.nameKo,
    required this.ionLabel,
    required this.rank,
    required this.charge,
    required this.metalColor,
    required this.ionColor,
    required this.solutionColor,
    required this.depositColor,
  });

  final LabMetal metal;
  final String symbol;
  final String nameKo;
  final String ionLabel;
  final int rank;
  final int charge;
  final Color metalColor;
  final Color ionColor;
  final Color solutionColor;
  final Color depositColor;

  static const magnesium = LabMetalSpec(
    metal: LabMetal.magnesium,
    symbol: 'Mg',
    nameKo: '마그네슘',
    ionLabel: 'Mg²⁺',
    rank: 6,
    charge: 2,
    metalColor: Color(0xFFCFD8DC),
    ionColor: Color(0xFFECEFF1),
    solutionColor: Color(0x00FFFFFF),
    depositColor: Color(0xFFB0BEC5),
  );
  static const zinc = LabMetalSpec(
    metal: LabMetal.zinc,
    symbol: 'Zn',
    nameKo: '아연',
    ionLabel: 'Zn²⁺',
    rank: 5,
    charge: 2,
    metalColor: Color(0xFFB0BEC5),
    ionColor: Color(0xFFB0BEC5),
    solutionColor: Color(0x00FFFFFF),
    depositColor: Color(0xFF90A4AE),
  );
  static const iron = LabMetalSpec(
    metal: LabMetal.iron,
    symbol: 'Fe',
    nameKo: '철',
    ionLabel: 'Fe²⁺',
    rank: 4,
    charge: 2,
    metalColor: Color(0xFF78909C),
    ionColor: Color(0xFFA5D6A7),
    solutionColor: Color(0xFF66BB6A),
    depositColor: Color(0xFF546E7A),
  );
  static const copper = LabMetalSpec(
    metal: LabMetal.copper,
    symbol: 'Cu',
    nameKo: '구리',
    ionLabel: 'Cu²⁺',
    rank: 3,
    charge: 2,
    metalColor: Color(0xFFD84315),
    ionColor: Color(0xFF42A5F5),
    solutionColor: Color(0xFF1E88E5),
    depositColor: Color(0xFFBF360C),
  );
  static const silver = LabMetalSpec(
    metal: LabMetal.silver,
    symbol: 'Ag',
    nameKo: '은',
    ionLabel: 'Ag⁺',
    rank: 2,
    charge: 1,
    metalColor: Color(0xFFEEEEEE),
    ionColor: Color(0xFFF5F5F5),
    solutionColor: Color(0x00FFFFFF),
    depositColor: Color(0xFF9E9E9E),
  );
  static const gold = LabMetalSpec(
    metal: LabMetal.gold,
    symbol: 'Au',
    nameKo: '금',
    ionLabel: 'Au³⁺',
    rank: 1,
    charge: 3,
    metalColor: Color(0xFFFFD54F),
    ionColor: Color(0xFFFFE082),
    solutionColor: Color(0xFFFFCA28),
    depositColor: Color(0xFFFFC107),
  );

  static const List<LabMetalSpec> all = [
    magnesium,
    zinc,
    iron,
    copper,
    silver,
    gold,
  ];

  bool get dendritic => metal == LabMetal.silver || metal == LabMetal.gold;

  String get subjectKo {
    final last = nameKo.codeUnitAt(nameKo.length - 1);
    final hasBatchim =
        last >= 0xAC00 && last <= 0xD7A3 && (last - 0xAC00) % 28 != 0;
    return hasBatchim ? '$nameKo이' : '$nameKo가';
  }

  String get topicKo {
    final last = nameKo.codeUnitAt(nameKo.length - 1);
    final hasBatchim =
        last >= 0xAC00 && last <= 0xD7A3 && (last - 0xAC00) % 28 != 0;
    return hasBatchim ? '$nameKo은' : '$nameKo는';
  }

  static LabMetalSpec of(LabMetal metal) => switch (metal) {
        LabMetal.magnesium => magnesium,
        LabMetal.zinc => zinc,
        LabMetal.iron => iron,
        LabMetal.copper => copper,
        LabMetal.silver => silver,
        LabMetal.gold => gold,
      };

  /// 고체 금속이 용액 이온보다 반응성이 크면 자리바꿈.
  static bool displaces(LabMetal solid, LabMetal ion) {
    return of(solid).rank > of(ion).rank;
  }
}

/// 조각 표면에 앉은 석출 알갱이. u는 막대 높이 −1~1, side는 왼/오.
/// grow는 0에서 1로 커지며, 붙는 크기는 이 값으로 천천히 맞춘다.
class DepositGrain {
  DepositGrain({
    required this.u,
    required this.side,
    required this.size,
    this.age = 0,
    this.grow = 0,
  });

  final double u;
  final double side;
  double size;
  double age;
  double grow;
}

class RedoxRun {
  RedoxRun({
    this.solid = LabMetal.magnesium,
    this.ion = LabMetal.copper,
  });

  LabMetal solid;
  LabMetal ion;
  var running = false;
  var finished = false;
  var progress = 0.0;
  var stripLeft = 1.0;
  var deposit = 0.0;
  /// 관찰 배속. 실험 중에도 바꾼다. 1 = 기본, 클수록 자리바꿈·석출이 빠르다.
  var pace = paceStart;
  final grains = <DepositGrain>[];
  var _dissolveCredit = 0.0;

  static const paceMin = 0.5;
  static const paceMax = 4.0;
  static const paceStart = 2.0;

  /// 석출 알갱이가 다 커지는 관찰 시간(배속 1초). 화면의 붙는 구간과 맞춘다.
  static const grainGrowSeconds = 1.15;

  LabMetalSpec get solidSpec => LabMetalSpec.of(solid);
  LabMetalSpec get ionSpec => LabMetalSpec.of(ion);

  bool get reacts => LabMetalSpec.displaces(solid, ion);

  int get rankGap {
    final g = solidSpec.rank - ionSpec.rank;
    return g < 0 ? 0 : g;
  }

  /// 이온 하나 석출에 녹아 나오는 원래 금속 이온 수. Zn+2Ag⁺ → 0.5.
  double get dissolvePerDeposit => ionSpec.charge / solidSpec.charge;

  /// 확대에서 읽어 볼 수 있는 교환 횟수. 진행은 이 교환이 붙을 때 오른다.
  int get exchangeCount => 8 + rankGap;

  Color get solutionTint {
    final remain = reacts ? (1 - progress).clamp(0.0, 1.0) : 1.0;
    final dissolved = reacts ? progress.clamp(0.0, 1.0) : 0.0;
    final a = _aqueous(ionSpec, remain);
    final b = _aqueous(solidSpec, dissolved);
    return Color.alphaBlend(b, a);
  }

  Color _aqueous(LabMetalSpec spec, double amount) {
    if (amount <= 0.01) return const Color(0x00000000);
    final base = spec.solutionColor;
    if (base.a < 0.02) {
      return const Color(0x14ECEFF1);
    }
    return base.withValues(alpha: (0.10 + 0.32 * amount).clamp(0.08, 0.42));
  }

  static const ionStart = 36;

  int get solutionIonTarget {
    if (!reacts) return ionStart;
    return ((1 - progress) * ionStart).round().clamp(0, ionStart);
  }

  int get dissolvedIonTarget {
    if (!reacts) return 0;
    return (progress * 28 * dissolvePerDeposit).round().clamp(0, 40);
  }

  void apply({required LabMetal solid, required LabMetal ion}) {
    this.solid = solid;
    this.ion = ion;
    reset();
  }

  void start() {
    running = true;
    finished = false;
  }

  void setPace(double value) {
    pace = value.clamp(paceMin, paceMax);
  }

  void reset() {
    running = false;
    finished = false;
    progress = 0;
    stripLeft = 1;
    deposit = 0;
    grains.clear();
    _dissolveCredit = 0;
  }

  /// 전자가 건네진 뒤, 이온이 표면에 붙기 시작할 때 부른다.
  /// 알갱이는 grow=0 근처에서 시작해 커지고, 진행·색도 이 순간에 따른다.
  int noteDeposit({required double u, required double side}) {
    if (!reacts) return 0;
    grains.add(
      DepositGrain(
        u: u.clamp(-1.0, 1.0),
        side: side < 0 ? -1.0 : 1.0,
        size: 0.46 + rankGap * 0.05,
        grow: 0.05,
      ),
    );
    if (grains.length > 90) grains.removeAt(0);
    final slice = 1 / exchangeCount;
    progress = (progress + slice).clamp(0.0, 1.0);
    stripLeft = (1 - progress * 0.38).clamp(0.55, 1.0);
    deposit = progress;
    _dissolveCredit += dissolvePerDeposit;
    final n = _dissolveCredit.floor();
    _dissolveCredit -= n;
    if (progress >= 0.999) {
      progress = 1;
      deposit = 1;
      running = false;
      finished = true;
    }
    return n;
  }

  int takeQueuedDissolve() {
    final n = _dissolveCredit.floor();
    _dissolveCredit -= n;
    return n;
  }

  void step(double dt) {
    if (dt <= 0 || dt > 0.12) dt = 0.016;
    final sim = dt * pace;
    for (final g in grains) {
      g.age += sim;
      if (g.grow < 1) {
        g.grow = (g.grow + sim / grainGrowSeconds).clamp(0.0, 1.0);
      }
    }
  }
}
