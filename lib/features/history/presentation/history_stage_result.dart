import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';

const _resultGrades = ['S', 'A', 'B', 'C', 'D', 'F'];

Color _gradeColor(String grade) => switch (grade) {
  'S' => const Color(0xFFFFD54F),
  'A' => const Color(0xFF69F0AE),
  'B' => const Color(0xFF80D8FF),
  'C' => const Color(0xFFFFCC80),
  'D' => const Color(0xFFFFAB91),
  _ => const Color(0xFFFF8A80),
};

double _gradePeak(String grade) => switch (grade) {
  'S' => 1.34,
  'A' => 1.26,
  'B' => 1.18,
  'C' => 1.12,
  'D' => 1.08,
  _ => 1.05,
};

/// 결과창 안쪽 너비·높이에 곱하는 배율.
/// 전역 scaledFont는 태블릿에서 글자만 키우므로 여기서는 쓰지 않는다.
class _ResultScale {
  const _ResultScale(this.scale);

  final double scale;

  static const pad = 14.0;
  static const gutter = 12.0;
  static const title = 22.0;
  static const gap = 12.0;
  static const middle = 176.0;
  static const button = 48.0;
  static const column = 300.0;

  static double of(BoxConstraints constraints) {
    final w = constraints.maxWidth;
    final h = constraints.maxHeight;
    if (!w.isFinite || !h.isFinite || w < 8 || h < 8) return 1;
    const widthUnit = pad * 2 + gutter * 2 + 1 + column * 2;
    const heightUnit = pad * 2 + title + gap + middle + gap + button;
    return math.min(w / widthUnit, h / heightUnit).clamp(0.4, 3.2);
  }

  double get pxPad => pad * scale;
  double get pxGutter => gutter * scale;
  double get titleSize => title * scale;
  double get pxGap => gap * scale;
  double get buttonH => button * scale;
  double get buttonFont => 18 * scale;
  double get activeLetter => 56 * scale;
  double get quietLetter => 32 * scale;
  double get letterPad => 4 * scale;
  double get star => 36 * scale;
  double get starGrow => 8 * scale;
  double get caption => 18 * scale;
  double get countLabel => 20 * scale;
  double get countValue => 34 * scale;
}

/// 연습 결과. 왼쪽은 등급·별, 오른쪽은 문제 수와 정답·오답.
/// 버튼은 결과창 오른쪽 아래에만 둔다.
class HistoryStageResult extends StatefulWidget {
  const HistoryStageResult({
    super.key,
    required this.title,
    required this.correct,
    required this.total,
    required this.grade,
    required this.stars,
    this.onNextUnit,
    this.hasNextUnit = false,
    this.nextUnitLabel = '다음 단원',
    this.onBackToList,
  });

  final String title;
  final int correct;
  final int total;
  final String grade;
  final int stars;
  final VoidCallback? onNextUnit;
  final bool hasNextUnit;
  final String nextUnitLabel;
  final VoidCallback? onBackToList;

  @override
  State<HistoryStageResult> createState() => _HistoryStageResultState();
}

class _HistoryStageResultState extends State<HistoryStageResult>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _emphasis;

  @override
  void initState() {
    super.initState();
    final grade = widget.grade;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: switch (grade) {
          'S' => 1400,
          'A' => 800,
          'B' => 650,
          'C' => 520,
          _ => 420,
        },
      ),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: switch (grade) {
        'S' => Curves.easeInOut,
        'A' => Curves.easeOutBack,
        'B' => Curves.easeOutCubic,
        _ => Curves.easeOut,
      },
    );
    _emphasis = grade == 'S'
        ? TweenSequence<double>([
            TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 35),
            TweenSequenceItem(tween: Tween(begin: 1, end: 0.7), weight: 20),
            TweenSequenceItem(tween: Tween(begin: 0.7, end: 1), weight: 45),
          ]).animate(curved)
        : curved;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wrong = (widget.total - widget.correct).clamp(0, widget.total);
    return ChalkboardFrame(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final metrics = _ResultScale(_ResultScale.of(constraints));
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.noScaling,
            ),
            child: Padding(
              padding: EdgeInsets.all(metrics.pxPad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${widget.title} · 결과',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: metrics.titleSize,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  SizedBox(height: metrics.pxGap),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _gradeSide(metrics)),
                        SizedBox(width: metrics.pxGutter),
                        SizedBox(
                          width: 1,
                          child: const ColoredBox(color: Colors.white24),
                        ),
                        SizedBox(width: metrics.pxGutter),
                        Expanded(child: _counts(metrics, wrong)),
                      ],
                    ),
                  ),
                  SizedBox(height: metrics.pxGap),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _actions(metrics),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _gradeSide(_ResultScale metrics) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: AnimatedBuilder(
        animation: _emphasis,
        builder: (context, _) {
          final t = _emphasis.value.clamp(0.0, 1.2).toDouble();
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 22 * metrics.scale),
              Row(
                key: const ValueKey('history-result-grades'),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final mark in _resultGrades) _letter(metrics, mark, t),
                ],
              ),
              SizedBox(height: 8 * metrics.scale),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2 * metrics.scale,
                      ),
                      child: Icon(
                        i < widget.stars ? Icons.star : Icons.star_border,
                        size: metrics.star +
                            (i < widget.stars ? metrics.starGrow * t : 0),
                        color: i < widget.stars
                            ? const Color(0xFFFFD54F)
                            : Colors.white38,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 4 * metrics.scale),
              Text(
                '별 ${widget.stars}개',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: metrics.caption,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _letter(_ResultScale metrics, String mark, double t) {
    final active = mark == widget.grade;
    final color = active ? _gradeColor(mark) : Colors.white38;
    final peak = _gradePeak(mark);
    final scale = active ? (1 + (peak - 1) * t) : 1.0;
    final glow = t.clamp(0.0, 1.0).toDouble();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: metrics.letterPad),
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.bottomCenter,
        child: Text(
          mark,
          key: ValueKey('history-result-grade-$mark'),
          style: TextStyle(
            color: color,
            fontSize: active ? metrics.activeLetter : metrics.quietLetter,
            fontWeight: FontWeight.w900,
            height: 1,
            shadows: active
                ? [
                    Shadow(
                      color: color.withValues(alpha: 0.85 * glow),
                      blurRadius: 18 * glow * metrics.scale,
                    ),
                  ]
                : null,
          ),
        ),
      ),
    );
  }

  Widget _counts(_ResultScale metrics, int wrong) {
    final labelStyle = TextStyle(
      color: Colors.white.withValues(alpha: 0.72),
      fontSize: metrics.countLabel,
      fontWeight: FontWeight.w700,
      height: 1,
    );
    final valueStyle = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w800,
      fontSize: metrics.countValue,
      height: 1,
    );
    Widget line(String label, String value) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 6 * metrics.scale),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 88 * metrics.scale,
              child: Text(label, style: labelStyle),
            ),
            Text(value, style: valueStyle),
          ],
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          line('문제 수', '${widget.total}'),
          line('정답', '${widget.correct}'),
          line('오답', '$wrong'),
        ],
      ),
    );
  }

  Widget _actions(_ResultScale metrics) {
    final showNext = widget.hasNextUnit && widget.onNextUnit != null;
    if (!showNext && widget.onBackToList == null) {
      return const SizedBox.shrink();
    }
    final style = ButtonStyle(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      minimumSize: WidgetStatePropertyAll(Size(0, metrics.buttonH)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16 * metrics.scale),
      ),
    );
    final textStyle = TextStyle(
      fontSize: metrics.buttonFont,
      fontWeight: FontWeight.w800,
      height: 1,
    );
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8 * metrics.scale,
      runSpacing: 4 * metrics.scale,
      children: [
        if (showNext)
          FilledButton(
            key: const ValueKey('history-result-next'),
            style: style,
            onPressed: widget.onNextUnit,
            child: Text(widget.nextUnitLabel, style: textStyle),
          ),
        if (widget.onBackToList != null)
          OutlinedButton(
            key: const ValueKey('history-result-list'),
            style: style,
            onPressed: widget.onBackToList,
            child: Text('목록으로', style: textStyle),
          ),
      ],
    );
  }
}
