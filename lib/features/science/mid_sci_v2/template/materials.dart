// 자료 카드 렌더러: 표 · 꺾은선 그래프 · 막대그래프 (문제/해설/자료 소통 공용)
import 'package:flutter/material.dart';
import '../common.dart';
import '../graph.dart';
import 'spec.dart';

String fmtNum(num x) => x == x.roundToDouble() ? x.toInt().toString() : x.toString();

class MaterialCard extends StatelessWidget {
  const MaterialCard(this.m, {super.key});
  final MaterialSpec m;
  @override
  Widget build(BuildContext context) {
    final m = this.m;
    return switch (m) {
      GraphSpec() => CardBox(pad: 8, child: Column(children: [Expanded(child: _Graph(m)), _caption(m.caption)])),
      TableSpec() => CardBox(pad: 10, child: Column(children: [Expanded(child: _Table(m)), _caption(m.caption)])),
      BarSpec() => CardBox(pad: 10, child: Column(children: [Expanded(child: _Bars(m)), _caption(m.caption)])),
      _ => const SizedBox.shrink(),
    };
  }
}

/// 표 헤더 · 첫 열 고대비 글자색, 자료 캡션 글자색 (태블릿 가독성)
const kTableHead = Color(0xFF1A1D24);
const kCaption = Color(0xFF3A3F48);

Widget _caption(String? c) => c == null
    ? const SizedBox.shrink()
    : Padding(padding: EdgeInsets.only(top: u(4)), child: MT(c, size: 15, color: kCaption, weight: FontWeight.w700, align: TextAlign.center, maxLines: 2, height: 1.25));

/// 셀 글자가 칸보다 크면 줄여서 맞춘다 (넘침 0)
Widget fit(Widget w) => FittedBox(fit: BoxFit.scaleDown, child: w);

class _Table extends StatelessWidget {
  const _Table(this.t);
  final TableSpec t;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (c, box) {
        final rh = (box.maxHeight / t.rows.length).clamp(0.0, u(compact ? 56 : 76)) - 0.01;
        return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var r = 0; r < t.rows.length; r++)
            Container(
              height: rh,
              decoration: BoxDecoration(
                color: t.hiRows[r]?.withValues(alpha: .14) ?? (r == 0 ? const Color(0xFFF3EFEF) : Colors.transparent),
                borderRadius: BorderRadius.circular(u(10)),
                border: Border(bottom: BorderSide(color: t.hiRows[r] ?? const Color(0xFFEBDDD6), width: t.hiRows[r] != null ? 2.4 : 1.5)),
              ),
              child: Row(children: [
                for (var col = 0; col < t.rows[r].length; col++)
                  Expanded(
                    flex: col == 0 ? 3 : 4,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: u(4)),
                      child: Center(
                        child: fit(MT(t.rows[r][col],
                            size: r == 0 ? 18 : 22,
                            color: (r == 0 || col == 0) ? kTableHead : (t.hiRows[r] ?? kInk),
                            weight: (r == 0 || col == 0 || t.hiRows[r] != null) ? FontWeight.w800 : FontWeight.w600,
                            height: 1.2,
                            align: TextAlign.center)),
                      ),
                    ),
                  ),
              ]),
            ),
        ]);
      });
}

class _Graph extends StatelessWidget {
  const _Graph(this.g);
  final GraphSpec g;
  @override
  Widget build(BuildContext context) {
    final layers = <Layer>[
      for (final s in g.shapes)
        switch (s) {
          GLine() => strokeLine(s.pts, s.color, w: s.w, dashed: s.dashed, smooth: s.smooth),
          GDots() => dotsLayer(s.pts, s.color, r: s.r),
        },
    ];
    return PlotArea(
      tMax: g.tMax,
      vMax: g.vMax,
      tStep: g.tStep,
      vStep: g.vStep,
      vTitle: g.yTitle,
      tTitle: g.xTitle,
      layers: layers,
      overlays: (m, plot) => [for (final l in g.labels) at(m(l.t, l.v), tag(l.text, l.color, size: 17), a: l.anchor)],
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars(this.b);
  final BarSpec b;
  @override
  Widget build(BuildContext context) {
    final acc = accentOf(context);
    return Column(children: [
      if (b.yTitle.isNotEmpty) Align(alignment: Alignment.centerLeft, child: Padding(padding: EdgeInsets.only(left: u(4), bottom: u(2)), child: MT(b.yTitle, size: 16, weight: FontWeight.w800, height: 1.2, maxLines: 1))),
      Expanded(
        child: LayoutBuilder(builder: (c, box) {
          final left = u(50), bottom = u(46), top = u(24);
          final plotH = (box.maxHeight - bottom - top).clamp(1.0, 9999.0);
          final plotW = box.maxWidth - left - u(6);
          final n = b.bars.length;
          final slot = plotW / n;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: CustomPaint(painter: _BarGrid(left, top, plotH, b.yMax, b.yStep))),
            for (var i = 0; i < n; i++) ...[
              Positioned(
                left: left + slot * i + slot * .2,
                width: slot * .6,
                top: top + plotH * (1 - b.bars[i].value / b.yMax),
                height: plotH * b.bars[i].value / b.yMax,
                child: Container(
                  decoration: BoxDecoration(
                    color: (b.hi.contains(i) ? acc : const Color(0xFF8FA3B8)).withValues(alpha: b.hi.isEmpty || b.hi.contains(i) ? .9 : .4),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(u(8))),
                  ),
                ),
              ),
              Positioned(
                left: left + slot * i,
                width: slot,
                top: top + plotH * (1 - b.bars[i].value / b.yMax) - u(22),
                height: u(22),
                child: fit(MT(fmtNum(b.bars[i].value), size: 16, weight: FontWeight.w800, height: 1.1)),
              ),
              Positioned(
                left: left + slot * i,
                width: slot,
                top: top + plotH + u(6),
                height: bottom - u(8),
                child: Center(child: fit(MT(b.bars[i].label, size: 15, weight: FontWeight.w700, color: kInk, align: TextAlign.center, height: 1.15))),
              ),
            ],
          ]);
        }),
      ),
    ]);
  }
}

class _BarGrid extends CustomPainter {
  _BarGrid(this.left, this.top, this.h, this.yMax, this.yStep);
  final double left, top, h, yMax, yStep;
  @override
  void paint(Canvas c, Size s) {
    final ax = Paint()
      ..color = kInk
      ..strokeWidth = u(2.2);
    final gl = Paint()
      ..color = const Color(0xFFE9E2DC)
      ..strokeWidth = 1;
    for (var y = 0.0; y <= yMax + 1e-9; y += yStep) {
      final py = top + h * (1 - y / yMax);
      if (y > 0) c.drawLine(Offset(left, py), Offset(s.width, py), gl);
      final tp = TextPainter(text: TextSpan(text: fmtNum(y), style: sciText(size: u(14), color: kGrey, weight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout();
      tp.paint(c, Offset(left - u(8) - tp.width, py - tp.height / 2));
    }
    c.drawLine(Offset(left, top - u(6)), Offset(left, top + h), ax);
    c.drawLine(Offset(left, top + h), Offset(s.width, top + h), ax);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}
