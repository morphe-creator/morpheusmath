/// 과학 실험 · 조작 화면(InteractionSpec) → 인쇄용 정지 표현 (2026-12-14).
///
/// 앱에서 슬라이더로 움직이는 실험은 진행값 2~3컷 키프레임([ConceptFigureStrip])으로,
/// 분류 활동은 바구니별 표로 옮긴다. 컷 그림은 [LabSnapshotCard] 를 래스터화한다 (앱 색 · 구간 색 그대로).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart' as t;

import '../model/worksheet_model.dart';

String _fmt(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

const _marks = ['①', '②', '③', '④', '⑤', '⑥'];

/// 슬라이더 실험에서 찍을 진행값: 구간이 2개 이상이면 구간 가운데(최대 3컷), 아니면 처음 · 가운데 · 끝
List<double> labKeyframes(t.SliderLabSpec s) {
  double snap(double x) {
    final st = s.step <= 0 ? 1.0 : s.step;
    final v = s.min + ((x - s.min) / st).round() * st;
    return v.clamp(s.min, s.max).toDouble();
  }

  if (s.zones.length >= 2) {
    final zs = s.zones.length <= 3 ? s.zones : [s.zones.first, s.zones[s.zones.length ~/ 2], s.zones.last];
    return [for (final z in zs) snap((z.from.clamp(s.min, s.max) + z.to.clamp(s.min, s.max)) / 2)];
  }
  return [s.min, snap((s.min + s.max) / 2), s.max];
}

/// 실험 · 조작 하나 → 개념 블록들 (호롱이 안내 + 키프레임 컷 또는 표)
List<ConceptBlock> interactionBlocks(t.InteractionSpec it) {
  final guide = <ConceptBlock>[if (it.guide.trim().isNotEmpty) ConceptDialogue([(DialogueSpeaker.horong, it.guide)])];
  switch (it) {
    case t.SliderLabSpec():
      final xs = labKeyframes(it);
      return [
        ...guide,
        ConceptFigureStrip([
          for (var i = 0; i < xs.length; i++)
            FigureStripCut(
              figure: MaterialFigure('lab:${it.title}:${xs[i]}', () => LabSnapshotCard(it, xs[i]), aspect: 1.15),
              label: '${_marks[i]} ${it.varLabel} ${_fmt(xs[i])}${it.unit.isEmpty ? '' : ' ${it.unit}'}${it.zoneAt(xs[i]) == null ? '' : ' · ${it.zoneAt(xs[i])!.label}'}',
              detail: [
                for (final r in it.readouts) '${r.label} ${_fmt(r.f(xs[i]))}${r.unit.isEmpty ? '' : ' ${r.unit}'}',
                if (it.zoneAt(xs[i]) case final z?) z.note,
              ].where((s) => s.trim().isNotEmpty).join('  ·  '),
            ),
        ], title: '실험 · ${it.title}'),
      ];
    case t.DepthProbeSpec():
      final bands = it.bands.length <= 3 ? it.bands : [it.bands.first, it.bands[it.bands.length ~/ 2], it.bands.last];
      return [
        ...guide,
        ConceptFigureStrip([
          for (var i = 0; i < bands.length; i++)
            FigureStripCut(
              label: '${_marks[i]} 깊이 ${(bands[i].fromKm + bands[i].toKm) ~/ 2} km',
              detail: '**${bands[i].name}** · ${bands[i].state} · ${bands[i].note}',
            ),
        ], title: '탐사 · ${it.title}'),
      ];
    case t.SortSpec():
      return [
        ...guide,
        ConceptTable([
          ['구분', '해당하는 것'],
          for (var b = 0; b < it.bins.length; b++) [it.bins[b], [for (final x in it.items) if (x.bin == b) x.label].join(', ')],
        ], caption: it.title, colFlex: const [3, 8]),
      ];
  }
}

/// 슬라이더 실험 한 순간: 조건값 · 구간(상태) · 측정 막대
class LabSnapshotCard extends StatelessWidget {
  const LabSnapshotCard(this.spec, this.x, {super.key});
  final t.SliderLabSpec spec;
  final double x;

  static const _ink = Color(0xFF1A2332);
  static const _muted = Color(0xFF4B5563);

  @override
  Widget build(BuildContext context) {
    final z = spec.zoneAt(x);
    final accent = z?.color ?? const Color(0xFF2F6FDE);
    final ratio = spec.max == spec.min ? 0.0 : ((x - spec.min) / (spec.max - spec.min)).clamp(0.0, 1.0);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(22),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 560,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Text(spec.varLabel, style: const TextStyle(fontSize: 24, color: _muted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('${_fmt(x)}${spec.unit.isEmpty ? '' : ' ${spec.unit}'}', style: const TextStyle(fontSize: 52, color: _ink, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            // 조건 눈금 (현재 위치 표시)
            LayoutBuilder(builder: (_, c) {
              return SizedBox(
                height: 26,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 0, right: 0, top: 10, child: Container(height: 6, decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(3)))),
                  for (final zz in spec.zones)
                    Positioned(
                      left: c.maxWidth * ((zz.from - spec.min) / (spec.max - spec.min)).clamp(0.0, 1.0),
                      width: c.maxWidth * (((zz.to - zz.from) / (spec.max - spec.min)).clamp(0.0, 1.0)),
                      top: 10,
                      child: Container(height: 6, color: zz.color.withValues(alpha: .55)),
                    ),
                  Positioned(left: (c.maxWidth - 22) * ratio, top: 0, child: Container(width: 22, height: 26, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(6)))),
                ]),
              );
            }),
            if (z != null) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: z.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(999), border: Border.all(color: z.color, width: 2)),
                  child: Text(z.label, style: TextStyle(fontSize: 26, color: z.color, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
            for (final r in spec.readouts) ...[
              const SizedBox(height: 14),
              Text(r.label, style: const TextStyle(fontSize: 22, color: _muted, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Row(children: [
                Expanded(
                  child: Container(
                    height: 18,
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(9)),
                    child: FractionallySizedBox(
                      widthFactor: r.max <= 0 ? 0 : (r.f(x) / r.max).clamp(0.0, 1.0),
                      child: Container(decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(9))),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text('${_fmt(r.f(x))}${r.unit.isEmpty ? '' : ' ${r.unit}'}', style: const TextStyle(fontSize: 24, color: _ink, fontWeight: FontWeight.w700)),
              ]),
            ],
          ]),
        ),
      ),
    );
  }
}
