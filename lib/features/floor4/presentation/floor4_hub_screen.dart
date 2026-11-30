import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_nameplate.dart';

/// 4층 열린 휴게홀. 복도가 아니라 한 장면의 세 가구가 입구다.
/// 세로 화면에서도 소파·탁자·선반이 보이도록 그림을 잘라 내지 않는다.
class Floor4HubScreen extends StatelessWidget {
  const Floor4HubScreen({super.key});

  static const imageSize = Size(1280, 720);
  static const backgroundAsset = 'assets/image/intro/lobby_floor4_v1.webp';

  @override
  Widget build(BuildContext context) {
    final content = contentSizeOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF2A2118),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            left: 0,
            top: 0,
            child: LobbyStarClaim(roomId: LobbyStarRooms.floor4Lobby),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final painted = containDestinationRect(
                viewport: constraints.biggest,
                imageSize: Floor4HubScreen.imageSize,
              );
              return Stack(
                children: [
                  Positioned.fromRect(
                    rect: painted,
                    child: const Image(
                      image: AssetImage(Floor4HubScreen.backgroundAsset),
                      fit: BoxFit.fill,
                    ),
                  ),
                  for (final spot in _floor4Spots)
                    _Floor4SpotHotspot(
                      painted: painted,
                      spot: spot,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        context.push(spot.route);
                      },
                    ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: LobbyFloorTravel(
                      current: LobbyPlaceId.floor4,
                      onTravel: (place) => navigateLobbyPlace(context, place),
                    ),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  left: content.width * 0.012,
                  top: content.height * 0.012,
                ),
                child: const SchoolNameplate(label: '4층'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Floor4Spot {
  const _Floor4Spot({
    required this.label,
    required this.route,
    required this.hit,
    required this.plaque,
    required this.tapKey,
    this.plaqueFontSize = 13,
  });

  final String label;
  final String route;
  final Rect hit;
  final Rect plaque;
  final ValueKey<String> tapKey;
  final double plaqueFontSize;
}

/// 좌표는 1280×720 원화 기준. 그림의 빈 이름판 위에 글자만 올린다.
const _floor4Spots = [
  _Floor4Spot(
    label: '휴게실',
    route: AppRoutes.lounge,
    hit: Rect.fromLTRB(0.02, 0.36, 0.33, 0.88),
    plaque: Rect.fromLTRB(0.168, 0.200, 0.280, 0.278),
    tapKey: ValueKey('floor4-lounge-open'),
  ),
  _Floor4Spot(
    label: 'IQ측정실',
    route: AppRoutes.iqLab,
    hit: Rect.fromLTRB(0.38, 0.46, 0.655, 0.90),
    plaque: Rect.fromLTRB(0.484, 0.633, 0.545, 0.681),
    tapKey: ValueKey('floor4-iq-open'),
    plaqueFontSize: 9,
  ),
  _Floor4Spot(
    label: '기억보관소',
    route: AppRoutes.memoryArchive,
    hit: Rect.fromLTRB(0.70, 0.30, 0.925, 0.82),
    plaque: Rect.fromLTRB(0.735, 0.200, 0.847, 0.278),
    tapKey: ValueKey('floor4-archive-open'),
  ),
];

class _Floor4SpotHotspot extends StatelessWidget {
  const _Floor4SpotHotspot({
    required this.painted,
    required this.spot,
    required this.onTap,
  });

  final Rect painted;
  final _Floor4Spot spot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hit = _map(painted, spot.hit);
    final plaque = _map(painted, spot.plaque);
    return Stack(
      children: [
        Positioned.fromRect(
          rect: plaque,
          child: IgnorePointer(
            child: _Floor4PlaqueText(
              label: spot.label,
              fontSize: spot.plaqueFontSize,
            ),
          ),
        ),
        Positioned.fromRect(
          rect: hit,
          child: HubTapObject(
            haptic: HubHapticKind.selection,
            onTap: onTap,
            child: Semantics(
              button: true,
              label: spot.label,
              child: SizedBox.expand(key: spot.tapKey),
            ),
          ),
        ),
      ],
    );
  }
}

/// 그림 속 나무 간판 위에 올리는 짧은 이름.
class _Floor4PlaqueText extends StatelessWidget {
  const _Floor4PlaqueText({required this.label, required this.fontSize});

  final String label;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFFFFF3C4),
            fontWeight: FontWeight.w800,
            fontSize: fontSize,
            height: 1.1,
            shadows: const [
              Shadow(
                color: Color(0xF21A0C04),
                offset: Offset(0, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Rect containDestinationRect({
  required Size viewport,
  required Size imageSize,
}) {
  final scale = math.min(
    viewport.width / imageSize.width,
    viewport.height / imageSize.height,
  );
  final w = imageSize.width * scale;
  final h = imageSize.height * scale;
  return Rect.fromLTWH(
    (viewport.width - w) / 2,
    (viewport.height - h) / 2,
    w,
    h,
  );
}

Rect _map(Rect painted, Rect n) => Rect.fromLTRB(
  painted.left + painted.width * n.left,
  painted.top + painted.height * n.top,
  painted.left + painted.width * n.right,
  painted.top + painted.height * n.bottom,
);
