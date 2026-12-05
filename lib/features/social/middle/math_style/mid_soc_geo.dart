/// 중등 사회 그림 공용 지도(실제 경위도 윤곽) — 한반도 · 이웃 나라 · 큰 강 · 세계 대륙.
///
/// 윤곽은 Natural Earth 공개 자료를 단순화한 것(mid_soc_geo_data.g.dart, batch/tool/geo/mk_geo.py 로 만듦).
/// - 강(압록강 · 두만강 · 한강 · 낙동강 …)은 늘 가는 선(기본 1.3)으로 그린다. 바다처럼 넓게 칠하지 않는다.
/// - 투영: 경위도 상자를 칸에 맞추되 가로는 cos(가운데 위도)로 줄여 모양 비율을 지킨다(등장방형 + 위도 보정).
library;

import 'dart:math' as math;
import 'dart:ui';

import 'mid_soc_geo_data.g.dart';

export 'mid_soc_geo_data.g.dart';

const kMsGeoSea = Color(0xFFD6E8F5);
const kMsGeoLand = Color(0xFFEADCC2);
const kMsGeoNeighbor = Color(0xFFEFEAE0);
const kMsGeoCoast = Color(0xFF8A6A42);
const kMsGeoRiver = Color(0xFF3F7FB5);

/// 경위도 상자 → 칸 좌표.
class MsGeoProj {
  MsGeoProj(this.rect, {required this.lon0, required this.lon1, required this.lat0, required this.lat1}) {
    final k = math.cos((lat0 + lat1) / 2 * math.pi / 180);
    final w = (lon1 - lon0) * k, h = (lat1 - lat0);
    final s = math.min(rect.width / w, rect.height / h);
    _s = s;
    _k = k;
    _ox = rect.left + (rect.width - w * s) / 2;
    _oy = rect.top + (rect.height - h * s) / 2;
  }

  /// 한반도 전체(제주 · 울릉 · 독도 포함) 상자.
  factory MsGeoProj.korea(Rect r) => MsGeoProj(r, lon0: 124.1, lon1: 132.0, lat0: 33.0, lat1: 43.1);

  /// 한반도와 둘레(중국 동부 · 일본 서부 · 동해 · 황해).
  factory MsGeoProj.eastAsia(Rect r) => MsGeoProj(r, lon0: 116, lon1: 142, lat0: 28, lat1: 46);

  /// 남한 쪽을 크게(제주 · 울릉 · 독도 포함).
  factory MsGeoProj.south(Rect r) => MsGeoProj(r, lon0: 125.6, lon1: 132.0, lat0: 33.0, lat1: 38.7);

  final Rect rect;
  final double lon0, lon1, lat0, lat1;
  late final double _s, _k, _ox, _oy;

  Offset at(double lon, double lat) => Offset(_ox + (lon - lon0) * _k * _s, _oy + (lat1 - lat) * _s);

  /// 1° 위도의 길이(그림 좌표).
  double get degree => _s;

  Path path(List<(double, double)> pts) {
    final p = Path();
    for (var i = 0; i < pts.length; i++) {
      final o = at(pts[i].$1, pts[i].$2);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p;
  }
}

Paint _f(Color c) => Paint()..color = c;
Paint _st(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round;

/// 한반도 지도를 그린다. [land] 한반도 색 · [neighbors] 이웃 나라 땅 · [rivers] 큰 강 · [borderRivers] 압록강 · 두만강.
void msGeoDrawKorea(
  Canvas c,
  MsGeoProj p, {
  Color land = kMsGeoLand,
  Color coast = kMsGeoCoast,
  bool sea = true,
  bool neighbors = true,
  bool rivers = false,
  bool borderRivers = true,
  bool islands = true,
  bool dokdo = true,
  double riverWidth = 1.3,
  Set<String>? onlyRivers,
}) {
  c.save();
  c.clipRect(p.rect);
  if (sea) c.drawRect(p.rect, _f(kMsGeoSea));
  if (neighbors) {
    for (final rs in kMsGeoNeighbors.values) {
      for (final r in rs) {
        final path = p.path(r)..close();
        c.drawPath(path, _f(kMsGeoNeighbor));
        c.drawPath(path, _st(const Color(0xFFB9AE9A), 1));
      }
    }
  }
  final main = p.path(kMsGeoKorea)..close();
  c.drawPath(main, _f(land));
  c.drawPath(main, _st(coast, 1.4));
  if (islands) {
    for (final (_, r) in kMsGeoKoreaIslands) {
      final path = p.path(r)..close();
      c.drawPath(path, _f(land));
      c.drawPath(path, _st(coast, 1.1));
    }
  }
  if (dokdo) {
    final o = p.at(kMsGeoDokdo.$1, kMsGeoDokdo.$2);
    c.drawCircle(o, math.max(1.8, p.degree * .05), _f(land));
    c.drawCircle(o, math.max(1.8, p.degree * .05), _st(coast, 1));
  }
  if (borderRivers) {
    for (final l in kMsGeoBorderRivers) {
      c.drawPath(p.path(l), _st(kMsGeoRiver, riverWidth));
    }
  }
  if (rivers) {
    for (final e in kMsGeoRivers.entries) {
      if (onlyRivers != null && !onlyRivers.contains(e.key)) continue;
      c.drawPath(p.path(e.value), _st(kMsGeoRiver, riverWidth));
    }
  }
  c.restore();
}

/// 세계 대륙을 그린다(경도 −180~180, 위도 −60~80 둘레).
void msGeoDrawWorld(Canvas c, MsGeoProj p, {Color land = kMsGeoLand, Color coast = kMsGeoCoast, bool sea = true}) {
  c.save();
  c.clipRect(p.rect);
  if (sea) c.drawRect(p.rect, _f(kMsGeoSea));
  for (final r in kMsGeoWorld) {
    final path = p.path(r)..close();
    c.drawPath(path, _f(land));
    c.drawPath(path, _st(coast, 1));
  }
  c.restore();
}
