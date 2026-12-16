/// WebP가 아직 없는 그림 칸의 차분한 안내 카드 (UX v2).
///
/// 예전 중립 장면(물건·스티커를 여기저기 흩뿌린 CustomPaint)을 대신한다.
/// 옅은 단색 바탕 + 가운데 큰 아이콘 하나만 그려서 어지럽지 않다. 글자·정답 단서는 넣지 않는다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';

/// 장면 → 대표 아이콘(이모지) 하나.
String elemSocSceneEmoji(ElemSocScene scene) => switch (scene) {
      ElemSocScene.town => '🏘️',
      ElemSocScene.townMap => '🗺️',
      ElemSocScene.compass => '🧭',
      ElemSocScene.mountain => '⛰️',
      ElemSocScene.plain => '🌾',
      ElemSocScene.coast => '🌊',
      ElemSocScene.oldVillage => '🏡',
      ElemSocScene.heritage => '🏯',
      ElemSocScene.transport => '🚆',
      ElemSocScene.communication => '📮',
      ElemSocScene.festival => '🎎',
      ElemSocScene.oldTools => '🏺',
      ElemSocScene.family => '👪',
      ElemSocScene.home => '🏠',
      ElemSocScene.symbolMap => '🗺️',
      ElemSocScene.contour => '⛰️',
      ElemSocScene.museum => '🏛️',
      ElemSocScene.publicOffice => '🏢',
      ElemSocScene.meeting => '🗳️',
      ElemSocScene.farmVillage => '🌾',
      ElemSocScene.fishVillage => '⛵',
      ElemSocScene.city => '🏙️',
      ElemSocScene.factory => '🏭',
      ElemSocScene.market => '🛒',
      ElemSocScene.bank => '🏦',
      ElemSocScene.society => '🤝',
      ElemSocScene.digital => '💻',
      ElemSocScene.koreaMap => '🗺️',
      ElemSocScene.worldMap => '🌏',
      ElemSocScene.globe => '🌐',
      ElemSocScene.dolmen => '🪨',
      ElemSocScene.palace => '🏯',
      ElemSocScene.printing => '📜',
      ElemSocScene.astronomy => '🔭',
      ElemSocScene.crowd => '👥',
      ElemSocScene.assembly => '🏛️',
      ElemSocScene.court => '⚖️',
      ElemSocScene.desert => '🏜️',
      ElemSocScene.polar => '🧊',
      ElemSocScene.energy => '☀️',
    };

class ElemSocCalmArt extends StatelessWidget {
  const ElemSocCalmArt({super.key, required this.scene, this.accent = 0xFF5B7DB1, this.radius = 20});

  final ElemSocScene scene;
  final int accent;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final base = Color(accent);
    final top = Color.lerp(base, Colors.white, 0.9)!;
    final bottom = Color.lerp(base, Colors.white, 0.78)!;
    return LayoutBuilder(
      builder: (context, c) {
        final side = (c.biggest.shortestSide.isFinite ? c.biggest.shortestSide : 160.0) * 0.46;
        return Container(
          key: ValueKey('elem-soc-calm-art-${scene.name}'),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, bottom]),
          ),
          alignment: Alignment.center,
          child: Container(
            width: side,
            height: side,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              shape: BoxShape.circle,
            ),
            child: Text(
              elemSocSceneEmoji(scene),
              textScaler: TextScaler.noScaling,
              style: TextStyle(fontSize: side * 0.5, height: 1),
            ),
          ),
        );
      },
    );
  }
}
