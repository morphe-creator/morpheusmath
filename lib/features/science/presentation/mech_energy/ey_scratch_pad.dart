import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 정답을 확인하기 전 오른쪽 해설 칸에서 사용하는 간단한 풀이 필기판.
class EyScratchPad extends StatefulWidget {
  const EyScratchPad({super.key});

  @override
  State<EyScratchPad> createState() => _EyScratchPadState();
}

enum _ScratchTool { pen, eraser }

class _ScratchStroke {
  _ScratchStroke(this.points);

  final List<Offset> points;

  _ScratchStroke copy() => _ScratchStroke(List<Offset>.of(points));
}

class _EyScratchPadState extends State<EyScratchPad> {
  final List<_ScratchStroke> _strokes = [];
  final List<List<_ScratchStroke>> _history = [];
  _ScratchTool _tool = _ScratchTool.pen;
  _ScratchStroke? _activeStroke;
  bool _gestureRemembered = false;

  void _remember() {
    _history.add([for (final stroke in _strokes) stroke.copy()]);
    if (_history.length > 30) _history.removeAt(0);
  }

  void _start(DragStartDetails details) {
    _remember();
    _gestureRemembered = true;
    if (_tool == _ScratchTool.pen) {
      final stroke = _ScratchStroke([details.localPosition]);
      _activeStroke = stroke;
      setState(() => _strokes.add(stroke));
    } else {
      _eraseAt(details.localPosition);
    }
  }

  void _update(DragUpdateDetails details) {
    if (!_gestureRemembered) return;
    if (_tool == _ScratchTool.pen) {
      setState(() => _activeStroke?.points.add(details.localPosition));
    } else {
      _eraseAt(details.localPosition);
    }
  }

  void _end(DragEndDetails details) {
    _activeStroke = null;
    _gestureRemembered = false;
  }

  void _cancel() {
    _activeStroke = null;
    _gestureRemembered = false;
  }

  void _eraseAt(Offset point) {
    const radius = 18.0;
    setState(() {
      _strokes.removeWhere(
        (stroke) => stroke.points.any((p) => (p - point).distance <= radius),
      );
    });
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() {
      _strokes
        ..clear()
        ..addAll(_history.removeLast());
    });
  }

  void _clear() {
    if (_strokes.isEmpty) return;
    _remember();
    setState(_strokes.clear);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.edit_note_rounded, size: 19, color: EyChrome.seal),
            const SizedBox(width: 5),
            const Text(
              '필기판',
              style: TextStyle(
                color: EyChrome.ink,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            _toolButton(
              key: const ValueKey('ey-scratch-pen'),
              icon: Icons.edit_rounded,
              label: '펜',
              selected: _tool == _ScratchTool.pen,
              onPressed: () => setState(() => _tool = _ScratchTool.pen),
            ),
            _toolButton(
              key: const ValueKey('ey-scratch-eraser'),
              icon: Icons.auto_fix_normal_rounded,
              label: '지우개',
              selected: _tool == _ScratchTool.eraser,
              onPressed: () => setState(() => _tool = _ScratchTool.eraser),
            ),
            _toolButton(
              key: const ValueKey('ey-scratch-undo'),
              icon: Icons.undo_rounded,
              label: '되돌리기',
              onPressed: _history.isEmpty ? null : _undo,
            ),
            _toolButton(
              key: const ValueKey('ey-scratch-clear'),
              icon: Icons.delete_sweep_outlined,
              label: '전체 삭제',
              onPressed: _strokes.isEmpty ? null : _clear,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFFFEF8),
                border: Border.all(color: EyChrome.line, width: 1.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: GestureDetector(
                key: const ValueKey('ey-scratch-canvas'),
                behavior: HitTestBehavior.opaque,
                onPanStart: _start,
                onPanUpdate: _update,
                onPanEnd: _end,
                onPanCancel: _cancel,
                child: CustomPaint(
                  painter: _ScratchPainter(_strokes),
                  child: _strokes.isEmpty
                      ? const Center(
                          child: Text(
                            '이곳에 풀이 과정을 적어 보세요.',
                            style: TextStyle(
                              color: Color(0xFF8B8173),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _toolButton({
    Key? key,
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    bool selected = false,
  }) {
    final color = selected ? EyChrome.seal : EyChrome.ink;
    return Tooltip(
      message: label,
      child: IconButton(
        key: key,
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
        padding: const EdgeInsets.all(6),
        onPressed: onPressed,
        style: IconButton.styleFrom(
          foregroundColor: color,
          backgroundColor: selected
              ? EyChrome.choiceSelected
              : Colors.transparent,
        ),
        icon: Icon(icon, size: 18),
      ),
    );
  }
}

class _ScratchPainter extends CustomPainter {
  const _ScratchPainter(this.strokes);

  final List<_ScratchStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFE9E3D8)
      ..strokeWidth = 0.7;
    const gap = 24.0;
    for (var x = gap; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = gap; y < size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final ink = Paint()
      ..color = EyChrome.ink
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, ink.strokeWidth / 2, ink);
        continue;
      }
      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (var i = 1; i < stroke.points.length; i++) {
        final previous = stroke.points[i - 1];
        final current = stroke.points[i];
        final middle = Offset(
          (previous.dx + current.dx) / 2,
          (previous.dy + current.dy) / 2,
        );
        path.quadraticBezierTo(previous.dx, previous.dy, middle.dx, middle.dy);
      }
      final last = stroke.points.last;
      path.lineTo(last.dx, last.dy);
      canvas.drawPath(path, ink);
    }
  }

  @override
  bool shouldRepaint(covariant _ScratchPainter oldDelegate) => true;
}
