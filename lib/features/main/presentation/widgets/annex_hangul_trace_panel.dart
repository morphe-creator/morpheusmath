import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:morpheusmath/features/main/domain/annex_hangul_trace_judge.dart';
import 'package:morpheusmath/features/main/presentation/widgets/annex_notebook_chrome.dart';

/// 별관 한글 길 따라쓰기 단계.
/// 0 따라쓰기 워밍업 → 1 반짝이 가이드와 함께 → 2 스스로 쓰고 판정받기.
/// 호롱이 쪽 반응.
enum AnnexHangulMood { idle, happy, cheer }

class AnnexHangulTracePanel extends StatefulWidget {
  const AnnexHangulTracePanel({
    super.key,
    required this.targets,
    required this.onFinished,
    required this.onSpeak,
    this.onFeedback,
    this.wordCueOf,
  });

  final List<String> targets;
  final VoidCallback onFinished;
  final ValueChanged<String> onSpeak;

  /// 호롱이 말풍선과 표정을 바꿔 달라고 알린다.
  final void Function(String message, AnnexHangulMood mood)? onFeedback;

  /// 글자를 다 썼을 때 보여 줄 낱말 그림(이모지).
  final String? Function(String target)? wordCueOf;

  @override
  State<AnnexHangulTracePanel> createState() => _AnnexHangulTracePanelState();
}

class _InkStroke {
  _InkStroke(this.color);
  final Color color;
  final List<Offset> points = [];
}

const _crayonColors = <Color>[
  Color(0xFF1B7F8C),
  Color(0xFFE8556D),
  Color(0xFFF2A11D),
  Color(0xFF4C9A4F),
  Color(0xFF7A5CC7),
];

class _AnnexHangulTracePanelState extends State<AnnexHangulTracePanel>
    with TickerProviderStateMixin {
  int _targetIndex = 0;
  int _stage = 0;
  int _attempts = 0;
  final List<_InkStroke> _strokes = [];
  _InkStroke? _active;
  Color _crayon = _crayonColors.first;
  AnnexTraceJudgement? _judgement;
  bool _celebrating = false;
  bool _showWordCard = false;
  int _stickers = 0;
  Timer? _advanceTimer;
  Size _padSize = Size.zero;

  late final AnimationController _sparkle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();
  late final AnimationController _celebrate = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  String get _target {
    if (widget.targets.isEmpty) return '';
    return widget.targets[_targetIndex.clamp(0, widget.targets.length - 1)];
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _sparkle.dispose();
    _celebrate.dispose();
    super.dispose();
  }

  String get _stageGuide => switch (_stage) {
        0 => '① 점선 따라 써 보기',
        1 => '② 반짝이를 따라 써 보기',
        _ => '③ 스스로 「$_target」 쓰고 도장 받기',
      };

  void _clearInk() {
    setState(() {
      _strokes.clear();
      _active = null;
    });
  }

  void _judge() {
    if (_celebrating || _showWordCard) return;
    _attempts++;
    final result = AnnexHangulTraceJudge.judge(
      target: _target,
      strokes: [for (final s in _strokes) s.points],
      padSize: _padSize == Size.zero ? const Size(300, 200) : _padSize,
      attempt: _attempts,
    );
    setState(() => _judgement = result);
    widget.onFeedback?.call(
      result.message,
      result.passed ? AnnexHangulMood.happy : AnnexHangulMood.cheer,
    );
    widget.onSpeak(result.message.replaceAll(RegExp('[✨🌟⭐]'), ''));
    if (result.passed) {
      setState(() => _celebrating = true);
      _celebrate.forward(from: 0);
      _advanceTimer?.cancel();
      _advanceTimer = Timer(const Duration(milliseconds: 1500), _afterCelebration);
    }
  }

  void _afterCelebration() {
    if (!mounted) return;
    _advanceTimer?.cancel();
    if (_stage < 2) {
      setState(() {
        _stage++;
        _attempts = 0;
        _strokes.clear();
        _judgement = null;
        _celebrating = false;
      });
      widget.onFeedback?.call(_stagePrompt, AnnexHangulMood.idle);
      widget.onSpeak(_stagePrompt);
      return;
    }
    // 세 단계를 마치면 낱말 그림 카드와 스티커.
    setState(() {
      _celebrating = false;
      _showWordCard = true;
      _stickers++;
    });
    final cue = widget.wordCueOf?.call(_target);
    widget.onSpeak(cue == null ? '$_target, 참 잘했어요!' : '$_target! 참 잘했어요!');
    _advanceTimer = Timer(const Duration(milliseconds: 1900), _nextTarget);
  }

  String get _stagePrompt => switch (_stage) {
        1 => '이번엔 반짝이를 따라 「$_target」${_ro(_target)} 써 볼까?',
        _ => '이번엔 스스로 「$_target」${_ro(_target)} 멋지게 써 보자!',
      };

  static String _ro(String s) {
    if (s.isEmpty) return '로';
    final c = s.codeUnitAt(s.length - 1);
    if (c >= 0xAC00 && c <= 0xD7A3) {
      final j = (c - 0xAC00) % 28;
      return (j == 0 || j == 8) ? '로' : '으로';
    }
    return const {'ㄴ', 'ㄹ', 'ㅁ', 'ㅇ'}.contains(s[s.length - 1]) ? '으로' : '로';
  }

  void _nextTarget() {
    if (!mounted) return;
    _advanceTimer?.cancel();
    if (_targetIndex + 1 < widget.targets.length) {
      setState(() {
        _targetIndex++;
        _stage = 0;
        _attempts = 0;
        _strokes.clear();
        _judgement = null;
        _showWordCard = false;
      });
      widget.onFeedback?.call('$_target · 차근차근!', AnnexHangulMood.idle);
      widget.onSpeak('$_target 글자를 따라 써 보세요.');
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final retry = _judgement != null && !_judgement!.passed && !_celebrating;
    return LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxHeight < 330;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 따라쓰기 안내는 글씨판 바깥 위쪽에 둔다.
            Padding(
              padding: EdgeInsets.only(bottom: compact ? 4 : 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _stageGuide,
                      key: const Key('annex-trace-guide-outside'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 14 : 15,
                        fontWeight: FontWeight.w900,
                        color: AnnexTheme.teal,
                      ),
                    ),
                  ),
                  _StickerBar(
                    total: math.max(1, widget.targets.length),
                    filled: _stickers,
                  ),
                  const SizedBox(width: 4),
                  _smallTextButton(
                    key: const Key('annex-trace-clear'),
                    label: retry ? '다시 쓰기' : '지우기',
                    onTap: () {
                      _clearInk();
                      if (retry) setState(() => _judgement = null);
                    },
                  ),
                  _smallTextButton(
                    label: '건너뛰기',
                    onTap: widget.onFinished,
                  ),
                ],
              ),
            ),
            Expanded(child: _buildPad(compact)),
            SizedBox(height: compact ? 6 : 10),
            _buildBottomRow(compact, retry),
          ],
        );
      },
    );
  }

  Widget _smallTextButton({
    Key? key,
    required String label,
    required VoidCallback onTap,
  }) {
    return TextButton(
      key: key,
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(40, 32),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Text(label),
    );
  }

  Widget _buildPad(bool compact) {
    final guideAlpha = switch (_stage) {
      0 => 0.20,
      1 => 0.13,
      _ => 0.0,
    };
    final retry = _judgement != null && !_judgement!.passed && !_celebrating;
    return Container(
      key: const Key('annex-trace-pad'),
      decoration: BoxDecoration(
        color: AnnexTheme.creamBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _celebrating ? AnnexTheme.goldStar : AnnexTheme.teal,
          width: 2.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: LayoutBuilder(
          builder: (context, c) {
            _padSize = Size(c.maxWidth, c.maxHeight);
            final guideBox = AnnexHangulTraceJudge.guideBoxFor(_target, _padSize);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) {
                if (_celebrating || _showWordCard) return;
                setState(() {
                  _active = _InkStroke(_crayon)..points.add(d.localPosition);
                  _strokes.add(_active!);
                  if (retry) _judgement = null;
                });
              },
              onPanUpdate: (d) {
                if (_active == null) return;
                setState(() => _active!.points.add(d.localPosition));
              },
              onPanEnd: (_) => _active = null,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: _PaperGridPainter()),
                  if (guideAlpha > 0)
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _target,
                          style: TextStyle(
                            fontSize: 132,
                            fontWeight: FontWeight.w900,
                            color: AnnexTheme.ink.withValues(alpha: guideAlpha),
                          ),
                        ),
                      ),
                    ),
                  if (_stage == 1 || retry)
                    AnimatedBuilder(
                      animation: _sparkle,
                      builder: (context, _) => CustomPaint(
                        painter: _GuideSparklePainter(
                          target: _target,
                          box: guideBox,
                          t: _sparkle.value,
                          highlight: retry ? _judgement?.highlight : null,
                        ),
                      ),
                    ),
                  AnimatedBuilder(
                    animation: _sparkle,
                    builder: (context, _) => CustomPaint(
                      painter: _CrayonStrokePainter(
                        strokes: _strokes,
                        t: _sparkle.value,
                        glitter: _stage >= 1,
                      ),
                    ),
                  ),
                  if (retry)
                    Positioned(
                      left: 8,
                      right: 8,
                      bottom: 6,
                      child: _HintBubble(
                        key: const Key('annex-trace-hint'),
                        text: _judgement!.message,
                      ),
                    ),
                  if (_celebrating)
                    AnimatedBuilder(
                      animation: _celebrate,
                      builder: (context, _) => CustomPaint(
                        painter: _CelebrationPainter(t: _celebrate.value),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Transform.scale(
                            scale: Curves.elasticOut.transform(
                              _celebrate.value.clamp(0.0, 1.0),
                            ),
                            child: _Stamp(
                              label: _judgement?.verdict ==
                                      AnnexTraceVerdict.encouraged
                                  ? '참 잘했어요'
                                  : '최고야!',
                            ),
                          ),
                          ),
                        ),
                      ),
                    ),
                  if (_showWordCard)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _WordCard(
                        key: const Key('annex-trace-word-card'),
                        target: _target,
                          cue: widget.wordCueOf?.call(_target),
                            ),
                          ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBottomRow(bool compact, bool retry) {
    final size = compact ? 44.0 : 50.0;
    return Row(
      children: [
        _RoundIcon(
          icon: Icons.volume_up_rounded,
          bg: const Color(0xFFF6C453),
          fg: AnnexTheme.ink,
          tooltip: '소리 듣기',
          size: size,
          onTap: () => widget.onSpeak('$_target 글자를 따라 써 보세요.'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final c in _crayonColors)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    key: Key('annex-crayon-${c.toARGB32()}'),
                    onTap: () => setState(() => _crayon = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: _crayon == c ? (compact ? 26 : 30) : (compact ? 20 : 24),
                      height: _crayon == c ? (compact ? 26 : 30) : (compact ? 20 : 24),
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _crayon == c ? AnnexTheme.ink : Colors.white,
                          width: 2.5,
                        ),
                        boxShadow: const [
                          BoxShadow(color: Color(0x22000000), blurRadius: 3),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (_celebrating || _showWordCard)
          FilledButton.icon(
            key: const Key('annex-trace-next-btn'),
            onPressed: _showWordCard ? _nextTarget : _afterCelebration,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('다음'),
            style: FilledButton.styleFrom(
              backgroundColor: AnnexTheme.goldStar,
              foregroundColor: AnnexTheme.ink,
            ),
          )
        else
          FilledButton.icon(
            key: const Key('annex-trace-done-btn'),
            onPressed: _judge,
            icon: const Icon(Icons.auto_awesome_rounded),
            label: Text(retry ? '다시 판정' : '다 썼어요!'),
            style: FilledButton.styleFrom(
              backgroundColor: AnnexTheme.teal,
              foregroundColor: Colors.white,
            ),
          ),
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.tooltip,
    required this.onTap,
    required this.size,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: fg, size: size * 0.56),
          ),
        ),
      ),
    );
  }
}

class _StickerBar extends StatelessWidget {
  const _StickerBar({required this.total, required this.filled});

  final int total;
  final int filled;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('annex-trace-stickers'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Icon(
              i < filled ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 20,
              color: i < filled ? AnnexTheme.goldStar : AnnexTheme.pathLine,
            ),
          ),
      ],
    );
  }
}

class _HintBubble extends StatelessWidget {
  const _HintBubble({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1C9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AnnexTheme.goldBorder, width: 1.5),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AnnexTheme.ink,
        ),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('annex-trace-stamp'),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0463C), width: 3.5),
      ),
      child: Transform.rotate(
        angle: -0.12,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Color(0xFFE0463C),
          ),
        ),
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({super.key, required this.target, this.cue});
  final String target;
  final String? cue;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.elasticOut,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AnnexTheme.goldBorder, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cue != null && cue!.trim().isNotEmpty)
              Text(cue!, style: const TextStyle(fontSize: 44)),
            Text(
              target,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: AnnexTheme.ink,
              ),
            ),
            const Text(
              '스티커 하나 받았어요! ⭐',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AnnexTheme.teal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaperGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFE9DDBF)
      ..strokeWidth = 1.2;
    const dash = 7.0;
    void dashed(Offset a, Offset b) {
      final len = (b - a).distance;
      final dir = (b - a) / len;
      for (var d = 0.0; d < len; d += dash * 2) {
        canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, len), p);
      }
    }
    dashed(Offset(size.width / 2, 8), Offset(size.width / 2, size.height - 8));
    dashed(Offset(8, size.height / 2), Offset(size.width - 8, size.height / 2));
  }

  @override
  bool shouldRepaint(covariant _PaperGridPainter oldDelegate) => false;
}

class _CrayonStrokePainter extends CustomPainter {
  _CrayonStrokePainter({
    required this.strokes,
    required this.t,
    required this.glitter,
  });

  final List<_InkStroke> strokes;
  final double t;
  final bool glitter;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      if (s.points.isEmpty) continue;
      final paint = Paint()
        ..color = s.color
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (s.points.length == 1) {
        canvas.drawCircle(s.points.first, 5.5, Paint()..color = s.color);
        continue;
      }
      final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
      for (var i = 1; i < s.points.length; i++) {
        path.lineTo(s.points[i].dx, s.points[i].dy);
      }
      canvas.drawPath(path, paint);
      // 획 위에 작은 반짝이.
      var count = 0;
      for (var i = 0; i < s.points.length; i += 6) {
        final p = s.points[i];
        final phase = (t * 2 * math.pi) + count;
        final r = (glitter ? 3.2 : 2.2) * (0.6 + 0.4 * math.sin(phase).abs());
        _star(canvas, p + const Offset(5, -6), r, const Color(0xFFFFD45A));
        count++;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CrayonStrokePainter oldDelegate) => true;
}

void _star(Canvas canvas, Offset c, double r, Color color) {
  final path = Path();
  for (var i = 0; i < 8; i++) {
    final rr = i.isEven ? r : r * 0.42;
    final a = -math.pi / 2 + i * math.pi / 4;
    final p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  path.close();
  canvas.drawPath(path, Paint()..color = color);
}

/// 2단계 반짝이 가이드, 그리고 교정 때 아쉬운 곳 강조.
class _GuideSparklePainter extends CustomPainter {
  _GuideSparklePainter({
    required this.target,
    required this.box,
    required this.t,
    this.highlight,
  });

  final String target;
  final Rect box;
  final double t;
  final Rect? highlight;

  @override
  void paint(Canvas canvas, Size size) {
    if (highlight == null) {
      // 글자 상자 둘레를 도는 반짝이 점.
      final pts = <Offset>[
        box.topLeft,
        box.topCenter,
        box.topRight,
        box.centerRight,
        box.bottomRight,
        box.bottomCenter,
        box.bottomLeft,
        box.centerLeft,
      ];
      for (var i = 0; i < pts.length; i++) {
        final tw = 0.5 + 0.5 * math.sin((t + i / pts.length) * 2 * math.pi);
        _star(
          canvas,
          pts[i],
          4 + 3 * tw,
          Color.lerp(const Color(0xFFFFE08A), const Color(0xFFFFB300), tw)!,
        );
      }
    } else {
      final h = highlight!;
      final rect = Rect.fromLTRB(
        box.left + h.left.clamp(0.0, 1.0) * box.width,
        box.top + h.top.clamp(0.0, 1.0) * box.height,
        box.left + h.right.clamp(0.0, 1.0) * box.width,
        box.top + h.bottom.clamp(0.0, 1.0) * box.height,
      );
      final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi);
      final paint = Paint()
        ..color = const Color(0xFFFF8A3D).withValues(alpha: 0.55 + 0.4 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(4), const Radius.circular(14)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GuideSparklePainter oldDelegate) => true;
}

class _CelebrationPainter extends CustomPainter {
  _CelebrationPainter({required this.t});
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final colors = [
      const Color(0xFFFFC93C),
      const Color(0xFFFF6F91),
      const Color(0xFF4FC3F7),
      const Color(0xFF81C784),
      const Color(0xFFB388FF),
    ];
    final rnd = math.Random(7);
    for (var i = 0; i < 22; i++) {
      final a = rnd.nextDouble() * 2 * math.pi;
      final dist = (0.15 + rnd.nextDouble() * 0.45) * size.shortestSide * Curves.easeOut.transform(t);
      final p = center + Offset(math.cos(a), math.sin(a)) * dist;
      final alpha = (1 - t).clamp(0.0, 1.0);
      _star(canvas, p, 5 + rnd.nextDouble() * 5, colors[i % colors.length].withValues(alpha: 0.3 + 0.7 * alpha));
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationPainter oldDelegate) => oldDelegate.t != t;
}
