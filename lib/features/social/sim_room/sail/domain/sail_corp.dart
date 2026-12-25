/// 2차 핵심 기능(순수 Dart, 결정론적):
/// - 지역 분쟁·전쟁 이벤트(시드 + 시즌 번호로 일정이 정해져요)와 기업 의사결정 3가지.
/// - 브랜드 이미지(0~100) 등급과 효과(프리미엄 판매율 · 입항세 · 흥정).
/// - 블록깨기 공용 아이템 3종 · 호롱의 구슬 전문가 2종의 규칙 값.
/// - 출항 한 번에 걸리는 보정 묶음([SailVoyageMods]).
library;

import 'sail_core.dart';
import 'sail_world.dart';

// ───────────────────────── 지역 분쟁 ─────────────────────────

/// 분쟁이 나면 값이 뛰는 보급품·식량·필수품.
const Set<String> kSailEssentials = {'sugar', 'tea', 'wool', 'timber'};

/// 분쟁 중 찾는 사람이 줄어드는 사치품.
const Set<String> kSailLuxuries = {'silk', 'porcelain', 'ginseng', 'clove'};

/// 분쟁 항구 · 이웃 항구의 필수품 시세 배율, 분쟁 항구 사치품 배율.
const double kSailConflictEssentialMul = 1.45;
const double kSailConflictNearEssentialMul = 1.15;
const double kSailConflictLuxuryMul = 0.85;

/// 분쟁 인근 항로 습격 확률 덧셈(%p).
const double kSailConflictRaidAdd = 0.15;

/// 중립·우회 운항 때 항해 시간 배율.
const double kSailDetourDaysMul = 1.25;

/// 한 시즌(1008일)을 4구간으로 나눠 구간마다 분쟁이 한 번씩 일어나요.
const int kSailConflictWindowDays = 252;
const int kSailConflictsPerSeason = 4;

/// 인도적 지원 비용 · 브랜드 변화 · 신뢰도 변화.
const int kSailAidCost = 200;
const int kSailAidBrand = 25;
const int kSailAidTrust = 8;

/// 전쟁 특수 고가 판매(군수 납품) 수익 · 브랜드 변화 · 이웃 항구 신뢰도 변화.
const int kSailProfiteerGain = 250;
const int kSailProfiteerBrand = -30;
const int kSailProfiteerTrust = -8;

const int kSailBrandStart = 50;

enum SailConflictChoice { aid, profiteer, neutral }

extension SailConflictChoiceText on SailConflictChoice {
  String get label => switch (this) {
        SailConflictChoice.aid => '인도적·자원 지원',
        SailConflictChoice.profiteer => '전쟁 특수 고가 판매',
        SailConflictChoice.neutral => '중립·우회 운항',
      };

  String get short => switch (this) {
        SailConflictChoice.aid => '지원',
        SailConflictChoice.profiteer => '특수 판매',
        SailConflictChoice.neutral => '중립·우회',
      };
}

class SailConflict {
  const SailConflict({
    required this.id,
    required this.seasonNo,
    required this.index,
    required this.portId,
    required this.startDay,
    required this.endDay,
  });

  final String id;
  final int seasonNo;
  final int index;
  final String portId;
  final double startDay;
  final double endDay;

  bool activeAt(double day) => day >= startDay && day < endDay;

  /// 분쟁 항구와 길로 이어진 이웃 항구.
  List<String> get nearPorts => sailNeighbors(portId);

  String get title => '${sailPort(portId).name} 지역 분쟁';

  String get headline =>
      '[지역 분쟁] ${sailPort(portId).name} 근처에서 분쟁이 터졌어요. 식량·필수품 값이 뛰고, 이어진 항로가 위험해져요.';

  /// 이 항구·품목 시세 배율.
  double priceFactor(String port, String good) {
    if (port == portId) {
      if (kSailEssentials.contains(good)) return kSailConflictEssentialMul;
      if (kSailLuxuries.contains(good)) return kSailConflictLuxuryMul;
      return 1.0;
    }
    if (kSailEssentials.contains(good) && nearPorts.contains(port)) return kSailConflictNearEssentialMul;
    return 1.0;
  }

  /// 이 항로가 분쟁 항구에 닿는지(=분쟁 인근 항로).
  bool touches(SailRoute r) => r.a == portId || r.b == portId;
}

/// 시즌 하나의 분쟁 일정. 같은 시드·시즌이면 언제나 같아요.
List<SailConflict> sailConflictsForSeason(int seed, int seasonNo) {
  final out = <SailConflict>[];
  for (var w = 0; w < kSailConflictsPerSeason; w++) {
    final r1 = sailRand(seed, [seasonNo, w, 8101]);
    final r2 = sailRand(seed, [seasonNo, w, 8102]);
    final r3 = sailRand(seed, [seasonNo, w, 8103]);
    final start = w * kSailConflictWindowDays + 20 + (r1 * 160).floorToDouble();
    final dur = 28 + (r2 * 20).floorToDouble();
    var idx = (r3 * kSailPorts.length).floor().clamp(0, kSailPorts.length - 1);
    // 첫 분쟁은 시작 항구(리스본)를 피해요(첫 판 적응용).
    if (w == 0 && kSailPorts[idx].id == 'lisbon') idx = (idx + 1) % kSailPorts.length;
    out.add(SailConflict(
      id: 's$seasonNo-c$w',
      seasonNo: seasonNo,
      index: w,
      portId: kSailPorts[idx].id,
      startDay: start,
      endDay: start + dur,
    ));
  }
  return out;
}

/// 그날 진행 중인 분쟁(구간이 겹치지 않아 많아야 하나).
SailConflict? sailConflictAt(int seed, int seasonNo, double day) {
  for (final c in sailConflictsForSeason(seed, seasonNo)) {
    if (c.activeAt(day)) return c;
  }
  return null;
}

// ───────────────────────── 브랜드 이미지 ─────────────────────────

class SailBrandGrade {
  const SailBrandGrade({
    required this.label,
    required this.premiumBonus,
    required this.taxMul,
    required this.haggleBonus,
    required this.effect,
    this.saleMul = 1.0,
  });

  final String label;

  /// 프리미엄(+15%/+30%) 판매율 덧셈.
  final double premiumBonus;

  /// 입항세 배율.
  final double taxMul;

  /// 흥정 성공률 덧셈.
  final double haggleBonus;

  /// 거래 혜택: 파는 값 배율(좋은 상단이면 손님이 조금 더 쳐 주고, 불매면 덜 줘요).
  final double saleMul;

  /// 한 줄 효과 설명.
  final String effect;
}

SailBrandGrade sailBrandGrade(int brand) {
  if (brand >= 85) {
    return const SailBrandGrade(
        label: '존경받는 상단',
        premiumBonus: 0.12,
        taxMul: 0.7,
        haggleBonus: 0.08,
        saleMul: 1.04,
        effect: '프리미엄 판매율 +12%p · 파는 값 +4% · 입항세 −30% · 흥정 +8%p');
  }
  if (brand >= 70) {
    return const SailBrandGrade(
        label: '믿음직한 상단',
        premiumBonus: 0.06,
        taxMul: 0.85,
        haggleBonus: 0.04,
        saleMul: 1.02,
        effect: '프리미엄 판매율 +6%p · 파는 값 +2% · 입항세 −15% · 흥정 +4%p');
  }
  if (brand >= 40) {
    return const SailBrandGrade(label: '보통', premiumBonus: 0, taxMul: 1.0, haggleBonus: 0, effect: '특별한 효과 없음');
  }
  if (brand >= 20) {
    return const SailBrandGrade(
        label: '평판 주의',
        premiumBonus: -0.08,
        taxMul: 1.0,
        haggleBonus: -0.04,
        saleMul: 0.97,
        effect: '프리미엄 판매율 −8%p · 파는 값 −3% · 흥정 −4%p');
  }
  return const SailBrandGrade(
      label: '불매 위기',
      premiumBonus: -0.15,
      taxMul: 1.2,
      haggleBonus: -0.08,
      saleMul: 0.94,
      effect: '프리미엄 판매율 −15%p · 파는 값 −6% · 입항세 +20% · 흥정 −8%p');
}

// ───────────────────────── 블록깨기 공용 아이템 ─────────────────────────

enum SailItemKind { shield, tailwind, compass }

extension SailItemKindText on SailItemKind {
  /// 공용 인벤토리 id(블록깨기와 같은 이름).
  String get id => switch (this) {
        SailItemKind.shield => 'play_item.voyage_shield',
        SailItemKind.tailwind => 'play_item.tailwind_boost',
        SailItemKind.compass => 'play_item.lucky_compass',
      };

  String get label => switch (this) {
        SailItemKind.shield => '항해 보호막',
        SailItemKind.tailwind => '순풍 부스트',
        SailItemKind.compass => '행운의 나침반',
      };

  String get help => switch (this) {
        SailItemKind.shield => '이번 항해의 폭풍·해적 피해 50% 경감',
        SailItemKind.tailwind => '이번 항해 시간 25% 단축',
        SailItemKind.compass => '다음 흥정 성공률 +20%p',
      };

  static SailItemKind? fromId(String id) {
    for (final k in SailItemKind.values) {
      if (k.id == id || k.name == id) return k;
    }
    return null;
  }
}

const double kSailShieldDamageMul = 0.5;
const double kSailTailwindDaysMul = 0.75;
const double kSailCompassBonus = 0.20;

// ───────────────────────── 호롱의 구슬 전문가 ─────────────────────────

enum SailAdvisor { accountant, navigator }

extension SailAdvisorText on SailAdvisor {
  String get label => switch (this) {
        SailAdvisor.accountant => '회계사',
        SailAdvisor.navigator => '항해·무역 전문가',
      };

  /// 고용 비용(호롱의 구슬).
  int get orbCost => switch (this) {
        SailAdvisor.accountant => 2,
        SailAdvisor.navigator => 3,
      };

  String get help => switch (this) {
        SailAdvisor.accountant => '판매·출항 손익을 자동 분석해 추천 판매가·전략·최대 순이익을 알려 줘요.',
        SailAdvisor.navigator => '분쟁·기상 위험을 미리 짚고 추천 목적지·안전 최적 항로를 제안해요.',
      };
}

/// 한 번 고용하면 게임 3일(현실 30분) 동안 도와줘요.
const double kSailAdvisorDays = 3;

// ───────────────────────── 출항 보정 묶음 ─────────────────────────

class SailVoyageMods {
  const SailVoyageMods({
    this.daysMul = 1.0,
    this.raidAdd = 0.0,
    this.damageMul = 1.0,
    this.taxMul = 1.0,
    this.notes = const [],
    this.conflict,
    this.detour = false,
    this.raidMul = 1.0,
    this.customsMul = 1.0,
    this.patrolStrength = 1.0,
    this.govTaxFactor = 1.0,
    this.governmentNote = '',
  });

  final double daysMul;
  final double raidAdd;
  final double damageMul;

  /// 입항세 배율 전체(브랜드 × 정부 세율 사건).
  final double taxMul;
  final List<String> notes;

  /// 정부 순찰·민란에 따른 해적·산적 출몰 배율(Patch 4A).
  /// Patch 4B 조우 전투의 조우 확률이 이 값을 이어 써요.
  final double raidMul;

  /// 정부 순찰·세율 사건에 따른 관세 검문 배율(확률·금액).
  final double customsMul;

  /// 이 항로의 정부 순찰 강도(1 = 평소).
  final double patrolStrength;

  /// 목적지 항구의 정부 세율 배율(브랜드 배율과 분리해 보여 줘요).
  final double govTaxFactor;

  /// 세율·민란·순찰 한 줄 안내(없으면 빈 문자열).
  final String governmentNote;

  /// 이 항로에 닿은 분쟁(없으면 null).
  final SailConflict? conflict;

  /// 중립·우회 운항 중인지.
  final bool detour;

  static const none = SailVoyageMods();
}
