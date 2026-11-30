/// 결과 등급 강조 효과 템플릿(S · A · B · C · D).
///
/// 등급마다 클래스 하나: [ElemGradeEffectS] … [ElemGradeEffectD]. 색·글·움직임을 바꾸려면
/// 그 등급 클래스만 고치면 된다. 결과 화면은 [ElemGradeEffects.of] 로 찾아 [ElemGradeEffect.build] 만 부른다.
/// `t` 는 등급이 나타나는 진행(0 → 1)이고 한 번만 재생한다(반복 애니메이션 없음).
///
/// 효과음 자리: 등급이 나타나는 순간 [ElemGradeSfx.reveal] 이 불린다. 지금은 소리가 없고,
/// 나중에 [ElemGradeSfx.player] 한 곳만 연결하면 된다(등급별로 다른 소리를 낼 수 있게 등급을 넘긴다).
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';

/// 등급 효과음 자리(기본 무음).
abstract final class ElemGradeSfx {
  static void Function(ElemGrade grade)? player;

  static void reveal(ElemGrade grade) {
    final p = player;
    if (p == null) return;
    try {
      p(grade);
    } catch (_) {
      // 효과음 때문에 결과 화면이 멈추면 안 된다.
    }
  }
}

/// 등급 효과 하나의 틀.
abstract class ElemGradeEffect {
  const ElemGradeEffect();

  ElemGrade get grade;

  /// 배지 색.
  Color get color;

  /// 배지 아래 짧은 말.
  String get caption;

  Widget build(BuildContext context, double t);

  /// 공통 배지: 원 안에 등급 글자.
  Widget badge({double scale = 1, double angle = 0, double size = 112, double glow = 0}) {
    return Transform.rotate(
      angle: angle,
      child: Transform.scale(
        scale: scale,
        child: Container(
          key: ValueKey('elem-grade-badge-${grade.name}'),
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: color, width: 6),
            boxShadow: [
              if (glow > 0) BoxShadow(color: color.withValues(alpha: 0.45 * glow), blurRadius: 28 * glow, spreadRadius: 6 * glow),
            ],
          ),
          child: Text(
            grade.label,
            style: TextStyle(color: color, fontSize: size * 0.56, fontWeight: FontWeight.w900, height: 1),
          ),
        ),
      ),
    );
  }

  Widget captionText(double opacity) => Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            caption,
            style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900),
          ),
        ),
      );
}

double _iv(double t, double a, double b, [Curve curve = Curves.easeOut]) =>
    curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

/// S: 금빛 배지가 크게 튀어나오고 광선이 돌며 별이 사방으로 퍼진다.
class ElemGradeEffectS extends ElemGradeEffect {
  const ElemGradeEffectS();

  @override
  ElemGrade get grade => ElemGrade.s;
  @override
  Color get color => const Color(0xFFC98A00);
  @override
  String get caption => '완벽해요!';

  @override
  Widget build(BuildContext context, double t) {
    final pop = _iv(t, 0, 0.6, Curves.elasticOut);
    final burst = _iv(t, 0.15, 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 190,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(size: const Size(190, 170), painter: _RaysPainter(color: color, t: burst)),
              CustomPaint(size: const Size(190, 170), painter: _BurstPainter(color: const Color(0xFFFFB300), t: burst, count: 10, icon: _Shape.star)),
              badge(scale: 0.3 + 0.7 * pop, glow: burst),
            ],
          ),
        ),
        captionText(_iv(t, 0.4, 0.8)),
      ],
    );
  }
}

/// A: 파란 배지가 튀어나오고 고리 두 개가 퍼진다.
class ElemGradeEffectA extends ElemGradeEffect {
  const ElemGradeEffectA();

  @override
  ElemGrade get grade => ElemGrade.a;
  @override
  Color get color => const Color(0xFF1565C0);
  @override
  String get caption => '만점이에요!';

  @override
  Widget build(BuildContext context, double t) {
    final pop = _iv(t, 0, 0.55, Curves.easeOutBack);
    final ring = _iv(t, 0.2, 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 190,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(size: const Size(190, 170), painter: _RingsPainter(color: color, t: ring)),
              CustomPaint(size: const Size(190, 170), painter: _BurstPainter(color: const Color(0xFF64B5F6), t: ring, count: 6, icon: _Shape.dot)),
              badge(scale: 0.4 + 0.6 * pop, glow: ring * 0.7),
            ],
          ),
        ),
        captionText(_iv(t, 0.4, 0.8)),
      ],
    );
  }
}

/// B: 초록 배지가 통통 튀며 내려앉고 작은 별 세 개가 반짝인다.
class ElemGradeEffectB extends ElemGradeEffect {
  const ElemGradeEffectB();

  @override
  ElemGrade get grade => ElemGrade.b;
  @override
  Color get color => const Color(0xFF2E7D32);
  @override
  String get caption => '아주 잘했어요!';

  @override
  Widget build(BuildContext context, double t) {
    final drop = _iv(t, 0, 0.7, Curves.bounceOut);
    final spark = _iv(t, 0.45, 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 190,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(size: const Size(190, 170), painter: _BurstPainter(color: const Color(0xFF81C784), t: spark, count: 3, icon: _Shape.star)),
              Transform.translate(offset: Offset(0, -60 * (1 - drop)), child: Opacity(opacity: _iv(t, 0, 0.2), child: badge())),
            ],
          ),
        ),
        captionText(_iv(t, 0.5, 0.85)),
      ],
    );
  }
}

/// C: 주황 배지가 살짝 흔들리며 나타난다(힘내요).
class ElemGradeEffectC extends ElemGradeEffect {
  const ElemGradeEffectC();

  @override
  ElemGrade get grade => ElemGrade.c;
  @override
  Color get color => const Color(0xFFE65100);
  @override
  String get caption => '조금만 더 힘내요!';

  @override
  Widget build(BuildContext context, double t) {
    final appear = _iv(t, 0, 0.4, Curves.easeOutBack);
    final wobble = _iv(t, 0.3, 1, Curves.linear);
    final angle = sin(wobble * pi * 4) * 0.12 * (1 - wobble);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 190,
          height: 170,
          child: Center(child: Opacity(opacity: _iv(t, 0, 0.2), child: badge(scale: 0.6 + 0.4 * appear, angle: angle))),
        ),
        captionText(_iv(t, 0.5, 0.85)),
      ],
    );
  }
}

/// D: 보라 배지가 부드럽게 내려앉고 작은 하트가 떠오른다(괜찮아요).
class ElemGradeEffectD extends ElemGradeEffect {
  const ElemGradeEffectD();

  @override
  ElemGrade get grade => ElemGrade.d;
  @override
  Color get color => const Color(0xFF6A4C9C);
  @override
  String get caption => '괜찮아요, 다시 해 봐요!';

  @override
  Widget build(BuildContext context, double t) {
    final settle = _iv(t, 0, 0.6, Curves.easeOutCubic);
    final hearts = _iv(t, 0.4, 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 190,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(size: const Size(190, 170), painter: _FloatPainter(color: const Color(0xFFF48FB1), t: hearts)),
              Transform.translate(
                offset: Offset(0, -20 * (1 - settle)),
                child: Opacity(opacity: settle, child: badge(scale: 0.85 + 0.15 * settle)),
              ),
            ],
          ),
        ),
        captionText(_iv(t, 0.5, 0.85)),
      ],
    );
  }
}

/// 등급 → 효과 템플릿.
abstract final class ElemGradeEffects {
  static const Map<ElemGrade, ElemGradeEffect> all = {
    ElemGrade.s: ElemGradeEffectS(),
    ElemGrade.a: ElemGradeEffectA(),
    ElemGrade.b: ElemGradeEffectB(),
    ElemGrade.c: ElemGradeEffectC(),
    ElemGrade.d: ElemGradeEffectD(),
  };

  static ElemGradeEffect of(ElemGrade grade) => all[grade]!;
}

enum _Shape { star, dot }

class _RaysPainter extends CustomPainter {
  _RaysPainter({required this.color, required this.t});

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final c = size.center(Offset.zero);
    final paint = Paint()..color = color.withValues(alpha: 0.16 * (1 - t * 0.4));
    const n = 12;
    final r = size.shortestSide * 0.62;
    for (var i = 0; i < n; i++) {
      final a = i * 2 * pi / n + t * pi / 3;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + cos(a - 0.11) * r, c.dy + sin(a - 0.11) * r)
        ..lineTo(c.dx + cos(a + 0.11) * r, c.dy + sin(a + 0.11) * r)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.t != t || old.color != color;
}

class _RingsPainter extends CustomPainter {
  _RingsPainter({required this.color, required this.t});

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final c = size.center(Offset.zero);
    for (final lag in [0.0, 0.3]) {
      final k = ((t - lag) / (1 - lag)).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * (1 - k) + 1
        ..color = color.withValues(alpha: 0.5 * (1 - k));
      canvas.drawCircle(c, 56 + 30 * k, paint);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.t != t || old.color != color;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.color, required this.t, required this.count, required this.icon});

  final Color color;
  final double t;
  final int count;
  final _Shape icon;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final c = size.center(Offset.zero);
    final paint = Paint()..color = color.withValues(alpha: (1 - t * 0.7).clamp(0.0, 1.0));
    for (var i = 0; i < count; i++) {
      final a = -pi / 2 + i * 2 * pi / count;
      final d = 50 + 32 * t;
      final p = c + Offset(cos(a) * d, sin(a) * d);
      final s = 5 + 4 * sin(t * pi);
      if (icon == _Shape.dot) {
        canvas.drawCircle(p, s * 0.7, paint);
      } else {
        canvas.drawPath(_star(p, s), paint);
      }
    }
  }

  Path _star(Offset c, double r) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rr = i.isEven ? r : r * 0.45;
      final a = -pi / 2 + i * pi / 5;
      final p = c + Offset(cos(a) * rr, sin(a) * rr);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t || old.color != color;
}

class _FloatPainter extends CustomPainter {
  _FloatPainter({required this.color, required this.t});

  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final paint = Paint()..color = color.withValues(alpha: (0.9 * (1 - t)).clamp(0.0, 1.0));
    for (final (x, lag) in [(0.22, 0.0), (0.78, 0.15), (0.5, 0.3)]) {
      final k = ((t - lag) / (1 - lag)).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final p = Offset(size.width * x, size.height * (0.8 - 0.5 * k));
      canvas.drawPath(_heart(p, 8), paint);
    }
  }

  Path _heart(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy + r)
    ..cubicTo(c.dx - r * 1.6, c.dy - r * 0.2, c.dx - r * 0.6, c.dy - r * 1.4, c.dx, c.dy - r * 0.4)
    ..cubicTo(c.dx + r * 0.6, c.dy - r * 1.4, c.dx + r * 1.6, c.dy - r * 0.2, c.dx, c.dy + r)
    ..close();

  @override
  bool shouldRepaint(_FloatPainter old) => old.t != t || old.color != color;
}
