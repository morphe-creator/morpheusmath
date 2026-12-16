/// 「매일 화분 키우기」 그림: WebP 슬롯이 있으면 WebP, 없으면 CustomPaint 중립 벡터 그림.
///
/// - 그림에는 글자·숫자·화살표가 없어요.
/// - 동물 귀 모양 장식, 캐릭터 말풍선은 그리지 않아요.
/// - 한 컷 퀴즈 그림은 중립 장면([PlantScene.neutral])만 쓰고 어느 부위도 강조하지 않아요.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_content.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';

// ───────────────────────── 위젯 ─────────────────────────

/// 성장 단계 그림(화분 무대 한가운데).
class ElemSciPlantStageArt extends StatelessWidget {
  const ElemSciPlantStageArt({
    super.key,
    required this.species,
    required this.stage,
    this.health = PlantHealth.happy,
    this.moisture = 3,
    this.resolver = elemSciPlantWebpFor,
  });

  final PlantSpecies species;
  final PlantStage stage;
  final PlantHealth health;
  final int moisture;
  final ElemSciWebpResolver resolver;

  @override
  Widget build(BuildContext context) {
    final slot = plantStageSlot(species.id, stage.name);
    final fallback = CustomPaint(
      key: ValueKey('plant-stage-paint-$slot'),
      painter: PlantStagePainter(species: species, stage: stage, health: health, moisture: moisture),
      child: const SizedBox.expand(),
    );
    Widget art = ElemSciWebpOr(slotId: slot, fallback: fallback, resolver: resolver, radius: 0);
    if (resolver(slot) != null && health.wilted) {
      // WebP는 싱싱한 모습만 있으므로 시든 모습은 색 보정·기울임으로 보여 줘요.
      art = Transform.rotate(
        angle: -0.05,
        alignment: Alignment.bottomCenter,
        child: ColorFiltered(colorFilter: _wiltFilter, child: art),
      );
    }
    return AspectRatio(aspectRatio: 1, child: art);
  }

  static const _wiltFilter = ColorFilter.matrix(<double>[
    0.75, 0.2, 0.05, 0, 10, //
    0.2, 0.65, 0.05, 0, 10,
    0.15, 0.15, 0.6, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

enum PlantProp {
  wateringCan('watering_can'),
  windowSun('window_sun'),
  shade('shade'),
  saucerDrain('saucer_drain'),
  journal('journal'),
  magnifier('magnifier'),
  rulerBlocks('ruler_blocks'),
  badgeFrame('badge_frame');

  const PlantProp(this.slot);
  final String slot;
}

/// 돌봄 소품 그림.
class ElemSciPlantPropArt extends StatelessWidget {
  const ElemSciPlantPropArt({super.key, required this.prop, this.size = 56, this.resolver = elemSciPlantWebpFor});

  final PlantProp prop;
  final double size;
  final ElemSciWebpResolver resolver;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ElemSciWebpOr(
        slotId: plantPropSlot(prop.slot),
        resolver: resolver,
        radius: 8,
        fallback: CustomPaint(painter: PlantPropPainter(prop), child: const SizedBox.expand()),
      ),
    );
  }
}

/// 오늘의 한 컷·회고 카드 그림(16:10).
class ElemSciPlantSceneArt extends StatelessWidget {
  const ElemSciPlantSceneArt({super.key, required this.slotId, required this.scene, this.resolver = elemSciPlantWebpFor});

  final String slotId;
  final PlantScene scene;
  final ElemSciWebpResolver resolver;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: ElemSciWebpOr(
        slotId: slotId,
        resolver: resolver,
        radius: 16,
        fallback: DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xFFF1F8E9), borderRadius: BorderRadius.circular(16)),
          child: CustomPaint(
            key: ValueKey('plant-scene-paint-${scene.name}'),
            painter: PlantScenePainter(scene),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

/// 배지 그림(메달 + 그림 기호, 글자 없음).
class ElemSciPlantBadgeArt extends StatelessWidget {
  const ElemSciPlantBadgeArt({super.key, required this.badgeId, this.size = 44, this.earned = true, this.resolver = elemSciPlantWebpFor});

  final String badgeId;
  final double size;
  final bool earned;
  final ElemSciWebpResolver resolver;

  static IconData iconFor(String id) => switch (id) {
        'stage-seed' => Icons.grass_rounded,
        'stage-cotyledon' => Icons.spa_rounded,
        'stage-trueLeaf' => Icons.eco_rounded,
        'stage-stem' => Icons.park_rounded,
        'stage-flower' => Icons.local_florist_rounded,
        'stage-fruit' => Icons.workspace_premium_rounded,
        'streak-3' || 'streak-7' => Icons.calendar_month_rounded,
        'rescue' => Icons.volunteer_activism_rounded,
        _ => Icons.emoji_events_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final fill = earned ? const Color(0xFFFFE082) : const Color(0xFFECE8E0);
    final ink = earned ? const Color(0xFF6D4C00) : const Color(0xFF8A847A);
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(color: earned ? const Color(0xFFFFB300) : const Color(0xFFCFC8BC), width: 3),
      ),
      child: Center(child: Icon(iconFor(badgeId), size: size * 0.55, color: ink)),
    );
    final art = ElemSciWebpOr(slotId: plantBadgeSlot(badgeId), resolver: resolver, radius: size / 2, fallback: fallback);
    return SizedBox(
      width: size,
      height: size,
      child: earned ? art : Opacity(opacity: 0.45, child: art),
    );
  }
}

// ───────────────────────── 색 ─────────────────────────

Color plantLeafColor(PlantHealth h) => switch (h) {
      PlantHealth.happy => const Color(0xFF43A047),
      PlantHealth.thirsty => const Color(0xFF7CB342),
      PlantHealth.dry => const Color(0xFFB89B52),
      PlantHealth.soggy => const Color(0xFF8A9A5B),
      PlantHealth.pale => const Color(0xFFB5D58C),
    };

Color plantSoilColor(int moisture) => switch (moisture) {
      <= 0 => const Color(0xFFD7BE95),
      1 => const Color(0xFFB8925F),
      2 || 3 || 4 => const Color(0xFF7A5230),
      _ => const Color(0xFF4B3426),
    };

// ───────────────────────── 성장 단계 ─────────────────────────

class PlantStagePainter extends CustomPainter {
  PlantStagePainter({required this.species, required this.stage, required this.health, required this.moisture});

  final PlantSpecies species;
  final PlantStage stage;
  final PlantHealth health;
  final int moisture;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = math.min(w, h);
    final cx = w / 2;
    // 받침
    final saucerY = h * 0.92;
    final saucer = Rect.fromCenter(center: Offset(cx, saucerY), width: s * 0.62, height: s * 0.07);
    canvas.drawRRect(RRect.fromRectAndRadius(saucer, Radius.circular(s * 0.035)), Paint()..color = const Color(0xFFB0643A));
    if (moisture >= 5) {
      canvas.drawOval(saucer.deflate(s * 0.012), Paint()..color = const Color(0xFF64B5F6));
    }
    // 화분
    final potTop = h * 0.62;
    final potBottom = h * 0.9;
    final topHalf = s * 0.27;
    final botHalf = s * 0.2;
    final pot = Path()
      ..moveTo(cx - topHalf, potTop)
      ..lineTo(cx + topHalf, potTop)
      ..lineTo(cx + botHalf, potBottom)
      ..lineTo(cx - botHalf, potBottom)
      ..close();
    canvas.drawPath(pot, Paint()..color = const Color(0xFFD9824B));
    final rim = Rect.fromLTRB(cx - topHalf - s * 0.02, potTop - s * 0.055, cx + topHalf + s * 0.02, potTop + s * 0.01);
    canvas.drawRRect(RRect.fromRectAndRadius(rim, Radius.circular(s * 0.015)), Paint()..color = const Color(0xFFC46A35));
    // 흙
    final soilY = potTop - s * 0.05;
    final soil = Rect.fromCenter(center: Offset(cx, soilY), width: topHalf * 2, height: s * 0.07);
    canvas.drawOval(soil, Paint()..color = plantSoilColor(moisture));
    if (moisture <= 1) {
      final crack = Paint()
        ..color = const Color(0xFF8C6D45)
        ..strokeWidth = s * 0.006
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(cx - s * 0.15, soilY), Offset(cx - s * 0.09, soilY + s * 0.015), crack);
      canvas.drawLine(Offset(cx + s * 0.08, soilY - s * 0.01), Offset(cx + s * 0.15, soilY + s * 0.008), crack);
    } else if (moisture >= 5) {
      final sheen = Paint()..color = const Color(0x6690CAF9);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx + s * 0.08, soilY), width: s * 0.12, height: s * 0.025), sheen);
    }
    _plant(canvas, Offset(cx, soilY), s, soilY - h * 0.05);
  }

  void _plant(Canvas canvas, Offset base, double s, double maxH) {
    final droop = switch (health) {
      PlantHealth.happy => 0.0,
      PlantHealth.thirsty || PlantHealth.pale => 0.35,
      PlantHealth.dry || PlantHealth.soggy => 0.7,
    };
    final leaf = plantLeafColor(health);
    final stemPaint = Paint()
      ..color = Color.lerp(leaf, const Color(0xFF2E5D1E), 0.35)!
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * (species == PlantSpecies.sunflower ? 0.028 : 0.018);

    if (stage == PlantStage.seed) {
      _seed(canvas, base + Offset(0, s * 0.005), s);
      return;
    }
    final heightFrac = switch (stage) {
      PlantStage.seed => 0.0,
      PlantStage.cotyledon => 0.2,
      PlantStage.trueLeaf => 0.34,
      PlantStage.stem => 0.62,
      PlantStage.flower => 0.82,
      PlantStage.fruit => 0.88,
    };
    final speciesScale = switch (species) {
      PlantSpecies.bean => 0.92,
      PlantSpecies.balsam => 0.82,
      PlantSpecies.sunflower => 1.0,
    };
    final plantH = maxH * heightFrac * speciesScale;
    final lean = droop * s * 0.12;
    final top = base + Offset(lean, -plantH * (1 - droop * 0.12));
    final ctrl = base + Offset(lean * 0.1, -plantH * 0.55);
    final stemPath = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, top.dx, top.dy);

    // 강낭콩 지지대(줄기 자람부터)
    if (species == PlantSpecies.bean && stage.index >= PlantStage.stem.index) {
      final stake = Paint()
        ..color = const Color(0xFFA1887F)
        ..strokeWidth = s * 0.012
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(base + Offset(s * 0.07, s * 0.01), base + Offset(s * 0.07, -plantH * 1.02), stake);
    }
    canvas.drawPath(stemPath, stemPaint);
    Offset along(double t) {
      final a = 1 - t;
      return Offset(
        a * a * base.dx + 2 * a * t * ctrl.dx + t * t * top.dx,
        a * a * base.dy + 2 * a * t * ctrl.dy + t * t * top.dy,
      );
    }

    // 떡잎
    final cotyScale = switch (stage) {
      PlantStage.cotyledon => 1.0,
      PlantStage.trueLeaf => 0.75,
      PlantStage.stem => 0.5,
      _ => 0.0,
    };
    if (cotyScale > 0) {
      final at = stage == PlantStage.cotyledon ? top : along(0.35);
      final cotyColor = Color.lerp(const Color(0xFFA5D36B), leaf, 0.3)!;
      _cotyledon(canvas, at, -0.45 + droop, s * 0.11 * cotyScale, cotyColor, -1);
      _cotyledon(canvas, at, -0.45 + droop, s * 0.11 * cotyScale, cotyColor, 1);
    }
    if (stage == PlantStage.cotyledon) return;

    // 본잎 · 잎들
    final leafLen = s * (species == PlantSpecies.sunflower ? 0.17 : 0.13);
    final nodes = switch (stage) {
      PlantStage.trueLeaf => 1,
      PlantStage.stem => 3,
      _ => 4,
    };
    for (var i = 0; i < nodes; i++) {
      final t = nodes == 1 ? 1.0 : 0.5 + 0.5 * (i + 1) / nodes;
      final p = along(t.clamp(0.0, 1.0));
      final scale = nodes == 1 ? 1.0 : 0.8 + 0.25 * (1 - i / nodes);
      if (nodes == 1) {
        _leaf(canvas, p, -math.pi / 2 - 0.7 + droop, leafLen * scale, leaf);
        _leaf(canvas, p, -math.pi / 2 + 0.7 - droop, leafLen * scale, leaf);
      } else {
        final side = i.isEven ? -1 : 1;
        _leaf(canvas, p, -math.pi / 2 + side * (0.95 - droop * -0.6), leafLen * scale, leaf);
        if (species == PlantSpecies.bean) {
          // 강낭콩은 잎이 세 장씩(겹잎) 나요.
          _leaf(canvas, p, -math.pi / 2 + side * 0.35 + droop * side, leafLen * scale * 0.8, leaf);
        }
      }
    }
    if (species == PlantSpecies.bean && stage.index >= PlantStage.stem.index) {
      // 덩굴손
      final tendril = Paint()
        ..color = stemPaint.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.006;
      canvas.drawArc(Rect.fromCircle(center: top + Offset(s * 0.04, -s * 0.02), radius: s * 0.025), 0, math.pi * 1.6, false, tendril);
    }
    if (stage.index < PlantStage.flower.index) return;

    final flower = Color(species.flowerColor);
    switch (species) {
      case PlantSpecies.sunflower:
        final head = top + Offset(0, -s * 0.02);
        final r = s * 0.075;
        final petal = Paint()..color = stage == PlantStage.fruit ? const Color(0xFFD7B45A) : flower;
        for (var k = 0; k < 14; k++) {
          final a = k / 14 * math.pi * 2;
          final pr = stage == PlantStage.fruit ? r * 1.25 : r * 1.6;
          canvas.drawCircle(head + Offset(math.cos(a), math.sin(a)) * pr, r * 0.42, petal);
        }
        canvas.drawCircle(head, r * 1.05, Paint()..color = const Color(0xFF6D4C41));
        if (stage == PlantStage.fruit) {
          final dot = Paint()..color = const Color(0xFF3E2723);
          for (var k = 0; k < 18; k++) {
            final a = k * 2.4;
            final rr = r * 0.85 * math.sqrt((k + 1) / 18);
            canvas.drawCircle(head + Offset(math.cos(a), math.sin(a)) * rr, r * 0.08, dot);
          }
        }
      case PlantSpecies.bean || PlantSpecies.balsam:
        for (var i = 0; i < 3; i++) {
          final p = along(0.6 + 0.15 * i) + Offset((i.isEven ? 1 : -1) * s * 0.05, 0);
          if (stage == PlantStage.flower) {
            _blossom(canvas, p, s * (species == PlantSpecies.balsam ? 0.035 : 0.028), flower);
          } else if (species == PlantSpecies.bean) {
            _pod(canvas, p, s, (i.isEven ? 1 : -1) * 0.25);
          } else {
            canvas.drawOval(Rect.fromCenter(center: p + Offset(0, s * 0.03), width: s * 0.035, height: s * 0.06),
                Paint()..color = const Color(0xFF9CCC65));
          }
        }
    }
  }

  void _seed(Canvas canvas, Offset c, double s) {
    final color = switch (species) {
      PlantSpecies.bean => const Color(0xFF8E3B46),
      PlantSpecies.balsam => const Color(0xFF5D4037),
      PlantSpecies.sunflower => const Color(0xFF424242),
    };
    final r = Rect.fromCenter(center: c, width: s * 0.09, height: s * 0.05);
    canvas.drawOval(r, Paint()..color = color);
    if (species == PlantSpecies.sunflower) {
      final stripe = Paint()
        ..color = const Color(0xFFE0E0E0)
        ..strokeWidth = s * 0.004;
      canvas.drawLine(r.centerLeft + Offset(s * 0.01, 0), r.centerRight - Offset(s * 0.01, 0), stripe);
    }
    // 흙이 반쯤 덮어요.
    canvas.drawRect(Rect.fromLTRB(r.left - 2, c.dy + s * 0.004, r.right + 2, r.bottom + 2), Paint()..color = plantSoilColor(moisture));
  }

  void _cotyledon(Canvas canvas, Offset at, double angleUp, double len, Color color, int side) {
    final a = -math.pi / 2 + side * (math.pi / 2 + angleUp);
    final center = at + Offset(math.cos(a), math.sin(a)) * len * 0.5;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(a);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: len, height: len * 0.62), Paint()..color = color);
    canvas.restore();
  }

  void _leaf(Canvas canvas, Offset at, double angle, double len, Color color) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.45, -len * 0.38, len, 0)
      ..quadraticBezierTo(len * 0.45, len * 0.38, 0, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawLine(Offset.zero, Offset(len * 0.85, 0), Paint()
      ..color = Color.lerp(color, Colors.white, 0.35)!
      ..strokeWidth = len * 0.03);
    canvas.restore();
  }

  void _blossom(Canvas canvas, Offset c, double r, Color color) {
    final p = Paint()..color = color;
    for (var k = 0; k < 5; k++) {
      final a = k / 5 * math.pi * 2;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r * 0.8, r * 0.6, p);
    }
    canvas.drawCircle(c, r * 0.4, Paint()..color = const Color(0xFFFFF59D));
  }

  void _pod(Canvas canvas, Offset top, double s, double tilt) {
    canvas.save();
    canvas.translate(top.dx, top.dy);
    canvas.rotate(tilt);
    final rect = Rect.fromLTWH(-s * 0.018, 0, s * 0.036, s * 0.12);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(s * 0.018)), Paint()..color = const Color(0xFF7CB342));
    final bump = Paint()..color = const Color(0xFF8BC34A);
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(0, s * (0.025 + 0.035 * i)), s * 0.013, bump);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PlantStagePainter old) =>
      old.species != species || old.stage != stage || old.health != health || old.moisture != moisture;
}

// ───────────────────────── 소품 ─────────────────────────

class PlantPropPainter extends CustomPainter {
  PlantPropPainter(this.prop);
  final PlantProp prop;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final c = size.center(Offset.zero);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.06
      ..strokeCap = StrokeCap.round;
    switch (prop) {
      case PlantProp.wateringCan:
        final body = Rect.fromCenter(center: c + Offset(-s * 0.05, s * 0.08), width: s * 0.5, height: s * 0.42);
        canvas.drawRRect(RRect.fromRectAndRadius(body, Radius.circular(s * 0.08)), Paint()..color = const Color(0xFF26A69A));
        canvas.drawLine(body.centerRight + Offset(0, s * 0.06), c + Offset(s * 0.42, -s * 0.2), stroke..color = const Color(0xFF00897B));
        canvas.drawArc(Rect.fromCenter(center: body.topCenter, width: s * 0.34, height: s * 0.3), math.pi, math.pi, false,
            stroke..color = const Color(0xFF00897B));
      case PlantProp.windowSun:
        final frame = Rect.fromCenter(center: c, width: s * 0.82, height: s * 0.82);
        canvas.drawRect(frame, Paint()..color = const Color(0xFFE3F2FD));
        canvas.drawCircle(c + Offset(s * 0.12, -s * 0.12), s * 0.16, Paint()..color = const Color(0xFFFFB300));
        final ray = Paint()
          ..color = const Color(0xFFFFCA28)
          ..strokeWidth = s * 0.04
          ..strokeCap = StrokeCap.round;
        for (var k = 0; k < 8; k++) {
          final a = k / 8 * math.pi * 2;
          final o = c + Offset(s * 0.12, -s * 0.12);
          canvas.drawLine(o + Offset(math.cos(a), math.sin(a)) * s * 0.21, o + Offset(math.cos(a), math.sin(a)) * s * 0.29, ray);
        }
        canvas.drawRect(frame, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.06
          ..color = const Color(0xFF8D6E63));
      case PlantProp.shade:
        canvas.drawRect(Rect.fromCenter(center: c, width: s * 0.82, height: s * 0.82), Paint()..color = const Color(0xFFCFD8DC));
        canvas.drawRect(Rect.fromLTWH(c.dx - s * 0.41, c.dy - s * 0.41, s * 0.45, s * 0.82), Paint()..color = const Color(0xFF7986CB));
        canvas.drawCircle(c + Offset(s * 0.2, -s * 0.15), s * 0.1, Paint()..color = const Color(0xFFB0BEC5));
      case PlantProp.saucerDrain:
        canvas.drawOval(Rect.fromCenter(center: c + Offset(-s * 0.1, s * 0.2), width: s * 0.6, height: s * 0.16), Paint()..color = const Color(0xFFB0643A));
        canvas.drawOval(Rect.fromCenter(center: c + Offset(-s * 0.1, s * 0.19), width: s * 0.48, height: s * 0.1), Paint()..color = const Color(0xFF64B5F6));
        final bucket = Path()
          ..moveTo(c.dx + s * 0.12, c.dy - s * 0.25)
          ..lineTo(c.dx + s * 0.42, c.dy - s * 0.25)
          ..lineTo(c.dx + s * 0.36, c.dy + s * 0.08)
          ..lineTo(c.dx + s * 0.18, c.dy + s * 0.08)
          ..close();
        canvas.drawPath(bucket, Paint()..color = const Color(0xFF90A4AE));
      case PlantProp.journal:
        final page = Rect.fromCenter(center: c, width: s * 0.8, height: s * 0.6);
        canvas.drawRRect(RRect.fromRectAndRadius(page, Radius.circular(s * 0.05)), Paint()..color = const Color(0xFFFFF8E1));
        canvas.drawLine(page.topCenter, page.bottomCenter, Paint()
          ..color = const Color(0xFFBCAAA4)
          ..strokeWidth = s * 0.02);
        final line = Paint()
          ..color = const Color(0xFFD7CCC8)
          ..strokeWidth = s * 0.02;
        for (var i = 1; i < 4; i++) {
          final y = page.top + page.height * i / 4;
          canvas.drawLine(Offset(page.left + s * 0.06, y), Offset(page.center.dx - s * 0.04, y), line);
          canvas.drawLine(Offset(page.center.dx + s * 0.04, y), Offset(page.right - s * 0.06, y), line);
        }
      case PlantProp.magnifier:
        canvas.drawCircle(c + Offset(-s * 0.08, -s * 0.08), s * 0.24, Paint()..color = const Color(0xFFE1F5FE));
        canvas.drawCircle(c + Offset(-s * 0.08, -s * 0.08), s * 0.24, stroke..color = const Color(0xFF546E7A));
        canvas.drawLine(c + Offset(s * 0.1, s * 0.1), c + Offset(s * 0.36, s * 0.36), stroke..strokeWidth = s * 0.09);
      case PlantProp.rulerBlocks:
        for (var i = 0; i < 3; i++) {
          final r = Rect.fromLTWH(c.dx - s * 0.16, c.dy + s * 0.3 - (i + 1) * s * 0.22, s * 0.32, s * 0.2);
          canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(s * 0.03)),
              Paint()..color = [const Color(0xFF81C784), const Color(0xFF4FC3F7), const Color(0xFFFFB74D)][i]);
        }
      case PlantProp.badgeFrame:
        canvas.drawCircle(c + Offset(0, -s * 0.06), s * 0.28, Paint()..color = const Color(0xFFFFE082));
        canvas.drawCircle(c + Offset(0, -s * 0.06), s * 0.28, stroke..color = const Color(0xFFFFB300));
        final ribbon = Paint()..color = const Color(0xFFE57373);
        canvas.drawPath(
            Path()
              ..moveTo(c.dx - s * 0.16, c.dy + s * 0.16)
              ..lineTo(c.dx - s * 0.22, c.dy + s * 0.44)
              ..lineTo(c.dx - s * 0.04, c.dy + s * 0.34)
              ..close(),
            ribbon);
        canvas.drawPath(
            Path()
              ..moveTo(c.dx + s * 0.16, c.dy + s * 0.16)
              ..lineTo(c.dx + s * 0.22, c.dy + s * 0.44)
              ..lineTo(c.dx + s * 0.04, c.dy + s * 0.34)
              ..close(),
            ribbon);
    }
  }

  @override
  bool shouldRepaint(covariant PlantPropPainter old) => old.prop != prop;
}

// ───────────────────────── 한 컷 장면 ─────────────────────────

class PlantScenePainter extends CustomPainter {
  PlantScenePainter(this.scene);
  final PlantScene scene;

  static const _green = Color(0xFF558B2F);
  static const _brown = Color(0xFF8D6E63);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = math.min(w, h);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.025
      ..color = _green;
    void leaf(Offset at, double angle, double len, [Color color = const Color(0xFF7CB342)]) {
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(angle);
      canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(len * 0.45, -len * 0.36, len, 0)
            ..quadraticBezierTo(len * 0.45, len * 0.36, 0, 0),
          Paint()..color = color);
      canvas.restore();
    }

    switch (scene) {
      case PlantScene.wholePlant:
        // 뿌리·줄기·잎을 같은 굵기·같은 톤으로(어느 부분도 강조하지 않아요).
        final ground = h * 0.58;
        canvas.drawRect(Rect.fromLTRB(w * 0.2, ground, w * 0.8, h * 0.92), Paint()..color = const Color(0xFFD7CCC8));
        final base = Offset(w / 2, ground);
        canvas.drawLine(base, base + Offset(0, -h * 0.36), line);
        for (var i = 0; i < 3; i++) {
          final y = ground - h * (0.12 + 0.1 * i);
          leaf(Offset(w / 2, y), i.isEven ? -0.5 : math.pi + 0.5, s * 0.2);
        }
        final root = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = s * 0.02
          ..color = const Color(0xFF8D7B68);
        for (final dx in [-0.12, -0.05, 0.0, 0.06, 0.13]) {
          canvas.drawLine(base, base + Offset(w * dx, h * 0.26), root);
        }
      case PlantScene.magnifier:
        canvas.drawRect(Rect.fromLTRB(0, h * 0.78, w, h), Paint()..color = const Color(0xFFD7CCC8));
        final pot = Path()
          ..moveTo(w * 0.62, h * 0.48)
          ..lineTo(w * 0.82, h * 0.48)
          ..lineTo(w * 0.78, h * 0.8)
          ..lineTo(w * 0.66, h * 0.8)
          ..close();
        canvas.drawPath(pot, Paint()..color = const Color(0xFFD9824B));
        canvas.drawLine(Offset(w * 0.72, h * 0.48), Offset(w * 0.72, h * 0.28), line);
        leaf(Offset(w * 0.72, h * 0.34), -0.6, s * 0.14);
        leaf(Offset(w * 0.72, h * 0.34), math.pi + 0.6, s * 0.14);
        final lens = Offset(w * 0.34, h * 0.45);
        canvas.drawCircle(lens, s * 0.2, Paint()..color = const Color(0xFFE1F5FE));
        canvas.drawCircle(lens, s * 0.2, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.035
          ..color = const Color(0xFF546E7A));
        canvas.drawLine(lens + Offset(s * 0.15, s * 0.15), lens + Offset(s * 0.32, s * 0.32), Paint()
          ..strokeWidth = s * 0.06
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF546E7A));
      case PlantScene.sunLeaf:
        final sun = Offset(w * 0.25, h * 0.3);
        canvas.drawCircle(sun, s * 0.13, Paint()..color = const Color(0xFFFFB300));
        final ray = Paint()
          ..color = const Color(0xFFFFCA28)
          ..strokeWidth = s * 0.025
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 4; i++) {
          canvas.drawLine(sun + Offset(s * 0.17, s * 0.06 * i), sun + Offset(s * 0.35, s * 0.1 + s * 0.08 * i), ray);
        }
        leaf(Offset(w * 0.5, h * 0.62), -0.35, s * 0.5, const Color(0xFF43A047));
      case PlantScene.rootSoil:
        canvas.drawRect(Rect.fromLTRB(0, h * 0.3, w, h), Paint()..color = const Color(0xFFBCAAA4));
        final root = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = s * 0.03
          ..color = const Color(0xFFFFF3E0);
        final top = Offset(w / 2, h * 0.3);
        canvas.drawLine(top, top + Offset(0, -h * 0.18), line);
        for (final d in [-0.22, -0.1, 0.0, 0.12, 0.24]) {
          final end = top + Offset(w * d, h * 0.55);
          canvas.drawLine(top, end, root);
          final hair = Paint()
            ..color = const Color(0xFFFFF3E0)
            ..strokeWidth = s * 0.008;
          for (var k = 1; k < 4; k++) {
            final p = Offset.lerp(top, end, k / 4)!;
            canvas.drawLine(p, p + Offset(s * 0.04, s * 0.01), hair);
            canvas.drawLine(p, p - Offset(s * 0.04, -s * 0.01), hair);
          }
        }
      case PlantScene.stemPipe:
        final r = Rect.fromCenter(center: Offset(w / 2, h / 2), width: w * 0.3, height: h * 0.8);
        canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(s * 0.06)), Paint()..color = const Color(0xFFAED581));
        final tube = Paint()
          ..color = const Color(0xFF689F38)
          ..strokeWidth = s * 0.02;
        for (final dx in [-0.08, 0.0, 0.08]) {
          canvas.drawLine(Offset(w / 2 + w * dx * 0.9, r.top + 6), Offset(w / 2 + w * dx * 0.9, r.bottom - 6), tube);
        }
        final drop = Paint()..color = const Color(0xFF42A5F5);
        for (var i = 0; i < 4; i++) {
          canvas.drawCircle(Offset(w / 2, r.bottom - (i + 1) * r.height / 5), s * 0.025, drop);
        }
      case PlantScene.leafVapor:
        leaf(Offset(w * 0.25, h * 0.7), -0.25, s * 0.6, const Color(0xFF66BB6A));
        final vapor = Paint()..color = const Color(0xFF90CAF9);
        for (var i = 0; i < 9; i++) {
          canvas.drawCircle(Offset(w * (0.3 + 0.05 * i), h * (0.45 - 0.03 * (i % 3))), s * (0.015 + 0.004 * (i % 3)), vapor);
        }
      case PlantScene.seedSprout:
        canvas.drawRect(Rect.fromLTRB(0, h * 0.62, w, h), Paint()..color = const Color(0xFFBCAAA4));
        final c = Offset(w / 2, h * 0.6);
        canvas.drawOval(Rect.fromCenter(center: c + Offset(-s * 0.06, 0), width: s * 0.18, height: s * 0.12), Paint()..color = const Color(0xFFC0A080));
        canvas.drawOval(Rect.fromCenter(center: c + Offset(s * 0.06, 0), width: s * 0.18, height: s * 0.12), Paint()..color = const Color(0xFFC0A080));
        canvas.drawLine(c, c + Offset(0, h * 0.28), Paint()
          ..color = const Color(0xFFFFF3E0)
          ..strokeWidth = s * 0.025
          ..strokeCap = StrokeCap.round);
        canvas.drawLine(c, c + Offset(0, -h * 0.2), line);
        leaf(c + Offset(0, -h * 0.2), -0.6, s * 0.12);
        leaf(c + Offset(0, -h * 0.2), math.pi + 0.6, s * 0.12);
      case PlantScene.flowerFruit:
        canvas.drawLine(Offset(w * 0.3, h * 0.9), Offset(w * 0.3, h * 0.25), line);
        for (var k = 0; k < 5; k++) {
          final a = k / 5 * math.pi * 2;
          canvas.drawCircle(Offset(w * 0.3, h * 0.25) + Offset(math.cos(a), math.sin(a)) * s * 0.06, s * 0.04, Paint()..color = const Color(0xFFF8BBD0));
        }
        canvas.drawLine(Offset(w * 0.65, h * 0.9), Offset(w * 0.65, h * 0.3), line);
        canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.67, h * 0.32, s * 0.08, s * 0.3), Radius.circular(s * 0.04)),
            Paint()..color = const Color(0xFF7CB342));
        canvas.drawCircle(Offset(w * 0.65, h * 0.3), s * 0.02, Paint()..color = _brown);
    }
  }

  @override
  bool shouldRepaint(covariant PlantScenePainter old) => old.scene != scene;
}
