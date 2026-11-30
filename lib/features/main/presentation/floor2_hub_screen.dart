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

class Floor2HubScreen extends StatelessWidget {
  const Floor2HubScreen({super.key});

  static const imageSize = Size(1280, 720);

  /// 그림 속 오른편 올라가는 계단(lobby_hallway 기준 실측 근사).
  static const stairsHit = Rect.fromLTRB(0.860, 0.400, 0.950, 0.820);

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
            child: LobbyStarClaim(roomId: LobbyStarRooms.floor2Lobby),
          ),
          const Positioned.fill(
            child: Image(
              image: AssetImage('assets/image/intro/lobby_floor2_v3.webp'),
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final painted = coverDestinationRect(
                viewport: constraints.biggest,
                imageSize: Floor2HubScreen.imageSize,
              );
              return Stack(
                children: [
                  for (final room in _floor2Rooms)
                    _Floor2RoomHotspot(
                      painted: painted,
                      room: room,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        if (room.route != null) {
                          navigateLobbyRoom(context, room.route!);
                        } else {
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
                      },
                    ),
                  // 그림의 계단 → 3층
                  Positioned.fromRect(
                    rect: _map(painted, Floor2HubScreen.stairsHit),
                    child: HubTapObject(
                      haptic: HubHapticKind.selection,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        context.go(AppRoutes.lobbyFloor3);
                      },
                      child: const SizedBox.expand(),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: LobbyFloorTravel(
                      current: LobbyPlaceId.floor2,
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
                child: const SchoolNameplate(label: '2층 로비'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Floor2Room {
  const _Floor2Room({
    required this.label,
    this.route,
    required this.hit,
    required this.plaque,
    required this.comingSoonKo,
  });

  final String label;
  final String? route;
  final Rect hit;
  final Rect plaque;
  final String comingSoonKo;
}

/// 문 위 이름판 글자는 배경 그림에 새겨 두었다. 좌표는 명판 실측.
const _floor2Rooms = [
  _Floor2Room(
    label: '과학학습실',
    route: AppRoutes.classroomScience,
    hit: Rect.fromLTRB(0.266, 0.299, 0.375, 0.743),
    plaque: Rect.fromLTRB(0.264, 0.194, 0.377, 0.248),
    comingSoonKo: '과학 개념과 실험을 배우는 공간이에요.',
  ),
  _Floor2Room(
    label: '역사학습실',
    route: AppRoutes.classroomHistory,
    hit: Rect.fromLTRB(0.445, 0.299, 0.558, 0.743),
    plaque: Rect.fromLTRB(0.445, 0.194, 0.559, 0.248),
    comingSoonKo: '역사 개념과 흐름을 배우는 공간이에요.',
  ),
  _Floor2Room(
    label: '사회학습실',
    route: AppRoutes.classroomSocial,
    hit: Rect.fromLTRB(0.629, 0.299, 0.739, 0.743),
    plaque: Rect.fromLTRB(0.629, 0.194, 0.741, 0.248),
    comingSoonKo: '사회 개념과 통합사회를 배우는 공간이에요.',
  ),
];

class _Floor2RoomHotspot extends StatelessWidget {
  const _Floor2RoomHotspot({
    required this.painted,
    required this.room,
    required this.onTap,
  });

  final Rect painted;
  final _Floor2Room room;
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
