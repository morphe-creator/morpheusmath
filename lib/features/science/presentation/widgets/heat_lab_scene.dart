import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/heat_flow.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

class HeatLabScene extends StatelessWidget {
  const HeatLabScene({
    super.key,
    required this.run,
  });

  final HeatLabRun run;

  static const heatSourceAsset = 'assets/science/heat_source_flame.webp';
  static const flameFrames = [
    'assets/science/heat_flame_0.webp',
    'assets/science/heat_flame_1.webp',
    'assets/science/heat_flame_2.webp',
    'assets/science/heat_flame_3.webp',
  ];

  /// 잘린 불꽃 PNG에서 속불(열원)이 바닥에서 얼마나 위에 있는지.
  static const flameCoreFromBottom = 0.52;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LabChrome.panel(fill: const Color(0xFF0E1A22)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: run.mode == HeatLabMode.paths &&
                run.path == HeatPath.conduction
            ? _ConductionScene(run: run)
            : run.mode == HeatLabMode.paths &&
                    run.path == HeatPath.convection
                ? _ConvectionScene(run: run)
                : run.mode == HeatLabMode.expand
                    ? _ExpandScene(run: run)
                    : run.mode == HeatLabMode.paths &&
                            run.path == HeatPath.radiation
                        ? _RadiationScene(run: run)
                        : CustomPaint(
                            painter: _HeatPainter(run: run),
                            child: const SizedBox.expand(),
                          ),
      ),
    );
  }
}

class _RadGeo {
  _RadGeo(this.size)
      : sun = Offset(size.width * 0.13, size.height * 0.50),
        earth = Offset(size.width * 0.40, size.height * 0.52),
        earthR = math.min(size.height * 0.24, size.width * 0.145);

  final Size size;
  final Offset sun;
  final Offset earth;
  final double earthR;
}

class _HeatCastAssets {
  static String eunseol(HeatCastMood mood) {
    switch (mood) {
      case HeatCastMood.cool:
        return 'assets/science/heat_cast/eunseol_cool.webp';
      case HeatCastMood.mild:
        return 'assets/science/heat_cast/eunseol_mild.webp';
      case HeatCastMood.hot:
        return 'assets/science/heat_cast/eunseol_hot.webp';
      case HeatCastMood.faint:
        return 'assets/science/heat_cast/eunseol_faint.webp';
    }
  }

  static String heukseol(HeatCastMood mood) {
    switch (mood) {
      case HeatCastMood.cool:
        return 'assets/science/heat_cast/heukseol_cool.webp';
      case HeatCastMood.mild:
        return 'assets/science/heat_cast/heukseol_mild.webp';
      case HeatCastMood.hot:
        return 'assets/science/heat_cast/heukseol_hot.webp';
      case HeatCastMood.faint:
        return 'assets/science/heat_cast/heukseol_faint.webp';
    }
  }

  /// 동훈 SD-B (고양이 귀 없음). 온도별 표정.
  static String donghun(HeatCastMood mood) {
    switch (mood) {
      case HeatCastMood.cool:
        return 'assets/science/heat_cast/donghun_cool.webp';
      case HeatCastMood.mild:
        return 'assets/science/heat_cast/donghun_mild.webp';
      case HeatCastMood.hot:
        return 'assets/science/heat_cast/donghun_hot.webp';
      case HeatCastMood.faint:
        return 'assets/science/heat_cast/donghun_faint.webp';
    }
  }
}

class _RadiationScene extends StatelessWidget {
  const _RadiationScene({required this.run});
  final HeatLabRun run;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final cardW = (size.width * 0.28).clamp(72.0, 96.0);
        const gap = 4.0;
        final avail = (size.height - 28).clamp(120.0, size.height);
        var cardH = ((avail - 2 * gap) / 3).clamp(72.0, 112.0);
        final colH = 3 * cardH + 2 * gap;
        final colTop = ((size.height - colH) / 2).clamp(8.0, size.height);
        final right = size.width - cardW - 6;
        final highTop = colTop;
        final midTop = colTop + cardH + gap;
        final eqTop = colTop + 2 * (cardH + gap);
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: [
            CustomPaint(
              painter: _HeatPainter(run: run),
              child: const SizedBox.expand(),
            ),
            // 고위도 · 은설 (올바른 은설 온도 표정)
            Positioned(
              left: right,
              top: highTop,
              width: cardW,
              height: cardH,
              child: _CastProfile(
                name: '은설',
                place: '고위도',
                celsius: HeatLabRun.celsiusOf(run.highLatitudeT),
                asset: _HeatCastAssets.eunseol(run.highLatitudeMood),
                arrowHint: '일사 약함',
              ),
            ),
            // 중위도 · 동훈 (고양이 귀 없는 SD-B)
            Positioned(
              left: right,
              top: midTop,
              width: cardW,
              height: cardH,
              child: _CastProfile(
                name: '동훈',
                place: '중위도',
                celsius: HeatLabRun.celsiusOf(run.midLatitudeT),
                asset: _HeatCastAssets.donghun(run.midLatitudeMood),
                arrowHint: '일사 보통',
              ),
            ),
            // 적도 · 흑설
            Positioned(
              left: right,
              top: eqTop,
              width: cardW,
              height: cardH,
              child: _CastProfile(
                name: '흑설',
                place: '적도',
                celsius: HeatLabRun.celsiusOf(run.equatorT),
                asset: _HeatCastAssets.heukseol(run.equatorMood),
                arrowHint: '일사 강함',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CastProfile extends StatelessWidget {
  const _CastProfile({
    required this.name,
    required this.place,
    required this.celsius,
    required this.asset,
    this.arrowHint,
  });

  final String name;
  final String place;
  final int celsius;
  final String asset;
  final String? arrowHint;

  @override
  Widget build(BuildContext context) {
    final mood = HeatLabRun.moodOfCelsius(celsius);
    final ring = switch (mood) {
      HeatCastMood.cool => const Color(0xFF81D4FA),
      HeatCastMood.mild => const Color(0xFFFFE082),
      HeatCastMood.hot => const Color(0xFFFF8A65),
      HeatCastMood.faint => const Color(0xFFEF9A9A),
    };
    final feel = switch (mood) {
      HeatCastMood.cool => '추움',
      HeatCastMood.mild => '보통',
      HeatCastMood.hot => '더움',
      HeatCastMood.faint => '기절',
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = (constraints.maxHeight * 0.48).clamp(36.0, 64.0);
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: constraints.maxWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (arrowHint != null)
                  Text(
                    '↓ $arrowHint',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ring.withValues(alpha: 0.9),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                Container(
                  width: side,
                  height: side,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ring, width: 2.2),
                    color: const Color(0xFF15202B),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      asset,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.18),
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (context, error, stack) => Icon(
                        Icons.person,
                        color: ring,
                        size: side * 0.45,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$name · $place',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: LabChrome.creamSoft,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '$celsius℃ $feel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ring,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ConductionScene extends StatelessWidget {
  const _ConductionScene({required this.run});
  final HeatLabRun run;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 108,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 0, 10),
            child: Column(
              children: [
                const Text(
                  '열원',
                  style: TextStyle(
                    color: LabChrome.creamSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Opacity(
                    opacity: run.heating ? 1 : 0.42,
                    child: Image.asset(
                      HeatLabScene.heatSourceAsset,
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (context, error, stack) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: CustomPaint(
            painter: _HeatPainter(run: run),
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}

class _ConvectionScene extends StatelessWidget {
  const _ConvectionScene({required this.run});
  final HeatLabRun run;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final room = Rect.fromLTWH(
          size.width * 0.08,
          size.height * 0.10,
          size.width * 0.84,
          size.height * 0.78,
        );
        final flameH = (room.height * 0.36).clamp(72.0, 140.0);
        final flameW = flameH * 0.42;
        final core = Offset(
          room.left + HeatLabRun.flameX * room.width,
          room.top + HeatLabRun.flameY * room.height,
        );
        final top = core.dy - (1 - HeatLabScene.flameCoreFromBottom) * flameH;
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _HeatPainter(run: run),
              child: const SizedBox.expand(),
            ),
            Positioned(
              left: core.dx - flameW / 2,
              top: top,
              width: flameW,
              height: flameH,
              child: Opacity(
                opacity: run.heating ? 1 : 0.38,
                child: _HeatFlame(run: run, width: flameW, height: flameH),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeatFlame extends StatelessWidget {
  const _HeatFlame({
    required this.run,
    required this.width,
    required this.height,
  });

  final HeatLabRun run;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final frame =
        run.flamePhase.floor().clamp(0, HeatLabScene.flameFrames.length - 1);
    return Image.asset(
      HeatLabScene.flameFrames[frame],
      width: width,
      height: height,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) => const SizedBox.shrink(),
    );
  }
}

class _ExpandScene extends StatelessWidget {
  const _ExpandScene({required this.run});
  final HeatLabRun run;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final flameH = (size.height * 0.36).clamp(84.0, 150.0);
        final flameW = flameH * 0.68;
        final spots = _flameSpots(size, flameW, flameH);
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _HeatPainter(run: run),
              child: const SizedBox.expand(),
            ),
            if (run.heating)
              for (final spot in spots)
                Positioned(
                  left: spot.dx,
                  top: spot.dy,
                  width: flameW,
                  height: flameH,
                  child: _HeatFlame(run: run, width: flameW, height: flameH),
                ),
          ],
        );
      },
    );
  }

  List<Offset> _flameSpots(Size size, double flameW, double flameH) {
    switch (run.expandKind) {
      case HeatExpandKind.bimetal:
        return [
          Offset(size.width * 0.5 - flameW / 2, size.height * 0.62),
        ];
      case HeatExpandKind.rail:
        return [
          Offset(size.width * 0.5 - flameW / 2, size.height * 0.64),
        ];
      case HeatExpandKind.cups:
        final boxLeft = 16.0;
        final boxW = size.width - 32;
        final cupW = math.min(90.0, boxW * 0.28);
        final left = boxLeft + 20 + cupW / 2 - flameW / 2;
        final right = boxLeft + 40 + cupW + cupW / 2 - flameW / 2;
        final top = size.height * 0.60;
        return [Offset(left, top), Offset(right, top)];
    }
  }
}

class _HeatPainter extends CustomPainter {
  _HeatPainter({required this.run});
  final HeatLabRun run;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    switch (run.mode) {
      case HeatLabMode.paths:
        switch (run.path) {
          case HeatPath.conduction:
            _conduction(canvas, size);
          case HeatPath.convection:
            _convection(canvas, size);
          case HeatPath.radiation:
            _radiation(canvas, size);
        }
      case HeatLabMode.expand:
        _expand(canvas, size);
    }
  }

  Color _warm(double t) {
    return Color.lerp(
      const Color(0xFF4FC3F7),
      const Color(0xFFFF7043),
      t.clamp(0.0, 1.0),
    )!;
  }

  void _label(
    Canvas canvas,
    String text,
    Offset o, {
    Color? color,
    double size = 11,
    FontWeight weight = FontWeight.w800,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? LabChrome.creamSoft,
          fontSize: size,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  void _labelCenter(
    Canvas canvas,
    String text,
    Offset c, {
    Color? color,
    double size = 11,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? LabChrome.creamSoft,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
  }

  void _conduction(Canvas canvas, Size size) {
    _label(canvas, '같은 열원 · 거리마다 온도', const Offset(8, 10), size: 13);
    final box = Rect.fromLTWH(8, 36, size.width - 16, size.height - 52);
    _rodRow(
      canvas,
      Rect.fromLTWH(box.left, box.top, box.width, box.height * 0.42),
      run.metal,
      '금속',
    );
    _rodRow(
      canvas,
      Rect.fromLTWH(
        box.left,
        box.top + box.height * 0.48,
        box.width,
        box.height * 0.42,
      ),
      run.wood,
      '나무',
    );
  }

  void _rodRow(Canvas canvas, Rect box, List<double> cells, String name) {
    _label(canvas, name, Offset(box.left, box.top), size: 12);
    final rodTop = box.top + 22;
    const rodH = 26.0;
    final cellW = box.width / cells.length;
    for (var i = 0; i < cells.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(box.left + i * cellW, rodTop, cellW - 1.1, rodH),
          const Radius.circular(3),
        ),
        Paint()..color = _warm(cells[i]),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(box.left, rodTop, box.width, rodH),
        const Radius.circular(3),
      ),
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    for (var p = 0; p < HeatLabRun.probeIndex.length; p++) {
      final i = HeatLabRun.probeIndex[p];
      if (i >= cells.length) continue;
      final x = box.left + (i + 0.5) * cellW;
      final cm = HeatLabRun.probeCm[p];
      final deg = HeatLabRun.celsiusOf(cells[i]);
      canvas.drawLine(
        Offset(x, rodTop + rodH),
        Offset(x, rodTop + rodH + 8),
        Paint()
          ..color = LabChrome.cream.withValues(alpha: 0.7)
          ..strokeWidth = 1.2,
      );
      canvas.drawCircle(
        Offset(x, rodTop + rodH / 2),
        3.2,
        Paint()..color = LabChrome.creamSoft.withValues(alpha: 0.9),
      );
      _labelCenter(
        canvas,
        '$deg℃',
        Offset(x, rodTop + rodH + 18),
        size: 11,
        color: _warm(cells[i]),
      );
      _labelCenter(
        canvas,
        '${cm}cm',
        Offset(x, rodTop + rodH + 32),
        size: 9,
        color: LabChrome.cream.withValues(alpha: 0.7),
      );
    }
  }

  void _convection(Canvas canvas, Size size) {
    final room = Rect.fromLTWH(
      size.width * 0.08,
      size.height * 0.10,
      size.width * 0.84,
      size.height * 0.78,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(room, const Radius.circular(12)),
      Paint()..color = const Color(0xFF15202B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(room, const Radius.circular(12)),
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _label(
      canvas,
      '대류 · 열기는 아래 불꽃에서, 멀수록 약해진다',
      Offset(room.left, 8),
      size: 12,
    );

    final flame = Offset(
      room.left + HeatLabRun.flameX * room.width,
      room.top + HeatLabRun.flameY * room.height,
    );
    _convectionField(canvas, room, flame);
    _convectionArrows(canvas, room);

    for (final p in run.fluid) {
      canvas.drawCircle(
        Offset(room.left + p.x * room.width, room.top + p.y * room.height),
        1.7 + p.t * 0.7,
        Paint()..color = _warm(p.t).withValues(alpha: 0.72),
      );
    }

    _labelCenter(
      canvas,
      '열원 ${run.heaterCelsius}℃',
      Offset(flame.dx, room.bottom + 12),
      size: 11,
      color: const Color(0xFFFFCC80),
    );
    _fieldProbe(canvas, room, 0.50, 0.42, '위');
    _fieldProbe(canvas, room, 0.18, 0.70, '옆');

    _label(
      canvas,
      '올라감',
      Offset(room.center.dx - 18, room.top + 16),
      color: const Color(0xFFFFAB91),
    );
    _label(
      canvas,
      '식음',
      Offset(room.right - 52, room.top + room.height * 0.16),
      color: const Color(0xFF81D4FA),
    );
    _label(
      canvas,
      '내려옴',
      Offset(room.right - 58, room.bottom - 40),
      color: const Color(0xFF81D4FA),
    );
  }

  void _convectionField(Canvas canvas, Rect room, Offset flame) {
    final glow = run.heating ? run.heaterPower : 0.18;
    final r = room.shortestSide * (0.22 + 0.20 * glow);
    final shader = RadialGradient(
      colors: [
        const Color(0xFFFF8A50).withValues(alpha: 0.42 * glow),
        const Color(0xFFFFB74D).withValues(alpha: 0.16 * glow),
        const Color(0x00FFCC80),
      ],
      stops: const [0.0, 0.38, 1.0],
    ).createShader(Rect.fromCircle(center: flame, radius: r));
    canvas.drawCircle(flame, r, Paint()..shader = shader);
  }

  void _fieldProbe(Canvas canvas, Rect room, double x, double y, String name) {
    final t = run.convectionFieldAt(x, y);
    final o = Offset(room.left + x * room.width, room.top + y * room.height);
    canvas.drawCircle(
      o,
      3.4,
      Paint()
        ..color = LabChrome.creamSoft.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    _label(
      canvas,
      '$name ${HeatLabRun.celsiusOf(t)}℃',
      Offset(o.dx + 6, o.dy - 14),
      size: 10,
      color: _warm(t),
    );
  }

  void _convectionArrows(Canvas canvas, Rect room) {
    final a = run.heating ? 0.55 : 0.18;
    final paint = Paint()
      ..color = const Color(0xFFFFCC80).withValues(alpha: a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final loop = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(room.center.dx, room.center.dy + 6),
          width: room.width * 0.46,
          height: room.height * 0.62,
        ),
      );
    canvas.drawPath(loop, paint);
    _arrowHead(
      canvas,
      Offset(room.center.dx, room.top + room.height * 0.16),
      const Offset(1, 0),
      const Color(0xFFFFCC80).withValues(alpha: a),
    );
    _arrowHead(
      canvas,
      Offset(room.center.dx, room.bottom - room.height * 0.22),
      const Offset(-1, 0),
      const Color(0xFF81D4FA).withValues(alpha: a),
    );
  }

  void _arrowHead(Canvas canvas, Offset tip, Offset dir, Color color) {
    final n = Offset(-dir.dy, dir.dx);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - dir.dx * 10 + n.dx * 6, tip.dy - dir.dy * 10 + n.dy * 6)
      ..lineTo(tip.dx - dir.dx * 10 - n.dx * 6, tip.dy - dir.dy * 10 - n.dy * 6)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _radiation(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF070B14),
    );
    _label(
      canvas,
      run.radiationBalanced ? '복사 · 들어오고 나가는 양이 비슷하다' : '복사 · 태양에서 지구로, 지구에서 우주로',
      const Offset(10, 8),
      size: 12,
    );

    final geo = _RadGeo(size);
    final sun = geo.sun;
    final earth = geo.earth;
    final earthR = geo.earthR;

    _sun(canvas, sun, 20 + 10 * (run.solarWm2 / HeatLabRun.solarRoom).clamp(0.4, 1.4));
    _rays(canvas, sun, earth, earthR);
    _earth(canvas, earth, earthR);
    _earthOutRays(canvas, earth, earthR);

    _labelCenter(canvas, '태양', Offset(sun.dx, sun.dy + 40), size: 12);
    _labelCenter(
      canvas,
      '태양복사 ${run.solarWm2.round()} W/m²',
      Offset(sun.dx, sun.dy + 54),
      size: 10,
      color: const Color(0xFFFFE082),
    );
    _labelCenter(
      canvas,
      '지구복사 ${run.meanEarthEmittedWm2.round()} W/m²',
      Offset(earth.dx + earthR + 4, earth.dy + earthR + 8),
      size: 10,
      color: const Color(0xFFFFAB91),
    );
    _labelCenter(
      canvas,
      '고위도 ${HeatLabRun.celsiusOf(run.highLatitudeT)}℃',
      Offset(earth.dx, earth.dy - earthR * 0.72),
      size: 10,
      color: const Color(0xFF81D4FA),
    );
    _labelCenter(
      canvas,
      '중위도 ${HeatLabRun.celsiusOf(run.midLatitudeT)}℃',
      Offset(earth.dx, earth.dy - earthR * 0.22),
      size: 10,
      color: const Color(0xFFFFE082),
    );
    _labelCenter(
      canvas,
      '적도 ${HeatLabRun.celsiusOf(run.equatorT)}℃',
      Offset(earth.dx, earth.dy + earthR * 0.08),
      size: 10,
      color: const Color(0xFFFF8A65),
    );
    // Insolation strength arrows (short → long toward equator).
    _insolationArrow(
      canvas,
      Offset(earth.dx + earthR + 10, earth.dy - earthR * 0.72),
      14,
      const Color(0xFF81D4FA),
    );
    _insolationArrow(
      canvas,
      Offset(earth.dx + earthR + 10, earth.dy - earthR * 0.22),
      22,
      const Color(0xFFFFE082),
    );
    _insolationArrow(
      canvas,
      Offset(earth.dx + earthR + 10, earth.dy + earthR * 0.08),
      32,
      const Color(0xFFFF8A65),
    );
    if (run.radiationBalanced) {
      _labelCenter(
        canvas,
        '열평형',
        Offset(size.width * 0.38, 28),
        size: 13,
        color: const Color(0xFF80CBC4),
      );
    }
  }

  void _insolationArrow(Canvas canvas, Offset tip, double len, Color color) {
    final start = Offset(tip.dx, tip.dy);
    final end = Offset(tip.dx + len, tip.dy);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, paint);
    final path = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(end.dx - 7, end.dy - 4.5)
      ..lineTo(end.dx - 7, end.dy + 4.5)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.9));
  }

  void _earthOutRays(Canvas canvas, Offset earth, double earthR) {
    final strength =
        (run.meanEarthEmittedWm2 / 240).clamp(0.0, 1.4);
    if (strength < 0.04) return;
    final glow = 0.18 + 0.55 * strength.clamp(0.0, 1.0);
    const n = 10;
    for (var k = 0; k < n; k++) {
      final ang = -1.15 + 2.3 * k / (n - 1);
      final dir = Offset(math.cos(ang), math.sin(ang));
      final start = earth + dir * earthR;
      final end = start + dir * (22 + 26 * strength);
      _dashedRay(
        canvas,
        start,
        end,
        glow,
        k + 3,
        color: const Color(0xFFFF8A65),
        width: 1.8,
      );
    }
  }

  void _sun(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r + 16,
      Paint()
        ..color = const Color(0xFFFFF59D).withValues(alpha: 0.12 + 0.22 * run.lamp),
    );
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFEE58));
    canvas.drawCircle(c, r * 0.62, Paint()..color = const Color(0xFFFFFDE7));
  }

  void _rays(Canvas canvas, Offset sun, Offset earth, double earthR) {
    final glow = 0.22 + 0.65 * run.lamp;
    final n = 7;
    for (var k = 0; k < n; k++) {
      final u = (k / (n - 1)) * 2 - 1;
      final y = earth.dy + u * earthR * 0.92;
      final dx = earth.dx - sun.dx;
      final dy = y - sun.dy;
      final hit = _circleHit(sun, Offset(dx, dy), earth, earthR);
      final end = hit ?? Offset(earth.dx + earthR + 24, y);
      _dashedRay(canvas, sun, end, glow, k, color: const Color(0xFFFFE082), width: 2.2);
    }
  }

  Offset? _circleHit(Offset origin, Offset dir, Offset c, double r) {
    final d = dir;
    final f = origin - c;
    final a = d.dx * d.dx + d.dy * d.dy;
    final b = 2 * (f.dx * d.dx + f.dy * d.dy);
    final cc = f.dx * f.dx + f.dy * f.dy - r * r;
    final disc = b * b - 4 * a * cc;
    if (disc < 0 || a == 0) return null;
    final s = math.sqrt(disc);
    final t1 = (-b - s) / (2 * a);
    final t2 = (-b + s) / (2 * a);
    final t = t1 > 0.02 ? t1 : (t2 > 0.02 ? t2 : -1.0);
    if (t <= 0) return null;
    return origin + d * t;
  }

  void _dashedRay(
    Canvas canvas,
    Offset a,
    Offset b,
    double glow,
    int seed, {
    Color color = const Color(0xFFFFE082),
    double width = 2.2,
  }) {
    final paint = Paint()
      ..color = color.withValues(alpha: glow)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    const segs = 18;
    final phase = (run.rayPhase + seed * 0.08) % 1.0;
    for (var i = 0; i < segs; i++) {
      final t0 = (i + phase) / segs;
      if (t0 >= 1) continue;
      if (i.isOdd) continue;
      final t1 = ((i + 0.55 + phase) / segs).clamp(0.0, 1.0);
      canvas.drawLine(
        Offset(a.dx + dx * t0, a.dy + dy * t0),
        Offset(a.dx + dx * t1, a.dy + dy * t1),
        paint,
      );
    }
  }

  void _earth(Canvas canvas, Offset c, double r) {
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    final bandH = (2 * r) / run.earthBand.length;
    for (var i = 0; i < run.earthBand.length; i++) {
      final top = c.dy - r + i * bandH;
      canvas.drawRect(
        Rect.fromLTWH(c.dx - r, top, r * 2, bandH + 0.6),
        Paint()..color = _warm(run.earthBand[i]),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(c.dx, c.dy - r, r, r * 2),
      Paint()..color = const Color(0xFF0D1B2A).withValues(alpha: 0.55),
    );
    canvas.restore();
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(c.dx - r + 6, c.dy),
      Offset(c.dx + r - 6, c.dy),
      Paint()
        ..color = const Color(0xFFFFE082).withValues(alpha: 0.55)
        ..strokeWidth = 1.2,
    );
  }

  void _expand(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final work = Rect.fromLTWH(16, 28, w - 32, h * 0.52);
    switch (run.expandKind) {
      case HeatExpandKind.bimetal:
        _label(canvas, '바이메탈 · 잘 늘어나는 쪽이 바깥으로', const Offset(12, 8), size: 13);
        _bimetal(canvas, work);
      case HeatExpandKind.rail:
        _label(canvas, '철길 틈 · 더우면 줄어든다', const Offset(12, 8), size: 13);
        _rails(canvas, Rect.fromLTWH(16, h * 0.22, w - 32, h * 0.32));
      case HeatExpandKind.cups:
        _label(canvas, '같은 불 · 물과 기름', const Offset(12, 8), size: 13);
        _cups(canvas, work);
    }
    if (run.heating) {
      _heatHaze(canvas, Offset(w * 0.5, h * 0.58), w * 0.22);
    }
  }

  void _heatHaze(Canvas canvas, Offset origin, double spread) {
    final paint = Paint()
      ..color = const Color(0x66FFCC80)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 5; i++) {
      final u = (run.flamePhase + i * 0.18) % 1.0;
      final x = origin.dx + math.sin((u + i) * math.pi * 2) * spread * 0.35;
      final y0 = origin.dy - u * 46;
      final y1 = y0 - 16;
      canvas.drawLine(Offset(x, y0), Offset(x + 4, y1), paint);
    }
  }

  void _bimetal(Canvas canvas, Rect box) {
    final bend = run.bimetalBend;
    final pathCu = Path();
    final pathFe = Path();
    const n = 24;
    for (var i = 0; i <= n; i++) {
      final t = i / n;
      final x = box.left + t * box.width;
      final y = box.center.dy + math.sin(t * math.pi) * 42 * bend;
      if (i == 0) {
        pathCu.moveTo(x, y - 7);
        pathFe.moveTo(x, y + 1);
      } else {
        pathCu.lineTo(x, y - 7);
        pathFe.lineTo(x, y + 1);
      }
    }
    canvas.drawPath(
      pathCu,
      Paint()
        ..color = const Color(0xFFFFB74D)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      pathFe,
      Paint()
        ..color = const Color(0xFF90A4AE)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    _label(
      canvas,
      '구리(잘 늘어남)',
      Offset(box.left, box.bottom - 18),
      color: const Color(0xFFFFB74D),
    );
    _label(
      canvas,
      '철',
      Offset(box.left + 120, box.bottom - 18),
      color: const Color(0xFFB0BEC5),
    );
  }

  void _rails(Canvas canvas, Rect box) {
    final gap = run.railGap * box.width;
    final y = box.center.dy;
    final leftEnd = box.center.dx - gap / 2;
    final rightStart = box.center.dx + gap / 2;
    final rail = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(Offset(box.left, y), Offset(leftEnd, y), rail);
    canvas.drawLine(Offset(rightStart, y), Offset(box.right, y), rail);
    final sleeper = Paint()
      ..color = const Color(0xFF6D4C41)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 7; i++) {
      final x = box.left + box.width * (i + 0.5) / 7;
      if ((x - box.center.dx).abs() < gap / 2 + 8) continue;
      canvas.drawLine(Offset(x, y - 14), Offset(x, y + 14), sleeper);
    }
    _label(canvas, '틈', Offset(box.center.dx - 10, y + 18));
  }

  void _cups(Canvas canvas, Rect box) {
    void cup(Rect r, double t, String name) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(8)),
        Paint()
          ..color = LabChrome.cream.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final fillH = r.height * 0.62;
      canvas.drawRect(
        Rect.fromLTWH(r.left + 4, r.bottom - fillH - 4, r.width - 8, fillH),
        Paint()..color = _warm(t).withValues(alpha: 0.55),
      );
      final mercury = r.bottom - 8 - (r.height - 20) * t;
      canvas.drawRect(
        Rect.fromLTWH(r.right - 10, mercury, 5, r.bottom - 10 - mercury),
        Paint()..color = const Color(0xFFE53935),
      );
      _label(canvas, name, Offset(r.left, r.top - 16));
    }

    final cupW = math.min(90.0, box.width * 0.28);
    cup(
      Rect.fromLTWH(box.left + 20, box.top + 18, cupW, box.height - 28),
      run.waterT,
      '물 · 잘 안 변함',
    );
    cup(
      Rect.fromLTWH(box.left + 40 + cupW, box.top + 18, cupW, box.height - 28),
      run.oilT,
      '기름 · 빨리 뜨거워짐',
    );
  }

  @override
  bool shouldRepaint(covariant _HeatPainter oldDelegate) => true;
}
