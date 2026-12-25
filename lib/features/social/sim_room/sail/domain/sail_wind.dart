/// 「대항해 모페 거상」 바람 방향·몬순(Patch 2, 순수 함수).
///
/// 항로 진행 방향 벡터와 지역·계절별 바람 벡터(바람이 불어가는 방향)의
/// 내적으로 순풍·측풍·역풍을 판정하고 속도 배율을 0.75~1.25로 제한해요.
/// 인도양과 동아시아 바다에서는 몬순 방향이 계절에 따라 뒤집혀요.
/// Lv1에서는 바람 변수가 잠겨 있어 엔진이 이 계산을 중립(배율 1)으로 둬요.
library;

import 'dart:math' as math;

import 'sail_core.dart';
import 'sail_types.dart';
import 'sail_world.dart';

enum SailWindKind { tailwind, crosswind, headwind }

extension SailWindKindText on SailWindKind {
  String get label => switch (this) {
        SailWindKind.tailwind => '순풍',
        SailWindKind.crosswind => '측풍',
        SailWindKind.headwind => '역풍',
      };
}

/// 한 항로·한 날짜의 바람 판정.
class SailWind {
  const SailWind({
    required this.region,
    required this.season,
    required this.dot,
    required this.speedMul,
    required this.monsoon,
    required this.note,
  });

  final SailRegion region;
  final SailSeason season;

  /// 진행 방향과 바람 방향의 내적(-1 역풍 ~ +1 순풍).
  final double dot;

  /// 속도 배율(0.75~1.25). 항해 시간 배율은 그 역수예요.
  final double speedMul;

  /// 몬순 해역(인도양·동아시아)에서 계절풍이 부는지.
  final bool monsoon;

  final String note;

  SailWindKind get kind => dot >= 0.35
      ? SailWindKind.tailwind
      : (dot <= -0.35 ? SailWindKind.headwind : SailWindKind.crosswind);

  /// 항해 시간 배율(순풍이면 1보다 작아요).
  double get daysMul => 1 / speedMul;

  String get label => '${kind.label} · 속도 ×${speedMul.toStringAsFixed(2)}';
}

/// 바람이 불어가는 방향(경도 +동쪽, 위도 +북쪽) 단위 벡터.
/// 날짜별 흔들림은 시드로 결정론적으로 더해요.
({double x, double y}) sailWindVector(
  SailRegion region,
  SailSeason season, {
  int seed = 0,
  double day = 0,
}) {
  // 지역·계절별 탁월풍. 몬순 해역은 여름과 겨울 방향이 뒤집혀요.
  final base = switch (region) {
    // 북대서양 편서풍: 동쪽·북동쪽으로 불어요.
    SailRegion.atlantic => switch (season) {
        SailSeason.winter => (0.85, 0.35),
        SailSeason.summer => (0.75, 0.55),
        _ => (0.8, 0.45),
      },
    // 지중해: 여름 에테시아풍은 남동쪽으로, 겨울은 북동쪽으로.
    SailRegion.mediterranean => switch (season) {
        SailSeason.summer => (0.55, -0.75),
        SailSeason.winter => (0.8, 0.4),
        _ => (0.7, -0.2),
      },
    // 인도양 몬순: 여름 남서 몬순(북동쪽으로), 겨울 북동 몬순(남서쪽으로).
    SailRegion.indian => switch (season) {
        SailSeason.summer => (0.75, 0.65),
        SailSeason.winter => (-0.75, -0.6),
        SailSeason.spring => (0.3, 0.5),
        SailSeason.autumn => (-0.3, -0.45),
      },
    // 동아시아 몬순: 여름 남동 몬순(북서쪽으로), 겨울 북서 몬순(남동쪽으로).
    SailRegion.eastAsia => switch (season) {
        SailSeason.summer => (-0.55, 0.8),
        SailSeason.winter => (0.6, -0.75),
        SailSeason.spring => (-0.2, 0.6),
        SailSeason.autumn => (0.35, -0.55),
      },
    // 육로(사막·알프스)는 바람 배율을 적용하지 않아요.
    SailRegion.desert || SailRegion.alps => (0.0, 0.0),
  };
  if (base.$1 == 0 && base.$2 == 0) return (x: 0, y: 0);
  final jitter = (sailRand(seed, [region.index + 41, day.floor(), 991]) - 0.5) * 0.7;
  final angle = math.atan2(base.$2, base.$1) + jitter;
  return (x: math.cos(angle), y: math.sin(angle));
}

bool sailIsMonsoonRegion(SailRegion region) =>
    region == SailRegion.indian || region == SailRegion.eastAsia;

/// 항로 진행 방향 단위 벡터(출발 항구 → 도착 항구, 경유점 포함 전체 변위).
({double x, double y}) sailRouteHeading(SailRoute route, String from) {
  final start = sailPort(from);
  final end = sailPort(route.a == from ? route.b : route.a);
  final dx = end.lon - start.lon;
  final dy = end.lat - start.lat;
  final len = math.sqrt(dx * dx + dy * dy);
  if (len == 0) return (x: 1, y: 0);
  return (x: dx / len, y: dy / len);
}

/// 항로·방향·계절의 바람 판정. 육로이거나 바람이 없으면 중립(배율 1)이에요.
SailWind sailWindForRoute(
  SailRoute route,
  String from, {
  required SailSeason season,
  int seed = 0,
  double day = 0,
}) {
  final regions = route.regionsFrom(from);
  final region = regions.isEmpty ? SailRegion.atlantic : regions.first;
  if (route.kind == SailRouteKind.land || region.isLand) {
    return SailWind(
      region: region,
      season: season,
      dot: 0,
      speedMul: 1.0,
      monsoon: false,
      note: '육로는 바람 방향의 영향을 받지 않아요.',
    );
  }
  // 항로가 지나는 해역마다 바람을 보고, 진행 방향과의 내적을 평균해요.
  final heading = sailRouteHeading(route, from);
  var dotSum = 0.0;
  var counted = 0;
  for (final r in regions) {
    if (r.isLand) continue;
    final w = sailWindVector(r, season, seed: seed, day: day);
    dotSum += heading.x * w.x + heading.y * w.y;
    counted++;
  }
  final dot = counted == 0 ? 0.0 : (dotSum / counted).clamp(-1.0, 1.0).toDouble();
  final speedMul = (1 + 0.25 * dot).clamp(0.75, 1.25).toDouble();
  final monsoon = regions.any(sailIsMonsoonRegion);
  final kind = dot >= 0.35
      ? SailWindKind.tailwind
      : (dot <= -0.35 ? SailWindKind.headwind : SailWindKind.crosswind);
  final pct = ((speedMul - 1) * 100).round();
  final note = StringBuffer()
    ..write(monsoon ? '${season.label} 몬순 · ' : '')
    ..write('${kind.label}이라 항해 속도가 ')
    ..write(pct == 0 ? '평소와 같아요.' : '${pct > 0 ? '+' : ''}$pct%예요.');
  return SailWind(
    region: region,
    season: season,
    dot: dot,
    speedMul: speedMul,
    monsoon: monsoon,
    note: note.toString(),
  );
}

/// 아미나(항해사 동료)가 바람 판정을 얼마나 믿을 수 있게 읽는지(0~1).
/// 유효 능력치가 높을수록, 피로도가 낮을수록 신뢰도가 올라가요.
/// 휴식해도 100%를 넘지 않는 정상 성능 회복 원칙과 같게 상한을 둬요.
double sailWindForecastReliability({
  required double navigatorEffectiveStat,
  int crewNavigators = 0,
}) {
  final v = 0.55 + 0.03 * navigatorEffectiveStat + 0.08 * crewNavigators.clamp(0, 2);
  return v.clamp(0.4, 0.97).toDouble();
}
