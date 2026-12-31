/// 초등 그림 사양([ElemFigure])을 Flutter 위젯·CustomPainter 로 그린다.
/// 이미지 파일을 쓰지 않고, 숫자(개수)만 바꾸면 그림이 따라 바뀐다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view_upper.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_plane_guide.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view_info.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view_stat.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view_venn.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view_objects.dart';

const Color _ink = Color(0xFF2A241C);
const Color _plateFill = Color(0xFFFFFFFF);
const Color _plateLine = Color(0xFFD4C4A8);
const Color _blank = Color(0xFF8A7B66);
const Color _tensBlue = Color(0xFF3F7CC4);
const Color _onesOrange = Color(0xFFF0A030);

/// 이보다 낮은 그림 칸은 「낮은 칸」으로 보고 그림 설명을 줄인다([ElemFigureView]).
const double kElemFigureShortBox = 240;

/// 그림 하나. 주어진 공간에 맞게 비율을 지켜 늘리거나 줄인다.
class ElemFigureView extends StatelessWidget {
  const ElemFigureView(this.figure, {super.key, this.showCaption = true, this.hideComputedLabels = false, this.nativeLabelFontFamily});

  final ElemFigure figure;
  final bool showCaption;
  final bool hideComputedLabels;
  final String? nativeLabelFontFamily;

  @override
  Widget build(BuildContext context) {
    final f = figure;
    // 안내 그래프는 칸을 가득 쓰고 글자 크기를 칸에 맞춘다(FittedBox 로 줄이지 않는다).
    // 다른 과목이 등록한 그림은 칸을 가득 쓴다(조작 카드 · 움직임 그림).
    final body = f is ElemExternalFigure
        ? ElemExternalFigures.build(context, f)
        : f is ElemPlaneFigure && f.isGuide
        ? ElemPlaneGuideView(f)
        : SizedBox.expand(
            child: FittedBox(fit: BoxFit.contain, child: _build(figure, hideComputedLabels, nativeLabelFontFamily)),
          );
    if (!showCaption || figure.caption.trim().isEmpty) {
      return body;
    }
    return LayoutBuilder(builder: (context, c) {
      // 낮은 칸(가로 폰 · 큰 글자)에서는 설명을 두 줄 안쪽 띠로 줄여 그림이 칸 높이의 8할 이상을 쓰게 한다(2026-12-05).
      final short = c.hasBoundedHeight && c.maxHeight < kElemFigureShortBox;
      final maxH = !c.hasBoundedHeight
          ? double.infinity
          : short
              ? (c.maxHeight * 0.2).clamp(16.0, 34.0)
              : c.maxHeight * 0.38;
      final maxW = c.hasBoundedWidth ? c.maxWidth : double.infinity;
      return Column(
        children: [
          Expanded(child: body),
          SizedBox(height: short ? 3 : 6),
          // 칸이 낮으면 그림 설명이 그림을 밀어내지 않도록 글자를 줄인다.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH, maxWidth: maxW),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxW),
                child: elemMathText(
                  figure.caption,
                  textAlign: TextAlign.center,
                  maxLines: short ? 2 : null,
                  style: TextStyle(color: _ink, fontSize: short ? 15 : 18, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  static Widget _build(ElemFigure f, bool hideComputedLabels, [String? nativeLabelFontFamily]) => switch (f) {
        ElemGroupsFigure() => _GroupsView(f),
        ElemTenFrameFigure() => _TenFrameView(f),
        ElemPartWholeFigure() => _PartWholeView(f),
        ElemTensOnesFigure() => _TensOnesView(f, hideComputedLabels),
        ElemNumberLineFigure() => _NumberLineView(f),
        ElemClockFigure() => SizedBox(
            width: 260,
            height: 260,
            child: CustomPaint(painter: ElemClockPainter(f.hour, f.minute, second: f.second)),
          ),
        ElemShapesFigure() => _ShapesView(f),
        ElemObjectsFigure() => elemObjectsFigureView(f),
        ElemCompareFigure() => _CompareView(f),
        ElemPatternFigure() => _PatternView(f),
        ElemDotsFigure() => _DotsView(f),
        ElemPlaceValueFigure() => _PlaceValueView(f),
        ElemCubesFigure() => _CubesView(f),
        ElemRulerFigure() => _RulerView(f),
        ElemUnitMeasureFigure() => _UnitMeasureView(f, hideComputedLabels),
        ElemTapeFigure() => _TapeView(f),
        ElemSortFigure() => _SortView(f),
        ElemTableFigure() => _TableView(f),
        ElemGraphFigure() => _GraphView(f),
        ElemArrayFigure() => _ArrayView(f),
        ElemCalendarFigure() => _CalendarView(f),
        ElemExprCompareFigure() ||
        ElemPlaneFigure() ||
        ElemIneqLineFigure() ||
        ElemGeoFigure() ||
        ElemOrderFlowFigure() ||
        ElemVerticalCalcFigure() =>
          elemInfoFigure(f, nativeLabelFontFamily: nativeLabelFontFamily)!,
        ElemScatterFigure() || ElemBoxPlotFigure() => elemStatFigure(f)!,
        ElemVennFigure() => ElemVennView(f),
        ElemExternalFigure() => const SizedBox(width: 320, height: 200),
        ElemFractionFigure() ||
        ElemPolyFigure() ||
        ElemLinesFigure() ||
        ElemAngleFigure() ||
        ElemCircleFigure() ||
        ElemBarGraphFigure() ||
        ElemLineGraphFigure() ||
        ElemPictureGraphFigure() ||
        ElemGridMoveFigure() ||
        ElemTileFigure() ||
        ElemGaugeFigure() ||
        ElemCuboidFigure() ||
        ElemSolidFigure() ||
        ElemNetFigure() ||
        ElemRatioGraphFigure() =>
          elemUpperFigure(f, nativeLabelFontFamily: nativeLabelFontFamily)!,
        ElemRowFigure() => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < f.children.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text(
                      f.joiner ?? '',
                      style: const TextStyle(fontSize: 44, color: _ink, fontWeight: FontWeight.w900),
                    ),
                  ),
                _build(f.children[i], hideComputedLabels, nativeLabelFontFamily),
              ],
            ],
          ),
      };
}

TextStyle _opStyle() => const TextStyle(fontSize: 48, color: _ink, fontWeight: FontWeight.w900);

// ───────────────────────── 사물 ─────────────────────────

enum ElemThingState { normal, faded, hidden }

/// 사물 하나. 아이콘이 있으면 Material 아이콘, 없으면 간단한 도형으로 그린다.
class ElemThingIcon extends StatelessWidget {
  const ElemThingIcon(this.thing, {super.key, this.size = 48, this.state = ElemThingState.normal});

  final ElemThing thing;
  final double size;
  final ElemThingState state;

  static (IconData?, Color) styleOf(ElemThing t) => switch (t) {
        ElemThing.cookie => (Icons.cookie, const Color(0xFFB7793B)),
        ElemThing.car => (Icons.directions_car_filled, const Color(0xFFD84343)),
        ElemThing.person => (Icons.person, const Color(0xFF3F6FB5)),
        ElemThing.coin => (Icons.monetization_on, const Color(0xFFD4A017)),
        ElemThing.book => (Icons.menu_book, const Color(0xFF5E8C3A)),
        ElemThing.milk => (Icons.local_drink, const Color(0xFF4A90C8)),
        ElemThing.crayon => (Icons.edit, const Color(0xFF8E44AD)),
        ElemThing.bread => (Icons.bakery_dining, const Color(0xFFC07A2C)),
        ElemThing.ball => (Icons.sports_soccer, const Color(0xFF333333)),
        ElemThing.flower => (Icons.local_florist, const Color(0xFFE0507A)),
        ElemThing.apple => (null, const Color(0xFFD83A34)),
        ElemThing.tangerine => (null, const Color(0xFFF28C1E)),
        ElemThing.block => (null, const Color(0xFF4C9F70)),
        ElemThing.shoe => (null, const Color(0xFF5865C9)),
        ElemThing.balloon => (null, const Color(0xFFE5484D)),
        ElemThing.candy => (null, const Color(0xFFEC6FAF)),
      };

  @override
  Widget build(BuildContext context) {
    if (state == ElemThingState.hidden) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _DashedBoxPainter()),
      );
    }
    final (icon, color) = styleOf(thing);
    final Widget base = icon != null
        ? Icon(icon, size: size, color: color)
        : SizedBox(
            width: size,
            height: size,
            child: CustomPaint(painter: _ThingPainter(thing, color)),
          );
    if (state == ElemThingState.faded) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Opacity(opacity: 0.25, child: base),
          SizedBox(width: size, height: size, child: CustomPaint(painter: _CrossPainter())),
        ],
      );
    }
    return base;
  }
}

class _ThingPainter extends CustomPainter {
  _ThingPainter(this.thing, this.color);

  final ElemThing thing;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = color;
    final w = s.width;
    switch (thing) {
      case ElemThing.apple:
      case ElemThing.tangerine:
        canvas.drawCircle(Offset(w / 2, w * 0.56), w * 0.38, p);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.62, w * 0.16), width: w * 0.26, height: w * 0.13),
          Paint()..color = const Color(0xFF3E8E41),
        );
        canvas.drawLine(Offset(w / 2, w * 0.2), Offset(w / 2, w * 0.1),
            Paint()
              ..color = const Color(0xFF6D4C2F)
              ..strokeWidth = w * 0.05);
      case ElemThing.block:
        final r = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.1, w * 0.1, w * 0.8, w * 0.8), Radius.circular(w * 0.12));
        canvas.drawRRect(r, p);
        canvas.drawCircle(Offset(w * 0.35, w * 0.35), w * 0.09, Paint()..color = Colors.white70);
        canvas.drawCircle(Offset(w * 0.65, w * 0.35), w * 0.09, Paint()..color = Colors.white70);
      case ElemThing.shoe:
        final path = Path()
          ..moveTo(w * 0.12, w * 0.3)
          ..lineTo(w * 0.42, w * 0.3)
          ..lineTo(w * 0.5, w * 0.5)
          ..quadraticBezierTo(w * 0.92, w * 0.52, w * 0.92, w * 0.74)
          ..lineTo(w * 0.1, w * 0.74)
          ..close();
        canvas.drawPath(path, p);
        canvas.drawRect(Rect.fromLTWH(w * 0.08, w * 0.74, w * 0.86, w * 0.1), Paint()..color = const Color(0xFF333333));
      case ElemThing.balloon:
        canvas.drawOval(Rect.fromLTWH(w * 0.22, w * 0.05, w * 0.56, w * 0.66), p);
        canvas.drawLine(Offset(w / 2, w * 0.71), Offset(w * 0.46, w * 0.98),
            Paint()
              ..color = _ink
              ..strokeWidth = 1.6);
      case ElemThing.candy:
        canvas.drawCircle(Offset(w / 2, w / 2), w * 0.24, p);
        final wing = Path()
          ..moveTo(w * 0.28, w / 2)
          ..lineTo(w * 0.06, w * 0.3)
          ..lineTo(w * 0.06, w * 0.7)
          ..close()
          ..moveTo(w * 0.72, w / 2)
          ..lineTo(w * 0.94, w * 0.3)
          ..lineTo(w * 0.94, w * 0.7)
          ..close();
        canvas.drawPath(wing, p);
      default:
        canvas.drawCircle(Offset(w / 2, w / 2), w * 0.4, p);
    }
  }

  @override
  bool shouldRepaint(covariant _ThingPainter old) => old.thing != thing || old.color != color;
}

class _DashedBoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = _blank
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final r = Rect.fromLTWH(s.width * 0.1, s.height * 0.1, s.width * 0.8, s.height * 0.8);
    const dash = 6.0;
    void dashed(Offset a, Offset b) {
      final len = (b - a).distance;
      final dir = (b - a) / len;
      for (var t = 0.0; t < len; t += dash * 2) {
        canvas.drawLine(a + dir * t, a + dir * math.min(t + dash, len), p);
      }
    }

    dashed(r.topLeft, r.topRight);
    dashed(r.topRight, r.bottomRight);
    dashed(r.bottomRight, r.bottomLeft);
    dashed(r.bottomLeft, r.topLeft);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0xFF9A2A1A)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(s.width * 0.18, s.height * 0.82), Offset(s.width * 0.82, s.height * 0.18), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Plate extends StatelessWidget {
  const _Plate({required this.child, this.label});

  final Widget child;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: const BoxConstraints(minWidth: 120, minHeight: 90),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _plateFill,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _plateLine, width: 3),
          ),
          child: child,
        ),
        if (label != null) ...[
          const SizedBox(height: 6),
          Text(label!, style: const TextStyle(fontSize: 30, color: _ink, fontWeight: FontWeight.w900)),
        ],
      ],
    );
  }
}

class _GroupsView extends StatelessWidget {
  const _GroupsView(this.f);

  final ElemGroupsFigure f;

  List<Widget> _items(ElemGroup g, {int startIndex = 0}) {
    final out = <Widget>[];
    for (var i = 0; i < g.count; i++) {
      final state = i >= g.count - g.hidden
          ? ElemThingState.hidden
          : (i >= g.count - g.hidden - g.faded ? ElemThingState.faded : ElemThingState.normal);
      final icon = ElemThingIcon(g.thing, size: 52, state: state);
      out.add(f.showCounts
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              icon,
              Text('${startIndex + i + 1}', style: const TextStyle(fontSize: 20, color: _ink, fontWeight: FontWeight.w800)),
            ])
          : icon);
    }
    return out;
  }

  Widget _wrap(List<Widget> items) {
    if (items.isEmpty) return const SizedBox(width: 90, height: 60);
    return SizedBox(
      width: math.min(items.length, 5) * 58.0,
      child: Wrap(spacing: 6, runSpacing: 6, children: items),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (f.merged) {
      var start = 0;
      final all = <Widget>[];
      for (final g in f.groups) {
        all.addAll(_items(g, startIndex: start));
        start += g.count;
      }
      final total = f.groups.fold<int>(0, (s, g) => s + g.count);
      return _Plate(label: f.showCounts ? '$total' : null, child: _wrap(all));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < f.groups.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: f.joiner == null ? const SizedBox(width: 8) : Text(f.joiner!, style: _opStyle()),
            ),
          _Plate(child: _wrap(_items(f.groups[i]))),
        ],
      ],
    );
  }
}

// ───────────────────────── 10칸 틀 ─────────────────────────

class _TenFrameView extends StatelessWidget {
  const _TenFrameView(this.f);

  final ElemTenFrameFigure f;

  @override
  Widget build(BuildContext context) {
    final total = f.first + f.second;
    final frames = math.max(1, (total / 10).ceil());
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var fr = 0; fr < frames; fr++) ...[
          if (fr > 0) const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(border: Border.all(color: _ink, width: 3), color: _plateFill),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var row = 0; row < 2; row++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var col = 0; col < 5; col++) _cell(fr * 10 + row * 5 + col),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _cell(int i) {
    Widget? dot;
    if (i < f.first) {
      final faded = i >= f.first - f.faded;
      dot = Opacity(
        opacity: faded ? 0.25 : 1,
        child: const _Disc(color: Color(0xFFD84343)),
      );
      if (faded) {
        dot = Stack(alignment: Alignment.center, children: [
          dot,
          const SizedBox(width: 44, height: 44, child: CustomPaint(painter: _CrossOnlyPainter())),
        ]);
      }
    } else if (i < f.first + f.second) {
      dot = const _Disc(color: _tensBlue);
    }
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(border: Border.all(color: _ink, width: 1.5)),
      alignment: Alignment.center,
      child: dot,
    );
  }
}

class _CrossOnlyPainter extends CustomPainter {
  const _CrossOnlyPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0xFF9A2A1A)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(s.width * 0.15, s.height * 0.85), Offset(s.width * 0.85, s.height * 0.15), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Disc extends StatelessWidget {
  const _Disc({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

// ───────────────────────── 가르기 나무 ─────────────────────────

class _NumBox extends StatelessWidget {
  const _NumBox(this.value, {this.big = false});

  final int? value;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final blank = value == null;
    return Container(
      width: big ? 110 : 96,
      height: big ? 96 : 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: blank ? const Color(0xFFFFF8E1) : _plateFill,
        borderRadius: BorderRadius.circular(big ? 48 : 16),
        border: Border.all(color: blank ? _blank : _ink, width: 3),
      ),
      child: Text(
        blank ? '□' : '$value',
        style: TextStyle(fontSize: big ? 52 : 46, color: _ink, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _PartWholeView extends StatelessWidget {
  const _PartWholeView(this.f);

  final ElemPartWholeFigure f;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 250,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _TreeLinesPainter())),
          Positioned(left: 95, top: 0, child: _NumBox(f.whole, big: true)),
          Positioned(left: 0, bottom: 0, child: _NumBox(f.left)),
          Positioned(right: 0, bottom: 0, child: _NumBox(f.right)),
        ],
      ),
    );
  }
}

class _TreeLinesPainter extends CustomPainter {
  const _TreeLinesPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = _ink
      ..strokeWidth = 4;
    canvas.drawLine(const Offset(150, 92), const Offset(48, 170), p);
    canvas.drawLine(const Offset(150, 92), const Offset(252, 170), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ───────────────────────── 수 막대(십 모형 · 낱개) ─────────────────────────

class _TensOnesView extends StatelessWidget {
  const _TensOnesView(this.f, this.hideComputedLabels);
  final bool hideComputedLabels;

  final ElemTensOnesFigure f;

  Widget _bar() => Container(
        width: 22,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(border: Border.all(color: _ink, width: 1.5)),
        child: Column(
          children: [
            for (var i = 0; i < 10; i++)
              Container(
                height: 20,
                decoration: BoxDecoration(
                  color: _tensBlue,
                  border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.8), width: 1)),
                ),
              ),
          ],
        ),
      );

  Widget _cube({bool faded = false}) => Opacity(
        opacity: faded ? 0.25 : 1,
        child: Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(color: _onesOrange, border: Border.all(color: _ink, width: 1.5)),
        ),
      );

  Widget _number(int t, int o, {int faded = 0}) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < t; i++) _bar(),
          if (t > 0 && o > 0) const SizedBox(width: 12),
          if (o > 0)
            SizedBox(
              width: 2 * 26.0,
              child: Wrap(
                verticalDirection: VerticalDirection.up,
                children: [for (var i = 0; i < o; i++) _cube(faded: i >= o - faded)],
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < f.rows.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 70),
              child: Text(f.op ?? '', style: _opStyle()),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _number(f.rows[i].$1, f.rows[i].$2,
                  faded: i == f.rows.length - 1 ? f.fadedOnes : 0),
              if (!hideComputedLabels) const SizedBox(height: 8),
              if (!hideComputedLabels) Text(
                '${f.rows[i].$1 * 10 + f.rows[i].$2}',
                style: const TextStyle(fontSize: 36, color: _ink, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ───────────────────────── 수직선 ─────────────────────────

class _NumberLineView extends StatelessWidget {
  const _NumberLineView(this.f);

  final ElemNumberLineFigure f;

  @override
  Widget build(BuildContext context) {
    final step = (f.max - f.min) > 20 ? 10 : 1;
    final ticks = ((f.max - f.min) ~/ step) + 1;
    final width = math.max(420.0, ticks * 56.0);
    return SizedBox(
      width: width,
      height: 180,
      child: CustomPaint(painter: _NumberLinePainter(f, step)),
    );
  }
}

class _NumberLinePainter extends CustomPainter {
  _NumberLinePainter(this.f, this.step);

  final ElemNumberLineFigure f;
  final int step;

  @override
  void paint(Canvas canvas, Size s) {
    final y = s.height * 0.62;
    const pad = 28.0;
    final span = (f.max - f.min).toDouble();
    double x(num v) => pad + (v - f.min) / span * (s.width - pad * 2);
    final line = Paint()
      ..color = _ink
      ..strokeWidth = 3;
    canvas.drawLine(Offset(pad - 10, y), Offset(s.width - pad + 10, y), line);
    for (var v = f.min; v <= f.max; v += step) {
      canvas.drawLine(Offset(x(v), y - 10), Offset(x(v), y + 10), line);
      final mark = f.marks.contains(v);
      if (mark) {
        canvas.drawCircle(Offset(x(v), y + 34), 20, Paint()..color = const Color(0xFFFFE08A));
      }
      final tp = TextPainter(
        text: TextSpan(text: '$v', style: const TextStyle(fontSize: 24, color: _ink, fontWeight: FontWeight.w800)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x(v) - tp.width / 2, y + 20));
    }
    if (f.start != null) {
      var cur = f.start!;
      canvas.drawCircle(Offset(x(cur), y), 9, Paint()..color = const Color(0xFFD84343));
      final arc = Paint()
        ..color = const Color(0xFFD84343)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      for (final j in f.jumps) {
        final nxt = cur + j;
        final x1 = x(cur), x2 = x(nxt);
        final rect = Rect.fromLTRB(math.min(x1, x2), y - 70, math.max(x1, x2), y + 10);
        canvas.drawArc(rect, math.pi, math.pi, false, arc);
        final head = Offset(x2, y - 30);
        canvas.drawLine(head, Offset(x2 + (j > 0 ? -10 : 10), y - 40), arc);
        final tp = TextPainter(
          text: TextSpan(
            text: j > 0 ? '+$j' : '−${-j}',
            style: const TextStyle(fontSize: 22, color: Color(0xFF9A2A1A), fontWeight: FontWeight.w900),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset((x1 + x2) / 2 - tp.width / 2, y - 100));
        cur = nxt;
        canvas.drawCircle(Offset(x(cur), y), 9, Paint()..color = const Color(0xFFD84343));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NumberLinePainter old) => old.f != f;
}

// ───────────────────────── 모형 시계 ─────────────────────────

/// 모형 시계. 짧은바늘(시)과 긴바늘(분).
class ElemClockPainter extends CustomPainter {
  ElemClockPainter(this.hour, this.minute, {this.second});

  final int hour;
  final int minute;
  final int? second;

  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final r = math.min(s.width, s.height) / 2 - 6;
    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    for (var n = 1; n <= 12; n++) {
      final a = n * math.pi / 6 - math.pi / 2;
      final tp = TextPainter(
        text: TextSpan(text: '$n', style: TextStyle(fontSize: r * 0.2, color: _ink, fontWeight: FontWeight.w800)),
        textDirection: TextDirection.ltr,
      )..layout();
      final p = c + Offset(math.cos(a), math.sin(a)) * r * 0.78;
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
    for (var m = 0; m < 60; m++) {
      final a = m * math.pi / 30 - math.pi / 2;
      final o = c + Offset(math.cos(a), math.sin(a)) * r;
      final i = c + Offset(math.cos(a), math.sin(a)) * (r - (m % 5 == 0 ? 12 : 6));
      canvas.drawLine(i, o, Paint()
        ..color = _ink
        ..strokeWidth = m % 5 == 0 ? 3 : 1.2);
    }
    final ha = ((hour % 12) + minute / 60) * math.pi / 6 - math.pi / 2;
    final ma = minute * math.pi / 30 - math.pi / 2;
    canvas.drawLine(c, c + Offset(math.cos(ha), math.sin(ha)) * r * 0.5, Paint()
      ..color = const Color(0xFFD84343)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round);
    canvas.drawLine(c, c + Offset(math.cos(ma), math.sin(ma)) * r * 0.8, Paint()
      ..color = _tensBlue
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round);
    final sec = second;
    if (sec != null) {
      final sa = sec * math.pi / 30 - math.pi / 2;
      canvas.drawLine(c, c + Offset(math.cos(sa), math.sin(sa)) * r * 0.88, Paint()
        ..color = _onesOrange
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round);
    }
    canvas.drawCircle(c, 8, Paint()..color = _ink);
  }

  @override
  bool shouldRepaint(covariant ElemClockPainter old) =>
      old.hour != hour || old.minute != minute || old.second != second;
}

// ───────────────────────── 모양 ─────────────────────────

class _ShapesView extends StatelessWidget {
  const _ShapesView(this.f);

  final ElemShapesFigure f;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: math.min(f.shapes.length, 5) * 130.0,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 14,
        runSpacing: 14,
        children: [
          for (final s in f.shapes)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 110, height: 110, child: CustomPaint(painter: ElemShapePainter(s))),
                if (f.labels)
                  Text(s.labelKo, style: const TextStyle(fontSize: 20, color: _ink, fontWeight: FontWeight.w800)),
              ],
            ),
        ],
      ),
    );
  }
}

class ElemShapePainter extends CustomPainter {
  ElemShapePainter(this.shape);

  final ElemShape shape;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final stroke = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    switch (shape) {
      case ElemShape.box:
        final front = Rect.fromLTWH(w * 0.1, w * 0.3, w * 0.6, w * 0.6);
        final top = Path()
          ..moveTo(front.left, front.top)
          ..lineTo(front.left + w * 0.2, front.top - w * 0.2)
          ..lineTo(front.right + w * 0.2, front.top - w * 0.2)
          ..lineTo(front.right, front.top)
          ..close();
        final side = Path()
          ..moveTo(front.right, front.top)
          ..lineTo(front.right + w * 0.2, front.top - w * 0.2)
          ..lineTo(front.right + w * 0.2, front.bottom - w * 0.2)
          ..lineTo(front.right, front.bottom)
          ..close();
        canvas.drawRect(front, Paint()..color = const Color(0xFFF2B354));
        canvas.drawPath(top, Paint()..color = const Color(0xFFF7CF8A));
        canvas.drawPath(side, Paint()..color = const Color(0xFFD9962F));
        canvas.drawRect(front, stroke);
        canvas.drawPath(top, stroke);
        canvas.drawPath(side, stroke);
      case ElemShape.cylinder:
        final body = Rect.fromLTWH(w * 0.2, w * 0.2, w * 0.6, w * 0.65);
        canvas.drawRect(body, Paint()..color = const Color(0xFF7FB3E0));
        canvas.drawOval(Rect.fromLTWH(w * 0.2, w * 0.75, w * 0.6, w * 0.2), Paint()..color = const Color(0xFF7FB3E0));
        canvas.drawOval(Rect.fromLTWH(w * 0.2, w * 0.1, w * 0.6, w * 0.2), Paint()..color = const Color(0xFFB9D6EF));
        canvas.drawOval(Rect.fromLTWH(w * 0.2, w * 0.1, w * 0.6, w * 0.2), stroke);
        canvas.drawLine(Offset(w * 0.2, w * 0.2), Offset(w * 0.2, w * 0.85), stroke);
        canvas.drawLine(Offset(w * 0.8, w * 0.2), Offset(w * 0.8, w * 0.85), stroke);
        canvas.drawArc(Rect.fromLTWH(w * 0.2, w * 0.75, w * 0.6, w * 0.2), 0, math.pi, false, stroke);
      case ElemShape.sphere:
        final rect = Rect.fromCircle(center: Offset(w / 2, w / 2), radius: w * 0.4);
        canvas.drawCircle(
          Offset(w / 2, w / 2),
          w * 0.4,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.4, -0.4),
              colors: [Color(0xFFFFFFFF), Color(0xFFE5484D)],
            ).createShader(rect),
        );
        canvas.drawCircle(Offset(w / 2, w / 2), w * 0.4, stroke);
      case ElemShape.triangle:
        final p = Path()
          ..moveTo(w / 2, w * 0.1)
          ..lineTo(w * 0.92, w * 0.88)
          ..lineTo(w * 0.08, w * 0.88)
          ..close();
        canvas.drawPath(p, Paint()..color = const Color(0xFF8BC98B));
        canvas.drawPath(p, stroke);
      case ElemShape.square:
        final r = Rect.fromLTWH(w * 0.12, w * 0.12, w * 0.76, w * 0.76);
        canvas.drawRect(r, Paint()..color = const Color(0xFF9DB7F0));
        canvas.drawRect(r, stroke);
      case ElemShape.circle:
        canvas.drawCircle(Offset(w / 2, w / 2), w * 0.4, Paint()..color = const Color(0xFFF7C76B));
        canvas.drawCircle(Offset(w / 2, w / 2), w * 0.4, stroke);
      case ElemShape.quad:
        final p = Path()
          ..moveTo(w * 0.2, w * 0.15)
          ..lineTo(w * 0.85, w * 0.3)
          ..lineTo(w * 0.75, w * 0.88)
          ..lineTo(w * 0.1, w * 0.75)
          ..close();
        canvas.drawPath(p, Paint()..color = const Color(0xFFC9A6E8));
        canvas.drawPath(p, stroke);
      case ElemShape.openTriangle:
        final p = Path()
          ..moveTo(w * 0.42, w * 0.18)
          ..lineTo(w * 0.08, w * 0.88)
          ..lineTo(w * 0.92, w * 0.88)
          ..lineTo(w * 0.58, w * 0.18);
        canvas.drawPath(p, stroke);
      case ElemShape.roundSquare:
        final r = Rect.fromLTWH(w * 0.12, w * 0.12, w * 0.76, w * 0.76);
        final p = Path()
          ..moveTo(r.left, r.top)
          ..lineTo(r.right, r.top)
          ..lineTo(r.right, r.bottom)
          ..lineTo(r.left, r.bottom)
          ..quadraticBezierTo(r.left - w * 0.1, r.center.dy, r.left, r.top);
        canvas.drawPath(p, Paint()..color = const Color(0xFF9DB7F0));
        canvas.drawPath(p, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant ElemShapePainter old) => old.shape != shape;
}

// ───────────────────────── 비교 ─────────────────────────

class _CompareView extends StatelessWidget {
  const _CompareView(this.f);

  final ElemCompareFigure f;

  static const _colors = [Color(0xFFD84343), Color(0xFF3F7CC4), Color(0xFFE0A800)];

  Widget _label(String t) => Text(t, style: const TextStyle(fontSize: 24, color: _ink, fontWeight: FontWeight.w800));

  @override
  Widget build(BuildContext context) {
    switch (f.kind) {
      case ElemCompareKind.length:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < f.values.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 120, child: _label(f.names[i])),
                    Container(
                      width: 4,
                      height: 40,
                      color: _ink,
                    ),
                    Container(
                      width: f.values[i] * 48.0,
                      height: 26,
                      decoration: BoxDecoration(
                        color: _colors[i % 3],
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(13)),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case ElemCompareKind.height:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < f.values.length; i++)
                  Container(
                    width: 70,
                    height: f.values[i] * 32.0,
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: _colors[i % 3],
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                  ),
              ],
            ),
            Container(width: f.values.length * 118.0, height: 4, color: _ink),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final n in f.names) SizedBox(width: 118, child: Center(child: _label(n))),
              ],
            ),
          ],
        );
      case ElemCompareKind.weight:
        final heavyLeft = f.values[0] >= f.values[1];
        return SizedBox(
          width: 460,
          height: 240,
          child: CustomPaint(painter: _SeesawPainter(heavyLeft, f.names[0], f.names[1])),
        );
      case ElemCompareKind.capacity:
      case ElemCompareKind.area:
        final cap = f.kind == ElemCompareKind.capacity;
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < f.values.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: cap ? 50.0 + f.values[i] * 12 : 40.0 + f.values[i] * 22,
                      height: cap ? 40.0 + f.values[i] * 22 : 30.0 + f.values[i] * 16,
                      decoration: BoxDecoration(
                        color: cap ? const Color(0xFFBFE0F7) : _colors[i % 3].withValues(alpha: 0.75),
                        border: Border.all(color: _ink, width: 3),
                        borderRadius: cap
                            ? const BorderRadius.vertical(bottom: Radius.circular(14))
                            : BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _label(f.names[i]),
                  ],
                ),
              ),
          ],
        );
    }
  }
}

class _SeesawPainter extends CustomPainter {
  _SeesawPainter(this.heavyLeft, this.left, this.right);

  final bool heavyLeft;
  final String left;
  final String right;

  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height * 0.72);
    final tri = Path()
      ..moveTo(c.dx, c.dy)
      ..lineTo(c.dx - 30, s.height - 6)
      ..lineTo(c.dx + 30, s.height - 6)
      ..close();
    canvas.drawPath(tri, Paint()..color = const Color(0xFF8A6A2F));
    const tilt = 0.22;
    final a = heavyLeft ? -tilt : tilt;
    final half = s.width * 0.42;
    final l = c + Offset(-math.cos(a) * half, -math.sin(a) * half);
    final r = c + Offset(math.cos(a) * half, math.sin(a) * half);
    canvas.drawLine(l, r, Paint()
      ..color = _ink
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round);
    void box(Offset at, String name, Color color) {
      final rect = Rect.fromCenter(center: at - const Offset(0, 36), width: 110, height: 60);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(10)), Paint()..color = color);
      final tp = TextPainter(
        text: TextSpan(text: name, style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.w900)),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 104);
      tp.paint(canvas, rect.center - Offset(tp.width / 2, tp.height / 2));
    }

    box(l, left, const Color(0xFF9A2A1A));
    box(r, right, const Color(0xFF1F4E5F));
  }

  @override
  bool shouldRepaint(covariant _SeesawPainter old) =>
      old.heavyLeft != heavyLeft || old.left != left || old.right != right;
}

// ───────────────────────── 규칙 배열 ─────────────────────────

class _PatternView extends StatelessWidget {
  const _PatternView(this.f);

  final ElemPatternFigure f;

  static const Map<String, Color> _colors = {
    'r': Color(0xFFD84343),
    'b': Color(0xFF3F7CC4),
    'y': Color(0xFFF2C230),
    'g': Color(0xFF4C9F70),
  };

  Widget _token(String t, bool blank) {
    if (blank) {
      return Container(
        width: 76,
        height: 76,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _blank, width: 3),
        ),
        child: const Text('?', style: TextStyle(fontSize: 40, color: _ink, fontWeight: FontWeight.w900)),
      );
    }
    final color = _colors[t];
    if (color != null) return _Disc(color: color);
    final shape = switch (t) {
      '△' => ElemShape.triangle,
      '□' => ElemShape.square,
      '○' => ElemShape.circle,
      _ => null,
    };
    if (shape != null) {
      return SizedBox(width: 70, height: 70, child: CustomPaint(painter: ElemShapePainter(shape)));
    }
    return Container(
      constraints: const BoxConstraints(minWidth: 76),
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _plateFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _ink, width: 2.5),
      ),
      child: Text(t, style: const TextStyle(fontSize: 36, color: _ink, fontWeight: FontWeight.w900)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < f.tokens.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: SizedBox(
              height: 80,
              child: Center(child: _token(f.tokens[i], i == f.blank)),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── 점 묶음 힌트 ─────────────────────────

class _DotsView extends StatelessWidget {
  const _DotsView(this.f);

  final ElemDotsFigure f;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var g = 0; g < f.counts.length; g++) ...[
          if (g > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(f.op, style: _opStyle()),
            ),
          SizedBox(
            width: math.min(f.counts[g], 5) * 40.0,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var i = 0; i < f.counts[g]; i++)
                  Opacity(
                    opacity: g == f.counts.length - 1 && i >= f.counts[g] - f.fadedLast ? 0.22 : 1,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: g.isEven ? _ink : _tensBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ───────────────────────── 2학년: 자릿값 모형 ─────────────────────────

const Color _hundredsGreen = Color(0xFF3E9A5A);
const Color _thousandsPurple = Color(0xFF7A55B8);

Color _colorOf(String c) => switch (c) {
      'r' => const Color(0xFFD84343),
      'b' => _tensBlue,
      'y' => const Color(0xFFF2C230),
      'g' => _hundredsGreen,
      'p' => _thousandsPurple,
      _ => const Color(0xFFD9B27C),
    };

class _PlaceValueView extends StatelessWidget {
  const _PlaceValueView(this.f);

  final ElemPlaceValueFigure f;

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(t, style: const TextStyle(fontSize: 22, color: _ink, fontWeight: FontWeight.w800)),
      );

  Widget _thousand() => Container(
        width: 74,
        height: 74,
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: _thousandsPurple,
          border: Border.all(color: _ink, width: 2),
        ),
        child: CustomPaint(painter: _GridPainter(5, Colors.white.withValues(alpha: 0.6))),
      );

  Widget _hundred() => Container(
        width: 60,
        height: 60,
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: _hundredsGreen,
          border: Border.all(color: _ink, width: 1.5),
        ),
        child: CustomPaint(painter: _GridPainter(10, Colors.white.withValues(alpha: 0.7))),
      );

  Widget _ten() => Container(
        width: 12,
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
        decoration: BoxDecoration(
          color: _tensBlue,
          border: Border.all(color: _ink, width: 1.2),
        ),
        child: CustomPaint(painter: _GridPainter(10, Colors.white.withValues(alpha: 0.7), vertical: false)),
      );

  Widget _one() => Container(
        width: 14,
        height: 14,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(color: _onesOrange, border: Border.all(color: _ink, width: 1.2)),
      );

  Widget _column(String name, int n, Widget Function() piece, double width) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: width,
              child: Wrap(alignment: WrapAlignment.center, children: [for (var i = 0; i < n; i++) piece()]),
            ),
            _label('$name $n'),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cols = <Widget>[
      if (f.thousands > 0) _column('천', f.thousands, _thousand, 3 * 80.0),
      if (f.hundreds > 0 || f.thousands > 0) _column('백', f.hundreds, _hundred, 3 * 66.0),
      _column('십', f.tens, _ten, 5 * 16.0),
      _column('일', f.ones, _one, 5 * 18.0),
    ];
    return Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: cols);
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.n, this.color, {this.vertical = true});

  final int n;
  final Color color;
  final bool vertical;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var i = 1; i < n; i++) {
      final y = s.height * i / n;
      canvas.drawLine(Offset(0, y), Offset(s.width, y), p);
      if (vertical) {
        final x = s.width * i / n;
        canvas.drawLine(Offset(x, 0), Offset(x, s.height), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) => old.n != n || old.color != color;
}

// ───────────────────────── 2학년: 쌓기나무 ─────────────────────────

class _CubesView extends StatelessWidget {
  const _CubesView(this.f);

  final ElemCubesFigure f;

  @override
  Widget build(BuildContext context) {
    final maxH = f.columns.fold<int>(1, (m, c) => math.max(m, c.length));
    return SizedBox(
      width: f.columns.length * 64.0 + 24,
      height: maxH * 64.0 + 24,
      child: CustomPaint(painter: _CubesPainter(f.columns, maxH)),
    );
  }
}

class _CubesPainter extends CustomPainter {
  _CubesPainter(this.columns, this.maxH);

  final List<String> columns;
  final int maxH;

  @override
  void paint(Canvas canvas, Size s) {
    const size = 56.0;
    const depth = 12.0;
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var c = 0; c < columns.length; c++) {
      for (var l = 0; l < columns[c].length; l++) {
        final x = 4.0 + c * 64.0;
        final y = s.height - 4 - (l + 1) * 64.0 + depth;
        final base = _colorOf(columns[c][l]);
        final front = Rect.fromLTWH(x, y, size, size);
        final top = Path()
          ..moveTo(x, y)
          ..lineTo(x + depth, y - depth)
          ..lineTo(x + size + depth, y - depth)
          ..lineTo(x + size, y)
          ..close();
        final side = Path()
          ..moveTo(x + size, y)
          ..lineTo(x + size + depth, y - depth)
          ..lineTo(x + size + depth, y + size - depth)
          ..lineTo(x + size, y + size)
          ..close();
        canvas.drawPath(top, Paint()..color = Color.lerp(base, Colors.white, 0.35)!);
        canvas.drawPath(side, Paint()..color = Color.lerp(base, Colors.black, 0.25)!);
        canvas.drawRect(front, Paint()..color = base);
        canvas.drawPath(top, line);
        canvas.drawPath(side, line);
        canvas.drawRect(front, line);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CubesPainter old) => old.columns != columns;
}

// ───────────────────────── 2학년: 자와 길이 ─────────────────────────

class _RulerView extends StatelessWidget {
  const _RulerView(this.f);

  final ElemRulerFigure f;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: f.maxCm * 40.0 + 40,
      height: 170,
      child: CustomPaint(painter: _RulerPainter(f)),
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter(this.f);

  final ElemRulerFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    const unit = 40.0;
    const left = 20.0;
    final len = f.length + (f.about ? 0.3 : 0);
    // 물건 막대
    final bar = Rect.fromLTWH(left + f.start * unit, 18, len * unit, 40);
    canvas.drawRRect(RRect.fromRectAndRadius(bar, const Radius.circular(8)), Paint()..color = _onesOrange);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bar, const Radius.circular(8)),
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    if (f.label.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(text: f.label, style: const TextStyle(fontSize: 20, color: _ink, fontWeight: FontWeight.w800)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, bar.center - Offset(tp.width / 2, tp.height / 2));
    }
    // 자
    final ruler = Rect.fromLTWH(4, 70, s.width - 8, 80);
    canvas.drawRect(ruler, Paint()..color = const Color(0xFFFFF3C4));
    canvas.drawRect(
      ruler,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final tick = Paint()
      ..color = _ink
      ..strokeWidth = 2;
    for (var cm = 0; cm <= f.maxCm; cm++) {
      final x = left + cm * unit;
      canvas.drawLine(Offset(x, 70), Offset(x, 100), tick);
      if (cm < f.maxCm) {
        final hx = x + unit / 2;
        canvas.drawLine(Offset(hx, 70), Offset(hx, 84), tick..strokeWidth = 1.2);
        tick.strokeWidth = 2;
      }
      final tp = TextPainter(
        text: TextSpan(text: '$cm', style: const TextStyle(fontSize: 18, color: _ink, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, 106));
    }
  }

  @override
  bool shouldRepaint(covariant _RulerPainter old) => old.f != f;
}

class _UnitMeasureView extends StatelessWidget {
  const _UnitMeasureView(this.f, this.hideComputedLabels);
  final bool hideComputedLabels;

  final ElemUnitMeasureFigure f;

  @override
  Widget build(BuildContext context) {
    const w = 58.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: f.count * w,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _onesOrange,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _ink, width: 2),
          ),
          child: Text(f.label, style: const TextStyle(fontSize: 20, color: _ink, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < f.count; i++)
              Container(
                width: w - 4,
                height: 24,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: i.isEven ? _tensBlue : _hundredsGreen,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _ink, width: 1.5),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(hideComputedLabels ? f.unit : '${f.unit} ${f.count}번', style: const TextStyle(fontSize: 20, color: _ink, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _TapeView extends StatelessWidget {
  const _TapeView(this.f);

  final ElemTapeFigure f;

  @override
  Widget build(BuildContext context) {
    const mW = 200.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < f.meters; i++)
              Container(
                width: mW,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _tensBlue, border: Border.all(color: _ink, width: 2)),
                child: const Text('1 m',
                    style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            if (f.cm > 0)
              Container(
                width: math.max(48, mW * f.cm / 100),
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _onesOrange, border: Border.all(color: _ink, width: 2)),
                child: Text('${f.cm} cm',
                    style: const TextStyle(fontSize: 18, color: _ink, fontWeight: FontWeight.w900)),
              ),
          ],
        ),
      ],
    );
  }
}

// ───────────────────────── 2학년: 분류 · 표 · 그래프 ─────────────────────────

class _SortItemPainter extends CustomPainter {
  _SortItemPainter(this.color, this.shape);

  final Color color;
  final String shape;

  @override
  void paint(Canvas canvas, Size s) {
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final r = Rect.fromLTWH(4, 4, s.width - 8, s.height - 8);
    switch (shape) {
      case '△':
        final p = Path()
          ..moveTo(r.center.dx, r.top)
          ..lineTo(r.right, r.bottom)
          ..lineTo(r.left, r.bottom)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, line);
      case '□':
        canvas.drawRect(r, fill);
        canvas.drawRect(r, line);
      default:
        canvas.drawOval(r, fill);
        canvas.drawOval(r, line);
    }
  }

  @override
  bool shouldRepaint(covariant _SortItemPainter old) => old.color != color || old.shape != shape;
}

class _SortView extends StatelessWidget {
  const _SortView(this.f);

  final ElemSortFigure f;

  @override
  Widget build(BuildContext context) {
    const per = 6;
    return SizedBox(
      width: per * 62.0,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final it in f.items)
            SizedBox(
              width: 54,
              height: 54,
              child: CustomPaint(
                painter: _SortItemPainter(_colorOf(it.substring(0, 1)), it.length > 1 ? it.substring(1) : '○'),
              ),
            ),
        ],
      ),
    );
  }
}

class _TableView extends StatelessWidget {
  const _TableView(this.f);

  final ElemTableFigure f;

  Widget _cell(String t, {bool head = false, bool blank = false}) => Container(
        constraints: const BoxConstraints(minWidth: 64, minHeight: 48),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        color: head ? const Color(0xFFEFE6D2) : Colors.white,
        child: blank
            ? Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(border: Border.all(color: _blank, width: 2.5)),
              )
            : t.contains('√') || t.contains('{') || t.contains('^')
                // 근호 · 쌓은 분수 · 지수가 든 칸(중3~)만 수식으로 그린다. 다른 칸은 예전 그대로.
                ? DefaultTextStyle.merge(
                    style: TextStyle(fontSize: 22, color: _ink, fontWeight: head ? FontWeight.w900 : FontWeight.w700),
                    child: elemMathText(t, style: TextStyle(fontSize: 22, color: _ink, fontWeight: head ? FontWeight.w900 : FontWeight.w700)),
                  )
                : Text(t, style: TextStyle(fontSize: 22, color: _ink, fontWeight: head ? FontWeight.w900 : FontWeight.w700)),
      );

  @override
  Widget build(BuildContext context) {
    return Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      border: TableBorder.all(color: _ink, width: 1.5),
      children: [
        TableRow(children: [for (final h in f.header) _cell(h, head: true)]),
        for (var r = 0; r < f.rows.length; r++)
          TableRow(children: [
            for (var c = 0; c < f.rows[r].length; c++)
              _cell(f.rows[r][c], head: c == 0 && f.header.isNotEmpty && f.header.first.isEmpty,
                  blank: r == f.blankRow && c == f.blankCol),
          ]),
      ],
    );
  }
}

class _GraphView extends StatelessWidget {
  const _GraphView(this.f);

  final ElemGraphFigure f;

  @override
  Widget build(BuildContext context) {
    final top = f.counts.fold<int>(1, (m, c) => math.max(m, c));
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var v = top; v >= 1; v--)
              SizedBox(
                height: 38,
                width: 34,
                child: Center(child: Text('$v', style: const TextStyle(fontSize: 18, color: _ink))),
              ),
            const SizedBox(height: 42),
          ],
        ),
        for (var i = 0; i < f.labels.length; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(border: Border.all(color: _plateLine, width: 1.5), color: Colors.white),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var v = top; v >= 1; v--)
                  SizedBox(
                    height: 38,
                    width: 74,
                    child: Center(
                      child: Text(
                        v <= f.counts[i] ? f.mark : '',
                        style: const TextStyle(fontSize: 28, color: _tensBlue, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                Container(
                  height: 42,
                  width: 74,
                  alignment: Alignment.center,
                  color: const Color(0xFFEFE6D2),
                  child: Text(f.labels[i],
                      maxLines: 1, style: const TextStyle(fontSize: 18, color: _ink, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── 2학년: 배열 · 달력 ─────────────────────────

class _ArrayView extends StatelessWidget {
  const _ArrayView(this.f);

  final ElemArrayFigure f;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < f.rows; r++)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 3),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              border: Border.all(color: _plateLine, width: 1.5),
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var c = 0; c < f.cols; c++)
                  Padding(
                    padding: const EdgeInsets.all(3),
                    child: f.thing != null
                        ? ElemThingIcon(f.thing!, size: 34)
                        : Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(color: r.isEven ? _tensBlue : _onesOrange, shape: BoxShape.circle),
                          ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CalendarView extends StatelessWidget {
  const _CalendarView(this.f);

  final ElemCalendarFigure f;

  static const _week = ['일', '월', '화', '수', '목', '금', '토'];

  @override
  Widget build(BuildContext context) {
    final cells = <Widget>[
      for (var i = 0; i < 7; i++)
        _box(Text(_week[i],
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: i == 0 ? const Color(0xFFB3261E) : _ink,
            ))),
      for (var i = 0; i < f.firstWeekday; i++) _box(const SizedBox()),
      for (var d = 1; d <= f.days; d++)
        _box(
          d == f.blank
              ? Container(width: 26, height: 26, decoration: BoxDecoration(border: Border.all(color: _blank, width: 2.5)))
              : Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: f.marks.contains(d)
                      ? BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFD84343), width: 3))
                      : null,
                  child: Text('$d', style: const TextStyle(fontSize: 18, color: _ink, fontWeight: FontWeight.w700)),
                ),
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${f.month}월', style: const TextStyle(fontSize: 24, color: _ink, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          SizedBox(
            width: 7 * 46.0,
            child: Wrap(children: cells),
          ),
        ],
      ),
    );
  }

  static Widget _box(Widget child) => SizedBox(width: 46, height: 40, child: Center(child: child));
}
