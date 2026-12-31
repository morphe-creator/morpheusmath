// 초등 과학 WebP 이미지 슬롯: 준비된 WebP가 있으면 그것을, 없으면 기존 그림(fallback)을 보여 줘요.
//
// 사용 예(연습 화면의 문제 그림):
//   ElemSciWebpOr(slotId: p.id, fallback: ElemSciArtView(art: p.art!, mark: mark))
// 채점 표시(mark)는 기존 ElemSciArtView가 그리므로, WebP가 보일 때도 [overlay]로 같은 표시를 얹을 수 있어요.

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g1_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g2_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g3_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g4_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g5_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g6_webp_slots.dart';

/// 슬롯 id → 경로를 찾는 함수. 학년별 맵을 차례로 이어 붙여요(초2 밀기·당기기, 초3·초4·초5·초6 연결됨).
typedef ElemSciWebpResolver = String? Function(String slotId);

String? elemSciWebpFor(String slotId) =>
    elemSciG1WebpFor(slotId) ?? elemSciG2WebpFor(slotId) ??
    elemSciG3WebpFor(slotId) ?? elemSciG4WebpFor(slotId) ?? elemSciG5WebpFor(slotId) ?? elemSciG6WebpFor(slotId);

/// Return a target only when the reviewed artwork path still matches the slot.
({String asset, String name, Rect target})? elemSciHiddenObjectFor(String slotId) {
  final item = kElemSciG1HiddenObjects[slotId] ?? kElemSciG3HiddenObjects[slotId];
  return item != null && elemSciWebpFor(slotId) == item.asset ? item : null;
}

class ElemSciWebpOr extends StatelessWidget {
  const ElemSciWebpOr({
    super.key,
    required this.slotId,
    required this.fallback,
    this.overlay,
    this.resolver = elemSciWebpFor,
    this.radius = 22,
    this.fit = BoxFit.cover,
    this.blurBackground = true,
  });

  final String slotId;
  final Widget fallback;

  /// WebP 위에 얹을 위젯(예: 채점 뒤 표시). 채점 전에는 넘기지 않아요.
  final Widget? overlay;
  final ElemSciWebpResolver resolver;
  final double radius;

  /// [BoxFit.contain]이면 그림 전체가 잘리지 않게 보여 주고, 남는 칸은 같은 그림을
  /// 흐리게 깔아 채워요(세로로 긴 칸에서 좌우 비교 장면이 잘리지 않도록).
  final BoxFit fit;
  final bool blurBackground;

  @override
  Widget build(BuildContext context) {
    final path = resolver(slotId);
    if (path == null) return fallback;
    return ClipRRect(
      key: ValueKey('elem-sci-webp-$slotId'),
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (fit == BoxFit.contain && blurBackground) ...[
            const ColoredBox(color: Color(0xFFFFF8EC)),
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Opacity(
                opacity: 0.55,
                child: Image.asset(path, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, _, _) => const SizedBox.shrink()),
              ),
            ),
          ] else
            const ColoredBox(color: Color(0xFFFFF8EC)),
          Image.asset(
            path,
            key: ValueKey('elem-sci-webp-img-$slotId'),
            fit: fit,
            gaplessPlayback: true,
            // 파일이 아직 없거나 깨졌으면 기존 그림으로 돌아가요.
            errorBuilder: (_, _, _) => fallback,
          ),
          ?overlay,
        ],
      ),
    );
  }
}
