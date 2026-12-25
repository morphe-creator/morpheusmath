/// 항해 한 번을 출발 순간에 끝까지 미리 계산해요(결정론적).
///
/// 날씨·습격·검문 결과가 시드로 정해지므로, 출발할 때 도착 시각과
/// 사건 시각을 모두 알 수 있어요 → 휴대폰 알림을 정확히 예약하고,
/// 앱을 꺼 두어도 다시 켜면 그 시각에 맞춰 사건이 "드러나요".
library;

import 'dart:math' as math;

import 'sail_core.dart';
import 'sail_models.dart';
import 'sail_types.dart';
import 'sail_world.dart';

/// 운송 수단(배 또는 카라반) 성능.
class SailTransport {
  const SailTransport({
    required this.caravan,
    required this.label,
    required this.speed,
    required this.upkeep,
    required this.defense,
    required this.taxBase,
    required this.capacity,
    required this.minCrew,
    required this.maxCrew,
    required this.maxGuards,
  });

  final bool caravan;
  final String label;
  final double speed;
  final int upkeep;
  final int defense;
  final int taxBase;
  final int capacity;
  final int minCrew;
  final int maxCrew;
  final int maxGuards;

  factory SailTransport.ship(SailShip ship) {
    final t = sailShipType(ship.typeId);
    return SailTransport(
      caravan: false,
      label: '${t.name} \'${ship.name}\'',
      speed: t.speed,
      upkeep: t.upkeep,
      defense: t.defense,
      taxBase: t.taxBase,
      capacity: t.capacity,
      minCrew: t.minCrew,
      maxCrew: t.maxCrew,
      maxGuards: t.maxGuards,
    );
  }

  static const caravanSpec = SailTransport(
    caravan: true,
    label: '카라반(낙타 대상)',
    speed: 1.0,
    upkeep: 0,
    defense: 0,
    taxBase: kSailCaravanTaxBase,
    capacity: 100000,
    minCrew: 0,
    maxCrew: 0,
    maxGuards: kSailCaravanMaxGuards,
  );

  /// 최소 인원보다 많은 선원 1명마다 +2%.
  double effectiveSpeed(SailCrew crew) {
    if (caravan) return 1.0;
    final extra = math.max(0, crew.sailors - minCrew);
    return speed * (1 + 0.02 * extra);
  }
}

/// 날씨 없이 계산한 기본 소요(게임 일).
double sailBaseDays(SailRoute route, SailTransport t, SailCrew crew) {
  final perDay = route.kind == SailRouteKind.sea
      ? kSailSeaDegPerDay * t.effectiveSpeed(crew)
      : kSailLandDegPerDay;
  return math.max(0.5, route.length / perDay);
}

int sailPlannedDays(double baseDays) => math.max(1, baseDays.ceil());

/// 보급품을 먹는 사람 수(카라반은 몰이꾼 식량이 운임에 들어 있어 호위병·길잡이만).
int sailSupplyPersons(SailTransport t, SailCrew crew) =>
    t.caravan ? crew.guards + crew.navigators : crew.persons;

int sailHireFee(SailCrew c) =>
    c.sailors * kSailSailor.hireFee + c.navigators * kSailNavigator.hireFee + c.guards * kSailGuard.hireFee;

int sailWagePerDay(SailCrew c) =>
    c.sailors * kSailSailor.wagePerDay + c.navigators * kSailNavigator.wagePerDay + c.guards * kSailGuard.wagePerDay;

int sailPortTax(String portId, SailTransport t) => (t.taxBase * sailPort(portId).taxMul).round();

/// 출발할 때 미리 내는 돈(고용 수수료 + 보급품).
int sailPrepaid(SailTransport t, SailCrew crew, int plannedDays, int marginDays) =>
    sailHireFee(crew) + sailSupplyPersons(t, crew) * kSailSupplyPerPersonDay * (plannedDays + marginDays);

String _goodsText(Map<String, int> m) => [
      for (final e in m.entries)
        if (e.value > 0) '${sailGood(e.key).name} ${e.value}상자',
    ].join(', ');

/// 비용 줄(예상·실제 공용).
List<SailLedgerLine> sailCostLines({
  required String dest,
  required SailRoute route,
  required SailTransport t,
  required SailCrew crew,
  required Map<String, int> cargo,
  required int cargoCostTotal,
  required int billedDays,
  required int prepaidDays,
  bool includeCargo = true,
  bool freeDeparture = false,
  int emergency = 0,
  int customs = 0,
  int bonus = 0,
  double taxMul = 1.0,
  bool tollOn = true,
}) {
  final crates = cargo.values.fold(0, (a, b) => a + b);
  final persons = sailSupplyPersons(t, crew);
  final lines = <SailLedgerLine>[
    if (includeCargo && crates > 0)
      SailLedgerLine('cargo', '화물 매입가(원가)', cargoCostTotal, _goodsText(cargo)),
    if (crew.persons > 0)
      SailLedgerLine(
        'hire',
        t.caravan ? '호위병·길잡이 고용 수수료' : '선원 고용 수수료',
        freeDeparture ? 0 : sailHireFee(crew),
        freeDeparture ? '첫 출항 지원' : [
          if (crew.sailors > 0) '선원 ${crew.sailors}명×${kSailSailor.hireFee}',
          if (crew.navigators > 0) '${t.caravan ? '길잡이' : '항해사'} ${crew.navigators}명×${kSailNavigator.hireFee}',
          if (crew.guards > 0) '호위병 ${crew.guards}명×${kSailGuard.hireFee}',
        ].join(' + '),
      ),
    if (crew.persons > 0)
      SailLedgerLine(
        'wages',
        '급여',
        sailWagePerDay(crew) * billedDays,
        '(${[
          if (crew.sailors > 0) '선원 ${crew.sailors}×${kSailSailor.wagePerDay}',
          if (crew.navigators > 0) '${t.caravan ? '길잡이' : '항해사'} ${crew.navigators}×${kSailNavigator.wagePerDay}',
          if (crew.guards > 0) '호위병 ${crew.guards}×${kSailGuard.wagePerDay}',
        ].join(' + ')}) × $billedDays일',
      ),
    if (persons > 0)
      SailLedgerLine('supplies', '보급품(식량·물)', freeDeparture ? 0 : persons * kSailSupplyPerPersonDay * prepaidDays,
          freeDeparture ? '첫 출항 지원' : '$persons명 × $kSailSupplyPerPersonDay두캇 × $prepaidDays일'),
    if (!t.caravan) SailLedgerLine('upkeep', '선박 운항비(정비)', t.upkeep * billedDays, '${t.upkeep}두캇 × $billedDays일'),
    if (t.caravan)
      SailLedgerLine('caravan', '카라반 운임', kSailCaravanBaseFee + crates * kSailCaravanPerCrateDay * billedDays,
          '$kSailCaravanBaseFee + $crates상자 × $kSailCaravanPerCrateDay두캇 × $billedDays일'),
    if (tollOn && route.tollPerCrate > 0 && crates > 0)
      SailLedgerLine('toll', '국경 통행세', route.tollPerCrate * crates, '${route.tollPerCrate}두캇 × $crates상자'),
    SailLedgerLine(
        'tax',
        '${sailPort(dest).name} 입항세${taxMul == 1.0 ? '' : ' (세율 ×${taxMul.toStringAsFixed(2)})'}',
        taxMul == 1.0 ? sailPortTax(dest, t) : (sailPortTax(dest, t) * taxMul).round(),
        taxMul == 1.0 ? '' : '브랜드·정부 세율 사건 반영'),
    if (emergency > 0) SailLedgerLine('emergency', '비상 보급품(2배 값)', emergency),
    if (customs > 0) SailLedgerLine('customs', '관세 검문 추가 세금', customs),
    if (bonus > 0) SailLedgerLine('bonus', '호위병 포상금', bonus),
  ];
  return lines;
}

/// 습격 확률(호위병·선체 방어로 줄어요). [raidScale]은 레벨별 약한 해적
/// 배율이에요(Lv1 0, Lv2 0.35, Lv3 0.7, Lv4 1).
double sailRaidChance(SailRoute route, SailCrew crew, SailTransport t, SailNews? news,
    {double raidScale = 1.0}) {
  final mitig = math.max(0.3, 1 - 0.1 * crew.guards - 0.08 * t.defense);
  return (route.raidRisk * raidScale * (news?.raidFactor(route) ?? 1.0) * mitig)
      .clamp(0.0, 0.95)
      .toDouble();
}

/// 습격을 막아 낼 확률. [bonus]는 라시드 기여·선원 피로도 보정이에요.
double sailDefendChance(SailCrew crew, SailTransport t, {double bonus = 0}) =>
    (0.1 + 0.12 * crew.guards + 0.1 * t.defense + bonus).clamp(0.0, 0.9).toDouble();

/// 막지 못했을 때 빼앗기는 화물 비율. [cap]은 레벨별 손실 상한이에요.
double sailRaidLossRate(SailCrew crew, SailTransport t, {double cap = 1.0}) =>
    math.min(cap, math.max(0.1, 0.4 - 0.03 * crew.guards - 0.03 * t.defense));

/// 관세 검문 확률. 정부 세금 변수가 잠긴 레벨에서는 중립(0)이에요.
/// [patrolMul]은 정부 순찰·민란 배율이에요(Patch 4A: 순찰이 강하면
/// 검문이 늘고, 민란으로 통제가 무너지면 줄어요).
double sailCustomsChance(SailRoute route, SailNews? news,
        {bool customsOn = true, double patrolMul = 1.0}) =>
    customsOn
        ? (route.customsRisk *
                (news?.type == SailNewsType.war ? 1.5 : 1.0) *
                patrolMul)
            .clamp(0.0, 0.95)
            .toDouble()
        : 0.0;

/// 폭풍 하루 화물 손상 비율(항해사 1명당 30%씩 줄어요).
double sailStormDamageRate(int navigators) => 0.06 * (1 - 0.3 * navigators.clamp(0, kSailMaxNavigators));

class SailScript {
  SailScript({
    required this.baseDays,
    required this.plannedDays,
    required this.actualDays,
    required this.keyframes,
    required this.dayWeather,
    required this.dayRegion,
    required this.events,
    required this.remaining,
    required this.lost,
    required this.emergency,
    required this.customs,
    required this.bonus,
    this.encounterAtProgress,
    this.encounterDayOffset,
  });

  final double baseDays;
  final int plannedDays;
  final double actualDays;
  final List<SailKeyframe> keyframes;
  final List<SailWeather> dayWeather;
  final List<SailRegion> dayRegion;
  final List<SailVoyageEvent> events;
  final Map<String, int> remaining;
  final Map<String, int> lost;
  final int emergency;
  final int customs;
  final int bonus;

  /// Patch 4B 조우 탐지 지점(진행률·출발 뒤 게임일). 조우가 없으면 null.
  final double? encounterAtProgress;
  final double? encounterDayOffset;

  int get billedDays => math.max(1, actualDays.ceil());
}

Map<String, int> _takeCrates(Map<String, int> cargo, int n) {
  final taken = <String, int>{};
  var left = n;
  while (left > 0) {
    String? best;
    for (final e in cargo.entries) {
      if (e.value > 0 && (best == null || e.value > cargo[best]!)) best = e.key;
    }
    if (best == null) break;
    cargo[best] = cargo[best]! - 1;
    taken[best] = (taken[best] ?? 0) + 1;
    left--;
  }
  return taken;
}

/// 항해 한 번 전체를 계산해요.
SailScript sailSimulateVoyage({
  required int seed,
  required String voyageId,
  required SailRoute route,
  required String from,
  required String to,
  required double launchDay,
  required int launchMs,
  required SailTransport t,
  required SailCrew crew,
  required Map<String, int> cargo,
  required int cargoCostTotal,
  required int marginDays,
  double daysMul = 1.0,
  double raidAdd = 0.0,
  double damageMul = 1.0,
  /// 선원 동료(적재 관리)의 폭풍 화물 피해 배율.
  double stormDamageMul = 1.0,
  /// Patch 2 레벨 중립화: 날씨·뉴스·습격·검문을 끄거나 약하게 해요.
  bool weatherOn = true,
  bool newsOn = true,
  double raidScale = 1.0,
  double raidLossCap = 1.0,
  bool customsOn = true,
  double defendBonus = 0.0,
  /// Patch 4A 정부 순찰·민란: 해적·산적 출몰 배율과 관세 검문 배율.
  /// Patch 4B 조우 전투도 같은 배율로 조우를 판정해요.
  double raidMul = 1.0,
  double customsMul = 1.0,
  /// Patch 4B: 습격을 즉시 손실로 확정하지 않고 해적 조우 탐지
  /// 사건으로 멈춰요. 선택·전투 결과는 엔진이 도착 정산 전에 반영해요.
  bool encounterMode = false,
}) {
  final vk = sailHash(voyageId);
  final base = daysMul == 1.0 ? sailBaseDays(route, t, crew) : math.max(0.5, sailBaseDays(route, t, crew) * daysMul);
  final shieldNote = damageMul < 1 ? ' (항해 보호막이 피해를 절반으로 줄였어요)' : '';
  final planned = sailPlannedDays(base);
  final regions = route.regionsFrom(from);
  final news = newsOn ? sailNewsAt(seed, launchDay) : null;
  final remaining = Map<String, int>.from(cargo);
  final lost = <String, int>{};
  final events = <SailVoyageEvent>[];
  final keyframes = <SailKeyframe>[const SailKeyframe(0, 0)];
  final dayWeather = <SailWeather>[];
  final dayRegion = <SailRegion>[];
  int atMs(double d) => launchMs + (d * kSailMsPerGameDay).round();
  var evN = 0;
  void add(SailVoyageEventType type, double d, String text,
      {SailWeather? w, Map<String, int> lostNow = const {}, int amount = 0, double delay = 0}) {
    events.add(SailVoyageEvent(
      id: '$voyageId-e${evN++}',
      type: type,
      dayOffset: d,
      atMs: atMs(d),
      weather: w,
      lost: lostNow,
      amount: amount,
      delayDays: delay,
      text: text,
    ));
  }

  final unit = t.caravan ? '카라반' : '배';
  add(SailVoyageEventType.depart, 0, '${t.label}이(가) ${sailPort(from).name}을(를) 떠났어요.');

  // 습격·검문 판정(출발 순간 정해져요).
  final raidBase = sailRaidChance(route, crew, t, news, raidScale: raidScale);
  final raidP = raidScale == 0
      ? 0.0
      : (raidBase * raidMul + raidAdd).clamp(0.0, 0.95).toDouble();
  final raidHappens = raidP > 0 && sailRand(seed, [vk, 401]) < raidP;
  final raidAt = 0.2 + 0.6 * sailRand(seed, [vk, 402]);
  final defended = sailRand(seed, [vk, 403]) < sailDefendChance(crew, t, bonus: defendBonus);
  final customsHappens = customsOn &&
      route.customsRisk > 0 &&
      sailRand(seed, [vk, 404]) <
          sailCustomsChance(route, news,
              customsOn: customsOn, patrolMul: customsMul);
  const customsAt = 0.5;

  var day = 0.0;
  var progress = 0.0;
  var left = base; // 남은 "보통 날" 수
  var i = 0;
  var sawTail = false, sawHead = false, sawFog = false, sawRain = false;
  var raidDone = !raidHappens, customsDone = !customsHappens;
  var customs = 0, bonus = 0;
  double? encounterDay;
  while (left > 1e-9 && i < 400) {
    final regionIdx = math.min(regions.length - 1, (progress * regions.length).floor());
    final region = regions[regionIdx];
    final absDay = (launchDay + day).floor();
    final w = sailWeatherAt(seed, region, absDay,
        stormExposure: route.stormExposure, weatherRiskOn: weatherOn, newsOn: newsOn);
    dayWeather.add(w);
    dayRegion.add(region);
    final eff = sailEffectiveSpeed(w, crew.navigators);
    final stepDays = eff >= left ? left / eff : 1.0;
    final before = progress;
    final after = eff >= left ? 1.0 : 1 - (left - eff) / base;
    final pct = ((1 - eff) * 100).round();
    final navNote = crew.navigators > 0 ? ' (${t.caravan ? '길잡이' : '항해사'} 덕분에 덜 늦어졌어요)' : '';
    switch (w) {
      case SailWeather.tailwind:
        if (!sawTail) {
          sawTail = true;
          add(SailVoyageEventType.tailwind, day, '${region.label}에서 순풍을 만나 하루 동안 30% 더 빨리 나아갔어요.', w: w);
        }
      case SailWeather.headwind:
        if (!sawHead) {
          sawHead = true;
          add(SailVoyageEventType.headwindDelay, day, '${region.label}에서 역풍을 만나 하루 동안 $pct% 느려졌어요.$navNote', w: w);
        }
      case SailWeather.fog:
        if (!sawFog) {
          sawFog = true;
          add(SailVoyageEventType.fogDelay, day, '${region.label}에 짙은 안개가 껴서 하루 동안 $pct% 느려졌어요.$navNote', w: w);
        }
      case SailWeather.heavyRain:
        if (!sawRain) {
          sawRain = true;
          add(SailVoyageEventType.headwindDelay, day, '폭우로 길이 질척해져 하루 동안 $pct% 느려졌어요.$navNote', w: w);
        }
      case SailWeather.storm:
        final crates = remaining.values.fold(0, (a, b) => a + b);
        final n = (crates * sailStormDamageRate(crew.navigators) * damageMul * stormDamageMul).floor();
        final taken = _takeCrates(remaining, n);
        taken.forEach((k, v) => lost[k] = (lost[k] ?? 0) + v);
        add(
          SailVoyageEventType.storm,
          day,
          n > 0
              ? '${region.label}에서 폭풍을 만나 ${_goodsText(taken)}가 젖어 못 쓰게 됐어요. 하루 동안 $pct% 느려졌어요.$shieldNote'
              : '${region.label}에서 폭풍을 만났지만 화물은 무사했어요. 하루 동안 $pct% 느려졌어요.$navNote',
          w: w,
          lostNow: taken,
        );
      case SailWeather.sandstorm:
        add(SailVoyageEventType.sandstorm, day, '모래폭풍이 불어 $unit이(가) 하루 동안 $pct% 느려졌어요.$navNote', w: w);
      case SailWeather.snowstorm:
        add(SailVoyageEventType.snowstorm, day, '알프스 고개에 눈보라가 몰아쳐 하루 동안 $pct% 느려졌어요.$navNote', w: w);
      case SailWeather.clear:
        break;
    }

    // 이번 하루 사이에 습격·검문 지점을 지나는지.
    double dayAt(double p) => day + (after <= before ? 0 : (p - before) / (after - before)) * stepDays;
    var stall = 0.0;
    final pending = <(double, void Function(double))>[];
    if (!customsDone && before < customsAt && after >= customsAt) {
      customsDone = true;
      pending.add((customsAt, (d) {
        // 기본 8%에 정부 세율·순찰 배율을 곱해요(3~16%로 제한).
        final rate = (0.08 * customsMul).clamp(0.03, 0.16).toDouble();
        customs = math.max(10, (cargoCostTotal * rate).round());
        add(SailVoyageEventType.customsCheck, d,
            '관세 검문에 걸려 화물 값의 ${(rate * 100).round()}%인 $customs두캇을 더 냈어요.',
            amount: customs);
      }));
    }
    if (!raidDone && before < raidAt && after >= raidAt) {
      raidDone = true;
      pending.add((raidAt, (d) {
        final who = route.kind == SailRouteKind.sea ? '해적' : '산적';
        final type = route.kind == SailRouteKind.sea ? SailVoyageEventType.pirateAttack : SailVoyageEventType.banditAttack;
        if (encounterMode) {
          // Patch 4B: 탐지 사건만 남기고 화물 손실은 조우 결과로 정해요.
          encounterDay = d;
          add(type, d,
              '$who선을 탐지했어요. 도주·전투·양도·협상 중 하나를 골라요. 선원은 모두 안전해요.');
        } else if (defended && crew.guards > 0) {
          bonus = 5 * crew.guards;
          add(SailVoyageEventType.guardsRepelled, d,
              '$who이 습격했지만 호위병 ${crew.guards}명이 막아 냈어요! 포상금 $bonus두캇을 줬어요.',
              amount: bonus);
        } else {
          final crates = remaining.values.fold(0, (a, b) => a + b);
          final n = crates == 0 ? 0 : math.max(1, (crates * sailRaidLossRate(crew, t, cap: raidLossCap) * damageMul).floor());
          final taken = _takeCrates(remaining, n);
          taken.forEach((k, v) => lost[k] = (lost[k] ?? 0) + v);
          stall = 0.5;
          add(
            type,
            d,
            n > 0
                ? '$who 습격! ${_goodsText(taken)}를 빼앗기고 반나절 늦어졌어요.$shieldNote'
                : '$who 습격! 빼앗길 화물은 없었지만 반나절 늦어졌어요.',
            lostNow: taken,
            delay: 0.5,
          );
        }
      }));
    }
    pending.sort((a, b) => a.$1.compareTo(b.$1));
    for (final p in pending) {
      final d = dayAt(p.$1);
      final stallBefore = stall;
      p.$2(d);
      if (stall > stallBefore) {
        keyframes.add(SailKeyframe(d, p.$1));
        keyframes.add(SailKeyframe(d + stall, p.$1));
      }
    }
    day += stepDays + stall;
    left = eff >= left ? 0 : left - eff;
    progress = after;
    keyframes.add(SailKeyframe(day, progress));
    i++;
  }

  final billed = math.max(1, day.ceil());
  final prepaidDays = planned + marginDays;
  var emergency = 0;
  if (billed > prepaidDays) {
    final short = billed - prepaidDays;
    emergency = short * sailSupplyPersons(t, crew) * kSailSupplyPerPersonDay * kSailEmergencySupplyMul;
    if (emergency > 0) {
      add(SailVoyageEventType.emergencySupplies, prepaidDays.toDouble(),
          '보급품이 $short일치 모자라 2배 값으로 $emergency두캇어치를 급히 샀어요.', amount: emergency);
    }
  }
  add(SailVoyageEventType.arrive, day, '${sailPort(to).name}에 도착했어요.');
  events.sort((a, b) => a.dayOffset.compareTo(b.dayOffset));

  return SailScript(
    baseDays: base,
    plannedDays: planned,
    actualDays: day,
    keyframes: keyframes,
    dayWeather: dayWeather,
    dayRegion: dayRegion,
    events: events,
    remaining: remaining,
    lost: lost,
    emergency: emergency,
    customs: customs,
    bonus: bonus,
    encounterAtProgress: encounterDay == null ? null : raidAt,
    encounterDayOffset: encounterDay,
  );
}

/// 키프레임 사이를 선형 보간한 진행률(0~1).
double sailProgressAt(List<SailKeyframe> kf, double dayOffset) {
  if (kf.isEmpty) return 0;
  if (dayOffset <= kf.first.day) return kf.first.progress;
  for (var i = 1; i < kf.length; i++) {
    final a = kf[i - 1], b = kf[i];
    if (dayOffset <= b.day) {
      final span = b.day - a.day;
      if (span <= 0) return b.progress;
      return a.progress + (b.progress - a.progress) * ((dayOffset - a.day) / span);
    }
  }
  return kf.last.progress;
}

/// 경로(폴리라인) 위 진행률 지점과 진행 방향.
({double x, double y, double heading}) sailPointOnPath(List<({double x, double y})> pts, double t) {
  if (pts.length < 2) return (x: pts.first.x, y: pts.first.y, heading: 0);
  final seg = <double>[];
  var total = 0.0;
  for (var i = 1; i < pts.length; i++) {
    final d = math.sqrt(math.pow(pts[i].x - pts[i - 1].x, 2) + math.pow(pts[i].y - pts[i - 1].y, 2));
    seg.add(d);
    total += d;
  }
  var target = t.clamp(0.0, 1.0) * total;
  for (var i = 0; i < seg.length; i++) {
    if (target <= seg[i] || i == seg.length - 1) {
      final f = seg[i] == 0 ? 0.0 : (target / seg[i]).clamp(0.0, 1.0);
      final a = pts[i], b = pts[i + 1];
      return (
        x: a.x + (b.x - a.x) * f,
        y: a.y + (b.y - a.y) * f,
        heading: math.atan2(b.y - a.y, b.x - a.x),
      );
    }
    target -= seg[i];
  }
  return (x: pts.last.x, y: pts.last.y, heading: 0);
}
