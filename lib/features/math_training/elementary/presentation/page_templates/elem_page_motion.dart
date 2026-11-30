/// 개념 페이지 공통 애니메이션: 페이지 전환, 나타나기, 채팅 메시지(입력 중 점 → 말풍선).
///
/// 모두 AnimationController 하나로만 움직여서(반복·타이머 없음) 테스트의 pumpAndSettle 이 끝난다.
/// 접근성에서 「애니메이션 줄이기」를 켜면 바로 완성된 모습으로 보인다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 움직임 설정 한 곳.
abstract final class ElemPageMotion {
  /// false 로 두면 모든 템플릿 애니메이션이 꺼진다.
  static bool enabled = true;

  /// 페이지가 새로 들어올 때의 시간.
  static const Duration pageIn = Duration(milliseconds: 320);

  /// 호롱 메시지: 입력 중 점이 보이는 시간.
  static const Duration typing = Duration(milliseconds: 520);

  /// 학생 메시지: 입력 중 점이 보이는 시간.
  static const Duration studentTyping = Duration(milliseconds: 320);

  /// 말풍선이 미끄러져 나타나는 시간.
  static const Duration reveal = Duration(milliseconds: 300);

  /// 말풍선 뒤에 입력칸 같은 것이 나타나는 간격.
  static const Duration afterMessage = Duration(milliseconds: 80);

  static bool off(BuildContext context) => !enabled || MediaQuery.maybeDisableAnimationsOf(context) == true;
}

/// 새 페이지가 옆에서 밀려 들어오며 나타난다. 키(ValueKey)를 바꾸면 다시 재생된다.
class ElemPageTransition extends StatefulWidget {
  const ElemPageTransition({super.key, required this.child, this.forward = true});

  final Widget child;

  /// true 면 오른쪽에서, false 면 왼쪽에서 들어온다.
  final bool forward;

  @override
  State<ElemPageTransition> createState() => _ElemPageTransitionState();
}

class _ElemPageTransitionState extends State<ElemPageTransition> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: ElemPageMotion.pageIn);
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ElemPageMotion.off(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(begin: Offset(widget.forward ? 0.06 : -0.06, 0), end: Offset.zero).animate(curve),
        child: widget.child,
      ),
    );
  }
}

/// 부드럽게 나타나기(투명 → 불투명 + 살짝 미끄러짐). [delay] 만큼 기다렸다 시작한다.
class ElemAppear extends StatefulWidget {
  const ElemAppear({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = ElemPageMotion.reveal,
    this.offset = const Offset(0, 0.08),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;

  @override
  State<ElemAppear> createState() => _ElemAppearState();
}

class _ElemAppearState extends State<ElemAppear> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.delay + widget.duration,
  );
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ElemPageMotion.off(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = (widget.delay + widget.duration).inMilliseconds;
    final start = total == 0 ? 0.0 : widget.delay.inMilliseconds / total;
    final curve = CurvedAnimation(
      parent: _c,
      curve: Interval(start.clamp(0.0, 1.0), 1, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(begin: widget.offset, end: Offset.zero).animate(curve),
        child: widget.child,
      ),
    );
  }
}

/// 채팅처럼 도착하는 메시지: 잠깐 「입력 중 …」 점이 보인 뒤 말풍선이 미끄러져 나타난다.
///
/// 호롱은 왼쪽에서, 학생은 오른쪽에서 들어온다. 말풍선은 처음부터 자리를 잡고 있어서
/// (투명 상태) 화면이 출렁이지 않는다. 나타나는 순간 [ElemSfxEvent.messageAppear] 를 부른다.
class ElemChatMessage extends StatefulWidget {
  const ElemChatMessage({
    super.key,
    required this.child,
    this.student = false,
    this.delay = Duration.zero,
    this.typing,
    this.playSound = true,
  });

  final Widget child;
  final bool student;
  final Duration delay;

  /// 입력 중 점이 보이는 시간. 비우면 호롱/학생 기본값.
  final Duration? typing;
  final bool playSound;

  /// 이 메시지가 완전히 나타날 때까지의 시간(뒤따르는 요소의 [ElemAppear.delay] 계산용).
  static Duration totalFor({bool student = false, Duration delay = Duration.zero, Duration? typing}) =>
      delay + (typing ?? (student ? ElemPageMotion.studentTyping : ElemPageMotion.typing)) + ElemPageMotion.reveal;

  @override
  State<ElemChatMessage> createState() => _ElemChatMessageState();
}

class _ElemChatMessageState extends State<ElemChatMessage> with SingleTickerProviderStateMixin {
  late final Duration _typing = widget.typing ?? (widget.student ? ElemPageMotion.studentTyping : ElemPageMotion.typing);
  late final int _typeStartMs = widget.delay.inMilliseconds;
  late final int _revealStartMs = widget.delay.inMilliseconds + _typing.inMilliseconds;
  late final int _totalMs = _revealStartMs + ElemPageMotion.reveal.inMilliseconds;
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: _totalMs));
  var _started = false;
  var _sounded = false;

  void _sound() {
    if (_sounded) return;
    _sounded = true;
    if (widget.playSound) ElemPageSfx.play(ElemSfxEvent.messageAppear);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ElemPageMotion.off(context)) {
      _c.value = 1;
      _sound();
    } else {
      _c.addListener(() {
        if (_c.value * _totalMs >= _revealStartMs) _sound();
      });
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final student = widget.student;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final ms = _c.value * _totalMs;
        final reveal = Curves.easeOutCubic.transform(((ms - _revealStartMs) / ElemPageMotion.reveal.inMilliseconds).clamp(0.0, 1.0));
        final typingOn = ms >= _typeStartMs && ms < _revealStartMs;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Opacity(
              opacity: reveal,
              child: Transform.translate(
                offset: Offset((student ? 1 : -1) * 22 * (1 - reveal), 10 * (1 - reveal)),
                child: child,
              ),
            ),
            if (typingOn)
              Positioned(
                left: student ? null : 52,
                right: student ? 52 : null,
                bottom: 2,
                child: ElemTypingDots(key: const ValueKey('elem-typing-dots'), student: student, phase: ms),
              ),
          ],
        );
      },
    );
  }
}

/// 입력 중 점 세 개. [phase] 는 지나간 시간(ms)이라 따로 반복 타이머가 필요 없다.
class ElemTypingDots extends StatelessWidget {
  const ElemTypingDots({super.key, required this.student, required this.phase});

  final bool student;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final color = student ? EyChrome.studentName : EyChrome.teacherName;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: student ? EyChrome.studentBubble : EyChrome.teacherBubble,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 5),
              child: Transform.translate(
                offset: Offset(0, -3 * math.max(0, math.sin(phase / 110 - i * 0.9))),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.75), shape: BoxShape.circle),
                ),
              ),
            ),
        ],
      ),
    );
  }
}