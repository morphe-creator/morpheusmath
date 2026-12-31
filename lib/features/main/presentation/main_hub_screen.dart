import 'dart:ui' show DisplayFeatureType;
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/features/intro/data/player_stats_provider.dart';
import 'package:morpheusmath/features/intro/widgets/player_info_panel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_connection_banner.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_door_plaque_label.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_parental_consent_dialog.dart';
import 'package:morpheusmath/features/settings/presentation/settings_sheet.dart';
import 'package:morpheusmath/features/duel/presentation/duel_invite_prompt_listener.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_study_hub_button.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_wall_plaque_button.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/horong_daily_mission_repository.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_application_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_start_choice.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_story_episode1_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_daily_mission_box_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_memory_orb_plate.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_annex_button.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_entrance_exam_button.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_sim_room_button.dart';
import 'package:morpheusmath/features/social/sim_room/sim_room_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_hollong_blink.dart';
import 'package:morpheusmath/features/main/presentation/school_lobby_preview.dart';
import 'package:morpheusmath/features/guardian_report/presentation/developer_guardian_preview.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_profile_chip.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_right_dock.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_wallet_star_badge.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';
import 'package:morpheusmath/features/social/presentation/progress_friends_tabs.dart';
import 'package:morpheusmath/features/profile/presentation/profile_setup_screen.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_message_badge.dart';
import 'package:morpheusmath/features/social/data/inbox_notification_provider.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';

/// 모든 층의 방 문은 별도 캐릭터 이동 연출 없이 즉시 목적지로 전환한다.
void navigateLobbyRoom(BuildContext context, String route) => context.go(route);

/// 로비 오른쪽 HUD(별 표시·숨은 별 배지·오른쪽 버튼·층 이동)의 오른쪽 여백.
///
/// 아이폰 가로 화면은 노치·다이내믹 아일랜드가 한쪽에만 있어도 좌우 안전 영역을
/// 똑같이 크게 잡아서, 오른쪽이 비어 있어도 버튼이 안쪽으로 밀린다.
/// 오른쪽 안전 영역이 왼쪽보다 크면(컷아웃이 오른쪽) 그대로 지키고,
/// 가로 화면에서 오른쪽이 왼쪽 이하로 크면 둥근 모서리를 피할 만큼만 남긴다.
double lobbyHudRightInset(BuildContext context) =>
    lobbyHudRightInsetFor(MediaQuery.of(context));

double lobbyHudRightInsetFor(MediaQueryData media) {
  const margin = 8.0;
  const cornerClearance = 16.0;
  final pad = media.padding;
  final size = media.size;
  final landscape = size.width > size.height;
  final cutoutOnRight = media.displayFeatures.any(
    (feature) =>
        feature.type == DisplayFeatureType.cutout &&
        feature.bounds.center.dx >= size.width / 2,
  );
  if (cutoutOnRight || pad.right > pad.left + 0.5) {
    return pad.right + margin;
  }
  if (landscape && pad.right > cornerClearance) {
    return cornerClearance + margin;
  }
  return pad.right + margin;
}

/// 보유 별 지갑 바로 아래에 숨은 별 개수를 오른쪽 맞춤으로 둔다.
/// 예전에는 지갑 왼쪽에 나란히 두어 가로 화면에서 가운데 교실 문패를 가렸다.
class LobbyStarStatusRow extends StatelessWidget {
  const LobbyStarStatusRow({super.key, required this.remainingHiddenStars});

  final int remainingHiddenStars;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('lobby-star-status-row'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const LobbyWalletStarBadge(),
        if (remainingHiddenStars > 0) ...[
          const SizedBox(height: 7),
          LobbyRemainingStarBadge(count: remainingHiddenStars),
        ],
      ],
    );
  }
}

class MainHubScreen extends ConsumerStatefulWidget {
  const MainHubScreen({super.key});

  static const lobbyBg = 'assets/image/intro/lobby_hallway_v3.webp';
  static const imageSize = Size(1536, 1024);

  @override
  ConsumerState<MainHubScreen> createState() => _MainHubScreenState();
}

class _MainHubScreenState extends ConsumerState<MainHubScreen> {
  int _remainingHiddenStars = 0;

  @override
  void initState() {
    super.initState();
    // 앱 시작 때 복원된 로그인이면 계정 진도를 쓰고, 구독 안내·별 이전만 한 번 띄운다.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _promptOwnerConflictOnce(),
    );
    Future<void>.delayed(const Duration(seconds: 5), _promptOwnerConflictOnce);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_showLobbyPromptsOnce()),
    );
  }

  Future<void> _showLobbyPromptsOnce() async {
    if (!mounted) return;
    if (FamilyAccessPolicy.isRestrictedAgeLocalOnly) {
      final prefs = ref.read(sharedPreferencesProvider);
      final cached = prefs.getString(StorageKeys.userInviteCodeCache);
      await LobbyParentalConsentPrompt.maybeShow(
        context,
        prefs: prefs,
        existingInviteCode: (cached == null || cached.isEmpty) ? null : cached,
        studentOwnEmail: ref.read(googleAccountProvider)?.email,
        onPolicyChanged: () {
          if (!mounted) return;
          ref.invalidate(googleAccountProvider);
          setState(() {});
        },
      );
    }
    if (!mounted) return;
    await _maybeShowEntranceApplicationOnce();
  }

  Future<void> _maybeShowEntranceApplicationOnce() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final grade = ref.read(learnerGradeRepositoryProvider).load();
    final shouldShow = await claimFirstEntranceApplicationPrompt(
      prefs: prefs,
      grade: grade,
    );
    if (!shouldShow) return;
    if (!mounted) return;
    final choice = await showEntranceStartChoiceDialog(context);
    if (!mounted || choice != EntranceStartChoice.takeExam) return;
    await Navigator.of(context).push(
      EntranceApplicationScreen.route(firstVisit: true),
    );
  }

  void _setRemainingHiddenStars(int count) {
    if (!mounted || _remainingHiddenStars == count) return;
    setState(() => _remainingHiddenStars = count);
  }

  void _promptOwnerConflictOnce() {
    if (!mounted) return;
    unawaited(resolveProgressOwnerConflictOncePerLaunch(context, ref));
  }

  void _enterDoor(_LobbyDoor door) => navigateLobbyRoom(context, door.route);

  Future<void> _openSchoolLobbyPreview() async {
    bool isAllowed() =>
        mounted && canPreviewSchoolLobby(ref.read(sharedPreferencesProvider));
    if (!isAllowed()) return;
    final destination = await Navigator.of(context).push<SchoolLobbyDestination>(
      MaterialPageRoute(
        builder: (context) => SchoolLobbyPreview(isAllowed: isAllowed),
      ),
    );
    if (mounted && destination != null && isAllowed()) {
      navigateLobbyRoom(context, destination.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundMusic = ref.watch(backgroundMusicEnabledProvider);
    final playerStats = ref.watch(playerStatsProvider);
    ref.watch(googleAccountProvider);
    final isDeveloper = AdminConfig.isAdminFromPrefs(
      ref.watch(sharedPreferencesProvider),
    );
    final inboxCounts =
        ref.watch(inboxNotificationCountsProvider).asData?.value ??
        const InboxNotificationCounts();
    final messageBadgeCount = inboxCounts.inbox;
    // 담당 학생이 있거나, 개발자·선생님 등록 계정이면 로비에 「학생관리」를 보여 준다.
    final isTeacher =
        (ref.watch(isTeacherAccountProvider).asData?.value ?? false) ||
            ref.watch(teacherToolsUnlockedProvider);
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: LobbyStarClaim(
              includeDailyLogin: true,
              roomId: LobbyStarRooms.mainLobby,
              showRemainingCountBadge: false,
              onRemainingCountChanged: _setRemainingHiddenStars,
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
                      onTap: () => _enterDoor(door),
                    ),
                  Positioned.fromRect(
                    rect: mapLobbyCoverRect(
                      painted,
                      LobbyFloor1WallHits.reportBoard,
                    ),
                    child: Semantics(
                      button: true,
                      label: '성적표',
                      child: const LobbyReportBoardButton(),
                    ),
                  ),
                  _LobbyObjectHotspot(
                    painted: painted,
                    hit: LobbyFloor1WallHits.horong,
                    label: '호롱',
                    tapKey: const ValueKey('lobby-horong-open'),
                    enabled: true,
                    onTap: _openHorong,
                  ),
                  LobbyHollongBlinkLayer(painted: painted),
                  _LobbyObjectHotspot(
                    painted: painted,
                    hit: LobbyFloor1WallHits.missionBox,
                    label: '미션함',
                    tapKey: const ValueKey('lobby-mission-box-open'),
                    enabled: true,
                    onTap: () => openHorongDailyMissionBox(context),
                  ),
                  Positioned.fromRect(
                    rect: mapLobbyCoverRect(
                      painted,
                      LobbyFloor1WallHits.orbPlate,
                    ),
                    child: HorongMemoryOrbPlate(
                      compact: true,
                      box: ref.watch(horongDailyMissionControllerProvider),
                      onTap: () => openHorongDailyMissionBox(context),
                    ),
                  ),
                  _LobbyObjectHotspot(
                    painted: painted,
                    hit: LobbyFloor1WallHits.clock,
                    label: '설정',
                    tapKey: const ValueKey('lobby-settings-open'),
                    enabled: true,
                    onTap: () => showSettingsSheet(context),
                  ),
                  _LobbyObjectHotspot(
                    painted: painted,
                    hit: LobbyFloor1WallHits.mailbox,
                    label: '메시지',
                    enabled: true,
                    badgeCount: messageBadgeCount,
                    onTap: () {
                      context
                          .push(
                            ProgressFriendsTabs.path(ProgressFriendsTabs.inbox),
                          )
                          .then((_) {
                            if (mounted) {
                              ref.invalidate(inboxNotificationCountsProvider);
                            }
                          });
                    },
                  ),
                  _LobbyObjectHotspot(
                    painted: painted,
                    hit: LobbyFloor1WallHits.kiosk,
                    label: '매점',
                    enabled: true,
                    onTap: () => context.push(AppRoutes.shop),
                  ),
                  _LobbyObjectHotspot(
                    painted: painted,
                    hit: LobbyFloor1WallHits.stairs,
                    label: '2층',
                    enabled: true,
                    onTap: () => context.go(AppRoutes.lobbyFloor2),
                  ),
                  _LobbyObjectHotspot(
                    painted: painted,
                    hit: LobbyFloor1WallHits.signDorm,
                    label: '기숙사',
                    enabled: true,
                    onTap: () => context.push(AppRoutes.lobbyDorm),
                  ),
                  _LobbyObjectHotspot(
                    painted: painted,
                    hit: LobbyFloor1WallHits.signAnnex,
                    label: '학습소',
                    semanticLabel: '어린이 학습소',
                    enabled: true,
                    onTap: () => context.go(AppRoutes.childrenLearning),
                  ),
                  if (isDeveloper)
                    _ViewportChip(
                      viewport: constraints.biggest,
                      align: Alignment.bottomCenter,
                      icon: Icons.rocket_launch_rounded,
                      label: '스타트 테스트',
                      enabled: true,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const ProfileSetupScreen(testMode: true),
                        ),
                      ),
                    ),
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
          LayoutBuilder(
            builder: (context, constraints) {
              final viewport = constraints.biggest;
              final painted = coverDestinationRect(
                viewport: viewport,
                imageSize: MainHubScreen.imageSize,
              );
              final horong = mapLobbyCoverRect(
                painted,
                LobbyFloor1WallHits.horong,
              );
              final pad = MediaQuery.paddingOf(context);
              final slot = lobbyProfileChipSlot(
                viewport: viewport,
                horong: horong,
                padding: pad,
              );
              return Stack(
                children: [
                  LobbyAnnexButton(
                    viewport: viewport,
                    safePadding: pad,
                    onTap: () => context.go(AppRoutes.childrenLearning),
                  ),
                  // [sim_room_entry_20261203] 별관 학습소 옆 시뮬레이션 룸 입구
                  LobbySimRoomButton(
                    viewport: viewport,
                    safePadding: pad,
                    onTap: () => Navigator.of(context).push(SocialSimRoomScreen.route()),
                  ),
                  LobbyEntranceExamButton(
                    viewport: viewport,
                    safePadding: pad,
                    onTap: () {
                      final currentGrade = ref
                          .read(learnerGradeRepositoryProvider)
                          .load();
                      openEntranceExamEntry(context, grade: currentGrade);
                    },
                  ),
                  Positioned.fromRect(
                    rect: slot,
                    child: LobbyProfileChip(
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
                  ),
                  Positioned(
                    top: pad.top + 6,
                    right: lobbyHudRightInset(context),
                    child: LobbyStarStatusRow(
                      remainingHiddenStars: _remainingHiddenStars,
                    ),
                  ),
                  Positioned(
                    right: lobbyHudRightInset(context),
                    // 위쪽은 별 잔액 바 아래 숨은 별 배지(대략 pad.top+68까지)보다 아래에서 시작하게 막아,
                    // 낮은 가로 화면에서 도크가 배지와 겹치면 도크가 살짝 줄어든다.
                    top: pad.top + 76,
                    bottom: pad.bottom + 64,
                    child: LobbyRightDock(
                      inboxCount: inboxCounts.inbox,
                      connectCount: inboxCounts.connect,
                      isTeacher: isTeacher,
                      onOpenSocialTab: (tab) {
                        context.push(ProgressFriendsTabs.path(tab)).then((_) {
                          if (mounted) {
                            ref.invalidate(inboxNotificationCountsProvider);
                          }
                        });
                      },
                      onOpenDuel: () => context.go(AppRoutes.duel),
                      onOpenSettings: () => showSettingsSheet(context),
                    ),
                  ),
                  Positioned(
                    right: lobbyHudRightInset(context),
                    bottom: pad.bottom + 8,
                    child: LobbyFloorTravel(
                      current: LobbyPlaceId.floor1,
                      onTravel: (place) => navigateLobbyPlace(context, place),
                    ),
                  ),
                  if (isDeveloper)
                    Positioned(
                      left: pad.left + 8,
                      top: pad.top + 70,
                      child: SchoolLobbyPreviewEntry(
                        prefs: ref.watch(sharedPreferencesProvider),
                        onOpen: _openSchoolLobbyPreview,
                      ),
                    ),
                  if (isDeveloper)
                    Positioned(
                      left: pad.left + 8,
                      top: pad.top + 126,
                      child: const DeveloperGuardianPreviewEntry(),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _openHorong() {
    final grade = ref.read(learnerGradeRepositoryProvider).load();
    final storyUnlocked = ref
        .read(entranceExamControllerProvider)
        .storyEpisode1Unlocked;
    if (!storyUnlocked) {
      openEntranceExamEntry(context, grade: grade);
      return;
    }
    final orbBalance = ref.read(horongOrbControllerProvider).balance;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return Dialog(
          key: const ValueKey('horong-entry-dialog'),
          backgroundColor: const Color(0xFFFFF9EC),
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Color(0xFFD4BE91), width: 1.5),
            borderRadius: BorderRadius.circular(22),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '어디로 갈까요?',
                    style: TextStyle(
                      color: Color(0xFF2F2A21),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '입학 진단을 이어 가거나 열린 이야기를 볼 수 있어요.',
                    style: TextStyle(color: Color(0xFF665D4D), height: 1.4),
                  ),
                  const SizedBox(height: 18),
                  _HorongEntryCard(
                    key: const ValueKey('horong-entry-application'),
                    icon: Icons.edit_note,
                    title: '입학 원서',
                    subtitle: '과목 진단과 입학 이야기를 이어 가요',
                    accent: const Color(0xFF176C78),
                    background: const Color(0xFFE4F4F2),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      openEntranceExamEntry(context, grade: grade);
                    },
                  ),
                  const SizedBox(height: 12),
                  _HorongEntryCard(
                    key: const ValueKey('horong-entry-story'),
                    icon: Icons.auto_stories_outlined,
                    title: '호롱 이야기',
                    subtitle:
                        '새 장면마다 호롱의 구슬 ${HorongOrbCosts.storyScene}개 · 지금 $orbBalance개',
                    accent: const Color(0xFF9A531D),
                    background: const Color(0xFFFFECD6),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const EntranceStoryEpisode1Screen(),
                        ),
                      );
                    },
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

class _HorongEntryCard extends StatelessWidget {
  const _HorongEntryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: accent.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(icon, color: accent, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF403A31),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: accent),
            ],
          ),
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
  });

  final String label;
  final String route;
  final Rect hit;
  final Rect plaque;
}

const _lobbyDoors = [
  _LobbyDoor(
    label: '국어학습실',
    route: AppRoutes.classroomKorean,
    hit: Rect.fromLTRB(0.276, 0.218, 0.388, 0.685),
    plaque: Rect.fromLTRB(0.268, 0.168, 0.378, 0.215),
  ),
  _LobbyDoor(
    label: '수학학습실',
    route: AppRoutes.classroomMath,
    hit: Rect.fromLTRB(0.442, 0.218, 0.578, 0.685),
    plaque: Rect.fromLTRB(0.448, 0.168, 0.572, 0.215),
  ),
  _LobbyDoor(
    label: '영어학습실',
    route: AppRoutes.classroomEnglish,
    hit: Rect.fromLTRB(0.628, 0.218, 0.758, 0.685),
    plaque: Rect.fromLTRB(0.638, 0.168, 0.752, 0.215),
  ),
];

class _LobbyDoorHotspot extends StatelessWidget {
  const _LobbyDoorHotspot({
    required this.painted,
    required this.door,
    required this.onTap,
  });

  final Rect painted;
  final _LobbyDoor door;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hit = mapLobbyCoverRect(painted, door.hit);
    final plaque = mapLobbyCoverRect(painted, door.plaque);
    return Stack(
      children: [
        Positioned.fromRect(
          rect: plaque,
          child: IgnorePointer(child: LobbyDoorPlaqueLabel(label: door.label)),
        ),
        Positioned.fromRect(
          rect: hit,
          child: HubTapObject(
            enabled: true,
            haptic: HubHapticKind.medium,
            onTap: onTap,
            child: Semantics(
              button: true,
              label: door.label,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ],
    );
  }
}

class _LobbyObjectHotspot extends StatelessWidget {
  const _LobbyObjectHotspot({
    required this.painted,
    required this.hit,
    required this.label,
    required this.onTap,
    required this.enabled,
    this.semanticLabel,
    this.tapKey,
    this.badgeCount = 0,
  });

  final Rect painted;
  final Rect hit;
  final String label;
  final String? semanticLabel;
  final VoidCallback onTap;
  final bool enabled;
  final Key? tapKey;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final mapped = mapLobbyCoverRect(painted, hit);
    const badgePad = 8.0;
    final showBadge = badgeCount > 0;
    final padded = showBadge
        ? Rect.fromLTRB(
            mapped.left,
            mapped.top - badgePad,
            mapped.right,
            mapped.bottom,
          )
        : mapped;
    final children = <Widget>[
      Positioned.fromRect(
        rect: padded,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: showBadge ? badgePad : 0,
              bottom: 0,
              child: HubTapObject(
                key: tapKey,
                enabled: enabled,
                haptic: HubHapticKind.selection,
                onTap: onTap,
                child: Semantics(
                  button: true,
                  label: semanticLabel ?? label,
                  child: const SizedBox.expand(),
                ),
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
      ),
    ];
    return Stack(children: children);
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
  });

  final Size viewport;
  final Alignment align;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final side = math.min(viewport.width, viewport.height);
    final w = side * 0.16;
    final h = side * 0.13;
    final padX = viewport.width * 0.02;
    final padY = viewport.height * 0.04;
    final left = align.x >= 0 ? viewport.width - padX - w : padX;
    final top = align.y >= 0 ? viewport.height - padY - h : padY;
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: LobbyChromeButton(
        enabled: enabled,
        haptic: HubHapticKind.selection,
        icon: icon,
        label: label,
        expandColumn: true,
        padding: EdgeInsets.symmetric(horizontal: w * 0.08, vertical: h * 0.08),
        onTap: onTap,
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
