/// 호롱이와 대결 스킬전의 그림 효과. 게임 규칙이나 진행 상태는 바꾸지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';

class PvpSkillTheme {
  const PvpSkillTheme(this.dark, this.mid, this.main, this.light);
  final Color dark;
  final Color mid;
  final Color main;
  final Color light;

  static PvpSkillTheme of(LoungeSkillKind? kind) => switch (kind) {
    LoungeSkillKind.red => const PvpSkillTheme(
      Color(0xFF2A0718),
      Color(0xFF8E1738),
      Color(0xFFFF5A45),
      Color(0xFFFFE7A0),
    ),
    LoungeSkillKind.blue => const PvpSkillTheme(
      Color(0xFF041A38),
      Color(0xFF07518E),
      Color(0xFF2EB5FF),
      Color(0xFFC9F7FF),
    ),
    LoungeSkillKind.green => const PvpSkillTheme(
      Color(0xFF04251C),
      Color(0xFF0B6545),
      Color(0xFF4BE08A),
      Color(0xFFE8FFB0),
    ),
    LoungeSkillKind.yellow => const PvpSkillTheme(
      Color(0xFF2C2204), Color(0xFF80620A), Color(0xFFFFE04A), Color(0xFFFFF7C2),
    ),
    LoungeSkillKind.pink => const PvpSkillTheme(
      Color(0xFF300B25), Color(0xFF84265F), Color(0xFFFF7AC8), Color(0xFFFFD9F0),
    ),
    LoungeSkillKind.orange => const PvpSkillTheme(
      Color(0xFF301404), Color(0xFF8C4210), Color(0xFFFF9A2E), Color(0xFFFFE0B0),
    ),
    LoungeSkillKind.blackHole => const PvpSkillTheme(
      Color(0xFF13092B), Color(0xFF44247F), Color(0xFF9B6BFF), Color(0xFFE5D9FF),
    ),
    LoungeSkillKind.whiteHole => const PvpSkillTheme(
      Color(0xFF16203A), Color(0xFF45577E), Color(0xFFDCE6FF), Color(0xFFFFFFFF),
    ),
    null => const PvpSkillTheme(
      Color(0xFF171310), Color(0xFF2C2520), Color(0xFF77706A), Color(0xFFAAA39C),
    ),
  };
}

const _gray = ColorFilter.matrix(<double>[
  0.23, 0.48, 0.09, 0, 0,
  0.23, 0.48, 0.09, 0, 0,
  0.23, 0.48, 0.09, 0, 0,
  0, 0, 0, 1, 0,
]);

Path _starPath(Offset c, double outer, double inner, int points, {double rot = -math.pi / 2}) {
  final p = Path();
  for (var i = 0; i < points * 2; i++) {
    final r = i.isEven ? outer : inner;
    final a = rot + i * math.pi / points;
    final o = c + Offset(math.cos(a) * r, math.sin(a) * r);
    if (i == 0) {
      p.moveTo(o.dx, o.dy);
    } else {
      p.lineTo(o.dx, o.dy);
    }
  }
  return p..close();
}

void _sparkle(Canvas c, Offset at, double r, Color color) {
  c.drawPath(_starPath(at, r, r * 0.28, 4), Paint()..color = color);
}

class PvpSkillCard extends StatefulWidget {
  const PvpSkillCard({
    super.key,
    required this.slotKey,
    required this.skill,
    required this.enabled,
    required this.selected,
    required this.charging,
    required this.fallbackIcon,
  });

  final Key slotKey;
  final LoungeEquippedSkill? skill;
  final bool enabled;
  final bool selected;
  final bool charging;
  final IconData fallbackIcon;

  @override
  State<PvpSkillCard> createState() => _PvpSkillCardState();
}

class _PvpSkillCardState extends State<PvpSkillCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  void _sync({bool restart = false}) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.enabled || reduce) {
      _anim.stop();
      return;
    }
    if (restart || !_anim.isAnimating) {
      // 사용할 수 있게 되거나 선택했을 때 세 번만 빛나고 멈춘다.
      _anim.repeat(count: 3);
    }
  }

  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready) {
      _ready = true;
      _sync();
    } else if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _anim.stop();
    }
  }

  @override
  void didUpdateWidget(covariant PvpSkillCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.selected != widget.selected) {
      _sync(restart: true);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skill = widget.skill;
    final th = PvpSkillTheme.of(skill?.kind);
    final on = widget.enabled;
    final label = skill == null ? '빈 슬롯' : skill.kind.title;

    final icon = skill == null
        ? const Icon(Icons.lock_outline_rounded, color: Color(0xFF8D847C), size: 36)
        : CustomPaint(
            size: const Size.square(64),
            painter: _SkillIconPainter(skill.kind),
            child: skill.kind == LoungeSkillKind.red ||
                    skill.kind == LoungeSkillKind.yellow ||
                    skill.kind == LoungeSkillKind.blue ||
                    skill.kind == LoungeSkillKind.green
                ? const SizedBox.square(dimension: 64)
                : SizedBox.square(
                    dimension: 64,
                    child: Icon(widget.fallbackIcon, color: th.light, size: 40),
                  ),
          );

    Widget body = Padding(
      padding: const EdgeInsets.fromLTRB(4, 3, 4, 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  Positioned.fill(
                    child: Center(
                      child: FittedBox(fit: BoxFit.contain, child: icon),
                    ),
                  ),
                  if (skill != null)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: _LevelGem(
                        level: skill.level,
                        theme: th,
                        enabled: on,
                        maxHeight: math.max(10.0, math.min(18.0, box.maxHeight * 0.45)),
                      ),
                    ),
                  if (!on && skill != null)
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: const Color(0xCC161414),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF77716B), width: 0.8),
                        ),
                        child: Icon(
                          widget.charging ? Icons.hourglass_bottom_rounded : Icons.lock_rounded,
                          size: math.max(8.0, math.min(14.0, box.maxHeight * 0.35)),
                          color: const Color(0xFFD0C8BF),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: on ? const Color(0xFFFFF8E8) : const Color(0xFFB8B0A8),
                fontSize: 13,
                height: 1.15,
                fontWeight: FontWeight.w900,
                shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 3, offset: Offset(0, 1))],
              ),
            ),
          ),
        ],
      ),
    );

    final decorated = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, child) {
          final v = _anim.value;
          final glow = on ? 0.45 + 0.35 * math.sin(v * math.pi).abs() : 0.0;
          return Container(
            key: widget.slotKey,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: on
                  ? [
                      BoxShadow(
                        color: th.main.withValues(alpha: widget.selected ? 0.8 : glow * 0.65),
                        blurRadius: widget.selected ? 12 : 7,
                        spreadRadius: widget.selected ? 1 : 0,
                      ),
                    ]
                  : null,
            ),
            child: CustomPaint(
              painter: _CardBackgroundPainter(theme: th, enabled: on),
              foregroundPainter: _CardBorderPainter(
                theme: th,
                enabled: on,
                selected: widget.selected,
                t: v,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: child,
              ),
            ),
          );
        },
        child: body,
      ),
    );
    if (on || skill == null) {
      return decorated;
    }
    return ColorFiltered(colorFilter: _gray, child: decorated);
  }
}

class _LevelGem extends StatelessWidget {
  const _LevelGem({
    required this.level,
    required this.theme,
    required this.enabled,
    required this.maxHeight,
  });
  final int level;
  final PvpSkillTheme theme;
  final bool enabled;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: maxHeight * 1.9,
      height: maxHeight,
      child: CustomPaint(
        painter: _GemPainter(theme, enabled),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Lv.$level',
              style: TextStyle(
                color: enabled ? const Color(0xFF211106) : const Color(0xFF222222),
                fontSize: 10,
                height: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GemPainter extends CustomPainter {
  _GemPainter(this.th, this.enabled);
  final PvpSkillTheme th;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cut = h * 0.32;
    final p = Path()
      ..moveTo(cut, 0)
      ..lineTo(w - cut, 0)
      ..lineTo(w, h / 2)
      ..lineTo(w - cut, h)
      ..lineTo(cut, h)
      ..lineTo(0, h / 2)
      ..close();
    canvas.drawPath(
      p,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: enabled
              ? [Colors.white, th.light, th.main]
              : const [Color(0xFFBDBDBD), Color(0xFF999999), Color(0xFF777777)],
          stops: const [0, 0.3, 1],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = th.dark,
    );
  }

  @override
  bool shouldRepaint(covariant _GemPainter old) =>
      old.th != th || old.enabled != enabled;
}

class _CardBackgroundPainter extends CustomPainter {
  _CardBackgroundPainter({required this.theme, required this.enabled});
  final PvpSkillTheme theme;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(10));
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.mid, theme.dark, Color.lerp(theme.dark, Colors.black, 0.3)!],
        ).createShader(rect),
    );
    final c = Offset(size.width / 2, size.height * 0.4);
    final radius = math.max(size.width, size.height) * 0.65;
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            theme.main.withValues(alpha: enabled ? 0.65 : 0.22),
            theme.main.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: radius)),
    );
    final rays = Path();
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      final b = a + 0.13;
      rays
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + math.cos(a) * radius, c.dy + math.sin(a) * radius)
        ..lineTo(c.dx + math.cos(b) * radius, c.dy + math.sin(b) * radius)
        ..close();
    }
    canvas.drawPath(rays, Paint()..color = theme.light.withValues(alpha: enabled ? 0.10 : 0.04));
    final gloss = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.12)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.38, 0, size.height * 0.3)
      ..close();
    canvas.drawPath(
      gloss,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.22), Colors.white.withValues(alpha: 0)],
        ).createShader(rect),
    );
    final band = Rect.fromLTWH(0, size.height - math.min(22, size.height * 0.3), size.width, math.min(22, size.height * 0.3));
    canvas.drawRect(
      band,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xAA000000)],
        ).createShader(band),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CardBackgroundPainter old) =>
      old.theme != theme || old.enabled != enabled;
}

class _CardBorderPainter extends CustomPainter {
  _CardBorderPainter({
    required this.theme,
    required this.enabled,
    required this.selected,
    required this.t,
  });
  final PvpSkillTheme theme;
  final bool enabled;
  final bool selected;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1.3);
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(9));
    if (!enabled) {
      canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFF6D6761),
      );
      return;
    }
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 3 : 1.8
        ..shader = SweepGradient(
          colors: [theme.main, theme.light, theme.main, theme.mid, theme.light, theme.main],
          transform: GradientRotation(t * 2 * math.pi),
        ).createShader(rect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(3), const Radius.circular(6)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = theme.light.withValues(alpha: selected ? 0.65 : 0.28),
    );
    // 모서리 장식
    final corner = Paint()
      ..color = theme.light
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final len = math.min(10.0, size.shortestSide * 0.18);
    for (final (x, y, dx, dy) in [
      (rect.left, rect.top, 1.0, 1.0),
      (rect.right, rect.top, -1.0, 1.0),
      (rect.left, rect.bottom, 1.0, -1.0),
      (rect.right, rect.bottom, -1.0, -1.0),
    ]) {
      canvas.drawLine(Offset(x + dx * 3, y + dy * 3), Offset(x + dx * len, y + dy * 3), corner);
      canvas.drawLine(Offset(x + dx * 3, y + dy * 3), Offset(x + dx * 3, y + dy * len), corner);
    }
  }

  @override
  bool shouldRepaint(covariant _CardBorderPainter old) =>
      old.theme != theme || old.enabled != enabled || old.selected != selected || old.t != t;
}

class _SkillIconPainter extends CustomPainter {
  _SkillIconPainter(this.kind);
  final LoungeSkillKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    switch (kind) {
      case LoungeSkillKind.red:
        _star(canvas);
      case LoungeSkillKind.blue:
        _wave(canvas);
      case LoungeSkillKind.yellow:
        _lightningIcon(canvas);
      case LoungeSkillKind.green:
        _leaf(canvas);
      default:
        break;
    }
    canvas.restore();
  }

  void _halo(Canvas c, Offset at, double r, Color color) {
    c.drawCircle(
      at,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.75), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: at, radius: r)),
    );
  }

  void _lightningIcon(Canvas c) {
    _halo(c, const Offset(50, 50), 48, const Color(0xFFFFD83D));
    final bolt = Path()
      ..moveTo(61, 5)
      ..lineTo(22, 53)
      ..lineTo(46, 53)
      ..lineTo(35, 95)
      ..lineTo(80, 39)
      ..lineTo(55, 39)
      ..close();
    c.drawPath(bolt, Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFF0), Color(0xFFFFE04A), Color(0xFFFFA51F)],
      ).createShader(const Rect.fromLTWH(20, 5, 60, 90)));
    c.drawPath(bolt, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFFFFF7C2));
    _sparkle(c, const Offset(84, 18), 9, Colors.white);
    _sparkle(c, const Offset(16, 77), 7, const Color(0xFFFFF7C2));
    _sparkle(c, const Offset(86, 77), 5, const Color(0xFFFFE04A));
  }

  void _star(Canvas c) {
    const o = Offset(49, 51);
    _halo(c, o, 48, const Color(0xFFFFB347));
    final ray = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + math.pi / 12;
      final d = Offset(math.cos(a), math.sin(a));
      final n = Offset(-d.dy, d.dx);
      final end = i.isEven ? 44.0 : 35.0;
      final p = Path()
        ..moveTo((o + d * 20 + n * 4).dx, (o + d * 20 + n * 4).dy)
        ..lineTo((o + d * end).dx, (o + d * end).dy)
        ..lineTo((o + d * 20 - n * 4).dx, (o + d * 20 - n * 4).dy)
        ..close();
      ray.color = i.isEven ? const Color(0xFFFFD36B) : const Color(0xFFFF7A45);
      c.drawPath(p, ray);
    }
    c.drawPath(
      _starPath(o, 37, 17, 8),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFF4C2), Color(0xFFFFB13B), Color(0xFFFF4D32)],
        ).createShader(Rect.fromCircle(center: o, radius: 37)),
    );
    c.drawPath(
      _starPath(o, 37, 17, 8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFFFF1C1),
    );
    c.drawPath(
      _starPath(o, 27, 10, 4),
      Paint()..color = const Color(0xFFFFFBE8),
    );
    c.drawPath(_starPath(o, 12, 6, 4, rot: -math.pi / 4), Paint()..color = const Color(0xFFFFC34D));
    _sparkle(c, const Offset(86, 16), 10, Colors.white);
    _sparkle(c, const Offset(13, 82), 6, const Color(0xFFFFE7A0));
    _sparkle(c, const Offset(12, 20), 4.5, const Color(0xFFFFD36B));
    c.drawCircle(const Offset(88, 82), 2.4, Paint()..color = const Color(0xFFFFE7A0));
    c.drawCircle(const Offset(72, 8), 1.8, Paint()..color = Colors.white);
  }

  void _wave(Canvas c) {
    _halo(c, const Offset(50, 52), 48, const Color(0xFF35BFFF));
    final back = Path()
      ..moveTo(8, 66)
      ..cubicTo(10, 30, 35, 10, 64, 14)
      ..cubicTo(91, 17, 98, 43, 82, 54)
      ..cubicTo(84, 39, 72, 30, 61, 35)
      ..cubicTo(73, 47, 63, 61, 49, 61)
      ..cubicTo(38, 61, 36, 52, 43, 47)
      ..cubicTo(31, 51, 29, 68, 43, 76)
      ..lineTo(90, 76)
      ..lineTo(90, 88)
      ..lineTo(8, 88)
      ..close();
    c.drawPath(
      back,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFB8F6FF), Color(0xFF27B8F5), Color(0xFF0754B8), Color(0xFF062D78)],
        ).createShader(const Rect.fromLTWH(8, 10, 88, 80)),
    );
    final crest = Path()
      ..moveTo(13, 62)
      ..cubicTo(17, 33, 39, 17, 63, 20)
      ..cubicTo(84, 22, 91, 39, 82, 49);
    c.drawPath(
      crest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFE9FCFF),
    );
    final inner = Path()
      ..moveTo(24, 65)
      ..cubicTo(25, 43, 43, 28, 61, 31);
    c.drawPath(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF8CE8FF),
    );
    final front = Path()
      ..moveTo(5, 70)
      ..cubicTo(22, 57, 34, 78, 52, 67)
      ..cubicTo(69, 56, 79, 75, 96, 62)
      ..lineTo(91, 88)
      ..cubicTo(60, 96, 30, 94, 9, 87)
      ..close();
    c.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF54D8FF), Color(0xFF087BC8), Color(0xFF063C91)],
        ).createShader(const Rect.fromLTWH(5, 60, 91, 35)),
    );
    final foam = Path()
      ..moveTo(5, 70)
      ..cubicTo(22, 57, 34, 78, 52, 67)
      ..cubicTo(69, 56, 79, 75, 96, 62);
    c.drawPath(
      foam,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = Colors.white,
    );
    final lower = Path()
      ..moveTo(16, 82)
      ..quadraticBezierTo(32, 76, 45, 83)
      ..quadraticBezierTo(62, 90, 80, 79);
    c.drawPath(
      lower,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFAEEFFF),
    );
    final bubble = Paint()..color = const Color(0xFFE8FBFF);
    c.drawCircle(const Offset(92, 30), 3.4, bubble);
    c.drawCircle(const Offset(85, 15), 2.4, bubble);
    c.drawCircle(const Offset(95, 45), 2, bubble);
    c.drawCircle(const Offset(12, 38), 2.6, bubble);
    c.drawCircle(
      const Offset(19, 25),
      3.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFB8F6FF),
    );
  }

  void _leaf(Canvas c) {
    _halo(c, const Offset(49, 49), 48, const Color(0xFF5CFF9E));
    final side = Path()
      ..moveTo(40, 80)
      ..cubicTo(12, 77, 7, 54, 12, 43)
      ..cubicTo(31, 44, 43, 57, 40, 80)
      ..close();
    c.drawPath(
      side,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF08734D), Color(0xFF35C878)],
        ).createShader(const Rect.fromLTWH(8, 43, 35, 38)),
    );
    final leaf = Path()
      ..moveTo(28, 84)
      ..cubicTo(17, 48, 39, 17, 86, 12)
      ..cubicTo(91, 55, 70, 86, 28, 84)
      ..close();
    c.drawPath(
      leaf,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFD8FF8A), Color(0xFF55E58C), Color(0xFF12A661), Color(0xFF066B43)],
        ).createShader(const Rect.fromLTWH(20, 12, 70, 74)),
    );
    c.drawPath(
      leaf,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0xFFD5FFAD),
    );
    final vein = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3
      ..color = const Color(0xFFEFFFF0);
    c.drawPath(
      Path()
        ..moveTo(18, 94)
        ..quadraticBezierTo(45, 58, 80, 21),
      vein,
    );
    vein
      ..strokeWidth = 2
      ..color = const Color(0xFFBDF7A8);
    for (final (a, b) in [
      (const Offset(39, 68), const Offset(34, 48)),
      (const Offset(49, 57), const Offset(69, 59)),
      (const Offset(56, 49), const Offset(53, 31)),
      (const Offset(65, 39), const Offset(80, 41)),
      (const Offset(33, 76), const Offset(55, 73)),
    ]) {
      c.drawLine(a, b, vein);
    }
    void mote(Offset p, double r) {
      _halo(c, p, r * 3, const Color(0xFFFFF5A8));
      c.drawCircle(p, r, Paint()..color = const Color(0xFFFFFFF0));
    }
    mote(const Offset(17, 25), 2.8);
    mote(const Offset(88, 72), 2.5);
    mote(const Offset(72, 91), 1.8);
    _sparkle(c, const Offset(31, 14), 6, const Color(0xFFF4FFD0));
  }

  @override
  bool shouldRepaint(covariant _SkillIconPainter old) => old.kind != kind;
}

/// 한 번만 재생되는 스킬 발동 장식. 게임 진행 콜백이 없으며 흔들림 바깥에 둔다.
class PvpSkillActivationBurst extends StatefulWidget {
  const PvpSkillActivationBurst({
    super.key,
    required this.kind,
    required this.center,
  });
  final LoungeSkillKind kind;
  final Offset center;

  @override
  State<PvpSkillActivationBurst> createState() => _PvpSkillActivationBurstState();
}

class _PvpSkillActivationBurstState extends State<PvpSkillActivationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 680));
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: ClipRect(
          child: CustomPaint(
            painter: _BurstPainter(
              animation: _c,
              kind: widget.kind,
              center: widget.center,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.animation, required this.kind, required this.center})
      : super(repaint: animation);
  final Animation<double> animation;
  final LoungeSkillKind kind;
  final Offset center;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t >= 1) return;
    final th = PvpSkillTheme.of(kind);
    final ease = Curves.easeOutCubic.transform(t);
    final fade = (1 - t).clamp(0.0, 1.0);
    final s = size.shortestSide;

    final flash = (1 - t / 0.32).clamp(0.0, 1.0);
    if (flash > 0) {
      final r = s * (0.18 + 0.35 * ease);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.85 * flash),
              th.main.withValues(alpha: 0.5 * flash),
              th.main.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }

    for (var i = 0; i < 3; i++) {
      final local = ((t - i * 0.12) / 0.76).clamp(0.0, 1.0);
      if (local <= 0 || local >= 1) continue;
      final r = s * (0.04 + 0.48 * Curves.easeOutCubic.transform(local));
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, s * 0.025 * (1 - local))
        ..color = (i == 1 ? th.light : th.main).withValues(alpha: (1 - local) * 0.9);
      if (kind == LoungeSkillKind.blue) {
        canvas.drawOval(
          Rect.fromCenter(center: center, width: r * 2.3, height: r * 1.25),
          paint,
        );
      } else {
        canvas.drawCircle(center, r, paint);
      }
    }

    if (kind == LoungeSkillKind.blue) {
      final yBand = s * 0.16 * (0.6 + fade * 0.4);
      for (var layer = 0; layer < 2; layer++) {
        final front = size.width * ease;
        final path = Path();
        final y0 = center.dy + (layer == 0 ? -yBand * 0.35 : yBand * 0.45);
        for (double x = -10; x <= front; x += 8) {
          final y = y0 + math.sin(x / size.width * math.pi * 4 - t * 9 + layer * 2) * yBand * 0.35;
          if (x == -10) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = layer == 0 ? s * 0.018 : s * 0.009
            ..strokeCap = StrokeCap.round
            ..color = (layer == 0 ? th.main : th.light).withValues(alpha: fade * 0.85),
        );
      }
    }
    if (kind == LoungeSkillKind.red) {
      final p = Paint()
        ..color = th.light.withValues(alpha: fade * 0.8)
        ..strokeWidth = math.max(1, s * 0.012 * fade)
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        final d = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(center + d * s * 0.05, center + d * s * (0.12 + 0.3 * ease), p);
      }
    }

    const count = 22;
    for (var i = 0; i < count; i++) {
      final seed = ((i * 37) % 22) / 22;
      final a = i * 2.399963;
      var d = Offset(math.cos(a), math.sin(a));
      var pos = center + d * s * (0.12 + 0.4 * seed) * ease;
      if (kind == LoungeSkillKind.green) {
        pos += Offset(math.sin(t * 6 + i) * s * 0.025, -s * 0.12 * t);
      } else if (kind == LoungeSkillKind.blue) {
        pos += Offset(s * 0.12 * t, s * 0.06 * t * t);
      }
      final r = s * (0.008 + 0.014 * seed) * (0.4 + 0.6 * fade);
      final color = (i.isEven ? th.light : th.main).withValues(alpha: fade);
      if (kind == LoungeSkillKind.green && i % 3 != 0) {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(a + t * 5);
        canvas.drawPath(
          Path()
            ..moveTo(-r * 1.6, 0)
            ..quadraticBezierTo(0, -r * 1.5, r * 1.6, 0)
            ..quadraticBezierTo(0, r * 1.5, -r * 1.6, 0),
          Paint()..color = color,
        );
        canvas.restore();
      } else if (kind == LoungeSkillKind.red && i % 2 == 0) {
        _sparkle(canvas, pos, r * 1.7, color);
      } else {
        canvas.drawCircle(pos, r, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) =>
      old.kind != kind || old.center != center || old.animation != animation;
}
