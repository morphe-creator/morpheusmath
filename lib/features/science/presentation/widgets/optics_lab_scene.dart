import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/science/domain/geometric_optics.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/projectile_lab_scene.dart';

class OpticsLabScene extends StatelessWidget {
  const OpticsLabScene({
    super.key,
    required this.kind,
    required this.converging,
    required this.objectDistance,
    required this.screenDistance,
    required this.image,
    required this.sharpness,
  });

  static const concaveAsset = 'assets/science/optics_mirror_concave.webp';
  static const convexAsset = 'assets/science/optics_mirror_convex.webp';
  static const objectAsset = 'assets/science/optics_candle.webp';
  static const imageAsset = 'assets/science/optics_image.webp';

  /// Wick / flame x in the candle PNG (handle sticks out to the right).
  static const candleAxisFrac = 0.438;

  final OpticsKind kind;
  final bool converging;
  final double objectDistance;
  final double screenDistance;
  final OpticsImage image;
  final double sharpness;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LabChrome.panel(fill: const Color(0xFF0C1420)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = OpticsBenchLayout(
              size: Size(constraints.maxWidth, constraints.maxHeight),
              kind: kind,
              converging: converging,
              objectDistance: objectDistance,
              screenDistance: screenDistance,
              image: image,
            );
            final convexVirtual = kind == OpticsKind.mirror &&
                !converging &&
                !image.real &&
                !image.atInfinity;
            return Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                CustomPaint(
                  painter: _OpticsBenchPainter(
                    layout: layout,
                    sharpness: sharpness,
                  ),
                  child: const SizedBox.expand(),
                ),
                if (!image.atInfinity && !convexVirtual)
                  _sprite(
                    layout.imageRect,
                    image.real ? objectAsset : imageAsset,
                    opacity: image.real ? 0.92 : 0.52,
                    flipY: image.magnification < 0,
                    keyed: true,
                  ),
                if (kind == OpticsKind.mirror)
                  _sprite(
                    layout.mirrorRect,
                    converging ? concaveAsset : convexAsset,
                    alignment: converging
                        ? Alignment.bottomCenter
                        : Alignment.centerLeft,
                  ),
                if (convexVirtual)
                  _sprite(
                    layout.imageRect,
                    imageAsset,
                    opacity: 0.78,
                    flipY: image.magnification < 0,
                    keyed: true,
                  ),
                _sprite(layout.objectRect, objectAsset, keyed: true),
                if (!image.atInfinity)
                  _natureChip(layout, image.real ? '실상' : '허상'),
                Positioned(
                  left: 8,
                  top: 8,
                  child: _ScreenImageButton(
                    image: image,
                    sharpness: sharpness,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _sprite(
    Rect rect,
    String asset, {
    double opacity = 1,
    bool flipY = false,
    bool keyed = false,
    Alignment alignment = Alignment.bottomCenter,
  }) {
    Widget child = keyed
        ? MagentaKeyedAsset(
            asset: asset,
            fit: BoxFit.contain,
            alignment: alignment,
          )
        : Image.asset(
            asset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            alignment: alignment,
          );
    if (flipY) {
      child = Transform.flip(flipY: true, child: child);
    }
    if (opacity < 0.99) {
      child = Opacity(opacity: opacity, child: child);
    }
    return Positioned(
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      child: IgnorePointer(child: child),
    );
  }

  Widget _natureChip(OpticsBenchLayout layout, String label) {
    final real = label == '실상';
    final rect = layout.imageRect;
    return Positioned(
      left: (rect.center.dx - 22).clamp(4.0, layout.size.width - 52),
      top: (rect.top - 22).clamp(4.0, layout.size.height - 24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xE012182C),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: real ? const Color(0xFFFFF59D) : const Color(0xFF81D4FA),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Text(
            label,
            style: TextStyle(
              inherit: false,
              color: real ? const Color(0xFFFFF59D) : const Color(0xFF81D4FA),
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.1,
              fontFamilyFallback: AppTypography.fontFallback,
            ),
          ),
        ),
      ),
    );
  }
}

class OpticsBenchLayout {
  OpticsBenchLayout({
    required this.size,
    required this.kind,
    required this.converging,
    required this.objectDistance,
    required this.screenDistance,
    required this.image,
  });

  final Size size;
  final OpticsKind kind;
  final bool converging;
  final double objectDistance;
  final double screenDistance;
  final OpticsImage image;

  static const _pad = 18.0;

  /// Leave headroom for the screen-preview chip.
  double get axisY => size.height * 0.70;

  /// Flame tip sits on the lens / mirror aperture rim.
  double get opticHalfH => size.height * 0.26;

  double get elemX {
    if (kind == OpticsKind.mirror) return size.width * 0.64;
    return size.width * 0.46;
  }

  double get pxPerUnit {
    if (kind == OpticsKind.mirror) {
      final left = (elemX - _pad - 12).clamp(40.0, size.width);
      final right = (size.width - elemX - _pad).clamp(40.0, size.width);
      return math.min(
        left / GeometricOptics.screenMax,
        right / 2.8,
      );
    }
    final left = (elemX - _pad).clamp(40.0, size.width);
    final right = (size.width - elemX - _pad).clamp(40.0, size.width);
    return math.min(
      left / GeometricOptics.objectMax,
      right / GeometricOptics.screenMax,
    );
  }

  double get fPx => GeometricOptics.fAbs * pxPerUnit;

  Offset get focusFront => Offset(elemX - fPx, axisY);
  Offset get focusBack => Offset(elemX + fPx, axisY);
  Offset get centerFront => Offset(elemX - 2 * fPx, axisY);
  Offset get centerBack => Offset(elemX + 2 * fPx, axisY);
  Offset get opticCenter => Offset(elemX, axisY);

  double get objectX => elemX - objectDistance * pxPerUnit;

  double get screenX => kind == OpticsKind.mirror
      ? elemX - screenDistance * pxPerUnit
      : elemX + screenDistance * pxPerUnit;

  double get imageX {
    if (_convexVirtual) return _convexVirtualAxisX;
    final d = image.distance;
    if (kind == OpticsKind.mirror) {
      return image.real ? elemX - d * pxPerUnit : elemX + d.abs() * pxPerUnit;
    }
    return image.real ? elemX + d * pxPerUnit : elemX - d.abs() * pxPerUnit;
  }

  bool get _convexVirtual =>
      kind == OpticsKind.mirror &&
      !converging &&
      !image.real &&
      !image.atInfinity;

  /// 볼록거울 허상. |v|·배율에 따라 유리 바로 뒤에서 조금 움직인다.
  double get _convexVirtualAxisX {
    final vAbs = image.distance.abs();
    final h = imageH;
    final w = h * 0.52;
    final faceClear = mirrorRect.right + 6 + w * OpticsLabScene.candleAxisFrac;
    final travel = ((vAbs - 0.22) / 0.62).clamp(0.0, 1.0);
    final span = (size.width - _pad - 10 - faceClear).clamp(18.0, 140.0);
    final x = faceClear + span * (0.06 + 0.55 * travel);
    final maxX = size.width - _pad - w * (1 - OpticsLabScene.candleAxisFrac);
    return x.clamp(faceClear, math.max(faceClear, maxX));
  }

  double get objectH => opticHalfH;

  double get imageH {
    final optical = objectH * image.magnification.abs();
    final maxH = math.max(objectH * 0.22, axisY - 16);
    if (_convexVirtual) {
      final minH = objectH * 0.12;
      final cap = math.min(objectH * 0.92, maxH);
      return optical.clamp(minH, cap);
    }
    return optical.clamp(objectH * 0.22, maxH);
  }

  Offset get objectTip => Offset(objectX, axisY - objectH);

  Offset get imageTip {
    final inverted = image.magnification < 0;
    return Offset(imageX, inverted ? axisY + imageH : axisY - imageH);
  }

  Rect _candleRect(double axisX, {required bool inverted, required double h}) {
    final w = h * 0.52;
    final left = axisX - w * OpticsLabScene.candleAxisFrac;
    if (inverted) {
      return Rect.fromLTWH(left, axisY, w, h);
    }
    return Rect.fromLTWH(left, axisY - h, w, h);
  }

  Rect get objectRect =>
      _candleRect(objectX, inverted: false, h: objectH);

  Rect get imageRect => _candleRect(
        imageX,
        inverted: image.magnification < 0,
        h: imageH,
      );

  Rect get mirrorRect {
    final h = size.height * 0.58;
    if (!converging) {
      // 반사면은 elemX, 뒷판은 허상 띠를 가리지 않게 좁힌다.
      final w = math.min(h * 0.18, math.max(22.0, size.width * 0.09));
      final left = elemX - w * 0.10;
      return Rect.fromLTWH(left, axisY - h * 0.48, w, h);
    }
    final w = h * 0.40;
    final left = elemX - w * 0.78;
    return Rect.fromLTWH(left, axisY - h * 0.50, w, h);
  }

  Rect get screenRect {
    final h = size.height * 0.36;
    return Rect.fromCenter(
      center: Offset(screenX, axisY - 6),
      width: 12,
      height: h,
    );
  }
}

class _OpticsBenchPainter extends CustomPainter {
  _OpticsBenchPainter({
    required this.layout,
    required this.sharpness,
  });

  final OpticsBenchLayout layout;
  final double sharpness;

  OpticsKind get kind => layout.kind;
  bool get converging => layout.converging;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [Color(0xFF152033), Color(0xFF0A1018)],
        ),
    );

    final axisY = layout.axisY;
    canvas.drawLine(
      Offset(8, axisY),
      Offset(size.width - 8, axisY),
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.38)
        ..strokeWidth = 1.3,
    );

    _markFocus(canvas);
    if (kind == OpticsKind.lens) {
      _drawLens(canvas);
    }
    _drawScreen(canvas);
    _drawImageLocus(canvas);
    _drawRays(canvas, size);
  }

  void _drawImageLocus(Canvas canvas) {
    if (layout.image.atInfinity) return;
    final real = layout.image.real;
    final x = layout.imageX;
    final h = layout.imageH;
    final inverted = layout.image.magnification < 0;
    final top = inverted ? layout.axisY : layout.axisY - h;
    final bot = inverted ? layout.axisY + h : layout.axisY;
    final color = real ? const Color(0xFFFFF59D) : const Color(0xFF81D4FA);
    final paint = Paint()
      ..color = color.withValues(alpha: real ? 0.85 : 0.7)
      ..strokeWidth = real ? 1.7 : 1.25
      ..strokeCap = StrokeCap.round;
    if (real) {
      canvas.drawLine(Offset(x, top), Offset(x, bot), paint);
    } else {
      _dashed(canvas, Offset(x, top), Offset(x, bot), paint);
    }
  }

  void _markFocus(Canvas canvas) {
    final fPaint = Paint()..color = const Color(0xFF80CBC4);
    final cPaint = Paint()
      ..color = const Color(0xFF80CBC4).withValues(alpha: 0.45);
    if (kind == OpticsKind.mirror) {
      if (converging) {
        canvas.drawCircle(layout.focusFront, 3.4, fPaint);
        canvas.drawCircle(layout.centerFront, 2.6, cPaint);
        _focusCaption(canvas, layout.focusFront);
      } else {
        canvas.drawCircle(layout.focusBack, 3.4, fPaint);
        canvas.drawCircle(layout.centerBack, 2.6, cPaint);
        _focusCaption(canvas, layout.focusBack);
      }
    } else {
      canvas.drawCircle(layout.focusFront, 3.2, fPaint);
      canvas.drawCircle(layout.focusBack, 3.2, fPaint);
      _focusCaption(canvas, layout.focusFront);
      _focusCaption(canvas, layout.focusBack);
    }
  }

  void _focusCaption(Canvas canvas, Offset f) {
    final tp = TextPainter(
      text: const TextSpan(
        text: '초점',
        style: TextStyle(
          inherit: false,
          color: Color(0xFFB2DFDB),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.0,
          fontFamilyFallback: AppTypography.fontFallback,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    tp.paint(canvas, Offset(f.dx - tp.width / 2, f.dy + 7));
  }

  void _drawLens(Canvas canvas) {
    final c = layout.opticCenter;
    final h = layout.opticHalfH * 2;
    final w = h * 0.18;
    final path = Path();
    if (converging) {
      path.moveTo(c.dx - w * 0.2, c.dy - h / 2);
      path.quadraticBezierTo(c.dx - w, c.dy, c.dx - w * 0.2, c.dy + h / 2);
      path.lineTo(c.dx + w * 0.2, c.dy + h / 2);
      path.quadraticBezierTo(c.dx + w, c.dy, c.dx + w * 0.2, c.dy - h / 2);
      path.close();
    } else {
      path.moveTo(c.dx - w, c.dy - h / 2);
      path.quadraticBezierTo(c.dx - w * 0.15, c.dy, c.dx - w, c.dy + h / 2);
      path.lineTo(c.dx + w, c.dy + h / 2);
      path.quadraticBezierTo(c.dx + w * 0.15, c.dy, c.dx + w, c.dy - h / 2);
      path.close();
    }
    canvas.drawPath(path, Paint()..color = const Color(0x6680DEEA));
    canvas.drawPath(
      path,
      Paint()
        ..color = LabChrome.cream
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
  }

  void _drawScreen(Canvas canvas) {
    final rect = RRect.fromRectAndRadius(
      layout.screenRect,
      const Radius.circular(2),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF5D4037),
          const Color(0xFFFFF59D),
          sharpness,
        )!,
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.45 + 0.4 * sharpness)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    if (layout.image.real && !layout.image.atInfinity && sharpness > 0.12) {
      final mid = layout.screenRect.center;
      final h = 10.0 + 22.0 * layout.image.magnification.abs().clamp(0.3, 1.4);
      final inverted = layout.image.magnification < 0;
      final flame = Path();
      if (inverted) {
        flame
          ..moveTo(mid.dx, mid.dy + h * 0.45)
          ..lineTo(mid.dx - 5, mid.dy - h * 0.1)
          ..lineTo(mid.dx + 5, mid.dy - h * 0.1)
          ..close();
      } else {
        flame
          ..moveTo(mid.dx, mid.dy - h * 0.45)
          ..lineTo(mid.dx - 5, mid.dy + h * 0.1)
          ..lineTo(mid.dx + 5, mid.dy + h * 0.1)
          ..close();
      }
      canvas.drawPath(
        flame,
        Paint()
          ..color = const Color(0xFFFFF59D).withValues(alpha: 0.25 + 0.7 * sharpness),
      );
    }
  }

  void _drawRays(Canvas canvas, Size size) {
    final tip = layout.objectTip;
    final elemX = layout.elemX;
    final axisY = layout.axisY;
    final hit = Offset(elemX, tip.dy);
    final o = layout.opticCenter;
    final solid = Paint()
      ..color = const Color(0xFFFFCC80).withValues(alpha: 0.78)
      ..strokeWidth = 1.55
      ..strokeCap = StrokeCap.round;
    final dash = Paint()
      ..color = const Color(0x99B3E5FC)
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    if (kind == OpticsKind.lens) {
      _drawLensRays(canvas, size, tip, hit, o, solid, dash);
      return;
    }

    if (!converging) {
      _drawConvexMirrorRays(canvas, tip, hit, o, solid, dash);
      return;
    }

    final f = converging ? layout.focusFront : layout.focusBack;
    canvas.drawLine(tip, hit, solid);

    if (converging && layout.image.real && !layout.image.atInfinity) {
      final imgTip = layout.imageTip;
      canvas.drawLine(hit, imgTip, solid);
      canvas.drawLine(tip, o, solid);
      canvas.drawLine(o, imgTip, solid);
      return;
    }

    final imgTip = layout.image.atInfinity
        ? Offset(elemX + layout.fPx * 2.4, axisY)
        : layout.imageTip;
    _reflectDiverging(canvas, hit, f, solid);
    _dashed(canvas, hit, imgTip, dash);
    canvas.drawLine(tip, o, solid);
    _dashed(canvas, o, imgTip, dash);
  }

  void _drawLensRays(
    Canvas canvas,
    Size size,
    Offset tip,
    Offset hit,
    Offset o,
    Paint solid,
    Paint dash,
  ) {
    final throughF = converging ? layout.focusBack : layout.focusFront;
    canvas.drawLine(tip, hit, solid);
    canvas.drawLine(tip, o, solid);

    if (layout.image.atInfinity) {
      _outRay(canvas, hit, throughF - hit, solid, size);
      _outRay(canvas, o, o - tip, solid, size);
      return;
    }

    final imgTip = layout.imageTip;
    if (layout.image.real) {
      canvas.drawLine(hit, imgTip, solid);
      canvas.drawLine(o, imgTip, solid);
      return;
    }

    // 허상: 렌즈 뒤(오른쪽)로는 실광선이 퍼지고, 점선 보조선이 물체 쪽 상에서 만난다.
    if (converging) {
      _outRay(canvas, hit, throughF - hit, solid, size);
    } else {
      _outRay(canvas, hit, hit - throughF, solid, size);
      _dashed(canvas, throughF, hit, dash);
    }
    _outRay(canvas, o, o - tip, solid, size);
    _dashed(canvas, imgTip, hit, dash);
    if (imgTip.dx < tip.dx - 1) {
      _dashed(canvas, imgTip, tip, dash);
    }
  }

  void _drawConvexMirrorRays(
    Canvas canvas,
    Offset tip,
    Offset hit,
    Offset o,
    Paint solid,
    Paint dash,
  ) {
    final imgTip = layout.image.atInfinity
        ? Offset(layout.elemX + layout.fPx * 1.2, layout.axisY)
        : layout.imageTip;
    canvas.drawLine(tip, hit, solid);
    canvas.drawLine(hit, _cappedConvexReflectEnd(hit), solid);
    canvas.drawLine(tip, o, solid);

    final clearX = layout.mirrorRect.right + 1;
    _dashed(canvas, _along(hit, imgTip, clearX), imgTip, dash);
    _dashed(canvas, Offset(clearX, layout.axisY), imgTip, dash);
  }

  Offset _cappedConvexReflectEnd(Offset hit) {
    const cap = 28 * math.pi / 180;
    final f = layout.focusBack;
    var vx = hit.dx - f.dx;
    var vy = hit.dy - f.dy;
    if (vx >= 0) vx = -math.max(vx.abs(), 1.0);
    final ang = math.atan2(vy.abs(), vx.abs());
    if (ang > cap) {
      vy = (vy.sign * math.tan(cap) * vx.abs()).toDouble();
    }
    final len = math.sqrt(vx * vx + vy * vy);
    if (len < 1e-4) {
      return Offset(hit.dx - 80, hit.dy);
    }
    final reach = math.max(layout.fPx * 1.8, 90.0);
    final dir = Offset(vx / len, vy / len);
    final back = dir.dx <= 0 ? dir : -dir;
    return hit + back * reach;
  }

  Offset _along(Offset a, Offset b, double x) {
    final dx = b.dx - a.dx;
    if (dx.abs() < 1e-3) return Offset(x, b.dy);
    final t = ((x - a.dx) / dx).clamp(0.0, 1.0);
    return Offset(x, a.dy + (b.dy - a.dy) * t);
  }

  void _reflectDiverging(
    Canvas canvas,
    Offset hit,
    Offset f,
    Paint paint,
  ) {
    final vx = hit.dx - f.dx;
    final vy = hit.dy - f.dy;
    if (vx.abs() + vy.abs() < 1e-3) return;
    canvas.drawLine(
      hit,
      Offset(hit.dx + vx * 1.6, hit.dy + vy * 1.6),
      paint,
    );
  }

  void _outRay(Canvas canvas, Offset origin, Offset dir, Paint paint, Size size) {
    final len = dir.distance;
    if (len < 1e-4) return;
    final n = dir / len;
    final reach = math.max(size.width, size.height) * 1.5;
    canvas.drawLine(origin, origin + Offset(n.dx * reach, n.dy * reach), paint);
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final d = b - a;
    final len = d.distance;
    if (len < 1) return;
    final n = math.max(4, (len / 7).ceil());
    for (var i = 0; i < n; i += 2) {
      final t0 = i / n;
      final t1 = ((i + 1) / n).clamp(0.0, 1.0);
      canvas.drawLine(Offset.lerp(a, b, t0)!, Offset.lerp(a, b, t1)!, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OpticsBenchPainter old) {
    return old.layout.kind != layout.kind ||
        old.layout.converging != layout.converging ||
        old.layout.objectDistance != layout.objectDistance ||
        old.layout.screenDistance != layout.screenDistance ||
        old.sharpness != sharpness ||
        old.layout.image.distance != layout.image.distance;
  }
}

/// 왼쪽 위: 지금 스크린에 맺힐 상을 예측해 보여 주는 작은 보기 창.
class _ScreenImageButton extends StatelessWidget {
  const _ScreenImageButton({
    required this.image,
    required this.sharpness,
  });

  final OpticsImage image;
  final double sharpness;

  bool get _hasImage => !image.atInfinity;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _open(context),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _frame(width: 86, height: 104),
            const SizedBox(height: 4),
            Text(
              image.real ? '실상의 모습' : '허상의 모습',
              maxLines: 1,
              style: TextStyle(
                inherit: false,
                color: LabChrome.creamSoft,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                height: 1.1,
                letterSpacing: 0.2,
                fontFamilyFallback: AppTypography.fontFallback,
                decoration: TextDecoration.none,
                shadows: const [
                  Shadow(
                    color: Color(0xE6000000),
                    offset: Offset(0, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _frame({required double width, required double height}) {
    final formed = _hasImage;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF3E2723),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD7CCC8), width: 1.6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 7, 7, 9),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: ColoredBox(
            color: formed
                ? Color.lerp(
                    const Color(0xFF2A2118),
                    image.real
                        ? const Color(0xFFFFF8E1)
                        : const Color(0xFF1A2A38),
                    image.real ? 0.42 : 0.22,
                  )!
                : const Color(0xFF1A120C),
            child: SizedBox(
              width: width,
              height: height,
              child: formed ? _predictedCandle() : _empty(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Text(
        image.atInfinity ? '아주 멀리' : '안 맺힘',
        textAlign: TextAlign.center,
        style: TextStyle(
          inherit: false,
          color: LabChrome.cream.withValues(alpha: 0.72),
          fontSize: 12,
          fontWeight: FontWeight.w800,
          height: 1.2,
          fontFamilyFallback: AppTypography.fontFallback,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }

  Widget _predictedCandle() {
    final mag = image.real
        ? image.magnification.abs().clamp(0.32, 1.55)
        : image.magnification.abs().clamp(0.14, 1.55);
    final inverted = image.magnification < 0;
    Widget child = MagentaKeyedAsset(
      asset: image.real
          ? OpticsLabScene.objectAsset
          : OpticsLabScene.imageAsset,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
    );
    if (inverted) {
      child = Transform.flip(flipY: true, child: child);
    }
    child = Transform.scale(scale: mag, child: child);
    if (image.real && sharpness < 0.92) {
      final blur = (1 - sharpness) * 2.4;
      if (blur > 0.35) {
        child = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: child,
        );
      }
    }
    return Opacity(
      opacity: image.real ? 0.95 : 0.62,
      child: child,
    );
  }

  Future<void> _open(BuildContext context) async {
    final nature = GeometricOptics.natureKo(image);
    final focus = image.atInfinity
        ? '상이 아주 멀리 가서 광학대에 안 모인다.'
        : !image.real
            ? '허상은 광선의 연장선이 모이는 자리라 스크린에는 안 맺힌다.'
            : sharpness >= 0.55
                ? '실상이 스크린 거리에 맞아, 스크린에도 또렷하다.'
                : sharpness > 0.12
                    ? '실상은 있다. 스크린을 상 거리에 더 가깝게 밀면 스크린에도 또렷해진다.'
                    : '실상은 광학대 위에 있다. 지금 스크린 위치에는 흐리거나 안 보인다.';
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: LabChrome.navyDeep,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: LabChrome.cream.withValues(alpha: 0.35)),
          ),
          title: Text(
            image.real ? '실상' : '허상',
            style: TextStyle(
              inherit: false,
              color: LabChrome.creamSoft,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              fontFamilyFallback: AppTypography.fontFallback,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _frame(width: 160, height: 196),
              const SizedBox(height: 12),
              Text(
                '$nature $focus',
                style: TextStyle(
                  inherit: false,
                  color: LabChrome.cream.withValues(alpha: 0.86),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                  fontFamilyFallback: AppTypography.fontFallback,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                '닫기',
                style: TextStyle(
                  inherit: false,
                  color: LabChrome.creamSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  fontFamilyFallback: AppTypography.fontFallback,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
