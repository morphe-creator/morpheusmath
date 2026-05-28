import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class AnswerInkPad extends StatefulWidget {
  const AnswerInkPad({
    super.key,
    required this.enabled,
    required this.onRecognized,
    this.height = 96,
    this.expand = false,
    this.hideHeaderBar = false,
    this.sideSymbols = const [],
    this.onSideSymbol,
  });

  final bool enabled;
  final ValueChanged<String> onRecognized;
  final double? height;
  final bool expand;
  /// true이면 상단 바를 숨기고 인식·지우기만 필기 영역 우측 상단에 표시
  final bool hideHeaderBar;
  final List<String> sideSymbols;
  final ValueChanged<String>? onSideSymbol;

  @override
  State<AnswerInkPad> createState() => AnswerInkPadState();
}

class AnswerInkPadState extends State<AnswerInkPad> {
  final List<List<Offset>> _strokes = [];
  List<Offset>? _current;
  Timer? _recognizeDebounce;
  var _recognizing = false;
  Size _padSize = Size.zero;

  bool get hasInk =>
      _strokes.isNotEmpty || (_current != null && _current!.isNotEmpty);

  void clear() {
    _recognizeDebounce?.cancel();
    setState(() {
      _strokes.clear();
      _current = null;
      _recognizing = false;
    });
  }

  Future<void> recognizeNow() => _recognize();

  @override
  void dispose() {
    _recognizeDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inkArea = _buildInkArea(context);

    if (widget.hideHeaderBar) {
      if (widget.expand) {
        return inkArea;
      }
      return SizedBox(height: widget.height ?? 96, child: inkArea);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InkHeaderBar(
          recognizing: _recognizing,
          hasInk: hasInk,
          enabled: widget.enabled,
          onRecognize: recognizeNow,
          onClear: clear,
        ),
        if (widget.expand)
          Expanded(child: inkArea)
        else
          SizedBox(
            height: widget.height ?? 96,
            child: inkArea,
          ),
      ],
    );
  }

  Widget _buildInkArea(BuildContext context) {
    final pad = _buildPadArea();
    final content = widget.sideSymbols.isEmpty
        ? pad
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: pad),
              const SizedBox(width: 8),
              _InkSideSymbolColumn(
                symbols: widget.sideSymbols,
                enabled: widget.enabled,
                onSymbol: widget.onSideSymbol,
              ),
            ],
          );

    if (!widget.hideHeaderBar) return content;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        content,
        Positioned(
          top: 4,
          right: 4,
          child: _InkHeaderBar(
            recognizing: _recognizing,
            hasInk: hasInk,
            enabled: widget.enabled,
            onRecognize: recognizeNow,
            onClear: clear,
            compact: true,
          ),
        ),
      ],
    );
  }

  Widget _buildPadArea() {
    final pad = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            _padSize = Size(constraints.maxWidth, constraints.maxHeight);
            return GestureDetector(
              onPanStart: widget.enabled ? _onStart : null,
              onPanUpdate: widget.enabled ? _onUpdate : null,
              onPanEnd: widget.enabled ? _onEnd : null,
              child: CustomPaint(
                painter: _InkPainter(strokes: _strokes, current: _current),
                size: Size.infinite,
              ),
            );
          },
        ),
      ),
    );

    if (!widget.hideHeaderBar) return pad;

    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: pad,
    );
  }

  void _onStart(DragStartDetails details) {
    setState(() {
      _current = [details.localPosition];
      _strokes.add(_current!);
    });
  }

  void _onUpdate(DragUpdateDetails details) {
    setState(() {
      _current?.add(details.localPosition);
    });
  }

  void _onEnd(DragEndDetails details) {
    _current = null;
    _scheduleRecognize();
  }

  void _scheduleRecognize() {
    _recognizeDebounce?.cancel();
    _recognizeDebounce = Timer(const Duration(milliseconds: 450), _recognize);
  }

  Future<void> _recognize() async {
    if (!widget.enabled || !hasInk || _recognizing) return;
    setState(() => _recognizing = true);
    try {
      final ink = buildInkFromStrokes(_strokes);
      final text = await DigitalInkService.instance.recognize(
        ink: ink,
        writingWidth: _padSize.width,
        writingHeight: _padSize.height,
      );
      if (!mounted) return;
      if (text != null && text.isNotEmpty) {
        widget.onRecognized(text);
      }
    } finally {
      if (mounted) {
        setState(() => _recognizing = false);
      }
    }
  }
}

class _InkHeaderBar extends StatelessWidget {
  const _InkHeaderBar({
    required this.recognizing,
    required this.hasInk,
    required this.enabled,
    required this.onRecognize,
    required this.onClear,
    this.compact = false,
  });

  final bool recognizing;
  final bool hasInk;
  final bool enabled;
  final Future<void> Function() onRecognize;
  final VoidCallback onClear;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final bar = Row(
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (!compact) ...[
          Text(
            l10n.answerHandwriting,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white60,
            ),
          ),
        ],
        if (recognizing) ...[
          if (!compact) const SizedBox(width: 8),
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.amber.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            l10n.answerInkRecognizing,
            style: TextStyle(
              color: Colors.amber.withValues(alpha: 0.85),
              fontSize: 10,
            ),
          ),
        ],
        if (!compact) const Spacer(),
        TextButton.icon(
          onPressed: enabled && hasInk && !recognizing ? onRecognize : null,
          icon: const Icon(Icons.text_fields, size: 14),
          label: Text(l10n.answerRecognize),
          style: TextButton.styleFrom(
            foregroundColor: Colors.amber,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            textStyle: const TextStyle(fontSize: 11),
          ),
        ),
        TextButton(
          onPressed: enabled && hasInk ? onClear : null,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white70,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            textStyle: const TextStyle(fontSize: 11),
          ),
          child: Text(l10n.answerInkClear),
        ),
      ],
    );

    if (!compact) return bar;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(6),
      ),
      child: bar,
    );
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter({required this.strokes, required this.current});

  final List<List<Offset>> strokes;
  final List<Offset>? current;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      _drawStroke(canvas, paint, stroke);
    }
  }

  void _drawStroke(Canvas canvas, Paint paint, List<Offset> points) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _InkPainter oldDelegate) => true;
}

class _InkSideSymbolColumn extends StatelessWidget {
  const _InkSideSymbolColumn({
    required this.symbols,
    required this.enabled,
    required this.onSymbol,
  });

  final List<String> symbols;
  final bool enabled;
  final ValueChanged<String>? onSymbol;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      child: Column(
        children: symbols.map((symbol) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Material(
                color: enabled ? Colors.white12 : Colors.white10,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: enabled && onSymbol != null
                      ? () => onSymbol!(symbol)
                      : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Center(
                    child: Text(
                      symbol,
                      style: TextStyle(
                        color: enabled ? Colors.amber : Colors.white38,
                        fontWeight: FontWeight.w700,
                        fontSize: symbol == '√' ? 28 : 22,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
