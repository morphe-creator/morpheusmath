import 'package:flutter/material.dart';

/// 개념 정리 등 세로 스크롤 영역에서, 아래에 더 내용이 있을 때
/// 하단 중앙에 짧은 아래 화살표를 반짝여 "더 있음"을 알린다.
class TheoryScrollMoreHint extends StatefulWidget {
  const TheoryScrollMoreHint({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.arrowSize = 22,
  });

  /// [SingleChildScrollView] 안에 들어갈 본문 (보통 [Column]).
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double arrowSize;

  @override
  State<TheoryScrollMoreHint> createState() => _TheoryScrollMoreHintState();
}

class _TheoryScrollMoreHintState extends State<TheoryScrollMoreHint>
    with SingleTickerProviderStateMixin {
  final ScrollController _controller = ScrollController();
  late final AnimationController _blink;
  late final Animation<double> _opacity;
  bool _showMore = false;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.25, end: 0.95).animate(
      CurvedAnimation(parent: _blink, curve: Curves.easeInOut),
    );
    _controller.addListener(_updateMore);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateMore());
  }

  @override
  void didUpdateWidget(covariant TheoryScrollMoreHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateMore());
  }

  void _updateMore() {
    if (!mounted) return;
    if (!_controller.hasClients) {
      if (_showMore) setState(() => _showMore = false);
      return;
    }
    final pos = _controller.position;
    // 스크롤 여유가 있을 때만 표시 (끝에서 약간 남았을 때도 유지)
    final canScroll = pos.maxScrollExtent > 6;
    final notAtBottom = pos.pixels < pos.maxScrollExtent - 10;
    final next = canScroll && notAtBottom;
    if (next != _showMore) {
      setState(() => _showMore = next);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_updateMore);
    _controller.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 레이아웃 확정 후 overflow 재계산
        WidgetsBinding.instance.addPostFrameCallback((_) => _updateMore());
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: [
            // 부모(Expanded/PageView) 높이에 맞춰 스크롤 영역 확정
            Positioned.fill(
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  _updateMore();
                  return false;
                },
                child: SingleChildScrollView(
                  controller: _controller,
                  padding: widget.padding,
                  physics: const ClampingScrollPhysics(),
                  child: widget.child,
                ),
              ),
            ),
            if (_showMore)
              Positioned(
                left: 0,
                right: 0,
                bottom: 6,
                child: IgnorePointer(
                  child: FadeTransition(
                    opacity: _opacity,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: const Color(0xFFFFE082),
                          size: widget.arrowSize,
                          shadows: const [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
