import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 연산훈련소 진입 시 학년 선택 안내 — 5회 깜박임 후 사라짐.
class GradeSelectionHint extends StatefulWidget {
  const GradeSelectionHint({
    super.key,
    required this.text,
    required this.color,
    required this.onComplete,
  });

  final String text;
  final Color color;
  final VoidCallback onComplete;

  @override
  State<GradeSelectionHint> createState() => _GradeSelectionHintState();
}

class _GradeSelectionHintState extends State<GradeSelectionHint> {
  static const _blinkCount = 5;
  static const _onDuration = Duration(milliseconds: 380);
  static const _offDuration = Duration(milliseconds: 320);

  var _visible = true;
  var _blinksDone = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _runBlinkCycle();
  }

  void _runBlinkCycle() {
    _timer?.cancel();
    if (_blinksDone >= _blinkCount) {
      widget.onComplete();
      return;
    }
    setState(() => _visible = true);
    _timer = Timer(_onDuration, () {
      if (!mounted) return;
      setState(() => _visible = false);
      _timer = Timer(_offDuration, () {
        if (!mounted) return;
        _blinksDone++;
        _runBlinkCycle();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0.2,
      duration: const Duration(milliseconds: 120),
      child: Text(
        widget.text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: widget.color.withValues(alpha: 0.92),
          fontSize: scaledFont(context, 11),
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          height: 1.2,
        ),
      ),
    );
  }
}
