import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_control_bar.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

typedef AnswerInkCandidatesRecognizer =
    Future<List<String>> Function(List<List<Offset>> strokes, Size padSize);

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
    this.onInkChanged,
    this.onRecognizedCandidates,
    this.recognitionMode = InkRecognitionMode.math,
    this.strokeColor = Colors.white,
    this.autoRecognize = true,
    this.onStrokesEdited,
    this.recognizeCandidatesOverride,
  });

  final bool enabled;
  final ValueChanged<String> onRecognized;
  final double? height;
  final bool expand;

  /// true이면 상단 바 없이 필기판만 표시 (컨트롤 바는 [HandwritingAnswerSurface] 등 상위에서 배치).
  final bool hideHeaderBar;
  final List<String> sideSymbols;
  final ValueChanged<String>? onSideSymbol;
  final VoidCallback? onInkChanged;

  /// 정규화된 인식 후보(우선순위 순). 있으면 한 번의 인식으로 함께 전달된다.
  final ValueChanged<List<String>>? onRecognizedCandidates;
  final InkRecognitionMode recognitionMode;
  final Color strokeColor;
  final bool autoRecognize;
  final VoidCallback? onStrokesEdited;
  final AnswerInkCandidatesRecognizer? recognizeCandidatesOverride;

  @override
  State<AnswerInkPad> createState() => AnswerInkPadState();
}

class AnswerInkPadState extends State<AnswerInkPad> {
  final List<List<Offset>> _strokes = [];
  List<Offset>? _current;
  Timer? _recognizeDebounce;
  var _recognizing = false;
  var _revision = 0;
  var _request = 0;
  Size _padSize = Size.zero;

  bool get hasInk =>
      _strokes.isNotEmpty || (_current != null && _current!.isNotEmpty);

  bool get recognizing => _recognizing;

  void clear() {
    _recognizeDebounce?.cancel();
    _revision++;
    _request++;
    setState(() {
      _strokes.clear();
      _current = null;
      _recognizing = false;
    });
    widget.onStrokesEdited?.call();
    widget.onInkChanged?.call();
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
          SizedBox(height: widget.height ?? 96, child: inkArea),
      ],
    );
  }

  Widget _buildInkArea(BuildContext context) {
    final pad = _buildPadArea();
    if (widget.sideSymbols.isEmpty) return pad;

    return Row(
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
  }

  Widget _buildPadArea() {
    return ClipRRect(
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
              onPanCancel: widget.enabled ? _finishStroke : null,
              child: CustomPaint(
                painter: _InkPainter(
                  strokes: _strokes,
                  current: _current,
                  strokeColor: widget.strokeColor,
                ),
                size: Size.infinite,
              ),
            );
          },
        ),
      ),
    );
  }

  void _onStart(DragStartDetails details) {
    // 새 획을 시작하면 이전 획의 자동 인식 예약은 취소하고, 전체 필기를
    // 한 번에 다시 인식합니다.
    _recognizeDebounce?.cancel();
    setState(() {
      _revision++;
      _current = [details.localPosition];
      _strokes.add(_current!);
    });
    widget.onStrokesEdited?.call();
    widget.onInkChanged?.call();
  }

  void _onUpdate(DragUpdateDetails details) {
    setState(() {
      _current?.add(details.localPosition);
    });
  }

  void _onEnd(DragEndDetails details) => _finishStroke();

  void _finishStroke() {
    if (_current == null) return;
    _current = null;
    widget.onInkChanged?.call();
    if (widget.autoRecognize) _scheduleRecognize();
  }

  void _scheduleRecognize() {
    _recognizeDebounce?.cancel();
    _recognizeDebounce = Timer(const Duration(milliseconds: 450), _recognize);
  }

  Future<void> _recognize() async {
    if (!widget.enabled || !hasInk || _recognizing || _current != null) return;
    _recognizeDebounce?.cancel();
    final revision = _revision;
    final request = ++_request;
    setState(() => _recognizing = true);
    widget.onInkChanged?.call();
    try {
      final ink = buildInkFromStrokes(_strokes);
      var candidates = const <String>[];
      String? text;
      final override = widget.recognizeCandidatesOverride;
      if (override != null) {
        candidates = await override(
          _strokes.map((s) => List<Offset>.of(s)).toList(),
          _padSize,
        );
        if (candidates.isNotEmpty) text = candidates.first;
      } else if (widget.onRecognizedCandidates != null) {
        candidates = await DigitalInkService.instance.recognizeCandidates(
          ink: ink,
          writingWidth: _padSize.width,
          writingHeight: _padSize.height,
          mode: widget.recognitionMode,
        );
        if (candidates.isNotEmpty) text = candidates.first;
      } else {
        text = await DigitalInkService.instance.recognize(
          ink: ink,
          writingWidth: _padSize.width,
          writingHeight: _padSize.height,
          mode: widget.recognitionMode,
        );
      }
      if (!mounted ||
          request != _request ||
          revision != _revision ||
          !widget.enabled)
        return;
      if (text != null && text.isNotEmpty) {
        widget.onRecognized(text);
        widget.onRecognizedCandidates?.call(candidates);
      } else if (mounted) {
        widget.onRecognizedCandidates?.call(const []);
        final reason = DigitalInkService.instance.lastError;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              reason == null
                  ? (widget.recognitionMode == InkRecognitionMode.korean
                        ? '필기를 인식하지 못했어. 낱말을 조금 크게 다시 써 보자.'
                        : widget.recognitionMode == InkRecognitionMode.letters
                        ? '필기를 인식하지 못했어요. 글자를 조금 크게 써 주세요.'
                        : '필기를 인식하지 못했어요. 숫자를 조금 크게 다시 써 주세요.')
                  : '필기 모델을 준비하지 못했어요. 인터넷 연결 후 다시 시도해 주세요.',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (error) {
      debugPrint('AnswerInkPad: recognize failed: $error');
      if (mounted &&
          request == _request &&
          revision == _revision &&
          widget.enabled) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('필기 인식을 준비하지 못했어요. 잠시 후 다시 써 주세요.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted && request == _request) {
        setState(() => _recognizing = false);
        widget.onInkChanged?.call();
        if (revision != _revision &&
            widget.enabled &&
            widget.autoRecognize &&
            _current == null &&
            hasInk &&
            !(_recognizeDebounce?.isActive ?? false)) {
          _scheduleRecognize();
        }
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
  });

  final bool recognizing;
  final bool hasInk;
  final bool enabled;
  final Future<void> Function() onRecognize;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Text(
          l10n.answerHandwriting,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: Colors.white60),
        ),
        if (recognizing) ...[
          const SizedBox(width: 8),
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
        const Spacer(),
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
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter({
    required this.strokes,
    required this.current,
    required this.strokeColor,
  });

  final List<List<Offset>> strokes;
  final List<Offset>? current;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor.withValues(alpha: 0.92)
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
              child: symbol == 'R'
                  ? AnswerInkEnterButton(
                      enabled: enabled,
                      onPressed: enabled && onSymbol != null
                          ? () => onSymbol!('R')
                          : null,
                      height: 36,
                    )
                  : Material(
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
