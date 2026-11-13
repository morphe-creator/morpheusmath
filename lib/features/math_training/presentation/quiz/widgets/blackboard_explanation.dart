import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 칠판 스타일 다중 페이지 설명 위젯 (사용자 요청).
/// - 슬라이딩 (PageView) + 이전/다음 버튼
/// - 내용이 많으면 페이지 자동 분할 (blackboardPages 리스트)
/// - 칠판 느낌: 어두운 배경 + 흰/노란 분필 텍스트 + 라인
/// - OX 구분 문제(무리수 대소비교, 정의 등)에서 blackboardPages가 있으면 오른쪽 칠판 영역에 표시.
/// - "무리수의 정의, 대소비교 앞에" 해당 설명을 칠판처럼 먼저 보여줌.
class BlackboardExplanation extends StatefulWidget {
  const BlackboardExplanation({
    super.key,
    required this.pages,
    this.title = '칠판 설명',
    this.backgroundColor = const Color(0xFF1B4332), // 어두운 초록 칠판
    this.textColor = Colors.white70,
    this.chalkColor = Colors.white,
    this.lineColor = Colors.white24,
  });

  final List<String> pages;
  final String title;
  final Color backgroundColor;
  final Color textColor;
  final Color chalkColor;
  final Color lineColor;

  @override
  State<BlackboardExplanation> createState() => _BlackboardExplanationState();
}

class _BlackboardExplanationState extends State<BlackboardExplanation> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pageController.addListener(() {
      final page = _pageController.page?.round() ?? 0;
      if (page != _currentPage) {
        setState(() => _currentPage = page);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (page < 0 || page >= widget.pages.length) return;
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 400;
    final pages = widget.pages;

    if (pages.isEmpty) {
      return const SizedBox.shrink();
    }

    // 테블릿에서 2배 스케일 적용 (폰트/아이콘/레이아웃)
    final headerFont = scaledFont(context, compact ? 15.0 : 16.0);
    final pageFont = scaledFont(context, compact ? 13.0 : 14.0);
    final iconSz = scaled(context, compact ? 18.0 : 20.0);
    final contentFont = scaledFont(context, compact ? 15.0 : 16.0);
    final boardHeight = scaled(context, compact ? 180.0 : 210.0);
    final lineSp = scaled(context, compact ? 28.0 : 32.0);

    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        border: Border.all(color: Colors.white24, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.all(scaledSpacing(context, 12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 헤더 (칠판 제목)
          Row(
            children: [
              Icon(Icons.school, color: widget.chalkColor, size: iconSz),
              const SizedBox(width: 6),
              Text(
                widget.title,
                style: TextStyle(
                  color: widget.chalkColor,
                  fontSize: headerFont,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${_currentPage + 1}/${pages.length}',
                style: TextStyle(color: widget.textColor, fontSize: pageFont),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 칠판 라인 배경 + 페이지 내용 (슬라이딩) - 고정 높이로 외부 Column에서 안전
          SizedBox(
            height: boardHeight,
            child: Stack(
              children: [
                // 가로 라인 (칠판 느낌)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ChalkboardLinesPainter(
                      lineColor: widget.lineColor,
                      lineSpacing: lineSp,
                    ),
                  ),
                ),
                PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  itemBuilder: (context, index) {
                    final content = pages[index];
                    final lines = content.split('\n');
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: lines.map((line) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              line,
                              style: TextStyle(
                                color: widget.chalkColor,
                                fontSize: contentFont,
                                height: 1.25,
                                fontFamily: 'monospace', // 분필 느낌
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // 이전 / 다음 버튼 (슬라이딩 제어)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _PageButton(
                label: '이전',
                icon: Icons.arrow_back,
                enabled: _currentPage > 0,
                onPressed: () => _goToPage(_currentPage - 1),
                compact: compact,
                color: widget.chalkColor,
              ),
              _PageButton(
                label: '다음',
                icon: Icons.arrow_forward,
                enabled: _currentPage < pages.length - 1,
                onPressed: () => _goToPage(_currentPage + 1),
                compact: compact,
                color: widget.chalkColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onPressed,
    required this.compact,
    required this.color,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;
  final bool compact;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final btnIconSize = scaled(context, compact ? 14.0 : 16.0);
    final btnFont = scaledFont(context, compact ? 11.0 : 12.0);
    final hPad = scaledSpacing(context, compact ? 8.0 : 12.0);
    final vPad = scaledSpacing(context, compact ? 4.0 : 6.0);
    return ElevatedButton.icon(
      onPressed: enabled ? onPressed : null,
      icon: Icon(icon, size: btnIconSize),
      label: Text(
        label,
        style: TextStyle(fontSize: btnFont),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white10,
        foregroundColor: color,
        disabledForegroundColor: Colors.white24,
        padding: EdgeInsets.symmetric(
          horizontal: hPad,
          vertical: vPad,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: Colors.white24),
        ),
      ),
    );
  }
}

class _ChalkboardLinesPainter extends CustomPainter {
  _ChalkboardLinesPainter({required this.lineColor, required this.lineSpacing});

  final Color lineColor;
  final double lineSpacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    double y = lineSpacing;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      y += lineSpacing;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
