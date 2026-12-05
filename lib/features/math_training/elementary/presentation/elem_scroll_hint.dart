/// 스크롤 영역 아래에 내용이 더 있으면, 작은 아래 삼각형(▼)을 반짝여 알려 준다.
///
/// 끝까지 내리면 사라지고, 다시 올리면 나타난다. 한 화면에 다 들어오면 보이지 않는다.
/// 글자 크기나 대화가 늘어나 높이가 바뀌면 다시 판정한다.
///
/// 위젯 테스트에서는 반복 애니메이션을 켜지 않아 [WidgetTester.pumpAndSettle]이
/// 멈추지 않는다. 삼각형은 손가락 터치를 받지 않는다(그 아래 보기 · 단추가 그대로 눌린다).
/// 화면 읽기(접근성)에서는 「아래에 내용이 더 있어요」 단추로 남아, 누르면 한 화면 정도 아래로 내린다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

const _hintKey = ValueKey<String>('elem-scroll-hint');
const _threshold = 8.0;

/// 스크롤 가능한 자식을 감싸 아래쪽 여분을 알려 주는 장식 위젯.
class ElemScrollHint extends StatefulWidget {
  const ElemScrollHint({super.key, required this.child});

  final Widget child;

  /// 위젯 테스트에서 펄스를 강제로 켤 때 쓴다. 기본은 꺼져 있어 기존 화면 테스트의
  /// [WidgetTester.pumpAndSettle]을 막지 않는다.
  static bool pulseInTests = false;

  @override
  State<ElemScrollHint> createState() => _ElemScrollHintState();
}

class _ElemScrollHintState extends State<ElemScrollHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  ScrollPosition? _position;
  var _hasMore = false;
  var _queued = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(covariant ElemScrollHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  bool get _inWidgetTest {
    var test = false;
    assert(() {
      test = WidgetsBinding.instance.runtimeType.toString().contains(
        'TestWidgetsFlutterBinding',
      );
      return true;
    }());
    return test;
  }

  bool get _pulseAllowed => !_inWidgetTest || ElemScrollHint.pulseInTests;

  void _sync() {
    if (!mounted) return;
    final metrics = _position;
    if (metrics != null && metrics.hasContentDimensions) {
      _apply(metrics);
      return;
    }
    final pos = Scrollable.maybeOf(context)?.position;
    if (pos != null && pos.hasContentDimensions) {
      _position = pos;
      _apply(pos);
    }
  }

  void _apply(ScrollMetrics metrics) {
    if (metrics.axis != Axis.vertical) return;
    final more =
        metrics.maxScrollExtent > _threshold &&
        metrics.extentAfter > _threshold;
    if (more == _hasMore) return;
    _hasMore = more;
    _scheduleSetState();
  }

  void _scheduleSetState() {
    if (_queued) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!mounted) return;
      _tunePulse();
      setState(() {});
    });
  }

  void _tunePulse() {
    if (!_pulseAllowed) {
      if (_pulse.isAnimating) _pulse.stop();
      return;
    }
    if (_hasMore) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else if (_pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  bool _onNotification(Notification n) {
    final ScrollMetrics? metrics = switch (n) {
      ScrollMetricsNotification(:final metrics) => metrics,
      ScrollNotification(:final metrics) => metrics,
      _ => null,
    };
    if (metrics == null || metrics.axis != Axis.vertical) return false;
    if (metrics is ScrollPosition) _position = metrics;
    _apply(metrics);
    return false;
  }

  void _scrollABit() {
    final pos = _position ?? Scrollable.maybeOf(context)?.position;
    if (pos == null || !pos.hasPixels) return;
    final jump = pos.viewportDimension * 0.65;
    final target = (pos.pixels + jump).clamp(0.0, pos.maxScrollExtent);
    pos.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> opacity = _pulseAllowed
        ? Tween<double>(
            begin: 0.4,
            end: 1,
          ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut))
        : const AlwaysStoppedAnimation<double>(0.85);
    return NotificationListener<Notification>(
      onNotification: _onNotification,
      child: Stack(
        children: [
          widget.child,
          if (_hasMore)
            // 오른쪽 아래 구석: 왼쪽부터 쓰는 보기 · 본문 글자와 덜 겹치게(가운데 → 오른쪽, u4).
            Positioned(
              left: 0,
              right: 8,
              bottom: 2,
              child: Align(
                alignment: Alignment.bottomRight,
                child: _HintChevron(opacity: opacity, onTap: _scrollABit),
              ),
            ),
        ],
      ),
    );
  }
}

class _HintChevron extends StatelessWidget {
  const _HintChevron({required this.opacity, required this.onTap});

  final Animation<double> opacity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: opacity,
      // 가로 폰에서 ▼가 맨 아래 보기 한가운데에 겹쳐 그 보기를 누를 수 없던 것을 막는다:
      // 그림만 보여 주고 터치는 아래로 흘려보낸다(IgnorePointer). 접근성 동작은 Semantics 에 남긴다.
      child: Semantics(
        button: true,
        label: '아래에 내용이 더 있어요',
        onTap: onTap,
        child: IgnorePointer(
          child: Material(
            key: _hintKey,
            color: EyChrome.paper.withValues(alpha: 0.9),
            elevation: 1,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(12),
            child: const SizedBox(
              width: 28,
              height: 20,
              child: Icon(Icons.arrow_drop_down, size: 22, color: EyChrome.ink),
            ),
          ),
        ),
      ),
    );
  }
}
