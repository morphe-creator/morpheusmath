import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/floor4/presentation/floor4_hub_screen.dart'
    show containDestinationRect;
import 'package:morpheusmath/features/informatics/presentation/informatics_classroom_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_nameplate.dart';

/// 사진 속 중앙 문은 실제 정보 수업으로, 우하단은 다른 층으로 이어진다.
class Floor5HubScreen extends StatelessWidget {
  const Floor5HubScreen({super.key});

  static const imageSize = Size(1280, 720);
  static const backgroundAsset = 'assets/image/intro/lobby_floor5_v1.webp';
  // 1280×720 원화의 중앙 빈 나무 이름판과 정보 교실 문을 함께 누른다.
  static const _doorHit = Rect.fromLTRB(0.419, 0.1875, 0.581, 0.752);
  static const _doorPlaque = Rect.fromLTRB(0.438, 0.1875, 0.562, 0.2345);
  static const _workInProgress = [
    (id: 'left', x: 0.305, accessibleName: '왼쪽 교실 공사 중'),
    (id: 'right', x: 0.697, accessibleName: '오른쪽 교실 공사 중'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF212B30),
      body: LayoutBuilder(
        builder: (context, box) {
          final imageRect = containDestinationRect(
            viewport: box.biggest,
            imageSize: imageSize,
          );
          Rect fromArt(Rect rect) => Rect.fromLTRB(
            imageRect.left + imageRect.width * rect.left,
            imageRect.top + imageRect.height * rect.top,
            imageRect.left + imageRect.width * rect.right,
            imageRect.top + imageRect.height * rect.bottom,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fromRect(
                rect: imageRect,
                child: Image.asset(
                  backgroundAsset,
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                  errorBuilder: (context, error, stackTrace) =>
                      const _Floor5BackgroundFallback(),
                ),
              ),
              for (final room in _workInProgress)
                Positioned.fromRect(
                  rect: fromArt(
                    Rect.fromCenter(
                      center: Offset(room.x, _doorPlaque.center.dy),
                      width: _doorPlaque.width,
                      height: _doorPlaque.height,
                    ),
                  ),
                  child: _PendingRoomPlaque(
                    key: ValueKey('floor5-construction-${room.id}'),
                    accessibleName: room.accessibleName,
                  ),
                ),
              Positioned.fromRect(
                rect: fromArt(_doorHit),
                child: Semantics(
                  button: true,
                  label: '고등 정보교실 입장',
                  child: HubTapObject(
                    haptic: HubHapticKind.selection,
                    onTap: () => context.push(InformaticsClassroomScreen.route),
                    child: const SizedBox.expand(
                      key: ValueKey('floor5-informatics-open'),
                    ),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: fromArt(_doorPlaque),
                child: const IgnorePointer(
                  child: ExcludeSemantics(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '고등 정보교실',
                          maxLines: 1,
                          style: TextStyle(
                            color: Color(0xFFFFF3C4),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(
                                color: Color(0xE12A180D),
                                offset: Offset(0, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: IgnorePointer(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 0, 0),
                      child: const SchoolNameplate(label: '5층 정보·기술'),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: SafeArea(
                  minimum: const EdgeInsets.only(right: 8, bottom: 8),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: LobbyFloorTravel(
                      current: LobbyPlaceId.floor5,
                      onTravel: (place) => navigateLobbyPlace(context, place),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 준비 중인 교실에는 버튼이나 연결 경로가 없다.
class _PendingRoomPlaque extends StatelessWidget {
  const _PendingRoomPlaque({super.key, required this.accessibleName});

  final String accessibleName;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Semantics(
      container: true,
      enabled: false,
      label: accessibleName,
      excludeSemantics: true,
      child: const Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SchoolNameplate(label: '공사 중', compact: true, locked: true),
        ),
      ),
    ),
  );
}

class _Floor5BackgroundFallback extends StatelessWidget {
  const _Floor5BackgroundFallback();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        colors: [Color(0xFF426667), Color(0xFF1B272E)],
        radius: 0.7,
      ),
    ),
    child: LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          for (final (x, icon) in const [
            (0.305, Icons.construction_outlined),
            (0.50, Icons.lan_outlined),
            (0.697, Icons.construction_outlined),
          ])
            Positioned(
              left: box.maxWidth * (x - 0.072),
              width: box.maxWidth * 0.144,
              top: box.maxHeight * 0.29,
              height: box.maxHeight * 0.44,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF26393D),
                  border: Border.all(color: const Color(0xFF617D7F), width: 2),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                ),
                child: Center(
                  child: FractionallySizedBox(
                    widthFactor: 0.42,
                    heightFactor: 0.42,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Icon(icon, color: const Color(0xFF9CCBC4)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
