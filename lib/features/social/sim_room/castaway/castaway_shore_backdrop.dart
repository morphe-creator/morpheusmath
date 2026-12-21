import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The painted island stays fixed. Only the translucent sea and foam repaint.
class CastawayShoreBackdrop extends StatefulWidget {
  const CastawayShoreBackdrop({super.key});

  static const asset =
      'assets/images/social_sim/castaway/shore-v9-dialogue.webp';
  static const foamKey = ValueKey('castaway-shore-foam');
  static const sceneIds = {'beach', 'bag', 'drank', 'shared', 'names'};

  @override
  State<CastawayShoreBackdrop> createState() => _CastawayShoreBackdropState();
}

class _CastawayShoreBackdropState extends State<CastawayShoreBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tide = AnimationController(
    duration: const Duration(milliseconds: 8100),
    vsync: this,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _tide.value = 0;
    } else if (!_tide.isCompleted && !_tide.isAnimating) {
      _tide.forward();
    }
  }

  @override
  void dispose() {
    _tide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final alignment = box.maxWidth < box.maxHeight
          ? const Alignment(-.34, 0)
          : Alignment.center;
      return IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xff616b8a)),
            Image.asset(
              CastawayShoreBackdrop.asset,
              fit: BoxFit.cover,
              alignment: alignment,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.expand(),
            ),
            if (!MediaQuery.disableAnimationsOf(context))
              RepaintBoundary(
                child: CustomPaint(
                  key: CastawayShoreBackdrop.foamKey,
                  painter: _Foam(_tide, alignment),
                ),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x160c263b),
                    Color(0x000c263b),
                    Color(0xb51b2d45),
                  ],
                  stops: [0, .23, 1],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Foam extends CustomPainter {
  _Foam(this.tide, this.alignment) : super(repaint: tide);
  final Animation<double> tide;
  final Alignment alignment;

  // Hand-traced coastline coordinates in the unchanged 1250 × 703 artwork.
  static final _water = Path()
    ..moveTo(0, 234)
    ..lineTo(277, 242)
    ..cubicTo(383, 244, 535, 247, 585, 268)
    ..cubicTo(542, 298, 456, 319, 366, 351)
    ..cubicTo(247, 389, 125, 431, 0, 472)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    const imageSize = Size(1250, 703);
    final scale = math.max(
      size.width / imageSize.width,
      size.height / imageSize.height,
    );
    final imageRect = alignment.inscribe(imageSize * scale, Offset.zero & size);
    final p = tide.value;
    final ease = math.min(1.0, (p * (1 - p) * 16));
    final phase = p * math.pi * 4;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(imageRect.left, imageRect.top);
    canvas.scale(scale);
    canvas.clipPath(_water);
    for (var i = 0; i < 3; i++) {
      final w = math.sin(phase - i * .8);
      final shift = i * 24 + w * (3 + i);
      final strength = (ease * (15 + 16 * (.5 + .5 * w))).round();
      final ribbon = Path()
        ..moveTo(-12, 365 - shift)
        ..cubicTo(102, 354 - shift, 204, 327 - shift, 298, 311 - shift)
        ..cubicTo(355, 297 - shift, 438, 290 - shift, 511, 269 - shift * .55);
      canvas.drawPath(
        ribbon,
        Paint()
          ..color = const Color(0xfff3fbff).withAlpha(strength)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 + i * .25
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Foam oldDelegate) =>
      oldDelegate.tide != tide || oldDelegate.alignment != alignment;
}
