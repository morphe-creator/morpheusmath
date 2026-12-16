/// 장면 일러스트 CustomPainter 모음. 디자인 좌표계 160 x 100.
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/models.dart';
import 'painter_kit.dart';

part 'scenes_more.dart';

const double kSceneW = 160;
const double kSceneH = 100;

/// 비율(1.6:1)을 지켜 주어진 영역 안에 일러스트를 그리는 위젯.
class SceneArt extends StatelessWidget {
  const SceneArt({super.key, required this.scene, this.variant = ArtVariant.normal, this.mood, this.radius = 20, this.semanticLabel, this.overlay});
  final ArtScene scene;
  final ArtVariant variant;
  final Mood? mood;
  final double radius;
  final String? semanticLabel;

  /// 그림 위(그림 영역 기준)에 얹는 위젯 — 말풍선 등
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      var w = c.maxWidth.isFinite ? c.maxWidth : 480.0;
      var h = c.maxHeight.isFinite ? c.maxHeight : w / 1.6;
      final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
      final boxAspect = h > 0 ? w / h : 1.6;
      // 태블릿에서 그림 칸이 정사각에 가까우면 세로를 채우도록 살짝 잘라 넣는다.
      final cover = tablet && c.maxHeight.isFinite && boxAspect < 1.45;
      if (cover) {
        return Semantics(
          label: semanticLabel,
          image: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: SizedBox(
              width: c.maxWidth,
              height: c.maxHeight,
              child: Stack(fit: StackFit.expand, children: [
                FittedBox(
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: kSceneW,
                    height: kSceneH,
                    child: CustomPaint(painter: ScenePainter(scene, variant, mood), isComplex: true, willChange: false),
                  ),
                ),
                if (overlay != null) overlay!,
              ]),
            ),
          ),
        );
      }
      if (w / h > 1.6) {
        w = h * 1.6;
      } else {
        h = w / 1.6;
      }
      return Center(
        child: Semantics(
          label: semanticLabel,
          image: true,
          child: SizedBox(
            width: w,
            height: h,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Stack(fit: StackFit.expand, children: [
                CustomPaint(painter: ScenePainter(scene, variant, mood), isComplex: true, willChange: false),
                if (overlay != null) overlay!,
              ]),
            ),
          ),
        ),
      );
    });
  }
}

class ScenePainter extends CustomPainter {
  ScenePainter(this.scene, this.variant, this.mood);
  final ArtScene scene;
  final ArtVariant variant;
  final Mood? mood;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / kSceneW, size.height / kSceneH);
    canvas.clipRect(const Rect.fromLTWH(0, 0, kSceneW, kSceneH));
    final k = Kit(canvas);
    switch (scene) {
      case ArtScene.meadow:
        _meadow(k, canvas);
      case ArtScene.rain:
        _rain(k, canvas);
      case ArtScene.picnic:
        _picnic(k, canvas);
      case ArtScene.squirrelEat:
        _squirrelEat(k, canvas);
      case ArtScene.squirrelSad:
        _squirrelSad(k, canvas);
      case ArtScene.squirrelComforted:
        _squirrelComforted(k, canvas);
      case ArtScene.rainbowBunny:
        _rainbowBunny(k, canvas);
      case ArtScene.rainbowDance:
        _rainbowDance(k, canvas);
      case ArtScene.bearLost:
        _bearLost(k, canvas);
      case ArtScene.bearGuided:
        _bearGuided(k, canvas);
      case ArtScene.signFork:
        _signFork(k, canvas);
      case ArtScene.chestnuts:
        _chestnuts(k, canvas);
      case ArtScene.flowerField:
        _flowerField(k, canvas);
      case ArtScene.morningGate:
        _morningGate(k, canvas);
      case ArtScene.forestElder:
        _forestElder(k, canvas);
      case ArtScene.thanksGift:
        _thanksGift(k, canvas);
      case ArtScene.schoolGate:
        _schoolGate(k, canvas);
      case ArtScene.classroom:
        _classroom(k, canvas);
      case ArtScene.letterBlocks:
        _letterBlocks(k, canvas);
      case ArtScene.wordTable:
        _wordTable(k, canvas);
      case ArtScene.pond:
        _pond(k, canvas);
      case ArtScene.moonNight:
        _moonNight(k, canvas);
      case ArtScene.birthday:
        _birthday(k, canvas);
      case ArtScene.mailbox:
        _mailbox(k, canvas);
      case ArtScene.stage:
        _stage(k, canvas);
      case ArtScene.playground:
        _playground(k, canvas);
      case ArtScene.snowDay:
        _snowDay(k, canvas);
      case ArtScene.seedGarden:
        _seedGarden(k, canvas);
      case ArtScene.bookCorner:
        _bookCorner(k, canvas);
      case ArtScene.towerFall:
        _towerFall(k, canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ScenePainter old) => old.scene != scene || old.variant != variant || old.mood != mood;

  // ───── 배경 부품 ─────
  void _sky(Canvas c, Color top, Color bottom) {
    c.drawRect(
      const Rect.fromLTWH(0, 0, kSceneW, kSceneH),
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, bottom]).createShader(const Rect.fromLTWH(0, 0, kSceneW, kSceneH)),
    );
  }

  void _hill(Canvas c, double y, double amp, Color col, {double phase = 0, double freq = 1}) {
    final p = Path()..moveTo(0, kSceneH);
    p.lineTo(0, y);
    for (var x = 0.0; x <= kSceneW + 4; x += 4) {
      p.lineTo(x, y + math.sin(x / kSceneW * math.pi * 2 * freq + phase) * amp);
    }
    p.lineTo(kSceneW, kSceneH);
    p.close();
    c.drawPath(p, Paint()..color = col);
  }

  void _sun(Kit k, Canvas c, Offset p, double r) {
    c.drawCircle(p, r * 1.6, Paint()..color = const Color(0x33FFE08A));
    c.drawCircle(p, r * 1.25, Paint()..color = const Color(0x44FFE08A));
    c.drawCircle(p, r, Paint()..color = const Color(0xFFFFD45E));
  }

  void _tree(Kit k, double x, double y, double s, {Color leaf = const Color(0xFF5FAE5B), bool apples = false}) {
    k.rrect(Rect.fromLTWH(x - 2.2 * s, y - 16 * s, 4.4 * s, 16 * s), 1.4 * s, const Color(0xFF9A6A43), w: 0.6);
    k.circle(Offset(x - 7 * s, y - 21 * s), 8.5 * s, leaf, w: 0.6);
    k.circle(Offset(x + 7 * s, y - 21 * s), 8.5 * s, leaf, w: 0.6);
    k.circle(Offset(x, y - 28 * s), 10 * s, leaf, w: 0.6);
    k.circle(Offset(x, y - 20 * s), 9 * s, leaf, w: 0.6);
    if (apples) {
      for (final o in const [Offset(-6, -22), Offset(5, -26), Offset(7, -18)]) {
        k.circle(Offset(x + o.dx * s, y + o.dy * s), 1.5 * s, const Color(0xFFEA5A4A), w: 0.4);
      }
    }
  }

  void _flowers(Kit k, List<Offset> pts, {double s = 1}) {
    const cols = [Color(0xFFFF8FB1), Color(0xFFFFD45E), Color(0xFFFFFFFF), Color(0xFFB69CFF)];
    for (var i = 0; i < pts.length; i++) {
      final p = pts[i];
      k.line(p, p + Offset(0, 3.2 * s), const Color(0xFF3F8F44), 0.5);
      for (var a = 0; a < 5; a++) {
        final ang = a * math.pi * 2 / 5;
        k.circle(p + Offset(math.cos(ang), math.sin(ang)) * 1.3 * s, 1.0 * s, cols[i % cols.length], ink: false);
      }
      k.circle(p, 0.8 * s, const Color(0xFFFFB400), ink: false);
    }
  }

  void _tufts(Kit k, List<Offset> pts) {
    for (final p in pts) {
      for (final d in [-1.6, 0.0, 1.6]) {
        k.line(p + Offset(d, 0), p + Offset(d * 1.6, -3.2), const Color(0xFF3F8F44), 0.7);
      }
    }
  }

  // ───── 풀밭 ─────
  void _meadowBg(Kit k, Canvas c) {
    _sky(c, const Color(0xFF9ADCF7), const Color(0xFFE6F7FF));
    _sun(k, c, const Offset(138, 18), 8);
    k.cloud(const Offset(30, 18), 1.1);
    k.cloud(const Offset(88, 10), 0.8);
    _hill(c, 52, 4, const Color(0xFFA9DD8A), phase: 0.6);
    _tree(k, 24, 60, 0.9, apples: true);
    _tree(k, 136, 58, 1.1);
    _hill(c, 64, 3, const Color(0xFF87CF6A), phase: 2.2, freq: 1.4);
    _hill(c, 78, 3, const Color(0xFF6DBE57), phase: 4, freq: 1.1);
    _flowers(k, const [Offset(14, 82), Offset(40, 90), Offset(72, 86), Offset(110, 92), Offset(146, 84), Offset(128, 72), Offset(52, 72)]);
    _tufts(k, const [Offset(8, 94), Offset(60, 96), Offset(100, 80), Offset(150, 95), Offset(30, 76)]);
  }

  void _meadow(Kit k, Canvas c) {
    _meadowBg(k, c);
    switch (variant) {
      case ArtVariant.crawl:
        // 거북이 등딱지를 쓴 토끼가 엉금엉금
        k.bunny(const Offset(76, 90), 1.6, Mood.confused, shell: true, lift: 0);
        k.sparkle(const Offset(44, 60), 2.4, const Color(0x00FFFFFF));
        for (final d in [0.0, 1.0, 2.0]) {
          k.line(Offset(40 - d * 5, 86 + d * 2), Offset(30 - d * 5, 86 + d * 2), const Color(0x88FFFFFF), 1);
        }
        _bubbleDots(k, const Offset(104, 56));
      case ArtVariant.stroll:
        // 사자 갈기 + 선글라스, 느긋하게 어슬렁
        _mane(k, const Offset(76, 52), 1.5);
        k.bunny(const Offset(76, 90), 1.7, Mood.smile, shades: true);
        _bubbleDots(k, const Offset(108, 54));
      default:
        // 깡충깡충: 점프 + 궤적
        final dash = Paint()
          ..color = const Color(0xAAFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..strokeCap = StrokeCap.round;
        for (final x in [22.0, 40.0, 58.0]) {
          final p = Path()..moveTo(x, 92)..quadraticBezierTo(x + 9, 66, x + 18, 92);
          c.drawPath(p, dash);
        }
        k.bunny(const Offset(84, 90), 1.55, Mood.cheer, lift: 9, tilt: -0.2, hopPose: true);
        k.sparkle(const Offset(112, 56), 2.6, const Color(0xFFFFD45E));
        k.sparkle(const Offset(58, 62), 2.0, Colors.white);
        // 나비
        _butterfly(k, const Offset(122, 40));
    }
  }

  void _mane(Kit k, Offset ctr, double s) {
    for (var i = 0; i < 14; i++) {
      final a = i * math.pi * 2 / 14;
      k.oval(ctr + Offset(math.cos(a), math.sin(a)) * 11 * s * 0.8 + Offset(0, 0), 3.8 * s, 6 * s * 0.6, const Color(0xFFD99A3F), rot: a + math.pi / 2, w: 0.6);
    }
  }

  void _bubbleDots(Kit k, Offset p) {
    for (var i = 0; i < 3; i++) {
      k.circle(p + Offset(i * 5.0, -i * 0.0), 1.4, Colors.white, w: 0.5);
    }
  }

  void _butterfly(Kit k, Offset p) {
    k.oval(p + const Offset(-2, -1), 2.4, 3, const Color(0xFFFF9CC2), rot: -0.5, w: 0.4);
    k.oval(p + const Offset(2, -1), 2.4, 3, const Color(0xFFFF9CC2), rot: 0.5, w: 0.4);
    k.oval(p + const Offset(-1.6, 2), 1.7, 2.1, const Color(0xFFFFC2DB), rot: 0.5, w: 0.4);
    k.oval(p + const Offset(1.6, 2), 1.7, 2.1, const Color(0xFFFFC2DB), rot: -0.5, w: 0.4);
    k.line(p + const Offset(0, -2), p + const Offset(0, 3), kInk, 0.6);
  }

  // ───── 소나기 ─────
  void _rain(Kit k, Canvas c) {
    _sky(c, const Color(0xFF8DA6C4), const Color(0xFFC9DAE8));
    k.cloud(const Offset(28, 16), 1.4, col: const Color(0xFFD6DEE9));
    k.cloud(const Offset(84, 10), 1.6, col: const Color(0xFFC3CEDC));
    k.cloud(const Offset(136, 18), 1.3, col: const Color(0xFFD6DEE9));
    _hill(c, 60, 3, const Color(0xFF7FB67A), phase: 0.8);
    _tree(k, 18, 66, 0.9, leaf: const Color(0xFF4F9A58));
    _tree(k, 144, 64, 1.0, leaf: const Color(0xFF4F9A58));
    _hill(c, 74, 3, const Color(0xFF65A862), phase: 3, freq: 1.3);
    // 물웅덩이
    k.oval(const Offset(36, 90), 14, 3.2, const Color(0xFFA9C8E6), w: 0.5);
    k.oval(const Offset(128, 88), 11, 2.8, const Color(0xFFA9C8E6), w: 0.5);
    k.arc(Rect.fromCenter(center: const Offset(36, 90), width: 8, height: 2), 0, math.pi * 2, Colors.white, 0.4);

    if (variant == ArtVariant.snackRain) {
      for (var i = 0; i < 14; i++) {
        final x = 10 + (i * 37) % 140.0;
        final y = 20 + (i * 53) % 60.0;
        _cracker(k, Offset(x, y), i);
      }
    } else {
      final rp = Paint()
        ..color = const Color(0xCCEAF4FF)
        ..strokeWidth = 0.8
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 46; i++) {
        final x = (i * 29) % 164.0;
        final y = 18 + (i * 47) % 70.0;
        c.drawLine(Offset(x, y), Offset(x - 2.4, y + 7), rp);
      }
    }
    if (variant == ArtVariant.toyCar) {
      _toyCar(k, const Offset(40, 88));
    }
    // 우산 + 토끼 + 다람쥐
    final shock = variant == ArtVariant.snackRain || variant == ArtVariant.toyCar;
    k.squirrel(const Offset(58, 93), 1.3, shock ? Mood.wow : Mood.smile, flip: false);
    k.bunny(const Offset(104, 93), 1.3, shock ? Mood.shock : Mood.cheer);
    _umbrella(k, const Offset(80, 50), 1.3);
    if (variant == ArtVariant.snackRain) {
      k.oval(const Offset(100, 71), 2.4, 1.6, const Color(0x00FFFFFF));
    }
    if (variant == ArtVariant.normal || variant == ArtVariant.happy) {
      // 번쩍 반짝임 대신 우산 위 물방울 튀김
      for (final p in const [Offset(54, 40), Offset(102, 41), Offset(78, 30)]) {
        k.circle(p, 1.1, const Color(0xFFBFE3FF), w: 0.3);
      }
    }
  }

  void _cracker(Kit k, Offset p, int i) {
    k.c.save();
    k.c.translate(p.dx, p.dy);
    k.c.rotate((i % 5 - 2) * 0.35);
    k.rrect(const Rect.fromLTWH(-3.6, -3.6, 7.2, 7.2), 1.6, const Color(0xFFF1C27A), w: 0.5);
    for (final d in const [Offset(-1.4, -1.4), Offset(1.4, -1.4), Offset(-1.4, 1.4), Offset(1.4, 1.4)]) {
      k.circle(d, 0.5, const Color(0xFFC98C3E), ink: false);
    }
    k.c.restore();
  }

  void _toyCar(Kit k, Offset p) {
    k.c.save();
    k.c.translate(p.dx, p.dy);
    k.rrect(const Rect.fromLTWH(-10, -9, 20, 7), 2.4, const Color(0xFFEF6B5B), w: 0.6);
    k.rrect(const Rect.fromLTWH(-5, -14, 11, 6), 2.4, const Color(0xFFFF8E80), w: 0.6);
    k.rrect(const Rect.fromLTWH(-3.6, -12.8, 3.6, 3.4), 0.8, const Color(0xFFD7F0FF), w: 0.3);
    k.rrect(const Rect.fromLTWH(1, -12.8, 3.6, 3.4), 0.8, const Color(0xFFD7F0FF), w: 0.3);
    k.circle(const Offset(-5.5, -1.5), 2.8, const Color(0xFF4A4A55), w: 0.5);
    k.circle(const Offset(5.5, -1.5), 2.8, const Color(0xFF4A4A55), w: 0.5);
    k.circle(const Offset(-5.5, -1.5), 1, const Color(0xFFCFCFD8), ink: false);
    k.circle(const Offset(5.5, -1.5), 1, const Color(0xFFCFCFD8), ink: false);
    for (var i = 0; i < 3; i++) {
      k.circle(Offset(-13 - i * 4.0, -3 - i * 1.5), 1.8 + i * 0.5, const Color(0xBBFFFFFF), ink: false);
    }
    k.c.restore();
  }

  void _umbrella(Kit k, Offset top, double s) {
    k.c.save();
    k.c.translate(top.dx, top.dy);
    k.c.scale(s);
    k.line(const Offset(0, 0), const Offset(0, 30), const Color(0xFF8A5E3C), 1.3);
    final dome = Path()
      ..moveTo(-30, 2)
      ..quadraticBezierTo(-28, -22, 0, -22)
      ..quadraticBezierTo(28, -22, 30, 2)
      ..quadraticBezierTo(23, -3, 15, 2)
      ..quadraticBezierTo(7.5, -3, 0, 2)
      ..quadraticBezierTo(-7.5, -3, -15, 2)
      ..quadraticBezierTo(-23, -3, -30, 2)
      ..close();
    k.path(dome, const Color(0xFFF2685C), w: 0.8);
    for (final x in [-15.0, 0.0, 15.0]) {
      final seg = Path()..moveTo(0, -22)..quadraticBezierTo(x * 1.1, -12, x, 1);
      k.stroke(seg, const Color(0xFFFFB3A8), 0.8);
    }
    k.circle(const Offset(0, -22.5), 1.3, const Color(0xFFFFD45E), w: 0.4);
    k.c.restore();
  }

  // ───── 도시락 ─────
  void _picnicBg(Kit k, Canvas c) {
    _sky(c, const Color(0xFFB4E3F8), const Color(0xFFF2FBFF));
    _sun(k, c, const Offset(24, 16), 7);
    k.cloud(const Offset(100, 14), 0.9);
    _hill(c, 50, 4, const Color(0xFFB4E08D), phase: 1.3);
    _tree(k, 140, 60, 1.2, apples: true);
    _hill(c, 62, 3, const Color(0xFF8ED06B), phase: 3);
    _flowers(k, const [Offset(12, 70), Offset(150, 80), Offset(26, 88), Offset(140, 94)]);
  }

  void _mat(Kit k, Canvas c) {
    final p = Path()
      ..moveTo(18, 96)
      ..lineTo(34, 70)
      ..lineTo(128, 70)
      ..lineTo(146, 96)
      ..close();
    c.drawPath(p, Paint()..color = const Color(0xFFFFF4E6));
    // 체크 무늬
    c.save();
    c.clipPath(p);
    for (var i = -6; i < 16; i++) {
      c.drawLine(Offset(i * 11.0, 66), Offset(i * 11.0 - 18, 98), Paint()..color = const Color(0x66F2685C)..strokeWidth = 5);
      c.drawLine(Offset(i * 11.0 - 18, 66), Offset(i * 11.0, 98), Paint()..color = const Color(0x33F2685C)..strokeWidth = 5);
    }
    c.restore();
    k.stroke(p, kInk, 0.6);
  }

  void _picnic(Kit k, Canvas c) {
    _picnicBg(k, c);
    _mat(k, c);
    final shock = variant == ArtVariant.spiky || variant == ArtVariant.melty;
    k.squirrel(const Offset(36, 92), 1.5, shock ? Mood.shock : Mood.cheer, armsUp: true);
    k.bunny(const Offset(126, 92), 1.5, shock ? Mood.shock : Mood.happy);
    // 도시락통
    k.c.save();
    k.c.translate(80, 90);
    k.rrect(const Rect.fromLTWH(-24, -20, 48, 18), 4, const Color(0xFFFFB54D), w: 0.9);
    k.rrect(const Rect.fromLTWH(-21, -18, 42, 10), 3, const Color(0xFFFFE9B8), w: 0.5);
    // 뚜껑(열림)
    final lid = Path()
      ..moveTo(-24, -20)
      ..lineTo(-20, -32)
      ..lineTo(20, -32)
      ..lineTo(24, -20)
      ..close();
    k.path(lid, const Color(0xFFF2685C), w: 0.8);
    k.circle(const Offset(0, -26), 2.6, Colors.white, w: 0.5);
    k.c.restore();
    final ov = switch (variant) {
      ArtVariant.spiky => ArtVariant.spiky,
      ArtVariant.melty => ArtVariant.melty,
      _ => ArtVariant.normal,
    };
    for (final x in [-13.0, 0.0, 13.0]) {
      k.onigiri(Offset(80 + x, 78), 1.15, v: ov);
    }
    if (variant == ArtVariant.happy || variant == ArtVariant.normal) {
      k.sparkle(const Offset(66, 60), 2.4, const Color(0xFFFFD45E));
      k.sparkle(const Offset(98, 58), 2.0, Colors.white);
      k.sparkle(const Offset(80, 52), 3.0, const Color(0xFFFFD45E));
    }
    if (variant == ArtVariant.spiky) {
      for (final p in const [Offset(62, 62), Offset(98, 60)]) {
        k.line(p, p + const Offset(3, -4), const Color(0xFFFF8E80), 0.9);
        k.line(p + const Offset(2, 3), p + const Offset(6, 2), const Color(0xFFFF8E80), 0.9);
      }
    }
  }

  // ───── 다람쥐 도시락 먹기 (Step 2) ─────
  void _squirrelEat(Kit k, Canvas c) {
    _meadowBg(k, c);
    _tree(k, 112, 80, 2.0, apples: true);
    k.squirrel(const Offset(66, 92), 1.9, Mood.happy, armsUp: false);
    // 손에 든 주먹밥
    k.onigiri(const Offset(66, 70), 0.95);
    k.sparkle(const Offset(50, 56), 2.2, const Color(0xFFFFD45E));
    // 도시락통
    k.rrect(const Rect.fromLTWH(86, 80, 26, 12), 3, const Color(0xFFFFB54D), w: 0.7);
    k.rrect(const Rect.fromLTWH(88, 81.5, 22, 5), 2, const Color(0xFFFFE9B8), w: 0.4);
  }

  // ───── 속상한 다람쥐 (Step 3) ─────
  void _squirrelSad(Kit k, Canvas c) {
    _meadowBg(k, c);
    final m = mood ?? Mood.sad;
    // 뒤집어진 도시락 + 주먹밥은 태블릿 cover 잘림을 피해
    // 안전 구간(대략 x 40~120, y ≤ 86) 안에 둔다.
    k.c.save();
    k.c.translate(92, 82);
    k.c.rotate(0.28);
    k.rrect(const Rect.fromLTWH(-12, -8, 24, 10), 3, const Color(0xFFFFB54D), w: 0.8);
    k.rrect(const Rect.fromLTWH(-12, -11, 24, 4), 2, const Color(0xFFF2685C), w: 0.6);
    k.c.restore();
    k.onigiri(const Offset(104, 80), 0.95);
    k.onigiri(const Offset(114, 76), 0.9);
    k.line(const Offset(108, 68), const Offset(113, 64), kInk, 0.5);
    k.squirrel(const Offset(54, 92), 2.0, m, armsUp: m == Mood.sad);
    if (m == Mood.sad) {
      for (var i = 0; i < 3; i++) {
        k.circle(Offset(34 + i * 5.0, 38 - i * 3.0), 1.1, const Color(0x6688A8C8), ink: false);
      }
    }
  }

  // ───── 무지개 토끼 (Step 3) ─────
  void _rainbowArcs(Kit k, Canvas c, Offset ctr, double r) {
    const cols = [Color(0xFFFF6B6B), Color(0xFFFFA94D), Color(0xFFFFE066), Color(0xFF69DB7C), Color(0xFF4DABF7), Color(0xFF9775FA)];
    for (var i = 0; i < cols.length; i++) {
      k.arc(Rect.fromCircle(center: ctr, radius: r - i * 3.6), math.pi, math.pi, cols[i], 3.8);
    }
  }

  void _rainbowBunny(Kit k, Canvas c) {
    _sky(c, const Color(0xFFA7D8F2), const Color(0xFFF1F9FF));
    k.cloud(const Offset(26, 22), 1.2);
    k.cloud(const Offset(140, 24), 1.1);
    _rainbowArcs(k, c, const Offset(80, 74), 62);
    k.cloud(const Offset(20, 66), 1.2);
    k.cloud(const Offset(140, 66), 1.2);
    _hill(c, 74, 3, const Color(0xFF86CE6A), phase: 1);
    _hill(c, 84, 3, const Color(0xFF6DBE57), phase: 3.4);
    _flowers(k, const [Offset(20, 90), Offset(52, 94), Offset(110, 92), Offset(140, 88)]);
    final m = mood ?? Mood.wow;
    k.bunny(const Offset(80, 94), 1.9, m);
    k.sparkle(const Offset(52, 50), 2.4, Colors.white);
    k.sparkle(const Offset(110, 48), 2.4, const Color(0xFFFFD45E));
  }

  // ───── 무지개 아래 춤추는 호롱이 (Step 2) ─────
  void _rainbowDance(Kit k, Canvas c) {
    _sky(c, const Color(0xFFA7D8F2), const Color(0xFFF1F9FF));
    k.cloud(const Offset(28, 24), 1.2);
    k.cloud(const Offset(136, 22), 1.0);
    _rainbowArcs(k, c, const Offset(80, 76), 64);
    _hill(c, 76, 3, const Color(0xFF86CE6A), phase: 1);
    _hill(c, 86, 3, const Color(0xFF6DBE57), phase: 3.4);
    _flowers(k, const [Offset(20, 92), Offset(54, 95), Offset(112, 93), Offset(142, 90)]);
    k.horong(const Offset(80, 94), 2.0, Mood.cheer, lift: 4, tilt: -0.1, wings: true);
    for (final p in const [Offset(52, 44), Offset(112, 46), Offset(40, 62), Offset(124, 64)]) {
      k.sparkle(p, 2.4, const Color(0xFFFFD45E));
    }
    // 빙글빙글 호
    k.arc(Rect.fromCenter(center: const Offset(80, 64), width: 54, height: 40), 0.4, 1.6, const Color(0xAAFFFFFF), 0.9);
    k.arc(Rect.fromCenter(center: const Offset(80, 64), width: 54, height: 40), 3.6, 1.6, const Color(0xAAFFFFFF), 0.9);
  }

  // ───── 길 잃은 아기 곰과 호롱이 (Step 3) ─────
  void _bearLost(Kit k, Canvas c) {
    _sky(c, const Color(0xFFBFE6C7), const Color(0xFFEAF8E6));
    // 깊은 숲 배경
    for (final x in [8.0, 30.0, 52.0, 108.0, 130.0, 152.0]) {
      _tree(k, x, 64 + (x % 3) * 2, 1.15, leaf: const Color(0xFF3F8F5A));
    }
    _hill(c, 70, 3, const Color(0xFF6DBE57), phase: 0.5);
    // 갈림길 표지판
    final path = Path()
      ..moveTo(60, 100)
      ..quadraticBezierTo(80, 80, 80, 70)
      ..quadraticBezierTo(80, 80, 100, 100)
      ..close();
    c.drawPath(path, Paint()..color = const Color(0xFFF0D9A8));
    k.stroke(path, const Color(0xFFB69063), 0.5);
    k.rrect(const Rect.fromLTWH(79, 56, 1.8, 18), 0.6, const Color(0xFF9A6A43), w: 0.4);
    final sign = Path()
      ..moveTo(70, 58)
      ..lineTo(79, 58)
      ..lineTo(79, 64)
      ..lineTo(70, 64)
      ..lineTo(66, 61)
      ..close();
    k.path(sign, const Color(0xFFFFE9B8), w: 0.5);
    final sign2 = Path()
      ..moveTo(90, 66)
      ..lineTo(81, 66)
      ..lineTo(81, 72)
      ..lineTo(90, 72)
      ..lineTo(94, 69)
      ..close();
    k.path(sign2, const Color(0xFFFFE9B8), w: 0.5);
    final m = mood ?? Mood.curious;
    final bearMood = switch (m) {
      Mood.curious => Mood.sad,
      Mood.smile || Mood.happy || Mood.cheer => Mood.smile,
      _ => Mood.confused,
    };
    k.bear(const Offset(122, 94), 2.0, bearMood);
    k.horong(const Offset(48, 94), 2.0, m == Mood.curious ? Mood.curious : m);
    // 물음표 구름
    k.sparkle(const Offset(124, 44), 2.2, const Color(0xFFFFD45E));
  }


  // ───── 친구에게 달래진 다람쥐 (Step 3 정답 마무리) ─────
  void _squirrelComforted(Kit k, Canvas c) {
    _meadowBg(k, c);
    // 떨어진 도시락은 조금 옆에, 토끼가 다람쥐를 토닥이며 새 주먹밥을 건넨다.
    k.c.save();
    k.c.translate(96, 82);
    k.c.rotate(0.18);
    k.rrect(const Rect.fromLTWH(-10, -6, 20, 8), 2.5, const Color(0xFFFFB54D), w: 0.7);
    k.rrect(const Rect.fromLTWH(-10, -8.5, 20, 3.2), 1.6, const Color(0xFFF2685C), w: 0.5);
    k.c.restore();
    k.onigiri(const Offset(108, 74), 0.65);
    // 꼬리·몸이 태블릿 cover 안전 구간(대략 x 42~118) 안에 들어오게 가운데로 모은다.
    k.squirrel(const Offset(76, 92), 1.45, Mood.smile, flip: true, armsUp: false);
    k.bunny(const Offset(108, 92), 1.4, Mood.happy, hopPose: false);
    k.onigiri(const Offset(90, 74), 0.75);
    k.sparkle(const Offset(64, 44), 2.2, const Color(0xFFFFD45E));
    k.sparkle(const Offset(100, 40), 2.0, Colors.white);
    final heart = Path()
      ..moveTo(78, 36)
      ..cubicTo(78, 32, 72, 32, 72, 37)
      ..cubicTo(72, 42, 78, 46, 78, 46)
      ..cubicTo(78, 46, 84, 42, 84, 37)
      ..cubicTo(84, 32, 78, 32, 78, 36);
    k.path(heart, const Color(0xFFFF8FA3), w: 0.4);
  }

  void _bearGuided(Kit k, Canvas c) {
    _bearLost(k, c);
    k.sparkle(const Offset(80, 48), 2.4, const Color(0xFFFFD45E));
    k.sparkle(const Offset(100, 42), 2.0, Colors.white);
  }

  // ───── 산길 팻말 (받침) ─────
  void _signFork(Kit k, Canvas c) {
    _sky(c, const Color(0xFFBFE6C7), const Color(0xFFEAF8E6));
    for (final x in [10.0, 28.0, 132.0, 150.0]) {
      _tree(k, x, 66 + (x % 5), 1.2, leaf: const Color(0xFF3F8F5A));
    }
    _hill(c, 72, 3, const Color(0xFF6DBE57), phase: 0.4);
    final path = Path()
      ..moveTo(36, 100)
      ..quadraticBezierTo(80, 78, 80, 70)
      ..quadraticBezierTo(80, 78, 124, 100)
      ..close();
    c.drawPath(path, Paint()..color = const Color(0xFFF0D9A8));
    k.stroke(path, const Color(0xFFB69063), 0.5);
    k.signboard(const Offset(46, 90), '사', s: 1.15, lit: variant == ArtVariant.confused);
    // 가운데 산 팻말은 토끼 머리 위에 두어 태블릿 cover에서도 글자가 보이게 한다.
    k.signboard(const Offset(80, 70), '산', s: 1.3, lit: variant == ArtVariant.happy || variant == ArtVariant.normal);
    k.signboard(const Offset(114, 90), '살', s: 1.15, lit: variant == ArtVariant.stroll);
    final m = mood ?? (variant == ArtVariant.happy ? Mood.cheer : Mood.curious);
    k.bunny(const Offset(80, 98), 1.4, m);
  }

  void _chestnuts(Kit k, Canvas c) {
    _meadowBg(k, c);
    _tree(k, 118, 80, 2.05, apples: false);
    k.rrect(const Rect.fromLTWH(86, 82, 22, 12), 3, const Color(0xFFC48452), w: 0.6);
    k.rrect(const Rect.fromLTWH(88, 80, 18, 6), 2, const Color(0xFFE8C48A), w: 0.4);
    for (final p in const [Offset(44, 88), Offset(56, 92), Offset(70, 90), Offset(100, 86), Offset(48, 80)]) {
      k.chestnut(p, 1.0);
    }
    k.squirrel(const Offset(64, 92), 1.9, mood ?? Mood.happy, armsUp: false);
    k.chestnut(const Offset(64, 72), 0.95);
    if (variant != ArtVariant.confused) {
      k.sparkle(const Offset(52, 54), 2.0, const Color(0xFFFFD45E));
    }
  }

  void _flowerField(Kit k, Canvas c) {
    _sky(c, const Color(0xFFA7D8F2), const Color(0xFFFFF4DC));
    k.cloud(const Offset(28, 22), 1.15);
    k.cloud(const Offset(132, 20), 1.0);
    _hill(c, 70, 3, const Color(0xFF86CE6A), phase: 0.8);
    _hill(c, 84, 3, const Color(0xFF6DBE57), phase: 2.2);
    _flowers(k, const [
      Offset(18, 90), Offset(32, 94), Offset(46, 88), Offset(60, 93),
      Offset(100, 90), Offset(114, 94), Offset(128, 88), Offset(142, 92),
      Offset(24, 80), Offset(138, 78),
    ]);
    k.horong(const Offset(80, 94), 2.0, mood ?? Mood.cheer, lift: 3, tilt: 0.04, wings: true);
    k.sparkle(const Offset(64, 46), 2.2, const Color(0xFFFFD45E));
    k.sparkle(const Offset(100, 42), 2.0, Colors.white);
  }

  void _morningGate(Kit k, Canvas c) {
    _sky(c, const Color(0xFF7EC8E3), const Color(0xFFFFE4B8));
    // 해
    k.circle(const Offset(128, 24), 10, const Color(0xFFFFD45E), ink: false);
    k.cloud(const Offset(36, 28), 1.1);
    _hill(c, 74, 3, const Color(0xFF86CE6A), phase: 1.1);
    _hill(c, 86, 3, const Color(0xFF6DBE57), phase: 2.8);
    // 나무 문
    k.rrect(const Rect.fromLTWH(62, 48, 6, 40), 1.2, const Color(0xFF9A6A43), w: 0.5);
    k.rrect(const Rect.fromLTWH(92, 48, 6, 40), 1.2, const Color(0xFF9A6A43), w: 0.5);
    k.rrect(const Rect.fromLTWH(58, 44, 44, 8), 2, const Color(0xFFB69063), w: 0.5);
    k.bunny(const Offset(48, 94), 1.7, mood ?? Mood.happy);
    k.horong(const Offset(112, 94), 1.85, Mood.cheer, lift: 2, wings: true);
    k.sparkle(const Offset(80, 36), 2.4, const Color(0xFFFFD45E));
  }

  void _forestElder(Kit k, Canvas c) {
    _sky(c, const Color(0xFFBFE6C7), const Color(0xFFEAF8E6));
    for (final x in [12.0, 32.0, 140.0, 154.0]) {
      _tree(k, x, 66, 1.25, leaf: const Color(0xFF3F8F5A));
    }
    _hill(c, 74, 3, const Color(0xFF6DBE57), phase: 0.6);
    k.deerElder(const Offset(108, 94), 2.05, mood == Mood.confused ? Mood.confused : Mood.smile);
    k.bunny(const Offset(52, 94), 1.65, mood ?? Mood.curious, hopPose: false);
    k.sparkle(const Offset(80, 42), 2.0, const Color(0xFFFFD45E));
    _funnyOverlay(k, c);
  }

  void _thanksGift(Kit k, Canvas c) {
    _sky(c, const Color(0xFF7AA8C4), const Color(0xFFD5E8F2));
    // 가벼운 비
    for (final p in const [Offset(24, 18), Offset(48, 28), Offset(72, 16), Offset(108, 24), Offset(136, 18), Offset(28, 40), Offset(132, 38)]) {
      k.line(p, p + const Offset(-2, 8), const Color(0xAA6A90B0), 0.8);
    }
    _hill(c, 76, 3, const Color(0xFF5FA85A), phase: 1.4);
    k.horong(const Offset(56, 94), 1.85, Mood.happy, lift: 2, wings: true);
    k.leafUmbrella(const Offset(80, 52), 1.35);
    k.squirrel(const Offset(100, 94), 1.8, mood ?? Mood.smile, armsUp: false);
    k.sparkle(const Offset(70, 40), 2.0, Colors.white);
  }

}

/// 동화 도감 카드 그림 (완료 화면)
class CollectionCardArt extends StatelessWidget {
  const CollectionCardArt({super.key, this.size = 200, this.name = '', this.caption = ''});
  final double size;
  final String name;
  final String caption;
  @override
  Widget build(BuildContext context) {
    final h = size * 1.32;
    return SizedBox(
      width: size,
      height: h,
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _CardPainter())),
        Positioned(
          left: size * 0.08,
          right: size * 0.08,
          top: h * 0.66,
          bottom: h * 0.05,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(name, textScaler: TextScaler.noScaling, style: TextStyle(fontFamily: 'ElemKoK', fontWeight: FontWeight.w800, fontSize: size * 0.13, color: const Color(0xFF4A3426), height: 1.1)),
              ),
            ),
            SizedBox(height: size * 0.02),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(caption, textScaler: TextScaler.noScaling, style: TextStyle(fontFamily: 'ElemKoK', fontWeight: FontWeight.w500, fontSize: size * 0.065, color: const Color(0xFF7A5A46), height: 1.2)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _CardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 132);
    final k = Kit(canvas);
    // 금빛 테두리
    final outer = RRect.fromRectAndRadius(const Rect.fromLTWH(1, 1, 98, 130), const Radius.circular(8));
    canvas.drawRRect(outer, Paint()..shader = const LinearGradient(colors: [Color(0xFFFFE08A), Color(0xFFF2A93B), Color(0xFFFFE08A)], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(const Rect.fromLTWH(0, 0, 100, 132)));
    final inner = RRect.fromRectAndRadius(const Rect.fromLTWH(4.5, 4.5, 91, 123), const Radius.circular(5.5));
    canvas.drawRRect(inner, Paint()..color = const Color(0xFFFFF8E6));
    // 그림 영역
    canvas.save();
    final art = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 8, 84, 76), const Radius.circular(4));
    canvas.clipRRect(art);
    canvas.drawRect(const Rect.fromLTWH(8, 8, 84, 76), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFA7D8F2), Color(0xFFF1F9FF)]).createShader(const Rect.fromLTWH(8, 8, 84, 76)));
    canvas.translate(8, 8);
    canvas.scale(84 / 160, 76 / 100);
    const cols = [Color(0xFFFF6B6B), Color(0xFFFFA94D), Color(0xFFFFE066), Color(0xFF69DB7C), Color(0xFF4DABF7), Color(0xFF9775FA)];
    for (var i = 0; i < cols.length; i++) {
      k.arc(Rect.fromCircle(center: const Offset(80, 70), radius: 62 - i * 3.6), math.pi, math.pi, cols[i], 3.8);
    }
    final hill = Path()..moveTo(0, 100)..lineTo(0, 74);
    for (var x = 0.0; x <= 164; x += 4) {
      hill.lineTo(x, 74 + math.sin(x / 160 * math.pi * 2 + 1) * 3);
    }
    hill.lineTo(160, 100);
    hill.close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF7FCB62));
    k.bunny(const Offset(34, 94), 1.35, Mood.cheer, hopPose: false);
    k.squirrel(const Offset(126, 94), 1.35, Mood.happy);
    k.horong(const Offset(80, 94), 1.6, Mood.cheer, lift: 6, tilt: 0.05, wings: true);
    k.sparkle(const Offset(30, 40), 3, const Color(0xFFFFD45E));
    k.sparkle(const Offset(130, 36), 3, Colors.white);
    canvas.restore();
    canvas.drawRRect(art, Paint()..color = kInk..style = PaintingStyle.stroke..strokeWidth = 0.7);
    // 반짝 별
    k.star(const Offset(86, 12), 4, const Color(0xFFFFD45E));
    k.star(const Offset(14, 76), 3, const Color(0xFFFFD45E));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 호롱의 구슬 · 별빛 파편 아이콘
class RewardIcon extends StatelessWidget {
  const RewardIcon({super.key, required this.kind, this.size = 40});
  final RewardKind kind;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: CustomPaint(painter: _RewardIconPainter(kind)));
}

class _RewardIconPainter extends CustomPainter {
  _RewardIconPainter(this.kind);
  final RewardKind kind;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 40, size.height / 40);
    final k = Kit(canvas);
    if (kind == RewardKind.orb) {
      canvas.drawCircle(const Offset(20, 20), 17, Paint()..shader = const RadialGradient(center: Alignment(-0.4, -0.5), colors: [Color(0xFFFFFFFF), Color(0xFFFFD98A), Color(0xFFF2A33B)]).createShader(const Rect.fromLTWH(3, 3, 34, 34)));
      canvas.drawCircle(const Offset(20, 20), 17, Paint()..color = const Color(0xFFB87A1E)..style = PaintingStyle.stroke..strokeWidth = 1.2);
      k.sparkle(const Offset(14, 13), 3.4, Colors.white);
    } else {
      final p = Path();
      for (var i = 0; i < 10; i++) {
        final r = i.isEven ? 17.0 : 8.0;
        final a = -math.pi / 2 + i * math.pi / 5;
        final pt = Offset(20 + math.cos(a) * r, 21 + math.sin(a) * r);
        i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
      }
      p.close();
      canvas.drawPath(p, Paint()..shader = const LinearGradient(colors: [Color(0xFFD4F1FF), Color(0xFF8EC5FF)], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(const Rect.fromLTWH(3, 3, 34, 34)));
      canvas.drawPath(p, Paint()..color = const Color(0xFF3F78B8)..style = PaintingStyle.stroke..strokeWidth = 1.2..strokeJoin = StrokeJoin.round);
      k.sparkle(const Offset(16, 15), 2.6, Colors.white);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RewardIconPainter old) => old.kind != kind;
}
