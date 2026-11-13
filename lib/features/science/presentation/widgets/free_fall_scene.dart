import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/science/domain/free_fall_motion.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/projectile_lab_scene.dart';

enum FreeFallSceneEmphasis { none, horizontal, vertical }

/// 맑은 날 긴 다이빙대. 은설(왼쪽, +x) · 흑설(오른쪽, −x).
class FreeFallScene extends StatelessWidget {
  const FreeFallScene({
    super.key,
    required this.run,
    required this.flashT,
    this.emphasis = FreeFallSceneEmphasis.none,
    this.compact = false,
    this.showBanner = true,
    this.showGhosts = true,
  });

  final FreeFallRun run;
  final double flashT;
  final FreeFallSceneEmphasis emphasis;
  final bool compact;
  final bool showBanner;
  final bool showGhosts;

  static const eunSprite = 'assets/science/eunseol_sd_stand.webp';
  /// Lab SD-B idle (no cat ears). Avoid magenta-key punch-through on hair/eyes.
  static const heukSprite = 'assets/science/heukseol_lab_idle.webp';
  static const leftTower = 'assets/science/fall_dive_left.webp';
  static const rightTower = 'assets/science/fall_dive_right.webp';

  static const heukBall = Color(0xFFFFB74D);
  static const eunBall = Color(0xFF4DB6AC);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 10 : 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final layout = FallLabLayout(size, run.heightM);
          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              CustomPaint(
                size: size,
                painter: _SkyPainter(layout: layout),
              ),
              Positioned.fromRect(
                rect: layout.leftDest,
                child: MagentaKeyedAsset(
                  asset: leftTower,
                  fit: BoxFit.fill,
                ),
              ),
              Positioned.fromRect(
                rect: layout.rightDest,
                child: MagentaKeyedAsset(
                  asset: rightTower,
                  fit: BoxFit.fill,
                ),
              ),
              ..._sprites(layout, size),
              CustomPaint(
                size: size,
                painter: _CliffPainter(
                  run: run,
                  flashT: flashT,
                  emphasis: emphasis,
                  showGhosts: showGhosts && !compact,
                  layout: layout,
                ),
              ),
              Positioned(
                left: 6,
                top: 6,
                right: 6,
                child: _hud(context),
              ),
              if (showBanner && run.bothLanded)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: _landingBanner(context),
                ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _sprites(FallLabLayout layout, Size size) {
    final spriteH = compact
        ? (size.height * 0.26).clamp(40.0, 72.0)
        : (size.height * 0.32).clamp(56.0, 108.0);
    return [
      _standee(
        standX: layout.eunStandX,
        boardY: layout.boardY,
        spriteH: spriteH,
        aspect: FallLabLayout.eunAspect,
        ax: FallLabLayout.eunAx,
        ay: FallLabLayout.eunAy,
        src: eunSprite,
        flipX: false,
        magentaKey: true,
      ),
      _standee(
        standX: layout.heukStandX,
        boardY: layout.boardY,
        spriteH: spriteH,
        aspect: FallLabLayout.heukAspect,
        ax: FallLabLayout.heukAx,
        ay: FallLabLayout.heukAy,
        src: heukSprite,
        flipX: false,
        // Opaque lab SD-B — magenta keying punched transparent holes in 흑설.
        magentaKey: false,
      ),
    ];
  }

  Widget _standee({
    required double standX,
    required double boardY,
    required double spriteH,
    required double aspect,
    required double ax,
    required double ay,
    required String src,
    required bool flipX,
    required bool magentaKey,
  }) {
    final spriteW = spriteH * aspect;
    final usedAx = flipX ? 1 - ax : ax;
    final child = magentaKey
        ? MagentaKeyedAsset(
            asset: src,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
          )
        : Image.asset(
            src,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            errorBuilder: (context, error, stack) => const SizedBox.shrink(),
          );
    return Positioned(
      left: standX - spriteW * usedAx,
      top: boardY - spriteH * ay,
      width: spriteW,
      height: spriteH,
      child: Transform.flip(
        flipX: flipX,
        child: ClipRect(child: child),
      ),
    );
  }

  Widget _hud(BuildContext context) {
    final t = FreeFallMotion.formatNumber(run.t, maxDecimals: 2);
    if (compact) {
      return Align(
        alignment: Alignment.centerLeft,
        child: _chip('t = $t s'),
      );
    }
    final te = run.eun.landTime;
    final th = run.heuk.landTime;
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        _chip('t = $t s'),
        if (te != null)
          _chip('은설 ${FreeFallMotion.formatNumber(te, maxDecimals: 2)} s'),
        if (th != null)
          _chip('흑설 ${FreeFallMotion.formatNumber(th, maxDecimals: 2)} s'),
        if (run.collided) _chip('충돌'),
        _chip(run.airOn ? '공기저항 ON' : '공기 없음'),
      ],
    );
  }

  Widget _landingBanner(BuildContext context) {
    final same = run.timesMatch;
    final air = run.airOn;
    late final String text;
    late final Color border;
    if (run.collided) {
      text = '두 공이 공중에서 부딪쳤어요 · 속력이 바뀐 뒤 바닥에 닿아요';
      border = const Color(0xFFFFF59D);
    } else if (!air && same) {
      text = '질량이 달라도 같이 닿음 · 연직 시간은 질량을 안 가린다';
      border = const Color(0xFF80CBC4);
    } else if (air) {
      text = '공기저항 켜면 도착이 늦어짐 · 종단속도 v=mg/c 쪽으로 꺾임';
      border = const Color(0xFFFFB74D);
    } else {
      text = '아래로 던지면 먼저 닿음 · 같은 높이·놓기는 같이 닿음';
      border = LabChrome.cream;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xE012182C),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: LabChrome.creamSoft,
            fontSize: scaledFont(context, 13),
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC12182C),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LabChrome.cream.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: LabChrome.cream,
            fontWeight: FontWeight.w800,
            fontSize: compact ? 11 : 12.5,
          ),
        ),
      ),
    );
  }
}

class FallLabLayout {
  FallLabLayout(this.size, this.heightM) {
    _place();
  }

  final Size size;
  final double heightM;

  static const leftAssetW = 526.0;
  static const rightAssetW = 526.0;
  static const assetH = 666.0;
  static const leftTipU = 515.0 / 526.0;
  static const leftBoardV = 0.0541;
  static const rightTipU = 10.0 / 526.0;
  static const rightBoardV = 0.0631;

  static const eunAspect = 392.0 / 743.0;
  static const eunAx = 0.5255;
  static const eunAy = 0.9879;
  /// Lab SD-B idle sheet proportions (no cat ears).
  static const heukAspect = 0.72;
  static const heukAx = 0.50;
  static const heukAy = 0.98;

  late final double groundY;
  late final Rect leftDest;
  late final Rect rightDest;
  late final double eunDropX;
  late final double heukDropX;
  late final double boardY;
  late final double eunStandX;
  late final double heukStandX;

  void _place() {
    groundY = size.height * 0.90;
    final topPad = size.height * 0.10;
    var destH = (groundY - topPad).clamp(90.0, size.height);
    var destW = destH * (leftAssetW / assetH);
    final maxW = size.width * 0.38;
    if (destW > maxW) {
      destW = maxW;
      destH = destW * (assetH / leftAssetW);
    }
    final destTop = groundY - destH;
    leftDest = Rect.fromLTWH(4, destTop, destW, destH);
    rightDest = Rect.fromLTWH(size.width - 4 - destW, destTop, destW, destH);
    eunDropX = leftDest.left + destW * leftTipU;
    heukDropX = rightDest.left + destW * rightTipU;
    boardY = destTop + destH * ((leftBoardV + rightBoardV) / 2);
    final inset = (heukDropX - eunDropX).clamp(24.0, 80.0) * 0.18;
    eunStandX = eunDropX - inset;
    heukStandX = heukDropX + inset;
  }

  double get xScale {
    final span = (heukDropX - eunDropX).clamp(24.0, size.width);
    return span / FreeFallMotion.gapM;
  }

  Offset ball(double xM, double yM) {
    final px = eunDropX + xM * xScale;
    final py = boardY + (yM / heightM) * (groundY - boardY);
    return Offset(px, py);
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.layout});

  final FallLabLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [Color(0xFF6EC4F5), Color(0xFFB9E4FF), Color(0xFFE7F6C9)],
          const [0, 0.55, 1],
        ),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, layout.groundY, size.width, size.height - layout.groundY),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, layout.groundY),
          Offset(0, size.height),
          const [Color(0xFF4FC3F7), Color(0xFF1565C0)],
        ),
    );
    canvas.drawLine(
      Offset(0, layout.groundY),
      Offset(size.width, layout.groundY),
      Paint()
        ..color = const Color(0xFFE0F7FA)
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) => true;
}

class _CliffPainter extends CustomPainter {
  _CliffPainter({
    required this.run,
    required this.flashT,
    required this.emphasis,
    required this.showGhosts,
    required this.layout,
  });

  final FreeFallRun run;
  final double flashT;
  final FreeFallSceneEmphasis emphasis;
  final bool showGhosts;
  final FallLabLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    if (showGhosts) {
      _componentAfterimages(canvas);
    }
    _realPath(canvas, heuk: false);
    _realPath(canvas, heuk: true);
    if (emphasis == FreeFallSceneEmphasis.horizontal) {
      _horizontal(canvas);
    } else if (emphasis == FreeFallSceneEmphasis.vertical) {
      _vertical(canvas);
    }
    _solidBall(canvas, _truePos(heuk: false), FreeFallScene.eunBall, run.eun.landed);
    _solidBall(canvas, _truePos(heuk: true), FreeFallScene.heukBall, run.heuk.landed);
    if (run.collided && run.collideX != null && run.collideY != null) {
      final p = layout.ball(run.collideX!, run.collideY!);
      canvas.drawCircle(
        p,
        12,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xCCFFF59D),
      );
    }
  }

  Offset _truePos({required bool heuk}) {
    final b = heuk ? run.heuk : run.eun;
    return layout.ball(b.x, b.y);
  }

  Offset _shown({required bool heuk}) {
    final b = heuk ? run.heuk : run.eun;
    if (emphasis == FreeFallSceneEmphasis.vertical) {
      return layout.ball(heuk ? FreeFallMotion.gapM : 0, b.y);
    }
    if (emphasis == FreeFallSceneEmphasis.horizontal) {
      return layout.ball(b.x, 0);
    }
    return layout.ball(b.x, b.y);
  }

  List<Offset> _pointsUntilNow({
    required double Function(FreeFallSample) xOf,
    required double Function(FreeFallSample) yOf,
    required double nowX,
    required double nowY,
  }) {
    final pts = <Offset>[];
    for (final s in run.samples) {
      if (s.t > run.t + 1e-9) break;
      pts.add(layout.ball(xOf(s), yOf(s)));
    }
    final now = layout.ball(nowX, nowY);
    if (pts.isEmpty || (pts.last - now).distanceSquared > 0.8) {
      pts.add(now);
    }
    return pts;
  }

  List<Offset> _sparse(List<Offset> pts, int maxDots) {
    if (pts.length <= maxDots) return pts;
    final out = <Offset>[];
    final last = pts.length - 1;
    for (var i = 0; i < maxDots - 1; i++) {
      out.add(pts[((i / (maxDots - 1)) * last).round()]);
    }
    out.add(pts.last);
    return out;
  }

  void _realPath(Canvas canvas, {required bool heuk}) {
    final b = heuk ? run.heuk : run.eun;
    final pts = _pointsUntilNow(
      xOf: heuk ? (s) => s.heukX : (s) => s.eunX,
      yOf: heuk ? (s) => s.heukY : (s) => s.eunY,
      nowX: b.x,
      nowY: b.y,
    );
    if (pts.length < 2) return;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    final color = heuk ? FreeFallScene.heukBall : FreeFallScene.eunBall;
    final ink = Color.lerp(color, LabChrome.navy, 0.28)!;
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = ink.withValues(alpha: 0.95),
    );
  }

  void _componentAfterimages(Canvas canvas) {
    if (emphasis != FreeFallSceneEmphasis.vertical) {
      _axisAfterimage(
        canvas,
        heuk: false,
        horizontal: true,
      );
      _axisAfterimage(
        canvas,
        heuk: true,
        horizontal: true,
      );
    }
    if (emphasis != FreeFallSceneEmphasis.horizontal) {
      _axisAfterimage(
        canvas,
        heuk: false,
        horizontal: false,
      );
      _axisAfterimage(
        canvas,
        heuk: true,
        horizontal: false,
      );
    }
  }

  void _axisAfterimage(
    Canvas canvas, {
    required bool heuk,
    required bool horizontal,
  }) {
    final b = heuk ? run.heuk : run.eun;
    final dropX = heuk ? FreeFallMotion.gapM : 0.0;
    double xOf(FreeFallSample s) =>
        horizontal ? (heuk ? s.heukX : s.eunX) : dropX;
    double yOf(FreeFallSample s) =>
        horizontal ? 0.0 : (heuk ? s.heukY : s.eunY);
    final nowX = horizontal ? b.x : dropX;
    final nowY = horizontal ? 0.0 : b.y;
    final pts = _sparse(
      _pointsUntilNow(xOf: xOf, yOf: yOf, nowX: nowX, nowY: nowY),
      12,
    );
    if (pts.isEmpty) return;
    final color = heuk ? FreeFallScene.heukBall : FreeFallScene.eunBall;
    if (pts.length >= 2) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
      );
    }
    for (var i = 0; i < pts.length; i++) {
      final u = (i + 1) / pts.length;
      final alpha = 0.05 + 0.16 * u * u;
      canvas.drawCircle(
        pts[i],
        5.2 + 2.4 * u,
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.2),
      );
    }
    final tip = pts.last;
    canvas.drawCircle(
      tip,
      7.4,
      Paint()
        ..color = color.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.6),
    );
    canvas.drawCircle(
      tip,
      7.0,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.05
        ..color = color.withValues(alpha: 0.28),
    );
  }

  void _solidBall(Canvas canvas, Offset c, Color color, bool landed) {
    const r = 8.6;
    final dark = Color.lerp(color, LabChrome.navy, 0.55)!;
    canvas.drawCircle(
      c.translate(1.5, 2.1),
      r,
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c + const Offset(-2.6, -3.0),
          r * 1.2,
          [const Color(0xFFFFF8E1), color, dark],
          const [0.0, 0.34, 1.0],
        ),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.55
        ..color = LabChrome.navy,
    );
    if (landed && flashT < 0.7) {
      final a = (1 - flashT / 0.7).clamp(0.0, 1.0);
      canvas.drawCircle(
        c,
        11 + flashT * 16,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = const Color(0xFFFFF59D).withValues(alpha: a),
      );
    }
  }

  void _horizontal(Canvas canvas) {
    final heukP = _shown(heuk: true);
    final eunP = _shown(heuk: false);
    _dashed(
      canvas,
      Offset(layout.eunDropX, layout.boardY),
      Offset(eunP.dx, layout.boardY),
      const Color(0xCC80CBC4),
    );
    _dashed(
      canvas,
      Offset(layout.heukDropX, layout.boardY),
      Offset(heukP.dx, layout.boardY),
      const Color(0xCCFFF59D),
    );
    _arrow(
      canvas,
      eunP,
      Offset(eunP.dx + 28, eunP.dy),
      FreeFallScene.eunBall,
    );
    _arrow(
      canvas,
      heukP,
      Offset(heukP.dx - 28, heukP.dy),
      FreeFallScene.heukBall,
    );
  }

  void _vertical(Canvas canvas) {
    final eunP = _shown(heuk: false);
    final heukP = _shown(heuk: true);
    _dashed(
      canvas,
      Offset(layout.eunDropX, layout.boardY),
      Offset(layout.eunDropX, layout.groundY),
      const Color(0x9980CBC4),
    );
    _dashed(
      canvas,
      Offset(layout.heukDropX, layout.boardY),
      Offset(layout.heukDropX, layout.groundY),
      const Color(0x99FFB74D),
    );
    _arrow(
      canvas,
      eunP,
      Offset(eunP.dx, eunP.dy + 28),
      FreeFallScene.eunBall,
    );
    _arrow(
      canvas,
      heukP,
      Offset(heukP.dx, heukP.dy + 28),
      FreeFallScene.heukBall,
    );
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Color color) {
    final d = b - a;
    final len = d.distance;
    if (len < 1) return;
    final dir = d / len;
    var s = 0.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    while (s < len) {
      final e = math.min(s + 6, len);
      canvas.drawLine(a + dir * s, a + dir * e, paint);
      s += 11;
    }
  }

  void _arrow(Canvas canvas, Offset from, Offset to, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.fill;
    canvas.drawLine(from, to, paint);
    final d = to - from;
    final len = d.distance;
    if (len < 1) return;
    final dir = d / len;
    final n = Offset(-dir.dy, dir.dx);
    final p1 = to - dir * 8 + n * 4.2;
    final p2 = to - dir * 8 - n * 4.2;
    canvas.drawPath(
      Path()
        ..moveTo(to.dx, to.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CliffPainter oldDelegate) => true;
}
