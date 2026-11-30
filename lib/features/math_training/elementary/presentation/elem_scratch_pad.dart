/// 초등 학습소 연습장: 종이 톤 필기 칸(펜·지우개·되돌리기·전체 지우기).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

class ElemScratchPad extends StatefulWidget {
  const ElemScratchPad({super.key, this.enabled = true, this.showTools = true});

  final bool enabled;
  final bool showTools;

  @override
  State<ElemScratchPad> createState() => ElemScratchPadState();
}

class ElemScratchPadState extends State<ElemScratchPad> {
  final _strokes = <_Stroke>[];
  _Stroke? _current;
  var _eraser = false;

  int get strokeCount => _strokes.length;

  void clear() {
    setState(() {
      _strokes.clear();
      _current = null;
    });
  }

  void undo() {
    if (_strokes.isEmpty) return;
    setState(() {
      _strokes.removeLast();
      _current = null;
    });
  }

  void _start(DragStartDetails d) {
    setState(() {
      _current = _Stroke(points: [d.localPosition], eraser: _eraser);
      _strokes.add(_current!);
    });
  }

  void _update(DragUpdateDetails d) {
    setState(() => _current?.points.add(d.localPosition));
  }

  void _end(DragEndDetails d) => _current = null;

  ButtonStyle _toolStyle({required bool active}) => ButtonStyle(
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
        minimumSize: const WidgetStatePropertyAll(Size(36, 32)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        backgroundColor: WidgetStatePropertyAll(active ? EyChrome.seal : EyChrome.paperDeep),
        foregroundColor: WidgetStatePropertyAll(active ? EyChrome.scheme.onPrimary : EyChrome.ink),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showTools)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  key: const ValueKey('elem-scratch-pen'),
                  style: _toolStyle(active: !_eraser),
                  onPressed: widget.enabled ? () => setState(() => _eraser = false) : null,
                  child: const Text('펜'),
                ),
                TextButton(
                  key: const ValueKey('elem-scratch-eraser'),
                  style: _toolStyle(active: _eraser),
                  onPressed: widget.enabled ? () => setState(() => _eraser = true) : null,
                  child: const Text('지우개'),
                ),
                TextButton(
                  key: const ValueKey('elem-scratch-undo'),
                  style: _toolStyle(active: false),
                  onPressed: widget.enabled && _strokes.isNotEmpty ? undo : null,
                  child: const Text('되돌리기'),
                ),
                TextButton(
                  key: const ValueKey('elem-scratch-clear'),
                  style: _toolStyle(active: false),
                  onPressed: widget.enabled && _strokes.isNotEmpty ? clear : null,
                  child: const Text('지우기'),
                ),
              ],
            ),
          ),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EyChrome.line),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: GestureDetector(
                key: const ValueKey('elem-scratch-pad'),
                onPanStart: widget.enabled ? _start : null,
                onPanUpdate: widget.enabled ? _update : null,
                onPanEnd: widget.enabled ? _end : null,
                child: CustomPaint(
                  painter: _PadPainter(strokes: _strokes),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Stroke {
  _Stroke({required this.points, required this.eraser});
  final List<Offset> points;
  final bool eraser;
}

class _PadPainter extends CustomPainter {
  _PadPainter({required this.strokes});
  final List<_Stroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final paper = Paint()..color = const Color(0xFFFFFBF3);
    canvas.drawRect(Offset.zero & size, paper);
    final line = Paint()
      ..color = EyChrome.line.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var y = 28.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    for (final stroke in strokes) {
      if (stroke.points.length < 2) continue;
      final paint = Paint()
        ..color = stroke.eraser ? const Color(0xFFFFFBF3) : EyChrome.ink
        ..strokeWidth = stroke.eraser ? 16 : 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final p in stroke.points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PadPainter oldDelegate) => true;
}
