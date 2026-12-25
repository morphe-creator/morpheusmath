/// 대전모드 공용 화면 조각: 보드 그림, 손패 그림, 함정 예고 바, BGM·효과음 토글, 배지.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_bgm_scope.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_game_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_widgets.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_tile_sprites.dart';

/// 대전모드 색(블록게임 원목 톤 + 대전용 강조색).
abstract final class PvpPalette {
  static const bg = LoungeBlockPalette.bg;
  static const panel = LoungeBlockPalette.panel;
  static const panelSoft = LoungeBlockPalette.panelSoft;
  static const line = LoungeBlockPalette.line;
  static const ink = LoungeBlockPalette.ink;
  static const soft = LoungeBlockPalette.soft;
  static const accent = LoungeBlockPalette.accent;
  static const me = Color(0xFF5FD0A8);
  static const rival = Color(0xFFFF7A6B);
  static const warn = Color(0xFFFF5A4E);
  static const attack = Color(0xFFFFC94D);
  static const boardBg = Color(0xFF1A130D);
  static const cellBg = Color(0xFF2C2117);
}

/// 칸 하나 그리기. 개인 모드와 같은 타일 렌더러를 사용한다.
/// 손패·상대 미니 보드·예고 바도 같은 함수를 쓰므로 모든 대결 타일의 외형이 일치한다.
void paintPvpCell(Canvas canvas, Rect r, int code, {bool lantern = false, bool glyph = true, double alpha = 1}) {
  if (r.width <= 1 || r.height <= 1 || alpha <= 0) return;
  if (code == LoungeBlockCell.empty) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, Radius.circular(r.shortestSide * 0.14)),
      Paint()..color = const Color(0xFF2B2017).withValues(alpha: alpha.clamp(0.0, 1.0)),
    );
    return;
  }
  paintLoungeBlockTile(
    canvas,
    r,
    code,
    lantern: lantern,
    glyph: glyph,
    alpha: alpha,
  );
}

void _paintSprite(Canvas canvas, Rect r, ui.Image sprite, double alpha) {
  final src = Rect.fromLTWH(0, 0, sprite.width.toDouble(), sprite.height.toDouble());
  canvas.drawImageRect(
    sprite,
    src,
    r,
    Paint()
      ..filterQuality = FilterQuality.high
      ..isAntiAlias = true
      ..color = Color.fromRGBO(255, 255, 255, alpha.clamp(0.0, 1.0)),
  );
}

Color _c(Color color, double alpha) => color.withValues(alpha: (color.a * alpha).clamp(0.0, 1.0));

/// 모서리만 잘라 낸 에메랄드 컷(팔각형).
Path _gemCut(Rect r, {double cut = 0.145}) {
  final k = r.shortestSide * cut;
  return Path()
    ..moveTo(r.left + k, r.top)
    ..lineTo(r.right - k, r.top)
    ..lineTo(r.right, r.top + k)
    ..lineTo(r.right, r.bottom - k)
    ..lineTo(r.right - k, r.bottom)
    ..lineTo(r.left + k, r.bottom)
    ..lineTo(r.left, r.bottom - k)
    ..lineTo(r.left, r.top + k)
    ..close();
}

void _paintEmptyWell(Canvas canvas, Rect r, double alpha) {
  final well = RRect.fromRectAndRadius(r.deflate(r.width * 0.03), Radius.circular(r.width * 0.12));
  canvas.drawRRect(
    well,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _c(const Color(0xFF15100C), alpha),
          _c(const Color(0xFF2C2118), alpha),
          _c(const Color(0xFF1C1510), alpha),
        ],
      ).createShader(r),
  );
  final inset = well.deflate(r.width * 0.05);
  canvas.drawPath(
    _bevelPath(inset, topLeft: true),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, r.width * 0.06)
      ..strokeCap = StrokeCap.round
      ..color = _c(Colors.black, alpha * 0.5),
  );
  canvas.drawPath(
    _bevelPath(inset, topLeft: false),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, r.width * 0.04)
      ..strokeCap = StrokeCap.round
      ..color = _c(const Color(0xFF5A4636), alpha * 0.4),
  );
}

/// 색 보석: 두꺼운 크라운 패싯 + 내부 테이블(성운·별빛) + 좌상단 유리 광택.
void _paintJewel(Canvas canvas, Rect r, int code, {required bool glyph, required bool lantern, required double alpha}) {
  final base = LoungeBlockColors.of(code);
  final cut = _gemCut(r);
  final deep = Color.lerp(base, const Color(0xFF08040A), 0.62)!;
  final hi = Color.lerp(base, const Color(0xFFFFF4E8), 0.62)!;

  // 그림자
  final shadow = cut.shift(Offset(r.width * 0.03, r.height * 0.05));
  final sp = Paint()..color = _c(Colors.black, alpha * 0.42);
  if (r.width >= 28) sp.maskFilter = MaskFilter.blur(BlurStyle.normal, r.width * 0.04);
  canvas.drawPath(shadow, sp);

  canvas.save();
  canvas.clipPath(cut);

  canvas.drawPath(
    cut,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_c(hi, alpha), _c(base, alpha), _c(deep, alpha)],
        stops: const [0, 0.4, 1],
      ).createShader(r),
  );

  final inset = r.width * 0.205;
  final table = Rect.fromLTRB(r.left + inset, r.top + inset, r.right - inset, r.bottom - inset);
  _paintCrownFacets(canvas, r, table, base, alpha);
  _paintTableNebula(canvas, table, base, code, glyph: glyph, lantern: lantern, alpha: alpha);
  _paintTableFrame(canvas, table, base, alpha, gold: lantern);
  canvas.restore();

  // 바깥 컷 윤곽(위·왼쪽은 밝은 유리, 아래·오른쪽은 깊은 음영).
  final k = r.shortestSide * 0.145;
  final rim = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(0.9, r.width * 0.028)
    ..strokeJoin = StrokeJoin.round
    ..color = _c(Color.lerp(base, Colors.white, 0.35)!, alpha * 0.55);
  canvas.drawPath(cut, rim);
  canvas.drawLine(
    Offset(r.left + k, r.top),
    Offset(r.right - k, r.top),
    Paint()
      ..strokeWidth = math.max(1, r.width * 0.03)
      ..strokeCap = StrokeCap.round
      ..color = _c(Colors.white, alpha * 0.55),
  );
  canvas.drawLine(
    Offset(r.right, r.top + k),
    Offset(r.right, r.bottom - k),
    Paint()
      ..strokeWidth = math.max(1, r.width * 0.03)
      ..strokeCap = StrokeCap.round
      ..color = _c(deep, alpha * 0.75),
  );
}

void _paintCrownFacets(Canvas canvas, Rect r, Rect table, Color base, double alpha) {
  final k = r.shortestSide * 0.145;
  final p0 = Offset(r.left + k, r.top);
  final p1 = Offset(r.right - k, r.top);
  final p2 = Offset(r.right, r.top + k);
  final p3 = Offset(r.right, r.bottom - k);
  final p4 = Offset(r.right - k, r.bottom);
  final p5 = Offset(r.left + k, r.bottom);
  final p6 = Offset(r.left, r.bottom - k);
  final p7 = Offset(r.left, r.top + k);
  final tl = table.topLeft, tr = table.topRight, br = table.bottomRight, bl = table.bottomLeft;

  Path poly(List<Offset> pts) => Path()..addPolygon(pts, true);

  void facet(
    List<Offset> pts,
    List<Color> colors, {
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) {
    final path = poly(pts);
    final b = path.getBounds();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: begin,
          end: end,
          colors: [for (final c in colors) _c(c, alpha)],
        ).createShader(b),
    );
  }

  final glass = Color.lerp(base, const Color(0xFFFFF8F0), 0.72)!;
  final mid = Color.lerp(base, Colors.white, 0.22)!;
  final shade = Color.lerp(base, const Color(0xFF10060A), 0.45)!;
  final deep = Color.lerp(base, const Color(0xFF080308), 0.62)!;

  // 변 패싯(위·오른·아래·왼).
  facet([p0, p1, tr, tl], [glass, mid, base], begin: Alignment.topCenter, end: Alignment.bottomCenter);
  facet([p2, p3, br, tr], [mid, base, shade], begin: Alignment.topRight, end: Alignment.bottomLeft);
  facet([p4, p5, bl, br], [base, shade, deep], begin: Alignment.topCenter, end: Alignment.bottomCenter);
  facet([p6, p7, tl, bl], [mid, base, shade], begin: Alignment.topLeft, end: Alignment.bottomRight);

  // 모서리 패싯.
  facet([p7, p0, tl], [glass, mid, base]);
  facet([p1, p2, tr], [mid, base, shade]);
  facet([p3, p4, br], [base, shade, deep]);
  facet([p5, p6, bl], [shade, base, mid]);

  if (r.width < 14) return;
  // 좌상단·우하단 유리 광택 바(크리스털 하이라이트).
  void specular(Offset a, Offset b, Offset c, double w) {
    final dir = b - a;
    final len = dir.distance;
    if (len < 1) return;
    final n = Offset(-dir.dy / len, dir.dx / len);
    final path = Path()..addPolygon([a + n * w, b + n * w, b, a], true);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [_c(Colors.white, alpha * 0.95), _c(Colors.white, alpha * 0.15), _c(Colors.white, 0)],
        ).createShader(path.getBounds()),
    );
  }

  specular(p7 + (tl - p7) * 0.18, p0 + (tl - p0) * 0.18, tl, r.width * 0.045);
  if (r.width >= 22) {
    specular(p3 + (br - p3) * 0.2, p4 + (br - p4) * 0.2, br, r.width * 0.035);
  }
}

double insetOf(Rect r, double f) => r.width * f;

void _paintTableNebula(
  Canvas canvas,
  Rect table,
  Color base,
  int code, {
  required bool glyph,
  required bool lantern,
  required double alpha,
}) {
  final deep = Color.lerp(base, const Color(0xFF050208), 0.7)!;
  final mid = Color.lerp(base, const Color(0xFF14060C), 0.25)!;
  final glow = Color.lerp(base, const Color(0xFFFFF1C8), 0.35)!;
  canvas.drawRect(table, Paint()..color = _c(deep, alpha));
  canvas.drawRect(
    table,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.05),
        colors: [_c(glow, alpha * 0.95), _c(base, alpha * 0.85), _c(mid, alpha * 0.95), _c(deep, alpha)],
        stops: const [0, 0.28, 0.62, 1],
      ).createShader(table),
  );

  // 성운 구름(부드러운 타원 몇 개).
  if (table.width >= 20) {
    final rng = math.Random(code * 91 + 17);
    for (var i = 0; i < 5; i++) {
      final cx = table.left + table.width * (0.18 + rng.nextDouble() * 0.64);
      final cy = table.top + table.height * (0.18 + rng.nextDouble() * 0.64);
      final rw = table.width * (0.16 + rng.nextDouble() * 0.22);
      final rh = table.height * (0.1 + rng.nextDouble() * 0.16);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: rw, height: rh),
        Paint()
          ..color = _c(
            Color.lerp(base, Colors.white, rng.nextBool() ? 0.2 : 0)!,
            alpha * (0.08 + rng.nextDouble() * 0.1),
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, table.width * 0.06),
      );
    }
    _paintSparkles(canvas, table, alpha, code);
  }

  final c = table.center;
  if (glyph && table.width >= 16 && LoungeBlockCell.isColor(code)) {
    _paintCausticEmblem(canvas, table, code, alpha);
  }
  if (lantern) {
    _paintFlame(canvas, Offset(c.dx, c.dy + table.height * 0.04), table.width, alpha);
  } else if (table.width >= 10) {
    _paintStarFlare(canvas, c, table.width * 0.22, alpha, Color.lerp(base, const Color(0xFFFFF6C8), 0.55)!);
  }
}

void _paintSparkles(Canvas canvas, Rect table, double alpha, int code) {
  final rng = math.Random(code * 53 + 1203);
  final n = table.width >= 40 ? 16 : 9;
  for (var i = 0; i < n; i++) {
    final o = Offset(
      table.left + table.width * (0.08 + rng.nextDouble() * 0.84),
      table.top + table.height * (0.08 + rng.nextDouble() * 0.84),
    );
    final rad = table.width * (0.008 + rng.nextDouble() * 0.018);
    canvas.drawCircle(o, rad, Paint()..color = _c(Colors.white, alpha * (0.45 + rng.nextDouble() * 0.5)));
    if (rng.nextDouble() > 0.65 && table.width >= 36) {
      canvas.drawPath(_spark(o, rad * 3.2), Paint()..color = _c(Colors.white, alpha * 0.7));
    }
  }
}

void _paintStarFlare(Canvas canvas, Offset c, double radius, double alpha, Color tint) {
  void beam(double ang, double len, double thick, double a) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(ang);
    final rect = Rect.fromCenter(center: Offset.zero, width: len, height: thick);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(thick / 2)),
      Paint()
        ..shader = LinearGradient(
          colors: [_c(tint, 0), _c(Colors.white, a * alpha), _c(Colors.white, a * alpha), _c(tint, 0)],
          stops: const [0, 0.35, 0.65, 1],
        ).createShader(rect),
    );
    canvas.restore();
  }

  canvas.drawCircle(
    c,
    radius * 1.15,
    Paint()
      ..shader = RadialGradient(
        colors: [_c(tint, alpha * 0.85), _c(tint, 0)],
      ).createShader(Rect.fromCircle(center: c, radius: radius * 1.15)),
  );
  beam(0, radius * 3.4, radius * 0.22, 0.95);
  beam(math.pi / 2, radius * 3.4, radius * 0.22, 0.95);
  beam(math.pi / 4, radius * 1.7, radius * 0.08, 0.55);
  beam(-math.pi / 4, radius * 1.7, radius * 0.08, 0.55);
  canvas.drawCircle(c, radius * 0.22, Paint()..color = _c(Colors.white, alpha * 0.98));
}

/// 보석 테이블 안에 녹아 있는 카우스틱 문양(색마다 다른 커팅).
void _paintCausticEmblem(Canvas canvas, Rect table, int code, double alpha) {
  final c = table.center;
  final s = table.width * 0.28;
  final path = _emblemPath(code, c, s);
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, table.width * 0.045)
      ..color = _c(Colors.white, alpha * 0.28)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, table.width * 0.03),
  );
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, table.width * 0.03)
      ..strokeJoin = StrokeJoin.round
      ..color = _c(const Color(0xFFFFF6DE), alpha * 0.55),
  );
}

Path _emblemPath(int code, Offset c, double s) {
  final p = Path();
  switch (code) {
    case 2:
      p
        ..moveTo(c.dx, c.dy - s)
        ..lineTo(c.dx + s * 0.95, c.dy + s * 0.78)
        ..lineTo(c.dx - s * 0.95, c.dy + s * 0.78)
        ..close();
    case 3:
      p.addRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: s * 1.5, height: s * 1.5), Radius.circular(s * 0.16)),
      );
    case 4:
      p
        ..moveTo(c.dx, c.dy - s)
        ..lineTo(c.dx + s * 0.78, c.dy)
        ..lineTo(c.dx, c.dy + s)
        ..lineTo(c.dx - s * 0.78, c.dy)
        ..close();
    case 5:
      for (var i = 0; i < 5; i++) {
        final a = -math.pi / 2 + i * 4 * math.pi / 5;
        final o = Offset(c.dx + math.cos(a) * s, c.dy + math.sin(a) * s);
        if (i == 0) {
          p.moveTo(o.dx, o.dy);
        } else {
          p.lineTo(o.dx, o.dy);
        }
      }
      p.close();
    default:
      p.fillType = PathFillType.evenOdd;
      p.addOval(Rect.fromCircle(center: c, radius: s * 0.95));
      p.addOval(Rect.fromCircle(center: c, radius: s * 0.55));
  }
  return p;
}

void _paintTableFrame(Canvas canvas, Rect table, Color base, double alpha, {bool gold = false}) {
  final dark = gold ? const Color(0xFF6A4200) : Color.lerp(base, Colors.black, 0.65)!;
  final rim = gold ? const Color(0xFFFFD56A) : Color.lerp(base, Colors.white, 0.25)!;
  canvas.drawRect(
    table,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, table.width * 0.07)
      ..color = _c(dark, alpha * 0.9),
  );
  canvas.drawRect(
    table.deflate(math.max(0.8, table.width * 0.035)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, table.width * 0.028)
      ..color = _c(rim, alpha * 0.7),
  );
}

void _paintFlame(Canvas canvas, Offset fc, double w, double alpha) {
  Path flame(double k) => Path()
    ..moveTo(fc.dx, fc.dy - w * 0.28 * k)
    ..quadraticBezierTo(fc.dx + w * 0.12 * k, fc.dy, fc.dx, fc.dy + w * 0.16 * k)
    ..quadraticBezierTo(fc.dx - w * 0.12 * k, fc.dy, fc.dx, fc.dy - w * 0.28 * k)
    ..close();
  canvas.drawCircle(
    fc,
    w * 0.42,
    Paint()
      ..shader = RadialGradient(
        colors: [_c(const Color(0xFFFFE08A), alpha * 0.8), _c(const Color(0x00FFC928), 0)],
      ).createShader(Rect.fromCircle(center: fc, radius: w * 0.42)),
  );
  canvas.drawPath(flame(1), Paint()..color = _c(const Color(0xFFFF7A1A), alpha * 0.95));
  canvas.drawPath(flame(0.65), Paint()..color = _c(const Color(0xFFFFD23F), alpha * 0.95));
  canvas.drawPath(flame(0.3), Paint()..color = _c(Colors.white, alpha * 0.95));
}

/// 함정: 같은 에메랄드 컷 실루엣 위에 석재 또는 강철 프레임.
void _paintTrapTile(Canvas canvas, Rect r, int code, double alpha) {
  final steel = code != LoungeBlockCell.stone;
  final cracked = code == LoungeBlockCell.crackedSteel;
  final cut = _gemCut(r, cut: 0.13);
  final shadow = Paint()..color = _c(Colors.black, alpha * 0.5);
  if (r.width >= 28) shadow.maskFilter = MaskFilter.blur(BlurStyle.normal, r.width * 0.04);
  canvas.drawPath(cut.shift(Offset(r.width * 0.03, r.height * 0.05)), shadow);

  canvas.save();
  canvas.clipPath(cut);
  if (steel) {
    _paintIronBody(canvas, r, alpha, cracked: cracked);
  } else {
    _paintStoneBody(canvas, r, alpha);
  }
  canvas.restore();

  canvas.drawPath(
    cut,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, r.width * 0.03)
      ..color = _c(steel ? const Color(0xFF1A2026) : const Color(0xFF3A2A18), alpha * 0.9),
  );
}

void _paintIronBody(Canvas canvas, Rect r, double alpha, {required bool cracked}) {
  final inset = r.width * 0.2;
  final table = Rect.fromLTRB(r.left + inset, r.top + inset, r.right - inset, r.bottom - inset);
  // 프레임.
  canvas.drawRect(
    r,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _c(const Color(0xFFC5CED8), alpha),
          _c(const Color(0xFF6A7380), alpha),
          _c(const Color(0xFF2A3138), alpha),
        ],
      ).createShader(r),
  );
  _paintMetalFacets(canvas, r, table, alpha);
  // 안쪽 브러시드 강판.
  canvas.drawRect(
    table,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _c(const Color(0xFF9AA4B0), alpha),
          _c(const Color(0xFF6E7884), alpha),
          _c(const Color(0xFF3E464E), alpha),
        ],
      ).createShader(table),
  );
  if (r.width >= 18) {
    final scratch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.6, r.width * 0.012)
      ..color = _c(Colors.white, alpha * 0.14);
    final rng = math.Random(77);
    for (var i = 0; i < 8; i++) {
      final y = table.top + table.height * (0.15 + i * 0.09);
      canvas.drawLine(
        Offset(table.left + table.width * 0.08, y),
        Offset(table.right - table.width * (0.1 + rng.nextDouble() * 0.2), y - table.height * 0.12),
        scratch,
      );
    }
    // 하단 광택.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(table.center.dx, table.bottom - table.height * 0.18),
        width: table.width * 0.55,
        height: table.height * 0.16,
      ),
      Paint()
        ..color = _c(Colors.white, alpha * 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, table.width * 0.04),
    );
  }
  _paintCornerCaps(canvas, r, table, alpha, stone: false);
  if (r.width >= 16) _paintLockEmblem(canvas, table, alpha);
  if (cracked) _paintGlowCrack(canvas, table, alpha);
}

void _paintMetalFacets(Canvas canvas, Rect r, Rect table, double alpha) {
  final k = r.shortestSide * 0.13;
  final p0 = Offset(r.left + k, r.top);
  final p1 = Offset(r.right - k, r.top);
  final p2 = Offset(r.right, r.top + k);
  final p3 = Offset(r.right, r.bottom - k);
  final p4 = Offset(r.right - k, r.bottom);
  final p5 = Offset(r.left + k, r.bottom);
  final p6 = Offset(r.left, r.bottom - k);
  final p7 = Offset(r.left, r.top + k);
  void band(List<Offset> pts, Color a, Color b) {
    final path = Path()..addPolygon(pts, true);
    canvas.drawPath(
      path,
      Paint()..shader = LinearGradient(colors: [_c(a, alpha), _c(b, alpha)]).createShader(path.getBounds()),
    );
  }

  band([p0, p1, table.topRight, table.topLeft], const Color(0xFFE8EEF4), const Color(0xFF7A8490));
  band([p2, p3, table.bottomRight, table.topRight], const Color(0xFF9AA4B0), const Color(0xFF3A424A));
  band([p4, p5, table.bottomLeft, table.bottomRight], const Color(0xFF6A7380), const Color(0xFF1E242A));
  band([p6, p7, table.topLeft, table.bottomLeft], const Color(0xFFB8C2CC), const Color(0xFF4A525A));
}

void _paintCornerCaps(Canvas canvas, Rect r, Rect table, double alpha, {required bool stone}) {
  final k = r.shortestSide * (stone ? 0.13 : 0.13);
  final caps = <List<Offset>>[
    [Offset(r.left + k, r.top), Offset(r.left, r.top + k), table.topLeft],
    [Offset(r.right - k, r.top), Offset(r.right, r.top + k), table.topRight],
    [Offset(r.right, r.bottom - k), Offset(r.right - k, r.bottom), table.bottomRight],
    [Offset(r.left, r.bottom - k), Offset(r.left + k, r.bottom), table.bottomLeft],
  ];
  for (final pts in caps) {
    final path = Path()..addPolygon(pts, true);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: stone
              ? [_c(const Color(0xFFE8C98A), alpha), _c(const Color(0xFF8A6230), alpha)]
              : [_c(const Color(0xFFF0F4F8), alpha), _c(const Color(0xFF4A545C), alpha)],
        ).createShader(path.getBounds()),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.7, r.width * 0.02)
        ..color = _c(stone ? const Color(0xFF4A3010) : const Color(0xFF1C242C), alpha * 0.7),
    );
  }
  if (r.width < 16 || stone) return;
  // 모서리 리벳 2개씩.
  final rivetR = r.width * 0.045;
  final spots = [
    Offset(table.left - r.width * 0.05, table.top + r.height * 0.04),
    Offset(table.left + r.width * 0.04, table.top - r.height * 0.05),
    Offset(table.right + r.width * 0.05, table.top + r.height * 0.04),
    Offset(table.right - r.width * 0.04, table.top - r.height * 0.05),
    Offset(table.left - r.width * 0.05, table.bottom - r.height * 0.04),
    Offset(table.left + r.width * 0.04, table.bottom + r.height * 0.05),
    Offset(table.right + r.width * 0.05, table.bottom - r.height * 0.04),
    Offset(table.right - r.width * 0.04, table.bottom + r.height * 0.05),
  ];
  for (final o in spots) {
    canvas.drawCircle(
      o,
      rivetR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.4),
          colors: [
            _c(const Color(0xFFF2F6FA), alpha),
            _c(const Color(0xFF6A747C), alpha),
            _c(const Color(0xFF1A2228), alpha),
          ],
        ).createShader(Rect.fromCircle(center: o, radius: rivetR)),
    );
  }
}

void _paintStoneBody(Canvas canvas, Rect r, double alpha) {
  final inset = r.width * 0.2;
  final table = Rect.fromLTRB(r.left + inset, r.top + inset, r.right - inset, r.bottom - inset);
  canvas.drawRect(
    r,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _c(const Color(0xFFE4C48A), alpha),
          _c(const Color(0xFFB88448), alpha),
          _c(const Color(0xFF6A4420), alpha),
        ],
      ).createShader(r),
  );
  // 변을 돌 블록처럼 나눈 프레임.
  void rail(Rect box, {bool vertical = false}) {
    canvas.drawRect(
      box,
      Paint()
        ..shader = LinearGradient(
          begin: vertical ? Alignment.centerLeft : Alignment.topCenter,
          end: vertical ? Alignment.centerRight : Alignment.bottomCenter,
          colors: [_c(const Color(0xFFE8C98A), alpha), _c(const Color(0xFF8A5A28), alpha)],
        ).createShader(box),
    );
    final crack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, r.width * 0.018)
      ..color = _c(const Color(0xFF3A2410), alpha * 0.55);
    if (vertical) {
      canvas.drawLine(Offset(box.center.dx, box.top + 2), Offset(box.center.dx, box.bottom - 2), crack);
    } else {
      final mid = box.left + box.width * 0.5;
      canvas.drawLine(Offset(mid, box.top + 1), Offset(mid, box.bottom - 1), crack);
    }
  }

  rail(Rect.fromLTRB(table.left, r.top, table.right, table.top));
  rail(Rect.fromLTRB(table.left, table.bottom, table.right, r.bottom));
  rail(Rect.fromLTRB(r.left, table.top, table.left, table.bottom), vertical: true);
  rail(Rect.fromLTRB(table.right, table.top, r.right, table.bottom), vertical: true);
  _paintCornerCaps(canvas, r, table, alpha, stone: true);

  // 안쪽 석판.
  canvas.drawRect(
    table,
    Paint()
      ..shader = RadialGradient(
        colors: [_c(const Color(0xFFD4B07A), alpha), _c(const Color(0xFF8A5A28), alpha)],
      ).createShader(table),
  );
  if (r.width >= 16) {
    final crack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(0.9, r.width * 0.025)
      ..color = _c(const Color(0xFF3A2410), alpha * 0.65);
    final p = Path()
      ..moveTo(table.left + table.width * 0.2, table.top + table.height * 0.22)
      ..lineTo(table.left + table.width * 0.42, table.top + table.height * 0.4)
      ..lineTo(table.left + table.width * 0.36, table.top + table.height * 0.7)
      ..moveTo(table.left + table.width * 0.42, table.top + table.height * 0.4)
      ..lineTo(table.right - table.width * 0.2, table.top + table.height * 0.55)
      ..moveTo(table.left + table.width * 0.6, table.top + table.height * 0.2)
      ..lineTo(table.left + table.width * 0.52, table.top + table.height * 0.38);
    canvas.drawPath(p, crack);
    _paintWarningEmblem(canvas, table, alpha);
  }
}

void _paintWarningEmblem(Canvas canvas, Rect r, double alpha) {
  final c = Offset(r.center.dx, r.center.dy + r.height * 0.02);
  final s = r.width * 0.28;
  final tri = Path()
    ..moveTo(c.dx, c.dy - s * 1.05)
    ..lineTo(c.dx + s, c.dy + s * 0.78)
    ..lineTo(c.dx - s, c.dy + s * 0.78)
    ..close();
  canvas.drawPath(tri, Paint()..color = _c(const Color(0xFF2A160C), alpha * 0.35));
  canvas.drawPath(
    tri,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, r.width * 0.05)
      ..color = _c(const Color(0xFFFFE6A8), alpha * 0.8),
  );
  final bar = RRect.fromRectAndRadius(
    Rect.fromCenter(center: Offset(c.dx, c.dy - s * 0.05), width: s * 0.22, height: s * 0.7),
    Radius.circular(s * 0.08),
  );
  canvas.drawRRect(bar, Paint()..color = _c(const Color(0xFFFFE6A8), alpha * 0.9));
  canvas.drawCircle(Offset(c.dx, c.dy + s * 0.48), s * 0.12, Paint()..color = _c(const Color(0xFFFFE6A8), alpha * 0.9));
}

void _paintLockEmblem(Canvas canvas, Rect r, double alpha) {
  final c = r.center;
  final s = r.width * 0.16;
  final body = RRect.fromRectAndRadius(
    Rect.fromCenter(center: Offset(c.dx, c.dy + s * 0.28), width: s * 1.7, height: s * 1.25),
    Radius.circular(s * 0.18),
  );
  final shackle = Path()
    ..addArc(
      Rect.fromCenter(center: Offset(c.dx, c.dy - s * 0.15), width: s * 1.15, height: s * 1.25),
      math.pi,
      math.pi,
    );
  canvas.drawPath(
    shackle,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, r.width * 0.055)
      ..strokeCap = StrokeCap.round
      ..color = _c(const Color(0xFFE8F0F6), alpha * 0.7),
  );
  canvas.drawRRect(body, Paint()..color = _c(const Color(0xFF1A2228), alpha * 0.55));
  canvas.drawRRect(
    body,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, r.width * 0.035)
      ..color = _c(const Color(0xFFD8E4EE), alpha * 0.65),
  );
  canvas.drawCircle(Offset(c.dx, c.dy + s * 0.22), s * 0.16, Paint()..color = _c(const Color(0xFFE8F0F6), alpha * 0.7));
}

void _paintGlowCrack(Canvas canvas, Rect r, double alpha) {
  final path = Path()
    ..moveTo(r.left + r.width * 0.5, r.top + r.height * 0.06)
    ..lineTo(r.left + r.width * 0.42, r.top + r.height * 0.35)
    ..lineTo(r.left + r.width * 0.58, r.top + r.height * 0.52)
    ..lineTo(r.left + r.width * 0.46, r.bottom - r.height * 0.06)
    ..moveTo(r.left + r.width * 0.58, r.top + r.height * 0.52)
    ..lineTo(r.right - r.width * 0.1, r.top + r.height * 0.62)
    ..moveTo(r.left + r.width * 0.42, r.top + r.height * 0.35)
    ..lineTo(r.left + r.width * 0.12, r.top + r.height * 0.42);
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.2, r.width * 0.08)
      ..strokeJoin = StrokeJoin.round
      ..color = _c(const Color(0xFFFF9A3A), alpha * 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r.width * 0.04),
  );
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, r.width * 0.05)
      ..strokeJoin = StrokeJoin.round
      ..color = _c(const Color(0xFF1C242B), alpha * 0.95),
  );
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, r.width * 0.022)
      ..color = _c(const Color(0xFFFFE08A), alpha * 0.85),
  );
}

Path _bevelPath(RRect rr, {required bool topLeft}) {
  final p = Path();
  if (topLeft) {
    p.moveTo(rr.left, rr.bottom - rr.height * 0.28);
    p.lineTo(rr.left, rr.top + rr.tlRadiusY);
    p.arcToPoint(Offset(rr.left + rr.tlRadiusX, rr.top), radius: rr.tlRadius, clockwise: true);
    p.lineTo(rr.right - rr.width * 0.28, rr.top);
  } else {
    p.moveTo(rr.right, rr.top + rr.height * 0.28);
    p.lineTo(rr.right, rr.bottom - rr.brRadiusY);
    p.arcToPoint(Offset(rr.right - rr.brRadiusX, rr.bottom), radius: rr.brRadius, clockwise: true);
    p.lineTo(rr.left + rr.width * 0.28, rr.bottom);
  }
  return p;
}

Path _spark(Offset c, double rad) {
  final p = Path()..moveTo(c.dx, c.dy - rad);
  p.quadraticBezierTo(c.dx, c.dy, c.dx + rad, c.dy);
  p.quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + rad);
  p.quadraticBezierTo(c.dx, c.dy, c.dx - rad, c.dy);
  p.quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - rad);
  p.close();
  return p;
}

/// 8×8 보드 그림. [ghost]는 놓을 자리 미리보기, [flash]는 방금 떨어진 함정 칸.
class PvpBoardPainter extends CustomPainter {
  PvpBoardPainter({
    required this.board,
    this.lanterns,
    this.ghost = const {},
    this.ghostOk = true,
    this.flash = const {},
    this.hidden = const {},
    this.glyph = true,
    this.dim = false,
  });

  final List<List<int>> board;
  final List<List<bool>>? lanterns;
  final Map<LoungeBlockPos, int> ghost;
  final bool ghostOk;
  final Set<LoungeBlockPos> flash;

  /// 낙하 연출 중이라 이 그림에서는 비워 둘 칸(연출 레이어가 대신 그린다).
  final Set<LoungeBlockPos> hidden;
  final bool glyph;
  final bool dim;

  @override
  void paint(Canvas canvas, Size size) {
    final n = board.length;
    final cell = size.width / n;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(cell * 0.25)),
      Paint()..color = PvpPalette.boardBg,
    );
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final r = Rect.fromLTWH(x * cell, y * cell, cell, cell).deflate(cell * 0.04);
        final code = hidden.contains(LoungeBlockPos(x, y)) ? LoungeBlockCell.empty : board[y][x];
        paintPvpCell(canvas, r, code, lantern: lanterns?[y][x] ?? false, glyph: glyph, alpha: dim ? 0.45 : 1);
        if (flash.contains(LoungeBlockPos(x, y))) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(r, Radius.circular(cell * 0.16)),
            Paint()
              ..color = PvpPalette.warn
              ..style = PaintingStyle.stroke
              ..strokeWidth = math.max(1.5, cell * 0.08),
          );
        }
      }
    }
    for (final e in ghost.entries) {
      final r = Rect.fromLTWH(e.key.x * cell, e.key.y * cell, cell, cell).deflate(cell * 0.06);
      if (ghostOk) {
        paintPvpCell(canvas, r, e.value, glyph: false, alpha: 0.55);
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(cell * 0.16)),
        Paint()
          ..color = ghostOk ? Colors.white.withValues(alpha: 0.8) : PvpPalette.warn
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, cell * 0.05),
      );
    }
  }

  @override
  bool shouldRepaint(PvpBoardPainter old) => true;
}

/// 손패 조각 그림.
class PvpPiecePainter extends CustomPainter {
  PvpPiecePainter(this.piece, {this.cell = 20, this.alpha = 1});
  final LoungeBlockPiece piece;
  final double cell;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final w = piece.width * cell;
    final h = piece.height * cell;
    final origin = Offset((size.width - w) / 2, (size.height - h) / 2);
    for (var i = 0; i < piece.cells.length; i++) {
      final c = piece.cells[i];
      final r = Rect.fromLTWH(origin.dx + c.x * cell, origin.dy + c.y * cell, cell, cell).deflate(cell * 0.04);
      paintPvpCell(canvas, r, piece.colors[i], lantern: piece.lanterns[i], alpha: alpha);
    }
  }

  @override
  bool shouldRepaint(PvpPiecePainter old) => old.piece != piece || old.cell != cell || old.alpha != alpha;
}

/// 함정 예고 바: 서버에서 도착해 아직 떨어지지 않은 함정 타일 목록.
class PvpTrapQueueBar extends StatelessWidget {
  const PvpTrapQueueBar({
    super.key,
    required this.tiles,
    required this.total,
    this.height = 30,
    this.label = '함정 예고',
    this.highlight = false,
  });

  final List<int> tiles;
  final int total;
  final double height;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final danger = total > 0;
    return Semantics(
      label: '$label $total개',
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: height * 0.2),
        decoration: BoxDecoration(
          color: danger ? const Color(0xFF3B1714) : PvpPalette.panel,
          borderRadius: BorderRadius.circular(height * 0.3),
          border: Border.all(
            color: highlight ? PvpPalette.warn : (danger ? const Color(0xFF9A3A30) : PvpPalette.line),
            width: highlight ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, size: height * 0.6, color: danger ? PvpPalette.warn : PvpPalette.soft),
            SizedBox(width: height * 0.15),
            SizedBox(
              width: height * 3.6,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '$label $total',
                  style: TextStyle(
                    color: danger ? const Color(0xFFFFD2C8) : PvpPalette.soft,
                    fontWeight: FontWeight.w900,
                    fontSize: height * 0.46,
                  ),
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  final s = height * 0.62;
                  final fit = math.max(0, ((c.maxWidth - s) / (s + 2)).floor());
                  final shown = tiles.take(fit).toList();
                  final more = total - shown.length;
                  return Row(
                    children: [
                      for (final t in shown)
                        Padding(
                          padding: const EdgeInsets.only(right: 2),
                          child: CustomPaint(size: Size.square(s), painter: _TilePainter(t)),
                        ),
                      if (more > 0)
                        SizedBox(
                          width: s,
                          height: s,
                          child: FittedBox(
                            child: Text(
                              '+$more',
                              style: const TextStyle(color: Color(0xFFFFD2C8), fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter(this.code);
  final int code;
  @override
  void paint(Canvas canvas, Size size) => paintPvpCell(canvas, Offset.zero & size, code, glyph: false);
  @override
  bool shouldRepaint(_TilePainter old) => old.code != code;
}

/// 작은 알약 배지.
class PvpBadge extends StatelessWidget {
  const PvpBadge(this.text, {super.key, this.color = PvpPalette.accent, this.fontSize = 13});
  final String text;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.7, vertical: fontSize * 0.25),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.8)),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: fontSize),
      ),
    );
  }
}

/// 배경음(BGM)·효과음(SFX) 따로 끄고 켜기. 설정 화면과 같은 값을 쓴다.
class PvpSoundToggles extends ConsumerWidget {
  const PvpSoundToggles({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bgm = ref.watch(backgroundMusicEnabledProvider);
    final sfx = ref.watch(soundEffectsEnabledProvider);
    Widget btn(Key key, IconData on, IconData off, bool v, String tip, VoidCallback tap) => IconButton(
      key: key,
      tooltip: tip,
      visualDensity: VisualDensity.compact,
      constraints: BoxConstraints.tightFor(width: size * 1.8, height: size * 1.8),
      padding: EdgeInsets.zero,
      iconSize: size,
      color: v ? PvpPalette.ink : PvpPalette.soft.withValues(alpha: 0.5),
      onPressed: tap,
      icon: Icon(v ? on : off),
    );
    return LoungeBlockBgmScope(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(
            const ValueKey('pvp-bgm-toggle'),
            Icons.music_note_rounded,
            Icons.music_off_rounded,
            bgm,
            bgm ? '배경음 끄기' : '배경음 켜기',
            () => ref.read(backgroundMusicEnabledProvider.notifier).setEnabled(!bgm),
          ),
          btn(
            const ValueKey('pvp-sfx-toggle'),
            Icons.volume_up_rounded,
            Icons.volume_off_rounded,
            sfx,
            sfx ? '효과음 끄기' : '효과음 켜기',
            () => ref.read(soundEffectsEnabledProvider.notifier).setEnabled(!sfx),
          ),
        ],
      ),
    );
  }
}

/// 남는 공간에 맞춰 글자를 줄이는 한 줄 글.
class PvpFitText extends StatelessWidget {
  const PvpFitText(this.text, {super.key, this.style, this.alignment = Alignment.centerLeft});
  final String text;
  final TextStyle? style;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(text, maxLines: 1, style: style),
  );
}

/// 패널 상자.
class PvpPanel extends StatelessWidget {
  const PvpPanel({super.key, required this.child, this.padding = const EdgeInsets.all(10), this.color, this.border});
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? border;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? PvpPalette.panel,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: border ?? PvpPalette.line),
    ),
    child: child,
  );
}
