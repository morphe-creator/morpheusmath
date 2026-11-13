import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/science/domain/pile_work.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 다이빙보드 위 은설·흑설. 점성 유체에 공이 가라앉는다.
class PileLabScene extends StatelessWidget {
  const PileLabScene({
    super.key,
    required this.run,
    required this.flashT,
  });

  final PileWorkRun run;
  final double flashT;

  static const eunDrop = 'assets/science/eunseol_sd_drop.webp';
  static const heukDrop = 'assets/science/heukseol_sd_drop.webp';
  static const eunFrustrated = 'assets/science/eunseol_sd_frustrated.webp';
  static const heukFrustrated = 'assets/science/heukseol_sd_frustrated.webp';
  static const pileAsset = 'assets/science/lab_pile.webp';

  static const _boardMs = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final layout = PileLabLayout(size);
          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              CustomPaint(
                size: size,
                painter: _PilePainter(run: run, flashT: flashT),
              ),
              ..._piles(layout),
              ..._boardsAndSprites(layout, size),
              ..._energyReadouts(layout, size),
              Positioned(
                top: 6,
                left: 0,
                right: 0,
                child: Center(child: _timeChip()),
              ),
              if (run.anyBroken)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: _banner(
                    context,
                    '기구가 파손되서 선생님한테 혼났어요...',
                  ),
                )
              else if ((run.eun.done &&
                      run.eunOutcome == PileOutcome.unmeasurable) ||
                  (run.heuk.done &&
                      run.heukOutcome == PileOutcome.unmeasurable))
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: _banner(context, '측정할 수 없어요.'),
                )
              else if (run.bothDone)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: _banner(context),
                ),
            ],
          );
        },
      ),
    );
  }


  List<Widget> _boardsAndSprites(PileLabLayout layout, Size size) {
    final spriteH = layout.spriteH;
    const boardH = 11.0;
    return [
      _sideRig(
        eun: true,
        layout: layout,
        size: size,
        boardY: layout.yOfHeight(run.eunHeightM),
        spriteH: spriteH,
        boardH: boardH,
        src: _spriteFor(eun: true),
      ),
      _sideRig(
        eun: false,
        layout: layout,
        size: size,
        boardY: layout.yOfHeight(run.heukHeightM),
        spriteH: spriteH,
        boardH: boardH,
        src: _spriteFor(eun: false),
      ),
    ];
  }

  List<Widget> _energyReadouts(PileLabLayout layout, Size size) {
    return [
      _energyCard(
        eun: true,
        layout: layout,
        size: size,
        boardY: layout.yOfHeight(run.eunHeightM),
        body: run.eun,
        massKg: run.eunMassKg,
      ),
      _energyCard(
        eun: false,
        layout: layout,
        size: size,
        boardY: layout.yOfHeight(run.heukHeightM),
        body: run.heuk,
        massKg: run.heukMassKg,
      ),
    ];
  }

  Widget _energyCard({
    required bool eun,
    required PileLabLayout layout,
    required Size size,
    required double boardY,
    required PileBodyState body,
    required double massKg,
  }) {
    final boardW = layout.boardW;
    final boardLeft = layout.boardLeft(eun: eun);
    final cardW = layout.readoutW;
    final left = eun
        ? 4.0
        : (boardLeft + boardW + 4).clamp(4.0, size.width - cardW - 4);
    final top = (boardY - layout.spriteH * 0.82).clamp(4.0, size.height - 90);
    final pe = PileWork.formatNumber(run.peOf(body, massKg));
    final ke = PileWork.formatNumber(run.keOf(body, massKg));
    final w = PileWork.formatNumber(body.work);
    final d = PileWork.formatNumber(body.depth, maxDecimals: 2);
    return Positioned(
      left: left,
      top: top,
      width: cardW,
      child: IgnorePointer(
        child: _EnergyReadout(
          eun: eun,
          pe: pe,
          ke: ke,
          work: w,
          depth: d,
        ),
      ),
    );
  }

  String _spriteFor({required bool eun}) {
    final body = eun ? run.eun : run.heuk;
    final outcome = eun ? run.eunOutcome : run.heukOutcome;
    if (outcome == PileOutcome.broken && (body.driving || body.done)) {
      return eun ? eunFrustrated : heukFrustrated;
    }
    return eun ? eunDrop : heukDrop;
  }

  List<Widget> _piles(PileLabLayout layout) {
    return [
      _pile(eun: true, layout: layout),
      _pile(eun: false, layout: layout),
    ];
  }

  Widget _pile({
    required bool eun,
    required PileLabLayout layout,
  }) {
    final x = eun ? layout.eunX : layout.heukX;
    final body = eun ? run.eun : run.heuk;
    final dMax = eun ? run.eunDMax : run.heukDMax;
    final vis = layout.visualDepthM(body, dMax);
    final headY = layout.yOfDepth(vis);
    final pileH = (layout.boxBottom - layout.fluidTop) * 0.68;
    final pileW = pileH * 0.36;
    return Positioned(
      left: x - pileW / 2,
      top: headY - 6,
      width: pileW,
      height: pileH,
      child: Image.asset(
        pileAsset,
        fit: BoxFit.contain,
        alignment: Alignment.topCenter,
        filterQuality: FilterQuality.medium,
      ),
    );
  }

  /// 다이빙대 위에 SD가 서서 물체만 떨어뜨린다.
  Widget _sideRig({
    required bool eun,
    required PileLabLayout layout,
    required Size size,
    required double boardY,
    required double spriteH,
    required double boardH,
    required String src,
  }) {
    final footFrac = 0.82;
    final spriteW = spriteH * 0.62;
    final boardW = layout.boardW;
    final left = layout.boardLeft(eun: eun);
    final top = boardY - spriteH * footFrac;
    final bottomGap = math.max(8.0, size.height - layout.fluidTop);
    final cropH = spriteH * footFrac;
    return AnimatedPositioned(
      duration: _boardMs,
      curve: Curves.easeOutCubic,
      left: left,
      width: boardW,
      top: top,
      bottom: bottomGap,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            top: 0,
            height: cropH,
            width: spriteW,
            left: eun ? null : 0,
            right: eun ? 0 : null,
            child: Image.asset(
              src,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.medium,
            ),
          ),
          Positioned(
            top: cropH - boardH * 0.4,
            left: 0,
            right: 0,
            height: boardH,
            child: CustomPaint(painter: _BoardPainter(eun: eun)),
          ),
          Positioned(
            top: cropH + boardH * 0.45,
            bottom: 0,
            width: 7,
            left: eun ? boardW * 0.20 : null,
            right: eun ? null : boardW * 0.20,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFBCAAA4), Color(0xFF6D4C41)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeChip() {
    final t = PileWork.formatNumber(run.t, maxDecimals: 2);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC12182C),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LabChrome.cream.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          't = $t s',
          maxLines: 1,
          style: TextStyle(
            inherit: false,
            color: LabChrome.cream,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
            height: 1.1,
            fontFamilyFallback: AppTypography.fontFallback,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }

  Widget _banner(BuildContext context, [String? message]) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xE012182C),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFB74D), width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Text(
          message ?? 'W = 위치에너지가 한 일  ·  W = f·d = mgh',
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

}

class _EnergyReadout extends StatelessWidget {
  const _EnergyReadout({
    required this.eun,
    required this.pe,
    required this.ke,
    required this.work,
    required this.depth,
  });

  final bool eun;
  final String pe;
  final String ke;
  final String work;
  final String depth;

  @override
  Widget build(BuildContext context) {
    final ink = eun ? const Color(0xFFB2DFDB) : const Color(0xFFFFCC80);
    final style = TextStyle(
      inherit: false,
      color: ink,
      fontWeight: FontWeight.w800,
      fontSize: 11.5,
      height: 1.28,
      letterSpacing: 0.1,
      fontFamilyFallback: AppTypography.fontFallback,
      decoration: TextDecoration.none,
      shadows: const [
        Shadow(color: Color(0xE6000000), offset: Offset(0, 1), blurRadius: 2),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC12182C),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ink.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
        child: Text(
          '위치E: $pe J\n운동E: $ke J\n한일: $work J\n깊이: $depth m',
          style: style,
        ),
      ),
    );
  }
}

/// 장면 좌표. 보드·공 Y는 [yOfHeight].
class PileLabLayout {
  PileLabLayout(this.size);

  final Size size;

  double get fluidTop => size.height * 0.58;
  double get boxBottom => size.height * 0.96;
  double get eunX => size.width * 0.40;
  double get heukX => size.width * 0.60;
  double get dropTop => size.height * 0.10;
  double get readoutW => math.min(96.0, size.width * 0.22).clamp(72.0, 96.0);
  double get spriteH => (size.height * 0.36).clamp(64.0, 120.0);
  double get boardW {
    final spriteW = spriteH * 0.62;
    return math.max(spriteW * 1.28, spriteW + 20);
  }

  double boardLeft({required bool eun}) {
    final dropX = eun ? eunX : heukX;
    final raw = eun ? dropX - boardW + 12 : dropX - 12;
    final minL = eun ? readoutW + 6 : 2.0;
    final maxL = eun
        ? size.width - boardW - 2
        : size.width - boardW - readoutW - 6;
    return raw.clamp(minL, math.max(minL, maxL));
  }

  double get maxVisualDepth => 3.2;

  double yOfHeight(double heightM) {
    final frac = (heightM / PileWork.maxHeightM).clamp(0.0, 1.0);
    return fluidTop - frac * (fluidTop - dropTop);
  }

  /// 그리기만. 물리 d는 그대로 두고 ease-out으로 가라앉는다.
  double visualDepthM(PileBodyState body, double dMax) {
    if (!(body.driving || body.done) || dMax <= 1e-12) return 0;
    final t = (body.depth / dMax).clamp(0.0, 1.0);
    final eased = 1 - math.pow(1 - t, 3);
    return eased * dMax;
  }

  double yOfDepth(double depthM) {
    final frac = (depthM / maxVisualDepth).clamp(0.0, 1.0);
    return fluidTop + frac * (boxBottom - fluidTop - 10);
  }

  double ballY(PileBodyState body, double dMax) {
    if (body.holding || body.falling) return yOfHeight(body.height);
    return yOfDepth(visualDepthM(body, dMax));
  }

  Offset ballOf(bool eun, PileBodyState body, double dMax) {
    return Offset(eun ? eunX : heukX, ballY(body, dMax));
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({required this.eun});

  final bool eun;

  @override
  void paint(Canvas canvas, Size size) {
    final plank = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, size.height * 0.18, size.width - 2, size.height * 0.62),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      plank,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, 0),
          Offset(size.width, 0),
          eun
              ? const [Color(0xFFE8C9A0), Color(0xFFB08968), Color(0xFF80CBC4)]
              : const [Color(0xFF80CBC4), Color(0xFFB08968), Color(0xFFE8C9A0)],
          const [0, 0.55, 1],
        ),
    );
    canvas.drawRRect(
      plank,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFF5D4037),
    );
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) =>
      oldDelegate.eun != eun;
}

class _PilePainter extends CustomPainter {
  _PilePainter({required this.run, required this.flashT});

  final PileWorkRun run;
  final double flashT;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = PileLabLayout(size);
    _sky(canvas, size);
    _fluid(canvas, size, layout);
    _ruler(canvas, layout, layout.eunX - 22);
    _ruler(canvas, layout, layout.heukX + 16);
    // 말뚝은 이미지 레이어. 클램프 없음.
    if (!run.eun.holding) {
      _ball(
        canvas,
        layout.ballOf(true, run.eun, run.eunDMax),
        run.eunMassKg,
        const Color(0xFFB0BEC5),
        run.eun.done || run.eun.driving,
      );
    }
    if (!run.heuk.holding) {
      _ball(
        canvas,
        layout.ballOf(false, run.heuk, run.heukDMax),
        run.heukMassKg,
        const Color(0xFF90A4AE),
        run.heuk.done || run.heuk.driving,
      );
    }
    _fluidSheen(canvas, size, layout);
    _ripples(canvas, layout, run.eun, run.eunMassKg, layout.eunX);
    _ripples(canvas, layout, run.heuk, run.heukMassKg, layout.heukX);
  }

  void _sky(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [Color(0xFF1B2A4A), Color(0xFF2E4A4A), Color(0xFFC9A36B)],
          const [0, 0.50, 1],
        ),
    );
  }

  Rect _box(Size size, PileLabLayout layout) {
    return Rect.fromLTWH(
      size.width * 0.06,
      layout.fluidTop,
      size.width * 0.88,
      layout.boxBottom - layout.fluidTop,
    );
  }

  double _dimpleAt(double x, double cx, PileBodyState body, double dMax, PileLabLayout layout) {
    if (!(body.driving || body.done)) return 0;
    final dx = (x - cx).abs();
    final width = 22.0 + body.depth * 10;
    if (dx > width) return 0;
    final u = 1 - dx / width;
    final vis = layout.visualDepthM(body, dMax);
    return (7 + vis * 5).clamp(4.0, 22.0) * u * u;
  }

  Path _fluidPath(Rect box, PileLabLayout layout) {
    final path = Path()..moveTo(box.left, box.bottom);
    path.lineTo(box.left, box.top);
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final x = box.left + box.width * i / steps;
      var y = box.top;
      y += _dimpleAt(x, layout.eunX, run.eun, run.eunDMax, layout);
      y += _dimpleAt(x, layout.heukX, run.heuk, run.heukDMax, layout);
      path.lineTo(x, y);
    }
    path
      ..lineTo(box.right, box.bottom)
      ..close();
    return path;
  }

  void _fluid(Canvas canvas, Size size, PileLabLayout layout) {
    final box = _box(size, layout);
    final path = _fluidPath(box, layout);
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(box.left, box.top),
          Offset(box.left, box.bottom),
          const [Color(0xFFE8B84A), Color(0xFFC48A2A), Color(0xFF2A6B66), Color(0xFF143C3A)],
          const [0, 0.28, 0.72, 1],
        ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(8)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFF4E342E),
    );
  }

  void _fluidSheen(Canvas canvas, Size size, PileLabLayout layout) {
    final box = _box(size, layout);
    canvas.save();
    canvas.clipPath(_fluidPath(box, layout));
    canvas.drawRect(
      Rect.fromLTWH(box.left, box.top, box.width, box.height * 0.22),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(box.left, box.top),
          Offset(box.left, box.top + box.height * 0.22),
          [
            const Color(0x99FFF3C4),
            const Color(0x3380CBC4),
            const Color(0x00FFFFFF),
          ],
          const [0, 0.45, 1],
        ),
    );
    canvas.restore();
  }

  void _ripples(
    Canvas canvas,
    PileLabLayout layout,
    PileBodyState body,
    double massKg,
    double x,
  ) {
    if (!(body.driving || body.done)) return;
    final age = body.phaseT + (body.done ? 0.15 : 0);
    for (var i = 0; i < 3; i++) {
      final t = (age * 1.15 - i * 0.18).clamp(0.0, 1.4);
      final a = (0.55 - t * 0.38 - i * 0.08).clamp(0.0, 0.5);
      if (a <= 0) continue;
      final rx = 10.0 + t * (28 + massKg * 3) + i * 10;
      final ry = 3.4 + t * 5;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, layout.fluidTop + 2),
          width: rx * 2,
          height: ry * 2,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0xFFE8D48A).withValues(alpha: a),
      );
    }
  }

  void _ruler(Canvas canvas, PileLabLayout layout, double x) {
    final paint = Paint()
      ..color = LabChrome.cream.withValues(alpha: 0.55)
      ..strokeWidth = 1.3;
    canvas.drawLine(
      Offset(x, layout.fluidTop),
      Offset(x, layout.boxBottom - 8),
      paint,
    );
    for (var d = 0; d <= 3; d++) {
      final y = layout.yOfDepth(d.toDouble());
      canvas.drawLine(Offset(x - 4, y), Offset(x + 5, y), paint);
      final tp = TextPainter(
        text: TextSpan(
          text: '$d',
          style: TextStyle(
            color: LabChrome.cream.withValues(alpha: 0.7),
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x + 6, y - 6));
    }
  }

  void _ball(
    Canvas canvas,
    Offset c,
    double massKg,
    Color metal,
    bool flashable,
  ) {
    final r = 7.0 + (massKg - 1) * 1.1;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c.translate(-r * 0.35, -r * 0.35),
          r * 1.2,
          [const Color(0xFFF5F5F5), metal, const Color(0xFF455A64)],
          const [0, 0.45, 1],
        ),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = LabChrome.navy,
    );
    if (flashable && flashT < 0.7) {
      final a = (1 - flashT / 0.7).clamp(0.0, 1.0);
      canvas.drawCircle(
        c,
        r + 3 + flashT * 14,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = const Color(0xFFFFF59D).withValues(alpha: a),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PilePainter oldDelegate) => true;
}
