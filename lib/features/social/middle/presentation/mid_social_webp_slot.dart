// 중등 사회 WebP 이미지 슬롯: 준비된 WebP가 있으면 그것을, 없으면 중립 CustomPaint 폴백을 보여 줘요.
//
// 사용 예:
//   MidSocialWebpOr(slotId: p.art.slotId, fallback: MidSocialArtView(art: p.art))

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_webp_slots.dart';

/// 슬롯 id → 경로를 찾는 함수.
typedef MidSocialWebpResolver = String? Function(String slotId);

String? midSocialWebpDefault(String slotId) => midSocialWebpFor(slotId);

class MidSocialWebpOr extends StatelessWidget {
  const MidSocialWebpOr({
    super.key,
    required this.slotId,
    required this.fallback,
    this.overlay,
    this.resolver = midSocialWebpDefault,
    this.radius = 20,
    this.fit = BoxFit.contain,
  });

  final String slotId;
  final Widget fallback;

  /// WebP 위에 얹을 위젯(예: 개념 그림 스티커). 문제 그림에는 넘기지 않아요.
  final Widget? overlay;
  final MidSocialWebpResolver resolver;
  final double radius;

  /// 지도처럼 상자 비율을 그림과 맞춘 곳은 [BoxFit.fill]로 좌표를 정확히 맞춰요.
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final path = resolver(slotId);
    if (path == null) return fallback;
    return ClipRRect(
      key: ValueKey('mid-soc-webp-$slotId'),
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFFF7F4EC)),
          Image.asset(
            path,
            // 글자가 든 개념 그림이 잘리지 않도록 전체를 보여 줘요(남는 곳은 종이색).
            fit: fit,
            gaplessPlayback: true,
            // 파일이 아직 없거나 깨졌으면 폴백 그림으로 돌아가요.
            errorBuilder: (_, _, _) => fallback,
          ),
          ?overlay,
        ],
      ),
    );
  }
}
