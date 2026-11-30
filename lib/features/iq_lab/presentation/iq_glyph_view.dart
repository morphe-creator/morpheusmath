import 'package:flutter/material.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';

const _fills = <Color>[
  Color(0xFFC45C3A),
  Color(0xFF2F6F8A),
  Color(0xFFC49646),
  Color(0xFF4A7A4A),
  Color(0xFF6A4A8A),
  Color(0xFF8A5A2A),
  Color(0xFF3A3A3A),
  Color(0xFF8A3A5A),
];

class IqVisualBoard extends StatelessWidget {
  const IqVisualBoard({super.key, required this.spec, this.size = 56});

  final IqVisualSpec spec;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cols = spec.columns < 1 ? 1 : spec.columns;
    final rows = (spec.cells.length / cols).ceil().clamp(1, 8);
    if (spec.kind == 'analogy') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IqGlyphView(glyph: spec.cells[0], size: size),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text('→', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          IqGlyphView(glyph: spec.cells[1], size: size),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text('=', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          IqGlyphView(glyph: spec.cells[2], size: size),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text('→', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          IqGlyphView(glyph: spec.cells.length > 3 ? spec.cells[3] : null, size: size, isPrompt: true),
        ],
      );
    }
    final verticalFold = spec.kind == 'fold' && spec.foldAxis != 'h';
    final horizontalFold = spec.kind == 'fold' && spec.foldAxis == 'h';
    final grid = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rows; r++)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var c = 0; c < cols; c++)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: IqGlyphView(
                    glyph: (r * cols + c) < spec.cells.length
                        ? spec.cells[r * cols + c]
                        : null,
                    size: size,
                    isPrompt: spec.promptIndex == r * cols + c ||
                        ((r * cols + c) < spec.cells.length &&
                            spec.cells[r * cols + c] == null),
                    showFold: verticalFold && cols == 2 && c == 0,
                  ),
                ),
            ],
          ),
      ],
    );
    if (!verticalFold && !horizontalFold) return grid;
    if (verticalFold && cols == 2) return grid;
    return Stack(
      alignment: Alignment.center,
      children: [
        grid,
        if (verticalFold)
          IgnorePointer(
            child: Container(
              width: 2,
              height: size * rows,
              color: const Color(0xFF8C6A2E),
            ),
          ),
        if (horizontalFold)
          IgnorePointer(
            child: Container(
              height: 2,
              width: size * cols,
              color: const Color(0xFF8C6A2E),
            ),
          ),
      ],
    );
  }
}

class IqGlyphView extends StatelessWidget {
  const IqGlyphView({
    super.key,
    required this.glyph,
    required this.size,
    this.isPrompt = false,
    this.showFold = false,
  });

  final IqGlyph? glyph;
  final double size;
  final bool isPrompt;
  final bool showFold;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (isPrompt && glyph == null) {
      child = Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF8C6A2E), width: 1.4),
          borderRadius: BorderRadius.circular(6),
          color: const Color(0xFFFFF9EC),
        ),
        child: const Text(
          '?',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: Color(0xFF8C6A2E),
          ),
        ),
      );
    } else if (glyph == null) {
      child = SizedBox(width: size, height: size);
    } else {
      child = SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _GlyphPainter(glyph!)),
      );
    }
    if (!showFold) return child;
    return Stack(
      children: [
        child,
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: Container(width: 2, color: const Color(0xFF8C6A2E)),
        ),
      ],
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph);

  final IqGlyph glyph;

  @override
  void paint(Canvas canvas, Size size) {
    final color = _fills[glyph.fill.clamp(0, _fills.length - 1)];
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = const Color(0xFF2A2118)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    if (glyph.mirrored) canvas.scale(-1, 1);
    canvas.rotate(glyph.turns * 1.57079632679);
    canvas.translate(-size.width / 2, -size.height / 2);
    final inset = size.longestSide * 0.12;
    final rect = Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2);
    _drawShape(canvas, rect, glyph.shape, paint, stroke);
    if (glyph.mark != 0) {
      final hole = Paint()..color = const Color(0xFF1A120C);
      canvas.drawCircle(rect.center, rect.shortestSide * 0.16, hole);
    }
    canvas.restore();
  }

  void _drawShape(Canvas canvas, Rect rect, String shape, Paint fill, Paint stroke) {
    switch (shape) {
      case 'circle':
        canvas.drawOval(rect, fill);
        canvas.drawOval(rect, stroke);
        break;
      case 'square':
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)), fill);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)), stroke);
        break;
      case 'triangle':
        final p = Path()
          ..moveTo(rect.center.dx, rect.top)
          ..lineTo(rect.right, rect.bottom)
          ..lineTo(rect.left, rect.bottom)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, stroke);
        break;
      case 'diamond':
        final p = Path()
          ..moveTo(rect.center.dx, rect.top)
          ..lineTo(rect.right, rect.center.dy)
          ..lineTo(rect.center.dx, rect.bottom)
          ..lineTo(rect.left, rect.center.dy)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, stroke);
        break;
      case 'arrow':
        final p = Path()
          ..moveTo(rect.center.dx, rect.top)
          ..lineTo(rect.right, rect.center.dy)
          ..lineTo(rect.right - rect.width * 0.28, rect.center.dy)
          ..lineTo(rect.right - rect.width * 0.28, rect.bottom)
          ..lineTo(rect.left + rect.width * 0.28, rect.bottom)
          ..lineTo(rect.left + rect.width * 0.28, rect.center.dy)
          ..lineTo(rect.left, rect.center.dy)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, stroke);
        break;
      case 'lblock':
        final w = rect.width;
        final h = rect.height;
        final p = Path()
          ..addRect(Rect.fromLTWH(rect.left, rect.top, w * 0.42, h))
          ..addRect(Rect.fromLTWH(rect.left, rect.bottom - h * 0.42, w, h * 0.42));
        canvas.drawPath(p, fill);
        canvas.drawPath(p, stroke);
        break;
      default:
        canvas.drawOval(rect, fill);
        canvas.drawOval(rect, stroke);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph;
}
