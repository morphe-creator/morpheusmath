import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The two dishes are an explanatory graphic, not a recipe or a lab time scale.
final class CastawayEvaporationSample {
  const CastawayEvaporationSample(this.narrowWater, this.wideWater);
  final int narrowWater;
  final int wideWater;
  static const startWater = 5;
  static const saltEach = 3;

  bool get canCollect => narrowWater == 0 && wideWater == 0;
  int crystals(bool wide) =>
      (wide ? wideWater : narrowWater) == 0 ? saltEach : 0;
}

class CastawaySaltStage extends StatelessWidget {
  const CastawaySaltStage({super.key, required this.sceneId});
  final String sceneId;

  static const samples = <String, CastawayEvaporationSample>{
    'salt_setup': CastawayEvaporationSample(5, 5),
    'salt_later': CastawayEvaporationSample(4, 3),
    'salt_crystals': CastawayEvaporationSample(2, 0),
    'salt_equal': CastawayEvaporationSample(0, 0),
  };

  static bool hasObservation(String id) => samples.containsKey(id);
  static bool canCollectAt(String id) => samples[id]?.canCollect ?? false;

  @override
  Widget build(BuildContext context) {
    final sample = samples[sceneId];
    if (sample == null) return const SizedBox.shrink();
    final step = samples.keys.toList(growable: false).indexOf(sceneId);
    return Card(
      margin: EdgeInsets.zero,
      color: const Color(0xfffdfaf2),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          key: const ValueKey('castaway-salt-observation'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              step == 0 ? '놓은 직후 · 관찰 1/4' : '시간이 흐른 뒤 · 관찰 ${step + 1}/4',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            const Text('시작 물과 소금의 양, 장소는 같아요. 물 표면의 넓이만 달라요.'),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Dish(
                    water: sample.narrowWater,
                    crystals: sample.crystals(false),
                    wide: false,
                    step: step,
                    bothDry: sample.canCollect,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _Dish(
                    water: sample.wideWater,
                    crystals: sample.crystals(true),
                    wide: true,
                    step: step,
                    bothDry: sample.canCollect,
                  ),
                ),
              ],
            ),
            if (sample.canCollect)
              const Text(
                '먼저 마른 그릇은 달라도, 남은 소금은 두 그릇 모두 같은 양이에요.',
                key: ValueKey('castaway-same-salt'),
              ),
            const SizedBox(height: 4),
            const Text(
              '눈금과 시간은 게임 모형의 예시예요.',
              style: TextStyle(color: Color(0xff505f60), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class CastawayStoryProp extends StatelessWidget {
  const CastawayStoryProp({super.key, required this.salt});
  final bool salt;

  @override
  Widget build(BuildContext context) => salt
      ? const SizedBox(
          width: 42,
          height: 51,
          child: CustomPaint(painter: _SaltBottle()),
        )
      : const Icon(Icons.set_meal_outlined, color: Color(0xff16465c), size: 38);
}

class _SaltBottle extends CustomPainter {
  const _SaltBottle();

  @override
  void paint(Canvas canvas, Size size) {
    const teal = Color(0xff234c58);
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(5, 13, 32, 35),
      const Radius.circular(8),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xffd7eff0));
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = teal,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 4, 22, 11),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xff84563b),
    );
    final white = Paint()..color = const Color(0xfffcffff);
    final edge = Paint()
      ..color = const Color(0xff779eaa)
      ..style = PaintingStyle.stroke;
    for (final (x, y, r) in [
      (14.0, 37.0, 4.0),
      (21.0, 40.0, 5.0),
      (29.0, 36.0, 4.0),
    ]) {
      final crystal = Path()
        ..moveTo(x, y - r)
        ..lineTo(x + r, y)
        ..lineTo(x, y + r)
        ..lineTo(x - r, y)
        ..close();
      canvas.drawPath(crystal, white);
      canvas.drawPath(crystal, edge);
    }
  }

  @override
  bool shouldRepaint(covariant _SaltBottle oldDelegate) => false;
}

class _Dish extends StatelessWidget {
  const _Dish({
    required this.water,
    required this.crystals,
    required this.wide,
    required this.step,
    required this.bothDry,
  });
  final int water;
  final int crystals;
  final bool wide;
  final int step;
  final bool bothDry;

  @override
  Widget build(BuildContext context) {
    final label = wide ? '넓은 그릇' : '좁은 그릇';
    final state = water == 0
        ? '결정 ${CastawayEvaporationSample.saltEach}눈금'
        : '물 ${water}눈금 · 녹은 소금 ${CastawayEvaporationSample.saltEach}눈금';
    final status = step == 0
        ? '같은 양으로 시작'
        : bothDry
        ? '완전히 마름'
        : water == 0
        ? '먼저 마름'
        : '아직 물이 남음';
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Semantics(
            label: '$label · $state',
            image: true,
            child: SizedBox(
              width: double.infinity,
              height: 47,
              child: CustomPaint(painter: _DishDrawing(water, crystals, wide)),
            ),
          ),
          Text(
            status,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xff305359),
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            state,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xff2c4c54)),
          ),
        ],
      ),
    );
  }
}

class _DishDrawing extends CustomPainter {
  const _DishDrawing(this.water, this.crystals, this.wide);
  final int water;
  final int crystals;
  final bool wide;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final top = wide ? 17.0 : 6.0;
    final bottom = size.height - 6;
    final span = size.width * (wide ? .47 : .29);
    final bowl = Path()
      ..moveTo(x - span, top)
      ..quadraticBezierTo(x - span * .87, bottom, x - span * .59, bottom)
      ..lineTo(x + span * .59, bottom)
      ..quadraticBezierTo(x + span * .87, bottom, x + span, top);
    canvas.drawPath(
      Path.from(bowl)..close(),
      Paint()..color = const Color(0xffeee1bc),
    );
    if (water > 0) {
      final level =
          bottom -
          (bottom - top) * (.88 * water / CastawayEvaporationSample.startWater);
      canvas.save();
      canvas.clipPath(Path.from(bowl)..close());
      canvas.drawRect(
        Rect.fromLTRB(0, level, size.width, bottom),
        Paint()..color = const Color(0xff64b7c4),
      );
      canvas.drawLine(
        Offset(x - span, level),
        Offset(x + span, level),
        Paint()
          ..color = const Color(0xff237084)
          ..strokeWidth = 1.4,
      );
      canvas.restore();
    }
    for (var i = 0; i < crystals; i++) {
      final cx = x + (i - (crystals - 1) / 2) * math.min(11, span * .42);
      final y = bottom - 5 - (i.isEven ? 1.5 : 0);
      final p = Path()
        ..moveTo(cx, y - 3.6)
        ..lineTo(cx + 4, y)
        ..lineTo(cx, y + 3.6)
        ..lineTo(cx - 4, y)
        ..close();
      canvas.drawPath(p, Paint()..color = const Color(0xfffbffff));
      canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xff3c7780)
          ..strokeWidth = 1,
      );
    }
    canvas.drawPath(
      bowl,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xff634a36)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DishDrawing oldDelegate) =>
      water != oldDelegate.water ||
      crystals != oldDelegate.crystals ||
      wide != oldDelegate.wide;
}
