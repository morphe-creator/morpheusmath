/// 초3 「매일 화분」 기록 회고 카드 + 성장 비교 보기.
///
/// 초6 「식물의 구조와 기능」 첫 시간에 그대로 열 수 있어요:
/// `ElemSciPlantRetroScreen()` (저장소를 스스로 열어요) 또는 `ElemSciPlantRetroScreen(mission: m)`.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_content.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_store.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_controller.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_widgets.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';

/// 비교 그래프 선 색(흰 바탕 3:1 이상).
const kPlantSeriesColors = [Color(0xFF2E7D32), Color(0xFFC62828), Color(0xFF1565C0)];

class ElemSciPlantRetroScreen extends StatefulWidget {
  const ElemSciPlantRetroScreen({super.key, this.mission, this.store, this.clock = const ElemSciPlantSystemClock()});

  final ElemSciPlantMission? mission;
  final ElemSciPlantStore? store;
  final ElemSciPlantClock clock;

  @override
  State<ElemSciPlantRetroScreen> createState() => _ElemSciPlantRetroScreenState();
}

class _ElemSciPlantRetroScreenState extends State<ElemSciPlantRetroScreen> {
  ElemSciPlantMission? _m;
  bool _owns = false;

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  Future<void> _init() async {
    var m = widget.mission;
    if (m == null) {
      m = ElemSciPlantMission(store: widget.store ?? await ElemSciPlantStore.open(), clock: widget.clock);
      _owns = true;
      await m.load();
    }
    if (!mounted) {
      if (_owns) m.dispose();
      return;
    }
    setState(() => _m = m);
  }

  @override
  void dispose() {
    if (_owns) _m?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = _m;
    final pot = m?.retroPot;
    return Scaffold(
      backgroundColor: ElemSciColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            const ElemSciTopBar(
              title: '내 화분 돌아보기',
              subtitle: '초3 매일 화분 → 초6 식물의 구조와 기능',
              accent: ElemSciPlantPalette.retro,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: m == null
                    ? const Center(child: CircularProgressIndicator())
                    : pot == null
                        ? const Center(
                            key: ValueKey('plant-retro-empty'),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: ElemSciBubble(
                                child: Text('아직 키운 화분이 없어요. 화분을 키우면 여기에 기록이 모여요!',
                                    style: TextStyle(color: ElemSciColors.ink, fontSize: 16, fontWeight: FontWeight.w800)),
                              ),
                            ),
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 9, child: _compare(m, pot)),
                              const SizedBox(width: 12),
                              Expanded(flex: 11, child: _cards(pot)),
                            ],
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compare(ElemSciPlantMission m, PlantPot pot) {
    final pots = m.comparePots;
    final last = pot.records.isEmpty ? PlantStage.seed : pot.records.last.stage;
    return ElemSciScrollPane(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlantPanel(
            key: const ValueKey('plant-compare'),
            title: '성장 비교 보기',
            emoji: '📊',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: CustomPaint(
                    key: const ValueKey('plant-compare-chart'),
                    painter: PlantGrowthChartPainter([
                      for (var i = 0; i < pots.length; i++) (kPlantSeriesColors[i % 3], pots[i].heights),
                    ]),
                  ),
                ),
                const SizedBox(height: 6),
                const Text('가로: 키운 날 · 세로: 키(블록 칸)',
                    style: TextStyle(color: ElemSciColors.inkSoft, fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 4),
                for (var i = 0; i < pots.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      key: ValueKey('plant-compare-legend-$i'),
                      children: [
                        Container(width: 18, height: 6, color: kPlantSeriesColors[i % 3]),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${pots[i].species.name} · ${pots[i].dayIndex}일 · 키 ${pots[i].height}칸 · ${pots[i].stage.label}',
                            style: const TextStyle(color: ElemSciColors.ink, fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          PlantPanel(
            key: const ValueKey('plant-then-now'),
            title: '첫날과 마지막 모습',
            emoji: '🪴',
            child: Row(
              children: [
                Expanded(child: _snap('첫날 (씨앗)', pot.species, PlantStage.seed)),
                const SizedBox(width: 8),
                Expanded(child: _snap('마지막 (${last.label})', pot.species, last)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _snap(String label, PlantSpecies sp, PlantStage st) => Column(
        children: [
          SizedBox(height: 110, child: Center(child: ElemSciPlantStageArt(species: sp, stage: st))),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: ElemSciColors.ink, fontWeight: FontWeight.w900, fontSize: 14)),
        ],
      );

  Widget _cards(PlantPot pot) {
    final cards = buildPlantRetroCards(pot);
    return ElemSciScrollPane(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElemSciBubble(
            child: Text(
              '초3 때 ${pot.species.name}를 ${pot.dayIndex}일 동안 돌봤어요. 그때 한 일이 초6 과학과 이어져요!',
              style: const TextStyle(color: ElemSciColors.ink, fontSize: 16, fontWeight: FontWeight.w800, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
          for (final c in cards) _retroCard(c),
        ],
      ),
    );
  }

  Widget _retroCard(PlantRetroCard c) {
    return PlantPanel(
      key: ValueKey('plant-retro-card-${c.id}'),
      title: c.title,
      emoji: '🔗',
      child: LayoutBuilder(builder: (context, box) {
        final art = SizedBox(
          width: math.min(180.0, box.maxWidth * 0.4),
          child: ElemSciPlantSceneArt(slotId: plantRetroSlot(c.id), scene: c.scene),
        );
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('그때: ${c.then}',
                style: const TextStyle(color: ElemSciColors.ink, fontWeight: FontWeight.w800, fontSize: 15, height: 1.35)),
            const SizedBox(height: 4),
            Text('이제: ${c.now}',
                style: const TextStyle(color: ElemSciPlantPalette.rightInk, fontWeight: FontWeight.w900, fontSize: 15, height: 1.35)),
          ],
        );
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [art, const SizedBox(width: 10), Expanded(child: text)]);
      }),
    );
  }
}

/// 화분별 키 변화 꺾은선(글자 없음 — 설명은 그래프 밖 범례에).
class PlantGrowthChartPainter extends CustomPainter {
  PlantGrowthChartPainter(this.series);

  final List<(Color, List<int>)> series;

  @override
  void paint(Canvas canvas, Size size) {
    final pad = 10.0;
    final rect = Rect.fromLTRB(pad, pad, size.width - pad, size.height - pad);
    canvas.drawRRect(RRect.fromRectAndRadius(rect.inflate(6), const Radius.circular(12)), Paint()..color = Colors.white);
    final grid = Paint()
      ..color = const Color(0xFFEAE4D8)
      ..strokeWidth = 1;
    var maxH = 4;
    var maxD = 4;
    for (final (_, hs) in series) {
      if (hs.isNotEmpty) maxH = math.max(maxH, hs.reduce(math.max));
      maxD = math.max(maxD, hs.length);
    }
    for (var i = 0; i <= maxH; i++) {
      final y = rect.bottom - rect.height * i / maxH;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), grid);
    }
    for (var si = 0; si < series.length; si++) {
      final (color, hs) = series[si];
      if (hs.isEmpty) continue;
      // 먼저 그리는 선을 더 굵게 해서 겹쳐도 두 선이 다 보여요.
      final paint = Paint()
        ..color = color
        ..strokeWidth = 3.0 + 3.0 * (series.length - 1 - si)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round;
      final path = Path();
      for (var d = 0; d < hs.length; d++) {
        final p = Offset(
          rect.left + (maxD <= 1 ? 0 : rect.width * d / (maxD - 1)),
          rect.bottom - rect.height * hs[d] / maxH,
        );
        if (d == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(path, paint);
      final lastP = Offset(
        rect.left + (maxD <= 1 ? 0 : rect.width * (hs.length - 1) / (maxD - 1)),
        rect.bottom - rect.height * hs.last / maxH,
      );
      canvas.drawCircle(lastP, 5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant PlantGrowthChartPainter old) => true;
}
