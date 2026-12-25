/// 결정론적 난수·게임 시계·뉴스·날씨·시장 가격 계산(순수 함수).
///
/// 같은 시드와 같은 게임 날짜를 넣으면 언제나 같은 결과가 나와요.
/// 그래서 앱을 꺼 두었다가 다시 켜도, 서버 없이 그동안 일어난 일을
/// 그대로 다시 계산할 수 있어요.
library;

import 'dart:math' as math;

import 'sail_types.dart';
import 'sail_world.dart';

// ───────────────────────── 난수 ─────────────────────────

int _mix32(int h) {
  h &= 0xFFFFFFFF;
  h = ((h ^ (h >>> 16)) * 0x45d9f3b) & 0xFFFFFFFF;
  h = ((h ^ (h >>> 16)) * 0x45d9f3b) & 0xFFFFFFFF;
  return (h ^ (h >>> 16)) & 0xFFFFFFFF;
}

/// 문자열을 안정적인 32비트 정수로(실행할 때마다 같은 값).
int sailHash(String s) {
  var h = 0x811C9DC5;
  for (final c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// 0 이상 1 미만의 결정론적 난수.
double sailRand(int seed, List<int> parts) {
  var h = _mix32(seed);
  for (final p in parts) {
    h = _mix32(h ^ ((p * 0x9E3779B1) & 0xFFFFFFFF));
  }
  return h / 4294967296.0;
}

/// 가중치 표에서 하나 고르기.
T sailPick<T>(Map<T, double> weights, double r) {
  final total = weights.values.fold<double>(0, (a, b) => a + b);
  var x = r * total;
  T? last;
  for (final e in weights.entries) {
    if (e.value <= 0) continue;
    last = e.key;
    if (x < e.value) return e.key;
    x -= e.value;
  }
  return last ?? weights.keys.first;
}

// ───────────────────────── 시계 ─────────────────────────

class SailCalendar {
  const SailCalendar(this.year, this.season, this.day);
  final int year;
  final SailSeason season;

  /// 계절 안의 날짜(1~90).
  final int day;

  String get label => '$year년차 ${season.label} $day일';
}

abstract final class SailClock {
  /// 시즌 시작 뒤 흐른 게임 날짜(소수 포함).
  static double gameDay(int seasonStartMs, int nowMs) =>
      (nowMs - seasonStartMs) / kSailMsPerGameDay;

  static int msAtGameDay(int seasonStartMs, double day) =>
      seasonStartMs + (day * kSailMsPerGameDay).round();

  static SailSeason seasonOf(double gameDay) {
    final d = gameDay.floor() % kSailDaysPerYear;
    return SailSeason.values[d ~/ kSailDaysPerSeasonOfYear];
  }

  static SailCalendar calendar(double gameDay) {
    final whole = gameDay.floor();
    final year = whole ~/ kSailDaysPerYear + 1;
    final inYear = whole % kSailDaysPerYear;
    return SailCalendar(
      year,
      SailSeason.values[inYear ~/ kSailDaysPerSeasonOfYear],
      inYear % kSailDaysPerSeasonOfYear + 1,
    );
  }

  /// 다음 계절까지 남은 게임 날짜.
  static double daysToNextSeason(double gameDay) {
    final inSeason = gameDay % kSailDaysPerSeasonOfYear;
    return kSailDaysPerSeasonOfYear - inSeason;
  }

  /// 시계 되감기 방지: 이미 본 시각보다 이른 시각이 오면 무시해요.
  static int guard(int nowMs, int lastSeenMs) => nowMs < lastSeenMs ? lastSeenMs : nowMs;
}

// ───────────────────────── 뉴스 ─────────────────────────

const int kSailNewsEpochDays = 25;

class SailNews {
  const SailNews({
    required this.type,
    required this.epoch,
    this.portId,
    this.goodId,
    this.region,
  });

  final SailNewsType type;
  final int epoch;
  final String? portId;
  final String? goodId;
  final SailRegion? region;

  double get startDay => (epoch * kSailNewsEpochDays).toDouble();
  double get endDay => startDay + kSailNewsEpochDays;

  String get headline {
    final p = portId == null ? '' : sailPort(portId!).name;
    final g = goodId == null ? '' : sailGood(goodId!).name;
    final r = region?.label ?? '';
    return switch (type) {
      SailNewsType.bumper => '[풍년] $p에서 $g이(가) 넘쳐나요! 값이 25% 내려갔어요.',
      SailNewsType.fad => '[유행] $p 사람들이 $g에 푹 빠졌어요! 값이 40% 올랐어요.',
      SailNewsType.drought => '[가뭄] $p의 $g 수확이 줄었어요. 시세가 30% 올랐어요.',
      SailNewsType.festival => '[축제] $p에서 $g을(를) 찾는 사람이 늘었어요. 시세가 25% 올랐어요.',
      SailNewsType.shipmentLoss => '[화물 약탈] $p에 도착할 $g 물량이 줄어 시세가 20% 올랐어요.',
      SailNewsType.war => '[전쟁] $p 근처에서 전쟁이 났어요. 목재·은 값이 뛰고 길이 위험해요.',
      SailNewsType.pirates => '[해적 출몰] $r에 해적선이 늘었어요. 습격 확률이 2배예요.',
      SailNewsType.stormWarning => '[폭풍 경보] $r에 거센 폭풍이 잦아질 거래요.',
    };
  }

  /// 시세 배율.
  double priceFactor(String port, String good) {
    switch (type) {
      case SailNewsType.bumper:
        return port == portId && good == goodId ? 0.75 : 1.0;
      case SailNewsType.fad:
        return port == portId && good == goodId ? 1.4 : 1.0;
      case SailNewsType.war:
        return port == portId && (good == 'timber' || good == 'silver') ? 1.35 : 1.0;
      case SailNewsType.drought:
        return port == portId && good == goodId ? 1.30 : 1.0;
      case SailNewsType.festival:
        return port == portId && good == goodId ? 1.25 : 1.0;
      case SailNewsType.shipmentLoss:
        return port == portId && good == goodId ? 1.20 : 1.0;
      case SailNewsType.pirates:
      case SailNewsType.stormWarning:
        return 1.0;
    }
  }

  /// 경로 습격 확률 배율.
  double raidFactor(SailRoute route) {
    switch (type) {
      case SailNewsType.pirates:
        return route.kind == SailRouteKind.sea && route.regions.contains(region) ? 2.0 : 1.0;
      case SailNewsType.war:
        return route.a == portId || route.b == portId ? 1.5 : 1.0;
      default:
        return 1.0;
    }
  }

  /// 폭풍 가중치 덧셈.
  double stormBoost(SailRegion r) =>
      type == SailNewsType.stormWarning && r == region ? 0.15 : 0.0;
}

const _seaRegions = [
  SailRegion.atlantic,
  SailRegion.mediterranean,
  SailRegion.indian,
  SailRegion.eastAsia,
];

/// 해당 기간(epoch)의 뉴스. 첫 기간(0)은 조용해요.
SailNews? sailNewsForEpoch(int seed, int epoch) {
  if (epoch <= 0) return null;
  final r = sailRand(seed, [epoch, 7001]);
  final original = sailPick<SailNewsType>({
    SailNewsType.bumper: 0.25,
    SailNewsType.fad: 0.25,
    SailNewsType.war: 0.15,
    SailNewsType.pirates: 0.2,
    SailNewsType.stormWarning: 0.15,
  }, r);
  // Rotate only market-only news. Existing war, weather and raid seeds stay stable.
  final alt = sailRand(seed, [epoch, 7004]);
  final type = switch (original) {
    SailNewsType.bumper when alt < .23 => SailNewsType.drought,
    SailNewsType.bumper when alt < .41 => SailNewsType.shipmentLoss,
    SailNewsType.fad when alt < .32 => SailNewsType.festival,
    _ => original,
  };
  final r2 = sailRand(seed, [epoch, 7002]);
  final r3 = sailRand(seed, [epoch, 7003]);
  switch (type) {
    case SailNewsType.bumper:
    case SailNewsType.fad:
      final good = kSailGoods[(r2 * kSailGoods.length).floor()];
      final ports = [
        for (final p in kSailPorts)
          if (type == SailNewsType.bumper ? p.produces.contains(good.id) : p.demands.contains(good.id)) p,
      ];
      return SailNews(
        type: type,
        epoch: epoch,
        goodId: good.id,
        portId: ports[(r3 * ports.length).floor()].id,
      );
    case SailNewsType.drought:
    case SailNewsType.festival:
    case SailNewsType.shipmentLoss:
      const crops = {'sugar', 'pepper', 'clove', 'tea', 'ginseng'};
      const festival = {'sugar', 'pepper', 'clove', 'tea', 'silk', 'wool', 'porcelain'};
      final targets = <(String, String)>[
        for (final p in kSailPorts)
          if (type == SailNewsType.drought)
            ...[for (final g in p.produces) if (crops.contains(g)) (p.id, g)]
          else
            ...[for (final g in p.demands)
              if (type != SailNewsType.festival || festival.contains(g)) (p.id, g)],
      ];
      final target = targets[(r2 * targets.length).floor()];
      return SailNews(type: type, epoch: epoch, portId: target.$1, goodId: target.$2);
    case SailNewsType.war:
      return SailNews(type: type, epoch: epoch, portId: kSailPorts[(r2 * kSailPorts.length).floor()].id);
    case SailNewsType.pirates:
    case SailNewsType.stormWarning:
      return SailNews(type: type, epoch: epoch, region: _seaRegions[(r2 * _seaRegions.length).floor()]);
  }
}

SailNews? sailNewsAt(int seed, double gameDay) =>
    sailNewsForEpoch(seed, (gameDay / kSailNewsEpochDays).floor());

// ───────────────────────── 날씨 ─────────────────────────

/// 지역·날짜별 실제 날씨. [weatherRiskOn]이 꺼져 있으면(Lv1 중립화)
/// 날씨 위험이 계산에 들어가지 않도록 늘 쾌청이에요.
SailWeather sailWeatherAt(int seed, SailRegion region, int gameDay,
    {double stormExposure = 1.0, bool weatherRiskOn = true, bool newsOn = true}) {
  if (!weatherRiskOn) return SailWeather.clear;
  final season = SailClock.seasonOf(gameDay.toDouble());
  final w = Map<SailWeather, double>.from(sailWeatherWeights(region, season));
  final news = newsOn ? sailNewsAt(seed, gameDay.toDouble()) : null;
  if (w.containsKey(SailWeather.storm)) {
    w[SailWeather.storm] = (w[SailWeather.storm]! + (news?.stormBoost(region) ?? 0)) * stormExposure;
  }
  return sailPick(w, sailRand(seed, [region.index + 11, gameDay, 31]));
}

/// 예보 정확도(항해사가 많을수록 높아요).
double sailForecastAccuracy(int navigators) => math.min(0.9, 0.65 + 0.12 * navigators);

/// 예보: 정확도만큼은 실제 날씨, 나머지는 그럴듯한 다른 날씨.
SailWeather sailForecastAt(int seed, SailRegion region, int gameDay, int navigators,
    {double stormExposure = 1.0, bool weatherRiskOn = true, bool newsOn = true}) {
  if (!weatherRiskOn) return SailWeather.clear;
  final truth = sailWeatherAt(seed, region, gameDay,
      stormExposure: stormExposure, newsOn: newsOn);
  final r = sailRand(seed, [region.index + 11, gameDay, 97]);
  if (r < sailForecastAccuracy(navigators)) return truth;
  final season = SailClock.seasonOf(gameDay.toDouble());
  final w = Map<SailWeather, double>.from(sailWeatherWeights(region, season))..remove(truth);
  if (w.isEmpty) return truth;
  return sailPick(w, sailRand(seed, [region.index + 11, gameDay, 98]));
}

/// 항해사 보정이 들어간 그날 전진 비율.
double sailEffectiveSpeed(SailWeather w, int navigators) {
  final f = w.speedFactor;
  if (f >= 1.0) return f;
  final cut = 1 - 0.3 * navigators.clamp(0, kSailMaxNavigators);
  return 1 - (1 - f) * cut;
}

// ───────────────────────── 시장 ─────────────────────────

/// 한 항구·한 품목의 수요·공급 압력. 사면 +, 팔면 −, 시간이 지나면 0으로 돌아가요.
class SailMarketCell {
  const SailMarketCell(this.pressure, this.day);
  final double pressure;
  final double day;

  static const zero = SailMarketCell(0, 0);

  /// 반감기 3일로 회복.
  double pressureAt(double gameDay) {
    final dt = gameDay - day;
    if (dt <= 0) return pressure;
    return pressure * math.pow(0.5, dt / kSailPressureHalfLifeDays).toDouble();
  }

  Map<String, dynamic> toJson() => {'p': pressure, 'd': day};
  factory SailMarketCell.fromJson(Map<String, dynamic> j) =>
      SailMarketCell((j['p'] as num).toDouble(), (j['d'] as num).toDouble());
}

const double kSailPressureHalfLifeDays = 3;
const double kSailPressureK = 0.5;
const double kSailSellSpread = 0.9;

/// 압력·계절·뉴스를 뺀 순수 항구 가격(기준가 × 항구 역할).
double sailRawPrice(String portId, String goodId) {
  final port = sailPort(portId);
  return sailGood(goodId).basePrice * sailRoleFactor(port.roleOf(goodId));
}

/// 계절·뉴스까지 반영한 배율 묶음(설명용).
class SailPriceParts {
  const SailPriceParts({
    required this.raw,
    required this.season,
    required this.news,
    required this.pressure,
    this.conflict = 1.0,
  });
  final double raw;
  final double season;
  final double news;

  /// 지역 분쟁 배율(분쟁 이벤트가 꺼져 있거나 영향이 없으면 1).
  final double conflict;

  /// 압력(사고판 양) 배율.
  final double pressure;

  double get total => raw * season * news * pressure * conflict;
}

double sailPressureFactor(double p) => 1 + kSailPressureK * p.clamp(-0.6, 0.8);

/// 가격 배율 묶음. 꺼진 변수는 배율 1(중립)로 계산해요(Patch 2 Lv1~2 중립화).
SailPriceParts sailPriceParts(int seed, String portId, String goodId, double gameDay, double pressure,
    {double conflict = 1.0, bool seasonOn = true, bool newsOn = true, bool pressureOn = true}) {
  final port = sailPort(portId);
  final season = SailClock.seasonOf(gameDay);
  final news = newsOn ? sailNewsAt(seed, gameDay) : null;
  return SailPriceParts(
    raw: sailRawPrice(portId, goodId),
    season: seasonOn ? sailSeasonFactor(goodId, season, port.roleOf(goodId)) : 1.0,
    news: news?.priceFactor(portId, goodId) ?? 1.0,
    pressure: pressureOn ? sailPressureFactor(pressure) : 1.0,
    conflict: conflict,
  );
}

/// 지금 1상자를 살 때 값.
int sailBuyUnit(int seed, String portId, String goodId, double gameDay, double pressure,
        {double conflict = 1.0, bool seasonOn = true, bool newsOn = true, bool pressureOn = true}) =>
    math.max(
        1,
        sailPriceParts(seed, portId, goodId, gameDay, pressure,
                conflict: conflict, seasonOn: seasonOn, newsOn: newsOn, pressureOn: pressureOn)
            .total
            .round());

/// 지금 1상자를 팔 때 값(상인 몫 10%를 떼요).
/// [sellMul]: 브랜드 이미지 거래 혜택(보통 등급이면 1).
int sailSellUnit(int seed, String portId, String goodId, double gameDay, double pressure,
        {double conflict = 1.0,
        double sellMul = 1.0,
        bool seasonOn = true,
        bool newsOn = true,
        bool pressureOn = true}) =>
    math.max(
        1,
        (sailPriceParts(seed, portId, goodId, gameDay, pressure,
                    conflict: conflict, seasonOn: seasonOn, newsOn: newsOn, pressureOn: pressureOn)
                .total *
            kSailSellSpread *
            sellMul)
            .round());

/// 여러 상자를 한꺼번에 사고팔 때 합계. 한 상자마다 압력이 1/깊이씩 움직여요.
({int total, double endPressure}) sailTradeTotal({
  required int seed,
  required String portId,
  required String goodId,
  required double gameDay,
  required double startPressure,
  required int qty,
  required bool buying,
  double conflict = 1.0,
  double sellMul = 1.0,
  bool seasonOn = true,
  bool newsOn = true,
  bool pressureOn = true,
}) {
  final depth = sailGood(goodId).depth;
  var p = startPressure;
  var total = 0;
  for (var i = 0; i < qty; i++) {
    total += buying
        ? sailBuyUnit(seed, portId, goodId, gameDay, p,
            conflict: conflict, seasonOn: seasonOn, newsOn: newsOn, pressureOn: pressureOn)
        : sailSellUnit(seed, portId, goodId, gameDay, p,
            conflict: conflict,
            sellMul: sellMul,
            seasonOn: seasonOn,
            newsOn: newsOn,
            pressureOn: pressureOn);
    // 거래 압력이 잠긴 레벨에서는 압력 자체도 쌓지 않아요(중립).
    if (pressureOn) p += (buying ? 1 : -1) / depth;
  }
  return (total: total, endPressure: pressureOn ? p : startPressure);
}
