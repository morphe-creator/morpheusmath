import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/layout/app_safe_viewport.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_free_plays.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_effects.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_widgets.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_tile_upgrade_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_cute_motion.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_lobby_screen.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

/// 4층 블록게임 허브(예전 이름 「휴게실」). 시작 설정창을 페이지로 나눈 첫 페이지.
///
/// - 첫 페이지 「어떻게 놀까요?」: 큰 카드 「혼자하기」 · 「같이하기」 · 「능력치 강화」.
///   오른쪽 위 작은 버튼 「게임 정보」 · 「랭킹」 · 「기록·재화 안내」로 예전 허브의 기록·재화·랭킹판·하는 방법을
///   팝업으로 그대로 볼 수 있다(앱바에는 별빛 파편 · 호롱의 구슬 잔액).
/// - 「혼자하기」([LoungeBlockSoloScreen]): 블록깨기 · 무한 모드 / 스피드 모드 · 3분 / 호롱이와 대결(Lv.1~10),
///   아래 「내 정보」와 「능력치 강화」 바로가기.
/// - 「같이하기」: 대전 로비([LoungePvpLobbyScreen])의 같이하기 페이지.
///
/// **호롱의 구슬 = 플레이 입장용**, **별빛 파편 = 능력치 강화 재료**. 게임 규칙·입장 비용은 바꾸지 않았다.

const _kTogether = Color(0xFF5FD0A8);

/// 「혼자하기」 페이지를 연다.
Future<void> openLoungeBlockSoloScreen(BuildContext context) =>
    Navigator.of(context).push(
      pvpCuteRoute<void>(
        settings: const ViewportRouteSettings(
          backgroundColor: LoungeBlockPalette.bg,
        ),
        builder: (_) => const LoungeBlockSoloScreen(),
      ),
    );

/// 「호롱이와 대결」 단계 페이지를 연다.
Future<void> openLoungePvpHorong(BuildContext context) =>
    Navigator.of(context).push(
      pvpCuteRoute<void>(
        settings: const ViewportRouteSettings(
          backgroundColor: LoungeBlockPalette.bg,
        ),
        builder: (_) => const LoungePvpLobbyScreen(
          initialSettings: PvpMatchSettings(mode: PvpMatchMode.practiceAi),
        ),
      ),
    );

Widget _appBarChipButton({
  required Key key,
  required IconData icon,
  required String label,
  required VoidCallback onPressed,
  bool compact = false,
}) => Padding(
  padding: const EdgeInsets.only(right: 6),
  child: Center(
    child: compact
        ? IconButton(
            key: key,
            tooltip: label,
            onPressed: onPressed,
            visualDensity: VisualDensity.compact,
            icon: Icon(icon, size: 20, color: LoungeBlockPalette.ink),
          )
        : OutlinedButton.icon(
            key: key,
            onPressed: onPressed,
            icon: Icon(icon, size: 17),
            label: Text(label),
            style: OutlinedButton.styleFrom(
              foregroundColor: LoungeBlockPalette.ink,
              side: const BorderSide(color: LoungeBlockPalette.line),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
  ),
);

/// 게임 규칙·장애물·스킬 게이지·강화 효과·장착 스킬 상세를 팝업으로 보여 준다.
Future<void> showLoungeBlockGameInfo(
  BuildContext context, {
  required LoungeBlockUpgradeLevels levels,
  required LoungeSkillLoadout skills,
}) {
  return showDialog<void>(
    context: context,
    animationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 280),
      reverseDuration: Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
    ),
    builder: (ctx) => Dialog(
      key: const ValueKey('lounge-hub-info-dialog'),
      backgroundColor: LoungeBlockPalette.panel,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: LoungeBlockPalette.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: LoungeBlockPalette.accent,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '블록깨기 게임 정보',
                      style: TextStyle(
                        color: LoungeBlockPalette.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('lounge-hub-info-close'),
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: LoungeBlockPalette.soft,
                    ),
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(right: 8, bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _InfoSection(
                        icon: Icons.grid_view_rounded,
                        title: '게임 방법',
                        lines: [
                          '같은 색 블록을 4칸 이상 이어 붙이면 깨져요.',
                          '색은 처음 3가지로 시작하고, 10,000점부터 4가지, 30,000점부터 5가지가 나와요.',
                          '놓을 때마다 연달아 깨면 콤보 점수가 쑥쑥 올라가요.',
                          '놓을 곳이 없고 바꾸기도 다 쓰면 한 판이 끝나요.',
                        ],
                      ),
                      const _InfoSection(
                        icon: Icons.landscape_rounded,
                        title: '장애물',
                        lines: [
                          '바위: 옆에서 한 번 깨지면 부서져요.',
                          '강철: 첫 번째에 금이 가고, 두 번째에 부서져요.',
                          '판이 길어질수록 장애물이 더 자주, 더 많이 나오고 강철 비율도 높아져요.',
                        ],
                      ),
                      const _InfoSection(
                        icon: Icons.bolt_rounded,
                        title: '스킬 게이지',
                        lines: [
                          '직접 놓아서 깬 블록만 게이지를 채워요(스킬로 깬 칸은 제외).',
                          '게이지는 1~3단계까지 모이고, 스킬을 쓰면 모은 단계를 모두 써서 더 크게 터져요.',
                        ],
                      ),
                      _InfoSection(
                        icon: Icons.auto_awesome_rounded,
                        title: '강화 효과',
                        lines: [
                          for (final u in LoungeBlockUpgrade.values)
                            '${u.title} Lv.${levels.of(u)} · ${u.effectLabel(levels.of(u))}',
                        ],
                      ),
                      _InfoSection(
                        icon: Icons.stars_rounded,
                        title: '장착 스킬',
                        lines: skills.equippedSkills.isEmpty
                            ? const ['아직 장착한 스킬이 없어요. 강화 페이지의 스킬 탭에서 골라요.']
                            : [
                                for (final s in skills.equippedSkills)
                                  '${s.kind.title} Lv.${s.level} · ${s.kind.levelSummary(s.level)}',
                              ],
                      ),
                    ],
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

/// 예전 허브 왼쪽 카드의 기록·재화·장착 스킬·재화 안내·하는 방법·강화 현황을 한 팝업으로 모아 보여 준다.
Future<void> showLoungeBlockHubSummary(BuildContext context) {
  return showDialog<void>(
    context: context,
    animationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 280),
      reverseDuration: Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
    ),
    builder: (ctx) => const Dialog(
      key: ValueKey('lounge-hub-summary-dialog'),
      backgroundColor: LoungeBlockPalette.panel,
      insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: _HubSummaryBody(),
    ),
  );
}

class _HubSummaryBody extends ConsumerWidget {
  const _HubSummaryBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(horongOrbControllerProvider).balance;
    final shards = ref.watch(starlightShardControllerProvider).balance;
    final levels = ref.watch(loungeBlockUpgradeControllerProvider);
    final skills = ref.watch(loungeSkillControllerProvider);
    final best = ref.watch(loungeBlockRankingRepositoryProvider).myBestScore;
    final adminFree = ref.watch(horongOrbAdminBypassProvider);
    final player = loungeBlockPlayerFrom(
      ref.watch(sharedPreferencesProvider),
      ref.watch(profileRepositoryProvider),
      signedInUid: ref.watch(loungeBlockSignedInUidProvider),
    );
    final upgradeTotal = LoungeBlockUpgrade.values.fold(
      0,
      (a, u) => a + levels.of(u),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                LoungeBlockProfileAvatar.player(
                  player,
                  key: const ValueKey('lounge-hub-profile-photo'),
                  height: 44,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '기록·재화 안내',
                        style: TextStyle(
                          color: LoungeBlockPalette.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${player.name}의 최고 점수 ${formatLoungeScore(best)}점',
                        key: const ValueKey('lounge-hub-best'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: LoungeBlockPalette.accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const ValueKey('lounge-hub-summary-close'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: LoungeBlockPalette.soft,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            key: const ValueKey('lounge-hub-stat-best'),
                            icon: Icons.emoji_events_rounded,
                            label: '최고 점수',
                            value: '${formatLoungeScore(best)}점',
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _StatTile(
                            key: const ValueKey('lounge-hub-stat-orbs'),
                            icon: Icons.circle,
                            label: '입장용 구슬',
                            value: adminFree ? '$balance개 · 무료' : '$balance개',
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _StatTile(
                            key: const ValueKey('lounge-hub-stat-shards'),
                            icon: Icons.auto_awesome_rounded,
                            label: '강화용 파편',
                            value: '$shards개',
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _StatTile(
                            key: const ValueKey('lounge-hub-stat-upgrades'),
                            icon: Icons.auto_awesome_rounded,
                            label: '강화 합계',
                            value: 'Lv.$upgradeTotal',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _SkillRow(skills: skills),
                    const SizedBox(height: 8),
                    const _OrbGuidePanel(key: ValueKey('lounge-hub-orb-guide')),
                    const SizedBox(height: 8),
                    const _HowToPanel(key: ValueKey('lounge-hub-howto')),
                    const SizedBox(height: 8),
                    _UpgradeStatusPanel(
                      key: const ValueKey('lounge-hub-upgrades'),
                      levels: levels,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 장착 스킬을 한 줄로(넘치면 옆으로 밀어 본다).
class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.skills});

  final LoungeSkillLoadout skills;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        key: const ValueKey('lounge-hub-skills'),
        children: [
          const Text(
            '장착 스킬',
            style: TextStyle(
              color: LoungeBlockPalette.soft,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 6),
          if (skills.equippedSkills.isEmpty)
            const Text(
              '없음 (능력치 강화에서 장착해요)',
              style: TextStyle(color: LoungeBlockPalette.soft, fontSize: 12),
            ),
          for (final s in skills.equippedSkills)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Chip(
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: const Color(0xFF1B1538),
                side: BorderSide(color: LoungeSkillVisuals.colorOf(s.kind)),
                avatar: Icon(
                  LoungeSkillVisuals.iconOf(s.kind),
                  size: 16,
                  color: LoungeSkillVisuals.colorOf(s.kind),
                ),
                label: Text(
                  '${s.kind.title} Lv.${s.level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 블록게임 첫 페이지: 「어떻게 놀까요?」 혼자하기 · 같이하기 · 능력치 강화.
class LoungeScreen extends ConsumerWidget {
  const LoungeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final levels = ref.watch(loungeBlockUpgradeControllerProvider);
    final skills = ref.watch(loungeSkillControllerProvider);
    // 좁은 화면·큰 글자에서는 작은 버튼을 아이콘만으로 줄여 앱바가 넘치지 않게 한다.
    final compactBar =
        MediaQuery.sizeOf(context).width < 1000 ||
        MediaQuery.textScalerOf(context).scale(13) > 14.5;
    return Scaffold(
      backgroundColor: LoungeBlockPalette.bg,
      appBar: AppBar(
        backgroundColor: LoungeBlockPalette.bar,
        foregroundColor: LoungeBlockPalette.ink,
        title: const Text('블록게임'),
        actions: [
          _appBarChipButton(
            key: const ValueKey('lounge-hub-info'),
            icon: Icons.info_outline_rounded,
            label: '게임 정보',
            compact: compactBar,
            onPressed: () => showLoungeBlockGameInfo(
              context,
              levels: levels,
              skills: skills,
            ),
          ),
          _appBarChipButton(
            key: const ValueKey('lounge-hub-ranking-open'),
            icon: Icons.leaderboard_rounded,
            label: '랭킹',
            compact: compactBar,
            onPressed: () => showLoungeBlockRankingDialog(context),
          ),
          _appBarChipButton(
            key: const ValueKey('lounge-hub-summary-open'),
            icon: Icons.receipt_long_rounded,
            label: '기록·재화 안내',
            compact: compactBar,
            onPressed: () => showLoungeBlockHubSummary(context),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: _ShardChip()),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LoungeOrbChip()),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          key: const ValueKey('lounge-block-card'),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PvpPopIn(
                slideFrom: Offset(0, -0.3),
                child: Text(
                  '어떻게 놀까요?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: LoungeBlockPalette.ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: PvpPopIn(
                        delay: const Duration(milliseconds: 0),
                        child: _MenuCard(
                          key: const ValueKey('lounge-block-solo-open'),
                          icon: Icons.grid_view_rounded,
                          color: LoungeBlockPalette.accent,
                          title: '혼자하기',
                          lines: const [
                            '블록깨기 · 무한 모드',
                            '스피드 모드 · 3분',
                            '호롱이와 대결 Lv.1~10',
                          ],
                          onTap: () => openLoungeBlockSoloScreen(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: PvpPopIn(
                        delay: const Duration(milliseconds: 70),
                        child: _MenuCard(
                          key: const ValueKey('lounge-block-pvp-open'),
                          icon: Icons.people_alt_rounded,
                          color: _kTogether,
                          title: '같이하기',
                          lines: const ['친구와 1:1 대전', '친구 8인 토너먼트'],
                          onTap: () => openLoungePvpLobby(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: PvpPopIn(
                        delay: const Duration(milliseconds: 140),
                        child: _MenuCard(
                          key: const ValueKey('lounge-block-upgrade-open'),
                          icon: Icons.auto_awesome_rounded,
                          color: const Color(0xFFE8C9A0),
                          title: '능력치 강화',
                          lines: const ['능력치 6종 · 스킬 장착', '별빛 파편으로 강화'],
                          onTap: () => openLoungeTileUpgradeScreen(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 첫 페이지의 큰 선택 카드.
class _MenuCard extends StatelessWidget {
  const _MenuCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.lines,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final List<String> lines;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PvpPressBounce(
      pressedScale: 0.95,
      child: Semantics(
        button: true,
        label: title,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4A3220), Color(0xFF2E2116)],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: color.withValues(alpha: 0.75),
                  width: 1.8,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black.withValues(alpha: 0.25),
                                  border: Border.all(color: color, width: 2),
                                ),
                                child: Icon(icon, size: 38, color: color),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                title,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (final l in lines)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    l,
                                    style: const TextStyle(
                                      color: LoungeBlockPalette.soft,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Text(
                      '눌러서 들어가기 ›',
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 「혼자하기」 페이지: 무한 모드 · 스피드 모드 · 호롱이와 대결 + 아래 내 정보·강화 바로가기.
class LoungeBlockSoloScreen extends ConsumerWidget {
  const LoungeBlockSoloScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(horongOrbControllerProvider).balance;
    final levels = ref.watch(loungeBlockUpgradeControllerProvider);
    final skills = ref.watch(loungeSkillControllerProvider);
    final best = ref.watch(loungeBlockRankingRepositoryProvider).myBestScore;
    final adminFree = ref.watch(horongOrbAdminBypassProvider);
    final freeRemaining = ref.watch(loungeBlockFreePlaysRemainingProvider);
    final enough =
        adminFree || freeRemaining > 0 || balance >= HorongOrbCosts.loungePlay;
    final upgradeTotal = LoungeBlockUpgrade.values.fold(
      0,
      (a, u) => a + levels.of(u),
    );
    final costText = adminFree
        ? '개발자 무료'
        : (freeRemaining > 0 ? '무료 횟수 먼저' : '구슬 1개');
    return Scaffold(
      backgroundColor: LoungeBlockPalette.bg,
      appBar: AppBar(
        backgroundColor: LoungeBlockPalette.bar,
        foregroundColor: LoungeBlockPalette.ink,
        title: Row(
          children: [
            const Text('혼자하기'),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                '블록게임 › 혼자하기',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: LoungeBlockPalette.soft.withValues(alpha: 0.9),
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: Text(
              '최고 ${formatLoungeScore(best)}점',
              style: const TextStyle(
                color: LoungeBlockPalette.soft,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LoungeOrbChip()),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!adminFree && freeRemaining > 0) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: LoungeBlockFreePlaysPill(remaining: freeRemaining),
                ),
                const SizedBox(height: 8),
              ],
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _SoloModeCard(
                        previewKey: const ValueKey(
                          'lounge-solo-preview-endless',
                        ),
                        preview: const SizedBox(
                          width: 104,
                          height: 104,
                          child: CustomPaint(painter: _MiniBoardPainter()),
                        ),
                        color: LoungeBlockPalette.accent,
                        title: '블록깨기 · 무한 모드',
                        lines: ['내 강화·스킬 반영', costText],
                        buttonKey: const ValueKey('lounge-block-start'),
                        buttonLabel: '시작',
                        filled: true,
                        enabledLook: enough,
                        onPressed: () => startLoungeBlockRun(context, ref),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _SoloModeCard(
                        previewKey: const ValueKey('lounge-solo-preview-speed'),
                        preview: const _SpeedPreview(),
                        color: LoungeBlockPalette.ink,
                        title: '스피드 모드 · 3분',
                        lines: ['마지막 30초 점수 ×2', costText],
                        buttonKey: const ValueKey('lounge-block-speed-open'),
                        buttonLabel: '시작',
                        filled: false,
                        enabledLook: enough,
                        onPressed: () =>
                            startLoungeBlockRun(context, ref, speedMode: true),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _SoloModeCard(
                        previewKey: const ValueKey(
                          'lounge-solo-preview-horong',
                        ),
                        preview: const _HorongPreview(),
                        color: _kTogether,
                        title: '호롱이와 대결',
                        lines: const ['Lv.1~10 단계 도전', '무료 · 표준 스펙'],
                        buttonKey: const ValueKey('lounge-solo-horong-open'),
                        buttonLabel: '단계 고르기 ›',
                        filled: false,
                        enabledLook: true,
                        onPressed: () => openLoungePvpHorong(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (!enough)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    '구슬은 오늘의 미션(매일학습하기 3회 완료 2개 · 오답복습하기 1개)과 영어단어 S등급(내 학년 기준, 첫 달성 1개)으로 받아요. 입장에만 써요.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LoungeBlockPalette.soft,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Container(
                key: const ValueKey('lounge-solo-myinfo'),
                padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                decoration: _kPanelDecoration,
                child: Row(
                  children: [
                    const Text(
                      '내 정보',
                      style: TextStyle(
                        color: LoungeBlockPalette.accent,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '강화 합계 Lv.$upgradeTotal · 장착 스킬 ${skills.equippedSkills.length}개 · 최고 ${formatLoungeScore(best)}점',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: LoungeBlockPalette.soft,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('lounge-solo-summary-open'),
                      onPressed: () => showLoungeBlockHubSummary(context),
                      child: const Text(
                        '기록 보기 ›',
                        style: TextStyle(
                          color: LoungeBlockPalette.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    OutlinedButton.icon(
                      key: const ValueKey('lounge-solo-upgrade-open'),
                      onPressed: () => openLoungeTileUpgradeScreen(context),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                      label: const Text('능력치 강화'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LoungeBlockPalette.ink,
                        side: const BorderSide(
                          color: LoungeBlockPalette.accent,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoloModeCard extends StatelessWidget {
  const _SoloModeCard({
    required this.previewKey,
    required this.preview,
    required this.color,
    required this.title,
    required this.lines,
    required this.buttonKey,
    required this.buttonLabel,
    required this.filled,
    required this.enabledLook,
    required this.onPressed,
  });

  final Key previewKey;
  final Widget preview;
  final Color color;
  final String title;
  final List<String> lines;
  final Key buttonKey;
  final String buttonLabel;
  final bool filled;
  final bool enabledLook;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final buttonStyle = filled
        ? FilledButton.styleFrom(
            backgroundColor: enabledLook
                ? LoungeBlockPalette.accent
                : const Color(0xFF8A7A5E),
            foregroundColor: LoungeBlockPalette.bg,
            padding: const EdgeInsets.symmetric(vertical: 9),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          )
        : OutlinedButton.styleFrom(
            foregroundColor: LoungeBlockPalette.ink,
            side: BorderSide(color: color.withValues(alpha: 0.8)),
            padding: const EdgeInsets.symmetric(vertical: 9),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          );
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: LoungeBlockPalette.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: filled
              ? LoungeBlockPalette.accent.withValues(alpha: 0.8)
              : LoungeBlockPalette.line,
          width: filled ? 1.8 : 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  key: previewKey,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A130D),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: LoungeBlockPalette.line),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(fit: BoxFit.contain, child: preview),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          for (final l in lines)
            Text(
              l,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: LoungeBlockPalette.soft,
                fontSize: 12.5,
              ),
            ),
          const SizedBox(height: 6),
          if (filled)
            FilledButton(
              key: buttonKey,
              onPressed: onPressed,
              style: buttonStyle,
              child: Text(buttonLabel),
            )
          else
            OutlinedButton(
              key: buttonKey,
              onPressed: onPressed,
              style: buttonStyle,
              child: Text(buttonLabel),
            ),
        ],
      ),
    );
  }
}

class _SpeedPreview extends StatelessWidget {
  const _SpeedPreview();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 160,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_rounded, size: 40, color: LoungeBlockPalette.accent),
          SizedBox(height: 4),
          Text(
            '3:00',
            style: TextStyle(
              color: LoungeBlockPalette.ink,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _HorongPreview extends StatelessWidget {
  const _HorongPreview();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _kTogether, width: 2),
            ),
            child: const Icon(
              Icons.smart_toy_rounded,
              color: _kTogether,
              size: 28,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Lv.1 ~ Lv.10',
            style: TextStyle(
              color: LoungeBlockPalette.ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LoungeBlockPalette.line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: LoungeBlockPalette.accent),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: const TextStyle(
                      color: LoungeBlockPalette.soft,
                      fontSize: 10.5,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: LoungeBlockPalette.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    required this.icon,
    required this.title,
    required this.lines,
  });

  final IconData icon;
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: LoungeBlockPalette.accent),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  color: LoungeBlockPalette.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(left: 22, top: 2),
              child: Text(
                '· $l',
                style: const TextStyle(
                  color: LoungeBlockPalette.soft,
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

const _kPanelDecoration = BoxDecoration(
  color: Color(0x5A24180F),
  borderRadius: BorderRadius.all(Radius.circular(12)),
  border: Border.fromBorderSide(BorderSide(color: LoungeBlockPalette.line)),
);

class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: LoungeBlockPalette.accent),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: LoungeBlockPalette.ink,
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

/// 「이렇게 해요」: 8×8 보드 미리보기와 세 줄 요약. 자세한 규칙은 「게임 정보」 팝업.
class _HowToPanel extends StatelessWidget {
  const _HowToPanel({super.key});

  static const _steps = [
    ('1', '손패 3개 중 하나를 끌어 판에 놓아요.'),
    ('2', '같은 색을 4칸 이상 이어 붙이면 깨져요.'),
    ('3', '연달아 깨면 콤보! 스킬 게이지도 차올라요.'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _kPanelDecoration,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _PanelTitle(Icons.grid_view_rounded, '이렇게 해요'),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(
                  key: ValueKey('lounge-hub-board-preview'),
                  width: 104,
                  height: 104,
                  child: CustomPaint(painter: _MiniBoardPainter()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (n, t) in _steps)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: LoungeBlockPalette.accent,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  n,
                                  style: const TextStyle(
                                    color: LoungeBlockPalette.bg,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  t,
                                  style: const TextStyle(
                                    color: LoungeBlockPalette.soft,
                                    fontSize: 12.5,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 게임 보드와 같은 색으로 그린 8×8 미리보기(같은 색 덩어리 하나가 빛나요).
class _MiniBoardPainter extends CustomPainter {
  const _MiniBoardPainter();

  static const _rows = [
    '........',
    '........',
    '...3....',
    '..33.4..',
    '1133.44.',
    '11S2.4.2',
    '3122.222',
    '33121123',
  ];
  static const _colors = {
    '1': Color(0xFFE05A47),
    '2': Color(0xFFF2C14E),
    '3': Color(0xFF4CAF7A),
    '4': Color(0xFF3D7DD8),
    'S': Color(0xFF7D7468),
  };
  static const _glow = {(4, 0), (4, 1), (5, 0), (5, 1), (6, 1)};

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 8;
    final bg = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(8),
    );
    canvas.drawRRect(bg, Paint()..color = const Color(0xFF1A130D));
    for (var y = 0; y < 8; y++) {
      for (var x = 0; x < 8; x++) {
        final c = _colors[_rows[y][x]];
        final r = Rect.fromLTWH(
          x * cell + 1.2,
          y * cell + 1.2,
          cell - 2.4,
          cell - 2.4,
        );
        final rr = RRect.fromRectAndRadius(r, const Radius.circular(3));
        canvas.drawRRect(rr, Paint()..color = c ?? const Color(0xFF2B2017));
        if (_glow.contains((y, x))) {
          canvas.drawRRect(
            rr,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8
              ..color = const Color(0xFFFFF3C4),
          );
        }
      }
    }
    canvas.drawRRect(
      bg,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = LoungeBlockPalette.line,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 「내 강화 현황」: 능력치 강화 6종의 단계(●○)와 지금 받는 효과.
class _UpgradeStatusPanel extends StatelessWidget {
  const _UpgradeStatusPanel({super.key, required this.levels});

  final LoungeBlockUpgradeLevels levels;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _kPanelDecoration,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _PanelTitle(Icons.auto_awesome_rounded, '내 강화 현황'),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, c) {
                const gap = 6.0;
                final cols = c.maxWidth >= 430 ? 3 : 2;
                final w = (c.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final u in LoungeBlockUpgrade.values)
                      SizedBox(
                        width: w,
                        child: _UpgradeChip(
                          key: ValueKey('lounge-hub-up-${u.id}'),
                          upgrade: u,
                          level: levels.of(u),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _UpgradeChip extends StatelessWidget {
  const _UpgradeChip({super.key, required this.upgrade, required this.level});

  final LoungeBlockUpgrade upgrade;
  final int level;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LoungeBlockPalette.panelSoft.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              upgrade.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: LoungeBlockPalette.ink,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                for (var i = 0; i < LoungeBlockUpgradeRules.maxLevel; i++)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < level
                          ? LoungeBlockPalette.accent
                          : Colors.transparent,
                      border: Border.all(
                        color: i < level
                            ? LoungeBlockPalette.accent
                            : LoungeBlockPalette.line,
                      ),
                    ),
                  ),
                const Spacer(),
                Text(
                  'Lv.$level',
                  style: const TextStyle(
                    color: LoungeBlockPalette.soft,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              upgrade.effectLabel(level),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: LoungeBlockPalette.soft,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 「재화 안내」: 호롱의 구슬(플레이 입장용)과 별빛 파편(능력치 강화 재료)을 구분해 어디서 받는지 보여 준다.
/// 넓으면 두 칸(구슬 | 별빛 파편)으로, 좁으면 위아래로 놓는다.
class _OrbGuidePanel extends StatelessWidget {
  const _OrbGuidePanel({super.key});

  static const _bodyStyle = TextStyle(
    color: LoungeBlockPalette.soft,
    fontSize: 12,
    height: 1.4,
  );

  Widget _col(
    IconData icon,
    Color color,
    String title,
    String body,
    String bodyKey,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(body, key: ValueKey(bodyKey), style: _bodyStyle),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final orb = _col(
      Icons.circle,
      LoungeBlockPalette.orb,
      '호롱의 구슬 · 입장용',
      '게임에 입장할 때만 써요. 오늘의 미션과 영어단어 S등급으로 받고, 처음 3판은 무료예요.',
      'lounge-hub-orb-guide-orb',
    );
    final shard = _col(
      Icons.auto_awesome_rounded,
      const Color(0xFF7CE7FF),
      '별빛 파편 · 강화 재료',
      '각 과목 기본 문제를 풀면 랜덤으로 나와요. 기본 문제에서 높은 등급을 받을수록 별빛 파편이 더 잘 나와요. '
          '「능력치 강화」와 시뮬레이션 게임 강화에 함께 써요.',
      'lounge-hub-orb-guide-shard',
    );
    return DecoratedBox(
      decoration: _kPanelDecoration,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth >= 520) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: orb),
                  const SizedBox(width: 14),
                  Expanded(child: shard),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [orb, const SizedBox(height: 8), shard],
            );
          },
        ),
      ),
    );
  }
}

/// 앱바의 별빛 파편 칩(호롱의 구슬 칩 옆).
class _ShardChip extends ConsumerWidget {
  const _ShardChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(starlightShardControllerProvider).balance;
    return Semantics(
      label: '별빛 파편 $balance개',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: const Color(0xFF7CE7FF).withValues(alpha: 0.7),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 15,
                color: Color(0xFF7CE7FF),
              ),
              const SizedBox(width: 6),
              Text(
                '별빛 파편 $balance',
                key: const ValueKey('lounge-shard-balance'),
                style: const TextStyle(
                  color: LoungeBlockPalette.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
