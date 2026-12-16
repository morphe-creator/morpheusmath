import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_lobby_screen.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

/// 4층 블록게임 허브(예전 이름 「휴게실」). **호롱의 구슬 = 플레이 입장용**으로 블록깨기(무한 모드)를
/// 한 판씩 즐기고, **별빛 파편 = 능력치 강화 재료**(각 과목 기본 문제를 풀면 랜덤 획득 · 높은 등급일수록 잘 나옴)로
/// 「능력치 강화」 페이지에서 강화하며 랭킹보드에 도전한다.
/// 왼쪽: 내 기록·구슬·별빛 파편·장착 스킬·하는 방법(보드 미리보기)·강화 현황 + 시작/강화 버튼. 오른쪽: 무한 모드 랭킹.
class LoungeScreen extends ConsumerWidget {
  const LoungeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(horongOrbControllerProvider).balance;
    final shards = ref.watch(starlightShardControllerProvider).balance;
    final levels = ref.watch(loungeBlockUpgradeControllerProvider);
    final skills = ref.watch(loungeSkillControllerProvider);
    final rankingRepo = ref.watch(loungeBlockRankingRepositoryProvider);
    final revision = ref.watch(loungeBlockRankingRevisionProvider);
    final player = loungeBlockPlayerFrom(
      ref.watch(sharedPreferencesProvider),
      ref.watch(profileRepositoryProvider),
      signedInUid: ref.watch(loungeBlockSignedInUidProvider),
    );
    return Scaffold(
      backgroundColor: LoungeBlockPalette.bg,
      appBar: AppBar(
        backgroundColor: LoungeBlockPalette.bar,
        foregroundColor: LoungeBlockPalette.ink,
        title: const Text('블록게임'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: _ShardChip()),
          ),
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LoungeOrbChip()),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 11,
                child: _GameCard(
                  player: player,
                  best: rankingRepo.myBestScore,
                  balance: balance,
                  shards: shards,
                  levels: levels,
                  skills: skills,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 9,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: LoungeBlockPalette.panel,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: LoungeBlockPalette.line),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                    child: LoungeBlockRankingBoard(
                      key: ValueKey('lounge-hub-ranking-$revision'),
                      limit: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameCard extends ConsumerWidget {
  const _GameCard({
    required this.player,
    required this.best,
    required this.balance,
    required this.shards,
    required this.levels,
    required this.skills,
  });

  final LoungeBlockPlayer player;
  final int best;
  final int balance;
  final int shards;
  final LoungeBlockUpgradeLevels levels;
  final LoungeSkillLoadout skills;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminFree = ref.watch(horongOrbAdminBypassProvider);
    final freeRemaining = ref.watch(loungeBlockFreePlaysRemainingProvider);
    final enough =
        adminFree || freeRemaining > 0 || balance >= HorongOrbCosts.loungePlay;
    final upgradeTotal = LoungeBlockUpgrade.values.fold(
      0,
      (a, u) => a + levels.of(u),
    );
    return DecoratedBox(
      key: const ValueKey('lounge-block-card'),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A3220), Color(0xFF2E2116)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: LoungeBlockPalette.accent.withValues(alpha: 0.6),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        // 시작·강화 버튼은 항상 카드 아래에 고정해 스크롤 없이 보이게 하고,
        // 위쪽 요약만 아주 작은 화면에서 스크롤로 넘친 부분을 받는다.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(context),
                    const SizedBox(height: 10),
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
                    _skillRow(),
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
            const SizedBox(height: 10),
            _buttons(
              context,
              ref,
              adminFree: adminFree,
              freeRemaining: freeRemaining,
              enough: enough,
            ),
            if (!enough)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  '구슬은 오늘의 미션(매일학습하기 3회 완료 2개 · 오답복습하기 1개)과 영어단어 S등급(내 학년 기준, 첫 달성 1개)으로 받아요. 입장에만 써요.',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: LoungeBlockPalette.soft,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 프로필 + 제목·최고 점수 + 오른쪽 「게임 정보」 버튼.
  Widget _header(BuildContext context) {
    return Row(
      children: [
        LoungeBlockProfileAvatar.player(
          player,
          key: const ValueKey('lounge-hub-profile-photo'),
          height: 56,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '블록깨기 · 무한 모드',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: LoungeBlockPalette.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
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
        const SizedBox(width: 8),
        OutlinedButton.icon(
          key: const ValueKey('lounge-hub-info'),
          onPressed: () => _showGameInfo(context),
          icon: const Icon(Icons.info_outline_rounded, size: 18),
          label: const Text('게임 정보'),
          style: OutlinedButton.styleFrom(
            foregroundColor: LoungeBlockPalette.ink,
            side: const BorderSide(color: LoungeBlockPalette.line),
            backgroundColor: LoungeBlockPalette.panelSoft.withValues(
              alpha: 0.5,
            ),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  /// 장착 스킬을 한 줄로(넘치면 옆으로 밀어 본다).
  Widget _skillRow() {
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

  Widget _buttons(
    BuildContext context,
    WidgetRef ref, {
    required bool adminFree,
    required int freeRemaining,
    required bool enough,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!adminFree && freeRemaining > 0) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: LoungeBlockFreePlaysPill(remaining: freeRemaining),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('lounge-block-start'),
                onPressed: () => startLoungeBlockRun(context, ref),
                icon: const Icon(Icons.play_arrow_rounded),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    loungeBlockStartButtonLabel(
                      adminFree: adminFree,
                      freeRemaining: freeRemaining,
                    ),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: enough
                      ? LoungeBlockPalette.accent
                      : const Color(0xFF8A7A5E),
                  foregroundColor: LoungeBlockPalette.bg,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              key: const ValueKey('lounge-block-upgrade-open'),
              onPressed: () => openLoungeTileUpgradeScreen(context),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('능력치 강화'),
              style: OutlinedButton.styleFrom(
                foregroundColor: LoungeBlockPalette.ink,
                side: const BorderSide(color: LoungeBlockPalette.accent),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('lounge-block-speed-open'),
          onPressed: () => startLoungeBlockRun(context, ref, speedMode: true),
          icon: const Icon(Icons.timer_rounded),
          label: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('스피드 모드 · 3분 · 마지막 30초 점수 ×2'),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: LoungeBlockPalette.ink,
            side: const BorderSide(color: LoungeBlockPalette.accent),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
        ),
        const SizedBox(height: 8),
        // 블록게임 대전모드(1:1 · AI 연습 · 친구 8인 토너먼트).
        OutlinedButton.icon(
          key: const ValueKey('lounge-block-pvp-open'),
          onPressed: () => openLoungePvpLobby(context),
          icon: const Icon(Icons.sports_esports_rounded),
          label: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('대전모드 · 1:1 대결 · 친구 토너먼트'),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: LoungeBlockPalette.ink,
            backgroundColor: const Color(0x33F2B84B),
            side: const BorderSide(color: LoungeBlockPalette.accent),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
        ),
      ],
    );
  }

  /// 게임 규칙·장애물·스킬 게이지·강화 효과·장착 스킬 상세를 팝업으로 보여 준다.
  Future<void> _showGameInfo(BuildContext context) {
    return showDialog<void>(
      context: context,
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
          border: Border.all(color: const Color(0xFF7CE7FF).withValues(alpha: 0.7)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome_rounded, size: 15, color: Color(0xFF7CE7FF)),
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
