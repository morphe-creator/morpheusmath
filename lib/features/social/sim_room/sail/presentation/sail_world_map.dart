/// 세계 항로 지도: 끌어서 움직이고 확대하며(InteractiveViewer) 항구를 골라요.
///
/// 엔진 상태 → 애니메이션 연결:
/// - 항해마다 [SailVoyageView.progress]로 배 위치를 매 프레임 다시 계산해요.
/// - [SailVoyageView.weather]로 배 옆 날씨 표시(폭풍이면 빨간 번개 고리)를 바꿔요.
/// - 항구 핀은 펄스, 항로는 점선이 흘러가요.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/sail_crew_dialogue.dart';
import 'sail_crew_line.dart';
import '../domain/sail_core.dart';
import '../domain/sail_engine.dart';
import '../domain/sail_models.dart';
import '../domain/sail_types.dart';
import '../domain/sail_world.dart';
import 'sail_art.dart';
import 'sail_controller.dart';
import 'sail_map_shapes.dart';
import 'sail_theme.dart';

class SailWorldMap extends StatefulWidget {
  const SailWorldMap({super.key, required this.c});
  final SailController c;

  @override
  State<SailWorldMap> createState() => _SailWorldMapState();
}

class _SailWorldMapState extends State<SailWorldMap> with SingleTickerProviderStateMixin {
  final TransformationController _tc = TransformationController();
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))
    ..repeat();
  Size? _fittedFor;

  @override
  void dispose() {
    _pulse.dispose();
    _tc.dispose();
    super.dispose();
  }

  void _fit(Size view) {
    if (_fittedFor == view) return;
    _fittedFor = view;
    final s = math.max(view.width / kSailMapW, view.height / kSailMapH);
    // 지금 보고 있는 항구가 가운데 오게.
    final p = sailPort(widget.c.portId).mapXY;
    var dx = view.width / 2 - p.x * s;
    var dy = view.height / 2 - p.y * s;
    dx = dx.clamp(view.width - kSailMapW * s, 0.0);
    dy = dy.clamp(view.height - kSailMapH * s, 0.0);
    _tc.value = Matrix4.diagonal3Values(s, s, 1)..setTranslationRaw(dx, dy, 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return LayoutBuilder(builder: (context, box) {
      final view = Size(box.maxWidth, box.maxHeight);
      _fit(view);
      final minScale = math.max(view.width / kSailMapW, view.height / kSailMapH);
      return Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: SailColors.ink),
          InteractiveViewer(
            key: const ValueKey('sail-map-viewer'),
            transformationController: _tc,
            constrained: false,
            minScale: minScale,
            maxScale: minScale * 4,
            boundaryMargin: EdgeInsets.zero,
            child: SizedBox(
              width: kSailMapW,
              height: kSailMapH,
              child: Stack(
                children: [
                  const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _MapBasePainter()))),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, _) => CustomPaint(painter: _RoutePainter(c, _pulse.value)),
                    ),
                  ),
                  for (final p in kSailPorts) _pin(p),
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, _) {
                      final now = c.now();
                      return Stack(
                        children: [for (final v in c.engine.activeVoyages) _shipMarker(c.engine.view(v, now))],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 12,
            bottom: 12,
            child: IgnorePointer(
              child: SailGlass(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: math.min(360, view.width * 0.5)),
                  child: const Text('지도를 끌어서 움직이고, 두 손가락으로 크게 볼 수 있어요. 항구를 눌러 나라 정보를 살펴봐요.',
                      style: kSailDim),
                ),
              ),
            ),
          ),
          if (c.mapSelected != null)
            Positioned(
              right: 10,
              top: 8,
              bottom: 8,
              width: math.min(380, view.width * 0.46),
              child: SailPortCard(key: ValueKey(c.mapSelected!), c: c, portId: c.mapSelected!),
            ),
        ],
      );
    });
  }

  Widget _pin(SailPort p) {
    final c = widget.c;
    final xy = p.mapXY;
    final hasPost = c.state.posts.contains(p.id);
    final here = c.portId == p.id;
    final ships = c.engine.shipsAt(p.id).length;
    const r = 15.0;
    return Positioned(
      left: xy.x - 70,
      top: xy.y - (p.labelBelow ? 23 : 47),
      width: 140,
      child: GestureDetector(
        key: ValueKey('sail-pin-${p.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => c.selectOnMap(p.id),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!p.labelBelow) SizedBox(height: 24, child: Center(child: _label(p, hasPost, ships))),
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, _) {
                final t = _pulse.value;
                final col = here ? SailColors.gold : (hasPost ? SailColors.holo : SailColors.parchment);
                return SizedBox(
                  width: r * 2 + 16,
                  height: r * 2 + 16,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: r * 2 + 16 * t,
                        height: r * 2 + 16 * t,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: col.withValues(alpha: 1 - t), width: 2),
                        ),
                      ),
                      Container(
                        width: r * 2,
                        height: r * 2,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: SailColors.glassDeep,
                          border: Border.all(color: col, width: 2.5),
                          boxShadow: [BoxShadow(color: col.withValues(alpha: 0.6), blurRadius: 10)],
                        ),
                        child: Icon(hasPost ? Icons.anchor_rounded : Icons.help_outline_rounded, size: 16, color: col),
                      ),
                    ],
                  ),
                );
              },
            ),
            if (p.labelBelow) _label(p, hasPost, ships),
          ],
        ),
      ),
    );
  }

  Widget _label(SailPort p, bool post, int ships) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: const Color(0xCC07121F), borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SailFlag(p.id, width: 18),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                ships > 0 ? '${p.name} ⚓$ships' : p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: post ? SailColors.text : SailColors.parchment, fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      );

  Widget _shipMarker(SailVoyageView v) {
    final ship = widget.c.engine.shipById(v.voyage.shipId);
    final wc = sailWeatherColor(v.weather);
    final flip = math.cos(v.headingRad) < 0;
    return Positioned(
      left: v.x - 22,
      top: v.y - 22,
      child: IgnorePointer(
        child: SizedBox(
          key: ValueKey('sail-ship-${v.voyage.id}'),
          width: 44,
          height: 44,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xCC07121F),
                  border: Border.all(color: v.weather.isBad ? wc : SailColors.holo, width: 2),
                  boxShadow: [BoxShadow(color: (v.weather.isBad ? wc : SailColors.holo).withValues(alpha: 0.6), blurRadius: 10)],
                ),
                child: Transform.flip(
                  flipX: flip,
                  child: ship == null
                      ? const Icon(Icons.landscape_rounded, color: SailColors.gold, size: 22)
                      : Padding(padding: const EdgeInsets.all(5), child: SailShipGlyph(typeId: ship.typeId, size: 30)),
                ),
              ),
              Positioned(
                right: -8,
                top: -8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xEE07121F), border: Border.all(color: wc)),
                  child: Icon(sailWeatherIcon(v.weather), size: 13, color: wc),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapBasePainter extends CustomPainter {
  const _MapBasePainter();

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRect(r, Paint()..shader = const RadialGradient(colors: [Color(0xFF15507A), Color(0xFF082238)], radius: 0.9).createShader(r));
    // 홀로그램 경위선
    final grid = Paint()
      ..color = SailColors.holo.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    for (var lon = -30; lon <= 150; lon += 15) {
      final x = sailProject(lon.toDouble(), 0).x;
      c.drawLine(Offset(x, 0), Offset(x, s.height), grid);
    }
    for (var lat = 75; lat >= kSailMapSouth; lat -= 15) {
      final y = sailProject(0, lat.toDouble()).y;
      c.drawLine(Offset(0, y), Offset(s.width, y), grid);
    }
    final eq = sailProject(0, 0).y;
    c.drawLine(Offset(0, eq), Offset(s.width, eq), Paint()
      ..color = SailColors.gold.withValues(alpha: 0.25)
      ..strokeWidth = 1.5);
    // 양피지 대륙
    final land = Paint()..color = SailColors.parchment;
    final coast = Paint()
      ..color = const Color(0xFF8C6A3F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final glow = Paint()
      ..color = SailColors.holo.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    for (final pts in kSailLands.values) {
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final p = sailProject(pts[i].$1, pts[i].$2);
        i == 0 ? path.moveTo(p.x, p.y) : path.lineTo(p.x, p.y);
      }
      path.close();
      c.drawPath(path, glow);
      c.drawPath(path, land);
      c.drawPath(path, coast);
    }
    final range = Paint()
      ..color = const Color(0xFF9C7A4A)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final pts in kSailRanges.values) {
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final p = sailProject(pts[i].$1, pts[i].$2);
        i == 0 ? path.moveTo(p.x, p.y) : path.lineTo(p.x, p.y);
      }
      c.drawPath(path, range);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.c, this.t);
  final SailController c;
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final active = {for (final v in c.engine.activeVoyages) v.routeId};
    final sel = c.mapSelected;
    for (final r in kSailRoutes) {
      final pts = r.pathFrom(r.a);
      final hot = active.contains(r.id) || (sel != null && (r.a == sel || r.b == sel));
      final color = r.kind == SailRouteKind.land
          ? SailColors.gold
          : (r.style == SailRouteStyle.shortcut ? SailColors.warn : SailColors.holo);
      final paint = Paint()
        ..color = color.withValues(alpha: hot ? 0.95 : 0.4)
        ..strokeWidth = hot ? 3.5 : 2
        ..style = PaintingStyle.stroke;
      _dashed(canvas, pts, paint, dash: r.kind == SailRouteKind.land ? 6 : 12, gap: 8, phase: hot ? t * 40 : 0);
    }
  }

  void _dashed(Canvas c, List<({double x, double y})> pts, Paint p, {required double dash, required double gap, required double phase}) {
    var carry = -phase % (dash + gap);
    for (var i = 1; i < pts.length; i++) {
      final a = Offset(pts[i - 1].x, pts[i - 1].y), b = Offset(pts[i].x, pts[i].y);
      final len = (b - a).distance;
      if (len == 0) continue;
      final dir = (b - a) / len;
      var d = carry;
      while (d < len) {
        final start = math.max(0.0, d);
        final end = math.min(len, d + dash);
        if (end > start) c.drawLine(a + dir * start, a + dir * end, p);
        d += dash + gap;
      }
      carry = d - len;
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) => true;
}

/// 나라(항구) 카드: 국기·랜드마크·계절·특산/수요·계절 시세 힌트·신뢰도·시세.
class SailPortCard extends StatefulWidget {
  const SailPortCard({super.key, required this.c, required this.portId});
  final SailController c;
  final String portId;

  @override
  State<SailPortCard> createState() => _SailPortCardState();
}

class _SailPortCardState extends State<SailPortCard> {
  final _scroll = ScrollController();
  final _quotes = ExpansibleController();
  SailTradeResult? _rumorResult;

  @override
  void dispose() {
    _scroll.dispose();
    _quotes.dispose();
    super.dispose();
  }

  void _buyRumor() {
    if (_rumorResult?.ok == true) return;
    final result = widget.c.buyRumor(widget.portId);
    setState(() => _rumorResult = result);
    if (result.ok) _quotes.expand();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final portId = widget.portId;
    final c = widget.c;
    final p = sailPort(portId);
    final now = c.now();
    final e = c.engine;
    final season = e.seasonAt(now);
    final hasPost = c.state.posts.contains(portId);
    final quotes = e.quotes(portId, now);
    final hints = [for (final q in quotes) if (q.seasonHint.isNotEmpty) q];
    final weather = sailWeatherAt(c.state.seed, sailPortRegion(portId), e.dayAt(now).floor(),
        weatherRiskOn: e.variableUnlocked(SailVariable.weatherRisk),
        newsOn: e.variableUnlocked(SailVariable.news));
    final news = e.newsAt(now);
    final neighbors = sailNeighbors(c.portId);
    final canPlanHere = c.engine.shipsAt(c.portId).isNotEmpty;
    return SailGlass(
      key: ValueKey('sail-port-card-$portId'),
      color: SailColors.glassDeep,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SailFlag(portId, width: 46),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: kSailTitle),
                    Text('${p.country} · ${p.landmark}', style: kSailDim, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('sail-port-card-close'),
                onPressed: () => c.selectOnMap(null),
                icon: const Icon(Icons.close_rounded, color: SailColors.textDim),
                tooltip: '닫기',
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: sailFadeBottom(ListView(
              controller: _scroll,
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                if (_rumorResult case final result?)
                  Semantics(
                    liveRegion: true,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        result.ok
                            ? '${result.message} (${result.total}두캇 지불)'
                            : '소문을 사지 못했어요. ${result.message}',
                        key: const ValueKey('sail-card-rumor-result'),
                        style: kSailBody.copyWith(color: result.ok ? SailColors.good : SailColors.warn),
                      ),
                    ),
                  ),
                if (_rumorResult?.ok == true && quotes.first.buy != null)
                  Text(
                    '구매 시점 시세: ${sailGood(quotes.first.goodId).name} '
                    '${sailFmt(quotes.first.buy!)} / ${sailFmt(quotes.first.sell!)}두캇 (사기 / 팔기)',
                    key: const ValueKey('sail-card-rumor-preview'),
                    style: kSailDim,
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.end,
                  children: [
                    if (!hasPost && c.state.rumors[portId] == null)
                      SailHoloButton(
                        key: const ValueKey('sail-card-rumor'),
                        label: '소문 사기 · ${c.engine.rumorFeeNow}두캇',
                        icon: Icons.hearing_rounded,
                        dense: true,
                        onPressed: _buyRumor,
                      ),
                    if (canPlanHere && portId != c.portId && neighbors.contains(portId))
                      SailHoloButton(
                        key: const ValueKey('sail-card-plan'),
                        label: '${sailPort(c.portId).name}에서 출항 계획',
                        icon: Icons.sailing_rounded,
                        color: SailColors.gold,
                        dense: true,
                        onPressed: () => c.planTo(portId),
                      ),
                    SailHoloButton(
                      key: const ValueKey('sail-card-visit'),
                      label: '항구 둘러보기',
                      icon: Icons.location_city_rounded,
                      dense: true,
                      onPressed: () => c.goToPort(portId),
                    ),
                  ],
                ),

                const Text(
                  '둘러보기로는 배가 이동하지 않아요. 배가 정박한 항구에서 출항을 계획하세요.',
                  key: ValueKey('sail-map-browse-note'),
                  style: kSailDim,
                ),

                // 낮은 화면에서는 그림을 빼고 글을 먼저 보여 줘요.
                if (MediaQuery.sizeOf(context).height >= 420) ...[
                  SizedBox(
                    height: 92,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SailPortBackdrop(portId: portId, season: season, weather: weather),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                Text(p.intro, style: kSailBody),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  if (e.variableUnlocked(SailVariable.season))
                    SailChip('${season.label} · 오늘 날씨 ${weather.label}', icon: sailSeasonIcon(season), color: sailWeatherColor(weather)),
                  if (e.variableUnlocked(SailVariable.trust))
                    SailChip('신뢰도 ${e.trustScoreOf(portId)}', icon: Icons.handshake_rounded, color: SailColors.gold),
                  SailChip(hasPost ? '상관 있음(실시간 시세)' : '상관 없음', icon: Icons.storefront_rounded,
                      color: hasPost ? SailColors.good : SailColors.textDim),
                ]),
                const SizedBox(height: 8),
                const Text('특산품(싸게 사요)', style: kSailDim),
                Wrap(spacing: 4, runSpacing: 4, children: [
                  for (final g in p.produces) SailChip(sailGood(g).name, color: SailColors.good),
                ]),
                const SizedBox(height: 4),
                const Text('수요품(비싸게 팔아요)', style: kSailDim),
                Wrap(spacing: 4, runSpacing: 4, children: [
                  for (final g in p.demands) SailChip(sailGood(g).name, color: SailColors.gold),
                ]),
                if (news != null) ...[
                  const SizedBox(height: 8),
                  Text(news.headline, style: kSailBody.copyWith(color: SailColors.warn, fontSize: 12.5)),
                ],
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    key: const ValueKey('sail-card-more'),
                    controller: _quotes,
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    iconColor: SailColors.holo,
                    collapsedIconColor: SailColors.holo,
                    title: const Text('시세·계절 힌트 자세히', style: TextStyle(color: SailColors.holo, fontSize: 13, fontWeight: FontWeight.w800)),
                    children: [
                if (hints.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('${season.label} 계절 시세 힌트', style: kSailDim),
                  for (final q in hints)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SailGoodBadge(q.goodId, size: 20),
                        const SizedBox(width: 6),
                        Expanded(child: Text(q.seasonHint, style: kSailBody.copyWith(fontSize: 12.5))),
                      ]),
                    ),
                ],
                const SizedBox(height: 8),
                Text(hasPost ? '지금 시세(사는 값 / 파는 값)' : '시세(소문)', style: kSailDim),
                for (final q in quotes)
                  if (q.buy != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(children: [
                        SailGoodBadge(q.goodId, size: 18),
                        const SizedBox(width: 6),
                        Expanded(child: Text(sailGood(q.goodId).name, style: kSailBody.copyWith(fontSize: 12.5))),
                        Text('${sailFmt(q.buy!)} / ${sailFmt(q.sell!)}', style: kSailBody.copyWith(fontSize: 12.5, color: SailColors.gold)),
                      ]),
                    ),
                if (!hasPost && quotes.first.buy == null)
                  const Text('시세를 몰라요. 선술집에서 소문을 사거나 직접 가 봐요.', style: kSailDim),
                if (!hasPost && quotes.first.infoAgeDays != null)
                  Text('${quotes.first.infoAgeDays!.floor()}일 전 소문이에요.', style: kSailDim),
                if (quotes.first.infoNote.isNotEmpty)
                  Text(quotes.first.infoNote, style: kSailDim),
                if (_rumorResult?.ok == true)
                  SailCrewLine(
                    compact: true,
                    beat: sailCrewBeat(SailCrewCue.rumorBought, encounter: portId.length),
                  ),
                    ],
                  ),
                ),
              ],
            )),
          ),
        ],
      ),
    );
  }
}
