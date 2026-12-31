import 'dart:async';
import 'package:flutter/material.dart';

/// Hotspots are normalized against the exact displayed image, never the outer
/// screen, crop, or letterbox. No hit target exists for an unloaded image.
bool validHorongiTarget(Rect r) =>
    [r.left, r.top, r.right, r.bottom].every((v) => v.isFinite) &&
    !r.isEmpty &&
    r.left >= 0 &&
    r.top >= 0 &&
    r.right <= 1 &&
    r.bottom <= 1;

class HorongiTargetImage extends StatefulWidget {
  const HorongiTargetImage({
    super.key,
    required this.asset,
    required this.target,
    required this.active,
    required this.found,
    required this.onCorrect,
    this.onMiss,
    this.hint = false,
    this.sceneLabel = '그림 속 호롱이를 찾아요',
    this.sceneImage,
    this.sceneAspectRatio = 16 / 9,
    this.hitKey,
    this.ringKey = const ValueKey('english-reading-horongi-ring'),
    this.hintRingKey = const ValueKey('english-reading-horongi-hint-ring'),
    this.targetLabel = '그림 속 호롱이',
    this.errorFallback,
  });
  final String asset, sceneLabel;
  final Rect target;
  final bool active, found, hint;
  final VoidCallback onCorrect;
  final VoidCallback? onMiss;
  final Widget? sceneImage;
  final double sceneAspectRatio;
  final Key? hitKey, ringKey, hintRingKey;
  final String targetLabel;
  final Widget? errorFallback;

  @override
  State<HorongiTargetImage> createState() => _HorongiTargetImageState();
}

class _HorongiTargetImageState extends State<HorongiTargetImage> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  Size? _imageSize;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant HorongiTargetImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset ||
        oldWidget.sceneImage != widget.sceneImage) {
      _detach();
      _imageSize = null;
      _resolve();
    }
  }

  void _resolve() {
    if (widget.sceneImage != null) return;
    final next = AssetImage(
      widget.asset,
    ).resolve(createLocalImageConfiguration(context));
    if (_stream?.key == next.key) return;
    _detach();
    _imageSize = null;
    _stream = next;
    final listener = ImageStreamListener(
      (info, synchronous) {
        final size = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
        info.dispose();
        if (!mounted || _stream != next) return;
        if (synchronous) {
          _imageSize = size;
        } else {
          setState(() => _imageSize = size);
        }
      },
      onError: (error, stack) {
        if (mounted && _stream == next && _imageSize != null) {
          setState(() => _imageSize = null);
        }
      },
    );
    _listener = listener;
    next.addListener(listener);
  }

  void _detach() {
    if (_listener != null) _stream?.removeListener(_listener!);
    _stream = null;
    _listener = null;
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final canvas = box.biggest;
      final source = widget.sceneImage != null
          ? Size(widget.sceneAspectRatio, 1)
          : _imageSize;
      final valid =
          source != null &&
          !source.isEmpty &&
          validHorongiTarget(widget.target) &&
          !canvas.isEmpty &&
          canvas.isFinite;
      final frame = valid
          ? Alignment.center.inscribe(
              applyBoxFit(BoxFit.contain, source, canvas).destination,
              Offset.zero & canvas,
            )
          : Rect.zero;
      final r = widget.target;
      final target = Rect.fromLTWH(
        frame.left + frame.width * r.left,
        frame.top + frame.height * r.top,
        frame.width * r.width,
        frame.height * r.height,
      );
      final canHit = valid && widget.active && !widget.found;
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: canHit
              ? (tap) {
                  if (!frame.contains(tap.localPosition)) return;
                  if (target.contains(tap.localPosition)) {
                    widget.onCorrect();
                  } else {
                    widget.onMiss?.call();
                  }
                }
              : null,
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.sceneImage ??
                  Image.asset(
                    widget.asset,
                    fit: BoxFit.contain,
                    semanticLabel: widget.sceneLabel,
                    errorBuilder: (_, __, ___) =>
                        widget.errorFallback ?? const Center(child: Text('그림을 열지 못했어요.')),
                  ),
              if (canHit && widget.hitKey != null)
                Positioned.fromRect(
                  rect: target,
                  child: Semantics(
                    label: widget.targetLabel,
                    button: true,
                    child: GestureDetector(
                      key: widget.hitKey,
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onCorrect,
                    ),
                  ),
                ),
              if (valid && (widget.found || widget.hint))
                Positioned.fromRect(
                  rect: target,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      key: widget.found
                          ? widget.ringKey
                          : widget.hintRingKey,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: widget.found
                              ? const Color(0xff17645e)
                              : const Color(0xffffa33c),
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// A separate optional picture exercise; never alters the passage answer,
/// progress, star rewards, or quiz score. A real hit gets one correct cue.
class HorongiFindPanel extends StatefulWidget {
  const HorongiFindPanel({
    super.key,
    required this.asset,
    required this.target,
    required this.correctSound,
    required this.sceneLabel,
    this.findLine = '',
    this.sceneImage,
    this.sceneAspectRatio = 16 / 9,
    this.compact = false,
  });
  final String asset, sceneLabel, findLine;
  final Rect target;
  final Future<void> Function() correctSound;
  final Widget? sceneImage;
  final double sceneAspectRatio;
  final bool compact;
  @override
  State<HorongiFindPanel> createState() => _HorongiFindPanelState();
}

class _HorongiFindPanelState extends State<HorongiFindPanel> {
  bool _found = false, _skipped = false, _hint = false;
  int _misses = 0;

  @override
  void didUpdateWidget(covariant HorongiFindPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset || oldWidget.target != widget.target) {
      _found = _skipped = _hint = false;
      _misses = 0;
    }
  }

  void _correct() {
    if (_found || _skipped) return;
    setState(() => _found = true);
    unawaited(widget.correctSound().catchError((_) {}));
  }

  @override
  Widget build(BuildContext context) {
    final pic = HorongiTargetImage(
      key: const ValueKey('english-reading-scene'),
      asset: widget.asset,
      target: widget.target,
      active: !_found && !_skipped,
      found: _found,
      hint: _hint && !_skipped,
      sceneLabel: widget.sceneLabel,
      sceneImage: widget.sceneImage,
      sceneAspectRatio: widget.sceneAspectRatio,
      onCorrect: _correct,
      onMiss: () => setState(() => _misses++),
    );
    final text = _found
        ? '정답! 호롱이를 찾았어요! ${widget.findLine}'
        : _skipped
        ? '그림 놀이는 건너뛰었어요.'
        : _hint
        ? '힌트: 표시된 곳에서 호롱이를 찾아 눌러 봐요.'
        : _misses > 0
        ? '아직 못 찾았어요. 한 번 더 살펴봐요.'
        : '그림 속 호롱이를 찾아 눌러 봐요.';
    final controls = <Widget>[
      Semantics(
        liveRegion: true,
        child: Text(
          text,
          key: ValueKey(
            _found
                ? 'english-reading-horongi-correct'
                : 'english-reading-horongi-status',
          ),
          style: TextStyle(
            fontSize: widget.compact ? 11 : 14,
            color: _found ? const Color(0xff17645e) : const Color(0xff243747),
            fontWeight: _found ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
      if (!_found && !_skipped)
        Wrap(
          spacing: 4,
          children: [
            TextButton(
              key: const ValueKey('english-reading-horongi-hint'),
              onPressed: _hint ? null : () => setState(() => _hint = true),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: const Text('힌트 보기'),
            ),
            TextButton(
              key: const ValueKey('english-reading-skip'),
              onPressed: () => setState(() => _skipped = true),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: const Text('건너뛰기'),
            ),
          ],
        ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final bounded = box.hasBoundedHeight;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (bounded)
              Expanded(child: pic)
            else
              AspectRatio(aspectRatio: 16 / 9, child: pic),
            const SizedBox(height: 4),
            ...controls,
          ],
        );
      },
    );
  }
}
