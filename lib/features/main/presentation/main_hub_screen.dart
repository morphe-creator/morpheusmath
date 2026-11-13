import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/intro/data/player_stats_provider.dart';
import 'package:morpheusmath/features/intro/widgets/player_info_panel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_connection_banner.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_door_plaque_label.dart';
import 'package:morpheusmath/features/settings/presentation/settings_sheet.dart';
import 'package:morpheusmath/features/duel/presentation/duel_invite_prompt_listener.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_study_hub_button.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_wall_plaque_button.dart';
import 'package:morpheusmath/features/profile/domain/profile_catalog.dart';
import 'package:morpheusmath/features/profile/widgets/lobby_profile_badge.dart';
import 'package:morpheusmath/features/profile/presentation/profile_setup_screen.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_message_badge.dart';
import 'package:morpheusmath/features/social/data/inbox_notification_provider.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';

class MainHubScreen extends ConsumerStatefulWidget {
  const MainHubScreen({super.key});

  static const lobbyBg = 'assets/image/intro/lobby_hallway.webp';
  static const imageSize = Size(1536, 1024);

  @override
  ConsumerState<MainHubScreen> createState() => _MainHubScreenState();
}

class _MainHubScreenState extends ConsumerState<MainHubScreen>
    with TickerProviderStateMixin {
  late final AnimationController _walkCtrl;
  late final AnimationController _doorOpenCtrl;
  late final AnimationController _doorZoom;
  late final Animation<double> _zoomScale;
  late final Animation<double> _zoomFade;
  Alignment _zoomAlign = Alignment.center;
  bool _entering = false;
  _LobbyDoor? _activeDoor;

  @override
  void initState() {
    super.initState();
    _walkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1280),
    );
    _doorOpenCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _doorZoom = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _zoomScale = Tween<double>(
      begin: 1.0,
      end: 1.35,
    ).animate(CurvedAnimation(parent: _doorZoom, curve: Curves.easeInCubic));
    _zoomFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _doorZoom,
        curve: const Interval(0.42, 1.0, curve: Curves.easeIn),
      ),
    );
    // 앱 시작 때 복원된 로그인이면 계정 진도를 쓰고, 구독 안내·별 이전만 한 번 띄운다.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _promptOwnerConflictOnce(),
    );
    Future<void>.delayed(const Duration(seconds: 5), _promptOwnerConflictOnce);
  }

  void _promptOwnerConflictOnce() {
    if (!mounted) return;
    unawaited(resolveProgressOwnerConflictOncePerLaunch(context, ref));
  }

  @override
  void dispose() {
    _walkCtrl.dispose();
    _doorOpenCtrl.dispose();
    _doorZoom.dispose();
    super.dispose();
  }

  Future<void> _enterDoor(_LobbyDoor door) async {
    if (_entering) return;
    setState(() {
      _entering = true;
      _activeDoor = door;
      _zoomAlign = _doorAlignment(door);
    });
    await _walkCtrl.forward();
    if (!mounted) return;
    await _doorOpenCtrl.forward();
    if (!mounted) return;
    await HapticFeedback.mediumImpact();
    if (!mounted) return;
    await _doorZoom.forward();
    if (!mounted) return;
    context.go(door.route);
  }

  @override
  Widget build(BuildContext context) {
    final backgroundMusic = ref.watch(backgroundMusicEnabledProvider);
    final playerStats = ref.watch(playerStatsProvider);
    final isDeveloper = AdminConfig.isAdminFromPrefs(
      ref.watch(sharedPreferencesProvider),
    );
    final messageBadgeCount =
        ref.watch(inboxNotificationCountProvider).asData?.value ?? 0;
    // 로그인 복원이 끝나 계정 정보가 바뀌면 충돌 안내를 다시 확인한다(실행당 한 번만 표시).
    ref.listen(googleAccountProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _promptOwnerConflictOnce(),
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(syncPreferredProviderFromConfiguredKeys(ref));
      final sound = ref.read(quizSoundServiceProvider);
      if (backgroundMusic) {
        unawaited(sound.startBackground());
      } else {
        unawaited(sound.stopBackground());
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFE8D7B8),
      body: AnimatedBuilder(
        animation: Listenable.merge([_doorZoom, _walkCtrl, _doorOpenCtrl]),
        builder: (context, child) {
          return Opacity(
            opacity: _zoomFade.value,
            child: Transform.scale(
              scale: _zoomScale.value,
              alignment: _zoomAlign,
              child: child,
            ),
          );
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned(
              left: 0,
              top: 0,
              child: LobbyStarClaim(
                includeDailyLogin: true,
                roomId: LobbyStarRooms.mainLobby,
              ),
            ),
            const Positioned.fill(
              child: Image(
                image: AssetImage(MainHubScreen.lobbyBg),
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final painted = coverDestinationRect(
                  viewport: constraints.biggest,
                  imageSize: MainHubScreen.imageSize,
                );
                return Stack(
                  children: [
                    for (final door in _lobbyDoors)
                      _LobbyDoorHotspot(
                        painted: painted,
                        door: door,
                        enabled: !_entering,
                        onTap: () => _enterDoor(door),
                      ),
                    for (final frame in _lobbyFrames)
                      _LobbyFrameHotspot(
                        painted: painted,
                        frame: frame,
                        enabled: !_entering,
                         onTap: () => showPlayerInfoPopup(
                           context,
                           stats: playerStats,
                           onCustomize: () {
                             Navigator.of(context)
                                 .push(
                                   MaterialPageRoute<void>(
                                     builder: (_) => const ProfileSetupScreen(
                                       testMode: true,
                                       editMode: true,
                                     ),
                                   ),
                                 )
                                 .then((_) {
                                   if (mounted) {
                                     ref.invalidate(profileRepositoryProvider);
                                   }
                                 });
                           },
                         ),
                      ),
                    for (final prop in _lobbyWallProps)
                      _LobbyWallPropHotspot(
                        painted: painted,
                        prop: prop,
                        enabled: !_entering,
                        badgeCount: prop.showMessageBadge
                            ? messageBadgeCount
                            : 0,
                        onTap: () {
                          if (prop.showMessageBadge) {
                            context
                                .push('${AppRoutes.progressFriends}?tab=inbox')
                                .then((_) {
                                  if (mounted) {
                                    ref.invalidate(
                                      inboxNotificationCountProvider,
                                    );
                                  }
                                });
                          } else {
                            prop.activate(context);
                          }
                        },
                      ),
                    Positioned.fromRect(
                      rect: mapLobbyCoverRect(
                        painted,
                        LobbyFloor1WallHits.studyHub,
                      ),
                      child: LobbyStudyHubButton(enabled: !_entering),
                    ),
                    _ViewportChip(
                      viewport: constraints.biggest,
                      align: Alignment.bottomRight,
                      icon: Icons.arrow_upward,
                      label: '2층',
                      enabled: !_entering,
                      stackAbove: 1,
                      onTap: () => context.go(AppRoutes.lobbyFloor2),
                    ),
                    _ViewportChip(
                      viewport: constraints.biggest,
                      align: Alignment.bottomRight,
                      icon: Icons.stairs,
                      label: '3층',
                      enabled: !_entering,
                      onTap: () => context.go(AppRoutes.lobbyFloor3),
                    ),
                    _ViewportChip(
                      viewport: constraints.biggest,
                      align: Alignment.bottomLeft,
                      icon: Icons.night_shelter_outlined,
                      label: '기숙사',
                      enabled: !_entering,
                      onTap: () => context.push(AppRoutes.lobbyDorm),
                    ),
                    _ViewportChip(
                      viewport: constraints.biggest,
                      align: Alignment.bottomLeft,
                      icon: Icons.sports_kabaddi_outlined,
                      label: '대결실',
                      enabled: !_entering,
                      stackBeside: 1,
                      onTap: () => context.go(AppRoutes.duel),
                    ),
                    _ViewportChip(
                      viewport: constraints.biggest,
                      align: Alignment.bottomLeft,
                      icon: Icons.child_friendly_rounded,
                      label: '별관',
                      enabled: !_entering,
                      stackBeside: 2,
                      onTap: () => context.go(AppRoutes.childrenLearning),
                    ),
                    if (isDeveloper)
                      _ViewportChip(
                        viewport: constraints.biggest,
                        align: Alignment.bottomLeft,
                        icon: Icons.rocket_launch_rounded,
                        label: '스타트 테스트',
                        enabled: !_entering,
                        stackBeside: 3,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ProfileSetupScreen(
                              testMode: true,
                            ),
                          ),
                        ),
                      ),
                    if (_entering && _activeDoor != null) ...[
                      _DoorSwingOverlay(
                        painted: painted,
                        door: _activeDoor!,
                        open: _doorOpenCtrl.value,
                      ),
                      _LobbyWalker(
                        painted: painted,
                        door: _activeDoor!,
                        t: CurvedAnimation(
                          parent: _walkCtrl,
                          curve: Curves.easeInOut,
                        ).value,
                        elapsedMs:
                            _walkCtrl.value *
                            _walkCtrl.duration!.inMilliseconds,
                      ),
                    ],
                  ],
                );
              },
            ),
            const DuelInvitePromptListener(),
            // 로비 위 가운데: 게스트 안내 / 오프라인 표시 (같은 자리).
            const SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: LobbyConnectionBanner(),
                ),
              ),
            ),
             SafeArea(
               child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 8, 0, 0),
                   child: LobbyProfileBadge(
                     onTap: () => showPlayerInfoPopup(
                       context,
                       stats: playerStats,
                       onCustomize: () {
                         Navigator.of(context)
                             .push(
                               MaterialPageRoute<void>(
                                 builder: (_) => const ProfileSetupScreen(
                                   testMode: true,
                                   editMode: true,
                                 ),
                               ),
                             )
                             .then((_) {
                               if (mounted) ref.invalidate(profileRepositoryProvider);
                             });
                       },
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
}

class _LobbyDoor {
  const _LobbyDoor({
    required this.label,
    required this.route,
    required this.hit,
    required this.plaque,
    required this.labelColor,
    required this.leafColor,
  });

  final String label;
  final String route;
  final Rect hit;
  final Rect plaque;
  final Color labelColor;
  final Color leafColor;
}

const _lobbyDoors = [
  _LobbyDoor(
    label: '국어학습실',
    route: AppRoutes.classroomKorean,
    hit: Rect.fromLTRB(0.255, 0.185, 0.385, 0.68),
    plaque: Rect.fromLTRB(0.271, 0.194, 0.375, 0.226),
    labelColor: Color(0xFFF8FFFE),
    leafColor: Color(0xFF2A8A86),
  ),
  _LobbyDoor(
    label: '수학교실',
    route: AppRoutes.classroomMath,
    hit: Rect.fromLTRB(0.445, 0.185, 0.595, 0.68),
    plaque: Rect.fromLTRB(0.448, 0.190, 0.555, 0.226),
    labelColor: Color(0xFFFFF8EE),
    leafColor: Color(0xFF5C3A1E),
  ),
  _LobbyDoor(
    label: '영어교실',
    route: AppRoutes.classroomEnglish,
    hit: Rect.fromLTRB(0.625, 0.185, 0.765, 0.68),
    plaque: Rect.fromLTRB(0.640, 0.194, 0.750, 0.226),
    labelColor: Color(0xFF3E2A14),
    leafColor: Color(0xFFD4C09A),
  ),
];

/// Painted picture-frame niches on lobby_hallway.png (1536×1024).
/// Doors occupy x [0.255–0.385], [0.445–0.595], [0.625–0.765] × y [0.185–0.68].
/// Frames sit to the RIGHT of their nearest door / in the wall gap — no overlap.
class _LobbyFrame {
  const _LobbyFrame({required this.hit, required this.label});

  final Rect hit;
  final String label;
}

const _lobbyFrames = [
  // Painted niche: window ↔ 과학실. Door hit starts 0.255 — keep clear.
  _LobbyFrame(hit: Rect.fromLTRB(0.148, 0.235, 0.242, 0.430), label: '성적표'),
  // Fallback between doors: right of 과학실 (0.385) / left of 수학교실 (0.445).
  _LobbyFrame(hit: Rect.fromLTRB(0.390, 0.248, 0.440, 0.432), label: '성적표'),
  // Painted niche: 영어교실 (ends 0.765) ↔ stairs.
  // 학습 허브(설정 왼쪽, bottom 0.275)와 겹치지 않게 위쪽을 조금 내린다.
  _LobbyFrame(hit: Rect.fromLTRB(0.772, 0.280, 0.868, 0.430), label: '성적표'),
];

class _LobbyWallProp {
  const _LobbyWallProp({
    required this.hit,
    required this.icon,
    required this.label,
    required this.activate,
    this.showMessageBadge = false,
    this.buttonKey,
  });

  final Rect hit;
  final IconData icon;
  final String label;
  final void Function(BuildContext context) activate;
  final bool showMessageBadge;
  final Key? buttonKey;
}

// Right-wall / locker objects. Doors end at 0.765. 학습 허브는 설정 왼쪽에 따로 둔다.
final _lobbyWallProps = <_LobbyWallProp>[
  _LobbyWallProp(
    hit: LobbyFloor1WallHits.settings,
    icon: Icons.schedule,
    label: '설정',
    buttonKey: const ValueKey('lobby-settings-open'),
    activate: showSettingsSheet,
  ),
  _LobbyWallProp(
    hit: const Rect.fromLTRB(0.900, 0.295, 0.982, 0.415),
    icon: Icons.storefront_outlined,
    label: '매점',
    activate: (ctx) => ctx.push(AppRoutes.shop),
  ),
  _LobbyWallProp(
    hit: const Rect.fromLTRB(0.900, 0.435, 0.982, 0.555),
    icon: Icons.mail_outline,
    label: '메시지',
    showMessageBadge: true,
    activate: (ctx) => ctx.push('${AppRoutes.progressFriends}?tab=inbox'),
  ),
];

Alignment _doorAlignment(_LobbyDoor door) {
  final cx = (door.hit.left + door.hit.right) / 2;
  final cy = (door.hit.top + door.hit.bottom) / 2;
  return Alignment((cx - 0.5) * 2, (cy - 0.5) * 2);
}

class _LobbyDoorHotspot extends StatelessWidget {
  const _LobbyDoorHotspot({
    required this.painted,
    required this.door,
    required this.onTap,
    required this.enabled,
  });

  final Rect painted;
  final _LobbyDoor door;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final hit = mapLobbyCoverRect(painted, door.hit);
    final plaque = mapLobbyCoverRect(painted, door.plaque);
    return Stack(
      children: [
        Positioned.fromRect(
          rect: plaque,
          child: IgnorePointer(
            child: LobbyDoorPlaqueLabel(
              label: door.label,
              color: door.labelColor,
              paintedHeight: painted.height,
            ),
          ),
        ),
        Positioned.fromRect(
          rect: hit,
          child: HubTapObject(
            enabled: enabled,
            haptic: HubHapticKind.medium,
            onTap: onTap,
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}

class _LobbyFrameHotspot extends StatelessWidget {
  const _LobbyFrameHotspot({
    required this.painted,
    required this.frame,
    required this.onTap,
    required this.enabled,
  });

  final Rect painted;
  final _LobbyFrame frame;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final hit = mapLobbyCoverRect(painted, frame.hit);
    return Positioned.fromRect(
      rect: hit,
      child: HubTapObject(
        enabled: enabled,
        haptic: HubHapticKind.selection,
        onTap: onTap,
        child: Semantics(
          button: true,
          label: frame.label,
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _LobbyWallPropHotspot extends StatelessWidget {
  const _LobbyWallPropHotspot({
    required this.painted,
    required this.prop,
    required this.onTap,
    required this.enabled,
    this.badgeCount = 0,
  });

  final Rect painted;
  final _LobbyWallProp prop;
  final VoidCallback onTap;
  final bool enabled;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final hit = mapLobbyCoverRect(painted, prop.hit);
    // 배지가 버튼 위로 조금 걸쳐도 잘리지 않도록 자리만 살짝 확보한다.
    // 버튼 본체와 옆 버튼 위치는 그대로 둔다.
    const badgePad = 8.0;
    final showBadge = badgeCount > 0;
    final padded = showBadge
        ? Rect.fromLTRB(
            hit.left,
            hit.top - badgePad,
            hit.right,
            hit.bottom,
          )
        : hit;
    return Positioned.fromRect(
      rect: padded,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: showBadge ? badgePad : 0,
            bottom: 0,
            child: LobbyWallPlaqueButton(
              tapKey: prop.buttonKey,
              icon: prop.icon,
              label: prop.label,
              enabled: enabled,
              onTap: onTap,
            ),
          ),
          if (showBadge)
            Positioned(
              top: 0,
              right: 0,
              child: IgnorePointer(
                child: LobbyMessageBadge(count: badgeCount),
              ),
            ),
        ],
      ),
    );
  }
}

class _DoorSwingOverlay extends StatelessWidget {
  const _DoorSwingOverlay({
    required this.painted,
    required this.door,
    required this.open,
  });

  final Rect painted;
  final _LobbyDoor door;
  final double open;

  @override
  Widget build(BuildContext context) {
    final hit = mapLobbyCoverRect(painted, door.hit);
    return Positioned.fromRect(
      rect: hit,
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: open * 0.62,
              child: const ColoredBox(color: Color(0xFF120C08)),
            ),
            Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(-open * 1.15),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      door.leafColor.withValues(alpha: 0.55),
                      door.leafColor.withValues(alpha: 0.12),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LobbyWalker extends ConsumerWidget {
  const _LobbyWalker({
    required this.painted,
    required this.door,
    required this.t,
    required this.elapsedMs,
  });

  final Rect painted;
  final _LobbyDoor door;
  final double t;
  final double elapsedMs;

  static const _fadeInMs = 280.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final characterId =
        ref.watch(profileRepositoryProvider).resolvedCharacterId;
    final asset = characterId == null
        ? null
        : ProfileCatalog.characterById(characterId)?.assetPath;
    if (asset == null) {
      return const SizedBox.shrink();
    }
    // Start on the compass star (hallway floor). End at the painted door center.
    const startN = Offset(0.50, 0.90);
    final endN = Offset(
      (door.hit.left + door.hit.right) / 2,
      door.hit.bottom - 0.02,
    );
    final nx = startN.dx + (endN.dx - startN.dx) * t;
    final ny = startN.dy + (endN.dy - startN.dy) * t;
    final startH = painted.height * 0.42;
    final endH = painted.height * 0.26;
    final h = startH + (endH - startH) * t;
    final bob = math.sin(t * math.pi * 4) * (1.0 - t) * 4;
    final cx = painted.left + painted.width * nx;
    final feetY = painted.top + painted.height * ny;
    final fadeIn = (elapsedMs / _fadeInMs).clamp(0.0, 1.0);
    final fadeOut = t < 0.92 ? 1.0 : (1 - (t - 0.92) / 0.08).clamp(0.0, 1.0);
    return Positioned(
      left: cx - h * 0.28,
      top: feetY - h + bob,
      width: h * 0.56,
      height: h,
      child: IgnorePointer(
        child: Opacity(
          opacity: fadeIn * fadeOut,
          child: Image.asset(
            asset,
            key: ValueKey('lobby-walk-$asset'),
            width: h * 0.56,
            height: h,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: false,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// 화면(뷰포트) 비율 좌표. 그림 cover 잘림과 무관하게 항상 보이게 둔다.
class _ViewportChip extends StatelessWidget {
  const _ViewportChip({
    required this.viewport,
    required this.align,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.enabled,
    this.stackAbove = 0,
    this.stackBeside = 0,
  });

  final Size viewport;
  final Alignment align;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  /// 같은 모서리에서 이 칸 높이만큼 위로 올린다. (2층 칩을 3층 위에 둘 때)
  final int stackAbove;

  /// 같은 모서리에서 이 칸 너비만큼 옆으로 민다. (기숙사 옆에 대결실)
  final int stackBeside;

  @override
  Widget build(BuildContext context) {
    final side = math.min(viewport.width, viewport.height);
    final w = side * 0.16;
    final h = side * 0.13;
    final padX = viewport.width * 0.02;
    final padY = viewport.height * 0.04;
    final gap = side * 0.012;
    final shiftX = stackBeside * (w + gap);
    final left = align.x >= 0
        ? viewport.width - padX - w - shiftX
        : padX + shiftX;
    final baseTop = align.y >= 0 ? viewport.height - padY - h : padY;
    final top = baseTop - stackAbove * (h + gap);
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: HubTapObject(
        enabled: enabled,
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
}

Rect coverDestinationRect({required Size viewport, required Size imageSize}) {
  final scale = math.max(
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

Rect mapLobbyCoverRect(Rect painted, Rect normalized) {
  return Rect.fromLTRB(
    painted.left + painted.width * normalized.left,
    painted.top + painted.height * normalized.top,
    painted.left + painted.width * normalized.right,
    painted.top + painted.height * normalized.bottom,
  );
}
