import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/pile_work.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 큰 PE / KE / 한 일 막대 + 시간 그래프(플레이헤드).
class PileLabGraphPair extends StatelessWidget {
  const PileLabGraphPair({super.key, required this.run});

  final PileWorkRun run;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              _Swatch(color: Color(0xFF80CBC4), label: 'PE', square: true),
              SizedBox(width: 8),
              _Swatch(color: Color(0xFFFFF59D), label: 'KE', square: true),
              SizedBox(width: 8),
              _Swatch(color: Color(0xFFFFB74D), label: '한 일', square: true),
              SizedBox(width: 10),
              _Swatch(color: Color(0xFF80CBC4), label: '은설'),
              SizedBox(width: 8),
              _Swatch(color: Color(0xFFFFB74D), label: '흑설'),
            ],
          ),
        ),
        Expanded(
          flex: 7,
          child: _card(
            title: '에너지  PE · KE · 한 일',
            caption: '떨어질 때 PE→KE, 박히면 KE→한 일',
            child: PileEnergyBars(run: run),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          flex: 3,
          child: _card(
            title: '시간에 따른 에너지',
            caption: '노란 점 = 지금',
            child: PileLiveGraph(run: run),
          ),
        ),
      ],
    );
  }

  Widget _card({
    required String title,
    required String caption,
    required Widget child,
  }) {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: Column(
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: LabChrome.cream,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: LabChrome.cream.withValues(alpha: 0.78),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class PileEnergyBars extends StatelessWidget {
  const PileEnergyBars({super.key, required this.run});

  final PileWorkRun run;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _EnergyBarPainter(run: run, stamp: run.t),
      child: const SizedBox.expand(),
    );
  }
}

class _EnergyBarPainter extends CustomPainter {
  _EnergyBarPainter({required this.run, required this.stamp});

  final PileWorkRun run;
  final double stamp;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 16) return;
    final ceiling = math.max(1.0, run.maxE0 * 1.08);
    final mid = size.width / 2;
    _trio(
      canvas,
      Rect.fromLTWH(4, 4, mid - 10, size.height - 8),
      pe: run.peOf(run.eun, run.eunMassKg),
      ke: run.keOf(run.eun, run.eunMassKg),
      work: run.eun.work,
      e0: run.eunE0,
      ceiling: ceiling,
      who: '은설',
      accent: const Color(0xFF80CBC4),
    );
    _trio(
      canvas,
      Rect.fromLTWH(mid + 2, 4, mid - 10, size.height - 8),
      pe: run.peOf(run.heuk, run.heukMassKg),
      ke: run.keOf(run.heuk, run.heukMassKg),
      work: run.heuk.work,
      e0: run.heukE0,
      ceiling: ceiling,
      who: '흑설',
      accent: const Color(0xFFFFB74D),
    );
  }

  void _trio(
    Canvas canvas,
    Rect box, {
    required double pe,
    required double ke,
    required double work,
    required double e0,
    required double ceiling,
    required String who,
    required Color accent,
  }) {
    _who(canvas, who, accent, Offset(box.left, box.top));
    final barTop = box.top + 14;
    final barBot = box.bottom - 16;
    final gap = 6.0;
    final w = (box.width - gap * 2) / 3;
    _bar(
      canvas,
      Rect.fromLTWH(box.left, barTop, w, barBot - barTop),
      value: pe,
      ceiling: ceiling,
      color: const Color(0xFF80CBC4),
      label: 'PE',
    );
    _bar(
      canvas,
      Rect.fromLTWH(box.left + w + gap, barTop, w, barBot - barTop),
      value: ke,
      ceiling: ceiling,
      color: const Color(0xFFFFF59D),
      label: 'KE',
    );
    _bar(
      canvas,
      Rect.fromLTWH(box.left + (w + gap) * 2, barTop, w, barBot - barTop),
      value: work,
      ceiling: ceiling,
      color: const Color(0xFFFFB74D),
      label: '한 일',
      markE0: true,
      e0: e0,
    );
  }

  void _who(Canvas canvas, String who, Color color, Offset o) {
    final tp = TextPainter(
      text: TextSpan(
        text: who,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  void _bar(
    Canvas canvas,
    Rect box, {
    required double value,
    required double ceiling,
    required Color color,
    required String label,
    bool markE0 = false,
    double e0 = 0,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(5)),
      Paint()..color = LabChrome.navy.withValues(alpha: 0.45),
    );
    final h = (value / ceiling).clamp(0.0, 1.0) * box.height;
    final fill = Rect.fromLTWH(box.left, box.bottom - h, box.width, h);
    canvas.drawRRect(
      RRect.fromRectAndRadius(fill, const Radius.circular(5)),
      Paint()..color = color,
    );
    if (markE0) {
      final top = box.bottom - (e0 / ceiling).clamp(0.0, 1.0) * box.height;
      canvas.drawLine(
        Offset(box.left, top),
        Offset(box.right, top),
        Paint()
          ..color = LabChrome.cream.withValues(alpha: 0.9)
          ..strokeWidth = 1.5,
      );
    }
    _caption(
      canvas,
      PileWork.formatNumber(value, maxDecimals: 0),
      Offset(box.left, box.bottom + 1),
      box.width,
      10,
    );
    _caption(canvas, label, Offset(box.left, box.top + 2), box.width, 10);
  }

  void _caption(
    Canvas canvas,
    String text,
    Offset o,
    double width,
    double size,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: LabChrome.creamSoft,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    tp.paint(canvas, Offset(o.dx + (width - tp.width) / 2, o.dy));
  }

  @override
  bool shouldRepaint(covariant _EnergyBarPainter oldDelegate) {
    return oldDelegate.stamp != stamp;
  }
}

class PileLiveGraph extends StatelessWidget {
  const PileLiveGraph({super.key, required this.run});

  final PileWorkRun run;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PileGraphPainter(run: run, stamp: run.t),
      child: const SizedBox.expand(),
    );
  }
}

class _PileGraphPainter extends CustomPainter {
  _PileGraphPainter({required this.run, required this.stamp});

  final PileWorkRun run;
  final double stamp;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    const padL = 36.0;
    const padB = 20.0;
    const padT = 8.0;
    const padR = 10.0;
    final plot = Rect.fromLTWH(
      padL,
      padT,
      size.width - padL - padR,
      size.height - padT - padB,
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    final tVac = math.max(
      PileWork.fallTime(run.eunHeightM) +
          PileWork.driveTime(
            massKg: run.eunMassKg,
            heightM: run.eunHeightM,
            frictionN: run.eunF,
          ),
      PileWork.fallTime(run.heukHeightM) +
          PileWork.driveTime(
            massKg: run.heukMassKg,
            heightM: run.heukHeightM,
            frictionN: run.heukF,
          ),
    );
    final tMax = math.max(
      1.2,
      run.bothDone
          ? math.max(run.eun.doneTime ?? run.t, run.heuk.doneTime ?? run.t)
          : math.max(run.t, tVac) * 1.2,
    );
    var yMax = math.max(run.maxE0, 1) * 1.12;
    for (final s in run.samples) {
      yMax = math.max(yMax, s.eunPe + s.eunKe + s.eunW);
      yMax = math.max(yMax, s.heukPe + s.heukKe + s.heukW);
    }

    Offset map(double t, double y) {
      final px = plot.left + (t / tMax) * plot.width;
      final py = plot.bottom - (y / yMax) * plot.height;
      return Offset(px, py);
    }

    _grid(canvas, plot, tMax, yMax, map);

    final axis = Paint()
      ..color = LabChrome.cream.withValues(alpha: 0.75)
      ..strokeWidth = 1.3;
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.right, plot.bottom),
      axis,
    );
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.left, plot.top),
      axis,
    );
    _label(canvas, 't (s)', Offset(plot.right - 28, plot.bottom + 5), 10);
    _label(canvas, 'E (J)', Offset(2, plot.top - 1), 10);

    _series(canvas, map, (s) => s.eunPe, const Color(0x6680CBC4), width: 1.5);
    _series(canvas, map, (s) => s.eunKe, const Color(0x99FFF59D), width: 1.5);
    _series(canvas, map, (s) => s.eunW, const Color(0xFF80CBC4), width: 2.4);
    _series(canvas, map, (s) => s.heukPe, const Color(0x66FFB74D), width: 1.5);
    _series(canvas, map, (s) => s.heukKe, const Color(0x99FFCC80), width: 1.5);
    _series(canvas, map, (s) => s.heukW, const Color(0xFFFFB74D), width: 2.4);

    final playX = map(run.t, 0).dx;
    canvas.drawLine(
      Offset(playX, plot.top),
      Offset(playX, plot.bottom),
      Paint()
        ..color = const Color(0xFFFFF59D).withValues(alpha: 0.85)
        ..strokeWidth = 1.6,
    );
  }

  void _series(
    Canvas canvas,
    Offset Function(double, double) map,
    double Function(PileSample) yOf,
    Color color, {
    double width = 2.3,
  }) {
    if (run.samples.isEmpty) return;
    final path = Path();
    for (var i = 0; i < run.samples.length; i++) {
      final s = run.samples[i];
      final p = map(s.t, yOf(s));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..color = color
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(120, 0),
          [color.withValues(alpha: 0.75), color],
        ),
    );
    final last = run.samples.last;
    final live = map(last.t, yOf(last));
    canvas.drawCircle(live, 3.2, Paint()..color = const Color(0xFFFFF59D));
  }

  void _grid(
    Canvas canvas,
    Rect plot,
    double tMax,
    double yMax,
    Offset Function(double, double) map,
  ) {
    final tTicks = _niceTicks(0, tMax);
    final yTicks = _niceTicks(0, yMax);
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (final t in tTicks) {
      if (t <= 0) continue;
      final x = map(t, 0).dx;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);
      _label(
        canvas,
        PileWork.formatNumber(t, maxDecimals: 1),
        Offset(x - 8, plot.bottom + 3),
        10,
      );
    }
    _label(canvas, '0', Offset(plot.left - 2, plot.bottom + 3), 10);
    for (final y in yTicks) {
      final p = map(0, y);
      if (y.abs() > 1e-9) {
        canvas.drawLine(Offset(plot.left, p.dy), Offset(plot.right, p.dy), grid);
      }
      _label(
        canvas,
        PileWork.formatNumber(y, maxDecimals: 1),
        Offset(4, p.dy - 6),
        10,
      );
    }
  }

  List<double> _niceTicks(double min, double max) {
    final span = (max - min).abs();
    if (span < 1e-9) return [min];
    final raw = span / 4;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    var step = mag;
    final err = raw / mag;
    if (err > 7.5) {
      step = 10 * mag;
    } else if (err > 3.5) {
      step = 5 * mag;
    } else if (err > 1.5) {
      step = 2 * mag;
    }
    final ticks = <double>[];
    var v = (min / step).floor() * step;
    if (v < min - 1e-9) v += step;
    while (v <= max + step * 0.01) {
      ticks.add(double.parse(v.toStringAsFixed(6)));
      v += step;
    }
    return ticks;
  }

  void _label(Canvas canvas, String text, Offset o, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: LabChrome.cream.withValues(alpha: 0.85),
          fontSize: size,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(covariant _PileGraphPainter oldDelegate) {
    return oldDelegate.stamp != stamp;
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    this.square = false,
  });
  final Color color;
  final String label;
  final bool square;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: square ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: square ? BorderRadius.circular(2) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: LabChrome.creamSoft,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
