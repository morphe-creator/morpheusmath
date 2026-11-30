import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_door_plaque_label.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_nameplate.dart';

/// 3층: 교무실 · 상담실 · 수련관.
class Floor3HubScreen extends StatelessWidget {
  const Floor3HubScreen({super.key});

  static const imageSize = Size(1280, 720);

  /// 내려가는 동선(칩). 그림 계단은 위층용이므로 2층으로만 칩 제공.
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
            child: LobbyStarClaim(roomId: LobbyStarRooms.floor3Lobby),
          ),
          const Positioned.fill(
            child: Image(
              image: AssetImage('assets/image/intro/lobby_floor3_v3.webp'),
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final painted = coverDestinationRect(
                viewport: constraints.biggest,
                imageSize: Floor3HubScreen.imageSize,
              );
              return Stack(
                children: [
                  for (final room in _floor3Rooms)
                    _Floor3RoomHotspot(
                      painted: painted,
                      room: room,
                      onTap: () => _openRoom(context, room),
                    ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: LobbyFloorTravel(
                      current: LobbyPlaceId.floor3,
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
                child: SchoolNameplate(
                  label: '3층 로비',
                  onTap: () => context.go(AppRoutes.lobbyFloor2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openRoom(BuildContext context, _Floor3Room room) {
    HapticFeedback.selectionClick();
    if (room.route != null) {
      navigateLobbyRoom(context, room.route!);
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF4F0E6),
        title: Text(room.label),
        content: Text(room.comingSoonKo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}

class _Floor3Room {
  const _Floor3Room({
    required this.label,
    required this.hit,
    required this.plaque,
    required this.comingSoonKo,
    this.route,
  });

  final String label;
  final String? route;
  final Rect hit;
  final Rect plaque;
  final String comingSoonKo;
}

const _floor3Rooms = [
  _Floor3Room(
    label: '교무실',
    // 생활기록부(숙제 관리)로 임시 연결 — 전용 교무실 UI는 이어서 붙임.
    route: AppRoutes.teachersOffice,
    hit: Rect.fromLTRB(0.262, 0.260, 0.374, 0.738),
    plaque: Rect.fromLTRB(0.258, 0.163, 0.377, 0.219),
    comingSoonKo: '선생님 숙제·학생 관리 공간이에요.',
  ),
  _Floor3Room(
    label: '상담실',
    route: AppRoutes.counselDesk,
    hit: Rect.fromLTRB(0.445, 0.260, 0.560, 0.738),
    plaque: Rect.fromLTRB(0.443, 0.163, 0.563, 0.219),
    comingSoonKo: '선생님과 상담하고 마음을 나누는 공간이에요.',
  ),
  _Floor3Room(
    label: '수련관',
    route: AppRoutes.duel,
    hit: Rect.fromLTRB(0.633, 0.260, 0.750, 0.738),
    plaque: Rect.fromLTRB(0.632, 0.163, 0.750, 0.219),
    comingSoonKo: '친구와 함께 실력을 겨루는 수련관이에요.',
  ),
];

class _Floor3RoomHotspot extends StatelessWidget {
  const _Floor3RoomHotspot({
    required this.painted,
    required this.room,
    required this.onTap,
  });

  final Rect painted;
  final _Floor3Room room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hit = _map(painted, room.hit);
    final plaque = _map(painted, room.plaque);
    return Stack(
      children: [
        Positioned.fromRect(
          rect: plaque,
          child: IgnorePointer(child: LobbyDoorPlaqueLabel(label: room.label)),
        ),
        Positioned.fromRect(
          rect: hit,
          child: HubTapObject(
            haptic: HubHapticKind.selection,
            onTap: onTap,
            child: Semantics(
              button: true,
              label: room.label,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ],
    );
  }
}

Rect _map(Rect painted, Rect n) => Rect.fromLTRB(
  painted.left + painted.width * n.left,
  painted.top + painted.height * n.top,
  painted.left + painted.width * n.right,
  painted.top + painted.height * n.bottom,
);
