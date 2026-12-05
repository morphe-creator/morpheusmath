/// 원리를 보여 주는 작은 움직임(판 충돌로 산이 솟음, 비바람에 깎여 낮아짐).
///
/// [spec]의 from → to 구간을 한 번 움직이고 멈춘다. ↻ 단추로 다시 볼 수 있다.
/// 움직임 줄이기면 끝 모습(to)만 바로 그린다. 그림에는 글자를 넣지 않고 아래 한 줄 설명만 둔다.
library;

import 'package:flutter/material.dart';

import 'causal_specs.dart';
import 'causal_style.dart';

class CausalMotionView extends StatefulWidget {
  const CausalMotionView({super.key, required this.spec, this.reduceMotion, this.height = 130, this.accent = const Color(0xFFE0703A)});

  final CausalMotionSpec spec;
  final bool? reduceMotion;
  final double height;
  final Color accent;

  @override
  State<CausalMotionView> createState() => _CausalMotionViewState();
}

class _CausalMotionViewState extends State<CausalMotionView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: kCausalMotion);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _play();
    }
  }

  @override
  void didUpdateWidget(covariant CausalMotionView old) {
    super.didUpdateWidget(old);
    if (old.spec.kind != widget.spec.kind || old.spec.from != widget.spec.from || old.spec.to != widget.spec.to) _play();
  }

  void _play() {
    if (causalReduceMotion(context, widget.reduceMotion)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 지금 그릴 위치(0 ~ 1)
  double get t => widget.spec.from + (widget.spec.to - widget.spec.from) * Curves.easeInOut.transform(_c.value);

  @override
  Widget build(BuildContext context) => Container(
        key: const ValueKey('causal-motion'),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF4FB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CausalColors.tint(widget.accent, .45), width: 1.6),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            height: widget.height,
            child: Stack(children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => CustomPaint(
                    key: ValueKey('causal-motion-paint-${widget.spec.kind.name}'),
                    painter: CausalMotionPainter(widget.spec.kind, t),
                  ),
                ),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: IconButton(
                  key: const ValueKey('causal-motion-replay'),
                  tooltip: '다시 보기',
                  visualDensity: VisualDensity.compact,
                  onPressed: _play,
                  icon: const Icon(Icons.replay_rounded, size: 22, color: CausalColors.ink),
                ),
              ),
            ]),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Text(widget.spec.caption, style: causalText(13.5, weight: FontWeight.w800)),
          ),
        ]),
      );
}

/// 그림만 그리는 화가(미리보기 프레임 띠에서도 쓴다).
class CausalMotionPainter extends CustomPainter {
  CausalMotionPainter(this.kind, this.t);

  final CausalMotionKind kind;
  final double t;

  static const _strata = [Color(0xFFC9A574), Color(0xFFAF8655), Color(0xFFD8BC8C), Color(0xFF9C7346)];

  @override
  void paint(Canvas canvas, Size s) {
    // 하늘 · 땅 밑(맨틀)
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFEAF4FB));
    final ground = s.height * .70;
    canvas.drawRect(Rect.fromLTRB(0, ground + s.height * .2, s.width, s.height), Paint()..color = const Color(0xFFE2875A));
    switch (kind) {
      case CausalMotionKind.plateCollision:
        _collision(canvas, s, ground, t.clamp(0.0, 1.0));
      case CausalMotionKind.erosion:
        _erosion(canvas, s, ground, t.clamp(0.0, 1.0));
    }
  }

  /// 산 높이 h(0~1), 뾰족함 sharp(1 = 뾰족, 0 = 둥긂)
  Path _mountain(Size s, double ground, double h, double sharp, double cx, double halfW) {
    final top = ground - h * s.height * .55;
    final p = Path()..moveTo(cx - halfW, ground);
    final c = 0.25 + 0.75 * (1 - sharp);
    p.cubicTo(cx - halfW * (1 - c * .5), ground, cx - halfW * c * .45, top, cx, top);
    p.cubicTo(cx + halfW * c * .45, top, cx + halfW * (1 - c * .5), ground, cx + halfW, ground);
    p.close();
    return p;
  }

  void _collision(Canvas canvas, Size s, double ground, double t) {
    final band = s.height * .2;
    // 0 ~ .55: 판이 밀려와 맞닿음, .55 ~ 1: 맞닿은 곳이 휘며 솟음
    final move = (t / .55).clamp(0.0, 1.0);
    final rise = ((t - .45) / .55).clamp(0.0, 1.0);
    final gap = (1 - move) * s.width * .16;
    final cx = s.width / 2;
    final leftEnd = cx - gap;
    final rightStart = cx + gap;
    for (var k = 0; k < _strata.length; k++) {
      final y = ground + band * k / _strata.length;
      final hgt = band / _strata.length;
      final paint = Paint()..color = _strata[k];
      canvas.drawRect(Rect.fromLTRB(0, y, leftEnd, y + hgt), paint);
      canvas.drawRect(Rect.fromLTRB(rightStart, y, s.width, y + hgt), paint);
    }
    // 솟은 산(층을 휘게 그린다)
    if (rise > 0) {
      for (var k = _strata.length - 1; k >= 0; k--) {
        final f = 1 - k * .18;
        canvas.drawPath(_mountain(s, ground + 1, rise * f, 1, cx, s.width * (.24 - k * .02)), Paint()..color = _strata[k]);
      }
      canvas.drawPath(
          _mountain(s, ground + 1, rise, 1, cx, s.width * .24),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = const Color(0xFF6E4E2A));
      if (rise > .8) {
        // 눈 덮인 봉우리
        final top = ground - rise * s.height * .55;
        final snow = Path()
          ..moveTo(cx, top)
          ..lineTo(cx - s.width * .035, top + s.height * .09)
          ..lineTo(cx + s.width * .035, top + s.height * .09)
          ..close();
        canvas.drawPath(snow, Paint()..color = Colors.white.withValues(alpha: ((rise - .8) / .2).clamp(0.0, 1.0)));
      }
    }
    // 미는 화살표
    final a = Paint()
      ..color = CausalColors.cause.withValues(alpha: .9 - .5 * rise)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final ay = ground + band * .5;
    final lx = s.width * .08 + move * s.width * .12;
    final rx = s.width * .92 - move * s.width * .12;
    for (final (x, d) in [(lx, 1.0), (rx, -1.0)]) {
      canvas.drawLine(Offset(x - d * s.width * .07, ay), Offset(x, ay), a);
      canvas.drawLine(Offset(x, ay), Offset(x - d * 9, ay - 7), a);
      canvas.drawLine(Offset(x, ay), Offset(x - d * 9, ay + 7), a);
    }
  }

  void _erosion(Canvas canvas, Size s, double ground, double t) {
    final band = s.height * .2;
    for (var k = 0; k < _strata.length; k++) {
      final y = ground + band * k / _strata.length;
      canvas.drawRect(Rect.fromLTRB(0, y, s.width, y + band / _strata.length), Paint()..color = _strata[k]);
    }
    final cx = s.width / 2;
    final h = 1 - .62 * t;
    final sharp = 1 - t;
    final half = s.width * (.24 + .1 * t);
    for (var k = _strata.length - 1; k >= 0; k--) {
      canvas.drawPath(_mountain(s, ground + 1, h * (1 - k * .18), sharp, cx, half - k * s.width * .02), Paint()..color = _strata[k]);
    }
    // 깎여 쌓인 흙(산기슭)
    final dep = Paint()..color = const Color(0xFFD8BC8C);
    final w = s.width * .12 * t;
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - half - w * .2, ground), width: w * 2, height: s.height * .06 * t + 1), dep);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + half + w * .2, ground), width: w * 2, height: s.height * .06 * t + 1), dep);
    // 비(세월이 흐르는 동안)
    if (t > 0 && t < 1) {
      final r = Paint()
        ..color = const Color(0xFF6FA3D6)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 14; i++) {
        final x = s.width * (.12 + .76 * ((i * 37) % 100) / 100);
        final y0 = (s.height * .05 + ((i * 53 + t * 900) % (s.height * .5)));
        canvas.drawLine(Offset(x, y0), Offset(x - 3, y0 + 9), r);
      }
    }
    // 세월 막대
    final bar = Paint()..color = CausalColors.inkSoft.withValues(alpha: .35);
    canvas.drawRRect(RRect.fromLTRBR(s.width * .06, s.height * .06, s.width * .3, s.height * .06 + 6, const Radius.circular(3)), bar);
    canvas.drawRRect(RRect.fromLTRBR(s.width * .06, s.height * .06, s.width * (.06 + .24 * t), s.height * .06 + 6, const Radius.circular(3)), Paint()..color = CausalColors.process);
  }

  @override
  bool shouldRepaint(covariant CausalMotionPainter o) => o.t != t || o.kind != kind;
}
