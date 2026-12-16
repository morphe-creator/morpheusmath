/// 동화 일러스트용 작은 그리기 도구 + 캐릭터(토끼·다람쥐·곰·호롱이 부엉이).
/// 디자인 좌표계 160 x 100. 따뜻한 갈색 윤곽선 + 부드러운 색면의 2D 그림책 스타일.
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/models.dart';

const Color kInk = Color(0xFF6A4A3C);
const Color kCream = Color(0xFFFFF6E3);

class Kit {
  Kit(this.c);
  final Canvas c;

  Paint _fill(Color col) => Paint()
    ..color = col
    ..isAntiAlias = true;
  Paint _line(Color col, double w) => Paint()
    ..color = col
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  void oval(Offset ctr, double rx, double ry, Color col, {bool ink = true, double w = 0.7, double rot = 0}) {
    c.save();
    c.translate(ctr.dx, ctr.dy);
    if (rot != 0) c.rotate(rot);
    final r = Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2);
    c.drawOval(r, _fill(col));
    if (ink) c.drawOval(r, _line(kInk, w));
    c.restore();
  }

  void circle(Offset ctr, double r, Color col, {bool ink = true, double w = 0.7}) => oval(ctr, r, r, col, ink: ink, w: w);

  void path(Path p, Color col, {bool ink = true, double w = 0.7, Color? inkColor}) {
    c.drawPath(p, _fill(col));
    if (ink) c.drawPath(p, _line(inkColor ?? kInk, w));
  }

  void rrect(Rect r, double rad, Color col, {bool ink = true, double w = 0.7}) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(rad));
    c.drawRRect(rr, _fill(col));
    if (ink) c.drawRRect(rr, _line(kInk, w));
  }

  void stroke(Path p, Color col, double w) => c.drawPath(p, _line(col, w));
  void line(Offset a, Offset b, Color col, double w) => c.drawLine(a, b, _line(col, w));
  void arc(Rect r, double start, double sweep, Color col, double w) => c.drawArc(r, start, sweep, false, _line(col, w));

  void star(Offset ctr, double r, Color col, {double rot = 0}) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final rr = i.isEven ? r : r * 0.45;
      final a = rot - math.pi / 2 + i * math.pi / 5;
      final pt = ctr + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    c.drawPath(p, _fill(col));
  }

  void sparkle(Offset ctr, double r, Color col) {
    final p = Path()
      ..moveTo(ctr.dx, ctr.dy - r)
      ..quadraticBezierTo(ctr.dx, ctr.dy, ctr.dx + r, ctr.dy)
      ..quadraticBezierTo(ctr.dx, ctr.dy, ctr.dx, ctr.dy + r)
      ..quadraticBezierTo(ctr.dx, ctr.dy, ctr.dx - r, ctr.dy)
      ..quadraticBezierTo(ctr.dx, ctr.dy, ctr.dx, ctr.dy - r);
    c.drawPath(p, _fill(col));
  }

  void blob(Offset ctr, double rx, double ry, Color col) => oval(ctr, rx, ry, col, ink: false);

  void cloud(Offset ctr, double s, {Color col = Colors.white}) {
    c.save();
    c.translate(ctr.dx, ctr.dy);
    c.scale(s);
    c.drawCircle(const Offset(-6, 1), 5, _fill(col));
    c.drawCircle(const Offset(0, -2), 7, _fill(col));
    c.drawCircle(const Offset(7, 0), 5.5, _fill(col));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-11, 0, 12.5, 5.5), const Radius.circular(3)), _fill(col));
    c.restore();
  }

  // ───── 표정 ─────
  /// 얼굴 중심 [f], 반지름 [r]
  void face(Offset f, double r, Mood m, {Color cheek = const Color(0x55FF8FA3), bool glasses = false}) {
    final ex = r * 0.38;
    final ey = f.dy + r * 0.02;
    final er = r * 0.13;
    final dark = kInk;
    void dot(double x, {double k = 1}) {
      c.drawOval(Rect.fromCenter(center: Offset(x, ey), width: er * 2 * k, height: er * 2.5 * k), _fill(const Color(0xFF3B2A22)));
      c.drawCircle(Offset(x - er * 0.3, ey - er * 0.45), er * 0.38 * k, _fill(Colors.white));
    }

    void ringEye(double x) {
      c.drawCircle(Offset(x, ey), er * 1.7, _fill(Colors.white));
      c.drawCircle(Offset(x, ey), er * 1.7, _line(dark, 0.5));
      c.drawCircle(Offset(x, ey + er * 0.1), er * 0.9, _fill(const Color(0xFF3B2A22)));
      c.drawCircle(Offset(x - er * 0.3, ey - er * 0.3), er * 0.35, _fill(Colors.white));
    }

    if (cheek.a > 0) {
      c.drawOval(Rect.fromCenter(center: Offset(f.dx - r * 0.62, f.dy + r * 0.3), width: r * 0.34, height: r * 0.2), _fill(cheek));
      c.drawOval(Rect.fromCenter(center: Offset(f.dx + r * 0.62, f.dy + r * 0.3), width: r * 0.34, height: r * 0.2), _fill(cheek));
    }
    final lx = f.dx - ex, rx = f.dx + ex;
    final my = f.dy + r * 0.42;
    final mw = r * 0.22;
    switch (m) {
      case Mood.happy:
      case Mood.cheer:
        for (final x in [lx, rx]) {
          arc(Rect.fromCenter(center: Offset(x, ey + er * 0.4), width: er * 2.8, height: er * 2.4), math.pi * 1.05, math.pi * 0.9, dark, 0.8);
        }
        final mp = Path()
          ..moveTo(f.dx - mw, my - r * 0.05)
          ..quadraticBezierTo(f.dx, my + r * 0.34, f.dx + mw, my - r * 0.05)
          ..close();
        path(mp, const Color(0xFFE5677B), w: 0.5);
      case Mood.smile:
        dot(lx);
        dot(rx);
        arc(Rect.fromCenter(center: Offset(f.dx, my - r * 0.06), width: mw * 2, height: r * 0.3), 0.2, math.pi - 0.4, dark, 0.7);
      case Mood.sad:
        dot(lx);
        dot(rx);
        line(Offset(lx - er * 1.6, ey - er * 2.1), Offset(lx + er * 1.4, ey - er * 3.0), dark, 0.7);
        line(Offset(rx + er * 1.6, ey - er * 2.1), Offset(rx - er * 1.4, ey - er * 3.0), dark, 0.7);
        arc(Rect.fromCenter(center: Offset(f.dx, my + r * 0.12), width: mw * 1.6, height: r * 0.26), math.pi + 0.3, math.pi - 0.6, dark, 0.7);
        // 눈물
        final tear = Path()
          ..moveTo(lx - er * 0.4, ey + er * 1.6)
          ..quadraticBezierTo(lx - er * 1.8, ey + er * 3.6, lx - er * 0.4, ey + er * 4.2)
          ..quadraticBezierTo(lx + er * 1.0, ey + er * 3.6, lx - er * 0.4, ey + er * 1.6);
        path(tear, const Color(0xFF8FD3F4), w: 0.4);
      case Mood.wow:
        ringEye(lx);
        ringEye(rx);
        oval(Offset(f.dx, my + r * 0.04), mw * 0.7, r * 0.2, const Color(0xFFE5677B), w: 0.6);
        for (final s in [-1.0, 1.0]) {
          line(Offset(f.dx + s * r * 1.05, f.dy - r * 0.55), Offset(f.dx + s * r * 1.3, f.dy - r * 0.7), const Color(0xFFFFB400), 0.9);
        }
      case Mood.shock:
        ringEye(lx);
        ringEye(rx);
        final mp = Path()
          ..moveTo(f.dx - mw, my)
          ..quadraticBezierTo(f.dx, my + r * 0.5, f.dx + mw, my)
          ..quadraticBezierTo(f.dx, my - r * 0.18, f.dx - mw, my);
        path(mp, const Color(0xFFE5677B), w: 0.5);
      case Mood.confused:
        dot(lx, k: 0.9);
        dot(rx, k: 1.25);
        line(Offset(lx - er * 1.5, ey - er * 2.4), Offset(lx + er * 1.5, ey - er * 3.2), dark, 0.7);
        final w = Path()..moveTo(f.dx - mw, my);
        for (var i = 1; i <= 4; i++) {
          w.quadraticBezierTo(f.dx - mw + (i - 0.5) * mw / 2, my + (i.isOdd ? -1 : 1) * r * 0.1, f.dx - mw + i * mw / 2, my);
        }
        stroke(w, dark, 0.7);
        // 땀방울
        final sw = Path()
          ..moveTo(f.dx + r * 0.95, f.dy - r * 0.5)
          ..quadraticBezierTo(f.dx + r * 0.65, f.dy - r * 0.1, f.dx + r * 0.95, f.dy)
          ..quadraticBezierTo(f.dx + r * 1.25, f.dy - r * 0.1, f.dx + r * 0.95, f.dy - r * 0.5);
        path(sw, const Color(0xFF8FD3F4), w: 0.4);
      case Mood.curious:
        dot(lx);
        dot(rx);
        line(Offset(lx - er * 1.4, ey - er * 2.4), Offset(lx + er * 1.4, ey - er * 2.9), dark, 0.6);
        arc(Rect.fromCenter(center: Offset(f.dx, my - r * 0.04), width: mw * 1.6, height: r * 0.24), 0.3, math.pi - 0.6, dark, 0.7);
    }
  }

  void nose(Offset p, double s, Color col) {
    final n = Path()
      ..moveTo(p.dx - s, p.dy)
      ..quadraticBezierTo(p.dx, p.dy - s * 0.5, p.dx + s, p.dy)
      ..quadraticBezierTo(p.dx, p.dy + s * 1.1, p.dx - s, p.dy);
    c.drawPath(n, _fill(col));
  }

  // ───── 캐릭터 ─────
  /// 토끼. [base] = 발 밑 중심. [lift]는 위로 띄운 높이(점프), [tilt] 라디안
  void bunny(Offset base, double s, Mood m, {double lift = 0, double tilt = 0, bool shell = false, bool shades = false, bool hopPose = false, Color fur = const Color(0xFFFFFFFF)}) {
    c.save();
    c.translate(base.dx, base.dy - lift);
    c.scale(s);
    c.rotate(tilt);
    final fur2 = const Color(0xFFFFEFE0);
    // 귀
    for (final e in [-1.0, 1.0]) {
      c.save();
      c.translate(e * 4.2, -29);
      c.rotate(e * (hopPose ? 0.55 : 0.16));
      oval(const Offset(0, -6.5), 3.2, 8.2, fur);
      oval(const Offset(0, -6), 1.6, 5.6, const Color(0xFFFFB9C6), ink: false);
      c.restore();
    }
    // 꼬리·몸
    circle(const Offset(-8.6, -7.5), 3.4, Colors.white);
    oval(const Offset(0, -9), 8.6, 8.8, fur);
    oval(const Offset(0, -7.5), 5.4, 6.2, fur2, ink: false);
    // 다리
    if (hopPose) {
      oval(const Offset(-9, -3), 6, 2.8, fur, rot: -0.35);
      oval(const Offset(8, -2), 5.4, 2.6, fur, rot: 0.25);
    } else {
      oval(const Offset(-5.5, -1.5), 4.6, 2.6, fur);
      oval(const Offset(5.5, -1.5), 4.6, 2.6, fur);
    }
    if (shell) {
      final sh = Path()
        ..moveTo(-12, -6)
        ..quadraticBezierTo(-12, -22, 0, -22)
        ..quadraticBezierTo(12, -22, 12, -6)
        ..close();
      path(sh, const Color(0xFF8DBA5A), w: 0.8);
      for (final d in [-6.0, 0.0, 6.0]) {
        line(Offset(d, -7), Offset(d * 0.9, -20), const Color(0xFF5E8A3A), 0.6);
      }
      line(const Offset(-11, -14), const Offset(11, -14), const Color(0xFF5E8A3A), 0.6);
    }
    // 머리
    circle(const Offset(0, -23), 8.6, fur);
    if (shades) {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-7.2, -26, 6.4, 4.2), const Radius.circular(1.6)), _fill(const Color(0xFF2E2A30)));
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0.8, -26, 6.4, 4.2), const Radius.circular(1.6)), _fill(const Color(0xFF2E2A30)));
      line(const Offset(-0.8, -25), const Offset(0.8, -25), const Color(0xFF2E2A30), 0.8);
      nose(const Offset(0, -20.2), 1.3, const Color(0xFFFF8FA3));
      arc(Rect.fromCenter(center: const Offset(0, -18.8), width: 5.4, height: 3), 0.3, math.pi - 0.6, kInk, 0.6);
    } else {
      face(const Offset(0, -23), 8.6, m);
      nose(const Offset(0, -20.8), 1.2, const Color(0xFFFF8FA3));
    }
    c.restore();
  }

  void squirrel(Offset base, double s, Mood m, {bool flip = false, bool armsUp = false}) {
    c.save();
    c.translate(base.dx, base.dy);
    c.scale(flip ? -s : s, s);
    const fur = Color(0xFFD98A4B);
    const light = Color(0xFFFFE2BA);
    // 꼬리
    final tail = Path()
      ..moveTo(5, -4)
      ..cubicTo(22, -4, 24, -30, 12, -34)
      ..cubicTo(8, -36, 4, -30, 8, -26)
      ..cubicTo(14, -26, 14, -12, 4, -12)
      ..close();
    path(tail, fur);
    final tail2 = Path()
      ..moveTo(10, -30)
      ..cubicTo(16, -26, 17, -14, 8, -9);
    stroke(tail2, const Color(0xFFB66B35), 0.7);
    oval(const Offset(0, -9), 8, 9, fur);
    oval(const Offset(-1.5, -8), 4.6, 6, light, ink: false);
    oval(const Offset(-5, -1.5), 4.2, 2.4, fur);
    oval(const Offset(4.5, -1.5), 4.2, 2.4, fur);
    // 팔
    if (armsUp) {
      oval(const Offset(-8.5, -17), 2.2, 4.6, fur, rot: -0.5);
      oval(const Offset(8.5, -17), 2.2, 4.6, fur, rot: 0.5);
    } else {
      oval(const Offset(-6.5, -9), 2.2, 4.2, fur, rot: 0.3);
      oval(const Offset(6.5, -9), 2.2, 4.2, fur, rot: -0.3);
    }
    // 귀
    circle(const Offset(-6, -29.5), 3, fur);
    circle(const Offset(-6, -29.5), 1.5, const Color(0xFFFFB9C6), ink: false);
    circle(const Offset(6, -29.5), 3, fur);
    circle(const Offset(6, -29.5), 1.5, const Color(0xFFFFB9C6), ink: false);
    circle(const Offset(0, -22.5), 8.2, fur);
    oval(const Offset(0, -19.5), 4.6, 3.6, light, ink: false);
    c.restore();
    // 얼굴은 뒤집히지 않게 따로
    c.save();
    c.translate(base.dx, base.dy);
    c.scale(s);
    face(const Offset(0, -22.5), 8.2, m);
    nose(const Offset(0, -20.2), 1.2, const Color(0xFF5B3A2A));
    c.restore();
  }

  void bear(Offset base, double s, Mood m, {bool flip = false}) {
    c.save();
    c.translate(base.dx, base.dy);
    c.scale(flip ? -s : s, s);
    const fur = Color(0xFFB9783F);
    const light = Color(0xFFF2D3A4);
    oval(const Offset(0, -10), 10.5, 10.5, fur);
    oval(const Offset(0, -8), 6.4, 7.4, light, ink: false);
    oval(const Offset(-6.5, -1.6), 4.8, 2.8, fur);
    oval(const Offset(6.5, -1.6), 4.8, 2.8, fur);
    oval(const Offset(-9.5, -11), 2.8, 5, fur, rot: 0.3);
    oval(const Offset(9.5, -11), 2.8, 5, fur, rot: -0.3);
    circle(const Offset(-8.2, -31), 3.6, fur);
    circle(const Offset(-8.2, -31), 1.8, light, ink: false);
    circle(const Offset(8.2, -31), 3.6, fur);
    circle(const Offset(8.2, -31), 1.8, light, ink: false);
    circle(const Offset(0, -24), 10.2, fur);
    oval(const Offset(0, -20.2), 5.2, 4, light);
    c.restore();
    c.save();
    c.translate(base.dx, base.dy);
    c.scale(s);
    face(const Offset(0, -24.5), 10.2, m, cheek: const Color(0x44FF6F6F));
    nose(const Offset(0, -21.2), 1.5, const Color(0xFF4A2E22));
    c.restore();
  }

  /// 호롱이: 안경 쓴 하얀 부엉이 (남색 조끼 + 나비넥타이). 고양이 귀 없음.
  void horong(Offset base, double s, Mood m, {double lift = 0, double tilt = 0, bool wings = false}) {
    c.save();
    c.translate(base.dx, base.dy - lift);
    c.scale(s);
    c.rotate(tilt);
    const white = Color(0xFFFFFFFF);
    const shade = Color(0xFFF1E8D8);
    const navy = Color(0xFF2B3F66);
    // 날개
    if (wings) {
      oval(const Offset(-12.5, -16), 4, 9.5, shade, rot: 0.8);
      oval(const Offset(12.5, -16), 4, 9.5, shade, rot: -0.8);
    } else {
      oval(const Offset(-10.5, -11), 3.4, 8, shade, rot: 0.15);
      oval(const Offset(10.5, -11), 3.4, 8, shade, rot: -0.15);
    }
    // 몸
    oval(const Offset(0, -11), 9.6, 11, white);
    // 조끼
    final vest = Path()
      ..moveTo(-7.2, -14)
      ..lineTo(-3.5, -2.2)
      ..quadraticBezierTo(0, -0.6, 3.5, -2.2)
      ..lineTo(7.2, -14)
      ..lineTo(3.2, -13)
      ..lineTo(0, -6)
      ..lineTo(-3.2, -13)
      ..close();
    path(vest, navy, w: 0.5);
    // 나비넥타이
    final bow = Path()
      ..moveTo(0, -14.6)
      ..lineTo(-3.4, -17)
      ..lineTo(-3.4, -12.2)
      ..close()
      ..moveTo(0, -14.6)
      ..lineTo(3.4, -17)
      ..lineTo(3.4, -12.2)
      ..close();
    path(bow, const Color(0xFF3F5C93), w: 0.4);
    circle(const Offset(0, -14.6), 1, navy, ink: false);
    // 발
    oval(const Offset(-3.6, -0.8), 2.6, 1.3, const Color(0xFFF2A33B));
    oval(const Offset(3.6, -0.8), 2.6, 1.3, const Color(0xFFF2A33B));
    // 머리(깃털 귀 포함)
    final tuftL = Path()
      ..moveTo(-8.6, -29)
      ..lineTo(-7.8, -37)
      ..lineTo(-2.6, -31.5)
      ..close();
    final tuftR = Path()
      ..moveTo(8.6, -29)
      ..lineTo(7.8, -37)
      ..lineTo(2.6, -31.5)
      ..close();
    path(tuftL, white);
    path(tuftR, white);
    oval(const Offset(0, -23.5), 10.4, 9.6, white);
    oval(const Offset(0, -18.5), 6, 3.6, shade, ink: false);
    // 안경 + 눈
    for (final x in [-4.4, 4.4]) {
      circle(Offset(x, -23.6), 4.3, Colors.white.withValues(alpha: 0.7), ink: false);
      circle(Offset(x, -23.6), 4.3, const Color(0x00000000), w: 0.8);
    }
    line(const Offset(-0.2, -23.6), const Offset(0.2, -23.6), navy, 0.8);
    _owlEyes(m);
    // 부리
    final beak = Path()
      ..moveTo(-1.5, -20.6)
      ..lineTo(1.5, -20.6)
      ..lineTo(0, -17.6)
      ..close();
    path(beak, const Color(0xFFF2A33B), w: 0.4);
    c.restore();
  }

  void _owlEyes(Mood m) {
    const dark = Color(0xFF3B2A22);
    for (final x in [-4.4, 4.4]) {
      // 안경테 (남색)
      c.drawCircle(Offset(x, -23.6), 4.3, _line(const Color(0xFF2B3F66), 0.9));
    }
    switch (m) {
      case Mood.happy:
      case Mood.cheer:
        for (final x in [-4.4, 4.4]) {
          arc(Rect.fromCenter(center: Offset(x, -23.2), width: 4.2, height: 3.4), math.pi * 1.05, math.pi * 0.9, dark, 0.9);
        }
      case Mood.wow:
      case Mood.shock:
        for (final x in [-4.4, 4.4]) {
          c.drawCircle(Offset(x, -23.6), 2.4, _fill(dark));
          c.drawCircle(Offset(x - 0.7, -24.4), 0.8, _fill(Colors.white));
        }
      case Mood.curious:
        for (final x in [-4.4, 4.4]) {
          c.drawCircle(Offset(x, -23.4), 1.9, _fill(dark));
          c.drawCircle(Offset(x - 0.6, -24.1), 0.7, _fill(Colors.white));
        }
        line(const Offset(2.2, -29.2), const Offset(6.8, -29.9), kInk, 0.6);
      default:
        for (final x in [-4.4, 4.4]) {
          c.drawCircle(Offset(x, -23.4), 1.9, _fill(dark));
          c.drawCircle(Offset(x - 0.6, -24.1), 0.7, _fill(Colors.white));
        }
    }
  }

  void onigiri(Offset ctr, double s, {ArtVariant v = ArtVariant.normal}) {
    c.save();
    c.translate(ctr.dx, ctr.dy);
    c.scale(s);
    if (v == ArtVariant.spiky) {
      final p = Path();
      const n = 14;
      for (var i = 0; i < n * 2; i++) {
        final a = i * math.pi / n;
        final r = i.isEven ? 8.6 : 6.0;
        final pt = Offset(math.cos(a) * r, math.sin(a) * r * 0.95);
        i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
      }
      p.close();
      path(p, const Color(0xFFFFFDF5));
    } else if (v == ArtVariant.melty) {
      final p = Path()
        ..moveTo(-8, 3)
        ..quadraticBezierTo(-7, -6, 0, -6)
        ..quadraticBezierTo(7, -6, 8, 3)
        ..quadraticBezierTo(12, 6, 9, 7)
        ..quadraticBezierTo(5, 8, 4, 6)
        ..quadraticBezierTo(3.5, 13, 1, 12)
        ..quadraticBezierTo(-1, 11, -1.5, 7)
        ..quadraticBezierTo(-4, 8, -6, 7)
        ..quadraticBezierTo(-12, 7, -8, 3);
      path(p, const Color(0xFFFFFDF5));
    } else {
      circle(Offset.zero, 6.8, const Color(0xFFFFFDF5));
      c.drawArc(Rect.fromCenter(center: const Offset(-1.8, -2.2), width: 6, height: 5), math.pi * 1.1, math.pi * 0.6, false, _line(Colors.white, 1.2));
    }
    // 김 띠
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-5, 3, 10, 3.2), const Radius.circular(1)), _fill(const Color(0xFF2F3B33)));
    // 얼굴
    final fm = switch (v) {
      ArtVariant.spiky => Mood.shock,
      ArtVariant.melty => Mood.sad,
      _ => Mood.happy,
    };
    face(const Offset(0, -1), 5.6, fm, cheek: const Color(0x44FF8FA3));
    c.restore();
  }

  /// 나무 팻말. [label]은 짧은 한글(한 글자~두 글자).
  void signboard(Offset base, String label, {double s = 1, bool lit = false}) {
    c.save();
    c.translate(base.dx, base.dy);
    c.scale(s);
    rrect(const Rect.fromLTWH(-1.2, -24, 2.4, 24), 0.6, const Color(0xFF9A6A43), w: 0.4);
    final board = lit ? const Color(0xFFFFF3C4) : const Color(0xFFFFE9B8);
    final edge = lit ? const Color(0xFFE5A92B) : const Color(0xFFB69063);
    rrect(const Rect.fromLTWH(-14, -40, 28, 18), 2.2, board, w: 0.6);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-14, -40, 28, 18), const Radius.circular(2.2)), _line(edge, lit ? 1.1 : 0.7));
    final tp = TextPainter(
      text: TextSpan(text: label, style: const TextStyle(fontFamily: 'ElemKoK', fontWeight: FontWeight.w800, fontSize: 11, color: Color(0xFF4A3426), height: 1)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    tp.paint(c, Offset(-tp.width / 2, -40 + (18 - tp.height) / 2));
    c.restore();
  }

  void chestnut(Offset ctr, double s) {
    c.save();
    c.translate(ctr.dx, ctr.dy);
    c.scale(s);
    oval(Offset.zero, 4.2, 3.6, const Color(0xFF8B4E2A));
    oval(const Offset(-1.0, -0.8), 1.6, 1.1, const Color(0xFFC48452), ink: false);
    oval(const Offset(0, -3.4), 1.6, 1.4, const Color(0xFF3F7A45));
    c.restore();
  }

  /// 숲 지기 할아버지(사슴). 은설·흑설·ColorBurst 캐릭터와 무관.
  void deerElder(Offset feet, double s, Mood m) {
    c.save();
    c.translate(feet.dx, feet.dy);
    c.scale(s);
    const fur = Color(0xFFB07A48);
    const dark = Color(0xFF6B4A2E);
    oval(const Offset(-3.4, -3.2), 1.7, 3.5, dark);
    oval(const Offset(3.4, -3.2), 1.7, 3.5, dark);
    oval(const Offset(0, -12), 8.6, 10.2, fur);
    rrect(const Rect.fromLTWH(-6.4, -18.4, 12.8, 3.6), 1.4, const Color(0xFFC45C4A), w: 0.35);
    // 뿔
    c.drawPath((Path()
      ..moveTo(-3.4, -31)
      ..lineTo(-6.2, -38)
      ..lineTo(-4.6, -38.2)
      ..lineTo(-3.8, -34.5)
      ..lineTo(-1.6, -37.4)
      ..lineTo(-0.6, -36.4)
      ..lineTo(-2.2, -32.2)
      ..close()), _fill(dark));
    c.drawPath((Path()
      ..moveTo(3.4, -31)
      ..lineTo(6.2, -38)
      ..lineTo(4.6, -38.2)
      ..lineTo(3.8, -34.5)
      ..lineTo(1.6, -37.4)
      ..lineTo(0.6, -36.4)
      ..lineTo(2.2, -32.2)
      ..close()), _fill(dark));
    oval(const Offset(0, -26), 7.2, 7.0, fur);
    oval(const Offset(0, -22.6), 3.8, 2.5, const Color(0xFFF6E2C4), ink: false);
    face(const Offset(0, -26.4), 6.6, m, cheek: const Color(0x44E8A070));
    c.restore();
  }

  void leafUmbrella(Offset tip, double s) {
    c.save();
    c.translate(tip.dx, tip.dy);
    c.scale(s);
    c.drawLine(const Offset(0, 0), const Offset(0, 16), _line(const Color(0xFF6B4A2E), 1.2));
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-16, -2, -14, -12)
      ..quadraticBezierTo(0, -20, 14, -12)
      ..quadraticBezierTo(16, -2, 0, 0)
      ..close();
    path(leaf, const Color(0xFF5FA85A), w: 0.5);
    c.drawLine(const Offset(0, -1), const Offset(0, -16), _line(const Color(0xFF3F7A45), 0.6));
    c.restore();
  }

  /// 그림 속 글자(칠판·블록·편지). [ctr] 중심, [size] 글자 크기.
  void label(Offset ctr, String text, double size, Color col, {FontWeight weight = FontWeight.w800}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: 'ElemKoK', fontWeight: weight, fontSize: size, color: col, height: 1)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    tp.paint(c, Offset(ctr.dx - tp.width / 2, ctr.dy - tp.height / 2));
  }

  /// 글자 나무 블록 (자모·낱말 놀이).
  void letterBlock(Offset ctr, String text, double s, Color col, {double rot = 0}) {
    c.save();
    c.translate(ctr.dx, ctr.dy);
    c.rotate(rot);
    c.scale(s);
    rrect(const Rect.fromLTWH(-6, -6, 12, 12), 2, col, w: 0.6);
    rrect(const Rect.fromLTWH(-4.6, -4.6, 9.2, 9.2), 1.4, const Color(0xFFFFF8E6), ink: false);
    label(Offset.zero, text, 7.2, const Color(0xFF4A3426));
    c.restore();
  }
}
