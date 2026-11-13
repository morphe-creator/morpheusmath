import 'package:flutter/material.dart';

/// 정답이 공개될 때 선택지 옆에서 커지는 원형 표시.
class KoreanAnswerCircleMark extends StatelessWidget {
  const KoreanAnswerCircleMark({super.key});

  static const _color = Color(0xFFD33F49);

  @override
  Widget build(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    final diameter = (shortestSide * 0.075).clamp(26.0, 48.0);
    final strokeWidth = (diameter * 0.1).clamp(2.5, 4.0);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.35, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.elasticOut,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _color, width: strokeWidth),
        ),
      ),
    );
  }
}
