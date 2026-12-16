import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/boat_buoyancy.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/projectile_lab_scene.dart';

/// 뒤 수면 → 배·은설 → 앞 수면. 짐 2부터 당황, 침몰이면 구명조끼 SOS.
class BoatLabScene extends StatelessWidget {
  const BoatLabScene({
    super.key,
    required this.cargoCount,
    required this.density,
    required this.draft,
    required this.settled,
    required this.wreck,
    this.fxTime = 0,
    this.sinkProgress = 0,
  });

  final int cargoCount;
  final double density;
  final double draft;
  final bool settled;
  final bool wreck;
  final double fxTime;
  final double sinkProgress;

  static const boatAsset = 'assets/science/lab_boat_empty.webp';
  static const crateAsset = 'assets/science/lab_cargo_crate.webp';
  static const eunseolSit = 'assets/science/eunseol_boat_sit.webp';
  static const eunseolPanic = 'assets/science/eunseol_boat_panic.webp';
  static const eunseolSos = 'assets/science/eunseol_boat_sos.webp';

  static String eunseolSitAssetFor(int cargoCount) {
    if (cargoCount >= 2) return eunseolPanic;
    return eunseolSit;
  }

  static double waterLineOf(double height) => height * 0.60;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              CustomPaint(
                size: Size(w, h),
                painter: _SkyPainter(),
              ),
              CustomPaint(
                size: Size(w, h),
                painter: _WaterBackPainter(
                  density: density,
                  wreck: wreck,
                  sinkProgress: sinkProgress,
                ),
              ),
              Positioned(
                left: 10,
                top: 10,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xCC12182C),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: LabChrome.cream.withValues(alpha: 0.4)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      '${BoatBuoyancy.densityLabel(density)} ρ=${density.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: LabChrome.cream,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
              _BoatLayer(
                width: w,
                height: h,
                cargoCount: cargoCount,
                draft: draft,
                wreck: wreck,
                sinkProgress: sinkProgress,
              ),
              CustomPaint(
                size: Size(w, h),
                painter: _WaterOverlayPainter(
                  density: density,
                  wreck: wreck,
                  sinkProgress: sinkProgress,
                  fxTime: fxTime,
                ),
              ),
              if (wreck)
                _SosLayer(
                  width: w,
                  height: h,
                  fxTime: fxTime,
                ),
              if (wreck)
                CustomPaint(
                  size: Size(w, h),
                  painter: _BubblePainter(
                    fxTime: fxTime,
                    sinkProgress: sinkProgress,
                  ),
                ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: _SpeechChip(
                  line: BoatBuoyancy.reactionLine(cargoCount, wreck: wreck),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 밀도 두 큐브: ρ 0.8은 뜨고, ρ 1.2는 천천히 가라앉는다.
class DensityDropStrip extends StatefulWidget {
  const DensityDropStrip({super.key});

  @override
  State<DensityDropStrip> createState() => _DensityDropStripState();
}

class _DensityDropStripState extends State<DensityDropStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: SizedBox(
        height: 118,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            return CustomPaint(
              painter: _DensityTankPainter(t: _c.value),
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    );
  }
}

class _DensityTankPainter extends CustomPainter {
  _DensityTankPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final pad = 8.0;
    final title = TextPainter(
      text: const TextSpan(
        text: '밀도 비교  물 ρ=1.0',
        style: TextStyle(
          color: LabChrome.cream,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    title.paint(canvas, Offset(pad, 4));

    final tankH = size.height - 28;
    final tankW = (size.width - 24) / 2;
    _tank(canvas, Offset(pad, 22), tankW, tankH, rho: 0.8, sink: false);
    _tank(canvas, Offset(pad + tankW + 8, 22), tankW, tankH, rho: 1.2, sink: true);
  }

  void _tank(
    Canvas canvas,
    Offset origin,
    double w,
    double h, {
    required double rho,
    required bool sink,
  }) {
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(origin.dx, origin.dy, w, h),
      const Radius.circular(8),
    );
    canvas.drawRRect(r, Paint()..color = const Color(0xFF0E1A28));
    final waterTop = origin.dy + h * 0.28;
    final water = Rect.fromLTWH(origin.dx, waterTop, w, origin.dy + h - waterTop);
    canvas.drawRect(
      water,
      Paint()..color = const Color(0xFF29B6F6).withValues(alpha: 0.42),
    );
    canvas.drawLine(
      Offset(origin.dx, waterTop),
      Offset(origin.dx + w, waterTop),
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 1.4,
    );

    final cube = 18.0;
    final eased = sink ? (t * t * (3 - 2 * t)) : (0.5 + 0.5 * math.sin(t * math.pi * 2));
    final floatY = waterTop - cube * 0.45 + math.sin(t * math.pi * 2) * 2;
    final sinkY = waterTop + (h * 0.62 - cube) * eased;
    final y = sink ? sinkY : floatY;
    final x = origin.dx + w / 2 - cube / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, cube, cube),
        const Radius.circular(3),
      ),
      Paint()..color = sink ? const Color(0xFF6D4C41) : const Color(0xFFFFCC80),
    );
    if (sink) {
      for (var i = 0; i < 4; i++) {
        final bt = (t + i * 0.18) % 1.0;
        final by = y + cube - bt * 28;
        canvas.drawCircle(
          Offset(x + 4 + i * 3.4, by),
          1.6 + (1 - bt),
          Paint()..color = Colors.white.withValues(alpha: 0.55 * (1 - bt)),
        );
      }
    }
    final label = TextPainter(
      text: TextSpan(
        text: sink ? 'ρ 1.2  가라앉음' : 'ρ 0.8  뜸',
        style: const TextStyle(
          color: LabChrome.cream,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: w - 6);
    label.paint(canvas, Offset(origin.dx + 6, origin.dy + 4));
  }

  @override
  bool shouldRepaint(covariant _DensityTankPainter oldDelegate) =>
      oldDelegate.t != t;
}

class _SpeechChip extends StatelessWidget {
  const _SpeechChip({required this.line});

  final String line;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xE612182C),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: LabChrome.teal),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            '은설  $line',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _SosLayer extends StatelessWidget {
  const _SosLayer({
    required this.width,
    required this.height,
    required this.fxTime,
  });

  final double width;
  final double height;
  final double fxTime;

  @override
  Widget build(BuildContext context) {
    final waterLine = BoatLabScene.waterLineOf(height);
    final sosH = (height * 0.48).clamp(96.0, 188.0);
    final sosW = sosH * 0.62;
    final bob = math.sin(fxTime * 2.5) * 5;
    final left = width * 0.50;
    return Stack(
      children: [
        Positioned(
          left: left,
          top: waterLine - sosH * 0.78 + bob,
          width: sosW,
          height: sosH,
          child: const MagentaKeyedAsset(
            asset: BoatLabScene.eunseolSos,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
          ),
        ),
        Positioned(
          left: left + sosW * 0.62,
          top: waterLine - sosH * 0.62 + bob,
          child: const _SosFlag(),
        ),
      ],
    );
  }
}

class _SosFlag extends StatelessWidget {
  const _SosFlag();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFF6D00),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white, width: 1.6),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          'SOS',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 1.2,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _BoatLayer extends StatelessWidget {
  const _BoatLayer({
    required this.width,
    required this.height,
    required this.cargoCount,
    required this.draft,
    required this.wreck,
    required this.sinkProgress,
  });

  final double width;
  final double height;
  final int cargoCount;
  final double draft;
  final bool wreck;
  final double sinkProgress;

  @override
  Widget build(BuildContext context) {
    final boatW = (width * 0.88).clamp(220.0, 560.0);
    final boatH = boatW * 0.38;
    final waterLine = BoatLabScene.waterLineOf(height);
    final sink = draft.clamp(0.0, 2.3) * boatH * 0.52;
    final tilt = wreck ? 0.05 + 0.10 * sinkProgress.clamp(0.0, 1.0) : 0.0;
    final top = waterLine - boatH * 0.72 + sink;
    final sitH = boatH * 1.08;
    final sitW = sitH * 0.59;
    const cargoXs = [0.40, 0.57, 0.74];

    return Positioned(
      left: (width - boatW) / 2,
      top: top,
      width: boatW,
      height: boatH + 36,
      child: Transform.rotate(
        angle: tilt,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 28,
              height: boatH,
              child: Image.asset(
                BoatLabScene.boatAsset,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                errorBuilder: (context, error, stack) => CustomPaint(
                  painter: const _FallbackHullPainter(),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            if (!wreck)
              Positioned(
                left: boatW * 0.20 - sitW / 2,
                bottom: boatH * 0.40,
                width: sitW,
                height: sitH,
                child: MagentaKeyedAsset(
                  asset: BoatLabScene.eunseolSitAssetFor(cargoCount),
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            for (var i = 0; i < cargoCount; i++)
              Positioned(
                left: boatW * cargoXs[i] - boatW * 0.065,
                bottom: boatH * 0.43,
                width: boatW * 0.13,
                height: boatW * 0.13,
                child: Image.asset(
                  BoatLabScene.crateAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => const ColoredBox(
                    color: Color(0xFF8D6E63),
                    child: SizedBox.expand(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sky = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF8EC5E8),
            Color(0xFFB9DFF0),
            Color(0xFFE8F4FA),
          ],
        ).createShader(sky),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WaterBackPainter extends CustomPainter {
  _WaterBackPainter({
    required this.density,
    required this.wreck,
    required this.sinkProgress,
  });

  final double density;
  final bool wreck;
  final double sinkProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final waterTop = BoatLabScene.waterLineOf(size.height);
    final water = Rect.fromLTWH(0, waterTop, size.width, size.height);
    final thick = ((density - BoatBuoyancy.rhoMin) /
            (BoatBuoyancy.rhoMax - BoatBuoyancy.rhoMin))
        .clamp(0.0, 1.0);
    final deep = Color.lerp(const Color(0xFF0277BD), const Color(0xFF0D47A1), thick)!;
    final mid = Color.lerp(const Color(0xFF4FC3F7), const Color(0xFF1565C0), thick)!;
    final dim = 0.22 * sinkProgress.clamp(0.0, 1.0);
    canvas.drawRect(
      water,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(mid, const Color(0xFF0D47A1), dim)!,
            Color.lerp(deep, const Color(0xFF071A38), wreck ? 0.35 + dim : 0.08)!,
            (wreck ? const Color(0xFF051326) : deep),
          ],
        ).createShader(water),
    );
  }

  @override
  bool shouldRepaint(covariant _WaterBackPainter oldDelegate) {
    return oldDelegate.density != density ||
        oldDelegate.wreck != wreck ||
        oldDelegate.sinkProgress != sinkProgress;
  }
}

class _WaterOverlayPainter extends CustomPainter {
  _WaterOverlayPainter({
    required this.density,
    required this.wreck,
    required this.sinkProgress,
    required this.fxTime,
  });

  final double density;
  final bool wreck;
  final double sinkProgress;
  final double fxTime;

  @override
  void paint(Canvas canvas, Size size) {
    final waterTop = BoatLabScene.waterLineOf(size.height);
    final water = Rect.fromLTWH(0, waterTop, size.width, size.height);
    final thick = ((density - BoatBuoyancy.rhoMin) /
            (BoatBuoyancy.rhoMax - BoatBuoyancy.rhoMin))
        .clamp(0.0, 1.0);
    final deep = Color.lerp(const Color(0xFF0288D1), const Color(0xFF0D47A1), thick)!;
    final mid = Color.lerp(const Color(0xFF29B6F6), const Color(0xFF1565C0), thick)!;
    final dim = 0.18 * sinkProgress.clamp(0.0, 1.0);
    final surfaceA = wreck ? 0.38 : 0.32;
    canvas.drawRect(
      water,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(mid.withValues(alpha: surfaceA), const Color(0xFF0D47A1), dim)!,
            Color.lerp(
              deep.withValues(alpha: 0.40),
              const Color(0xFF0A2A55),
              wreck ? 0.22 + dim : 0.06,
            )!,
            (wreck ? const Color(0xFF071A38) : deep).withValues(alpha: 0.48),
          ],
        ).createShader(water),
    );
    final wave = math.sin(fxTime * 2.2) * 1.6;
    canvas.drawLine(
      Offset(0, waterTop + wave),
      Offset(size.width, waterTop - wave * 0.4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..strokeWidth = 2.4,
    );
    canvas.drawLine(
      Offset(0, waterTop + wave + 3),
      Offset(size.width, waterTop - wave * 0.4 + 3),
      Paint()
        ..color = mid.withValues(alpha: 0.35)
        ..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(covariant _WaterOverlayPainter oldDelegate) {
    return oldDelegate.density != density ||
        oldDelegate.wreck != wreck ||
        oldDelegate.sinkProgress != sinkProgress ||
        oldDelegate.fxTime != fxTime;
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({
    required this.fxTime,
    required this.sinkProgress,
  });

  final double fxTime;
  final double sinkProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final waterTop = BoatLabScene.waterLineOf(size.height);
    final cx = size.width * 0.5;
    final n = 14;
    for (var i = 0; i < n; i++) {
      final seed = (i * 17 + 3) / 23;
      final phase = (fxTime * (0.35 + seed * 0.4) + seed) % 1.0;
      final x = cx + math.sin(seed * 8 + fxTime) * size.width * 0.18;
      final y = waterTop + size.height * 0.32 * (1 - phase) + 8;
      if (y < waterTop - 4) continue;
      final r = 1.8 + 3.2 * (1 - phase) * (0.4 + sinkProgress);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = Colors.white.withValues(alpha: 0.18 + 0.45 * (1 - phase)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) {
    return oldDelegate.fxTime != fxTime ||
        oldDelegate.sinkProgress != sinkProgress;
  }
}

class _FallbackHullPainter extends CustomPainter {
  const _FallbackHullPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final hull = Path()
      ..moveTo(size.width * 0.04, size.height * 0.38)
      ..lineTo(size.width * 0.96, size.height * 0.38)
      ..lineTo(size.width * 0.88, size.height * 0.82)
      ..lineTo(size.width * 0.12, size.height * 0.82)
      ..close();
    canvas.drawPath(hull, Paint()..color = const Color(0xFF6D4C41));
    canvas.drawPath(
      hull,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFF3E2723),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.18,
          size.height * 0.12,
          size.width * 0.22,
          size.height * 0.28,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF8D6E63),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
