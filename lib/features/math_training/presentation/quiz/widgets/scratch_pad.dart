import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class ScratchPad extends StatefulWidget {
  const ScratchPad({
    super.key,
    this.enabled = true,
    this.hideTitleBar = false,
    this.showClearButton = true,
    this.showToolbar = true,
  });

  final bool enabled;
  final bool hideTitleBar;
  final bool showClearButton;
  final bool showToolbar;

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

  void toggleEraser() {
    setState(() => _eraser = !_eraser);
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
    if (!widget.showToolbar) return const SizedBox.shrink();

    final tools = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showClearButton)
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

/// 연습장(필기 영역). 상하 이동은 오직 하단 버튼으로만 가능 (드래그 스크롤 비활성).
/// 드래그 스크롤을 허용하면 필기(잉크) 인식과 제스처가 충돌하여 인식이 불안정해짐.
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
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _expandDown(double step) {
    setState(() {
      _extraHeight = (_extraHeight + step).clamp(0.0, 2000.0).toDouble();
    });
    _scrollAfterLayout(step);
  }

  void _shrinkUp(double step) {
    _scrollAfterLayout(-step);
  }

  void _scrollAfterLayout(double delta) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final pos = _scrollController.position;
      final target = (pos.pixels + delta)
          .clamp(0.0, pos.maxScrollExtent)
          .toDouble();
      if ((target - pos.pixels).abs() > 2) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        const controlBarHeight = 48.0;
        final baseHeight = constraints.maxHeight - controlBarHeight;
        final canvasHeight = (baseHeight + _extraHeight)
            .clamp(120.0, 2400.0)
            .toDouble();
        final pageStep = (baseHeight * 0.25).clamp(80.0, 180.0).toDouble();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                // 드래그로 스크롤 금지. 연습장 상하 이동은 하단 버튼으로만 하도록 함.
                // (드래그 스크롤이 필기 인식과 충돌하여 인식이 잘 안 되는 문제 해결)
                physics: const NeverScrollableScrollPhysics(),
                child: SizedBox(
                  height: canvasHeight,
                  child: ScratchPad(
                    key: widget.scratchPadKey,
                    enabled: widget.enabled,
                    hideTitleBar: true,
                    showToolbar: false,
                    showClearButton: false, // 지우기 버튼은 하단 컨트롤 바로 이동
                  ),
                ),
              ),
            ),

            // === 하단 컨트롤 바 ===
            // 연습장 상하 이동은 오직 이 버튼들로만 (드래그 스크롤 완전 차단)
            // + 지우기 + 정답확인 배치
            Container(
              height: controlBarHeight,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                border: Border(
                  top: BorderSide(color: Colors.white24, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  // 상하 이동 버튼 (드래그 불가, 버튼으로만 연습장 스크롤 + 공간 확보)
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_up, size: 22),
                    color: Colors.white70,
                    onPressed: () => _shrinkUp(pageStep),
                    tooltip: '연습장 위로 이동',
                  ),
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_down, size: 22),
                    color: Colors.white70,
                    onPressed: () => _expandDown(pageStep),
                    tooltip: '연습장 아래로 이동 (추가 공간)',
                  ),

                  const SizedBox(width: 8),

                  // 지우기 버튼 (confirm은 상위 bottomActions(힌트+정답확인)에서 중앙 관리. 연습장 선택 시에도 hint/confirm visible)
                  OutlinedButton.icon(
                    onPressed: widget.enabled
                        ? () => widget.scratchPadKey.currentState?.clear()
                        : null,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(l10n.answerInkClear, style: const TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white30),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: const Size(0, 36),
                    ),
                  ),

                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.auto_fix_high_outlined, size: 18),
                    color: Colors.white70,
                    onPressed: widget.enabled
                        ? () => widget.scratchPadKey.currentState
                            ?.toggleEraser()
                        : null,
                    tooltip: l10n.eraserTool,
                  ),

                  const Spacer(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

}
