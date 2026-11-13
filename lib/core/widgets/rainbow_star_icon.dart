import 'package:flutter/material.dart';

/// 만능별 — 빨·노·초·파·보라 무지개 별.
class RainbowStarIcon extends StatelessWidget {
  const RainbowStarIcon({
    super.key,
    this.size = 22,
  });

  final double size;

  /// 빨강 · 노랑 · 초록 · 파랑 · 보라
  static const rainbowColors = <Color>[
    Color(0xFFEF4444),
    Color(0xFFFBBF24),
    Color(0xFF22C55E),
    Color(0xFF3B82F6),
    Color(0xFFA855F7),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) {
          return SweepGradient(
            center: Alignment.center,
            startAngle: -1.0,
            colors: [
              ...rainbowColors,
              rainbowColors.first,
            ],
          ).createShader(bounds);
        },
        child: Icon(
          Icons.star_rounded,
          size: size,
          color: Colors.white,
        ),
      ),
    );
  }
}
