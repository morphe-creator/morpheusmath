import 'dart:ui';

/// 중학 추가 학습 불꽃 반응. 색을 내는 것은 금속 원소.
enum FlameMetal {
  lithium,
  sodium,
  potassium,
  calcium,
  strontium,
  barium,
  copper,
}

enum FlameActor { heukseol, eunseol }

class FlameMetalSpec {
  const FlameMetalSpec({
    required this.metal,
    required this.symbol,
    required this.nameKo,
    required this.saltKo,
    required this.colorKo,
    required this.flame,
    required this.glow,
  });

  final FlameMetal metal;
  final String symbol;
  final String nameKo;
  final String saltKo;
  final String colorKo;
  final Color flame;
  final Color glow;

  static const lithium = FlameMetalSpec(
    metal: FlameMetal.lithium,
    symbol: 'Li',
    nameKo: '리튬',
    saltKo: '염화 리튬',
    colorKo: '진홍',
    flame: Color(0xFFFF4D6D),
    glow: Color(0xFFFF8A9B),
  );
  static const sodium = FlameMetalSpec(
    metal: FlameMetal.sodium,
    symbol: 'Na',
    nameKo: '나트륨',
    saltKo: '염화 나트륨',
    colorKo: '노랑',
    flame: Color(0xFFFFD54F),
    glow: Color(0xFFFFF176),
  );
  static const potassium = FlameMetalSpec(
    metal: FlameMetal.potassium,
    symbol: 'K',
    nameKo: '칼륨',
    saltKo: '염화 칼륨',
    colorKo: '보라',
    flame: Color(0xFFCE93D8),
    glow: Color(0xFFE1BEE7),
  );
  static const calcium = FlameMetalSpec(
    metal: FlameMetal.calcium,
    symbol: 'Ca',
    nameKo: '칼슘',
    saltKo: '염화 칼슘',
    colorKo: '주황빛 빨강',
    flame: Color(0xFFFF8A50),
    glow: Color(0xFFFFAB91),
  );
  static const strontium = FlameMetalSpec(
    metal: FlameMetal.strontium,
    symbol: 'Sr',
    nameKo: '스트론튬',
    saltKo: '염화 스트론튬',
    colorKo: '빨강',
    flame: Color(0xFFE53935),
    glow: Color(0xFFEF9A9A),
  );
  static const barium = FlameMetalSpec(
    metal: FlameMetal.barium,
    symbol: 'Ba',
    nameKo: '바륨',
    saltKo: '염화 바륨',
    colorKo: '황록',
    flame: Color(0xFFC0CA33),
    glow: Color(0xFFDCE775),
  );
  static const copper = FlameMetalSpec(
    metal: FlameMetal.copper,
    symbol: 'Cu',
    nameKo: '구리',
    saltKo: '염화 구리',
    colorKo: '청록',
    flame: Color(0xFF26C6DA),
    glow: Color(0xFF80DEEA),
  );

  static const List<FlameMetalSpec> all = [
    lithium,
    sodium,
    potassium,
    calcium,
    strontium,
    barium,
    copper,
  ];

  static FlameMetalSpec of(FlameMetal metal) => switch (metal) {
        FlameMetal.lithium => lithium,
        FlameMetal.sodium => sodium,
        FlameMetal.potassium => potassium,
        FlameMetal.calcium => calcium,
        FlameMetal.strontium => strontium,
        FlameMetal.barium => barium,
        FlameMetal.copper => copper,
      };

  String get sceneAsset => switch (metal) {
        FlameMetal.lithium => 'li',
        FlameMetal.sodium => 'na',
        FlameMetal.potassium => 'k',
        FlameMetal.calcium => 'ca',
        FlameMetal.strontium => 'sr',
        FlameMetal.barium => 'ba',
        FlameMetal.copper => 'cu',
      };
}

class FlameTestRun {
  FlameTestRun({
    this.metal = FlameMetal.sodium,
    this.actor = FlameActor.heukseol,
  });

  FlameMetal metal;
  FlameActor actor;
  var running = false;
  var finished = false;

  /// 0 대기, 1이면 선이 겉불꽃에 들어감.
  var approach = 0.0;

  /// 0 옅은 겉불꽃, 1이면 금속색.
  var mix = 0.0;

  FlameMetalSpec get spec => FlameMetalSpec.of(metal);

  bool get showingColor => mix > 0.55;

  String idleAsset(FlameActor who) => who == FlameActor.heukseol
      ? 'assets/science/flame_heuk_idle.webp'
      : 'assets/science/flame_eun_idle.webp';

  String wowAsset(FlameActor who) {
    final prefix = who == FlameActor.heukseol ? 'heuk' : 'eun';
    return 'assets/science/flame_${prefix}_${spec.sceneAsset}.webp';
  }

  void apply({FlameMetal? metal, FlameActor? actor}) {
    this.metal = metal ?? this.metal;
    this.actor = actor ?? this.actor;
    reset();
  }

  void start() {
    running = true;
    finished = false;
    approach = 0;
    mix = 0;
  }

  void reset() {
    running = false;
    finished = false;
    approach = 0;
    mix = 0;
  }

  void step(double dt) {
    if (!running) return;
    if (dt <= 0) return;
    final t = dt.clamp(0.0, 0.08);
    approach = (approach + t * 1.35).clamp(0.0, 1.0);
    if (approach > 0.42) {
      mix = (mix + t * 1.8).clamp(0.0, 1.0);
    }
    if (mix >= 1) {
      running = false;
      finished = true;
    }
  }
}
