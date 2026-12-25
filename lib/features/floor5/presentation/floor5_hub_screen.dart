import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_classroom_screen.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart'
    show coverDestinationRect;
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_nameplate.dart';
import 'package:morpheusmath/features/second_language/presentation/second_language_hub_screen.dart';
import 'package:morpheusmath/features/tech_home/tech_home_classroom.dart';

/// 5층 로비: 왼쪽 문은 기술·가정(일반 학생에게도 개방, 2026-12-25), 중앙 문은 고등 정보교실, 오른쪽 문은 제2외국어관(일반 학생에게도 개방, 2026-12-22).
/// 세 문 위 이름판은 배경 그림의 빈 나무 명판 위에 중앙 「고등 정보교실」과 같은 글자 스타일([_Floor5PlaqueText])로 쓴다.
/// 배경은 1~3층 로비처럼 BoxFit.cover로 화면을 채우고, 문·이름판은 cover 좌표로 맞춘다.
class Floor5HubScreen extends ConsumerWidget {
  const Floor5HubScreen({
    super.key,
    this.techHomeEnabled = techHomeReadyByBuild,
    this.secondLanguageEnabled = secondLanguageReadyByBuild,
  });

  /// 왼쪽 문: 기술·가정 학습실.
  /// 기본값 true — 2026-12-25부터 일반 학생에게도 열린다.
  /// --dart-define=TECH_HOME_READY=false로 다시 닫을 수 있다.
  static const techHomeReadyByBuild = bool.fromEnvironment(
    'TECH_HOME_READY',
    defaultValue: true,
  );

  static const secondLanguageReadyByBuild = bool.fromEnvironment(
    'SECOND_LANGUAGE_READY',
    defaultValue: true,
  );

  final bool techHomeEnabled;

  /// 오른쪽 문: 제2외국어관(일본어·한자 학습소).
  /// 기본값 true — 2026-12-22부터 일반 학생에게도 열린다.
  /// --dart-define=SECOND_LANGUAGE_READY=false로 다시 닫을 수 있다.
  final bool secondLanguageEnabled;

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
  Widget build(BuildContext context, WidgetRef ref) {
    final isDeveloper = AdminConfig.isAdminEmail(
      ref.watch(googleAccountProvider)?.email,
    );
    final openTechGate = techHomeEnabled || isDeveloper;
    final openLanguageGate = secondLanguageEnabled || isDeveloper;
    return Scaffold(
      backgroundColor: const Color(0xFF212B30),
      body: LayoutBuilder(
        builder: (context, box) {
          final imageRect = coverDestinationRect(
            viewport: box.biggest,
            imageSize: imageSize,
          );
          Rect fromArt(Rect rect) => Rect.fromLTRB(
            imageRect.left + imageRect.width * rect.left,
            imageRect.top + imageRect.height * rect.top,
            imageRect.left + imageRect.width * rect.right,
            imageRect.top + imageRect.height * rect.bottom,
          );
          final techDoor = fromArt(
            Rect.fromCenter(
              center: Offset(0.305, _doorHit.center.dy),
              width: 0.145,
              height: _doorHit.height,
            ),
          );
          final techDoorVisible = (Offset.zero & box.biggest).contains(
            techDoor.center,
          );
          final secondLangDoor = fromArt(
            Rect.fromCenter(
              center: Offset(0.697, _doorHit.center.dy),
              width: 0.145,
              height: _doorHit.height,
            ),
          );
          final secondLangDoorVisible = (Offset.zero & box.biggest).contains(
            secondLangDoor.center,
          );
          void openTechHome() => Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const TechHomeClassroom()),
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              const LobbyStarClaim(roomId: LobbyStarRooms.floor5Lobby),
              Positioned.fill(
                child: Image.asset(
                  backgroundAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  excludeFromSemantics: true,
                  errorBuilder: (context, error, stackTrace) =>
                      const _Floor5BackgroundFallback(),
                ),
              ),
              for (final room in _workInProgress.where(
                (r) => (!openTechGate || r.id != 'left') && r.id != 'right',
              ))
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
              if (openTechGate && techDoorVisible) ...[
                Positioned.fromRect(
                  rect: techDoor,
                  child: Semantics(
                    button: true,
                    label: '기술·가정 학습실 입장',
                    child: HubTapObject(
                      haptic: HubHapticKind.selection,
                      onTap: openTechHome,
                      child: const SizedBox.expand(
                        key: ValueKey('floor5-tech-home-open'),
                      ),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: fromArt(
                    Rect.fromCenter(
                      center: Offset(0.305, _doorPlaque.center.dy),
                      width: _doorPlaque.width,
                      height: _doorPlaque.height,
                    ),
                  ),
                  child: const IgnorePointer(
                    child: ExcludeSemantics(
                      child: _Floor5PlaqueText(label: '기술·가정'),
                    ),
                  ),
                ),
              ],
              if (openTechGate && !techDoorVisible)
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 10,
                  right: 10,
                  child: FilledButton.tonalIcon(
                    key: const ValueKey('floor5-tech-home-open'),
                    onPressed: openTechHome,
                    icon: const Icon(Icons.home_work_outlined),
                    label: const Text('기술·가정'),
                  ),
                ),
              // 오른쪽 문: 제2외국어관 (일반 학생에게도 개방)
              Positioned.fill(
                child: _SecondLanguageDoor(
                  open: openLanguageGate,
                  door: secondLangDoor,
                  doorVisible: secondLangDoorVisible,
                  plaque: fromArt(
                    Rect.fromCenter(
                      center: Offset(0.697, _doorPlaque.center.dy),
                      width: _doorPlaque.width,
                      height: _doorPlaque.height,
                    ),
                  ),
                  pendingName: _workInProgress
                      .firstWhere((r) => r.id == 'right')
                      .accessibleName,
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
                    child: _Floor5PlaqueText(label: '고등 정보교실'),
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

/// 오른쪽 문(제2외국어관). 일반 학생에게도 열린다.
/// SECOND_LANGUAGE_READY=false로 빌드하면 「공사 중」 이름판만 두고 진입을 막는다.
class _SecondLanguageDoor extends StatelessWidget {
  const _SecondLanguageDoor({
    required this.open,
    required this.door,
    required this.doorVisible,
    required this.plaque,
    required this.pendingName,
  });

  final bool open;
  final Rect door;
  final bool doorVisible;
  final Rect plaque;
  final String pendingName;

  void _open(BuildContext context) =>
      context.push(SecondLanguageHubScreen.route);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (!open)
          Positioned.fromRect(
            rect: plaque,
            child: _PendingRoomPlaque(
              key: const ValueKey('floor5-construction-right'),
              accessibleName: pendingName,
            ),
          ),
        if (open && doorVisible) ...[
          Positioned.fromRect(
            rect: door,
            child: Semantics(
              button: true,
              label: '제2외국어관 입장',
              child: HubTapObject(
                haptic: HubHapticKind.selection,
                onTap: () => _open(context),
                child: const SizedBox.expand(
                  key: ValueKey('floor5-second-language-open'),
                ),
              ),
            ),
          ),
          Positioned.fromRect(
            rect: plaque,
            child: const IgnorePointer(
              child: ExcludeSemantics(
                child: _Floor5PlaqueText(label: '제2외국어관'),
              ),
            ),
          ),
        ],
        if (open && !doorVisible)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 56,
            right: 10,
            child: FilledButton.tonalIcon(
              key: const ValueKey('floor5-second-language-open'),
              onPressed: () => _open(context),
              icon: const Icon(Icons.translate_rounded),
              label: const Text('제2외국어관'),
            ),
          ),
      ],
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
      child: const _Floor5PlaqueText(label: '공사 중', locked: true),
    ),
  );
}

/// 문 위 이름판 글자. 중앙 「고등 정보교실」 스타일을 세 문에 똑같이 쓴다.
/// 배경 그림에 그려진 빈 나무 명판 위에 글자만 올리고, 따로 판을 그리지 않는다.
class _Floor5PlaqueText extends StatelessWidget {
  const _Floor5PlaqueText({required this.label, this.locked = false});

  final String label;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFFFFF3C4);
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (locked) ...[
              const Icon(Icons.lock_outline, size: 18, color: ink),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              maxLines: 1,
              style: const TextStyle(
                color: ink,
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
          ],
        ),
      ),
    );
  }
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
            (0.697, Icons.translate_rounded),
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
