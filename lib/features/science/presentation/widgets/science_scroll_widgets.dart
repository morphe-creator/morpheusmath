import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 세로 스크롤 영역. [resetKey]가 바뀌면(다음 문제·다음 쪽·정답 확인 등) 스크롤이 맨 위로 돌아간다.
///
/// 문제를 넘기면서 이전 문제의 스크롤 위치가 남지 않게 하는 공통 장치다.
class ScienceTopScroll extends StatefulWidget {
  const ScienceTopScroll({
    super.key,
    required this.resetKey,
    required this.builder,
  });

  /// 이 값이 바뀌면 맨 위로 간다.
  final Object? resetKey;

  /// 스크롤 가능한 위젯을 만든다. 넘겨 준 컨트롤러를 그 위젯에 달아야 한다.
  final Widget Function(BuildContext context, ScrollController controller)
      builder;

  @override
  State<ScienceTopScroll> createState() => _ScienceTopScrollState();
}

class _ScienceTopScrollState extends State<ScienceTopScroll> {
  final ScrollController _controller = ScrollController();

  @override
  void didUpdateWidget(covariant ScienceTopScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetKey != widget.resetKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_controller.hasClients) return;
        if (_controller.offset != 0) _controller.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

/// 자식 안의 (가장 바깥) 세로 스크롤에 아래로 더 읽을 내용이 남았는지 알려 준다.
/// 내용이 칸에 다 들어가면 false, 스크롤이 끝에 닿으면 false가 된다.
class ScienceMoreBelowReporter extends StatefulWidget {
  const ScienceMoreBelowReporter({
    super.key,
    required this.onChanged,
    required this.child,
  });

  final ValueChanged<bool> onChanged;
  final Widget child;

  /// 끝까지 거의 다 내려온 것으로 보는 여유(논리 픽셀).
  static const double slack = 2.0;

  @override
  State<ScienceMoreBelowReporter> createState() =>
      _ScienceMoreBelowReporterState();
}

class _ScienceMoreBelowReporterState extends State<ScienceMoreBelowReporter> {
  bool? _last;

  void _report(ScrollMetrics m, int depth) {
    if (depth != 0 || m.axis != Axis.vertical) return;
    final more = m.extentAfter > ScienceMoreBelowReporter.slack;
    if (more == _last) return;
    _last = more;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _last != more) return;
      widget.onChanged(more);
    });
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) {
        _report(n.metrics, n.depth);
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          _report(n.metrics, n.depth);
          return false;
        },
        child: widget.child,
      ),
    );
  }
}

/// 개념 쪽 아래 버튼 줄에 띄우는 안내. 이야기 칸에 아래로 읽을 내용이 더 있을 때만 쓴다.
class ScienceMoreBelowHint extends StatelessWidget {
  const ScienceMoreBelowHint({super.key});

  static const String message = '내용이 더 있으니 아래로 슬라이드 해보세요.';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: scaledSpacing(context, 4)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.keyboard_double_arrow_down,
            size: scaledFont(context, 14),
            color: const Color(0xFFFFF59D),
          ),
          SizedBox(width: scaledSpacing(context, 3)),
          Flexible(
            child: Text(
              message,
              key: const ValueKey('science-more-below-text'),
              textAlign: TextAlign.center,
              maxLines: 3,
              style: TextStyle(
                color: const Color(0xFFFFF59D).withValues(alpha: 0.95),
                fontWeight: FontWeight.w700,
                fontSize: scaledFont(context, 10.5),
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
