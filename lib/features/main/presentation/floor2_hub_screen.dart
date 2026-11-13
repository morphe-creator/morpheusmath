import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';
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
              image: AssetImage('assets/image/intro/lobby_floor2.webp'),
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
                          context.go(room.route!);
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
                  _FloorNavChips(
                    viewport: constraints.biggest,
                    downLabel: '1층',
                    upLabel: '3층',
                    onDown: () => context.go(AppRoutes.main),
                    onUp: () => context.go(AppRoutes.lobbyFloor3),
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
    required this.labelColor,
    required this.comingSoonKo,
  });

  final String label;
  final String? route;
  final Rect hit;
  final Rect plaque;
  final Color labelColor;
  final String comingSoonKo;
}

/// 문 위 빈 명판 안쪽에 글자만 올린다. 좌표는 lobby_hallway.png 명판 실측.
const _floor2Rooms = [
  _Floor2Room(
    label: '과학학습실',
    route: AppRoutes.classroomScience,
    hit: Rect.fromLTRB(0.266, 0.299, 0.375, 0.743),
    plaque: Rect.fromLTRB(0.264, 0.194, 0.377, 0.248),
    labelColor: Color(0xFFF8FFFE),
    comingSoonKo: '과학 개념과 실험을 배우는 공간이에요.',
  ),
  _Floor2Room(
    label: '역사학습실',
    route: AppRoutes.classroomHistory,
    hit: Rect.fromLTRB(0.445, 0.299, 0.558, 0.743),
    plaque: Rect.fromLTRB(0.445, 0.194, 0.559, 0.248),
    labelColor: Color(0xFFFFF8EE),
    comingSoonKo: '역사 개념과 흐름을 배우는 공간이에요.',
  ),
  _Floor2Room(
    label: '사회학습실',
    route: AppRoutes.classroomSocial,
    hit: Rect.fromLTRB(0.629, 0.299, 0.739, 0.743),
    plaque: Rect.fromLTRB(0.629, 0.194, 0.741, 0.248),
    labelColor: Color(0xFF3E2A14),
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
          child: IgnorePointer(
            child: LobbyDoorPlaqueLabel(
              label: room.label,
              color: room.labelColor,
              paintedHeight: painted.height,
            ),
          ),
        ),
        Positioned.fromRect(
          rect: hit,
          child: HubTapObject(
            haptic: HubHapticKind.selection,
            onTap: onTap,
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}

/// 오른쪽 아래: 위층 / 아래층 칩. 그림 계단은 위층, 칩으로도 같은 이동.
class _FloorNavChips extends StatelessWidget {
  const _FloorNavChips({
    required this.viewport,
    required this.downLabel,
    required this.upLabel,
    required this.onDown,
    required this.onUp,
  });

  final Size viewport;
  final String downLabel;
  final String upLabel;
  final VoidCallback onDown;
  final VoidCallback onUp;

  @override
  Widget build(BuildContext context) {
    final side = math.min(viewport.width, viewport.height);
    final w = side * 0.16;
    final h = side * 0.13;
    final gap = side * 0.012;
    final right = viewport.width * 0.02;
    final bottom = viewport.height * 0.04;
    final left = viewport.width - right - w;
    final downTop = viewport.height - bottom - h;
    final upTop = downTop - gap - h;

    Widget chip({
      required double top,
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) {
      return Positioned(
        left: left,
        top: top,
        width: w,
        height: h,
        child: HubTapObject(
          haptic: HubHapticKind.selection,
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xCC3A2A18),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD4A574), width: 1.4),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.08,
                vertical: h * 0.08,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: FittedBox(
                      child: Icon(icon, color: const Color(0xFFFFE082)),
                    ),
                  ),
                  FittedBox(
                    child: Text(
                      label,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Color(0xFFF6EED4),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        chip(top: upTop, icon: Icons.arrow_upward, label: upLabel, onTap: onUp),
        chip(
          top: downTop,
          icon: Icons.arrow_downward,
          label: downLabel,
          onTap: onDown,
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
