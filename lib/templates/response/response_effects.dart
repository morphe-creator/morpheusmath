/// 답변 대응 시각 효과(과하지 않게, 짧게).
///   정답: 시험지 채점 같은 빨간 동그라미 도장 · 재시도 후 정답: 작은 세모
///   오답: 빗금 + 살짝 흔들림(6px, 0.3초) · 몰라요: 부드러운 파란 물음표
///   3연속 · 5연속 정답: 콤보 배지(5연속이 조금 더 크게)
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'response_engine.dart';

abstract final class ResponseColors {
  static const Color red = Color(0xFFD93025);
  static const Color triangle = Color(0xFFE37400);
  static const Color question = Color(0xFF4A7BD0);
}

/// 채점 도장 하나. 처음 그려질 때 살짝 크게 찍혔다가 제자리로 돌아온다.
class ResponseStamp extends StatelessWidget {
  const ResponseStamp({super.key, required this.mark, this.size = 72});
  final ResponseMark mark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = mark == ResponseMark.triangle ? size * 0.7 : size;
    return Semantics(
      label: switch (mark) {
        ResponseMark.circle => '정답',
        ResponseMark.triangle => '다시 풀어 정답',
        ResponseMark.slash => '오답',
        ResponseMark.question => '몰라요',
      },
      child: TweenAnimationBuilder<double>(
        key: ValueKey('response-stamp-${mark.name}'),
        tween: Tween(begin: 1.35, end: 1),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        builder: (context, t, child) => Opacity(
          opacity: ((1.35 - t) / 0.35 * 0.6 + 0.4).clamp(0.0, 1.0),
          child: Transform.scale(scale: t, child: child),
        ),
        child: SizedBox.square(dimension: s, child: CustomPaint(painter: _StampPainter(mark))),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  _StampPainter(this.mark);
  final ResponseMark mark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.09;
    switch (mark) {
      case ResponseMark.circle:
        p.color = ResponseColors.red.withValues(alpha: 0.88);
        // 손으로 그은 느낌: 살짝 기울고 끝이 조금 겹친다.
        canvas.drawArc(Rect.fromLTWH(w * 0.08, w * 0.1, w * 0.84, w * 0.8), -math.pi * 0.6, math.pi * 2.08, false, p);
      case ResponseMark.triangle:
        p.color = ResponseColors.triangle.withValues(alpha: 0.9);
        final path = Path()
          ..moveTo(w * 0.5, w * 0.12)
          ..lineTo(w * 0.9, w * 0.85)
          ..lineTo(w * 0.1, w * 0.85)
          ..close();
        canvas.drawPath(path, p);
      case ResponseMark.slash:
        p.color = ResponseColors.red.withValues(alpha: 0.85);
        canvas.drawLine(Offset(w * 0.18, w * 0.82), Offset(w * 0.82, w * 0.18), p);
      case ResponseMark.question:
        final tp = TextPainter(
          text: TextSpan(
            text: '?',
            style: TextStyle(fontSize: w * 0.8, fontWeight: FontWeight.w900, color: ResponseColors.question.withValues(alpha: 0.85)),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset((w - tp.width) / 2, (size.height - tp.height) / 2));
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.mark != mark;
}

/// [shakeKey] 가 바뀔 때마다(오답) 자식을 짧게 좌우로 흔든다. null 이면 가만히.
class ResponseShake extends StatefulWidget {
  const ResponseShake({super.key, required this.shakeKey, required this.child, this.amplitude = 6});
  final Object? shakeKey;
  final Widget child;
  final double amplitude;

  @override
  State<ResponseShake> createState() => _ResponseShakeState();
}

class _ResponseShakeState extends State<ResponseShake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

  @override
  void didUpdateWidget(ResponseShake old) {
    super.didUpdateWidget(old);
    if (widget.shakeKey != null && widget.shakeKey != old.shakeKey) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = _c.value;
          final dx = _c.isAnimating ? math.sin(t * math.pi * 6) * widget.amplitude * (1 - t) : 0.0;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: widget.child,
      );
}

/// 3연속 · 5연속 정답 배지. 3 미만이면 아무것도 그리지 않는다.
class ResponseComboBadge extends StatelessWidget {
  const ResponseComboBadge({super.key, required this.combo});
  final int combo;

  @override
  Widget build(BuildContext context) {
    if (combo < 3) return const SizedBox.shrink();
    final big = combo >= 5;
    return TweenAnimationBuilder<double>(
      key: ValueKey('response-combo-$combo'),
      tween: Tween(begin: 0.6, end: 1),
      duration: Duration(milliseconds: big ? 420 : 280),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: big ? 14 : 10, vertical: big ? 6 : 4),
        decoration: BoxDecoration(
          color: big ? const Color(0xFFFFF1C2) : const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFB26A00), width: big ? 2 : 1.4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, size: big ? 20 : 16, color: const Color(0xFFB26A00)),
            const SizedBox(width: 4),
            Text(
              '$combo연속 정답!',
              style: TextStyle(fontSize: big ? 17 : 14, fontWeight: FontWeight.w900, color: const Color(0xFF5D3A00)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 문항 위에 결과 표시를 한꺼번에 얹는 층: 오답이면 흔들고, 오른쪽 위에 도장, 그 아래 콤보 배지.
class ResponseFeedbackLayer extends StatelessWidget {
  const ResponseFeedbackLayer({super.key, required this.outcome, required this.attempt, required this.child, this.stampSize = 72});

  /// 마지막 판정(null 이면 표시 없음).
  final ResponseOutcome? outcome;

  /// 답할 때마다 1씩 늘리는 수(같은 오답을 두 번 해도 다시 흔들리게).
  final int attempt;
  final Widget child;
  final double stampSize;

  @override
  Widget build(BuildContext context) {
    final o = outcome;
    return ResponseShake(
      shakeKey: o?.verdict == ResponseVerdict.wrong ? attempt : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (o?.mark != null)
            Positioned(
              top: 0,
              right: 0,
              child: IgnorePointer(child: ResponseStamp(key: ValueKey('response-stamp-$attempt'), mark: o!.mark!, size: stampSize)),
            ),
          if (o != null && o.combo >= 3)
            Positioned(top: stampSize + 4, right: 0, child: IgnorePointer(child: ResponseComboBadge(combo: o.combo))),
        ],
      ),
    );
  }
}
