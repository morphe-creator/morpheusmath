/// 휴게실 블록깨기 공용 조각: 프로필 사진, 구슬 표시, 랭킹보드, 시작 흐름.
///
/// 「타일 강화」는 전용 페이지(`lounge_tile_upgrade_screen.dart`)로 옮겼다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/app_safe_viewport.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/features/entrance_exam/presentation/horong_daily_mission_box_screen.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_free_plays.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_bgm_scope.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_game_screen.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';

/// 휴게실 색(4층 원목 휴게홀 톤).
abstract final class LoungeBlockPalette {
  static const bg = Color(0xFF241A12);
  static const panel = Color(0xFF3A2A1C);
  static const panelSoft = Color(0xFF4A3624);
  static const line = Color(0xFF6B4E33);
  static const ink = Color(0xFFFFF3C4);
  static const soft = Color(0xFFD9C7A3);
  static const accent = Color(0xFFF2B84B);
  static const orb = Color(0xFF8FD3FF);
  static const paper = Color(0xFFF4F0E6);
  static const bar = Color(0xFF4A2C12);
}

/// 모페스쿨 프로필 사진(배경·캐릭터·액자, 2:3).
class LoungeBlockProfileAvatar extends StatelessWidget {
  const LoungeBlockProfileAvatar({
    super.key,
    required this.height,
    this.characterId,
    this.backgroundId,
    this.frameId,
  });

  final double height;
  final String? characterId;
  final String? backgroundId;
  final String? frameId;

  factory LoungeBlockProfileAvatar.entry(
    LoungeBlockRankEntry e, {
    Key? key,
    required double height,
  }) => LoungeBlockProfileAvatar(
    key: key,
    height: height,
    characterId: e.characterId,
    backgroundId: e.backgroundId,
    frameId: e.frameId,
  );

  factory LoungeBlockProfileAvatar.player(
    LoungeBlockPlayer p, {
    Key? key,
    required double height,
  }) => LoungeBlockProfileAvatar(
    key: key,
    height: height,
    characterId: p.characterId,
    backgroundId: p.backgroundId,
    frameId: p.frameId,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: height * ProfileComposer.aspectRatio,
      child: ProfileComposer.fromIds(
        characterId: characterId,
        backgroundId: backgroundId ?? '',
        frameId: frameId ?? '',
        showCharacter: characterId != null,
        borderRadius: BorderRadius.circular(height * 0.08),
      ),
    );
  }
}

/// 보유 호롱의 구슬.
class LoungeOrbChip extends ConsumerWidget {
  const LoungeOrbChip({super.key, this.dense = false});

  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(horongOrbControllerProvider).balance;
    final adminFree = ref.watch(horongOrbAdminBypassProvider);
    // 블록게임 허브·혼자하기 메뉴·대전 로비에 늘 보이는 칩이라, 그 화면들에서도
    // 타일게임 배경음이 이어지도록 여기서 구역을 잡는다(보이지 않는 조각).
    return LoungeBlockBgmScope(
      child: Semantics(
      label: adminFree ? '호롱의 구슬 $balance개, 개발자 무료' : '호롱의 구슬 $balance개',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: LoungeBlockPalette.orb.withValues(alpha: 0.7),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: dense ? 8 : 12,
            vertical: dense ? 3 : 5,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _OrbDot(size: 14),
              const SizedBox(width: 6),
              Text(
                adminFree ? '호롱의 구슬 $balance · 개발자 무료' : '호롱의 구슬 $balance',
                key: const ValueKey('lounge-orb-balance'),
                style: TextStyle(
                  color: LoungeBlockPalette.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: dense ? 12 : 14,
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

class _OrbDot extends StatelessWidget {
  const _OrbDot({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [
            Color(0xFFFFFFFF),
            LoungeBlockPalette.orb,
            Color(0xFF2F78B8),
          ],
          stops: [0, 0.45, 1],
        ),
        boxShadow: [BoxShadow(color: Color(0x668FD3FF), blurRadius: 6)],
      ),
    );
  }
}

/// 초기 무료 횟수가 남았을 때 휴게실 카드에 붙는 표시(따뜻한 골드·에메랄드).
class LoungeBlockFreePlaysPill extends StatelessWidget {
  const LoungeBlockFreePlaysPill({super.key, required this.remaining});

  final int remaining;

  @override
  Widget build(BuildContext context) {
    final label = loungeBlockFreePlaysLabel(remaining);
    if (label.isEmpty) return const SizedBox.shrink();
    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF1F3A2C),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: const Color(0xFFC9E38A).withValues(alpha: 0.95),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(
            label,
            key: const ValueKey('lounge-block-free-plays-pill'),
            style: const TextStyle(
              color: Color(0xFFEAF6C4),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

/// 한 판 시작: 초기 무료 횟수 또는 구슬 1개를 쓰고 게임을 연다. 모자라면 안내하고 false.
Future<bool> startLoungeBlockRun(
  BuildContext context,
  WidgetRef ref, {
  bool replace = false,
  bool speedMode = false,
}) async {
  final charge = await chargeLoungeBlockPlay(
    adminFree: ref.read(horongOrbAdminBypassProvider),
    freeRemaining: ref.read(loungeBlockFreePlaysRemainingProvider),
    freePlays: ref.read(loungeBlockFreePlaysRemainingProvider.notifier),
    orbs: ref.read(horongOrbControllerProvider.notifier),
  );
  final ok = charge != LoungeBlockPlayCharge.insufficient;
  if (!context.mounted) return ok;
  if (!ok) {
    await showLoungeOrbShortDialog(context);
    return false;
  }
  final skills = ref.read(loungeSkillControllerProvider).equippedSkills;
  final boosts = ref
      .read(loungeBlockUpgradeControllerProvider)
      .toBoosts(skillsEnabled: skills.isNotEmpty);
  final route = MaterialPageRoute<void>(
    settings: const ViewportRouteSettings(
      backgroundColor: LoungeBlockPalette.bg,
    ),
    builder: (_) => LoungeBlockGameScreen(
      boosts: boosts,
      skills: skills,
      speedMode: speedMode,
    ),
  );
  final nav = Navigator.of(context);
  if (replace) {
    unawaited(nav.pushReplacement(route));
  } else {
    unawaited(nav.push(route));
  }
  return true;
}

/// 구슬이 모자랄 때.
Future<void> showLoungeOrbShortDialog(BuildContext context) async {
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('lounge-orb-short-dialog'),
      title: const Text('구슬이 모자라요'),
      content: const SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '호롱의 구슬이 부족해요. 오늘의 미션에서 모아 오세요!',
              style: TextStyle(height: 1.5, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 12),
            Text('구슬 얻는 방법', style: TextStyle(fontWeight: FontWeight.w800)),
            SizedBox(height: 6),
            Text(
              '• 오늘의 미션 · 매일학습하기 3회 완료: 구슬 2개\n'
              '• 오늘의 미션 · 오답복습하기 완료: 구슬 1개\n'
              '• 영어단어 학습 · 내 학년 기준 S등급 첫 달성: 구슬 1개\n'
              '   (고등학생은 중등 필수어휘도 포함)',
              style: TextStyle(height: 1.5),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('lounge-orb-short-close'),
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('닫기'),
        ),
        FilledButton(
          key: const ValueKey('lounge-orb-short-mission'),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('오늘의 미션함 가기'),
        ),
      ],
    ),
  );
  if (go == true && context.mounted) {
    await openHorongDailyMissionBox(context);
  }
}

/// 무한 모드 랭킹보드(프로필 사진·이름·최고 점수·내 순위).
class LoungeBlockRankingBoard extends ConsumerStatefulWidget {
  const LoungeBlockRankingBoard({
    super.key,
    this.limit = 30,
    this.highlightScore,
  });

  final int limit;

  /// 방금 끝난 판 점수(결과 화면에서 강조).
  final int? highlightScore;

  @override
  ConsumerState<LoungeBlockRankingBoard> createState() =>
      _LoungeBlockRankingBoardState();
}

class _LoungeBlockRankingBoardState
    extends ConsumerState<LoungeBlockRankingBoard> {
  late Future<LoungeBlockBoard> _future;

  @override
  void initState() {
    super.initState();
    _future = ref
        .read(loungeBlockRankingRepositoryProvider)
        .loadBoard(limit: widget.limit);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LoungeBlockBoard>(
      future: _future,
      builder: (context, snap) {
        final board = snap.data;
        if (board == null) {
          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
          );
        }
        return Column(
          key: const ValueKey('lounge-ranking-board'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: LoungeBlockPalette.accent,
                  size: 18,
                ),
                const SizedBox(width: 4),
                const Expanded(
                  child: Text(
                    '무한 모드 랭킹',
                    style: TextStyle(
                      color: LoungeBlockPalette.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ),
                Text(
                  board.myRank != null
                      ? '내 순위 ${board.myRank}위'
                      : (board.me == null ? '아직 기록 없음' : '순위 밖'),
                  key: const ValueKey('lounge-ranking-my-rank'),
                  style: const TextStyle(
                    color: LoungeBlockPalette.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
            if (!board.online)
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Text(
                  '인터넷·로그인이 되면 친구들 기록도 함께 보여요.',
                  style: TextStyle(
                    color: LoungeBlockPalette.soft,
                    fontSize: 11,
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Expanded(
              child: board.entries.isEmpty
                  ? const Center(
                      child: Text(
                        '첫 기록의 주인공이 되어 보세요!',
                        style: TextStyle(color: LoungeBlockPalette.soft),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: board.entries.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 4),
                      itemBuilder: (context, i) {
                        final e = board.entries[i];
                        final mine = board.me?.uid == e.uid;
                        return _RankRow(rank: i + 1, entry: e, mine: mine);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank, required this.entry, required this.mine});

  final int rank;
  final LoungeBlockRankEntry entry;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final medal = switch (rank) {
      1 => const Color(0xFFFFD54F),
      2 => const Color(0xFFCFD8DC),
      3 => const Color(0xFFD7A26B),
      _ => LoungeBlockPalette.soft,
    };
    return DecoratedBox(
      key: ValueKey('lounge-rank-row-${entry.uid}'),
      decoration: BoxDecoration(
        color: mine
            ? LoungeBlockPalette.accent.withValues(alpha: 0.18)
            : LoungeBlockPalette.panelSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: mine ? LoungeBlockPalette.accent : LoungeBlockPalette.line,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$rank',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: medal,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 4),
            LoungeBlockProfileAvatar.entry(entry, height: 36),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                mine ? '${entry.name} (나)' : entry.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: LoungeBlockPalette.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ),
            Text(
              '${formatLoungeScore(entry.bestScore)}점',
              style: const TextStyle(
                color: LoungeBlockPalette.ink,
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 12345 → 12,345
String formatLoungeScore(int v) {
  final s = v.abs().toString();
  final b = StringBuffer(v < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// 랭킹보드를 크게 연다.
Future<void> showLoungeBlockRankingDialog(
  BuildContext context, {
  int? highlightScore,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      key: const ValueKey('lounge-ranking-dialog'),
      backgroundColor: LoungeBlockPalette.panel,
      child: SizedBox(
        width: 460,
        height: 520,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Column(
            children: [
              Expanded(
                child: LoungeBlockRankingBoard(highlightScore: highlightScore),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text(
                    '닫기',
                    style: TextStyle(color: LoungeBlockPalette.ink),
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
