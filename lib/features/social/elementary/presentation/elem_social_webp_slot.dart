// 초등 사회 WebP 이미지 슬롯: 준비된 WebP가 있으면 그것을, 없으면 중립 CustomPaint 폴백을 보여 줘요.
//
// 사용 예:
//   ElemSocialWebpOr(slotId: p.art.slotId, fallback: ElemSocialArtView(art: p.art))

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_webp_slots.dart';

/// 슬롯 id → 경로를 찾는 함수.
typedef ElemSocialWebpResolver = String? Function(String slotId);

String? elemSocialWebpDefault(String slotId) => elemSocialWebpFor(slotId);

class ElemSocialWebpOr extends StatelessWidget {
  const ElemSocialWebpOr({
    super.key,
    required this.slotId,
    required this.fallback,
    this.overlay,
    this.resolver = elemSocialWebpDefault,
    this.radius = 20,
  });

  final String slotId;
  final Widget fallback;

  /// WebP 위에 얹을 위젯(예: 개념 그림 스티커). 문제 그림에는 넘기지 않아요.
  final Widget? overlay;
  final ElemSocialWebpResolver resolver;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final path = resolver(slotId);
    if (path == null) return fallback;
    return ClipRRect(
      key: ValueKey('elem-soc-webp-$slotId'),
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            path,
            fit: BoxFit.cover,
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
