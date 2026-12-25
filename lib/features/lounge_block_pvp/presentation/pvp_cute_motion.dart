/// 블록게임(땅따먹기) 진입·방 만들기 흐름의 아기자기한 모션 모음.
///
/// - [PvpPressBounce]: 버튼을 누르면 살짝 눌리고(squash), 떼면 탄성 있게 돌아온다(spring-back).
/// - [PvpPopIn]: 카드·패널·옵션 묶음이 나타날 때 한 번만 재생되는 가벼운 등장(fade + pop + slide).
/// - [PvpStepSwitcher]: 로비 안의 단계(같이하기 → 1:1 → 방 만들기 → 대기방)를 바꿀 때
///   이전 화면을 바로 치우고 새 화면만 등장시켜, 같은 Key가 겹치지 않게 한다.
/// - [pvpCuteRoute] / [pvpCutePage]: 화면 전환(fade + 경쾌한 scale/slide).
///
/// 모두 일회성·상태 기반 애니메이션이라 반복(repeat) 컨트롤러가 없고,
/// 위젯 테스트의 pumpAndSettle이 멈추지 않는다. 조작은 애니메이션을 기다리지 않고 바로 처리된다.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 등장·전환 기본 길이.
const Duration kPvpMotionDuration = Duration(milliseconds: 300);

/// 버튼을 누르고 뗄 때 쫀득한 탄성 스케일.
///
/// 자식의 제스처를 가로채지 않도록 [Listener]로 포인터만 지켜본다.
class PvpPressBounce extends StatefulWidget {
  const PvpPressBounce({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.93,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<PvpPressBounce> createState() => _PvpPressBounceState();
}

class _PvpPressBounceState extends State<PvpPressBounce> {
  bool _down = false;

  void _set(bool v) {
    if (_down == v) return;
    setState(() => _down = v);
  }

  @override
  void didUpdateWidget(covariant PvpPressBounce oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _down) _down = false;
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _down && widget.enabled;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.enabled ? (_) => _set(true) : null,
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: pressed ? widget.pressedScale : 1,
        duration: Duration(milliseconds: pressed ? 90 : 260),
        curve: pressed ? Curves.easeOut : Curves.elasticOut,
        child: widget.child,
      ),
    );
  }
}

/// 화면에 나타날 때 한 번만 재생되는 등장 연출(fade + pop + 살짝 위로 올라오기).
///
/// [delay]를 주면 그만큼 늦게 시작해 여러 개를 순서대로 등장시킬 수 있다.
class PvpPopIn extends StatefulWidget {
  const PvpPopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 280),
    this.slideFrom = const Offset(0, 0.06),
    this.beginScale = 0.9,
    this.curve = Curves.easeOutBack,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// 시작 위치(자식 크기 비율).
  final Offset slideFrom;
  final double beginScale;
  final Curve curve;

  @override
  State<PvpPopIn> createState() => _PvpPopInState();
}

class _PvpPopInState extends State<PvpPopIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.delay + widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(
      widget.delay.inMicroseconds /
          (widget.delay + widget.duration).inMicroseconds,
      1,
      curve: widget.curve,
    ),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Interval(
      widget.delay.inMicroseconds /
          (widget.delay + widget.duration).inMicroseconds,
      1,
      curve: Curves.easeOut,
    ),
  );

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: widget.slideFrom,
          end: Offset.zero,
        ).animate(_t),
        child: ScaleTransition(
          scale: Tween<double>(begin: widget.beginScale, end: 1).animate(_t),
          child: widget.child,
        ),
      ),
    );
  }
}

/// 단계가 바뀔 때 새 화면만 등장시키는 전환.
///
/// [AnimatedSwitcher]와 달리 이전 자식을 겹쳐 두지 않으므로, 이전·다음 단계가
/// 같은 Key(예: 방 설정 패널)를 가져도 충돌하지 않는다.
/// [direction]이 1이면 오른쪽에서, -1이면 왼쪽에서 들어온다.
class PvpStepSwitcher extends StatefulWidget {
  const PvpStepSwitcher({
    super.key,
    required this.stepKey,
    required this.child,
    this.direction = 1,
    this.duration = const Duration(milliseconds: 280),
  });

  final Object stepKey;
  final Widget child;
  final double direction;
  final Duration duration;

  @override
  State<PvpStepSwitcher> createState() => _PvpStepSwitcherState();
}

class _PvpStepSwitcherState extends State<PvpStepSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  late double _direction = widget.direction;

  @override
  void didUpdateWidget(covariant PvpStepSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stepKey != widget.stepKey) {
      _direction = widget.direction;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pop = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
    final fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0.05 * _direction, 0),
          end: Offset.zero,
        ).animate(pop),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.95, end: 1).animate(pop),
          child: widget.child,
        ),
      ),
    );
  }
}

Widget _cuteTransition(Animation<double> animation, Widget child) {
  final pop = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutBack,
    reverseCurve: Curves.easeInCubic,
  );
  final fade = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );
  return FadeTransition(
    opacity: fade,
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.035),
        end: Offset.zero,
      ).animate(pop),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.92, end: 1).animate(pop),
        child: child,
      ),
    ),
  );
}

/// 블록게임 안의 화면 이동(같이하기 로비·혼자하기·호롱이와 대결 등)에 쓰는 경쾌한 전환.
Route<T> pvpCuteRoute<T>({
  required WidgetBuilder builder,
  RouteSettings? settings,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        _cuteTransition(animation, child),
  );
}

/// 4층 로비 → 블록게임 허브(GoRouter) 진입 전환.
CustomTransitionPage<void> pvpCutePage({
  required LocalKey key,
  required Widget child,
  String? name,
}) {
  return CustomTransitionPage<void>(
    key: key,
    name: name,
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        _cuteTransition(animation, child),
    child: child,
  );
}
