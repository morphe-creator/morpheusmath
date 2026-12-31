/// 초등 과학 관찰 그림. 배경은 모두 `CustomPaint`로 그리고, 물체는
/// 이모지 스티커로 올린다. 문제 그림에는 글자·정답 표시를 넣지 않고,
/// 채점 뒤에만 [ElemSciArtView.mark]를 띄운다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_props.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_scene_sticker.dart';

/// 이모지 한 글자(실루엣이면 까맣게).
class ElemSciEmoji extends StatelessWidget {
  const ElemSciEmoji(this.emoji, {super.key, this.size = 40, this.silhouette = false, this.opacity = 1});

  final String emoji;
  final double size;
  final bool silhouette;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    Widget child = Text(
      emoji,
      textAlign: TextAlign.center,
      textScaler: TextScaler.noScaling,
      style: TextStyle(fontSize: size, height: 1.1),
    );
    if (silhouette) {
      child = ColorFiltered(
        colorFilter: ColorFilter.mode(
          const Color(0xFF15131C).withValues(alpha: 0.85 * opacity),
          BlendMode.srcIn,
        ),
        child: child,
      );
    } else if (opacity < 1) {
      child = Opacity(opacity: opacity, child: child);
    }
    return child;
  }
}

class ElemSciArtView extends StatelessWidget {
  const ElemSciArtView({
    super.key,
    required this.art,
    this.showLabels = false,
    this.mark,
    this.radius = 22,
  });

  final ElemSciArt art;
  final bool showLabels;

  /// 채점 뒤에만 넘긴다.
  final String? mark;
  final double radius;

  Widget _sticker(ElemSciSticker s, double w, double h) {
    final glyph = s.glyph;
    final scene = ElemSciSceneStickerPainter.handles(glyph);
    final prop = !scene && ElemSciProp.isProp(s.emoji);
    final person = ElemSciSceneStickerPainter.people.contains(glyph);
    final height = s.size * h * (person ? 1.5 : 1);
    final aspect = scene
        ? ElemSciSceneStickerPainter.aspect(glyph)
        : prop ? ElemSciProp.aspectOf(ElemSciProp.codeOf(s.emoji)) : 1.24;
    final boxHeight = scene || prop ? height : height * 1.18;
    final boxWidth = height * aspect;
    // Retain the data's anchor but keep every complete sticker within the
    // visible scene, even on narrow phones and strongly off-centre examples.
    final scale = math.min(1.0, math.min(w * .96 / boxWidth, h * .96 / boxHeight));
    final sh = boxHeight * scale, sw = boxWidth * scale;
    final left = (s.x * w - sw / 2).clamp(0.0, math.max(0.0, w - sw)).toDouble();
    final anchorY = (s.y + (person ? s.size * .18 : 0)) * h;
    final top = (anchorY - sh / 2).clamp(0.0, math.max(0.0, h - sh)).toDouble();
    Widget child;
    if (scene) {
      child = CustomPaint(
        key: ValueKey('elem-sci-scene-$glyph'),
        painter: ElemSciSceneStickerPainter(glyph),
      );
      if (s.isSilhouette) {
        child = ColorFiltered(colorFilter: const ColorFilter.mode(Color(0xD915131C), BlendMode.srcIn), child: child);
      }
    } else if (prop) {
      final code = ElemSciProp.codeOf(s.emoji);
      child = ElemSciProp(code, key: ValueKey('elem-sci-prop-$code'));
    } else {
      child = Center(child: ElemSciEmoji(glyph, size: height * scale, silhouette: s.isSilhouette));
    }
    return Positioned(
      left: left, top: top, width: sw, height: sh, child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth.isFinite ? c.maxWidth : 320.0;
          final h = c.maxHeight.isFinite ? c.maxHeight : w * 0.66;
          return SizedBox(
            width: w,
            height: h,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: ElemSciScenePainter(
                      bg: art.bg,
                      moon: art.moon,
                      showLabels: showLabels,
                      showSun: !art.stickers.any((s) => s.glyph == '🌈'),
                    ),
                  ),
                ),
                for (final s in art.stickers) _sticker(s, w, h),
                if (mark != null)
                  Positioned(
                    left: 10,
                    right: 10,
                    top: 10,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        key: const ValueKey('elem-sci-art-mark'),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF59D),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFF9A825), width: 2),
                        ),
                        child: Text(
                          '💡 $mark',
                          style: const TextStyle(
                            color: Color(0xFF4E342E),
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 장면 배경 화가. [t]는 0~1 움직임(물결·별 반짝임)에 쓴다.
class ElemSciScenePainter extends CustomPainter {
  ElemSciScenePainter({
    required this.bg,
    this.moon,
    this.showLabels = false,
    this.t = 0,
    this.showSun = true,
  });

  final ElemSciBg bg;
  final ElemSciMoon? moon;
  final bool showLabels;
  final double t;
  final bool showSun;

  @override
  void paint(Canvas canvas, Size size) {
    switch (bg) {
      case ElemSciBg.body:
        _body(canvas, size);
      case ElemSciBg.street:
        _street(canvas, size);
      case ElemSciBg.park:
        _park(canvas, size);
      case ElemSciBg.playground:
        _playground(canvas, size);
      case ElemSciBg.kitchen:
        _kitchen(canvas, size);
      case ElemSciBg.room:
        _room(canvas, size);
      case ElemSciBg.dark:
        _room(canvas, size);
        canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xD0080A18));
      case ElemSciBg.classroom:
        _classroom(canvas, size);
      case ElemSciBg.spring:
        _season(canvas, size, ElemSciBg.spring);
      case ElemSciBg.summer:
        _season(canvas, size, ElemSciBg.summer);
      case ElemSciBg.autumn:
        _season(canvas, size, ElemSciBg.autumn);
      case ElemSciBg.winter:
        _season(canvas, size, ElemSciBg.winter);
      case ElemSciBg.rain:
        _rain(canvas, size);
      case ElemSciBg.windy:
        _windy(canvas, size);
      case ElemSciBg.garden:
        _garden(canvas, size);
      case ElemSciBg.pond:
        _pond(canvas, size);
      case ElemSciBg.plant:
        _plant(canvas, size);
      case ElemSciBg.tank:
        paintTank(canvas, size, t);
      case ElemSciBg.wall:
        _wall(canvas, size);
      case ElemSciBg.sunrise:
        _sky(canvas, size, const Color(0xFF9FD3F5), const Color(0xFFFFC48A));
        _sun(canvas, Offset(size.width * 0.18, size.height * 0.72), size.height * 0.13);
        _hills(canvas, size, const Color(0xFF7CB46B), const Color(0xFF5E9E55));
      case ElemSciBg.day:
        _sky(canvas, size, const Color(0xFF4FA8F0), const Color(0xFFBDE3FF));
        _sun(canvas, Offset(size.width * 0.5, size.height * 0.2), size.height * 0.11);
        _cloud(canvas, Offset(size.width * 0.2, size.height * 0.28), size.width * 0.16);
        _cloud(canvas, Offset(size.width * 0.8, size.height * 0.34), size.width * 0.13);
        _hills(canvas, size, const Color(0xFF8BD06F), const Color(0xFF66B652));
      case ElemSciBg.sunset:
        _sky(canvas, size, const Color(0xFF6A4C93), const Color(0xFFFF9E5E));
        _sun(canvas, Offset(size.width * 0.82, size.height * 0.72), size.height * 0.13,
            color: const Color(0xFFFF7043));
        _hills(canvas, size, const Color(0xFF5B4A6B), const Color(0xFF3F3350));
      case ElemSciBg.night:
        _night(canvas, size);
    }
  }

  // ---------- 공용 조각 ----------

  static void _sky(Canvas c, Size s, Color top, Color bottom) {
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(Offset.zero & s),
    );
  }

  static void _ground(Canvas c, Size s, Color color, [double y = 0.7]) {
    final path = Path()
      ..moveTo(0, s.height * y)
      ..quadraticBezierTo(s.width * 0.5, s.height * (y - 0.05), s.width, s.height * y)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(path, Paint()..color = color);
  }

  static void _hills(Canvas c, Size s, Color back, Color front) {
    final p1 = Path()
      ..moveTo(0, s.height * 0.78)
      ..quadraticBezierTo(s.width * 0.25, s.height * 0.6, s.width * 0.55, s.height * 0.76)
      ..quadraticBezierTo(s.width * 0.8, s.height * 0.62, s.width, s.height * 0.72)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(p1, Paint()..color = back);
    final p2 = Path()
      ..moveTo(0, s.height * 0.88)
      ..quadraticBezierTo(s.width * 0.5, s.height * 0.76, s.width, s.height * 0.88)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(p2, Paint()..color = front);
  }

  static void _sun(Canvas c, Offset o, double r, {Color color = const Color(0xFFFFD54F)}) {
    c.drawCircle(o, r * 1.7, Paint()..color = color.withValues(alpha: 0.22));
    c.drawCircle(o, r * 1.3, Paint()..color = color.withValues(alpha: 0.3));
    c.drawCircle(o, r, Paint()..color = color);
  }

  static void _cloud(Canvas c, Offset o, double w, {Color color = Colors.white}) {
    final p = Paint()..color = color.withValues(alpha: 0.95);
    c.drawCircle(o.translate(-w * 0.28, w * 0.06), w * 0.22, p);
    c.drawCircle(o.translate(0, -w * 0.06), w * 0.3, p);
    c.drawCircle(o.translate(w * 0.3, w * 0.06), w * 0.22, p);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: o.translate(0, w * 0.14), width: w * 1.1, height: w * 0.3),
        Radius.circular(w * 0.15),
      ),
      p,
    );
  }

  static void _tree(Canvas c, Offset base, double h, Color canopy, {bool bare = false, bool snow = false}) {
    final trunk = Paint()..color = const Color(0xFF7B5236);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx - h * 0.06, base.dy - h * 0.55, h * 0.12, h * 0.55),
        Radius.circular(h * 0.03),
      ),
      trunk,
    );
    if (bare) {
      final b = Paint()
        ..color = const Color(0xFF7B5236)
        ..strokeWidth = h * 0.04
        ..strokeCap = StrokeCap.round;
      final top = base.translate(0, -h * 0.5);
      c.drawLine(top, top.translate(-h * 0.25, -h * 0.3), b);
      c.drawLine(top, top.translate(h * 0.22, -h * 0.34), b);
      c.drawLine(top.translate(0, -h * 0.1), top.translate(0, -h * 0.45), b);
      if (snow) {
        final w = Paint()..color = Colors.white;
        c.drawCircle(top.translate(-h * 0.25, -h * 0.31), h * 0.05, w);
        c.drawCircle(top.translate(h * 0.22, -h * 0.35), h * 0.05, w);
        c.drawCircle(top.translate(0, -h * 0.46), h * 0.05, w);
      }
      return;
    }
    final p = Paint()..color = canopy;
    final center = base.translate(0, -h * 0.7);
    c.drawCircle(center, h * 0.3, p);
    c.drawCircle(center.translate(-h * 0.22, h * 0.08), h * 0.22, p);
    c.drawCircle(center.translate(h * 0.22, h * 0.08), h * 0.22, p);
    c.drawCircle(
      center.translate(-h * 0.08, -h * 0.1),
      h * 0.12,
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
  }

  static void _stars(Canvas c, Size s, int count, int seed, double t) {
    final rnd = math.Random(seed);
    for (var i = 0; i < count; i++) {
      final o = Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height * 0.62);
      final phase = rnd.nextDouble();
      final tw = 0.45 + 0.55 * (0.5 + 0.5 * math.sin((t + phase) * math.pi * 2));
      final r = 1.2 + rnd.nextDouble() * 2.2;
      c.drawCircle(o, r * 2.2, Paint()..color = const Color(0xFFFFF8E1).withValues(alpha: 0.12 * tw));
      c.drawCircle(o, r, Paint()..color = const Color(0xFFFFF8E1).withValues(alpha: tw));
    }
  }

  // ---------- 장면 ----------

  void _body(Canvas c, Size s) {
    _sky(c, s, const Color(0xFFFFF3E0), const Color(0xFFFFE0B2));
    final center = Offset(s.width * 0.5, s.height * 0.5);
    final r = s.height * 0.3;
    final skin = Paint()..color = const Color(0xFFFFD7B5);
    // 사람 귀(옆쪽 반원).
    c.drawCircle(center.translate(-r * 0.98, 0), r * 0.2, skin);
    c.drawCircle(center.translate(r * 0.98, 0), r * 0.2, skin);
    c.drawCircle(center, r, skin);
    c.drawArc(Rect.fromCircle(center: center, radius: r), math.pi * 1.05, math.pi * 0.9, true,
        Paint()..color = const Color(0xFF4E342E));
    final eye = Paint()..color = const Color(0xFF3E2723);
    c.drawCircle(center.translate(-r * 0.36, r * 0.05), r * 0.09, eye);
    c.drawCircle(center.translate(r * 0.36, r * 0.05), r * 0.09, eye);
    c.drawCircle(center.translate(0, r * 0.28), r * 0.06, Paint()..color = const Color(0xFFE5A98A));
    c.drawArc(Rect.fromCenter(center: center.translate(0, r * 0.5), width: r * 0.5, height: r * 0.28),
        0, math.pi, false, Paint()
          ..color = const Color(0xFFD84315)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.06
          ..strokeCap = StrokeCap.round);
  }

  void _street(Canvas c, Size s) {
    _sky(c, s, const Color(0xFF8ECDF7), const Color(0xFFE3F4FF));
    _sun(c, Offset(s.width * 0.86, s.height * 0.14), s.height * 0.07);
    // 학교 건물.
    final school = Rect.fromLTWH(s.width * 0.55, s.height * 0.2, s.width * 0.38, s.height * 0.4);
    c.drawRect(school, Paint()..color = const Color(0xFFFFE0B2));
    c.drawRect(Rect.fromLTWH(school.left, school.top, school.width, s.height * 0.05),
        Paint()..color = const Color(0xFFE57373));
    final win = Paint()..color = const Color(0xFF90CAF9);
    for (var r = 0; r < 2; r++) {
      for (var i = 0; i < 4; i++) {
        c.drawRect(
          Rect.fromLTWH(school.left + school.width * (0.08 + i * 0.23), school.top + s.height * (0.1 + r * 0.13),
              school.width * 0.14, s.height * 0.08),
          win,
        );
      }
    }
    // 인도와 길.
    c.drawRect(Rect.fromLTWH(0, s.height * 0.6, s.width, s.height * 0.14), Paint()..color = const Color(0xFFD7CCC8));
    c.drawRect(Rect.fromLTWH(0, s.height * 0.74, s.width, s.height * 0.26), Paint()..color = const Color(0xFF78909C));
    final stripe = Paint()..color = Colors.white;
    for (var i = 0; i < 6; i++) {
      c.drawRect(Rect.fromLTWH(s.width * 0.12, s.height * (0.76 + i * 0.04), s.width * 0.16, s.height * 0.022), stripe);
    }
    // 은행나무 가로수.
    _tree(c, Offset(s.width * 0.08, s.height * 0.66), s.height * 0.5, const Color(0xFFFFCA28));
    _tree(c, Offset(s.width * 0.42, s.height * 0.66), s.height * 0.46, const Color(0xFFFFB300));
  }

  void _park(Canvas c, Size s) {
    _sky(c, s, const Color(0xFF64B5F6), const Color(0xFFD6EEFF));
    if (showSun) _sun(c, Offset(s.width * 0.85, s.height * 0.16), s.height * 0.08);
    _cloud(c, Offset(s.width * 0.25, s.height * 0.2), s.width * 0.14);
    _ground(c, s, const Color(0xFF9CCC65), 0.62);
    final path = Path()
      ..moveTo(s.width * 0.42, s.height)
      ..quadraticBezierTo(s.width * 0.5, s.height * 0.75, s.width * 0.62, s.height * 0.6)
      ..lineTo(s.width * 0.68, s.height * 0.6)
      ..quadraticBezierTo(s.width * 0.6, s.height * 0.78, s.width * 0.62, s.height)
      ..close();
    c.drawPath(path, Paint()..color = const Color(0xFFE6CFA1));
    _tree(c, Offset(s.width * 0.14, s.height * 0.7), s.height * 0.55, const Color(0xFF43A047));
    _tree(c, Offset(s.width * 0.9, s.height * 0.68), s.height * 0.45, const Color(0xFF66BB6A));
  }

  void _playground(Canvas c, Size s) {
    _sky(c, s, const Color(0xFF81D4FA), const Color(0xFFE1F5FE));
    _sun(c, Offset(s.width * 0.12, s.height * 0.15), s.height * 0.08);
    _ground(c, s, const Color(0xFFF3D9A4), 0.66);
    // 모래 알갱이.
    final rnd = math.Random(7);
    final dot = Paint()..color = const Color(0xFFD7B676);
    for (var i = 0; i < 60; i++) {
      c.drawCircle(Offset(rnd.nextDouble() * s.width, s.height * (0.7 + rnd.nextDouble() * 0.3)), 1.6, dot);
    }
    // 미끄럼틀.
    final ladder = Paint()
      ..color = const Color(0xFF1E88E5)
      ..strokeWidth = s.height * 0.025
      ..strokeCap = StrokeCap.round;
    final x0 = s.width * 0.18;
    c.drawLine(Offset(x0, s.height * 0.72), Offset(x0, s.height * 0.3), ladder);
    c.drawLine(Offset(x0 + s.width * 0.08, s.height * 0.72), Offset(x0 + s.width * 0.08, s.height * 0.3), ladder);
    for (var i = 0; i < 4; i++) {
      final y = s.height * (0.38 + i * 0.09);
      c.drawLine(Offset(x0, y), Offset(x0 + s.width * 0.08, y), ladder..strokeWidth = s.height * 0.015);
    }
    final slide = Path()
      ..moveTo(x0 + s.width * 0.08, s.height * 0.3)
      ..quadraticBezierTo(s.width * 0.38, s.height * 0.34, s.width * 0.48, s.height * 0.72)
      ..lineTo(s.width * 0.42, s.height * 0.72)
      ..quadraticBezierTo(s.width * 0.34, s.height * 0.42, x0 + s.width * 0.08, s.height * 0.38)
      ..close();
    c.drawPath(slide, Paint()..color = const Color(0xFFEF5350));
    // 그네.
    final frame = Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = s.height * 0.025
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(s.width * 0.82, s.height * 0.74), Offset(s.width * 0.88, s.height * 0.28), frame);
    c.drawLine(Offset(s.width * 0.98, s.height * 0.74), Offset(s.width * 0.92, s.height * 0.28), frame);
    c.drawLine(Offset(s.width * 0.6, s.height * 0.28), Offset(s.width, s.height * 0.28), frame);
    final rope = Paint()
      ..color = const Color(0xFF5D4037)
      ..strokeWidth = 2;
    c.drawLine(Offset(s.width * 0.66, s.height * 0.28), Offset(s.width * 0.66, s.height * 0.58), rope);
    c.drawLine(Offset(s.width * 0.76, s.height * 0.28), Offset(s.width * 0.76, s.height * 0.58), rope);
    c.drawRect(Rect.fromLTWH(s.width * 0.64, s.height * 0.58, s.width * 0.14, s.height * 0.03),
        Paint()..color = const Color(0xFFFFB300));
  }

  void _kitchen(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFFFF8E7));
    final tile = Paint()
      ..color = const Color(0xFFF0E2C8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var x = 0.0; x < s.width; x += s.width / 12) {
      c.drawLine(Offset(x, s.height * 0.4), Offset(x, s.height * 0.68), tile);
    }
    for (var y = s.height * 0.4; y < s.height * 0.68; y += s.height / 14) {
      c.drawLine(Offset(0, y), Offset(s.width, y), tile);
    }
    final window = Rect.fromLTWH(s.width * 0.35, s.height * 0.06, s.width * 0.3, s.height * 0.28);
    c.drawRect(window, Paint()..color = const Color(0xFFB3E5FC));
    _sun(c, Offset(window.right - window.width * 0.25, window.top + window.height * 0.35), s.height * 0.04);
    c.drawRect(window, Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5);
    c.drawLine(window.topCenter, window.bottomCenter, Paint()
      ..color = Colors.white
      ..strokeWidth = 4);
    // 조리대.
    c.drawRect(Rect.fromLTWH(0, s.height * 0.68, s.width, s.height * 0.05), Paint()..color = const Color(0xFF8D6E63));
    c.drawRect(Rect.fromLTWH(0, s.height * 0.73, s.width, s.height * 0.27), Paint()..color = const Color(0xFFBCAAA4));
    final door = Paint()
      ..color = const Color(0xFF8D6E63)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(s.width * (0.03 + i * 0.245), s.height * 0.77, s.width * 0.21, s.height * 0.2), door);
    }
  }

  void _room(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFE8EAF6));
    c.drawRect(Rect.fromLTWH(0, s.height * 0.78, s.width, s.height * 0.22), Paint()..color = const Color(0xFFD7A86E));
    final plank = Paint()
      ..color = const Color(0xFFB98A52)
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < s.width; x += s.width / 8) {
      c.drawLine(Offset(x, s.height * 0.78), Offset(x - s.width * 0.05, s.height), plank);
    }
    final window = Rect.fromLTWH(s.width * 0.55, s.height * 0.1, s.width * 0.34, s.height * 0.42);
    c.drawRect(window, Paint()..color = const Color(0xFFB3E5FC));
    _cloud(c, Offset(window.left + window.width * 0.4, window.top + window.height * 0.35), window.width * 0.35);
    _tree(c, Offset(window.left + window.width * 0.78, window.bottom), window.height * 0.7, const Color(0xFF66BB6A));
    c.drawRect(window, Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6);
    c.drawLine(window.topCenter, window.bottomCenter, Paint()
      ..color = Colors.white
      ..strokeWidth = 4);
    // 선반.
    c.drawRect(Rect.fromLTWH(s.width * 0.06, s.height * 0.62, s.width * 0.88, s.height * 0.03),
        Paint()..color = const Color(0xFFA1887F));
  }

  void _classroom(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFFFF3E0));
    final board = Rect.fromLTWH(s.width * 0.12, s.height * 0.08, s.width * 0.76, s.height * 0.36);
    c.drawRRect(RRect.fromRectAndRadius(board.inflate(6), const Radius.circular(6)),
        Paint()..color = const Color(0xFF8D6E63));
    c.drawRect(board, Paint()..color = const Color(0xFF2E7D5B));
    c.drawRect(Rect.fromLTWH(0, s.height * 0.8, s.width, s.height * 0.2), Paint()..color = const Color(0xFFD7A86E));
    final desk = Paint()..color = const Color(0xFFBCAAA4);
    final leg = Paint()
      ..color = const Color(0xFF6D4C41)
      ..strokeWidth = 4;
    for (final x in [0.12, 0.62]) {
      final r = Rect.fromLTWH(s.width * x, s.height * 0.6, s.width * 0.26, s.height * 0.05);
      c.drawRect(r, desk);
      c.drawLine(r.bottomLeft.translate(6, 0), r.bottomLeft.translate(6, s.height * 0.18), leg);
      c.drawLine(r.bottomRight.translate(-6, 0), r.bottomRight.translate(-6, s.height * 0.18), leg);
    }
  }

  void _season(Canvas c, Size s, ElemSciBg season) {
    switch (season) {
      case ElemSciBg.spring:
        _sky(c, s, const Color(0xFF9AD7FF), const Color(0xFFF1FAFF));
        _sun(c, Offset(s.width * 0.85, s.height * 0.15), s.height * 0.07);
        _ground(c, s, const Color(0xFFAED581), 0.66);
        _tree(c, Offset(s.width * 0.18, s.height * 0.74), s.height * 0.56, const Color(0xFFF8BBD0));
        _tree(c, Offset(s.width * 0.8, s.height * 0.72), s.height * 0.48, const Color(0xFFF48FB1));
        final rnd = math.Random(3);
        for (var i = 0; i < 26; i++) {
          final o = Offset(rnd.nextDouble() * s.width, s.height * (0.74 + rnd.nextDouble() * 0.24));
          c.drawCircle(o, 3.5, Paint()..color = i.isEven ? const Color(0xFFFFEB3B) : const Color(0xFFFF80AB));
        }
      case ElemSciBg.summer:
        _sky(c, s, const Color(0xFF1E88E5), const Color(0xFF90CAF9));
        final sun = Offset(s.width * 0.82, s.height * 0.18);
        final ray = Paint()
          ..color = const Color(0xFFFFD54F)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 10; i++) {
          final a = i * math.pi / 5 + t * math.pi * 2 * 0.1;
          c.drawLine(sun + Offset(math.cos(a), math.sin(a)) * s.height * 0.12,
              sun + Offset(math.cos(a), math.sin(a)) * s.height * 0.17, ray);
        }
        _sun(c, sun, s.height * 0.09, color: const Color(0xFFFFC107));
        c.drawRect(Rect.fromLTWH(0, s.height * 0.6, s.width, s.height * 0.1), Paint()..color = const Color(0xFF29B6F6));
        _ground(c, s, const Color(0xFF43A047), 0.7);
        _tree(c, Offset(s.width * 0.12, s.height * 0.78), s.height * 0.55, const Color(0xFF1B5E20));
        _tree(c, Offset(s.width * 0.88, s.height * 0.78), s.height * 0.5, const Color(0xFF2E7D32));
      case ElemSciBg.autumn:
        _sky(c, s, const Color(0xFF90CAF9), const Color(0xFFFFF3E0));
        _ground(c, s, const Color(0xFFD7B57A), 0.68);
        _tree(c, Offset(s.width * 0.18, s.height * 0.76), s.height * 0.56, const Color(0xFFFF7043));
        _tree(c, Offset(s.width * 0.5, s.height * 0.74), s.height * 0.46, const Color(0xFFFFB300));
        _tree(c, Offset(s.width * 0.84, s.height * 0.76), s.height * 0.52, const Color(0xFFE53935));
        final rnd = math.Random(5);
        for (var i = 0; i < 16; i++) {
          final o = Offset(rnd.nextDouble() * s.width, s.height * (0.2 + rnd.nextDouble() * 0.78));
          c.save();
          c.translate(o.dx, o.dy);
          c.rotate(rnd.nextDouble() * math.pi);
          c.drawOval(const Rect.fromLTWH(-6, -3, 12, 6),
              Paint()..color = i.isEven ? const Color(0xFFE65100) : const Color(0xFFFFA000));
          c.restore();
        }
      default:
        _sky(c, s, const Color(0xFF9FB4C7), const Color(0xFFE3EBF2));
        _ground(c, s, Colors.white, 0.66);
        _tree(c, Offset(s.width * 0.16, s.height * 0.72), s.height * 0.55, Colors.transparent, bare: true, snow: true);
        _tree(c, Offset(s.width * 0.45, s.height * 0.7), s.height * 0.45, Colors.transparent, bare: true, snow: true);
        final rnd = math.Random(11);
        final flake = Paint()..color = Colors.white;
        for (var i = 0; i < 46; i++) {
          final y = (rnd.nextDouble() + t * 0.3) % 1.0;
          c.drawCircle(Offset(rnd.nextDouble() * s.width, y * s.height), 2 + rnd.nextDouble() * 2.5, flake);
        }
    }
  }

  void _rain(Canvas c, Size s) {
    _sky(c, s, const Color(0xFF78909C), const Color(0xFFB0BEC5));
    _cloud(c, Offset(s.width * 0.25, s.height * 0.14), s.width * 0.28, color: const Color(0xFF90A4AE));
    _cloud(c, Offset(s.width * 0.72, s.height * 0.12), s.width * 0.3, color: const Color(0xFF78909C));
    _ground(c, s, const Color(0xFF7CB342), 0.74);
    c.drawOval(Rect.fromLTWH(s.width * 0.1, s.height * 0.84, s.width * 0.22, s.height * 0.06),
        Paint()..color = const Color(0xFF90CAF9));
    c.drawOval(Rect.fromLTWH(s.width * 0.66, s.height * 0.88, s.width * 0.2, s.height * 0.05),
        Paint()..color = const Color(0xFF90CAF9));
    final drop = Paint()
      ..color = const Color(0xFFE3F2FD)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final rnd = math.Random(9);
    for (var i = 0; i < 48; i++) {
      final x = rnd.nextDouble() * s.width;
      final y = ((rnd.nextDouble() + t) % 1.0) * s.height * 0.75 + s.height * 0.2;
      c.drawLine(Offset(x, y), Offset(x - 4, y + 12), drop);
    }
  }

  void _windy(Canvas c, Size s) {
    _sky(c, s, const Color(0xFF81D4FA), const Color(0xFFE1F5FE));
    _ground(c, s, const Color(0xFF9CCC65), 0.7);
    for (final x in [0.15, 0.42]) {
      c.save();
      c.translate(s.width * x, s.height * 0.76);
      c.skew(0.35, 0);
      _tree(c, Offset.zero, s.height * 0.5, const Color(0xFF66BB6A));
      c.restore();
    }
    final wind = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final y = s.height * (0.3 + i * 0.14);
      final p = Path()
        ..moveTo(s.width * 0.05, y)
        ..cubicTo(s.width * 0.3, y - 14, s.width * 0.45, y + 14, s.width * 0.6, y)
        ..arcToPoint(Offset(s.width * 0.6, y - 18), radius: const Radius.circular(9));
      c.drawPath(p, wind);
    }
  }

  void _garden(Canvas c, Size s) {
    _sky(c, s, const Color(0xFF90CAF9), const Color(0xFFE8F5E9));
    _sun(c, Offset(s.width * 0.88, s.height * 0.14), s.height * 0.07);
    _ground(c, s, const Color(0xFF8BC34A), 0.6);
    c.drawRect(Rect.fromLTWH(0, s.height * 0.8, s.width, s.height * 0.2), Paint()..color = const Color(0xFF8D6E63));
    final fence = Paint()..color = Colors.white;
    for (var x = 0.0; x < s.width; x += s.width / 14) {
      c.drawRect(Rect.fromLTWH(x, s.height * 0.46, s.width / 30, s.height * 0.18), fence);
    }
    c.drawRect(Rect.fromLTWH(0, s.height * 0.5, s.width, s.height * 0.025), fence);
  }

  void _pond(Canvas c, Size s) {
    _sky(c, s, const Color(0xFF81D4FA), const Color(0xFFE0F7FA));
    _ground(c, s, const Color(0xFF9CCC65), 0.5);
    final pond = Rect.fromLTWH(s.width * 0.22, s.height * 0.6, s.width * 0.56, s.height * 0.3);
    c.drawOval(pond.inflate(6), Paint()..color = const Color(0xFF795548));
    c.drawOval(pond, Paint()..color = const Color(0xFF4FC3F7));
    final ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    c.drawOval(Rect.fromCenter(center: pond.center.translate(-20, 4), width: 60, height: 14), ripple);
    c.drawOval(Rect.fromCenter(center: pond.center.translate(40, -10), width: 40, height: 10), ripple);
    final reed = Paint()
      ..color = const Color(0xFF33691E)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final x = pond.right - 6 + i * 6.0;
      c.drawLine(Offset(x, pond.center.dy + 10), Offset(x + 2, pond.top - 20 - i * 4), reed);
    }
  }

  void _plant(Canvas c, Size s) {
    _sky(c, s, const Color(0xFFB3E5FC), const Color(0xFFF1F8E9));
    _sun(c, Offset(s.width * 0.12, s.height * 0.14), s.height * 0.07);
    final soilTop = s.height * 0.66;
    c.drawRect(Rect.fromLTWH(0, soilTop, s.width, s.height - soilTop), Paint()..color = const Color(0xFF8D6E63));
    c.drawRect(Rect.fromLTWH(0, soilTop - 4, s.width, 8), Paint()..color = const Color(0xFF7CB342));
    final cx = s.width * 0.5;
    // 뿌리.
    final root = Paint()
      ..color = const Color(0xFFFFE0B2)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final dx in [-0.12, -0.05, 0.0, 0.06, 0.13]) {
      final p = Path()
        ..moveTo(cx, soilTop)
        ..quadraticBezierTo(cx + s.width * dx * 0.5, soilTop + s.height * 0.12, cx + s.width * dx, soilTop + s.height * 0.26);
      c.drawPath(p, root);
    }
    // 줄기.
    final stemTop = s.height * 0.26;
    c.drawLine(Offset(cx, soilTop), Offset(cx, stemTop), Paint()
      ..color = const Color(0xFF388E3C)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round);
    // 잎.
    final leaf = Paint()..color = const Color(0xFF66BB6A);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(cx, s.height * (side < 0 ? 0.5 : 0.42));
      c.rotate(side * -0.5);
      c.drawOval(Rect.fromLTWH(side < 0 ? -s.width * 0.16 : 0, -s.height * 0.04, s.width * 0.16, s.height * 0.08), leaf);
      c.restore();
    }
    // 꽃.
    final petal = Paint()..color = const Color(0xFFFF80AB);
    final fc = Offset(cx, stemTop);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      c.drawCircle(fc + Offset(math.cos(a), math.sin(a)) * s.height * 0.06, s.height * 0.05, petal);
    }
    c.drawCircle(fc, s.height * 0.045, Paint()..color = const Color(0xFFFFEB3B));
    if (showLabels) {
      _label(c, s, '꽃', fc.translate(s.width * 0.08, -s.height * 0.02), fc.translate(s.width * 0.2, -s.height * 0.08));
      _label(c, s, '잎', Offset(cx + s.width * 0.12, s.height * 0.39), Offset(cx + s.width * 0.27, s.height * 0.32));
      _label(c, s, '줄기', Offset(cx, s.height * 0.58), Offset(cx - s.width * 0.25, s.height * 0.56));
      _label(c, s, '뿌리', Offset(cx + s.width * 0.08, soilTop + s.height * 0.16), Offset(cx + s.width * 0.24, soilTop + s.height * 0.16));
    }
  }

  static void _label(Canvas c, Size s, String text, Offset from, Offset at) {
    c.drawLine(from, at, Paint()
      ..color = const Color(0xFF4E342E)
      ..strokeWidth = 2);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Color(0xFF3E2723), fontSize: 18, fontWeight: FontWeight.w900),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final box = Rect.fromCenter(center: at, width: tp.width + 16, height: tp.height + 8);
    c.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(10)), Paint()..color = const Color(0xFFFFF9C4));
    c.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(10)), Paint()
      ..color = const Color(0xFFF9A825)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
  }

  /// 수조(미니게임도 같이 쓴다). [phase]로 물결을 움직인다.
  static Rect tankRect(Size s) => Rect.fromLTWH(s.width * 0.14, s.height * 0.16, s.width * 0.72, s.height * 0.74);
  static double waterTop(Size s) => s.height * 0.32;

  static void paintTank(Canvas c, Size s, double phase) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFE3F2FD));
    c.drawRect(Rect.fromLTWH(0, s.height * 0.9, s.width, s.height * 0.1), Paint()..color = const Color(0xFFBCAAA4));
    final tank = tankRect(s);
    final wt = waterTop(s);
    final water = Path()..moveTo(tank.left, wt);
    for (var x = 0.0; x <= tank.width; x += 6) {
      final y = wt + math.sin((x / tank.width * 4 + phase * 2) * math.pi) * 4;
      water.lineTo(tank.left + x, y);
    }
    water
      ..lineTo(tank.right, tank.bottom)
      ..lineTo(tank.left, tank.bottom)
      ..close();
    c.drawPath(
      water,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF81D4FA), Color(0xFF0288D1)],
        ).createShader(tank),
    );
    // 바닥 자갈.
    final rnd = math.Random(2);
    for (var i = 0; i < 22; i++) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(tank.left + rnd.nextDouble() * tank.width, tank.bottom - 6 - rnd.nextDouble() * 6),
          width: 14,
          height: 8,
        ),
        Paint()..color = i.isEven ? const Color(0xFFBDBDBD) : const Color(0xFFA1887F),
      );
    }
    // 유리 벽과 반사광.
    c.drawRRect(
      RRect.fromRectAndRadius(tank, const Radius.circular(10)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    c.drawLine(tank.topLeft.translate(14, 20), tank.bottomLeft.translate(14, -30), Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round);
  }

  void _wall(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF263238));
    final wall = Rect.fromLTWH(s.width * 0.7, 0, s.width * 0.3, s.height);
    c.drawRect(wall, Paint()..color = const Color(0xFFF5E6C8));
    c.drawRect(Rect.fromLTWH(0, s.height * 0.82, s.width * 0.7, s.height * 0.18), Paint()..color = const Color(0xFF37474F));
    paintFlashlightBeam(c, s, Offset(s.width * 0.14, s.height * 0.62), wall.left, s.height * 0.5);
    paintFlashlight(c, Offset(s.width * 0.14, s.height * 0.62), s.height * 0.12);
  }

  static void paintFlashlight(Canvas c, Offset head, double h) {
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(head.dx - h * 1.6, head.dy - h * 0.22, h * 1.3, h * 0.44),
      Radius.circular(h * 0.12),
    );
    c.drawRRect(body, Paint()..color = const Color(0xFFFF7043));
    final headPath = Path()
      ..moveTo(head.dx - h * 0.32, head.dy - h * 0.22)
      ..lineTo(head.dx, head.dy - h * 0.38)
      ..lineTo(head.dx, head.dy + h * 0.38)
      ..lineTo(head.dx - h * 0.32, head.dy + h * 0.22)
      ..close();
    c.drawPath(headPath, Paint()..color = const Color(0xFFB0BEC5));
    c.drawCircle(head.translate(-h * 1.0, 0), h * 0.08, Paint()..color = Colors.white);
  }

  static void paintFlashlightBeam(Canvas c, Size s, Offset head, double wallX, double spread) {
    final beam = Path()
      ..moveTo(head.dx, head.dy - 6)
      ..lineTo(wallX, head.dy - spread)
      ..lineTo(wallX, head.dy + spread)
      ..lineTo(head.dx, head.dy + 6)
      ..close();
    c.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFFFF59D).withValues(alpha: 0.85),
            const Color(0xFFFFF59D).withValues(alpha: 0.25),
          ],
        ).createShader(Rect.fromPoints(head, Offset(wallX, head.dy + 1))),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(wallX + 8, head.dy), width: 30, height: spread * 2),
      Paint()..color = const Color(0xFFFFF9C4).withValues(alpha: 0.7),
    );
  }

  void _night(Canvas c, Size s) {
    _sky(c, s, const Color(0xFF0D1440), const Color(0xFF283593));
    _stars(c, s, 40, 21, t);
    final m = moon ?? ElemSciMoon.crescent;
    paintMoon(c, Offset(s.width * 0.72, s.height * 0.26), s.height * 0.13, m, const Color(0xFF141C4E));
    _hills(c, s, const Color(0xFF1A237E), const Color(0xFF111845));
    final house = Paint()..color = const Color(0xFF0B1033);
    final light = Paint()..color = const Color(0xFFFFE082);
    for (final x in [0.12, 0.3, 0.84]) {
      final r = Rect.fromLTWH(s.width * x, s.height * 0.72, s.width * 0.1, s.height * 0.16);
      c.drawRect(r, house);
      c.drawPath(
        Path()
          ..moveTo(r.left - 6, r.top)
          ..lineTo(r.center.dx, r.top - s.height * 0.07)
          ..lineTo(r.right + 6, r.top)
          ..close(),
        house,
      );
      c.drawRect(Rect.fromCenter(center: r.center, width: r.width * 0.36, height: r.height * 0.34), light);
    }
  }

  static void paintMoon(Canvas c, Offset o, double r, ElemSciMoon phase, Color sky) {
    final glow = Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.16);
    c.drawCircle(o, r * 1.5, glow);
    final moonPaint = Paint()..color = const Color(0xFFFFF176);
    switch (phase) {
      case ElemSciMoon.full:
        c.drawCircle(o, r, moonPaint);
        final crater = Paint()..color = const Color(0xFFFDD835).withValues(alpha: 0.6);
        c.drawCircle(o.translate(-r * 0.3, -r * 0.2), r * 0.16, crater);
        c.drawCircle(o.translate(r * 0.25, r * 0.3), r * 0.12, crater);
      case ElemSciMoon.half:
        c.save();
        c.clipRect(Rect.fromLTWH(o.dx, o.dy - r, r, r * 2));
        c.drawCircle(o, r, moonPaint);
        c.restore();
      case ElemSciMoon.crescent:
        c.save();
        final clip = Path()
          ..addOval(Rect.fromCircle(center: o, radius: r))
          ..addOval(Rect.fromCircle(center: o.translate(-r * 0.55, -r * 0.1), radius: r * 0.95))
          ..fillType = PathFillType.evenOdd;
        c.clipPath(clip);
        c.drawCircle(o, r, moonPaint);
        c.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ElemSciScenePainter old) =>
      old.bg != bg || old.moon != moon || old.showLabels != showLabels || old.t != t || old.showSun != showSun;
}
