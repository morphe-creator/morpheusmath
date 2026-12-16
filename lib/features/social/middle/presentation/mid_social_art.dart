/// 중등 사회 중립 그림(WebP 폴백).
///
/// - [MidSocialArtView]: 장면([MidSocScene])을 `CustomPaint`로 그린다. 글자·숫자·정답 표시는 그리지 않는다.
///   개념 그림에만 이모지 스티커를 얹고, 문제 그림은 스티커 없이 중립 장면만 그린다.
/// - [MidSocMapPainter]: 지도 찍기 인터랙션의 위에서 본 지도(이름·표시 없이 땅 모양만).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_world_shapes.dart';

class MidSocialArtView extends StatelessWidget {
  const MidSocialArtView({super.key, required this.art, this.radius = 20, this.showStickers = true});

  final MidSocArt art;
  final double radius;
  final bool showStickers;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      key: ValueKey('mid-soc-art-${art.slotId}'),
      borderRadius: BorderRadius.circular(radius),
      child: LayoutBuilder(
        builder: (context, c) {
          final h = c.maxHeight.isFinite ? c.maxHeight : 200.0;
          final w = c.maxWidth.isFinite ? c.maxWidth : 300.0;
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: MidSocScenePainter(art.scene, art.seed)),
              if (showStickers)
                for (final s in art.stickers)
                  Positioned(
                    left: (s.x * w - s.size * h / 2).clamp(0.0, math.max(0.0, w - s.size * h)),
                    top: (s.y * h - s.size * h / 2).clamp(0.0, math.max(0.0, h - s.size * h)),
                    width: s.size * h,
                    height: s.size * h,
                    child: FittedBox(
                      child: Text(s.emoji, textScaler: TextScaler.noScaling),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// 장면 그림. [seed]로 집·나무 자리를 조금씩 바꾼다.
class MidSocScenePainter extends CustomPainter {
  MidSocScenePainter(this.scene, this.seed);

  final MidSocScene scene;
  final int seed;

  static const _sky = Color(0xFFDDEFFB);
  static const _grass = Color(0xFFBFE3A5);
  static const _road = Color(0xFFB9B4AA);
  static const _wall = Color(0xFFF4E6CF);
  static const _roof = Color(0xFFC0694B);
  static const _line = Color(0xFF6D6A73);
  static const _sea = Color(0xFF8CC8E8);
  static const _sand = Color(0xFFF1DDA8);
  static const _mount = Color(0xFF8DBA7A);

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(scene.index * 97 + seed * 13 + 5);
    final w = size.width;
    final h = size.height;
    final p = Paint()..isAntiAlias = true;
    double j(double v) => v + (r.nextDouble() - 0.5) * 0.06;

    void rect(double x, double y, double rw, double rh, Color c, {double rad = 4}) {
      p
        ..style = PaintingStyle.fill
        ..color = c;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * w, y * h, rw * w, rh * h), Radius.circular(rad)), p);
    }

    void outline(Path path, {double width = 2}) {
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = _line;
      canvas.drawPath(path, p);
      p.style = PaintingStyle.fill;
    }

    void fillPath(Path path, Color c) {
      p
        ..style = PaintingStyle.fill
        ..color = c;
      canvas.drawPath(path, p);
    }

    void circle(double x, double y, double rr, Color c) {
      p
        ..style = PaintingStyle.fill
        ..color = c;
      canvas.drawCircle(Offset(x * w, y * h), rr * h, p);
    }

    void house(double x, double base, double s, {Color roof = _roof, bool hanok = false}) {
      rect(x - s / 2, base - s * 0.7, s, s * 0.7, _wall, rad: 2);
      final roofPath = Path();
      if (hanok) {
        roofPath
          ..moveTo((x - s * 0.75) * w, (base - s * 0.62) * h)
          ..quadraticBezierTo(x * w, (base - s * 1.15) * h, (x + s * 0.75) * w, (base - s * 0.62) * h)
          ..lineTo((x + s * 0.55) * w, (base - s * 0.72) * h)
          ..lineTo((x - s * 0.55) * w, (base - s * 0.72) * h)
          ..close();
      } else {
        roofPath
          ..moveTo((x - s * 0.62) * w, (base - s * 0.66) * h)
          ..lineTo(x * w, (base - s * 1.1) * h)
          ..lineTo((x + s * 0.62) * w, (base - s * 0.66) * h)
          ..close();
      }
      fillPath(roofPath, roof);
      outline(roofPath, width: 1.5);
      rect(x - s * 0.12, base - s * 0.34, s * 0.24, s * 0.34, const Color(0xFF9C7B5B), rad: 2);
    }

    void tree(double x, double base, double s) {
      rect(x - s * 0.06, base - s * 0.45, s * 0.12, s * 0.45, const Color(0xFF8B6A4A), rad: 2);
      circle(x, base - s * 0.6, s * 0.32, const Color(0xFF6DAF5E));
    }

    void tower(double x, double base, double bw, double bh, Color c) {
      rect(x - bw / 2, base - bh, bw, bh, c, rad: 3);
      for (var yy = base - bh + 0.04; yy < base - 0.04; yy += 0.07) {
        for (var xx = x - bw / 2 + 0.015; xx < x + bw / 2 - 0.03; xx += 0.035) {
          rect(xx, yy, 0.018, 0.035, const Color(0xFFFFF6D8), rad: 1);
        }
      }
    }

    void mountains(double base, Color c, {int n = 3, double height = 0.45}) {
      for (var i = 0; i < n; i++) {
        final cx = j((i + 0.5) / n);
        final path = Path()
          ..moveTo((cx - 0.3) * w, base * h)
          ..lineTo(cx * w, (base - height * (0.75 + r.nextDouble() * 0.3)) * h)
          ..lineTo((cx + 0.3) * w, base * h)
          ..close();
        fillPath(path, Color.lerp(c, Colors.black, i * 0.06)!);
        outline(path, width: 1.2);
      }
    }

    void sea(double top) {
      rect(0, top, 1, 1 - top, _sea, rad: 0);
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white70;
      for (var i = 0; i < 4; i++) {
        final y = (top + 0.08 + i * 0.07) * h;
        final path = Path()..moveTo(0, y);
        for (var x = 0.0; x <= w; x += w / 8) {
          path.quadraticBezierTo(x + w / 16, y - 5, x + w / 8, y);
        }
        canvas.drawPath(path, p);
      }
      p.style = PaintingStyle.fill;
    }

    void boat(double x, double y, double s) {
      final hull = Path()
        ..moveTo((x - s) * w, y * h)
        ..lineTo((x + s) * w, y * h)
        ..lineTo((x + s * 0.7) * w, (y + s * 0.5) * h)
        ..lineTo((x - s * 0.7) * w, (y + s * 0.5) * h)
        ..close();
      fillPath(hull, const Color(0xFFE07A5F));
      outline(hull, width: 1.2);
      rect(x - 0.005, y - s * 1.2, 0.01, s * 1.2, _line, rad: 0);
    }

    void paddy(double top, double bottom) {
      rect(0, top, 1, bottom - top, const Color(0xFFD8E8A0), rad: 0);
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF9DBB5A);
      for (var x = 0.05; x < 1; x += 0.08) {
        canvas.drawLine(Offset(x * w, top * h), Offset((x - 0.04) * w, bottom * h), p);
      }
      canvas.drawLine(Offset(0, (top + bottom) / 2 * h), Offset(w, (top + bottom) / 2 * h), p);
      p.style = PaintingStyle.fill;
    }

    void person(double x, double base, double s, Color c) {
      circle(x, base - s * 0.85, s * 0.18, const Color(0xFFE8C9A8));
      final body = Path()
        ..moveTo((x - s * 0.22) * w, base * h)
        ..lineTo((x - s * 0.16) * w, (base - s * 0.62) * h)
        ..lineTo((x + s * 0.16) * w, (base - s * 0.62) * h)
        ..lineTo((x + s * 0.22) * w, base * h)
        ..close();
      fillPath(body, c);
    }

    void topMap() {
      rect(0, 0, 1, 1, const Color(0xFFEAF3DC), rad: 0);
      rect(0, 0.46, 1, 0.08, _road, rad: 0);
      rect(0.46, 0, 0.08, 1, _road, rad: 0);
      for (var i = 0; i < 6; i++) {
        rect(j(0.1 + (i % 3) * 0.3), j(0.12 + (i ~/ 3) * 0.55), 0.12, 0.14, const Color(0xFFD9D3C7), rad: 3);
      }
      final river = Path()
        ..moveTo(0, 0.82 * h)
        ..quadraticBezierTo(0.35 * w, 0.7 * h, 0.6 * w, 0.88 * h)
        ..quadraticBezierTo(0.8 * w, 1.0 * h, w, 0.9 * h);
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05 * h
        ..color = _sea;
      canvas.drawPath(river, p);
      p.style = PaintingStyle.fill;
    }

    void compassRose(double x, double y, double s) {
      circle(x, y, s, Colors.white);
      final n = Path()
        ..moveTo(x * w, (y - s) * h)
        ..lineTo((x + s * 0.25) * w, y * h)
        ..lineTo((x - s * 0.25) * w, y * h)
        ..close();
      fillPath(n, const Color(0xFFC0392B));
      final sPath = Path()
        ..moveTo(x * w, (y + s) * h)
        ..lineTo((x + s * 0.25) * w, y * h)
        ..lineTo((x - s * 0.25) * w, y * h)
        ..close();
      fillPath(sPath, _line);
    }

    // 하늘·땅 기본
    switch (scene) {
      case MidSocScene.townMap:
      case MidSocScene.symbolMap:
        topMap();
        if (scene == MidSocScene.symbolMap) {
          for (var i = 0; i < 5; i++) {
            final x = j(0.15 + i * 0.17);
            final y = j(i.isEven ? 0.3 : 0.7);
            p
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = _line;
            canvas.drawCircle(Offset(x * w, y * h), 0.05 * h, p);
            p.style = PaintingStyle.fill;
          }
        }
        compassRose(0.9, 0.16, 0.1);
        return;
      case MidSocScene.compass:
        rect(0, 0, 1, 1, _sky, rad: 0);
        rect(0, 0.7, 1, 0.3, _grass, rad: 0);
        compassRose(0.5, 0.42, 0.26);
        tree(j(0.12), 0.85, 0.22);
        house(j(0.85), 0.86, 0.18);
        return;
      case MidSocScene.contour:
        rect(0, 0, 1, 1, const Color(0xFFEEF5E4), rad: 0);
        for (var i = 6; i >= 1; i--) {
          final rr = i * 0.07;
          final cx = 0.4 + 0.5 * rr;
          final rr2 = Rect.fromCenter(center: Offset(cx * w, 0.48 * h), width: rr * 2 * w, height: rr * 1.6 * h);
          p
            ..style = PaintingStyle.fill
            ..color = Color.lerp(const Color(0xFFC8E3A8), const Color(0xFFA0703E), (7 - i) / 7)!;
          canvas.drawOval(rr2, p);
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..color = const Color(0xFF7A5230);
          canvas.drawOval(rr2, p);
        }
        p.style = PaintingStyle.fill;
        return;
      case MidSocScene.koreaMap:
      case MidSocScene.worldMap:
      case MidSocScene.worldGrid:
      case MidSocScene.worldRelief:
        MidSocMapPainter(scene).paint(canvas, size);
        return;
      case MidSocScene.climateChart:
        // 기후 그래프 모양(막대 = 강수량, 꺾은선 = 기온). 글자·숫자·눈금 값 없음.
        rect(0, 0, 1, 1, const Color(0xFFF7F4EC), rad: 0);
        rect(0.1, 0.1, 0.8, 0.78, Colors.white, rad: 6);
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFFD8D2C4);
        for (var k = 1; k < 4; k++) {
          canvas.drawLine(Offset(0.1 * w, (0.1 + k * 0.195) * h), Offset(0.9 * w, (0.1 + k * 0.195) * h), p);
        }
        p.style = PaintingStyle.fill;
        const rain = [0.2, 0.22, 0.3, 0.38, 0.5, 0.62, 0.7, 0.66, 0.5, 0.36, 0.26, 0.2];
        const temp = [0.3, 0.34, 0.45, 0.58, 0.7, 0.8, 0.86, 0.84, 0.74, 0.6, 0.45, 0.34];
        final bw = 0.8 / 12;
        for (var m = 0; m < 12; m++) {
          final bh = rain[(m + seed) % 12] * 0.6;
          rect(0.1 + m * bw + bw * 0.15, 0.88 - bh, bw * 0.7, bh, const Color(0xFF6FA8DC), rad: 2);
        }
        final line = Path();
        for (var m = 0; m < 12; m++) {
          final pt = Offset((0.1 + (m + 0.5) * bw) * w, (0.88 - temp[m] * 0.7) * h);
          if (m == 0) {
            line.moveTo(pt.dx, pt.dy);
          } else {
            line.lineTo(pt.dx, pt.dy);
          }
        }
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFFD9534F);
        canvas.drawPath(line, p);
        p.style = PaintingStyle.fill;
        return;
      case MidSocScene.pyramid:
        // 인구 피라미드 모양(왼쪽 남, 오른쪽 여). 글자·숫자 없음.
        rect(0, 0, 1, 1, const Color(0xFFF7F4EC), rad: 0);
        const rows = 10;
        for (var i = 0; i < rows; i++) {
          final t = i / (rows - 1);
          final half = (seed.isEven ? (0.36 - t * 0.3) : (0.2 + math.sin(t * math.pi) * 0.14 - t * 0.04)).clamp(0.03, 0.4);
          final y = 0.88 - (i + 1) * 0.078;
          rect(0.5 - half, y, half - 0.01, 0.066, const Color(0xFF6FA8DC), rad: 2);
          rect(0.51, y, half - 0.01, 0.066, const Color(0xFFE8918C), rad: 2);
        }
        rect(0.497, 0.06, 0.006, 0.82, _line, rad: 0);
        return;
      case MidSocScene.supplyDemand:
        // 수요·공급 곡선 모양(파랑 = 오른쪽 아래로, 빨강 = 오른쪽 위로). 글자·숫자·눈금 값·화살표 없음.
        rect(0, 0, 1, 1, const Color(0xFFF7F4EC), rad: 0);
        rect(0.12, 0.08, 0.76, 0.82, Colors.white, rad: 6);
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFFE4DED0);
        for (var k = 1; k < 4; k++) {
          canvas.drawLine(Offset(0.2 * w, (0.14 + k * 0.17) * h), Offset(0.84 * w, (0.14 + k * 0.17) * h), p);
        }
        p
          ..strokeWidth = 2.4
          ..color = _line;
        canvas.drawLine(Offset(0.2 * w, 0.14 * h), Offset(0.2 * w, 0.82 * h), p);
        canvas.drawLine(Offset(0.2 * w, 0.82 * h), Offset(0.84 * w, 0.82 * h), p);
        final demand = Path()
          ..moveTo(0.26 * w, 0.2 * h)
          ..quadraticBezierTo(0.46 * w, 0.58 * h, 0.8 * w, 0.74 * h);
        final supply = Path()
          ..moveTo(0.26 * w, 0.74 * h)
          ..quadraticBezierTo(0.5 * w, 0.62 * h, 0.8 * w, 0.2 * h);
        p
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF3A78B5);
        canvas.drawPath(demand, p);
        p.color = const Color(0xFFD0574F);
        canvas.drawPath(supply, p);
        p
          ..style = PaintingStyle.fill
          ..strokeCap = StrokeCap.butt;
        return;
      case MidSocScene.econChart:
        // 경제 지표 모양(막대 + 물결선). 글자·숫자 없음.
        rect(0, 0, 1, 1, const Color(0xFFF7F4EC), rad: 0);
        rect(0.1, 0.1, 0.8, 0.78, Colors.white, rad: 6);
        const bars = [0.22, 0.28, 0.33, 0.31, 0.4, 0.46, 0.44, 0.52, 0.58, 0.62];
        for (var m = 0; m < bars.length; m++) {
          final bh = bars[(m + seed) % bars.length] * 0.9;
          rect(0.14 + m * 0.074, 0.86 - bh, 0.05, bh, const Color(0xFF9FC5E8), rad: 2);
        }
        final wave = Path();
        for (var i = 0; i <= 40; i++) {
          final t = i / 40;
          final x = (0.14 + t * 0.72) * w;
          final y = (0.42 - math.sin(t * math.pi * 3 + seed) * 0.12 - t * 0.08) * h;
          if (i == 0) {
            wave.moveTo(x, y);
          } else {
            wave.lineTo(x, y);
          }
        }
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFF6A4C93);
        canvas.drawPath(wave, p);
        p.style = PaintingStyle.fill;
        return;
      default:
        break;
    }

    final skyColor = switch (scene) {
      MidSocScene.festival => const Color(0xFF2E3A66),
      MidSocScene.desert => const Color(0xFFFBE7C0),
      MidSocScene.polar || MidSocScene.tundra => const Color(0xFFD6E9F5),
      MidSocScene.savanna || MidSocScene.mediterranean => const Color(0xFFFFF1D6),
      MidSocScene.home || MidSocScene.family || MidSocScene.museum || MidSocScene.meeting || MidSocScene.bank || MidSocScene.digital ||
          MidSocScene.printing || MidSocScene.ballot =>
        const Color(0xFFF6EEDF),
      _ => _sky,
    };
    rect(0, 0, 1, 1, skyColor, rad: 0);

    switch (scene) {
      case MidSocScene.town:
        rect(0, 0.7, 1, 0.3, _grass, rad: 0);
        rect(0, 0.82, 1, 0.08, _road, rad: 0);
        for (var i = 0; i < 4; i++) {
          if (i.isEven) {
            house(j(0.12 + i * 0.25), 0.72, 0.18);
          } else {
            tree(j(0.12 + i * 0.25), 0.72, 0.22);
          }
        }
      case MidSocScene.mountain:
        mountains(0.78, _mount, n: 3, height: 0.55);
        rect(0, 0.78, 1, 0.22, _grass, rad: 0);
        house(j(0.2), 0.9, 0.14);
        for (var i = 0; i < 3; i++) {
          tree(j(0.55 + i * 0.13), 0.92, 0.16);
        }
      case MidSocScene.plain:
        mountains(0.5, const Color(0xFFA9C9A0), n: 2, height: 0.18);
        paddy(0.5, 1.0);
        house(j(0.85), 0.62, 0.12);
      case MidSocScene.coast:
      case MidSocScene.fishVillage:
        rect(0, 0.45, 1, 0.13, _sand, rad: 0);
        sea(0.58);
        boat(j(0.62), 0.7, 0.07);
        boat(j(0.3), 0.82, 0.05);
        house(j(0.18), 0.5, 0.12);
        house(j(0.4), 0.5, 0.1, roof: const Color(0xFF4F7CAC));
      case MidSocScene.oldVillage:
        mountains(0.62, _mount, n: 2, height: 0.3);
        rect(0, 0.62, 1, 0.38, const Color(0xFFE6D7A8), rad: 0);
        for (var i = 0; i < 3; i++) {
          house(j(0.18 + i * 0.32), 0.85, 0.2, roof: const Color(0xFFB9A26A), hanok: i == 1);
        }
      case MidSocScene.heritage:
        rect(0, 0.72, 1, 0.28, _grass, rad: 0);
        rect(0, 0.5, 1, 0.24, const Color(0xFFCFC4B0), rad: 0);
        for (var x = 0.0; x < 1; x += 0.08) {
          rect(x, 0.45, 0.05, 0.06, const Color(0xFFCFC4B0), rad: 0);
        }
        house(0.5, 0.52, 0.3, roof: const Color(0xFF5B6470), hanok: true);
        rect(0.45, 0.6, 0.1, 0.14, const Color(0xFF7A5C3E), rad: 8);
      case MidSocScene.museum:
        rect(0.15, 0.35, 0.7, 0.5, const Color(0xFFEDE4D2), rad: 2);
        final tri = Path()
          ..moveTo(0.1 * w, 0.36 * h)
          ..lineTo(0.5 * w, 0.16 * h)
          ..lineTo(0.9 * w, 0.36 * h)
          ..close();
        fillPath(tri, const Color(0xFFD7CBB4));
        outline(tri, width: 1.5);
        for (var i = 0; i < 5; i++) {
          rect(0.2 + i * 0.14, 0.4, 0.05, 0.42, Colors.white, rad: 2);
        }
        rect(0, 0.85, 1, 0.15, const Color(0xFFCDBFA6), rad: 0);
      case MidSocScene.transport:
        rect(0, 0.62, 1, 0.38, _grass, rad: 0);
        rect(0, 0.72, 1, 0.14, _road, rad: 0);
        for (var x = 0.04; x < 1; x += 0.16) {
          rect(x, 0.785, 0.07, 0.012, Colors.white, rad: 0);
        }
        rect(j(0.2), 0.68, 0.2, 0.08, const Color(0xFF4F7CAC), rad: 8);
        circle(0.25, 0.77, 0.025, _line);
        rect(j(0.62), 0.66, 0.28, 0.09, const Color(0xFFE9C46A), rad: 10);
        rect(0, 0.88, 1, 0.02, _line, rad: 0);
      case MidSocScene.communication:
        mountains(0.8, _mount, n: 2, height: 0.35);
        rect(0, 0.8, 1, 0.2, _grass, rad: 0);
        rect(0.68, 0.3, 0.025, 0.5, _line, rad: 0);
        for (var i = 1; i <= 3; i++) {
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xFF4F7CAC);
          canvas.drawArc(Rect.fromCircle(center: Offset(0.69 * w, 0.3 * h), radius: i * 0.06 * h), -2.4, 1.6, false, p);
        }
        p.style = PaintingStyle.fill;
        house(j(0.25), 0.9, 0.16);
      case MidSocScene.city:
      case MidSocScene.society:
      case MidSocScene.bank:
        rect(0, 0.84, 1, 0.16, _road, rad: 0);
        for (var i = 0; i < 5; i++) {
          tower(j(0.1 + i * 0.2), 0.84, 0.14, 0.3 + r.nextDouble() * 0.4,
              Color.lerp(const Color(0xFF9FB4C7), const Color(0xFF6F8AA3), r.nextDouble())!);
        }
        if (scene == MidSocScene.society) {
          person(0.3, 0.98, 0.14, const Color(0xFFE76F51));
          person(0.7, 0.98, 0.14, const Color(0xFF2A9D8F));
        }
      case MidSocScene.festival:
        rect(0, 0.75, 1, 0.25, const Color(0xFF3D4A5C), rad: 0);
        circle(0.82, 0.16, 0.08, const Color(0xFFFFF1B8));
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white54;
        canvas.drawLine(Offset(0, 0.25 * h), Offset(w, 0.3 * h), p);
        p.style = PaintingStyle.fill;
        for (var i = 0; i < 7; i++) {
          circle(0.07 + i * 0.14, 0.27 + i * 0.007 + 0.04, 0.035,
              [const Color(0xFFE63946), const Color(0xFFF4A261), const Color(0xFF2A9D8F)][i % 3]);
        }
        for (var i = 0; i < 4; i++) {
          person(j(0.15 + i * 0.23), 0.92, 0.2, [const Color(0xFFE76F51), const Color(0xFF8AB17D), const Color(0xFF6D8BC9), const Color(0xFFE9C46A)][i]);
        }
      case MidSocScene.oldTools:
        rect(0, 0.6, 1, 0.4, const Color(0xFFD9C29A), rad: 0);
        circle(0.3, 0.68, 0.14, const Color(0xFF9E9A92));
        circle(0.3, 0.62, 0.12, const Color(0xFFB7B2A8));
        rect(0.6, 0.48, 0.18, 0.3, const Color(0xFF8D5B3A), rad: 30);
        rect(0.63, 0.44, 0.12, 0.06, const Color(0xFF6E4429), rad: 4);
      case MidSocScene.home:
      case MidSocScene.family:
        rect(0, 0.72, 1, 0.28, const Color(0xFFD9BF95), rad: 0);
        rect(0.62, 0.14, 0.26, 0.3, const Color(0xFFBFE0F5), rad: 4);
        rect(0.74, 0.14, 0.015, 0.3, Colors.white, rad: 0);
        rect(0.12, 0.6, 0.4, 0.06, const Color(0xFF9C7B5B), rad: 3);
        if (scene == MidSocScene.family) {
          final colors = [const Color(0xFF6D8BC9), const Color(0xFFE76F51), const Color(0xFF8AB17D), const Color(0xFFE9C46A)];
          for (var i = 0; i < 4; i++) {
            person(0.18 + i * 0.2, 0.95, i < 2 ? 0.34 : 0.24, colors[(i + seed) % 4]);
          }
        } else {
          tree(0.88, 0.78, 0.2);
        }
      case MidSocScene.publicOffice:
        rect(0, 0.82, 1, 0.18, _road, rad: 0);
        rect(0.2, 0.3, 0.6, 0.52, const Color(0xFFE3E8EE), rad: 3);
        for (var i = 0; i < 4; i++) {
          rect(0.26 + i * 0.13, 0.4, 0.08, 0.12, const Color(0xFF9FB4C7), rad: 2);
          rect(0.26 + i * 0.13, 0.6, 0.08, 0.12, const Color(0xFF9FB4C7), rad: 2);
        }
        rect(0.85, 0.18, 0.012, 0.64, _line, rad: 0);
        rect(0.862, 0.18, 0.08, 0.05, const Color(0xFF4F7CAC), rad: 1);
      case MidSocScene.meeting:
        rect(0, 0.75, 1, 0.25, const Color(0xFFD9BF95), rad: 0);
        rect(0.15, 0.58, 0.7, 0.08, const Color(0xFF9C7B5B), rad: 4);
        for (var i = 0; i < 5; i++) {
          person(0.18 + i * 0.16, 0.6, 0.22, [const Color(0xFFE76F51), const Color(0xFF8AB17D), const Color(0xFF6D8BC9), const Color(0xFFE9C46A), const Color(0xFFB07AA1)][i]);
        }
        rect(0.35, 0.12, 0.3, 0.2, Colors.white, rad: 4);
      case MidSocScene.farmVillage:
        mountains(0.48, _mount, n: 3, height: 0.25);
        paddy(0.48, 1.0);
        house(j(0.2), 0.62, 0.14);
        house(j(0.72), 0.66, 0.12);
      case MidSocScene.factory:
        rect(0, 0.78, 1, 0.22, _road, rad: 0);
        rect(0.15, 0.45, 0.6, 0.33, const Color(0xFFC9CED6), rad: 2);
        rect(0.62, 0.2, 0.08, 0.3, const Color(0xFF9A9FA8), rad: 2);
        circle(0.68, 0.14, 0.05, Colors.white);
        circle(0.74, 0.08, 0.04, Colors.white);
        rect(0.78, 0.66, 0.16, 0.1, const Color(0xFFE9C46A), rad: 6);
      case MidSocScene.market:
        rect(0, 0.78, 1, 0.22, const Color(0xFFCDBFA6), rad: 0);
        for (var i = 0; i < 3; i++) {
          final x = 0.04 + i * 0.33;
          rect(x, 0.5, 0.28, 0.28, _wall, rad: 2);
          for (var k = 0; k < 4; k++) {
            rect(x + k * 0.07, 0.4, 0.07, 0.1, k.isEven ? const Color(0xFFE63946) : Colors.white, rad: 0);
          }
          for (var k = 0; k < 3; k++) {
            circle(x + 0.06 + k * 0.08, 0.7, 0.03, [const Color(0xFFF4A261), const Color(0xFF8AB17D), const Color(0xFFE76F51)][(k + i) % 3]);
          }
        }
      case MidSocScene.digital:
        rect(0, 0.72, 1, 0.28, const Color(0xFFD9BF95), rad: 0);
        rect(0.18, 0.28, 0.4, 0.3, const Color(0xFF3D4A5C), rad: 6);
        rect(0.2, 0.31, 0.36, 0.24, const Color(0xFF8CC8E8), rad: 3);
        rect(0.68, 0.36, 0.14, 0.26, const Color(0xFF3D4A5C), rad: 8);
        rect(0.69, 0.39, 0.12, 0.2, const Color(0xFFBFE0F5), rad: 3);
      case MidSocScene.globe:
        rect(0, 0.82, 1, 0.18, const Color(0xFFD9BF95), rad: 0);
        rect(0.44, 0.76, 0.12, 0.06, const Color(0xFF8B6A4A), rad: 3);
        rect(0.485, 0.68, 0.03, 0.1, const Color(0xFF8B6A4A), rad: 1);
        circle(0.5, 0.4, 0.3, const Color(0xFF6FB3DD));
        for (final (x, y, rr) in [(0.42, 0.32, 0.1), (0.56, 0.46, 0.08), (0.6, 0.28, 0.06), (0.44, 0.52, 0.05)]) {
          circle(x, y, rr, const Color(0xFF8DBA7A));
        }
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _line;
        canvas.drawCircle(Offset(0.5 * w, 0.4 * h), 0.3 * h, p);
        p.style = PaintingStyle.fill;
      case MidSocScene.dolmen:
        mountains(0.62, _mount, n: 2, height: 0.25);
        rect(0, 0.62, 1, 0.38, _grass, rad: 0);
        rect(j(0.36), 0.5, 0.06, 0.24, const Color(0xFF9A948A), rad: 3);
        rect(j(0.58), 0.5, 0.06, 0.24, const Color(0xFF9A948A), rad: 3);
        final cap = Path()
          ..moveTo(0.28 * w, 0.52 * h)
          ..lineTo(0.34 * w, 0.4 * h)
          ..lineTo(0.68 * w, 0.38 * h)
          ..lineTo(0.74 * w, 0.5 * h)
          ..close();
        fillPath(cap, const Color(0xFFB3ADA2));
        outline(cap, width: 1.5);
        tree(j(0.12), 0.8, 0.2);
      case MidSocScene.palace:
        mountains(0.5, _mount, n: 3, height: 0.3);
        rect(0, 0.62, 1, 0.38, const Color(0xFFE6DCC6), rad: 0);
        rect(0.18, 0.58, 0.64, 0.08, const Color(0xFFCFC4B0), rad: 2);
        house(0.5, 0.6, 0.42, roof: const Color(0xFF4E5A66), hanok: true);
        for (final x in [0.36, 0.44, 0.56, 0.64]) {
          rect(x - 0.01, 0.36, 0.02, 0.24, const Color(0xFFB0413E), rad: 1);
        }
      case MidSocScene.printing:
        rect(0, 0.66, 1, 0.34, const Color(0xFFC9A57A), rad: 0);
        rect(0.12, 0.42, 0.42, 0.26, const Color(0xFF9C7B5B), rad: 4);
        for (var row = 0; row < 3; row++) {
          for (var col = 0; col < 6; col++) {
            rect(0.15 + col * 0.063, 0.45 + row * 0.075, 0.05, 0.06, const Color(0xFF6E5238), rad: 1);
          }
        }
        for (var i = 0; i < 3; i++) {
          rect(0.64, 0.6 - i * 0.07, 0.24, 0.06, [const Color(0xFFE9D8B4), const Color(0xFFD9C08E), const Color(0xFFEFE4CC)][i], rad: 2);
        }
      case MidSocScene.astronomy:
        rect(0, 0.72, 1, 0.28, _grass, rad: 0);
        rect(0.18, 0.6, 0.2, 0.14, const Color(0xFFCFC4B0), rad: 2);
        final bowl = Path()
          ..moveTo(0.16 * w, 0.46 * h)
          ..quadraticBezierTo(0.28 * w, 0.7 * h, 0.4 * w, 0.46 * h)
          ..close();
        fillPath(bowl, const Color(0xFFC79A3B));
        outline(bowl, width: 1.5);
        rect(0.6, 0.62, 0.18, 0.12, const Color(0xFFCFC4B0), rad: 2);
        rect(0.64, 0.4, 0.1, 0.22, const Color(0xFF7D8A96), rad: 3);
        circle(0.86, 0.18, 0.08, const Color(0xFFF6C85F));
      case MidSocScene.crowd:
        for (var i = 0; i < 4; i++) {
          tower(0.12 + i * 0.25, 0.62, 0.16, 0.3 + (i.isEven ? 0.08 : 0), const Color(0xFFBFC6CF));
        }
        rect(0, 0.62, 1, 0.38, _road, rad: 0);
        for (var i = 0; i < 6; i++) {
          final x = 0.1 + i * 0.16;
          person(x, 0.95, 0.26, [const Color(0xFF6D8BC9), const Color(0xFFE9C46A), const Color(0xFF8AB17D)][i % 3]);
          rect(x + 0.03, 0.56, 0.006, 0.18, _line, rad: 0);
          // 태극기를 단순하게: 흰 바탕 · 위 빨강/아래 파랑 원 · 네 귀퉁이 검은 막대
          final fx = x + 0.036;
          rect(fx, 0.56, 0.08, 0.06, Colors.white, rad: 1);
          final c = Offset((fx + 0.04) * w, 0.59 * h);
          final rr = 0.017 * h;
          p
            ..style = PaintingStyle.fill
            ..color = const Color(0xFFCD2E3A);
          canvas.drawArc(Rect.fromCircle(center: c, radius: rr), math.pi, math.pi, true, p);
          p.color = const Color(0xFF0047A0);
          canvas.drawArc(Rect.fromCircle(center: c, radius: rr), 0, math.pi, true, p);
          for (final (dx, dy) in [(0.008, 0.566), (0.062, 0.566), (0.008, 0.606), (0.062, 0.606)]) {
            rect(fx + dx, dy, 0.01, 0.008, const Color(0xFF222222), rad: 0);
          }
        }
      case MidSocScene.assembly:
        rect(0, 0.74, 1, 0.26, _grass, rad: 0);
        rect(0.18, 0.44, 0.64, 0.3, const Color(0xFFE8E4DA), rad: 2);
        circle(0.5, 0.42, 0.14, const Color(0xFF7FA6A0));
        rect(0.3, 0.4, 0.4, 0.06, const Color(0xFFE8E4DA), rad: 0);
        for (var i = 0; i < 6; i++) {
          rect(0.22 + i * 0.1, 0.48, 0.03, 0.24, const Color(0xFFCFC9BC), rad: 1);
        }
      case MidSocScene.court:
        rect(0, 0.76, 1, 0.24, _road, rad: 0);
        rect(0.2, 0.46, 0.6, 0.3, const Color(0xFFEDE4D2), rad: 2);
        final roof = Path()
          ..moveTo(0.16 * w, 0.47 * h)
          ..lineTo(0.5 * w, 0.28 * h)
          ..lineTo(0.84 * w, 0.47 * h)
          ..close();
        fillPath(roof, const Color(0xFFD8CBB3));
        outline(roof, width: 1.5);
        for (var i = 0; i < 5; i++) {
          rect(0.25 + i * 0.12, 0.5, 0.03, 0.24, const Color(0xFFCFC4B0), rad: 1);
        }
        rect(0.495, 0.1, 0.01, 0.14, _line, rad: 0);
        rect(0.4, 0.1, 0.2, 0.012, _line, rad: 0);
        circle(0.41, 0.17, 0.035, const Color(0xFFC79A3B));
        circle(0.59, 0.17, 0.035, const Color(0xFFC79A3B));
      case MidSocScene.desert:
        circle(0.82, 0.18, 0.09, const Color(0xFFF4A261));
        final dune = Path()
          ..moveTo(0, 0.7 * h)
          ..quadraticBezierTo(0.3 * w, 0.52 * h, 0.6 * w, 0.68 * h)
          ..quadraticBezierTo(0.8 * w, 0.78 * h, w, 0.6 * h)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        fillPath(dune, const Color(0xFFE9C98C));
        rect(0.14, 0.58, 0.22, 0.2, const Color(0xFFD2A86E), rad: 2);
        rect(0.22, 0.62, 0.04, 0.04, const Color(0xFF6E5238), rad: 1);
        rect(0.6, 0.46, 0.02, 0.26, const Color(0xFF8B6A4A), rad: 1);
        circle(0.61, 0.45, 0.07, const Color(0xFF6DAF5E));
      case MidSocScene.polar:
        sea(0.6);
        rect(0, 0.52, 0.55, 0.1, Colors.white, rad: 4);
        for (final (x, s) in [(0.7, 0.16), (0.86, 0.1)]) {
          final ice = Path()
            ..moveTo((x - s) * w, 0.7 * h)
            ..lineTo(x * w, (0.7 - s * 1.8) * h)
            ..lineTo((x + s) * w, 0.7 * h)
            ..close();
          fillPath(ice, const Color(0xFFF4FAFF));
          outline(ice, width: 1.2);
        }
      case MidSocScene.energy:
        rect(0, 0.7, 1, 0.3, _grass, rad: 0);
        for (final x in [0.2, 0.42]) {
          rect(x - 0.008, 0.3, 0.016, 0.42, const Color(0xFFE8E8E8), rad: 1);
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = const Color(0xFF9AA3AD);
          for (var k = 0; k < 3; k++) {
            final a = k * 2 * math.pi / 3 + 0.4;
            canvas.drawLine(Offset(x * w, 0.3 * h), Offset(x * w + math.cos(a) * 0.14 * h, 0.3 * h + math.sin(a) * 0.14 * h), p);
          }
          p.style = PaintingStyle.fill;
        }
        for (var i = 0; i < 3; i++) {
          rect(0.58 + i * 0.12, 0.6, 0.1, 0.08, const Color(0xFF2F4F7F), rad: 2);
        }
        circle(0.86, 0.16, 0.08, const Color(0xFFF6C85F));
      case MidSocScene.rainforest:
        rect(0, 0.72, 1, 0.28, const Color(0xFF5E8F4E), rad: 0);
        for (var i = 0; i < 7; i++) {
          final x = j(0.07 + i * 0.145);
          rect(x - 0.015, 0.3, 0.03, 0.45, const Color(0xFF6B4F35), rad: 2);
          circle(x, 0.28, 0.17, Color.lerp(const Color(0xFF2E7D32), const Color(0xFF66BB6A), (i % 3) / 3)!);
        }
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0xFF7FA7C9);
        for (var i = 0; i < 14; i++) {
          final x = (0.05 + i * 0.07) * w;
          canvas.drawLine(Offset(x, 0.02 * h), Offset(x - 0.02 * w, 0.12 * h), p);
        }
        p.style = PaintingStyle.fill;
      case MidSocScene.savanna:
        circle(0.84, 0.18, 0.08, const Color(0xFFF4A261));
        rect(0, 0.66, 1, 0.34, const Color(0xFFD9C27A), rad: 0);
        for (final x in [0.22, 0.62]) {
          final xx = j(x);
          rect(xx - 0.012, 0.42, 0.024, 0.26, const Color(0xFF6B4F35), rad: 1);
          final crown = Rect.fromCenter(center: Offset(xx * w, 0.4 * h), width: 0.3 * w, height: 0.1 * h);
          p.color = const Color(0xFF6E9B4A);
          canvas.drawOval(crown, p);
        }
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = const Color(0xFFB59A4E);
        for (var i = 0; i < 30; i++) {
          final x = r.nextDouble() * w;
          final y = (0.7 + r.nextDouble() * 0.28) * h;
          canvas.drawLine(Offset(x, y), Offset(x + 3, y - 10), p);
        }
        p.style = PaintingStyle.fill;
      case MidSocScene.mediterranean:
        circle(0.85, 0.16, 0.08, const Color(0xFFF6C85F));
        sea(0.72);
        final hill = Path()
          ..moveTo(0, 0.74 * h)
          ..quadraticBezierTo(0.3 * w, 0.38 * h, 0.7 * w, 0.6 * h)
          ..lineTo(0.7 * w, 0.74 * h)
          ..close();
        fillPath(hill, const Color(0xFFD7C9A2));
        for (var i = 0; i < 4; i++) {
          final x = j(0.12 + i * 0.13);
          final base = 0.68 - (i == 1 || i == 2 ? 0.08 : 0.0);
          rect(x - 0.05, base - 0.1, 0.1, 0.1, Colors.white, rad: 2);
          rect(x - 0.05, base - 0.13, 0.1, 0.03, const Color(0xFF3F7CC0), rad: 2);
          rect(x - 0.012, base - 0.07, 0.024, 0.04, const Color(0xFF3F7CC0), rad: 1);
        }
        for (var i = 0; i < 3; i++) {
          circle(j(0.78 + i * 0.07), 0.62, 0.035, const Color(0xFF8A9A5B));
        }
      case MidSocScene.tundra:
        rect(0, 0.6, 1, 0.4, const Color(0xFFB7C4A1), rad: 0);
        rect(0, 0.6, 1, 0.05, Colors.white, rad: 0);
        for (var i = 0; i < 20; i++) {
          circle(j(0.03 + i * 0.05), j(0.75 + (i % 3) * 0.07), 0.02, const Color(0xFF8DA36F));
        }
        for (var i = 0; i < 3; i++) {
          final x = j(0.28 + i * 0.22);
          final body = Rect.fromCenter(center: Offset(x * w, 0.7 * h), width: 0.1 * w, height: 0.06 * h);
          p.color = const Color(0xFF8B6E52);
          canvas.drawOval(body, p);
          rect(x - 0.04, 0.72, 0.01, 0.06, const Color(0xFF6B523C), rad: 1);
          rect(x + 0.03, 0.72, 0.01, 0.06, const Color(0xFF6B523C), rad: 1);
          // 순록 목·머리·뿔
          rect(x + 0.035, 0.64, 0.014, 0.06, const Color(0xFF8B6E52), rad: 2);
          circle(x + 0.05, 0.635, 0.025, const Color(0xFF8B6E52));
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xFF6B523C);
          canvas.drawLine(Offset((x + 0.045) * w, 0.61 * h), Offset((x + 0.03) * w, 0.55 * h), p);
          canvas.drawLine(Offset((x + 0.055) * w, 0.61 * h), Offset((x + 0.07) * w, 0.55 * h), p);
          p.style = PaintingStyle.fill;
        }
      case MidSocScene.highland:
        mountains(0.72, const Color(0xFF9AAE8A), n: 3, height: 0.5);
        for (var i = 0; i < 3; i++) {
          final cx = (i + 0.5) / 3;
          final cap = Path()
            ..moveTo((cx - 0.06) * w, 0.36 * h)
            ..lineTo(cx * w, 0.24 * h)
            ..lineTo((cx + 0.06) * w, 0.36 * h)
            ..close();
          fillPath(cap, Colors.white);
        }
        rect(0, 0.72, 1, 0.28, const Color(0xFFC8D69A), rad: 0);
        for (var k = 0; k < 4; k++) {
          rect(0, 0.74 + k * 0.06, 1, 0.012, const Color(0xFFA8B87A), rad: 0);
        }
        for (var i = 0; i < 4; i++) {
          house(j(0.14 + i * 0.2), 0.9, 0.1);
        }
      case MidSocScene.river:
        mountains(0.42, _mount, n: 2, height: 0.3);
        rect(0, 0.42, 1, 0.58, _grass, rad: 0);
        final rv = Path()
          ..moveTo(0.3 * w, 0.42 * h)
          ..quadraticBezierTo(0.1 * w, 0.6 * h, 0.45 * w, 0.68 * h)
          ..quadraticBezierTo(0.8 * w, 0.76 * h, 0.55 * w, h)
          ..lineTo(0.75 * w, h)
          ..quadraticBezierTo(0.95 * w, 0.74 * h, 0.5 * w, 0.62 * h)
          ..quadraticBezierTo(0.25 * w, 0.56 * h, 0.34 * w, 0.42 * h)
          ..close();
        fillPath(rv, _sea);
        paddy(0.82, 1.0);
      case MidSocScene.karst:
        rect(0, 0.72, 1, 0.28, _sea, rad: 0);
        for (var i = 0; i < 6; i++) {
          final x = j(0.08 + i * 0.17);
          final top = j(0.2 + (i % 3) * 0.1);
          final tower = Path()
            ..moveTo((x - 0.07) * w, 0.74 * h)
            ..quadraticBezierTo((x - 0.08) * w, top * h, x * w, top * h)
            ..quadraticBezierTo((x + 0.08) * w, top * h, (x + 0.07) * w, 0.74 * h)
            ..close();
          fillPath(tower, Color.lerp(const Color(0xFF5E8F5E), const Color(0xFF8FB58A), i / 6)!);
          outline(tower, width: 1);
        }
        boat(0.5, 0.82, 0.05);
      case MidSocScene.volcano:
        rect(0, 0.75, 1, 0.25, const Color(0xFF8DA36F), rad: 0);
        final cone = Path()
          ..moveTo(0.1 * w, 0.76 * h)
          ..lineTo(0.42 * w, 0.28 * h)
          ..lineTo(0.58 * w, 0.28 * h)
          ..lineTo(0.9 * w, 0.76 * h)
          ..close();
        fillPath(cone, const Color(0xFF7A6A5E));
        outline(cone, width: 1.4);
        rect(0.42, 0.27, 0.16, 0.03, const Color(0xFF4F8FC0), rad: 3);
        for (var i = 0; i < 4; i++) {
          circle(j(0.44 + i * 0.05), j(0.16 - i * 0.02), 0.05 + i * 0.01, const Color(0xFFBDB6AE));
        }
      case MidSocScene.quake:
        rect(0, 0.72, 1, 0.28, const Color(0xFFC8B89A), rad: 0);
        for (var i = 0; i < 3; i++) {
          final x = 0.2 + i * 0.3;
          canvas.save();
          canvas.translate(x * w, 0.72 * h);
          canvas.rotate((i - 1) * 0.08);
          canvas.translate(-x * w, -0.72 * h);
          tower(x, 0.72, 0.16, 0.36 + i * 0.06, const Color(0xFFB8C4D0));
          canvas.restore();
        }
        final crack = Path()
          ..moveTo(0.05 * w, 0.8 * h)
          ..lineTo(0.25 * w, 0.86 * h)
          ..lineTo(0.35 * w, 0.8 * h)
          ..lineTo(0.55 * w, 0.92 * h)
          ..lineTo(0.7 * w, 0.84 * h)
          ..lineTo(0.95 * w, 0.9 * h);
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFF5A4632);
        canvas.drawPath(crack, p);
        p.style = PaintingStyle.fill;
      case MidSocScene.ballot:
        // 기표소 칸막이와 투표함(글자·표시 없음).
        rect(0, 0.74, 1, 0.26, const Color(0xFFD9BF95), rad: 0);
        rect(0.08, 0.2, 0.34, 0.54, const Color(0xFFE9EEF3), rad: 4);
        rect(0.08, 0.2, 0.34, 0.08, const Color(0xFF7D8FA6), rad: 4);
        for (var i = 0; i < 4; i++) {
          rect(0.1 + i * 0.08, 0.3, 0.004, 0.42, const Color(0xFFC9D2DC), rad: 0);
        }
        rect(0.56, 0.46, 0.3, 0.28, const Color(0xFFF4F6F8), rad: 4);
        final box = Path()
          ..moveTo(0.56 * w, 0.46 * h)
          ..lineTo(0.86 * w, 0.46 * h)
          ..lineTo(0.86 * w, 0.74 * h)
          ..lineTo(0.56 * w, 0.74 * h)
          ..close();
        outline(box, width: 1.6);
        rect(0.64, 0.49, 0.14, 0.02, _line, rad: 1);
        rect(0.67, 0.3, 0.08, 0.16, Colors.white, rad: 1);
        outline(
            Path()
              ..addRect(Rect.fromLTWH(0.67 * w, 0.3 * h, 0.08 * w, 0.16 * h)),
            width: 1.2);
        person(0.5, 0.74, 0.3, const Color(0xFF6D8BC9));
      case MidSocScene.tradePort:
        // 컨테이너선과 크레인이 있는 항구(글자·국기 없음).
        sea(0.58);
        rect(0, 0.78, 1, 0.22, const Color(0xFFB9B4AA), rad: 0);
        final hull = Path()
          ..moveTo(0.1 * w, 0.6 * h)
          ..lineTo(0.66 * w, 0.6 * h)
          ..lineTo(0.6 * w, 0.74 * h)
          ..lineTo(0.15 * w, 0.74 * h)
          ..close();
        fillPath(hull, const Color(0xFF34506B));
        const boxes = [Color(0xFFE76F51), Color(0xFF2A9D8F), Color(0xFFE9C46A), Color(0xFF6D8BC9), Color(0xFFB07AA1)];
        for (var row = 0; row < 2; row++) {
          for (var i = 0; i < 6; i++) {
            rect(0.16 + i * 0.07, 0.5 - row * 0.07, 0.065, 0.065, boxes[(i + row * 2 + seed) % boxes.length], rad: 1);
          }
        }
        rect(0.56, 0.44, 0.06, 0.16, const Color(0xFFF4F6F8), rad: 2);
        rect(0.8, 0.22, 0.03, 0.56, const Color(0xFFE0A030), rad: 1);
        rect(0.66, 0.22, 0.28, 0.025, const Color(0xFFE0A030), rad: 1);
        rect(0.7, 0.245, 0.006, 0.12, _line, rad: 0);
        rect(0.685, 0.36, 0.04, 0.04, const Color(0xFF2A9D8F), rad: 1);
        for (var i = 0; i < 3; i++) {
          rect(0.86 + (i % 2) * 0.04, 0.7 - (i ~/ 2) * 0.05, 0.04, 0.05, boxes[(i + 3) % boxes.length], rad: 1);
        }
      case MidSocScene.storm:
        rect(0, 0, 1, 1, const Color(0xFF7F8FA6), rad: 0);
        sea(0.66);
        for (var k = 0; k < 3; k++) {
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = Colors.white.withValues(alpha: 0.7 - k * 0.15);
          canvas.drawArc(Rect.fromCenter(center: Offset(0.5 * w, 0.32 * h), width: (0.2 + k * 0.16) * w, height: (0.18 + k * 0.12) * h),
              k * 1.2, math.pi * 1.3, false, p);
        }
        p
          ..strokeWidth = 1.6
          ..color = const Color(0xFFDDE6F0);
        for (var i = 0; i < 24; i++) {
          final x = r.nextDouble() * w;
          final y = r.nextDouble() * 0.6 * h;
          canvas.drawLine(Offset(x, y), Offset(x - 6, y + 14), p);
        }
        p.style = PaintingStyle.fill;
        tree(0.12, 0.7, 0.2);
      default:
        rect(0, 0.7, 1, 0.3, _grass, rad: 0);
    }
  }

  @override
  bool shouldRepaint(MidSocScenePainter old) => old.scene != scene || old.seed != seed;
}

/// 지도 찍기 바탕 지도(위에서 본 모습). 장소 이름·표시점·정답 단서를 그리지 않는다.
class MidSocMapPainter extends CustomPainter {
  MidSocMapPainter(this.scene);

  final MidSocScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()..isAntiAlias = true;
    Offset o(double x, double y) => Offset(x * w, y * h);

    void compass(double x, double y, double s) {
      p.color = Colors.white;
      canvas.drawCircle(o(x, y), s * h, p);
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF6D6A73);
      canvas.drawCircle(o(x, y), s * h, p);
      p.style = PaintingStyle.fill;
      final n = Path()
        ..moveTo(x * w, (y - s * 0.9) * h)
        ..lineTo(x * w + s * h * 0.28, y * h)
        ..lineTo(x * w - s * h * 0.28, y * h)
        ..close();
      p.color = const Color(0xFFC0392B);
      canvas.drawPath(n, p);
      final sPath = Path()
        ..moveTo(x * w, (y + s * 0.9) * h)
        ..lineTo(x * w + s * h * 0.28, y * h)
        ..lineTo(x * w - s * h * 0.28, y * h)
        ..close();
      p.color = const Color(0xFF6D6A73);
      canvas.drawPath(sPath, p);
    }

    Path poly(List<(double, double)> pts) {
      final path = Path()..moveTo(pts.first.$1 * w, pts.first.$2 * h);
      for (final (x, y) in pts.skip(1)) {
        path.lineTo(x * w, y * h);
      }
      return path..close();
    }

    void land(List<(double, double)> pts, Color c) {
      final path = poly(pts);
      p
        ..style = PaintingStyle.fill
        ..color = c;
      canvas.drawPath(path, p);
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF5E7F4E);
      canvas.drawPath(path, p);
      p.style = PaintingStyle.fill;
    }

    switch (scene) {
      case MidSocScene.koreaMap:
        // 바다 · 북쪽 대륙 · 한반도 · 섬(이름·경계 표시 없이 땅 모양만)
        p.color = const Color(0xFF9CCFEA);
        canvas.drawRect(Offset.zero & size, p);
        land([(0, 0), (1, 0), (1, 0.06), (0.7, 0.1), (0.62, 0.06), (0.4, 0.03), (0.2, 0.08), (0, 0.12)], const Color(0xFFE3EBD3));
        const peninsula = [
          (0.2, 0.1), (0.4, 0.05), (0.58, 0.07), (0.66, 0.14), (0.58, 0.24), (0.55, 0.36), (0.6, 0.5), (0.62, 0.62),
          (0.6, 0.74), (0.52, 0.8), (0.4, 0.8), (0.34, 0.76), (0.33, 0.64), (0.36, 0.56), (0.32, 0.48), (0.36, 0.4),
          (0.28, 0.32), (0.3, 0.24), (0.22, 0.18),
        ];
        land(peninsula, const Color(0xFFCFE3B0));
        // 동쪽에 치우친 높은 산줄기
        final ridge = Path()
          ..moveTo(0.58 * w, 0.14 * h)
          ..quadraticBezierTo(0.5 * w, 0.3 * h, 0.56 * w, 0.46 * h)
          ..quadraticBezierTo(0.58 * w, 0.58 * h, 0.5 * w, 0.7 * h);
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.035 * h
          ..color = const Color(0xFFA9824F);
        canvas.drawPath(ridge, p);
        // 서쪽으로 흐르는 큰 강
        p
          ..strokeWidth = 2.2
          ..color = const Color(0xFF4F8FC0);
        for (final (x0, y0, x1, y1) in [(0.5, 0.28, 0.32, 0.3), (0.53, 0.44, 0.35, 0.46), (0.54, 0.6, 0.36, 0.66)]) {
          final rv = Path()
            ..moveTo(x0 * w, y0 * h)
            ..quadraticBezierTo((x0 + x1) / 2 * w, (y0 + y1) / 2 * h + 0.04 * h, x1 * w, y1 * h);
          canvas.drawPath(rv, p);
        }
        p.style = PaintingStyle.fill;
        // 섬
        p.color = const Color(0xFFCFE3B0);
        canvas.drawOval(Rect.fromCenter(center: o(0.38, 0.9), width: 0.09 * w, height: 0.04 * h), p);
        canvas.drawCircle(o(0.76, 0.54), 0.012 * h, p);
        canvas.drawCircle(o(0.855, 0.58), 0.006 * h, p);
        canvas.drawCircle(o(0.865, 0.586), 0.006 * h, p);
        for (final (x, y) in [(0.3, 0.7), (0.28, 0.6), (0.45, 0.84), (0.5, 0.83)]) {
          canvas.drawCircle(o(x, y), 0.007 * h, p);
        }
        compass(0.1, 0.88, 0.07);
      case MidSocScene.worldMap:
        // 대서양 가운데 세계 지도: 대륙 모양 · 적도(점선)만, 이름 없음
        p.color = const Color(0xFF9CCFEA);
        canvas.drawRect(Offset.zero & size, p);
        const green = Color(0xFFCFE3B0);
        land([(0.08, 0.15), (0.2, 0.08), (0.33, 0.1), (0.32, 0.2), (0.26, 0.3), (0.24, 0.4), (0.2, 0.44), (0.16, 0.36), (0.1, 0.3), (0.06, 0.22)], green);
        land([(0.33, 0.04), (0.4, 0.03), (0.41, 0.1), (0.35, 0.12)], const Color(0xFFF4FAFF));
        land([(0.24, 0.48), (0.32, 0.5), (0.37, 0.58), (0.34, 0.7), (0.3, 0.8), (0.27, 0.84), (0.26, 0.72), (0.23, 0.6)], green);
        land([(0.44, 0.14), (0.5, 0.1), (0.56, 0.12), (0.56, 0.26), (0.5, 0.3), (0.45, 0.27), (0.43, 0.2)], green);
        land([(0.44, 0.34), (0.52, 0.32), (0.6, 0.36), (0.62, 0.46), (0.58, 0.6), (0.55, 0.72), (0.5, 0.72), (0.48, 0.58), (0.43, 0.46)], const Color(0xFFE6D59A));
        land([(0.56, 0.1), (0.7, 0.06), (0.86, 0.08), (0.9, 0.16), (0.86, 0.26), (0.82, 0.38), (0.74, 0.44), (0.68, 0.4), (0.64, 0.34), (0.58, 0.3), (0.56, 0.22)], green);
        land([(0.78, 0.62), (0.86, 0.6), (0.9, 0.66), (0.88, 0.76), (0.8, 0.76), (0.76, 0.7)], const Color(0xFFE6D59A));
        land([(0, 0.9), (0.2, 0.87), (0.4, 0.89), (0.6, 0.86), (0.8, 0.89), (1, 0.87), (1, 1), (0, 1)], const Color(0xFFF4FAFF));
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFFB0413E);
        for (var x = 0.0; x < 1; x += 0.04) {
          canvas.drawLine(o(x, 0.5), o(x + 0.02, 0.5), p);
        }
        p.style = PaintingStyle.fill;
        compass(0.94, 0.86, 0.06);
      case MidSocScene.worldGrid:
      case MidSocScene.worldRelief:
        // 세계 지도(동경 20° 중심): 대륙 모양만, 이름·국경 없음.
        p.color = const Color(0xFF9CCFEA);
        canvas.drawRect(Offset.zero & size, p);
        if (scene == MidSocScene.worldGrid) {
          // 30° 간격 경선·위선(얇은 선)
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = const Color(0x667A9CB8);
          for (var lon = -150; lon <= 180; lon += 30) {
            final (x, _) = midSocWorldXY(lon.toDouble(), 0);
            canvas.drawLine(o(x, 0), o(x, 1), p);
          }
          for (var lat = -60; lat <= 60; lat += 30) {
            final (_, y) = midSocWorldXY(0, lat.toDouble());
            canvas.drawLine(o(0, y), o(1, y), p);
          }
          p.style = PaintingStyle.fill;
        }
        for (final pts in kMidSocWorldLands.values) {
          land(pts, scene == MidSocScene.worldRelief ? const Color(0xFFD3E4B5) : const Color(0xFFCFE3B0));
        }
        if (scene == MidSocScene.worldRelief) {
          p
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 0.022 * h
            ..color = const Color(0xFFA9824F);
          for (final pts in kMidSocWorldRanges.values) {
            final path = Path()..moveTo(pts.first.$1 * w, pts.first.$2 * h);
            for (final (x, y) in pts.skip(1)) {
              path.lineTo(x * w, y * h);
            }
            canvas.drawPath(path, p);
          }
          p
            ..style = PaintingStyle.fill
            ..strokeCap = StrokeCap.butt;
        } else {
          // 적도·본초자오선·180° 경선: 같은 모양 점선(이름 없음)
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = const Color(0xFFB0413E);
          final (_, eqY) = midSocWorldXY(0, 0);
          for (var x = 0.0; x < 1; x += 0.03) {
            canvas.drawLine(o(x, eqY), o(x + 0.015, eqY), p);
          }
          for (final lon in [0.0, 180.0]) {
            final (lx, _) = midSocWorldXY(lon, 0);
            for (var y = 0.0; y < 1; y += 0.04) {
              canvas.drawLine(o(lx, y), o(lx, y + 0.02), p);
            }
          }
          p.style = PaintingStyle.fill;
        }
        compass(0.05, 0.9, 0.06);
      case MidSocScene.contour:
        p.color = const Color(0xFFEEF5E4);
        canvas.drawRect(Offset.zero & size, p);
        // 강(오른쪽 아래)
        final river = Path()
          ..moveTo(0.58 * w, h)
          ..quadraticBezierTo(0.8 * w, 0.82 * h, w, 0.78 * h);
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.06 * h
          ..color = const Color(0xFF8CC8E8);
        canvas.drawPath(river, p);
        // 등고선: 서쪽(왼쪽)은 촘촘, 동쪽(오른쪽)은 넓게.
        for (var i = 8; i >= 1; i--) {
          final r = i * 0.06;
          final cx = 0.33 + 0.6 * r;
          final rect = Rect.fromLTRB((cx - r) * w, (0.42 - r * 0.75) * h, (cx + r) * w, (0.42 + r * 0.75) * h);
          p
            ..style = PaintingStyle.fill
            ..color = Color.lerp(const Color(0xFFCFE6B0), const Color(0xFF9C6A3A), (8 - i) / 8)!;
          canvas.drawOval(rect, p);
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = const Color(0xFF6E4A2A);
          canvas.drawOval(rect, p);
        }
        p.style = PaintingStyle.fill;
        compass(0.92, 0.12, 0.08);
      case MidSocScene.mountain:
        // 산(왼쪽 위) · 들(가운데) · 모래·바다(오른쪽) · 강(위쪽 가운데 → 바다)
        p.color = const Color(0xFFDCEBC4);
        canvas.drawRect(Offset.zero & size, p);
        p.color = const Color(0xFFF1DDA8);
        canvas.drawRect(Rect.fromLTRB(0.78 * w, 0, w, h), p);
        p.color = const Color(0xFF8CC8E8);
        canvas.drawRect(Rect.fromLTRB(0.9 * w, 0, w, h), p);
        for (final (x, y) in [(0.12, 0.2), (0.24, 0.14), (0.2, 0.34), (0.33, 0.28)]) {
          final m = Path()
            ..moveTo((x - 0.07) * w, (y + 0.08) * h)
            ..lineTo(x * w, (y - 0.08) * h)
            ..lineTo((x + 0.07) * w, (y + 0.08) * h)
            ..close();
          p.color = const Color(0xFF7FA86A);
          canvas.drawPath(m, p);
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = const Color(0xFF4E6B40);
          canvas.drawPath(m, p);
          p.style = PaintingStyle.fill;
        }
        // 넓은 들(논 무늬)
        p.color = const Color(0xFFD3E59A);
        canvas.drawRect(Rect.fromLTRB(0.3 * w, 0.48 * h, 0.72 * w, 0.78 * h), p);
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFF9DBB5A);
        for (var x = 0.33; x < 0.72; x += 0.05) {
          canvas.drawLine(o(x, 0.48), o(x, 0.78), p);
        }
        canvas.drawLine(o(0.3, 0.63), o(0.72, 0.63), p);
        // 강
        final river = Path()
          ..moveTo(0.46 * w, 0)
          ..quadraticBezierTo(0.62 * w, 0.18 * h, 0.58 * w, 0.32 * h)
          ..quadraticBezierTo(0.7 * w, 0.46 * h, 0.9 * w, 0.42 * h);
        p
          ..strokeWidth = 0.035 * h
          ..color = const Color(0xFF6FB3DD);
        canvas.drawPath(river, p);
        p.style = PaintingStyle.fill;
        compass(0.08, 0.88, 0.08);
      default:
        // 고장 지도: 큰 길 십자 · 작은 건물 · 강
        p.color = const Color(0xFFEAF3DC);
        canvas.drawRect(Offset.zero & size, p);
        p.color = const Color(0xFFCAC5BB);
        canvas.drawRect(Rect.fromLTRB(0, 0.47 * h, w, 0.53 * h), p);
        canvas.drawRect(Rect.fromLTRB(0.47 * w, 0, 0.53 * w, h), p);
        p.color = const Color(0xFFD9D3C7);
        for (final (x, y) in [(0.12, 0.12), (0.7, 0.12), (0.12, 0.68), (0.72, 0.72), (0.3, 0.3), (0.62, 0.32)]) {
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * w, y * h, 0.12 * w, 0.1 * h), const Radius.circular(3)), p);
        }
        final river = Path()
          ..moveTo(0, 0.92 * h)
          ..quadraticBezierTo(0.4 * w, 0.84 * h, w, 0.95 * h);
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.04 * h
          ..color = const Color(0xFF8CC8E8);
        canvas.drawPath(river, p);
        p.style = PaintingStyle.fill;
        compass(0.9, 0.14, 0.09);
    }
  }

  @override
  bool shouldRepaint(MidSocMapPainter old) => old.scene != scene;
}
