import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class ScratchPad extends StatefulWidget {
  const ScratchPad({
    super.key,
    this.enabled = true,
    this.hideTitleBar = false,
  });

  final bool enabled;
  final bool hideTitleBar;

  @override
  State<ScratchPad> createState() => ScratchPadState();
}

class ScratchPadState extends State<ScratchPad> {
  final List<_Stroke> _strokes = [];
  _Stroke? _current;
  bool _eraser = false;

  void clear() {
    setState(() {
      _strokes.clear();
      _current = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildToolbar(context, l10n),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              color: Colors.black12,
              child: GestureDetector(
                onPanStart: widget.enabled ? _onStart : null,
                onPanUpdate: widget.enabled ? _onUpdate : null,
                onPanEnd: widget.enabled ? _onEnd : null,
                child: CustomPaint(
                  painter: _ScratchPainter(strokes: _strokes),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _onStart(DragStartDetails details) {
    setState(() {
      _current = _Stroke(
        points: [details.localPosition],
        eraser: _eraser,
      );
      _strokes.add(_current!);
    });
  }

  void _onUpdate(DragUpdateDetails details) {
    setState(() {
      _current?.points.add(details.localPosition);
    });
  }

  void _onEnd(DragEndDetails details) {
    _current = null;
  }

  Widget _buildToolbar(BuildContext context, AppLocalizations l10n) {
    final tools = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: widget.enabled ? clear : null,
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.symmetric(
              horizontal: scaledSpacing(context, 8),
              vertical: scaledSpacing(context, 2),
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: Colors.white70,
          ),
          child: Text(
            l10n.answerInkClear,
            style: TextStyle(
              fontSize: scaledFont(context, 11),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: widget.hideTitleBar ? EdgeInsets.zero : null,
          constraints: widget.hideTitleBar
              ? const BoxConstraints(minWidth: 32, minHeight: 32)
              : null,
          onPressed: widget.enabled
              ? () => setState(() => _eraser = !_eraser)
              : null,
          icon: Icon(
            _eraser ? Icons.brush_outlined : Icons.auto_fix_high_outlined,
            color: _eraser ? Colors.amber : Colors.white70,
            size: 18,
          ),
          tooltip: _eraser ? l10n.penTool : l10n.eraserTool,
        ),
      ],
    );

    if (widget.hideTitleBar) {
      return Align(alignment: Alignment.centerRight, child: tools);
    }

    return Row(
      children: [
        Text(
          l10n.scratchPad,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Colors.white60,
          ),
        ),
        const Spacer(),
        tools,
      ],
    );
  }
}

class _Stroke {
  _Stroke({required this.points, required this.eraser});

  final List<Offset> points;
  final bool eraser;
}

class _ScratchPainter extends CustomPainter {
  _ScratchPainter({required this.strokes});

  final List<_Stroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.eraser
            ? const Color(0xFF2F4F3E)
            : Colors.white.withValues(alpha: 0.9)
        ..strokeWidth = stroke.eraser ? 16 : 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      if (stroke.points.length < 2) continue;
      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final p in stroke.points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScratchPainter oldDelegate) => true;
}

/// 아래로 드래그해 연습장 세로 공간을 늘립니다.
class ExpandableScratchPad extends StatefulWidget {
  const ExpandableScratchPad({
    super.key,
    required this.scratchPadKey,
    this.enabled = true,
  });

  final GlobalKey<ScratchPadState> scratchPadKey;
  final bool enabled;

  @override
  State<ExpandableScratchPad> createState() => _ExpandableScratchPadState();
}

class _ExpandableScratchPadState extends State<ExpandableScratchPad> {
  double _extraHeight = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final baseHeight = constraints.maxHeight - quizSpacing(context, 28);
        final canvasHeight = (baseHeight + _extraHeight).clamp(120.0, 2400.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: SizedBox(
                  height: canvasHeight,
                  child: ScratchPad(
                    key: widget.scratchPadKey,
                    enabled: widget.enabled,
                    hideTitleBar: true,
                  ),
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: (details) {
                setState(() {
                  _extraHeight = (_extraHeight + details.delta.dy)
                      .clamp(0.0, 1600.0);
                });
              },
              child: Container(
                height: quizSpacing(context, 24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(8),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.drag_handle,
                      size: scaled(context, 18),
                      color: Colors.white54,
                    ),
                    SizedBox(width: scaledSpacing(context, 4)),
                    Text(
                      l10n.scratchPadExpandHint,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: scaledFont(context, 10),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
