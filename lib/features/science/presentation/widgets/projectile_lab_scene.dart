import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/science/domain/projectile_motion.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

class ProjectileLabScene extends StatelessWidget {
  const ProjectileLabScene({super.key, required this.run});

  final ProjectileRun run;

  static const throwAsset = 'assets/science/eunseol_sd_throw.webp';
  static const wowAsset = 'assets/science/eunseol_sd_wow.webp';
  static const standAsset = 'assets/science/eunseol_sd_stand_keyed.webp';
  static const schoolAsset = 'assets/science/projectile_school.webp';
  static const schoolBrokenAsset = 'assets/science/projectile_school_broken.webp';
  static const skyAsset = 'assets/science/projectile_sky.webp';

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LabChrome.panel(fill: const Color(0xFF0E1A22)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            final layout = ProjectileLayout(size, run);
            final pose = run.phase == ProjectilePhase.surprise
                ? wowAsset
                : (run.phase == ProjectilePhase.idle && run.t == 0
                    ? throwAsset
                    : (run.phase == ProjectilePhase.flying && run.t < 0.32
                        ? throwAsset
                        : standAsset));
            final eun = layout.screenOf(0, 0);
            final eunH = math.min(size.height * 0.42, layout.mToPx * 4.4)
                .clamp(64.0, 168.0);
            final eunW = eunH * 0.58;
            final eunOnScreen = eun.dx > -eunW && eun.dx < size.width + 8;
            final schoolH = (layout.mToPx * 9.4).clamp(90.0, size.height * 0.72);
            final schoolW = schoolH * 1.08;
            final schoolBase = layout.screenOf(run.windowX, 0);
            final schoolOnScreen = run.gag &&
                schoolBase.dx > -schoolW &&
                schoolBase.dx < size.width + schoolW;
            return Stack(
              fit: StackFit.expand,
              children: [
                const Positioned.fill(
                  child: IgnorePointer(
                    child: Image(
                      image: AssetImage(skyAsset),
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
                CustomPaint(
                  painter: _WorldPainter(run: run, layout: layout),
                  child: const SizedBox.expand(),
                ),
                if (schoolOnScreen)
                  Positioned(
                    left: schoolBase.dx - schoolW * 0.42,
                    top: schoolBase.dy - schoolH + 6,
                    width: schoolW,
                    height: schoolH,
                    child: IgnorePointer(
                      child: MagentaKeyedAsset(
                        asset: run.shatter > 0.02
                            ? schoolBrokenAsset
                            : schoolAsset,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                if (eunOnScreen)
                  Positioned(
                    left: eun.dx - eunW * 0.55,
                    top: eun.dy - eunH + 10,
                    width: eunW,
                    height: eunH,
                    child: IgnorePointer(
                      child: MagentaKeyedAsset(
                        asset: pose,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 은설 SD 스프라이트의 마젠타 배경을 투명으로 뺀다.
class MagentaKeyedAsset extends StatefulWidget {
  const MagentaKeyedAsset({
    super.key,
    required this.asset,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
  });

  final String asset;
  final BoxFit fit;
  final Alignment alignment;

  @override
  State<MagentaKeyedAsset> createState() => _MagentaKeyedAssetState();
}

class _MagentaKeyedAssetState extends State<MagentaKeyedAsset> {
  static final _cache = <String, ui.Image>{};
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant MagentaKeyedAsset oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) _load();
  }

  Future<void> _load() async {
    final cached = _cache[widget.asset];
    if (cached != null) {
      if (mounted) setState(() => _image = cached);
      return;
    }
    final data = await rootBundle.load(widget.asset);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
    );
    final frame = await codec.getNextFrame();
    final keyed = await _keyMagenta(frame.image);
    _cache[widget.asset] = keyed;
    if (mounted) setState(() => _image = keyed);
  }

  static Future<ui.Image> _keyMagenta(ui.Image src) async {
    final bd = await src.toByteData(format: ui.ImageByteFormat.rawRgba);
    final bytes = bd!.buffer.asUint8List();
    for (var i = 0; i < bytes.length; i += 4) {
      final r = bytes[i];
      final g = bytes[i + 1];
      final b = bytes[i + 2];
      final a = bytes[i + 3];
      if (a == 0) continue;
      final nearWhite = r > 200 && g > 185 && b > 175;
      final skin =
          r > 170 && g > 110 && g < 200 && b < 160 && r > b + 40 && (r - g) < 90;
      final magenta = (r < b ? r : b) - g;
      final pink = (r - g) + (b - g) * 0.55;
      final keyPink = !nearWhite &&
          !skin &&
          (magenta > 18 ||
              (r > 140 && b > 70 && g < 165 && r > g + 18 && b > g * 0.55) ||
              (r > 160 && b > 90 && g < 150 && pink > 55));
      if (keyPink) {
        bytes[i + 3] = 0;
      }
    }
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      bytes,
      src.width,
      src.height,
      ui.PixelFormat.rgba8888,
      done.complete,
    );
    return done.future;
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    if (image == null) return const SizedBox.shrink();
    return RawImage(
      image: image,
      fit: widget.fit,
      alignment: widget.alignment,
      filterQuality: FilterQuality.medium,
    );
  }
}

class ProjectileLayout {
  ProjectileLayout(this.size, this.run);

  final Size size;
  final ProjectileRun run;

  double get viewWM => run.viewWM;

  double get viewHM => run.viewHM;

  double get mToPx =>
      math.min(size.width / viewWM, size.height / (viewHM + 2.2));

  double get groundY => size.height * 0.86;

  Offset screenOf(double x, double y) {
    final px = (x - run.camX) * mToPx + size.width * 0.16;
    final py = groundY - (y - run.camY) * mToPx;
    return Offset(px, py);
  }
}

class _WorldPainter extends CustomPainter {
  _WorldPainter({required this.run, required this.layout});

  final ProjectileRun run;
  final ProjectileLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    _ground(canvas, size);
    _ticks(canvas, size);
    _ghost(canvas);
    _peakFlag(canvas);
    _trail(canvas);
    _ball(canvas);
    _hud(canvas, size);
  }

  void _ground(Canvas canvas, Size size) {
    final x0 = run.camX - 4;
    final x1 = run.camX + layout.viewWM + 8;
    final p0 = layout.screenOf(
      x0,
      ProjectileMotion.groundYAt(x0, slopeDeg: run.slopeDeg),
    );
    final p1 = layout.screenOf(
      x1,
      ProjectileMotion.groundYAt(x1, slopeDeg: run.slopeDeg),
    );
    final fill = Path()
      ..moveTo(p0.dx, p0.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(size.width + 8, size.height + 8)
      ..lineTo(-8, size.height + 8)
      ..close();
    canvas.drawPath(fill, Paint()..color = const Color(0xFF7CB342));
    canvas.drawLine(
      p0,
      p1,
      Paint()
        ..color = const Color(0xFFC5E1A5)
        ..strokeWidth = 3,
    );
    final g0 = layout.screenOf(0, 0);
    canvas.drawCircle(g0, 5, Paint()..color = LabChrome.teal);
  }

  void _ticks(Canvas canvas, Size size) {
    final step = run.range >= 80 ? 20.0 : (run.range >= 30 ? 10.0 : 5.0);
    final start = (run.camX / step).floor() * step;
    final end = run.camX + layout.viewWM + 8;
    for (var x = start; x <= end; x += step) {
      if (x < -0.1) continue;
      final gy = ProjectileMotion.groundYAt(x, slopeDeg: run.slopeDeg);
      final o = layout.screenOf(x, gy);
      if (o.dx < -20 || o.dx > size.width + 20) continue;
      canvas.drawLine(
        o,
        o.translate(0, 8),
        Paint()
          ..color = LabChrome.cream.withValues(alpha: 0.45)
          ..strokeWidth = 1.2,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '${x.round()}',
          style: const TextStyle(
            color: Color(0xDD1B3A4A),
            fontSize: 9,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(o.dx - tp.width / 2, o.dy + 9));
    }
  }

  void _ghost(Canvas canvas) {
    final path = Path();
    const n = 48;
    for (var i = 0; i <= n; i++) {
      final u = i / n;
      final t = run.flight * u;
      final o = layout.screenOf(
        ProjectileMotion.xAt(t, speed: run.speed, angleDeg: run.angleDeg),
        ProjectileMotion.yAt(t, speed: run.speed, angleDeg: run.angleDeg),
      );
      if (i == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  void _peakFlag(Canvas canvas) {
    final o = layout.screenOf(
      ProjectileMotion.xAt(run.tPeak, speed: run.speed, angleDeg: run.angleDeg),
      run.peakH,
    );
    final px = ProjectileMotion.xAt(
      run.tPeak,
      speed: run.speed,
      angleDeg: run.angleDeg,
    );
    final g = layout.screenOf(
      px,
      ProjectileMotion.groundYAt(px, slopeDeg: run.slopeDeg),
    );
    canvas.drawLine(
      o,
      g,
      Paint()
        ..color = const Color(0x6680CBC4)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(o, 3.2, Paint()..color = const Color(0xFF80CBC4));
    final land = layout.screenOf(
      run.range,
      ProjectileMotion.groundYAt(run.range, slopeDeg: run.slopeDeg),
    );
    canvas.drawCircle(land, 4, Paint()..color = const Color(0xFFFFB74D));
  }

  void _trail(Canvas canvas) {
    if (run.samples.length < 3) return;
    if (run.phase == ProjectilePhase.returning ||
        run.phase == ProjectilePhase.surprise) {
      return;
    }
    final path = Path();
    var started = false;
    for (final s in run.samples) {
      final o = layout.screenOf(s.x, s.y);
      if (!started) {
        path.moveTo(o.dx, o.dy);
        started = true;
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFF8E1).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _ball(Canvas canvas) {
    if (run.phase == ProjectilePhase.idle && run.t == 0) return;
    if (run.phase == ProjectilePhase.returning ||
        run.phase == ProjectilePhase.surprise) {
      return;
    }
    if (run.phase == ProjectilePhase.flying && run.t < 0.12) return;
    final o = layout.screenOf(run.x, run.y);
    canvas.drawCircle(o, 7.5, Paint()..color = const Color(0xFFFFF8E1));
    canvas.drawCircle(
      o,
      7.5,
      Paint()
        ..color = const Color(0xFFBF360C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _hud(Canvas canvas, Size size) {
    final text = switch (run.phase) {
      ProjectilePhase.surprise => '유리창이…',
      ProjectilePhase.shatter || ProjectilePhase.returning => '멀리 간다',
      _ =>
        '${run.angleDeg}°  ·  ${ProjectileMotion.format(run.speed)} m/s',
    };
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFF1B3A4A),
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(12, 10));
  }

  @override
  bool shouldRepaint(covariant _WorldPainter oldDelegate) => true;
}
