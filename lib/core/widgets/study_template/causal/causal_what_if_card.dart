/// "만약 ~라면?" 카드: 원인(슬라이더 · 켜기/끄기)을 바꾸면 결과 막대와 한 줄 풀이가 따라 움직인다.
library;

import 'package:flutter/material.dart';

import 'causal_specs.dart';
import 'causal_style.dart';

class CausalWhatIfCard extends StatefulWidget {
  const CausalWhatIfCard({super.key, required this.spec, this.reduceMotion, this.accent = const Color(0xFFE0703A), this.onChanged, this.onGoal});

  final CausalWhatIfSpec spec;
  final bool? reduceMotion;
  final Color accent;
  final ValueChanged<List<double>>? onChanged;

  /// 목표([CausalWhatIfSpec.goal])를 처음 이뤘을 때(목표가 없으면 처음 움직였을 때).
  final VoidCallback? onGoal;

  @override
  State<CausalWhatIfCard> createState() => _CausalWhatIfCardState();
}

class _CausalWhatIfCardState extends State<CausalWhatIfCard> {
  late List<double> _v = [for (final k in widget.spec.knobs) k.initial];
  bool _goalSent = false;

  void _set(int i, double x) {
    setState(() => _v = [..._v]..[i] = x);
    widget.onChanged?.call(_v);
    final g = widget.spec.goal;
    if (!_goalSent && (g == null || g(_v))) {
      _goalSent = true;
      widget.onGoal?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.spec;
    final rm = causalReduceMotion(context, widget.reduceMotion);
    final dur = rm ? Duration.zero : const Duration(milliseconds: 420);
    return Container(
      key: const ValueKey('causal-whatif-card'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: CausalColors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CausalColors.tint(widget.accent, .45), width: 1.6),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Icon(Icons.tune_rounded, size: 18, color: widget.accent),
          const SizedBox(width: 4),
          Expanded(child: Text(s.title, style: causalText(14.5, weight: FontWeight.w900))),
        ]),
        const SizedBox(height: 4),
        for (var i = 0; i < s.knobs.length; i++) _knob(i),
        const SizedBox(height: 4),
        for (var g = 0; g < s.gauges.length; g++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _GaugeBar(key: ValueKey('causal-gauge-$g'), gauge: s.gauges[g], values: _v, duration: dur, color: g.isEven ? CausalColors.result : const Color(0xFF2F6FB3)),
          ),
        const SizedBox(height: 2),
        AnimatedSwitcher(
          duration: dur,
          child: Container(
            key: ValueKey('causal-whatif-caption-${s.caption(_v)}'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: CausalColors.tint(widget.accent, .12), borderRadius: BorderRadius.circular(10)),
            child: Text(s.caption(_v), style: causalText(13.5, weight: FontWeight.w800)),
          ),
        ),
        if (s.note != null) ...[
          const SizedBox(height: 4),
          Text(s.note!, style: causalText(11.5, color: CausalColors.inkSoft)),
        ],
      ]),
    );
  }

  Widget _knob(int i) {
    final k = widget.spec.knobs[i];
    if (k.toggle) {
      final on = _v[i] >= .5;
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: InkWell(
          key: ValueKey('causal-knob-$i'),
          borderRadius: BorderRadius.circular(10),
          onTap: () => _set(i, on ? 0 : 1),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 40,
                height: 24,
                padding: const EdgeInsets.all(3),
                alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(color: on ? widget.accent : CausalColors.line, borderRadius: BorderRadius.circular(12)),
                child: Container(width: 18, height: 18, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(k.label, style: causalText(14, weight: on ? FontWeight.w900 : FontWeight.w600))),
            ]),
          ),
        ),
      );
    }
    return Row(children: [
      Flexible(flex: 4, child: Text('${k.label} ${_fmt(_v[i])}${k.unit}', style: causalText(13.5, weight: FontWeight.w800))),
      Expanded(
        flex: 6,
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(trackHeight: 5, activeTrackColor: widget.accent, thumbColor: widget.accent),
          child: Slider(
            key: ValueKey('causal-knob-$i'),
            value: _v[i],
            min: k.min,
            max: k.max,
            divisions: k.divisions,
            onChanged: (x) => _set(i, x),
          ),
        ),
      ),
    ]);
  }

  String _fmt(double x) => x == x.roundToDouble() ? x.toStringAsFixed(0) : x.toStringAsFixed(1);
}

class _GaugeBar extends StatelessWidget {
  const _GaugeBar({super.key, required this.gauge, required this.values, required this.duration, required this.color});

  final CausalGauge gauge;
  final List<double> values;
  final Duration duration;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final v = gauge.value(values).clamp(0, gauge.max).toDouble();
    final text = gauge.format?.call(v) ?? v.toStringAsFixed(0);
    return Row(children: [
      SizedBox(width: 96 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3), child: Text(gauge.label, style: causalText(13, weight: FontWeight.w800))),
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) => Stack(children: [
            Container(height: 16, decoration: BoxDecoration(color: CausalColors.line.withValues(alpha: .6), borderRadius: BorderRadius.circular(8))),
            AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              height: 16,
              width: box.maxWidth * (gauge.max == 0 ? 0 : v / gauge.max),
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
            ),
          ]),
        ),
      ),
      const SizedBox(width: 6),
      Text(text, style: causalText(13, weight: FontWeight.w900)),
    ]);
  }
}
