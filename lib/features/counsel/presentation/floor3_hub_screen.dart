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
              image: AssetImage('assets/image/intro/lobby_floor3.webp'),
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
                  _Floor3DownChip(
                    viewport: constraints.biggest,
                    label: '2층',
                    onDown: () => context.go(AppRoutes.lobbyFloor2),
                  ),
                  _Floor3DownChip(
                    viewport: constraints.biggest,
                    label: '1층',
                    alignRight: false,
                    onDown: () => context.go(AppRoutes.main),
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
      context.go(room.route!);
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
    required this.labelColor,
    required this.comingSoonKo,
    this.route,
  });

  final String label;
  final String? route;
  final Rect hit;
  final Rect plaque;
  final Color labelColor;
  final String comingSoonKo;
}

const _floor3Rooms = [
  _Floor3Room(
    label: '교무실',
    // 생활기록부(숙제 관리)로 임시 연결 — 전용 교무실 UI는 이어서 붙임.
    route: AppRoutes.teachersOffice,
    hit: Rect.fromLTRB(0.262, 0.260, 0.374, 0.738),
    plaque: Rect.fromLTRB(0.258, 0.163, 0.377, 0.219),
    labelColor: Color(0xFFF8FFFE),
    comingSoonKo: '선생님 숙제·학생 관리 공간이에요.',
  ),
  _Floor3Room(
    label: '상담실',
    route: AppRoutes.counselDesk,
    hit: Rect.fromLTRB(0.445, 0.260, 0.560, 0.738),
    plaque: Rect.fromLTRB(0.443, 0.163, 0.563, 0.219),
    labelColor: Colors.white,
    comingSoonKo: '친구와 대결하는 수련관이에요.',
  ),
  _Floor3Room(
    label: '수련관',
    route: AppRoutes.duel,
    hit: Rect.fromLTRB(0.633, 0.260, 0.750, 0.738),
    plaque: Rect.fromLTRB(0.632, 0.163, 0.750, 0.219),
    labelColor: Color(0xFFFFF8EE),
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

class _Floor3DownChip extends StatelessWidget {
  const _Floor3DownChip({
    required this.viewport,
    required this.label,
    required this.onDown,
    this.alignRight = true,
  });

  final Size viewport;
  final String label;
  final VoidCallback onDown;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    final side = math.min(viewport.width, viewport.height);
    final w = side * 0.16;
    final h = side * 0.13;
    final left = alignRight
        ? viewport.width - viewport.width * 0.02 - w
        : viewport.width * 0.02;
    final top = viewport.height - viewport.height * 0.04 - h;
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: HubTapObject(
        haptic: HubHapticKind.selection,
        borderRadius: BorderRadius.circular(8),
        onTap: onDown,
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
                    child: Icon(
                      Icons.arrow_downward,
                      color: const Color(0xFFFFE082),
                    ),
                  ),
                ),
                FittedBox(
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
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
}

Rect _map(Rect painted, Rect n) => Rect.fromLTRB(
  painted.left + painted.width * n.left,
  painted.top + painted.height * n.top,
  painted.left + painted.width * n.right,
  painted.top + painted.height * n.bottom,
);
