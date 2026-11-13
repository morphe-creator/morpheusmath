import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

/// 교실·기숙사 문패. 나무판은 배경, 글자는 맨 위 레이어에 둔다.
class SchoolNameplate extends StatelessWidget {
  const SchoolNameplate({
    super.key,
    required this.label,
    this.subtitle,
    this.onTap,
    this.locked = false,
    this.compact = false,
    this.hanging = false,
    this.fill = const Color(0xFF4A2C12),
    this.ink = const Color(0xFFFFF3C4),
  });

  final String label;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool locked;
  final bool compact;
  final bool hanging;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final hang = hanging && !compact;
    final twoLine = subtitle != null && subtitle!.trim().isNotEmpty;
    final hangH = hang ? 18.0 : 0.0;
    final radius = compact ? 4.0 : 5.0;
    final fontSize = compact
        ? 13.0
        : (twoLine ? 14.0 : (hang ? 17.0 : 15.0));

    final labelStyle = TextStyle(
      inherit: false,
      color: ink,
      fontWeight: FontWeight.w800,
      fontSize: fontSize,
      height: 1.25,
      letterSpacing: hang ? 0.6 : 0.4,
      fontFamilyFallback: AppTypography.fontFallback,
      decoration: TextDecoration.none,
      shadows: const [
        Shadow(
          color: Color(0xF21A0C04),
          offset: Offset(0, 1),
          blurRadius: 2,
        ),
      ],
    );

    final textBlock = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (locked) ...[
          Icon(
            Icons.lock_outline,
            size: compact ? 13 : 14,
            color: ink,
          ),
          SizedBox(width: compact ? 5 : 6),
        ],
        if (twoLine)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: labelStyle,
                ),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: labelStyle.copyWith(
                    fontSize: fontSize - 1,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          )
        else
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: labelStyle,
          ),
      ],
    );

    final plate = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _SchoolNameplatePainter(
              fill: fill,
              locked: locked,
              hanging: hang,
              cornerRadius: radius,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : (twoLine ? 18 : 22),
            (compact ? 12 : (twoLine ? 10 : (hang ? 10 : 11))) + hangH,
            compact ? 16 : (twoLine ? 18 : 22),
            compact ? 12 : (twoLine ? 12 : (hang ? 14 : 12)),
          ),
          child: textBlock,
        ),
      ],
    );

    if (onTap == null) return plate;
    return HubTapObject(
      haptic: HubHapticKind.selection,
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: plate,
    );
  }
}

class _SchoolNameplatePainter extends CustomPainter {
  const _SchoolNameplatePainter({
    required this.fill,
    required this.locked,
    required this.hanging,
    required this.cornerRadius,
  });

  final Color fill;
  final bool locked;
  final bool hanging;
  final double cornerRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final hangH = hanging ? 18.0 : 0.0;
    final plate = Rect.fromLTWH(
      1.5,
      hangH + 1,
      size.width - 3,
      size.height - hangH - 2.2,
    );
    if (plate.width <= 0 || plate.height <= 0) return;

    final rrect = RRect.fromRectAndRadius(
      plate,
      Radius.circular(cornerRadius),
    );

    if (hanging) {
      _paintHanging(canvas, plate);
    }

    canvas.drawRRect(
      rrect.shift(const Offset(0, 2.2)),
      Paint()
        ..color = const Color(0x73000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2),
    );

    canvas.save();
    canvas.clipRRect(rrect);

    final wood = locked ? fill.withValues(alpha: 0.78) : fill;
    canvas.drawRect(plate, Paint()..color = wood);

    // Edge grain only — do not drag lines through the letter well.
    _paintEdgeGrain(canvas, plate);

    canvas.restore();

    canvas.drawRRect(
      rrect.inflate(1.1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..color = const Color(0xFF6B4A16),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..shader = ui.Gradient.linear(
          plate.topCenter,
          plate.bottomCenter,
          const [
            Color(0xFFF6E7B8),
            Color(0xFFC9A04A),
            Color(0xFF8A6418),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );

    final inset = hanging ? 10.0 : 8.0;
    final rivetR = hanging ? 2.6 : 2.3;
    _rivet(canvas, Offset(plate.left + inset, plate.top + inset), rivetR);
    _rivet(canvas, Offset(plate.right - inset, plate.top + inset), rivetR);
    _rivet(canvas, Offset(plate.left + inset, plate.bottom - inset), rivetR);
    _rivet(canvas, Offset(plate.right - inset, plate.bottom - inset), rivetR);
  }

  void _paintHanging(Canvas canvas, Rect plate) {
    final leftX = plate.left + 16;
    final rightX = plate.right - 16;
    final barY = 3.0;
    final eyeY = plate.top + 1;

    _chain(canvas, Offset(leftX, barY), Offset(leftX, eyeY));
    _chain(canvas, Offset(rightX, barY), Offset(rightX, eyeY));

    final barRect = Rect.fromCenter(
      center: Offset(plate.center.dx, barY),
      width: plate.width * 0.62,
      height: 4.2,
    );
    final bar = RRect.fromRectAndRadius(barRect, const Radius.circular(2));
    canvas.drawRRect(
      bar.shift(const Offset(0, 1)),
      Paint()..color = const Color(0x66000000),
    );
    canvas.drawRRect(
      bar,
      Paint()
        ..shader = ui.Gradient.linear(
          barRect.topCenter,
          barRect.bottomCenter,
          const [Color(0xFFE8C878), Color(0xFF8A6418)],
        ),
    );

    _eyelet(canvas, Offset(leftX, eyeY));
    _eyelet(canvas, Offset(rightX, eyeY));
  }

  void _chain(Canvas canvas, Offset from, Offset to) {
    const n = 4;
    for (var i = 0; i < n; i++) {
      final t = (i + 0.5) / n;
      final c = Offset.lerp(from, to, t)!;
      final link = Rect.fromCenter(
        center: c,
        width: i.isEven ? 5.2 : 3.6,
        height: i.isEven ? 3.6 : 5.2,
      );
      canvas.drawOval(
        link,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15
          ..color = const Color(0xFFD4B05A),
      );
    }
  }

  void _eyelet(Canvas canvas, Offset c) {
    canvas.drawCircle(
      c,
      3.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFFE8C878),
    );
    canvas.drawCircle(c, 1.4, Paint()..color = const Color(0xFF3A2410));
  }

  void _paintEdgeGrain(Canvas canvas, Rect plate) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x221A0C04);
    const edge = 5.0;
    canvas.drawLine(
      Offset(plate.left + 4, plate.top + edge),
      Offset(plate.right - 4, plate.top + edge),
      paint,
    );
    canvas.drawLine(
      Offset(plate.left + 4, plate.bottom - edge),
      Offset(plate.right - 4, plate.bottom - edge),
      paint,
    );
  }

  void _rivet(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r + 1.0,
      Paint()..color = const Color(0x66000000),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c.translate(-r * 0.28, -r * 0.28),
          r * 1.35,
          const [
            Color(0xFFF8E7B0),
            Color(0xFFC9A04A),
            Color(0xFF6B4A16),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
    final slot = Paint()
      ..color = const Color(0x996B4010)
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      c.translate(-r * 0.48, 0),
      c.translate(r * 0.48, 0),
      slot,
    );
  }

  @override
  bool shouldRepaint(covariant _SchoolNameplatePainter old) {
    return old.fill != fill ||
        old.locked != locked ||
        old.hanging != hanging ||
        old.cornerRadius != cornerRadius;
  }
}


/// 교실 오른쪽 상단: 로비로 나가기.
class ClassroomDoorExitButton extends StatelessWidget {
  const ClassroomDoorExitButton({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  static const _fill = Color(0xFF4A2C12);
  static const _ink = Color(0xFFFFF3C4);
  static const _edge = Color(0xFFC9A04A);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '로비로 나가기',
      child: HubTapObject(
        haptic: HubHapticKind.selection,
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _fill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _edge, width: 1.6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x73000000),
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.arrow_back,
                  size: 16,
                  color: _ink,
                ),
                const SizedBox(width: 6),
                Text(
                  '로비로',
                  maxLines: 1,
                  style: TextStyle(
                    inherit: false,
                    color: _ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    height: 1.1,
                    letterSpacing: 0.4,
                    fontFamilyFallback: AppTypography.fontFallback,
                    decoration: TextDecoration.none,
                    shadows: const [
                      Shadow(
                        color: Color(0xF21A0C04),
                        offset: Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
