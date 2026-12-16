/// 눌림·정답·오답·등장 효과를 한곳에 모은 가벼운 공용 위젯.
/// 모두 120~300ms 안팎의 한 번짜리 연출이고, 반복 애니메이션은 없다.
/// 기기 설정에서 「동작 줄이기」(MediaQuery.disableAnimations)를 켜면 효과 없이 바로 그린다.
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 동작 줄이기 설정이 켜져 있으면 true.
bool fxReduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// 누르는 동안 살짝 작아졌다가 떼면 돌아온다.
/// 제스처 경쟁에 끼지 않도록 Listener(포인터 원신호)만 쓰므로, 안쪽 버튼의 onTap은 그대로 동작한다.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.scale = 0.95, this.enabled = true});
  final Widget child;
  final double scale;
  final bool enabled;
  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = fxReduced(context);
    return Listener(
      onPointerDown: widget.enabled ? (_) => _set(true) : null,
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && !reduced ? widget.scale : 1,
        duration: Duration(milliseconds: reduced ? 0 : (_down ? 90 : 160)),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// [trigger]가 바뀔 때마다 한 번 실행하는 연출의 바탕.
abstract class _TriggerFx extends StatefulWidget {
  const _TriggerFx({super.key, required this.child, required this.trigger, required this.duration});
  final Widget child;
  final Object? trigger;
  final Duration duration;
}

abstract class _TriggerFxState<T extends _TriggerFx> extends State<T> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: widget.duration, value: 1);
  bool _started = false;

  /// 처음 나타날 때도 [trigger]가 있으면 한 번 실행한다(새로 뜬 오답·정답 카드).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (widget.trigger != null && !fxReduced(context)) c.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(T old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && widget.trigger != null && !fxReduced(context)) c.forward(from: 0);
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }
}

/// 오답일 때 좌우로 짧게 흔든다(약 300ms, 최대 6px). 자리(레이아웃)는 바뀌지 않는다.
class ShakeFx extends _TriggerFx {
  const ShakeFx({super.key, required super.child, required super.trigger}) : super(duration: const Duration(milliseconds: 300));
  @override
  State<ShakeFx> createState() => _ShakeFxState();
}

class _ShakeFxState extends _TriggerFxState<ShakeFx> {
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    child: widget.child,
    builder: (context, child) {
      final t = c.value;
      final dx = t >= 1 ? 0.0 : math.sin(t * math.pi * 5) * 6 * (1 - t);
      return Transform.translate(offset: Offset(dx, 0), child: child);
    },
  );
}

/// 정답일 때 한 번 톡 커졌다가 돌아온다(약 260ms, 최대 6%).
class PulseFx extends _TriggerFx {
  const PulseFx({super.key, required super.child, required super.trigger}) : super(duration: const Duration(milliseconds: 260));
  @override
  State<PulseFx> createState() => _PulseFxState();
}

class _PulseFxState extends _TriggerFxState<PulseFx> {
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    child: widget.child,
    builder: (context, child) => Transform.scale(scale: 1 + 0.06 * math.sin(c.value * math.pi), child: child),
  );
}

/// 처음 그려질 때 아래에서 살짝 올라오며 나타난다(약 220ms). 힌트·피드백·새 말풍선용.
/// 같은 위치에서 다른 내용으로 다시 띄우려면 바깥에서 key를 바꾼다.
class RevealFx extends StatelessWidget {
  const RevealFx({super.key, required this.child, this.dy = 10, this.duration = const Duration(milliseconds: 220)});
  final Widget child;
  final double dy;
  final Duration duration;
  @override
  Widget build(BuildContext context) {
    if (fxReduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * dy), child: child),
      ),
    );
  }
}

/// 0에서 [value]까지 숫자를 세며 올라간다(약 300ms). 보상 수·점수용.
class CountUp extends StatelessWidget {
  const CountUp({super.key, required this.value, required this.builder, this.duration = const Duration(milliseconds: 300)});
  final int value;
  final Widget Function(BuildContext context, int shown) builder;
  final Duration duration;
  @override
  Widget build(BuildContext context) {
    if (fxReduced(context) || value <= 0) return builder(context, value);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, v, _) => builder(context, v.round()),
    );
  }
}
