import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_crystal_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart'
    show coverDestinationRect;
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_nameplate.dart';
import 'package:morpheusmath/features/social/sim_room/sim_room_screen.dart';

/// 4층 열린 휴게홀. 복도가 아니라 한 장면의 네 구역이 입구다.
/// (블록게임 소파·오락기 / IQ 탁자 / 기억보관소 선반 / 시뮬레이션 룸 항해 문)
/// 1~3층 로비처럼 배경을 BoxFit.cover로 화면 끝까지 채우고,
/// 입구·이름판은 같은 cover 좌표(coverDestinationRect)로 그림에 맞춘다.
class Floor4HubScreen extends StatelessWidget {
  const Floor4HubScreen({super.key});

  static const imageSize = Size(1280, 720);
  static const backgroundAsset = 'assets/image/intro/lobby_floor4_v2.webp';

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
          const Positioned.fill(
            child: Image(
              image: AssetImage(Floor4HubScreen.backgroundAsset),
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final painted = coverDestinationRect(
                viewport: constraints.biggest,
                imageSize: Floor4HubScreen.imageSize,
              );
              return Stack(
                children: [
                  for (final spot in _floor4Spots)
                    _Floor4SpotHotspot(
                      painted: painted,
                      spot: spot,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        final open = spot.open;
                        if (open != null) {
                          open(context);
                        } else {
                          context.push(spot.route!);
                        }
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
            child: IgnorePointer(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    math.max(8.0, content.width * 0.012),
                    math.max(6.0, content.height * 0.012),
                    math.max(8.0, content.width * 0.012),
                    0,
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SchoolNameplate(label: '4층'),
                      SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topRight,
                          child: _Floor4CurrencyHud(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 로비의 크롬을 재사용하되 게임에서 실제로 쓰는 잔액만 표시한다.
class _Floor4CurrencyHud extends ConsumerWidget {
  const _Floor4CurrencyHud();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orb = ref.watch(horongOrbControllerProvider.select((w) => w.balance));
    final shard = ref.watch(
      starlightShardControllerProvider.select((w) => w.balance),
    );
    final crystal = ref.watch(
      starlightCrystalControllerProvider.select((w) => w.balance),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 330;
        return ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 44),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topRight,
            child: LobbyChromeBox(
              key: const ValueKey('floor4-currency-hud'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Floor4CurrencyItem(
                    id: 'orb',
                    name: '호롱의 구슬',
                    displayName: compact ? '구슬' : '호롱의 구슬',
                    count: orb,
                    fallback: Icons.circle,
                    color: const Color(0xFFC5A4FF),
                    asset: 'assets/image/intro/currency_horong_orb.webp',
                  ),
                  const SizedBox(width: 10),
                  _Floor4CurrencyItem(
                    id: 'shard',
                    name: '별빛 파편',
                    displayName: compact ? '파편' : '별빛 파편',
                    count: shard,
                    fallback: Icons.auto_awesome_rounded,
                    color: const Color(0xFF7CE7FF),
                    asset: 'assets/image/intro/currency_starlight_shard.webp',
                  ),
                  const SizedBox(width: 10),
                  _Floor4CurrencyItem(
                    id: 'crystal',
                    name: '별빛 결정',
                    displayName: compact ? '결정' : '별빛 결정',
                    count: crystal,
                    fallback: Icons.diamond_rounded,
                    color: const Color(0xFFFFCE72),
                    asset: 'assets/image/intro/currency_starlight_crystal.webp',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Floor4CurrencyItem extends StatelessWidget {
  const _Floor4CurrencyItem({
    required this.id,
    required this.name,
    required this.displayName,
    required this.count,
    required this.fallback,
    required this.color,
    required this.asset,
  });

  final String id;
  final String name;
  final String displayName;
  final int count;
  final IconData fallback;
  final Color color;
  final String asset;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    excludeSemantics: true,
    label: '$name $count개',
    child: Row(
      key: ValueKey('floor4-currency-$id'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          asset,
          width: 18,
          height: 18,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              Icon(fallback, size: 18, color: color),
        ),
        const SizedBox(width: 3),
        Text('$displayName $count', style: LobbyChromeStyle.labelStyle),
      ],
    ),
  );
}

class _Floor4Spot {
  const _Floor4Spot({
    required this.label,
    this.route,
    this.open,
    required this.hit,
    required this.plaque,
    required this.tapKey,
    this.plaqueFontSize = 13,
  });

  final String label;

  /// go_router 경로. [open]이 있으면 그쪽을 쓴다.
  final String? route;

  /// 라우터 경로가 없는 화면(시뮬레이션 룸)을 여는 함수.
  final void Function(BuildContext context)? open;
  final Rect hit;
  final Rect plaque;
  final ValueKey<String> tapKey;
  final double plaqueFontSize;
}

/// 4층 로비에서 시뮬레이션 룸(1호 「대항해 모페 거상」)을 연다.
void openFloor4SimRoom(BuildContext context) {
  Navigator.of(context).push(SocialSimRoomScreen.route());
}

/// 좌표는 1280×720 원화(lobby_floor4_v2) 기준. 그림의 빈 이름판 위에 글자만 올린다.
const _floor4Spots = [
  _Floor4Spot(
    label: '블록게임',
    route: AppRoutes.lounge,
    hit: Rect.fromLTRB(0.0, 0.36, 0.30, 0.90),
    plaque: Rect.fromLTRB(0.156, 0.218, 0.254, 0.282),
    tapKey: ValueKey('floor4-lounge-open'),
  ),
  _Floor4Spot(
    label: 'IQ측정실',
    route: AppRoutes.iqLab,
    hit: Rect.fromLTRB(0.32, 0.55, 0.565, 0.90),
    plaque: Rect.fromLTRB(0.432, 0.624, 0.484, 0.672),
    tapKey: ValueKey('floor4-iq-open'),
    plaqueFontSize: 9,
  ),
  _Floor4Spot(
    label: '기억보관소',
    route: AppRoutes.memoryArchive,
    hit: Rect.fromLTRB(0.595, 0.36, 0.765, 0.76),
    plaque: Rect.fromLTRB(0.627, 0.218, 0.726, 0.282),
    tapKey: ValueKey('floor4-archive-open'),
  ),
  _Floor4Spot(
    label: '시뮬레이션 룸',
    open: openFloor4SimRoom,
    hit: Rect.fromLTRB(0.775, 0.29, 0.995, 0.80),
    plaque: Rect.fromLTRB(0.806, 0.218, 0.914, 0.282),
    tapKey: ValueKey('floor4-simroom-open'),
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

Rect _map(Rect painted, Rect n) => Rect.fromLTRB(
  painted.left + painted.width * n.left,
  painted.top + painted.height * n.top,
  painted.left + painted.width * n.right,
  painted.top + painted.height * n.bottom,
);
