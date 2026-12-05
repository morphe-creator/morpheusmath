/// 눌림 피드백: 누르는 동안 살짝(0.96배) 작아졌다 돌아온다. 짧고(90ms) 가벼우며,
/// 시스템 「애니메이션 줄이기」(disableAnimations)나 [ElemPageMotion.enabled] 가 꺼져 있으면 움직이지 않는다.
/// 포인터를 가로채지 않아(Listener) 안의 버튼 동작은 그대로다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

class ElemTapScale extends StatefulWidget {
  const ElemTapScale({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
  });

  final Widget child;
  final double pressedScale;

  /// 눌림 애니메이션 길이.
  static const Duration duration = Duration(milliseconds: 90);

  @override
  State<ElemTapScale> createState() => _ElemTapScaleState();
}

class _ElemTapScaleState extends State<ElemTapScale> {
  var _down = false;

  void _set(bool v) {
    if (_down == v || !mounted) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final off = ElemPageMotion.off(context);
    return Listener(
      onPointerDown: off ? null : (_) => _set(true),
      onPointerUp: off ? null : (_) => _set(false),
      onPointerCancel: off ? null : (_) => _set(false),
      child: AnimatedScale(
        key: const ValueKey('elem-tap-scale'),
        scale: (_down && !off) ? widget.pressedScale : 1.0,
        duration: off ? Duration.zero : ElemTapScale.duration,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
