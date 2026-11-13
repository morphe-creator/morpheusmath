import 'dart:math' as math;

import 'package:flutter/material.dart';

enum FunctionDefinitionDiagramKind {
  circle,
  modelBasic,
  modelGrid,
  modelChoices,
  modelRows,
  modelRange,
  verticalTest,
  functionGraphs,
  nonFunctionGraphs,
  graphChoices,
  linkBoard,
}

class FunctionDefinitionDiagram extends StatelessWidget {
  const FunctionDefinitionDiagram({
    super.key,
    required this.kind,
    this.compact = false,
    this.linkId,
  });

  final FunctionDefinitionDiagramKind kind;
  final bool compact;
  final String? linkId;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 360.0;
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : (compact ? 210.0 : 330.0);
        if (kind == FunctionDefinitionDiagramKind.circle) {
          return SizedBox(
            width: width,
            height: height,
            child: const _FailingGraphBoard(),
          );
        }
        return CustomPaint(
          painter: _FunctionDefinitionPainter(
            kind,
            compact: compact,
            linkId: linkId,
          ),
          size: Size(width, height),
        );
      },
    );
  }
}

class _FunctionDefinitionPainter extends CustomPainter {
  _FunctionDefinitionPainter(this.kind, {required this.compact, this.linkId});

  final FunctionDefinitionDiagramKind kind;
  final bool compact;
  final String? linkId;

  @override
  void paint(Canvas canvas, Size size) {
    switch (kind) {
      case FunctionDefinitionDiagramKind.circle:
        break;
      case FunctionDefinitionDiagramKind.modelBasic:
        _modelBasic(canvas, size);
      case FunctionDefinitionDiagramKind.modelGrid:
        _modelGrid(canvas, size);
      case FunctionDefinitionDiagramKind.modelChoices:
        _modelChoiceGrid(canvas, size);
      case FunctionDefinitionDiagramKind.modelRows:
        _modelRows(canvas, size);
      case FunctionDefinitionDiagramKind.modelRange:
        _modelRange(canvas, size);
      case FunctionDefinitionDiagramKind.verticalTest:
        _verticalTest(canvas, size);
      case FunctionDefinitionDiagramKind.functionGraphs:
        _functionGallery(canvas, size);
      case FunctionDefinitionDiagramKind.nonFunctionGraphs:
        _nonFunctionGallery(canvas, size);
      case FunctionDefinitionDiagramKind.graphChoices:
        _graphChoices(canvas, size);
      case FunctionDefinitionDiagramKind.linkBoard:
        _paintLinkBoard(canvas, size, linkId ?? 'square');
    }
  }

  double get _fontScale => compact ? 0.9 : 1;

  void _modelBasic(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _panel(canvas, rect.deflate(2), '1은 a,  2는 b,  3은 c');
    _model(canvas, rect, 0);
    _centerLabel(
      canvas,
      'X의 각 원소가 Y의 원소를 하나씩 고른다',
      Rect.fromLTWH(8, size.height - 28, size.width - 16, 24),
      const Color(0xFFA5D6A7),
      _px(rect, 13),
    );
  }

  void _modelGrid(Canvas canvas, Size size) {
    final w = size.width / 2;
    final h = size.height / 2;
    final titles = ['1 일대일 함수', '2 상수함수', '3 x가 선택하지 않음', '4 x가 두 값을 선택'];
    for (var i = 0; i < 4; i++) {
      final rect = Rect.fromLTWH((i % 2) * w, (i ~/ 2) * h, w - 4, h - 4);
      _panel(canvas, rect, titles[i]);
      canvas.save();
      canvas.clipRect(rect);
      _model(canvas, rect, i);
      canvas.restore();
    }
  }

  /// 6쪽과 같은 네 모형. 제목에 함수 여부를 적지 않아 고르는 문제로 쓴다.
  void _modelChoiceGrid(Canvas canvas, Size size) {
    final w = size.width / 2;
    final h = size.height / 2;
    for (var i = 0; i < 4; i++) {
      final rect = Rect.fromLTWH((i % 2) * w, (i ~/ 2) * h, w - 4, h - 4);
      _panel(canvas, rect, '${i + 1}');
      canvas.save();
      canvas.clipRect(rect);
      _model(canvas, rect, i, neutral: true);
      canvas.restore();
    }
  }

  void _modelRange(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _panel(canvas, rect.deflate(2), '상수함수 · 가운데 b만 선택받음');
    _model(canvas, rect, 1, range: true);
    _centerLabel(
      canvas,
      '정의역 {1, 2, 3}    공역 {a, b, c}    치역 {b}',
      Rect.fromLTWH(8, size.height - 28, size.width - 16, 24),
      Colors.white,
      _px(rect, 13),
    );
  }

  void _model(
    Canvas canvas,
    Rect rect,
    int type, {
    bool range = false,
    bool neutral = false,
  }) {
    final arrowOk = neutral ? const Color(0xFFB3E5FC) : Colors.greenAccent;
    final arrowBad = neutral ? const Color(0xFFB3E5FC) : Colors.redAccent;
    final miss = neutral ? Colors.white70 : Colors.redAccent;
    final body = Rect.fromLTWH(
      rect.left,
      rect.top + 26,
      rect.width,
      math.max(40, rect.height - 58),
    );
    final ovalW = math.min(body.width * 0.30, body.height * 0.46);
    final ovalH = math.min(body.height * 0.86, ovalW * 2.15);
    final left = Offset(body.left + body.width * 0.30, body.center.dy);
    final right = Offset(body.left + body.width * 0.70, body.center.dy);
    final oval = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, ovalW * 0.035);
    canvas.drawOval(
      Rect.fromCenter(center: left, width: ovalW, height: ovalH),
      oval,
    );
    canvas.drawOval(
      Rect.fromCenter(center: right, width: ovalW, height: ovalH),
      oval,
    );
    final xs = [
      left.translate(0, -ovalH * 0.28),
      left,
      left.translate(0, ovalH * 0.28),
    ];
    final ys = [
      right.translate(0, -ovalH * 0.30),
      right,
      right.translate(0, ovalH * 0.30),
    ];
    final xNames = ['1', '2', '3'];
    final yNames = ['a', 'b', 'c'];
    final bow = ovalH * 0.16;
    if (type == 0) {
      _arrow(canvas, xs[0], ys[0], arrowOk);
      _arrow(canvas, xs[1], ys[1], arrowOk);
      _arrow(canvas, xs[2], ys[2], arrowOk);
    } else if (type == 1) {
      final fan = math.max(7.0, ovalH * 0.07);
      _arrow(
        canvas,
        xs[0],
        ys[1],
        arrowOk,
        bow: -bow,
        tipNudge: Offset(0, -fan),
      );
      _arrow(canvas, xs[1], ys[1], arrowOk, bow: bow * 0.15);
      _arrow(canvas, xs[2], ys[1], arrowOk, bow: bow, tipNudge: Offset(0, fan));
    } else if (type == 2) {
      _arrow(canvas, xs[0], ys[0], arrowOk);
      _arrow(canvas, xs[2], ys[2], arrowOk);
    } else {
      _arrow(canvas, xs[0], ys[0], arrowBad, bow: -bow * 0.35);
      _arrow(canvas, xs[0], ys[2], arrowBad, bow: bow * 0.35);
      _arrow(canvas, xs[1], ys[1], arrowOk);
      _arrow(canvas, xs[2], ys[2], arrowOk);
    }
    final letter = _px(rect, 13);
    for (var i = 0; i < 3; i++) {
      final missed = type == 2 && i == 1;
      _dot(canvas, xs[i], missed ? miss : Colors.white, letter * 0.28);
      _label(
        canvas,
        xNames[i],
        xs[i].translate(-ovalW * 0.42, -letter * 0.65),
        missed ? miss : Colors.white,
        letter,
      );
      final chosen = type == 1 ? i == 1 : type != 2 || i != 1;
      final yColor = chosen ? Colors.white : Colors.white38;
      if (range && i == 1) {
        canvas.drawCircle(
          ys[1],
          letter * 0.72,
          Paint()..color = const Color(0xFFA5D6A7).withValues(alpha: 0.35),
        );
        canvas.drawCircle(
          ys[1],
          letter * 0.72,
          Paint()
            ..color = const Color(0xFFA5D6A7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      _dot(
        canvas,
        ys[i],
        range && i == 1 ? const Color(0xFFA5D6A7) : yColor,
        letter * 0.28,
      );
      _label(
        canvas,
        yNames[i],
        ys[i].translate(ovalW * 0.16, -letter * 0.65),
        yColor,
        letter,
      );
    }
    _label(
      canvas,
      'X',
      left.translate(-letter * 0.4, -ovalH * 0.46),
      Colors.white70,
      letter,
    );
    _label(
      canvas,
      'Y',
      right.translate(-letter * 0.4, -ovalH * 0.46),
      Colors.white70,
      letter,
    );
    if (range) {
      _chip(
        canvas,
        '치역',
        ys[1].translate(ovalW * 0.42, -letter),
        const Color(0xFFA5D6A7),
        letter,
      );
      _chip(
        canvas,
        '공역',
        ys[0].translate(ovalW * 0.42, -letter),
        Colors.white54,
        letter * 0.85,
      );
      _chip(
        canvas,
        '공역',
        ys[2].translate(ovalW * 0.42, -letter),
        Colors.white54,
        letter * 0.85,
      );
    }
    if (type == 2) {
      _label(
        canvas,
        '화살표 없음',
        xs[1].translate(8, -letter),
        miss,
        letter * 0.85,
      );
    }
  }

  void _modelRows(Canvas canvas, Size size) {
    final wide = size.width >= size.height;
    const gap = 6.0;
    final rects = <Rect>[];
    if (wide) {
      final w = (size.width - gap * 2) / 3;
      for (var i = 0; i < 3; i++) {
        rects.add(Rect.fromLTWH(i * (w + gap), 0, w, size.height));
      }
    } else {
      final h = (size.height - gap * 2) / 3;
      for (var i = 0; i < 3; i++) {
        rects.add(Rect.fromLTWH(0, i * (h + gap), size.width, h));
      }
    }
    _writtenModel(
      canvas,
      rects[0],
      title: '함수',
      caption: '1은 a, 2는 b, 3은 c',
      xNames: const ['1', '2', '3'],
      yNames: const ['a', 'b', 'c'],
      arrows: const [(0, 0), (1, 1), (2, 2)],
      ok: true,
    );
    _writtenModel(
      canvas,
      rects[1],
      title: '함수',
      caption: 'a와 c가 2를 고름',
      xNames: const ['a', 'b', 'c'],
      yNames: const ['2', '4'],
      arrows: const [(0, 0), (1, 1), (2, 0)],
      ok: true,
    );
    _writtenModel(
      canvas,
      rects[2],
      title: '함수가 아님',
      caption: '1이 a와 b를 같이 고름',
      xNames: const ['1', '2'],
      yNames: const ['a', 'b', 'c'],
      arrows: const [(0, 0), (0, 1), (1, 2)],
      ok: false,
    );
  }

  /// 적는 줄(X > f(x) > Y)을 6쪽과 같은 타원·화살표 모형으로 그린다.
  void _writtenModel(
    Canvas canvas,
    Rect rect, {
    required String title,
    required String caption,
    required List<String> xNames,
    required List<String> yNames,
    required List<(int, int)> arrows,
    required bool ok,
  }) {
    _panel(
      canvas,
      rect,
      title,
      titleColor: ok ? const Color(0xFFA5D6A7) : Colors.redAccent,
    );
    final body = Rect.fromLTWH(
      rect.left,
      rect.top + 26,
      rect.width,
      math.max(36, rect.height - 54),
    );
    final ovalW = math.min(body.width * 0.30, body.height * 0.46);
    final ovalH = math.min(body.height * 0.78, ovalW * 2.15);
    final left = Offset(body.left + body.width * 0.32, body.center.dy);
    final right = Offset(body.left + body.width * 0.70, body.center.dy);
    final oval = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, ovalW * 0.035);
    canvas.save();
    canvas.clipRect(rect.deflate(2));
    canvas.drawOval(
      Rect.fromCenter(center: left, width: ovalW, height: ovalH),
      oval,
    );
    canvas.drawOval(
      Rect.fromCenter(center: right, width: ovalW, height: ovalH),
      oval,
    );
    Offset place(Offset center, int index, int count) {
      if (count <= 1) return center;
      final reach = ovalH * (count >= 3 ? 0.28 : 0.18);
      final t = index / (count - 1);
      return center.translate(0, reach * (t * 2 - 1));
    }

    final xs = [
      for (var i = 0; i < xNames.length; i++) place(left, i, xNames.length),
    ];
    final ys = [
      for (var i = 0; i < yNames.length; i++) place(right, i, yNames.length),
    ];
    final outCount = List<int>.filled(xNames.length, 0);
    final inCount = List<int>.filled(yNames.length, 0);
    for (final arrow in arrows) {
      outCount[arrow.$1] += 1;
      inCount[arrow.$2] += 1;
    }
    final bowOf = List<double>.filled(arrows.length, 0);
    final nudgeOf = List<Offset>.filled(arrows.length, Offset.zero);
    void fan(List<int> group, bool byTarget) {
      if (group.length < 2) return;
      final fanPx = math.max(7.0, ovalH * 0.07);
      for (var k = 0; k < group.length; k++) {
        final t = k / (group.length - 1) * 2 - 1;
        bowOf[group[k]] = ovalH * 0.16 * t;
        if (byTarget) nudgeOf[group[k]] = Offset(0, fanPx * t);
      }
    }

    final byFrom = <int, List<int>>{};
    final byTo = <int, List<int>>{};
    for (var i = 0; i < arrows.length; i++) {
      byFrom.putIfAbsent(arrows[i].$1, () => []).add(i);
      byTo.putIfAbsent(arrows[i].$2, () => []).add(i);
    }
    for (final group in byFrom.values) {
      fan(group, false);
    }
    for (final group in byTo.values) {
      if (group.every((i) => bowOf[i] == 0)) fan(group, true);
    }
    for (var i = 0; i < arrows.length; i++) {
      final from = arrows[i].$1;
      final color = outCount[from] == 1 ? Colors.greenAccent : Colors.redAccent;
      _arrow(
        canvas,
        xs[from],
        ys[arrows[i].$2],
        color,
        bow: bowOf[i],
        tipNudge: nudgeOf[i],
      );
    }
    final letter = _px(rect, 13);
    for (var i = 0; i < xs.length; i++) {
      final missed = outCount[i] != 1;
      _dot(
        canvas,
        xs[i],
        missed ? Colors.redAccent : Colors.white,
        letter * 0.28,
      );
      _label(
        canvas,
        xNames[i],
        xs[i].translate(-ovalW * 0.42, -letter * 0.65),
        missed ? Colors.redAccent : Colors.white,
        letter,
      );
    }
    for (var i = 0; i < ys.length; i++) {
      final chosen = inCount[i] > 0;
      final yColor = chosen ? Colors.white : Colors.white38;
      _dot(canvas, ys[i], yColor, letter * 0.28);
      _label(
        canvas,
        yNames[i],
        ys[i].translate(ovalW * 0.16, -letter * 0.65),
        yColor,
        letter,
      );
    }
    _label(
      canvas,
      'X',
      left.translate(-letter * 0.4, -ovalH * 0.46),
      Colors.white70,
      letter,
    );
    _label(
      canvas,
      'Y',
      right.translate(-letter * 0.4, -ovalH * 0.46),
      Colors.white70,
      letter,
    );
    canvas.restore();
    _centerLabel(
      canvas,
      caption,
      Rect.fromLTWH(rect.left + 4, rect.bottom - 24, rect.width - 8, 22),
      ok ? const Color(0xFFA5D6A7) : Colors.redAccent,
      _px(rect, 12),
    );
  }

  void _verticalTest(Canvas canvas, Size size) {
    final gap = 8.0;
    final w = (size.width - gap) / 2;
    final left = Rect.fromLTWH(0, 0, w, size.height);
    final right = Rect.fromLTWH(w + gap, 0, w - 2, size.height);
    _panel(canvas, left, 'y=x² · 세로선이 한 번');
    _panel(canvas, right, '원 · 세로선이 두 번');
    final leftPlot = _plotOf(left);
    final rightPlot = _plotOf(right);
    canvas.save();
    canvas.clipRect(leftPlot);
    _axes(canvas, leftPlot);
    _strokeCurve(
      canvas,
      leftPlot,
      (x) => x * x * 0.8 - 0.25,
      const Color(0xFFA5D6A7),
    );
    canvas.restore();
    const x0 = 0.25;
    final y0 = x0 * x0 * 0.8 - 0.25;
    _fullVertical(canvas, leftPlot, x0, Colors.amber.shade200);
    _dot(canvas, _pt(leftPlot, x0, y0), Colors.amber.shade200, 4);
    _label(
      canvas,
      '이 x는 y를 하나 고름',
      Offset(left.left + 8, left.bottom - 22),
      Colors.amber.shade200,
      _px(left, 12),
    );

    canvas.save();
    canvas.clipRect(rightPlot);
    _axes(canvas, rightPlot);
    final c = rightPlot.center;
    final ow = rightPlot.width * 0.62;
    final oh = rightPlot.height * 0.70;
    canvas.drawOval(
      Rect.fromCenter(center: c, width: ow, height: oh),
      Paint()
        ..color = const Color(0xFFFFCC80)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    canvas.restore();
    _fullVertical(canvas, rightPlot, 0, Colors.redAccent);
    _dot(canvas, Offset(c.dx, c.dy - oh / 2), Colors.redAccent, 4);
    _dot(canvas, Offset(c.dx, c.dy + oh / 2), Colors.redAccent, 4);
    _label(
      canvas,
      '이 x는 y를 둘 고름',
      Offset(right.left + 8, right.bottom - 22),
      Colors.redAccent,
      _px(right, 12),
    );
  }

  void _functionGallery(Canvas canvas, Size size) {
    const titles = ['y=x', 'y=x²', 'y=x³', 'y=|x|', 'y=2', 'y=1/x'];
    final w = size.width / 3;
    final h = size.height / 2;
    for (var i = 0; i < 6; i++) {
      final rect = Rect.fromLTWH((i % 3) * w, (i ~/ 3) * h, w - 4, h - 4);
      _panel(canvas, rect, titles[i]);
      final plot = _plotOf(rect);
      canvas.save();
      canvas.clipRect(plot);
      _axes(canvas, plot);
      _functionCurve(canvas, plot, i);
      canvas.restore();
      _functionGuide(canvas, plot, i);
    }
  }

  void _functionCurve(Canvas canvas, Rect plot, int index) {
    final paint = Paint()
      ..color = const Color(0xFFA5D6A7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    if (index == 4) {
      canvas.drawLine(_pt(plot, -1, 0.38), _pt(plot, 1, 0.38), paint);
      return;
    }
    if (index == 5) {
      _rationalBranch(canvas, plot, paint, 0.30);
      return;
    }
    double yOf(double x) => switch (index) {
      0 => 0.72 * x,
      1 => x * x * 0.82 - 0.28,
      2 => x * x * x * 0.7,
      _ => x.abs() * 0.75 - 0.12,
    };
    _strokeCurve(canvas, plot, yOf, paint.color);
  }

  void _functionGuide(Canvas canvas, Rect plot, int index) {
    final x = switch (index) {
      0 => -0.35,
      1 => 0.42,
      2 => 0.5,
      3 => -0.4,
      4 => -0.15,
      _ => 0.55,
    };
    final y = switch (index) {
      0 => 0.72 * x,
      1 => x * x * 0.82 - 0.28,
      2 => x * x * x * 0.7,
      3 => x.abs() * 0.75 - 0.12,
      4 => 0.38,
      _ => 0.30 / x,
    };
    _fullVertical(canvas, plot, x, Colors.amber.shade200);
    _dot(canvas, _pt(plot, x, y), Colors.amber.shade200, 3.5);
  }

  void _nonFunctionGallery(Canvas canvas, Size size) {
    const titles = ['x²−y²=1', 'x=y²', '원', 'x=1'];
    final w = size.width / 2;
    final h = size.height / 2;
    for (var i = 0; i < 4; i++) {
      final rect = Rect.fromLTWH((i % 2) * w, (i ~/ 2) * h, w - 4, h - 4);
      _panel(canvas, rect, titles[i]);
      final plot = _plotOf(rect, caption: true);
      canvas.save();
      canvas.clipRect(plot);
      _axes(canvas, plot);
      _nonFunctionCurve(canvas, plot, i);
      canvas.restore();
      _nonFunctionMark(canvas, plot, i);
      _label(
        canvas,
        i == 3 ? '이 x에서 y가 이어짐' : '세로선이 두 번 만남',
        Offset(rect.left + 8, rect.bottom - 20),
        Colors.redAccent,
        _px(rect, 11),
      );
    }
  }

  void _nonFunctionCurve(Canvas canvas, Rect plot, int index) {
    final paint = Paint()
      ..color = const Color(0xFFFFCC80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    if (index == 0) {
      for (final sign in [1.0, -1.0]) {
        final path = Path();
        var started = false;
        for (var i = 0; i <= 48; i++) {
          final y = -0.92 + 1.84 * i / 48;
          final x = sign * math.sqrt(0.22 + y * y * 0.35);
          final q = _pt(plot, x, y);
          if (!started) {
            path.moveTo(q.dx, q.dy);
            started = true;
          } else {
            path.lineTo(q.dx, q.dy);
          }
        }
        canvas.drawPath(path, paint);
      }
      return;
    }
    if (index == 1) {
      final path = Path();
      for (var i = 0; i <= 40; i++) {
        final y = -1 + i / 20;
        final q = _pt(plot, y * y * 0.8 - 0.2, y);
        if (i == 0) {
          path.moveTo(q.dx, q.dy);
        } else {
          path.lineTo(q.dx, q.dy);
        }
      }
      canvas.drawPath(path, paint);
      return;
    }
    if (index == 2) {
      canvas.drawOval(
        Rect.fromCenter(
          center: plot.center,
          width: plot.width * 0.58,
          height: plot.height * 0.72,
        ),
        paint,
      );
      return;
    }
    canvas.drawLine(_pt(plot, 0.25, -1), _pt(plot, 0.25, 1), paint);
  }

  void _nonFunctionMark(Canvas canvas, Rect plot, int index) {
    if (index == 0) {
      const x = 0.55;
      final y = math.sqrt((x * x - 0.22) / 0.35);
      _fullVertical(canvas, plot, x, Colors.redAccent);
      _dot(canvas, _pt(plot, x, y), Colors.redAccent, 3.5);
      _dot(canvas, _pt(plot, x, -y), Colors.redAccent, 3.5);
      return;
    }
    if (index == 1) {
      const x = 0.15;
      final y = math.sqrt((x + 0.2) / 0.8);
      _fullVertical(canvas, plot, x, Colors.redAccent);
      _dot(canvas, _pt(plot, x, y), Colors.redAccent, 3.5);
      _dot(canvas, _pt(plot, x, -y), Colors.redAccent, 3.5);
      return;
    }
    if (index == 2) {
      final c = plot.center;
      final oh = plot.height * 0.72;
      _fullVertical(canvas, plot, 0, Colors.redAccent);
      _dot(canvas, Offset(c.dx, c.dy - oh / 2), Colors.redAccent, 3.5);
      _dot(canvas, Offset(c.dx, c.dy + oh / 2), Colors.redAccent, 3.5);
      return;
    }
    _dot(canvas, _pt(plot, 0.25, 0.45), Colors.redAccent, 3.5);
    _dot(canvas, _pt(plot, 0.25, -0.4), Colors.redAccent, 3.5);
  }

  void _graphChoices(Canvas canvas, Size size) {
    final w = size.width / 3;
    final h = size.height / 2;
    for (var i = 0; i < 5; i++) {
      final rect = Rect.fromLTWH((i % 3) * w, (i ~/ 3) * h, w - 4, h - 4);
      _panel(canvas, rect, '${i + 1}');
      final plot = _plotOf(rect);
      canvas.save();
      canvas.clipRect(plot);
      _axes(canvas, plot);
      _choiceCurve(canvas, plot, i);
      canvas.restore();
      _choiceGuide(canvas, plot, i);
    }
  }

  /// 1 유리함수, 2 옆으로 열린 포물선, 3 삼차함수, 4 수직선, 5 절댓값함수.
  /// 색으로 함수 여부를 구분하지 않는다. 세로선과 점으로 만나는 횟수를 보게 한다.
  void _choiceCurve(Canvas canvas, Rect plot, int index) {
    final paint = Paint()
      ..color = const Color(0xFFB3E5FC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    if (index == 0) {
      _rationalBranch(canvas, plot, paint, 0.42);
      return;
    }
    if (index == 1) {
      final path = Path();
      for (var i = 0; i <= 40; i++) {
        final y = -1 + i / 20;
        final q = _pt(plot, y * y * 0.8 - 0.2, y);
        if (i == 0) {
          path.moveTo(q.dx, q.dy);
        } else {
          path.lineTo(q.dx, q.dy);
        }
      }
      canvas.drawPath(path, paint);
      return;
    }
    if (index == 3) {
      canvas.drawLine(_pt(plot, 0.25, -1), _pt(plot, 0.25, 1), paint);
      return;
    }
    double yOf(double x) =>
        index == 2 ? x * x * x * 0.55 : x.abs() * 0.75 - 0.15;
    _strokeCurve(canvas, plot, yOf, paint.color);
  }

  void _choiceGuide(Canvas canvas, Rect plot, int index) {
    const mark = Color(0xFFFFE082);
    if (index == 3) {
      _dot(canvas, _pt(plot, 0.25, 0.55), mark, 3.5);
      _dot(canvas, _pt(plot, 0.25, 0), mark, 3.5);
      _dot(canvas, _pt(plot, 0.25, -0.5), mark, 3.5);
      return;
    }
    if (index == 1) {
      const x = 0.2;
      final y = math.sqrt((x + 0.2) / 0.8);
      _fullVertical(canvas, plot, x, mark);
      _dot(canvas, _pt(plot, x, y), mark, 3.5);
      _dot(canvas, _pt(plot, x, -y), mark, 3.5);
      return;
    }
    final x = index == 0 ? 0.48 : (index == 2 ? 0.45 : 0.4);
    final y = index == 0
        ? 0.42 / x
        : index == 2
        ? x * x * x * 0.55
        : x.abs() * 0.75 - 0.15;
    _fullVertical(canvas, plot, x, mark);
    _dot(canvas, _pt(plot, x, y), mark, 3.5);
  }

  void _rationalBranch(Canvas canvas, Rect plot, Paint paint, double scale) {
    final path = Path();
    var started = false;
    for (var i = 0; i <= 36; i++) {
      final x = -1 + i / 18;
      if (x.abs() < 0.12) {
        started = false;
        continue;
      }
      final y = scale / x;
      if (y.abs() > 1.15) {
        started = false;
        continue;
      }
      final q = _pt(plot, x, y);
      if (!started) {
        path.moveTo(q.dx, q.dy);
        started = true;
      } else {
        path.lineTo(q.dx, q.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  void _strokeCurve(
    Canvas canvas,
    Rect plot,
    double Function(double x) yOf,
    Color color,
  ) {
    final path = Path();
    for (var i = 0; i <= 40; i++) {
      final x = -1 + i / 20;
      final q = _pt(plot, x, yOf(x));
      if (i == 0) {
        path.moveTo(q.dx, q.dy);
      } else {
        path.lineTo(q.dx, q.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  Rect _plotOf(Rect panel, {bool caption = false}) {
    final bottom = caption ? 22.0 : 6.0;
    return Rect.fromLTWH(
      panel.left + 8,
      panel.top + 26,
      math.max(12, panel.width - 16),
      math.max(12, panel.height - 26 - bottom),
    );
  }

  Offset _pt(Rect plot, double x, double y) => Offset(
    plot.left + plot.width * (x + 1) / 2,
    plot.bottom - plot.height * (y + 1) / 2,
  );

  void _fullVertical(Canvas canvas, Rect plot, double xNorm, Color color) {
    final x = plot.left + plot.width * (xNorm + 1) / 2;
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, plot.bottom),
      Paint()
        ..color = color
        ..strokeWidth = 1.7,
    );
  }

  void _axes(Canvas canvas, Rect rect) {
    final p = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(rect.left, rect.center.dy),
      Offset(rect.right, rect.center.dy),
      p,
    );
    canvas.drawLine(
      Offset(rect.center.dx, rect.top),
      Offset(rect.center.dx, rect.bottom),
      p,
    );
  }

  void _arrow(
    Canvas canvas,
    Offset from,
    Offset to,
    Color color, {
    double bow = 0,
    Offset tipNudge = Offset.zero,
  }) {
    final aim = to + tipNudge;
    final delta = aim - from;
    final len = delta.distance;
    if (len < 12) return;
    final dir = delta / len;
    final normal = Offset(-dir.dy, dir.dx);
    final inset = tipNudge == Offset.zero ? math.min(9.0, len * 0.14) : 3.0;
    final start = from + dir * math.min(8, len * 0.12);
    final tip = aim - dir * inset;
    final mid =
        Offset((start.dx + tip.dx) / 2, (start.dy + tip.dy) / 2) + normal * bow;
    canvas.drawPath(
      Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, tip.dx, tip.dy),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    final headDir = tip - mid;
    final headLen = headDir.distance;
    if (headLen < 1) return;
    final u = headDir / headLen;
    final n = Offset(-u.dy, u.dx);
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo((tip - u * 9 + n * 4.2).dx, (tip - u * 9 + n * 4.2).dy)
        ..lineTo((tip - u * 9 - n * 4.2).dx, (tip - u * 9 - n * 4.2).dy)
        ..close(),
      Paint()..color = color,
    );
  }

  void _panel(
    Canvas canvas,
    Rect rect,
    String title, {
    Color titleColor = Colors.white,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()..color = Colors.black.withValues(alpha: .16),
    );
    _label(
      canvas,
      title,
      rect.topLeft.translate(8, 4),
      titleColor,
      _px(rect, 13),
    );
  }

  void _dot(Canvas canvas, Offset p, Color color, [double radius = 3.5]) {
    canvas.drawCircle(p, radius, Paint()..color = color);
  }

  void _chip(
    Canvas canvas,
    String text,
    Offset origin,
    Color color,
    double size,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final box = Rect.fromLTWH(
      origin.dx,
      origin.dy,
      tp.width + 10,
      tp.height + 6,
    );
    final r = RRect.fromRectAndRadius(box, const Radius.circular(6));
    canvas.drawRRect(r, Paint()..color = color.withValues(alpha: 0.16));
    canvas.drawRRect(
      r,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    tp.paint(canvas, origin + const Offset(5, 3));
  }

  double _px(Rect rect, double base) {
    final scale = (rect.shortestSide / 160).clamp(0.8, 1.65);
    return base * scale * _fontScale;
  }

  void _label(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
    double size,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  void _centeredFittedLabel(
    Canvas canvas,
    String text,
    double centerX,
    double top,
    Color color,
    double size,
    double maxWidth,
  ) {
    var fontSize = size;
    late TextPainter painter;
    do {
      painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: maxWidth);
      if (painter.didExceedMaxLines || painter.width > maxWidth) {
        fontSize -= 0.5;
      }
    } while ((painter.didExceedMaxLines || painter.width > maxWidth) &&
        fontSize > 9);
    painter.paint(canvas, Offset(centerX - painter.width / 2, top));
  }

  void _centerLabel(
    Canvas canvas,
    String text,
    Rect band,
    Color color,
    double size,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: math.max(8, band.width));
    tp.paint(
      canvas,
      Offset(
        band.left + (band.width - tp.width) / 2,
        band.top + (band.height - tp.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _FunctionDefinitionPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.compact != compact ||
      oldDelegate.linkId != linkId;

  void _paintLinkBoard(Canvas canvas, Size size, String id) {
    final links = _linkSpecs(id);
    final rects = _linkRects(size, links);
    for (var i = 0; i < links.length; i++) {
      _paintOneLink(canvas, rects[i], links[i]);
    }
  }

  List<Rect> _linkRects(Size size, List<_OvalLink> links) {
    final n = links.length;
    if (n <= 1) return [Offset.zero & size];
    final chain = links.any((link) => link.sets.length >= 3);
    if (n >= 4) {
      final w = size.width / 2;
      final h = size.height / 2;
      return [
        for (var i = 0; i < 4; i++)
          Rect.fromLTWH((i % 2) * w, (i ~/ 2) * h, w - 4, h - 4),
      ];
    }
    final wide = size.width >= size.height && !chain;
    if (wide) {
      final w = (size.width - 6) / 2;
      return [
        Rect.fromLTWH(0, 0, w, size.height),
        Rect.fromLTWH(w + 6, 0, size.width - w - 6, size.height),
      ];
    }
    final h = (size.height - 6) / 2;
    return [
      Rect.fromLTWH(0, 0, size.width, h),
      Rect.fromLTWH(0, h + 6, size.width, size.height - h - 6),
    ];
  }

  void _paintOneLink(Canvas canvas, Rect rect, _OvalLink link) {
    _panel(canvas, rect, link.title);
    final body = Rect.fromLTWH(
      rect.left,
      rect.top + 26,
      rect.width,
      math.max(36, rect.height - 54),
    );
    final sets = link.sets.length;
    final ovalW = math.min(
      body.width * (sets >= 3 ? 0.22 : 0.30),
      body.height * 0.46,
    );
    final ovalH = math.min(body.height * 0.74, ovalW * 2.15);
    final centers = <Offset>[
      for (var s = 0; s < sets; s++)
        Offset(
          body.left +
              body.width * (sets == 1 ? 0.5 : 0.22 + 0.56 * s / (sets - 1)),
          body.center.dy,
        ),
    ];
    final oval = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, ovalW * 0.035);
    canvas.save();
    canvas.clipRect(rect.deflate(2));
    for (final center in centers) {
      canvas.drawOval(
        Rect.fromCenter(center: center, width: ovalW, height: ovalH),
        oval,
      );
    }
    List<Offset> place(Offset center, int count) {
      if (count <= 1) return [center];
      final reach =
          ovalH *
          (count >= 4
              ? 0.34
              : count >= 3
              ? 0.28
              : 0.18);
      return [
        for (var i = 0; i < count; i++)
          center.translate(0, reach * (i / (count - 1) * 2 - 1)),
      ];
    }

    final dots = [
      for (var s = 0; s < sets; s++) place(centers[s], link.sets[s].$2.length),
    ];
    final incoming = [
      for (var s = 0; s < sets; s++)
        List<int>.filled(link.sets[s].$2.length, 0),
    ];
    for (final arrow in link.arrows) {
      incoming[arrow.$3][arrow.$4] += 1;
    }
    final bowOf = List<double>.filled(link.arrows.length, 0);
    final nudgeOf = List<Offset>.filled(link.arrows.length, Offset.zero);
    void fan(List<int> group, bool byTarget) {
      if (group.length < 2) return;
      final fanPx = math.max(7.0, ovalH * 0.07);
      for (var k = 0; k < group.length; k++) {
        final t = k / (group.length - 1) * 2 - 1;
        bowOf[group[k]] = ovalH * 0.16 * t;
        if (byTarget) nudgeOf[group[k]] = Offset(0, fanPx * t);
      }
    }

    final byFrom = <String, List<int>>{};
    final byTo = <String, List<int>>{};
    for (var i = 0; i < link.arrows.length; i++) {
      final arrow = link.arrows[i];
      byFrom.putIfAbsent('${arrow.$1}:${arrow.$2}', () => []).add(i);
      byTo.putIfAbsent('${arrow.$3}:${arrow.$4}', () => []).add(i);
    }
    for (final group in byFrom.values) {
      fan(group, false);
    }
    for (final group in byTo.values) {
      if (group.every((i) => bowOf[i] == 0)) fan(group, true);
    }
    for (var i = 0; i < link.arrows.length; i++) {
      final arrow = link.arrows[i];
      _arrow(
        canvas,
        dots[arrow.$1][arrow.$2],
        dots[arrow.$3][arrow.$4],
        Colors.greenAccent,
        bow: bowOf[i],
        tipNudge: nudgeOf[i],
      );
    }
    if (link.arrowLabels.length == link.arrows.length) {
      for (var i = 0; i < link.arrows.length; i++) {
        final arrow = link.arrows[i];
        final from = dots[arrow.$1][arrow.$2];
        final to = dots[arrow.$3][arrow.$4];
        final midpoint = Offset(
          (from.dx + to.dx) / 2,
          (from.dy + to.dy) / 2 - _px(rect, 16),
        );
        _centeredFittedLabel(
          canvas,
          link.arrowLabels[i],
          midpoint.dx,
          midpoint.dy,
          Colors.greenAccent,
          _px(rect, 13.5),
          math.max(28.0, (to.dx - from.dx).abs() * 0.9).toDouble(),
        );
      }
    }
    // 합성함수 도식에서는 초록 연결선 위의 함수식(g(x), f(x))이 핵심이야.
    // 타원 안에는 단계 이름과 값만 두고, 연결선의 함수식은 선과 겹치지 않게
    // 위쪽에 크게 표시해서 안쪽·바깥쪽 순서가 한눈에 보이도록 한다.
    final letter = _px(rect, 13.5);
    final heading = _px(rect, 15);
    final headingMaxWidth = sets > 1
        ? math
              .max(24.0, (centers[1].dx - centers[0].dx).abs() * 0.92)
              .toDouble()
        : body.width * 0.8;
    for (var s = 0; s < sets; s++) {
      final labels = link.sets[s].$2;
      final last = s == sets - 1;
      for (var i = 0; i < labels.length; i++) {
        final dim = s > 0 && incoming[s][i] == 0;
        final color = dim ? Colors.white38 : Colors.white;
        _dot(canvas, dots[s][i], color, letter * 0.28);
        _label(
          canvas,
          labels[i],
          dots[s][i].translate(
            last ? ovalW * 0.16 : -ovalW * 0.42,
            -letter * 0.7,
          ),
          color,
          letter,
        );
      }
      if (linkId == 'comp') {
        _centeredFittedLabel(
          canvas,
          link.sets[s].$1,
          centers[s].dx,
          centers[s].dy - ovalH * 0.48,
          Colors.white70,
          heading,
          headingMaxWidth,
        );
      } else {
        _label(
          canvas,
          link.sets[s].$1,
          centers[s].translate(-letter * 0.4, -ovalH * 0.48),
          Colors.white70,
          heading,
        );
      }
    }
    canvas.restore();
    _centerLabel(
      canvas,
      link.caption,
      Rect.fromLTWH(rect.left + 4, rect.bottom - 24, rect.width - 8, 22),
      const Color(0xFFA5D6A7),
      _px(rect, 12),
    );
  }

  List<_OvalLink> _linkSpecs(String id) {
    switch (id) {
      case 'linear':
        return const [
          _OvalLink(
            title: 'f(x)=2x+1',
            caption: '일대일',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['3', '5', '7']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 2)],
          ),
          _OvalLink(
            title: 'f(x)=3',
            caption: '함수, 일대일 아님',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['3']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 0), (0, 2, 1, 0)],
          ),
        ];
      case 'table':
        return const [
          _OvalLink(
            title: '같은 4',
            caption: '함수, 일대일 아님',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['4', '5']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 0)],
          ),
          _OvalLink(
            title: '값이 모두 다름',
            caption: '일대일함수',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['4', '5', '7']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 2)],
          ),
        ];
      case 'remain':
        return const [
          _OvalLink(
            title: '6이 남음',
            caption: '일대일, 대응은 아님',
            sets: [
              ('X', ['1', '2']),
              ('Y', ['4', '5', '6']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1)],
          ),
        ];
      case 'bij':
        return const [
          _OvalLink(
            title: '일대일대응',
            caption: '치역이 공역과 같음',
            sets: [
              ('X', ['1', '2']),
              ('Y', ['4', '5']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1)],
          ),
          _OvalLink(
            title: '4를 둘이 고름',
            caption: '치역은 같아도 일대일 아님',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['4', '5']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 0)],
          ),
        ];
      case 'codomain':
        return const [
          _OvalLink(
            title: '6이 치역에 없음',
            caption: '일대일함수, 대응은 아님',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['4', '5', '6', '7']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 3)],
          ),
        ];
      case 'const':
        return const [
          _OvalLink(
            title: 'f(x)=5',
            caption: '1, 2, 3이 모두 5를 고름',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['5']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 0), (0, 2, 1, 0)],
          ),
        ];
      case 'id':
        return const [
          _OvalLink(
            title: 'f(x)=x',
            caption: '항등함수',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['1', '2', '3']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 2)],
          ),
          _OvalLink(
            title: 'g(x)=2x',
            caption: '항등 아님',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['2', '4', '6']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 2)],
          ),
        ];
      case 'comp':
        return const [
          _OvalLink(
            title: 'f(g(x))',
            caption: 'x=1 → g(1)=4 → f(4)=8',
            sets: [
              ('x', ['1']),
              ('g', ['4']),
              ('f', ['8']),
            ],
            arrows: [(0, 0, 1, 0), (1, 0, 2, 0)],
            arrowLabels: ['g(x)', 'f(x)'],
          ),
          _OvalLink(
            title: 'g(f(x))',
            caption: 'x=1 → f(1)=2 → g(2)=5',
            sets: [
              ('x', ['1']),
              ('f', ['2']),
              ('g', ['5']),
            ],
            arrows: [(0, 0, 1, 0), (1, 0, 2, 0)],
            arrowLabels: ['f(x)', 'g(x)'],
          ),
        ];
      case 'inv':
        return const [
          _OvalLink(
            title: 'f(x)=2x+1',
            caption: '1→3, 2→5, 3→7',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['3', '5', '7']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 2)],
          ),
          _OvalLink(
            title: '역함수',
            caption: '3→1, 5→2, 7→3',
            sets: [
              ('Y', ['3', '5', '7']),
              ('X', ['1', '2', '3']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 2)],
          ),
        ];
      case 'review':
        return const [
          _OvalLink(
            title: '일대일 아님',
            caption: '−2와 2가 4',
            sets: [
              ('X', ['−2', '2']),
              ('Y', ['4']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 0)],
          ),
          _OvalLink(
            title: '일대일대응',
            caption: '1→3, 2→5, 3→7',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['3', '5', '7']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 2)],
          ),
          _OvalLink(
            title: '상수함수',
            caption: '모두 5',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['5']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 0), (0, 2, 1, 0)],
          ),
          _OvalLink(
            title: '항등함수',
            caption: 'x가 그대로 y',
            sets: [
              ('X', ['1', '2', '3']),
              ('Y', ['1', '2', '3']),
            ],
            arrows: [(0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 2)],
          ),
        ];
      case 'square':
      default:
        return const [
          _OvalLink(
            title: 'y=x²',
            caption: '−2와 2가 같은 4를 고름',
            sets: [
              ('X', ['−2', '0', '2']),
              ('Y', ['0', '4']),
            ],
            arrows: [(0, 0, 1, 1), (0, 1, 1, 0), (0, 2, 1, 1)],
          ),
        ];
    }
  }
}

class _OvalLink {
  const _OvalLink({
    required this.title,
    required this.caption,
    required this.sets,
    required this.arrows,
    this.arrowLabels = const [],
  });

  final String title;
  final String caption;
  final List<(String, List<String>)> sets;
  final List<(int, int, int, int)> arrows;
  final List<String> arrowLabels;
}

class _FailGraph {
  const _FailGraph(this.title, this.why);

  final String title;
  final String why;
}

class _FailingGraphBoard extends StatelessWidget {
  const _FailingGraphBoard();

  static const _items = <_FailGraph>[
    _FailGraph(
      '1  원  x²+y²=25',
      'x=3을 넣으면 9+y²=25, 곧 y²=16이야. y는 4 또는 −4야.\n\n'
          '가운데 빨간 세로선은 원과 위, 아래에서 만나. 그 x가 y를 둘 골라.\n'
          '오른쪽 끝의 초록 세로선은 한 점에서만 만나. 그 x는 y를 하나만 골라.\n'
          '원 바깥의 빨간 세로선은 만나는 점이 없어. 그 x는 고를 y가 없어.\n\n'
          '빨간 선이 있는 원 전체는 함수가 아니야.',
    ),
    _FailGraph(
      '2  x=y²',
      '옆으로 누운 포물선이야.\n\n'
          '꼭짓점보다 오른쪽의 빨간 세로선은 위와 아래에서 만나. 한 x가 y를 둘 골라.\n'
          '꼭짓점의 초록 세로선은 한 점에서만 만나.\n'
          '꼭짓점 왼쪽의 빨간 세로선은 그래프와 만나지 않아. 그 x는 고를 y가 없어.\n\n'
          '그래서 x=y²는 함수가 아니야.',
    ),
    _FailGraph(
      '3  x²−y²=1',
      '좌우로 열린 곡선이야.\n\n'
          '오른쪽 가지를 지나는 빨간 세로선은 위와 아래에서 만나. 한 x가 y를 둘 골라.\n'
          '가지가 시작하는 곳의 초록 세로선은 한 점에서만 만나.\n'
          '두 가지 사이의 빨간 세로선은 그래프와 만나지 않아.\n\n'
          '그래서 이 곡선 전체는 함수가 아니야.',
    ),
    _FailGraph(
      '4  x=1',
      '이 그래프는 세로선 그 자체야.\n\n'
          '그래프와 겹친 빨간 선 위에서 y가 위아래로 이어져. 그 x는 y를 여러 개 골라.\n'
          '옆의 빨간 세로선은 그래프와 만나지 않아. 그 x는 고를 y가 없어.\n\n'
          'y를 하나만 고르는 x가 없어서 함수가 아니야.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 4, 8, 2),
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
              children: [
                TextSpan(text: '칸을 누르면 이유가 나와. '),
                TextSpan(
                  text: '빨간 세로선',
                  style: TextStyle(color: _FailGraphPainter.red),
                ),
                TextSpan(text: '은 조건에 어긋나. '),
                TextSpan(
                  text: '초록 세로선',
                  style: TextStyle(color: _FailGraphPainter.green),
                ),
                TextSpan(text: '은 y가 하나야.'),
              ],
            ),
          ),
        ),
        for (var row = 0; row < 2; row++)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var col = 0; col < 2; col++)
                  Expanded(child: _cell(context, row * 2 + col)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, int index) {
    final item = _items[index];
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: Colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _showWhy(context, item),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: CustomPaint(
                  painter: _FailGraphPainter(index),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWhy(BuildContext context, _FailGraph item) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1B3A2A),
        title: Text(
          item.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: SingleChildScrollView(
          child: Text(
            item.why,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              '닫기',
              style: TextStyle(
                color: _FailGraphPainter.green,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FailGraphPainter extends CustomPainter {
  _FailGraphPainter(this.index);

  final int index;

  static const red = Color(0xFFFF5252);
  static const green = Color(0xFF69F0AE);
  static const _curve = Color(0xFFFFCC80);

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTWH(6, 4, size.width - 12, size.height - 10);
    if (plot.width < 12 || plot.height < 12) return;
    _axes(canvas, plot);
    switch (index) {
      case 0:
        _circle(canvas, plot);
      case 1:
        _sideways(canvas, plot);
      case 2:
        _hyperbola(canvas, plot);
      default:
        _standing(canvas, plot);
    }
  }

  void _circle(Canvas canvas, Rect plot) {
    final c = plot.center;
    final w = plot.width * 0.58;
    final h = plot.height * 0.72;
    canvas.drawOval(
      Rect.fromCenter(center: c, width: w, height: h),
      Paint()
        ..color = _curve
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    _vline(canvas, plot, c.dx, red);
    _dot(canvas, Offset(c.dx, c.dy - h / 2), red);
    _dot(canvas, Offset(c.dx, c.dy + h / 2), red);
    final right = c.dx + w / 2;
    _vline(canvas, plot, right, green);
    _dot(canvas, Offset(right, c.dy), green);
    _vline(
      canvas,
      plot,
      math.min(plot.right - 2, right + plot.width * 0.14),
      red,
    );
  }

  void _sideways(Canvas canvas, Rect plot) {
    _branch(canvas, plot, (y) => 0.72 * y * y - 0.28);
    const vertex = -0.28;
    _guide(canvas, plot, vertex, green, const [0]);
    final twice = math.sqrt((0.30 + 0.28) / 0.72);
    _guide(canvas, plot, 0.30, red, [twice, -twice]);
    _guide(canvas, plot, -0.72, red, const []);
  }

  void _hyperbola(Canvas canvas, Rect plot) {
    for (final sign in [1.0, -1.0]) {
      final path = Path();
      var started = false;
      for (var i = 0; i <= 40; i++) {
        final y = -0.92 + 1.84 * i / 40;
        final x = sign * math.sqrt(0.20 + 0.32 * y * y);
        final q = _pt(plot, x, y);
        if (!started) {
          path.moveTo(q.dx, q.dy);
          started = true;
        } else {
          path.lineTo(q.dx, q.dy);
        }
      }
      canvas.drawPath(path, _curvePaint());
    }
    final vertex = math.sqrt(0.20);
    _guide(canvas, plot, vertex, green, const [0]);
    final twice = math.sqrt((0.62 * 0.62 - 0.20) / 0.32);
    _guide(canvas, plot, 0.62, red, [twice, -twice]);
    _guide(canvas, plot, 0, red, const []);
  }

  void _standing(Canvas canvas, Rect plot) {
    _guide(canvas, plot, 0.18, red, const [0.62, 0, -0.55]);
    _guide(canvas, plot, -0.52, red, const []);
  }

  void _branch(Canvas canvas, Rect plot, double Function(double y) xOf) {
    final path = Path();
    for (var i = 0; i <= 40; i++) {
      final y = -1 + i / 20.0;
      final q = _pt(plot, xOf(y), y);
      if (i == 0) {
        path.moveTo(q.dx, q.dy);
      } else {
        path.lineTo(q.dx, q.dy);
      }
    }
    canvas.drawPath(path, _curvePaint());
  }

  void _guide(
    Canvas canvas,
    Rect plot,
    double x,
    Color color,
    List<double> ys,
  ) {
    _vline(canvas, plot, _pt(plot, x, 0).dx, color);
    for (final y in ys) {
      _dot(canvas, _pt(plot, x, y), color);
    }
  }

  Paint _curvePaint() => Paint()
    ..color = _curve
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.3;

  void _axes(Canvas canvas, Rect rect) {
    final p = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(rect.left, rect.center.dy),
      Offset(rect.right, rect.center.dy),
      p,
    );
    canvas.drawLine(
      Offset(rect.center.dx, rect.top),
      Offset(rect.center.dx, rect.bottom),
      p,
    );
  }

  Offset _pt(Rect plot, double x, double y) => Offset(
    plot.left + plot.width * (x + 1) / 2,
    plot.bottom - plot.height * (y + 1) / 2,
  );

  void _vline(Canvas canvas, Rect plot, double x, Color color) {
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, plot.bottom),
      Paint()
        ..color = color
        ..strokeWidth = 2.6,
    );
  }

  void _dot(Canvas canvas, Offset p, Color color) {
    canvas.drawCircle(p, 4.2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _FailGraphPainter oldDelegate) =>
      oldDelegate.index != index;
}
