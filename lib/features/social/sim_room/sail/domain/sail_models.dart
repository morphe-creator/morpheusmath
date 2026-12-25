/// 「대항해 모페 거상」 상태 모델 + 애니메이션 연동 계약(State & Event Contract).
///
/// UI는 이 모델의 필드만 읽어서 그려요:
/// - [SailVoyageView.progress](0~1) · [SailVoyageView.x]/[SailVoyageView.y] · 경로 좌표 → 지도 위 배 이동
/// - [SailVoyageView.weather]·[SailVoyageView.region] → 날씨 이펙트(폭풍·안개·모래바람)
/// - [SailVoyageEvent] (type·atMs·수치) → 연출 팝업·이펙트 트리거
/// - [SailHaggleState] (status) → 흥정 성공/거절 연출
/// - [SailSettlement] → 도착 정산서 연출
library;

import 'sail_contribution.dart';
import 'sail_core.dart';
import 'sail_corp.dart';
import 'sail_types.dart';
import 'sail_voyage_progress.dart';
import 'sail_level_record.dart';
import 'sail_pirate_battle.dart';
import 'sail_role_content.dart';

Map<String, int> _intMap(Object? j) =>
    {for (final e in ((j as Map?) ?? const {}).entries) e.key as String: (e.value as num).toInt()};

/// 피로도 맵(0~100으로 자르고 0은 버려요). 옛 저장에 키가 없으면 빈 맵이에요.
Map<String, double> _fatigueMap(Object? j) => {
      for (final e in ((j as Map?) ?? const {}).entries)
        if (e.value is num && (e.value as num) > 0)
          e.key as String: (e.value as num).toDouble().clamp(0, 100).toDouble(),
    };

/// 프리미엄 수요 잔량 맵(0 이상 1 미만으로 자르고 0은 버려요).
Map<String, double> _residualMap(Object? j) => {
      for (final e in ((j as Map?) ?? const {}).entries)
        if (e.value is num && (e.value as num) > 0)
          e.key as String: (e.value as num).toDouble().clamp(0, 0.999999).toDouble(),
    };

Map<String, num> _trustMap(Object? j) => {
  for (final e in ((j as Map?) ?? const {}).entries)
    e.key as String: e.value as num,
};

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

// ───────────────────────── 인력 ─────────────────────────

class SailCrew {
  const SailCrew({this.sailors = 0, this.navigators = 0, this.guards = 0});
  final int sailors;
  final int navigators;
  final int guards;

  int get persons => sailors + navigators + guards;

  SailCrew copyWith({int? sailors, int? navigators, int? guards}) => SailCrew(
        sailors: sailors ?? this.sailors,
        navigators: navigators ?? this.navigators,
        guards: guards ?? this.guards,
      );

  Map<String, dynamic> toJson() => {'s': sailors, 'n': navigators, 'g': guards};
  factory SailCrew.fromJson(Map<String, dynamic> j) => SailCrew(
        sailors: (j['s'] as num?)?.toInt() ?? 0,
        navigators: (j['n'] as num?)?.toInt() ?? 0,
        guards: (j['g'] as num?)?.toInt() ?? 0,
      );
}

// ───────────────────────── 배·창고 ─────────────────────────

class SailShip {
  SailShip({required this.id, required this.typeId, required this.name, this.portId});
  final String id;
  final String typeId;
  final String name;

  /// 정박한 항구. 항해 중이면 null.
  String? portId;

  Map<String, dynamic> toJson() => {'id': id, 't': typeId, 'n': name, 'p': portId};
  factory SailShip.fromJson(Map<String, dynamic> j) => SailShip(
        id: j['id'] as String,
        typeId: j['t'] as String,
        name: j['n'] as String,
        portId: j['p'] as String?,
      );
}

/// 창고 한 품목: 수량과 원가 합계(평균 원가 = cost / qty).
class SailLot {
  SailLot(this.qty, this.cost, [this.freight = 0]);
  int qty;

  /// 창고 재고 전체의 총원가(매입 원가 + 운송·인력·보급비 배분 + 이전 구간 원가).
  int cost;

  /// [cost] 중 마지막 입고 때 배분된 운송·인력·보급비(원가 설명용).
  int freight;

  int get avgCost => qty == 0 ? 0 : (cost / qty).round();

  /// 단가 중 마지막 입고 때 배분된 운송·인력·보급비(상자당).
  int get avgFreight => qty == 0 ? 0 : (freight / qty).round();

  /// 상자 [n]개를 뺄 때 줄어드는 총원가(반올림). 원가와 운송비 몫을 같은 비율로 줄여요.
  ({int cost, int freight}) take(int n) {
    final c = (cost * n / qty).round();
    final f = (freight * n / qty).round();
    cost -= c;
    freight -= f;
    qty -= n;
    return (cost: c, freight: f);
  }

  Map<String, dynamic> toJson() => {'q': qty, 'c': cost, if (freight != 0) 'f': freight};
  factory SailLot.fromJson(Map<String, dynamic> j) =>
      SailLot((j['q'] as num).toInt(), (j['c'] as num).toInt(), (j['f'] as num?)?.toInt() ?? 0);
}

/// 다른 항구 시세 소문(언제 들은 정보인지 함께 저장).
class SailRumor {
  SailRumor(this.day, this.buy, this.sell);
  final double day;
  final Map<String, int> buy;
  final Map<String, int> sell;

  Map<String, dynamic> toJson() => {'d': day, 'b': buy, 's': sell};
  factory SailRumor.fromJson(Map<String, dynamic> j) =>
      SailRumor((j['d'] as num).toDouble(), _intMap(j['b']), _intMap(j['s']));
}

// ───────────────────────── 정산서 ─────────────────────────

class SailLedgerLine {
  const SailLedgerLine(this.key, this.label, this.amount, [this.formula = '']);
  final String key;
  final String label;
  final int amount;

  /// 학생이 따라 계산할 수 있게 보여 주는 식(예: "6명 × 3두캇 × 4일").
  final String formula;

  Map<String, dynamic> toJson() => {'k': key, 'l': label, 'a': amount, 'f': formula};
  factory SailLedgerLine.fromJson(Map<String, dynamic> j) => SailLedgerLine(
        j['k'] as String,
        j['l'] as String,
        (j['a'] as num).toInt(),
        (j['f'] as String?) ?? '',
      );
}

class SailLedger {
  const SailLedger({required this.costs, required this.revenues});
  final List<SailLedgerLine> costs;
  final List<SailLedgerLine> revenues;

  int get totalCost => costs.fold(0, (a, l) => a + l.amount);
  int get totalRevenue => revenues.fold(0, (a, l) => a + l.amount);

  /// 이윤 = 수입 − 비용.
  int get net => totalRevenue - totalCost;

  int costOf(String key) => costs.where((l) => l.key == key).fold(0, (a, l) => a + l.amount);

  Map<String, dynamic> toJson() => {
        'c': [for (final l in costs) l.toJson()],
        'r': [for (final l in revenues) l.toJson()],
      };
  factory SailLedger.fromJson(Map<String, dynamic> j) => SailLedger(
        costs: [for (final l in (j['c'] as List)) SailLedgerLine.fromJson(Map<String, dynamic>.from(l as Map))],
        revenues: [for (final l in (j['r'] as List)) SailLedgerLine.fromJson(Map<String, dynamic>.from(l as Map))],
      );
}

// ───────────────────────── 항해 이벤트(연출 트리거) ─────────────────────────

class SailVoyageEvent {
  const SailVoyageEvent({
    required this.id,
    required this.type,
    required this.dayOffset,
    required this.atMs,
    this.weather,
    this.lost = const {},
    this.amount = 0,
    this.delayDays = 0,
    required this.text,
  });

  final String id;
  final SailVoyageEventType type;

  /// 출발 뒤 게임 날짜.
  final double dayOffset;

  /// 실제(가상) 시각 — 이 시각이 지나야 화면에 드러나요.
  final int atMs;
  final SailWeather? weather;

  /// 잃은 화물(품목 → 상자 수).
  final Map<String, int> lost;

  /// 추가로 든 돈(두캇).
  final int amount;
  final double delayDays;

  /// 중간 보고·정산서·알림에 쓰는 구체적 사유.
  final String text;

  int get lostCrates => lost.values.fold(0, (a, b) => a + b);

  /// 연출 강도(0 정보, 1 좋음, 2 경고, 3 위험).
  int get severity => switch (type) {
        SailVoyageEventType.depart || SailVoyageEventType.arrive => 0,
        SailVoyageEventType.tailwind || SailVoyageEventType.guardsRepelled => 1,
        SailVoyageEventType.headwindDelay ||
        SailVoyageEventType.fogDelay ||
        SailVoyageEventType.customsCheck ||
        SailVoyageEventType.emergencySupplies ||
        SailVoyageEventType.sandstorm ||
        SailVoyageEventType.snowstorm =>
          2,
        SailVoyageEventType.storm ||
        SailVoyageEventType.pirateAttack ||
        SailVoyageEventType.banditAttack =>
          3,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        't': type.name,
        'd': dayOffset,
        'at': atMs,
        'w': weather?.name,
        'l': lost,
        'a': amount,
        'dl': delayDays,
        'x': text,
      };
  factory SailVoyageEvent.fromJson(Map<String, dynamic> j) => SailVoyageEvent(
        id: j['id'] as String,
        type: _enumByName(SailVoyageEventType.values, j['t'], SailVoyageEventType.depart),
        dayOffset: (j['d'] as num).toDouble(),
        atMs: (j['at'] as num).toInt(),
        weather: j['w'] == null ? null : _enumByName(SailWeather.values, j['w'], SailWeather.clear),
        lost: _intMap(j['l']),
        amount: (j['a'] as num?)?.toInt() ?? 0,
        delayDays: (j['dl'] as num?)?.toDouble() ?? 0,
        text: j['x'] as String,
      );
}

class SailKeyframe {
  const SailKeyframe(this.day, this.progress);
  final double day;
  final double progress;
  List<double> toJson() => [day, progress];
  factory SailKeyframe.fromJson(List<dynamic> j) =>
      SailKeyframe((j[0] as num).toDouble(), (j[1] as num).toDouble());
}

// ───────────────────────── 항해 계획·항해 ─────────────────────────

class SailPlan {
  const SailPlan({
    required this.origin,
    required this.dest,
    required this.routeId,
    this.shipId,
    required this.cargo,
    required this.crew,
    this.marginDays = 1,
    this.autoSell = true,
    this.items = const {},
    this.insured = false,
  });

  final String origin;
  final String dest;
  final String routeId;

  /// 해로면 배 id, 육로(카라반)면 null.
  final String? shipId;
  final Map<String, int> cargo;
  final SailCrew crew;

  /// 보급품 여유 일수(0~3).
  final int marginDays;

  /// 도착하면 바로 팔기(위탁 판매).
  final bool autoSell;

  /// 이번 항해에 쓰는 블록깨기 공용 아이템(보호막·순풍).
  final Set<SailItemKind> items;

  /// 화물 보험 가입 여부(Lv3부터, 보험료는 출항 때 내요).
  final bool insured;

  int get crates => cargo.values.fold(0, (a, b) => a + b);

  SailPlan copyWith({
    String? routeId,
    String? shipId,
    bool clearShip = false,
    Map<String, int>? cargo,
    SailCrew? crew,
    int? marginDays,
    bool? autoSell,
    Set<SailItemKind>? items,
    bool? insured,
  }) =>
      SailPlan(
        origin: origin,
        dest: dest,
        routeId: routeId ?? this.routeId,
        shipId: clearShip ? null : (shipId ?? this.shipId),
        cargo: cargo ?? this.cargo,
        crew: crew ?? this.crew,
        marginDays: marginDays ?? this.marginDays,
        autoSell: autoSell ?? this.autoSell,
        items: items ?? this.items,
        insured: insured ?? this.insured,
      );
}

class SailSettlement {
  const SailSettlement({
    required this.voyageId,
    required this.arriveMs,
    required this.ledger,
    required this.sold,
    required this.lost,
    required this.reasons,
    required this.autoSold,
    this.contributions = const [],
    this.insurancePremium = 0,
    this.insuranceVerifiedLoss = 0,
    this.insurancePayout = 0,
    this.battleOutcome = '',
    this.battleCargoLossValue = 0,
    this.bounty = 0,
    this.negotiationPaid = 0,
    this.surrenderValue = 0,
  });

  final String voyageId;
  final int arriveMs;
  final SailLedger ledger;
  final Map<String, int> sold;
  final Map<String, int> lost;

  /// "해적 습격으로 후추 8상자를 잃었어요" 같은 사유 목록.
  final List<String> reasons;
  final bool autoSold;

  /// 동료 기여 기록(출항 스냅샷 + 판매 기여). 옛 저장은 빈 목록이에요.
  final List<SailContribution> contributions;

  /// 낸 보험료·검증된 손실·받은 보험 보상(가입 안 했으면 0).
  final int insurancePremium;
  final int insuranceVerifiedLoss;
  final int insurancePayout;

  /// Patch 4B 전투 결과 분리 표시: 무역 손익과 섞지 않아요.
  final String battleOutcome;
  final int battleCargoLossValue;
  final int bounty;
  final int negotiationPaid;
  final int surrenderValue;

  int get net => ledger.net;

  Map<String, dynamic> toJson() => {
        'v': voyageId,
        'at': arriveMs,
        'l': ledger.toJson(),
        's': sold,
        'x': lost,
        'r': reasons,
        'a': autoSold,
        if (contributions.isNotEmpty)
          'ct': [for (final c in contributions) c.toJson()],
        if (insurancePremium != 0) 'ipr': insurancePremium,
        if (insuranceVerifiedLoss != 0) 'ivl': insuranceVerifiedLoss,
        if (insurancePayout != 0) 'ipo': insurancePayout,
        if (battleOutcome.isNotEmpty) 'bo': battleOutcome,
        if (battleCargoLossValue != 0) 'blv': battleCargoLossValue,
        if (bounty != 0) 'bty': bounty,
        if (negotiationPaid != 0) 'npd': negotiationPaid,
        if (surrenderValue != 0) 'svv': surrenderValue,
      };
  factory SailSettlement.fromJson(Map<String, dynamic> j) => SailSettlement(
        voyageId: j['v'] as String,
        arriveMs: (j['at'] as num).toInt(),
        ledger: SailLedger.fromJson(Map<String, dynamic>.from(j['l'] as Map)),
        sold: _intMap(j['s']),
        lost: _intMap(j['x']),
        reasons: [for (final r in (j['r'] as List)) r as String],
        autoSold: j['a'] as bool? ?? true,
        contributions: [
          for (final c in ((j['ct'] as List?) ?? const []))
            SailContribution.fromJson(Map<String, dynamic>.from(c as Map)),
        ],
        insurancePremium: ((j['ipr'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        insuranceVerifiedLoss: ((j['ivl'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        insurancePayout: ((j['ipo'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        battleOutcome: j['bo'] as String? ?? '',
        battleCargoLossValue: ((j['blv'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        bounty: ((j['bty'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        negotiationPaid: ((j['npd'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        surrenderValue: ((j['svv'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
      );
}

class SailVoyage {
  SailVoyage({
    required this.id,
    required this.shipId,
    required this.origin,
    required this.dest,
    required this.routeId,
    required this.cargo,
    required this.cargoCost,
    required this.crew,
    required this.marginDays,
    required this.autoSell,
    required this.launchMs,
    required this.arriveMs,
    required this.baseDays,
    required this.plannedDays,
    required this.actualDays,
    required this.keyframes,
    required this.dayWeather,
    required this.dayRegion,
    required this.events,
    required this.estimate,
    required this.prepaid,
    this.freeDeparture = false,
    this.quizCorrect,
    this.settlement,
    this.items = const [],
    this.taxMul = 1.0,
    this.conflictNote = '',
    this.contributions = const [],
    this.windNote = '',
    this.timeScale = 1.0,
    this.quickTurnaround = false,
    this.fatigueAtLaunch = const {},
    this.insured = false,
    this.insurancePremium = 0,
    this.governmentNote = '',
    this.patrolMul = 1.0,
    this.govTaxMul = 1.0,
    this.encounter,
  });

  final String id;
  final String? shipId;
  final String origin;
  final String dest;
  final String routeId;
  final Map<String, int> cargo;
  final Map<String, int> cargoCost;
  final SailCrew crew;
  final int marginDays;
  final bool autoSell;
  final int launchMs;

  /// 도착 시각. 조우가 멈춘 시간과 전투 지연만큼 뒤로 밀려요(Patch 4B).
  int arriveMs;

  /// 날씨를 빼고 계산한 기본 소요(게임 일).
  final double baseDays;

  /// 계획 일수 = 기본 소요를 올림한 값(예상 정산서·보급품에 써요).
  final int plannedDays;

  /// 날씨·사건까지 반영한 실제 소요. 전투 지연이 더해져요.
  double actualDays;
  List<SailKeyframe> keyframes;
  final List<SailWeather> dayWeather;
  final List<SailRegion> dayRegion;
  List<SailVoyageEvent> events;
  final SailLedger estimate;

  /// 출발할 때 미리 낸 돈(고용 수수료 + 보급품).
  final int prepaid;
  final bool freeDeparture;
  final bool? quizCorrect;
  SailSettlement? settlement;

  /// 이번 항해에 쓴 공용 아이템.
  final List<SailItemKind> items;

  /// 출발 때 정해진 입항세 배율(브랜드 이미지 등급).
  final double taxMul;

  /// 분쟁 인근 항로·우회 메모(없으면 빈 문자열).
  final String conflictNote;

  /// 출항 때 동료 기여 스냅샷(정산서 표시용).
  final List<SailContribution> contributions;

  /// 바람 판정 메모(Lv2부터, 없으면 빈 문자열).
  final String windNote;

  /// 현실 시간 배속(1 = 평소 비동기). 첫 왕복 튜토리얼만 1보다 작아요.
  final double timeScale;

  /// 도착 뒤 쉬지 않고 바로 다시 출항했는지(피로도 가산).
  final bool quickTurnaround;

  /// 출항 때 동료·선원 피로도 스냅샷(직군 id 또는 배 id → 0~100).
  final Map<String, double> fatigueAtLaunch;

  /// 화물 보험 가입 여부와 출항 때 낸 보험료(Patch 3, Lv3부터).
  final bool insured;
  final int insurancePremium;

  /// 출항 때의 정부 세율·민란·순찰 안내(Patch 4A, Lv4부터).
  final String governmentNote;

  /// 출항 때 이 항로의 해적·산적 출몰 배율(정부 순찰·민란 반영).
  /// Patch 4B 조우 전투가 조우 확률·정부군 신호에 이어 써요.
  final double patrolMul;

  /// 출항 때 목적지의 정부 세율 배율(브랜드 배율과 분리).
  final double govTaxMul;

  /// Patch 4B 해적 조우. 탐지·전투·결과를 함께 저장해 앱을 종료해도
  /// 같은 상태로 복원해요. 옛 항해는 null이에요.
  SailPirateEncounter? encounter;

  bool get encounterPending =>
      encounter != null && !encounter!.resolved && settlement == null;

  bool get isCaravan => shipId == null;
  int get crates => cargo.values.fold(0, (a, b) => a + b);

  Map<String, dynamic> toJson() => {
        'id': id,
        'ship': shipId,
        'o': origin,
        'd': dest,
        'r': routeId,
        'c': cargo,
        'cc': cargoCost,
        'crew': crew.toJson(),
        'm': marginDays,
        'as': autoSell,
        'l': launchMs,
        'a': arriveMs,
        'bd': baseDays,
        'pd': plannedDays,
        'ad': actualDays,
        'kf': [for (final k in keyframes) k.toJson()],
        'dw': [for (final w in dayWeather) w.name],
        'dr': [for (final r in dayRegion) r.name],
        'ev': [for (final e in events) e.toJson()],
        'est': estimate.toJson(),
        'pp': prepaid,
        if (freeDeparture) 'freeDeparture': true,
        'qz': quizCorrect,
        'st': settlement?.toJson(),
        if (items.isNotEmpty) 'it': [for (final i in items) i.name],
        if (taxMul != 1.0) 'tm': taxMul,
        if (conflictNote.isNotEmpty) 'cn': conflictNote,
        if (contributions.isNotEmpty)
          'ct': [for (final c in contributions) c.toJson()],
        if (windNote.isNotEmpty) 'wn': windNote,
        if (timeScale != 1.0) 'ts': timeScale,
        if (quickTurnaround) 'qt': true,
        if (fatigueAtLaunch.isNotEmpty) 'fat0': fatigueAtLaunch,
        if (insured) 'ins': true,
        if (insurancePremium != 0) 'ipr': insurancePremium,
        if (governmentNote.isNotEmpty) 'gn': governmentNote,
        if (patrolMul != 1.0) 'pm': patrolMul,
        if (govTaxMul != 1.0) 'gtm': govTaxMul,
        if (encounter != null) 'enc': encounter!.toJson(),
      };

  factory SailVoyage.fromJson(Map<String, dynamic> j) => SailVoyage(
        id: j['id'] as String,
        shipId: j['ship'] as String?,
        origin: j['o'] as String,
        dest: j['d'] as String,
        routeId: j['r'] as String,
        cargo: _intMap(j['c']),
        cargoCost: _intMap(j['cc']),
        crew: SailCrew.fromJson(Map<String, dynamic>.from(j['crew'] as Map)),
        marginDays: (j['m'] as num).toInt(),
        autoSell: j['as'] as bool? ?? true,
        launchMs: (j['l'] as num).toInt(),
        arriveMs: (j['a'] as num).toInt(),
        baseDays: (j['bd'] as num).toDouble(),
        plannedDays: (j['pd'] as num).toInt(),
        actualDays: (j['ad'] as num).toDouble(),
        keyframes: [for (final k in (j['kf'] as List)) SailKeyframe.fromJson(k as List)],
        dayWeather: [for (final w in (j['dw'] as List)) _enumByName(SailWeather.values, w, SailWeather.clear)],
        dayRegion: [for (final r in (j['dr'] as List)) _enumByName(SailRegion.values, r, SailRegion.atlantic)],
        events: [for (final e in (j['ev'] as List)) SailVoyageEvent.fromJson(Map<String, dynamic>.from(e as Map))],
        estimate: SailLedger.fromJson(Map<String, dynamic>.from(j['est'] as Map)),
        prepaid: (j['pp'] as num).toInt(),
        freeDeparture: j['freeDeparture'] == true,
        quizCorrect: j['qz'] as bool?,
        settlement: j['st'] == null ? null : SailSettlement.fromJson(Map<String, dynamic>.from(j['st'] as Map)),
        items: [
          for (final i in ((j['it'] as List?) ?? const []))
            if (SailItemKindText.fromId(i as String) != null) SailItemKindText.fromId(i)!,
        ],
        taxMul: (j['tm'] as num?)?.toDouble() ?? 1.0,
        conflictNote: j['cn'] as String? ?? '',
        contributions: [
          for (final c in ((j['ct'] as List?) ?? const []))
            SailContribution.fromJson(Map<String, dynamic>.from(c as Map)),
        ],
        windNote: j['wn'] as String? ?? '',
        timeScale: ((j['ts'] as num?)?.toDouble() ?? 1.0).clamp(0.05, 1.0).toDouble(),
        quickTurnaround: j['qt'] == true,
        fatigueAtLaunch: _fatigueMap(j['fat0']),
        insured: j['ins'] == true,
        insurancePremium: ((j['ipr'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        governmentNote: j['gn'] as String? ?? '',
        patrolMul: ((j['pm'] as num?)?.toDouble() ?? 1.0).clamp(0.1, 3.0).toDouble(),
        govTaxMul: ((j['gtm'] as num?)?.toDouble() ?? 1.0).clamp(0.1, 3.0).toDouble(),
        encounter: j['enc'] is Map
            ? SailPirateEncounter.fromJson(Map<String, dynamic>.from(j['enc'] as Map))
            : null,
      );
}

/// 지도·HUD가 구독하는 항해 한 척의 "지금" 모습.
class SailVoyageView {
  const SailVoyageView({
    required this.voyage,
    required this.progress,
    required this.x,
    required this.y,
    required this.headingRad,
    required this.region,
    required this.weather,
    required this.revealed,
    required this.remainingMs,
    required this.path,
    required this.kind,
  });

  final SailVoyage voyage;

  /// 0.0(출발) ~ 1.0(도착).
  final double progress;
  final double x;
  final double y;
  final double headingRad;
  final SailRegion region;

  /// 지금 지나는 구간 날씨 → 배경·지도 날씨 애니메이션 트리거.
  final SailWeather weather;

  /// 지금까지 드러난 사건(중간 보고).
  final List<SailVoyageEvent> revealed;
  final int remainingMs;
  final List<({double x, double y})> path;
  final SailRouteKind kind;

  bool get arrived => progress >= 1.0;
}

// ───────────────────────── 흥정 ─────────────────────────

class SailHaggleState {
  const SailHaggleState({
    required this.portId,
    required this.tier,
    required this.status,
    required this.untilDay,
    required this.chance,
    this.message = '',
  });

  final String portId;

  /// 할인율(%) 5·10·15.
  final int tier;
  final SailHaggleStatus status;
  final double untilDay;
  final double chance;
  final String message;

  static const none = SailHaggleState(portId: '', tier: 0, status: SailHaggleStatus.none, untilDay: 0, chance: 0);

  Map<String, dynamic> toJson() => {'p': portId, 't': tier, 's': status.name, 'u': untilDay, 'c': chance, 'm': message};
  factory SailHaggleState.fromJson(Map<String, dynamic> j) => SailHaggleState(
        portId: j['p'] as String,
        tier: (j['t'] as num).toInt(),
        status: _enumByName(SailHaggleStatus.values, j['s'], SailHaggleStatus.none),
        untilDay: (j['u'] as num).toDouble(),
        chance: (j['c'] as num).toDouble(),
        message: (j['m'] as String?) ?? '',
      );
}

// ───────────────────────── 알림·피드 ─────────────────────────

class SailNotice {
  const SailNotice({
    required this.id,
    required this.atMs,
    required this.kind,
    required this.title,
    required this.body,
  });
  final int id;
  final int atMs;
  final SailNoticeKind kind;
  final String title;
  final String body;
}

class SailFeedItem {
  const SailFeedItem(this.atMs, this.text, this.severity);
  final int atMs;
  final String text;
  final int severity;
  Map<String, dynamic> toJson() => {'a': atMs, 't': text, 's': severity};
  factory SailFeedItem.fromJson(Map<String, dynamic> j) =>
      SailFeedItem((j['a'] as num).toInt(), j['t'] as String, (j['s'] as num).toInt());
}

// ───────────────────────── 게임 상태 ─────────────────────────

/// Cash is not evidence of trade profit. Only historic completed voyages
/// have enough structured data to rebuild legacy trade performance.
SailVoyageProgress _recoverVoyageProgress(List<SailVoyage> voyages) {
  final settled = voyages.where((voyage) => voyage.settlement != null).toList()
    ..sort((a, b) => a.arriveMs.compareTo(b.arriveMs));
  var progress = const SailVoyageProgress(rulesVersion: 1);
  for (final voyage in settled) {
    progress = progress.record(sailSettledTradeNet(voyage, voyage.settlement!));
  }
  return progress;
}

/// Warehouse shipments keep surviving costs in stock until the goods sell.
int sailSettledTradeNet(SailVoyage voyage, SailSettlement settlement) {
  // 전투 현상금·협상금은 무역 손익이 아니에요(Patch 4B 분리).
  final battleAdjust = settlement.negotiationPaid - settlement.bounty;
  if (settlement.autoSold) return settlement.net + battleAdjust;
  var lostCost = 0, remaining = 0;
  for (final entry in voyage.cargo.entries) {
    if (entry.value <= 0) continue;
    final lost = (settlement.lost[entry.key] ?? 0).clamp(0, entry.value);
    final kept = entry.value - lost;
    remaining += kept;
    final cost = voyage.cargoCost[entry.key] ?? 0;
    lostCost += cost - (cost * kept / entry.value).round();
  }
  // Freight is allocated to survivors by settlement, so only expense it here
  // if nothing remains with which to carry it.
  // 보험료는 쓴 돈, 보험 보상은 받은 돈이라 창고 보관 항해에서도
  // 실현 손익에 넣어요(보상은 검증된 습격·폭풍 손실만이에요).
  final insuranceNet = settlement.insurancePayout - settlement.insurancePremium;
  // Warehouse voyages already exclude battle rewards and negotiation fees
  // from this trade-only calculation. Lost cargo is charged exactly once.
  final uncapitalizedFreight = remaining == 0
      ? settlement.ledger.totalCost - settlement.ledger.costOf('cargo') -
          settlement.insurancePremium - settlement.negotiationPaid
      : 0;
  return -lostCost - uncapitalizedFreight + insuranceNet;
}

class SailState {
  SailState({
    required this.seed,
    required this.seasonNo,
    required this.seasonStartMs,
    required this.lastSeenMs,
    required this.gold,
    required this.ships,
    required this.warehouses,
    required this.market,
    required this.trust,
    required this.partners,
    required this.posts,
    required this.rumors,
    required this.voyages,
    int? seaDepartures,
    required this.haggle,
    required this.haggleLocks,
    required this.feed,
    this.warpMs = 0,
    this.debt = 0,
    this.trades = 0,
    this.quizRight = 0,
    this.quizTried = 0,
    Map<String, int?>? estimateQuizAttempts,
    this.haggleTries = 0,
    this.nextId = 1,
    this.dailyReport = true,
    this.ended = false,
    this.clockRewound = false,
    Map<String, List<double>>? saleHeat,
    this.conflictsOn = false,
    this.brand = kSailBrandStart,
    Map<String, SailConflictChoice>? conflictChoices,
    Map<String, double>? advisorUntil,
    Set<String>? townBooks,
    Map<String, num>? merchantTrust,
    Map<String, int>? merchantOrders,
    Map<String, int>? merchantAnswers,
    Set<String>? lodgingRead,
    Map<String, int>? lodgingUsage,
    int? lodgingHelpDay,
    SailVoyageProgress? voyageProgress,
    this.onboardStep = -1,
    Set<String>? hiredCompanions,
    Map<String, int>? restBonus,
    Map<String, double>? companionFatigue,
    Map<String, double>? crewFatigue,
    Map<String, double>? premiumDemandResidual,
    this.seasonStartAssets,
    int? fatigueClockMs,
    this.lodgingRestUntilDay = -1,
    List<SailLevelRecord>? levelRecords,
    this.bankruptcyCount = 0,
    Set<String>? governmentApplied,
    this.autoBattleMode = SailAutoBattleMode.balanced,
    List<String>? battlePartyIds,
    Map<String, int>? pirateWinsByGroup,
    this.seasonBountyTotal = 0,
    this.pirateEncountersResolved = 0,
    SailRoleBaseState? roleBase,
  })  : estimateQuizAttempts = estimateQuizAttempts ?? <String, int?>{},
        hiredCompanions = hiredCompanions ?? <String>{},
        restBonus = restBonus ?? <String, int>{},
        companionFatigue = companionFatigue ?? <String, double>{},
        crewFatigue = crewFatigue ?? <String, double>{},
        premiumDemandResidual = premiumDemandResidual ?? <String, double>{},
        voyageProgress = voyageProgress ?? _recoverVoyageProgress(voyages),
        seaDepartures = seaDepartures ?? voyages.where((v) => !v.isCaravan).length,
        saleHeat = saleHeat ?? <String, List<double>>{},
        conflictChoices = conflictChoices ?? <String, SailConflictChoice>{},
        advisorUntil = advisorUntil ?? <String, double>{},
        townBooks = townBooks ?? <String>{},
        merchantTrust = merchantTrust ?? <String, num>{},
        merchantOrders = merchantOrders ?? <String, int>{},
        merchantAnswers = merchantAnswers ?? <String, int>{},
        lodgingRead = lodgingRead ?? <String>{},
        lodgingUsage = lodgingUsage ?? <String, int>{},
        lodgingHelpDay = lodgingHelpDay ?? -1,
        fatigueClockMs = fatigueClockMs ?? lastSeenMs,
        levelRecords = levelRecords ?? <SailLevelRecord>[],
        governmentApplied = governmentApplied ?? <String>{},
        battlePartyIds = battlePartyIds ?? <String>[],
        pirateWinsByGroup = pirateWinsByGroup ?? <String, int>{},
        roleBase = roleBase ?? const SailRoleBaseState();

  final Set<String> townBooks;
  final Map<String, num> merchantTrust;
  final Map<String, int> merchantOrders;
  /// First choice for the current checkout (-1 means skipped).
  final Map<String, int> merchantAnswers;
  final Set<String> lodgingRead;
  final Map<String, int> lodgingUsage;
  int lodgingHelpDay;
  SailVoyageProgress voyageProgress;

  /// 첫 항해 안내 단계: -1 안내 없음(예전 저장본), 0 매입 → 1 소문·시세 → 2 출항 → 3 도착 정산, 4 이상 끝남/건너뜀.
  int onboardStep;

  /// C등급으로 고용한 숙소 동료(직군 id).
  final Set<String> hiredCompanions;

  /// 항해 id → 옛 푹 쉰 선원 보너스(%). Patch 1부터 현금 보너스는 지급하지
  /// 않고, 진행 중이던 옛 항해의 `rb`를 읽어 도착 때 제거만 해요.
  final Map<String, int> restBonus;

  /// 동료 직군 id → 개인 피로도(0~100). 없으면 0(정상)이에요.
  /// Patch 2부터 항해 정산 때 쌓이고 정박·숙소 휴식으로 회복해요.
  final Map<String, double> companionFatigue;

  /// 피로도 회복을 마지막으로 계산한 시각(ms). 옛 저장은 lastSeenMs예요.
  int fatigueClockMs;

  /// 숙소 휴식이 이어지는 게임 날짜(그날까지 회복이 빨라요). -1이면 없음.
  double lodgingRestUntilDay;

  /// 배 id → 선원 전체 피로도(0~100). 없으면 0(정상)이에요.
  final Map<String, double> crewFatigue;

  /// 항구|품목|가격대 → 프리미엄 판매 소수 수요 잔량(0 이상 1 미만).
  final Map<String, double> premiumDemandResidual;

  /// 시즌 시작 순자산(시작 금화 + 배 되팔 값 − 이월 빚). 옛 저장은 null이라
  /// 엔진이 기본 시작 자산으로 계산해요. 빚을 이월한 시즌에서 같은 빚이
  /// 두 시즌 등급에 중복 반영되지 않게 해요.
  int? seasonStartAssets;

  /// 레벨 클리어 기록(로컬 개방 즉시 남기고, 서버 확정은 상태로 나눠요).
  final List<SailLevelRecord> levelRecords;

  /// 파산 재시작 횟수(Lv4). 동료·학습 기록·열린 레벨은 유지돼요.
  int bankruptcyCount;

  /// 시작 효과를 이미 적용한 정부 사건 id(Patch 4A). 민란 신뢰도
  /// 변화와 시작 안내를 한 번만 적용해요.
  final Set<String> governmentApplied;

  /// Patch 4B 자동전투 태도. 직접 지휘면 조우가 멈춰 기다려요.
  SailAutoBattleMode autoBattleMode;

  /// 투입 동료 4명 선택(직군 id). 비어 있으면 기본 조합이에요.
  List<String> battlePartyIds;

  /// 해적단별 승리 횟수(반복 현상금 감소용, 시즌마다 초기화).
  final Map<String, int> pirateWinsByGroup;

  /// 이번 시즌 받은 현상금 합계(상한 적용용).
  int seasonBountyTotal;

  /// 지금까지 해결한 조우 수(첫 조우 튜토리얼 손실 상한용).
  int pirateEncountersResolved;

  /// Patch 5 역할 콘텐츠 거점 상태. Lv4 클리어 + 서버 검증 전에는
  /// 시작할 수 없고, 옛 저장은 시작 전 준비 상태로 읽혀요.
  SailRoleBaseState roleBase;

  int seed;
  int seasonNo;
  int seasonStartMs;
  int lastSeenMs;

  /// 개발자 시간 가속으로 더한 가상 시간(ms).
  int warpMs;
  int gold;

  /// 은행 빚(이자 포함 갚을 돈).
  int debt;
  List<SailShip> ships;
  Map<String, Map<String, SailLot>> warehouses;
  Map<String, Map<String, SailMarketCell>> market;
  Map<String, num> trust;

  /// 항구별로 거래해 본 품목(경쟁 항구 신뢰도 계산용).
  Map<String, Set<String>> partners;

  /// 상관(거래소)을 연 항구.
  Set<String> posts;
  Map<String, SailRumor> rumors;
  List<SailVoyage> voyages;
  int seaDepartures;
  SailHaggleState haggle;
  Map<String, double> haggleLocks;
  List<SailFeedItem> feed;
  int trades;
  int quizRight;
  int quizTried;
  /// First estimate quiz selection by numeric ledger; null means revealed
  /// without answering. Cleared by a committed departure or new season.
  final Map<String, int?> estimateQuizAttempts;
  int haggleTries;
  int nextId;
  bool dailyReport;
  bool ended;

  /// 마지막 동기화 때 시계가 거꾸로 간 것을 감지했는지(UI 안내용).
  bool clockRewound;

  /// 비싸게 내놓은 연속 시도(항구|품목 → [마지막 게임일, 횟수]). 같은 물건을 계속 비싸게 내놓으면 손님이 줄어요.
  Map<String, List<double>> saleHeat;

  /// 지역 분쟁 이벤트를 켤지(새 게임은 켜요. 1차 단위 테스트의 독립 재계산 기준은 꺼진 상태).
  bool conflictsOn;

  /// 브랜드 이미지(0~100).
  int brand;

  /// 분쟁 id → 내가 고른 기업 결정.
  Map<String, SailConflictChoice> conflictChoices;

  /// 전문가(SailAdvisor.name) → 고용이 끝나는 게임일.
  Map<String, double> advisorUntil;

  int get seasonEndMs => seasonStartMs + kSailSeasonRealMs;

  SailMarketCell cell(String port, String good) => market[port]?[good] ?? SailMarketCell.zero;

  SailLot lot(String port, String good) => warehouses[port]?[good] ?? SailLot(0, 0);

  Map<String, dynamic> toJson() => {
        'v': 1,
        'seed': seed,
        'season': seasonNo,
        'start': seasonStartMs,
        'seen': lastSeenMs,
        'warp': warpMs,
        'gold': gold,
        'voyageProgress': voyageProgress.toJson(),
        if (townBooks.isNotEmpty) 'townBooks': townBooks.toList(),
        if (merchantTrust.isNotEmpty) 'merchantTrust': merchantTrust,
      if (merchantOrders.isNotEmpty) 'merchantOrders': merchantOrders,
      if (merchantAnswers.isNotEmpty) 'merchantAnswers': merchantAnswers,
      if (lodgingRead.isNotEmpty) 'lodgingRead': lodgingRead.toList(),
      if (lodgingUsage.isNotEmpty) 'lodgingUsage': lodgingUsage,
      if (lodgingHelpDay >= 0) 'lodgingHelpDay': lodgingHelpDay,
        if (onboardStep >= 0) 'ob': onboardStep,
        if (hiredCompanions.isNotEmpty) 'hc': hiredCompanions.toList(),
        if (restBonus.isNotEmpty) 'rb': restBonus,
        if (companionFatigue.isNotEmpty) 'cfat': companionFatigue,
        if (crewFatigue.isNotEmpty) 'sfat': crewFatigue,
        if (premiumDemandResidual.isNotEmpty) 'pdr': premiumDemandResidual,
        if (seasonStartAssets != null) 'ssa': seasonStartAssets,
        'fclk': fatigueClockMs,
        if (lodgingRestUntilDay >= 0) 'lrest': lodgingRestUntilDay,
        'debt': debt,
        'ships': [for (final s in ships) s.toJson()],
        'wh': {
          for (final p in warehouses.entries)
            p.key: {for (final g in p.value.entries) if (g.value.qty > 0) g.key: g.value.toJson()},
        },
        'mk': {
          for (final p in market.entries) p.key: {for (final g in p.value.entries) g.key: g.value.toJson()},
        },
        'trust': trust,
        'partners': {for (final e in partners.entries) e.key: e.value.toList()},
        'posts': posts.toList(),
        'rumors': {for (final e in rumors.entries) e.key: e.value.toJson()},
        'voy': [for (final v in voyages) v.toJson()],
        'seaDepartures': seaDepartures,
        'hg': haggle.toJson(),
        'hl': haggleLocks,
        'feed': [for (final f in feed) f.toJson()],
        'trades': trades,
        'qr': quizRight,
        'qt': quizTried,
        if (estimateQuizAttempts.isNotEmpty) 'qa': estimateQuizAttempts,
        'ht': haggleTries,
        'nid': nextId,
        'daily': dailyReport,
        'ended': ended,
        if (saleHeat.isNotEmpty) 'sh': saleHeat,
        'cf': conflictsOn,
        'br': brand,
        if (conflictChoices.isNotEmpty) 'cc': {for (final e in conflictChoices.entries) e.key: e.value.name},
        if (advisorUntil.isNotEmpty) 'au': advisorUntil,
        if (levelRecords.isNotEmpty)
          'lr': [for (final r in levelRecords) r.toJson()],
        if (bankruptcyCount != 0) 'bkc': bankruptcyCount,
        if (governmentApplied.isNotEmpty)
          'gov': governmentApplied.toList(),
        'abm': autoBattleMode.name,
        if (battlePartyIds.isNotEmpty) 'bparty': battlePartyIds,
        if (pirateWinsByGroup.isNotEmpty) 'pwins': pirateWinsByGroup,
        if (seasonBountyTotal != 0) 'sbty': seasonBountyTotal,
        if (pirateEncountersResolved != 0) 'penc': pirateEncountersResolved,
        if (roleBase.started) 'role': roleBase.toJson(),
      };

  factory SailState.fromJson(Map<String, dynamic> j) => SailState(
        seed: (j['seed'] as num).toInt(),
        seasonNo: (j['season'] as num).toInt(),
        seasonStartMs: (j['start'] as num).toInt(),
        lastSeenMs: (j['seen'] as num).toInt(),
        warpMs: (j['warp'] as num?)?.toInt() ?? 0,
        gold: (j['gold'] as num).toInt(),
        voyageProgress: j['voyageProgress'] is Map
            ? SailVoyageProgress.fromJson(Map<String, dynamic>.from(j['voyageProgress'] as Map))
            : null,
        townBooks: {for (final b in (j['townBooks'] as List? ?? const [])) if (b is String) b},
        merchantTrust: _trustMap(j['merchantTrust']),
        merchantOrders: _intMap(j['merchantOrders']),
        merchantAnswers: _intMap(j['merchantAnswers']),
      lodgingRead: (j['lodgingRead'] as List?)?.whereType<String>().toSet(),
      lodgingUsage: _intMap(j['lodgingUsage']),
      lodgingHelpDay: (j['lodgingHelpDay'] as num?)?.toInt(),
        onboardStep: (j['ob'] as num?)?.toInt() ?? -1,
        hiredCompanions: (j['hc'] as List?)?.whereType<String>().toSet(),
        restBonus: _intMap(j['rb']),
        companionFatigue: _fatigueMap(j['cfat']),
        crewFatigue: _fatigueMap(j['sfat']),
        premiumDemandResidual: _residualMap(j['pdr']),
        seasonStartAssets: (j['ssa'] as num?)?.toInt(),
        fatigueClockMs: (j['fclk'] as num?)?.toInt(),
        lodgingRestUntilDay: (j['lrest'] as num?)?.toDouble() ?? -1,
        debt: (j['debt'] as num?)?.toInt() ?? 0,
        ships: [for (final s in (j['ships'] as List)) SailShip.fromJson(Map<String, dynamic>.from(s as Map))],
        warehouses: {
          for (final p in ((j['wh'] as Map?) ?? const {}).entries)
            p.key as String: {
              for (final g in (p.value as Map).entries)
                g.key as String: SailLot.fromJson(Map<String, dynamic>.from(g.value as Map)),
            },
        },
        market: {
          for (final p in ((j['mk'] as Map?) ?? const {}).entries)
            p.key as String: {
              for (final g in (p.value as Map).entries)
                g.key as String: SailMarketCell.fromJson(Map<String, dynamic>.from(g.value as Map)),
            },
        },
        trust: _trustMap(j['trust']),
        partners: {
          for (final e in ((j['partners'] as Map?) ?? const {}).entries)
            e.key as String: {for (final g in (e.value as List)) g as String},
        },
        posts: {for (final p in ((j['posts'] as List?) ?? const [])) p as String},
        rumors: {
          for (final e in ((j['rumors'] as Map?) ?? const {}).entries)
            e.key as String: SailRumor.fromJson(Map<String, dynamic>.from(e.value as Map)),
        },
        voyages: [for (final v in ((j['voy'] as List?) ?? const [])) SailVoyage.fromJson(Map<String, dynamic>.from(v as Map))],
        seaDepartures: (j['seaDepartures'] as num?)?.toInt(),
        haggle: j['hg'] == null
            ? SailHaggleState.none
            : SailHaggleState.fromJson(Map<String, dynamic>.from(j['hg'] as Map)),
        haggleLocks: {
          for (final e in ((j['hl'] as Map?) ?? const {}).entries) e.key as String: (e.value as num).toDouble(),
        },
        feed: [for (final f in ((j['feed'] as List?) ?? const [])) SailFeedItem.fromJson(Map<String, dynamic>.from(f as Map))],
        trades: (j['trades'] as num?)?.toInt() ?? 0,
        quizRight: (j['qr'] as num?)?.toInt() ?? 0,
        quizTried: (j['qt'] as num?)?.toInt() ?? 0,
        estimateQuizAttempts: {
          if (j['qa'] is Map)
            for (final e in (j['qa'] as Map).entries)
              if (e.key is String && (e.value == null || e.value is int))
                e.key as String: e.value as int?,
        },
        haggleTries: (j['ht'] as num?)?.toInt() ?? 0,
        nextId: (j['nid'] as num?)?.toInt() ?? 1,
        dailyReport: j['daily'] as bool? ?? true,
        ended: j['ended'] as bool? ?? false,
        saleHeat: {
          for (final e in ((j['sh'] as Map?) ?? const {}).entries)
            e.key as String: [for (final x in (e.value as List)) (x as num).toDouble()],
        },
        // 예전 저장본(키 없음)은 분쟁 이벤트를 켜요.
        conflictsOn: j['cf'] as bool? ?? true,
        brand: ((j['br'] as num?)?.toInt() ?? kSailBrandStart).clamp(0, 100).toInt(),
        conflictChoices: {
          for (final e in ((j['cc'] as Map?) ?? const {}).entries)
            e.key as String: _enumByName(SailConflictChoice.values, e.value, SailConflictChoice.neutral),
        },
        advisorUntil: {
          for (final e in ((j['au'] as Map?) ?? const {}).entries) e.key as String: (e.value as num).toDouble(),
        },
        levelRecords: [
          for (final r in ((j['lr'] as List?) ?? const []))
            if (r is Map) SailLevelRecord.fromJson(Map<String, dynamic>.from(r)),
        ],
        bankruptcyCount: ((j['bkc'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        governmentApplied:
            (j['gov'] as List?)?.whereType<String>().toSet(),
        autoBattleMode: _enumByName(SailAutoBattleMode.values, j['abm'],
            SailAutoBattleMode.balanced),
        battlePartyIds:
            (j['bparty'] as List?)?.whereType<String>().toList(),
        pirateWinsByGroup: _intMap(j['pwins']),
        seasonBountyTotal:
            ((j['sbty'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        pirateEncountersResolved:
            ((j['penc'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        roleBase: j['role'] is Map
            ? SailRoleBaseState.fromJson(
                Map<String, dynamic>.from(j['role'] as Map))
            : null,
      );
}

/// 위험 발현 사건인지(해적·산적·폭풍·모래폭풍·눈보라) — 경고음·강한 연출 트리거.
bool sailIsDangerEvent(SailVoyageEvent e) =>
    e.type == SailVoyageEventType.pirateAttack ||
    e.type == SailVoyageEventType.banditAttack ||
    e.type == SailVoyageEventType.storm ||
    e.type == SailVoyageEventType.sandstorm ||
    e.type == SailVoyageEventType.snowstorm;
