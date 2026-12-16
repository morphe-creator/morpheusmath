/// 실험실 게임: 조작 변인 값을 골라 「실험하기」 → 측정값이 목표와 같으면 다음 라운드.
/// (열평형 혼합 · 용수철 · 보일 법칙 · 옴의 법칙 · 일정 성분비 · 낙하 에너지 공용)
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_flow.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_widgets.dart';

class HighIntSciLabGameView extends StatefulWidget {
  const HighIntSciLabGameView({super.key, required this.game, required this.accent, required this.onDone});

  final HighIntSciLabGame game;
  final int accent;
  final ValueChanged<int> onDone;

  @override
  State<HighIntSciLabGameView> createState() => _HighIntSciLabGameViewState();
}

class _HighIntSciLabGameViewState extends State<HighIntSciLabGameView> {
  int _round = 0;
  int _mistakes = 0;
  double? _sel;
  final List<(double, double)> _tries = [];
  bool _cleared = false;

  HighIntSciLabGame get g => widget.game;
  HighIntSciLabRound get r => g.rounds[_round];

  double _out(double x) => g.model.compute(r.params, x);

  void _run() {
    final x = _sel;
    if (x == null || _cleared) return;
    final y = _out(x);
    setState(() {
      _tries.add((x, y));
      if ((y - r.target).abs() < 1e-6) {
        _cleared = true;
      } else {
        _mistakes++;
      }
    });
  }

  void _nextRound() {
    if (_round + 1 >= g.rounds.length) {
      widget.onDone(_mistakes);
      return;
    }
    setState(() {
      _round++;
      _sel = null;
      _tries.clear();
      _cleared = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 640;
      final meter = StudyTextPane.left(child: _meterPane());
      final controls = StudyTextPane.right(child: _controls());
      if (wide) {
        return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 42, child: SingleChildScrollView(child: meter)),
          Expanded(flex: 58, child: SingleChildScrollView(child: controls)),
        ]);
      }
      return SingleChildScrollView(child: Column(children: [controls, meter]));
    });
  }

  Widget _meterPane() {
    final last = _tries.isEmpty ? null : _tries.last;
    final unit = g.outputUnit;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Container(
        key: const ValueKey('high-is-lab-meter'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: HighIntSciColors.soft(widget.accent), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('🎯 목표 ${g.outputLabel}: ${highIntSciNum(r.target)} $unit',
                style: const TextStyle(color: StudyColors.ink, fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(
              last == null ? '측정값: 아직 실험 전' : '측정값: ${highIntSciNum(last.$2)} $unit',
              key: const ValueKey('high-is-lab-reading'),
              style: TextStyle(
                color: last == null ? StudyColors.inkSoft : (_cleared ? HighIntSciColors.good : HighIntSciColors.bad),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(height: 26, child: CustomPaint(painter: _BarPainter(target: r.target, value: last?.$2, max: _scaleMax(), accent: widget.accent))),
            if (_tries.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '기록: ${_tries.map((t) => '${highIntSciNum(t.$1)} ${g.inputUnit}→${highIntSciNum(t.$2)}').join(' · ')}',
                style: const TextStyle(color: StudyColors.inkSoft, fontSize: 13, fontWeight: FontWeight.w700, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }

  double _scaleMax() {
    var m = r.target;
    for (final v in g.values) {
      final y = _out(v);
      if (y > m) m = y;
    }
    return m * 1.1;
  }

  Widget _controls() {
    final last = _tries.isEmpty ? null : _tries.last;
    String? feedback;
    if (_cleared) {
      feedback = '정확해요! ${g.inputLabel} ${highIntSciNum(r.answer)} ${g.inputUnit}에서 목표를 맞췄어요.';
    } else if (last != null) {
      feedback = last.$2 > r.target ? '목표보다 커요. 값을 바꿔 다시 실험해 봐요.' : '목표보다 작아요. 값을 바꿔 다시 실험해 봐요.';
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('라운드 ${_round + 1} / ${g.rounds.length} · ${r.prompt}',
              key: const ValueKey('high-is-lab-prompt'),
              style: const TextStyle(color: StudyColors.ink, fontSize: 17, fontWeight: FontWeight.w800, height: 1.4)),
          const SizedBox(height: 8),
          Text('${g.inputLabel} 고르기', style: const TextStyle(color: StudyColors.inkSoft, fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var k = 0; k < g.values.length; k++)
                ChoiceChip(
                  key: ValueKey('high-is-lab-value-$k'),
                  label: Text('${highIntSciNum(g.values[k])} ${g.inputUnit}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  selected: _sel == g.values[k],
                  selectedColor: HighIntSciColors.tint(widget.accent),
                  side: BorderSide(color: HighIntSciColors.soft(widget.accent)),
                  onSelected: _cleared ? null : (_) => setState(() => _sel = g.values[k]),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (feedback != null) ...[
            Text(feedback,
                key: const ValueKey('high-is-lab-feedback'),
                style: TextStyle(color: _cleared ? HighIntSciColors.good : HighIntSciColors.bad, fontSize: 15, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
          ],
          _cleared
              ? HighIntSciButton(
                  key: const ValueKey('high-is-lab-next'),
                  label: _round + 1 < g.rounds.length ? '다음 라운드' : '결과 보기',
                  icon: Icons.arrow_forward_rounded,
                  accent: widget.accent,
                  onTap: _nextRound,
                )
              : HighIntSciButton(
                  key: const ValueKey('high-is-lab-run'),
                  label: '실험하기',
                  icon: Icons.science_rounded,
                  accent: widget.accent,
                  onTap: _sel == null ? null : _run,
                ),
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({required this.target, required this.value, required this.max, required this.accent});

  final double target;
  final double? value;
  final double max;
  final int accent;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10));
    canvas.drawRRect(r, Paint()..color = const Color(0xFFF1EDE4));
    if (value != null) {
      final w = (value! / max).clamp(0.0, 1.0) * size.width;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, size.height), const Radius.circular(10)),
        Paint()..color = Color.lerp(Color(accent), Colors.white, 0.35)!,
      );
    }
    final tx = (target / max).clamp(0.0, 1.0) * size.width;
    canvas.drawLine(Offset(tx, -2), Offset(tx, size.height + 2), Paint()
      ..color = StudyColors.ink
      ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.value != value || old.target != target || old.max != max;
}
