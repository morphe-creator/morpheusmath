import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_rating.dart';
import 'package:morpheusmath/features/duel/presentation/duel_page.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

class DuelHubScreen extends ConsumerWidget {
  const DuelHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(duelRepositoryProvider);
    final yellowStars = ref.watch(gamificationRepositoryProvider).yellowStars;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDuelExit(context);
      },
      child: DuelPage(
        title: '학습대결실',
        leading: IconButton(
          tooltip: '대결실 나가기',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go(AppRoutes.main),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: DuelTheme.arenaBox(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '같은 문제, 각자 풀고, 결과를 모은다',
                    style: TextStyle(
                      color: DuelTheme.gold,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '노랑 별 $yellowStars개  ·  대결 1판에 ${StarEconomy.duelOnlineReadyYellowStarCost}개 (1등은 돌려받음)',
                    style: const TextStyle(color: DuelTheme.ink, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<(DuelRecord, DuelStats)>(
                    future: (() async =>
                        (await repo.loadMyRecord(), await repo.loadMyStats()))(),
                    builder: (context, snap) {
                      final r = snap.data?.$1 ?? const DuelRecord();
                      final s = snap.data?.$2 ?? const DuelStats();
                      return Text(
                        '급수  ${s.gradeLabel} (${s.rating}점)  ·  전적  ${r.wins}승  ${r.losses}패  ${r.draws}무',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _DoorCard(
              title: '온라인 매칭',
              subtitle: '초등기초, 초등기본, 초등심화 채널에서 방을 고릅니다.',
              icon: Icons.public_rounded,
              onPressed: () => context.go(AppRoutes.duelOnline),
            ),
            const SizedBox(height: 10),
            _FriendDoor(repo: repo),
            if (!repo.isAvailable)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Google 로그인 후 친구·교사와 대전할 수 있습니다.',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DuelFriendHubScreen extends ConsumerWidget {
  const DuelFriendHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(duelRepositoryProvider);
    final yellowStars = ref.watch(gamificationRepositoryProvider).yellowStars;
    return DuelPage(
      title: '친구 매칭',
      onBack: () => context.go(AppRoutes.duel),
      leading: IconButton(
        tooltip: '대결실로',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.go(AppRoutes.duel),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: DuelTheme.arenaBox(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '과목과 단원을 정한 뒤 친구를 초대합니다.',
                  style: TextStyle(
                    color: DuelTheme.gold,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '노랑 별 $yellowStars개  ·  대결 1판에 ${StarEconomy.duelOnlineReadyYellowStarCost}개 (1등은 돌려받음)',
                  style: const TextStyle(color: DuelTheme.ink, fontSize: 13),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: DuelTheme.gold,
                    foregroundColor: DuelTheme.bg,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: repo.isAvailable
                      ? () => context.go(AppRoutes.duelCreate)
                      : null,
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text(
                    '대전 시작',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                if (!repo.isAvailable)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Google 로그인 후 친구·교사와 대전할 수 있습니다.',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '받은 초대',
            style: TextStyle(
              color: DuelTheme.gold,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<DuelInvite>>(
            stream: repo.watchMyInvites(),
            builder: (context, snap) {
              final items = (snap.data ?? const <DuelInvite>[])
                  .where(
                    (e) =>
                        e.status == DuelInviteStatus.pending ||
                        e.status == DuelInviteStatus.hostConsent ||
                        e.status == DuelInviteStatus.roomFull,
                  )
                  .toList();
              if (items.isEmpty) {
                return const Text(
                  '대기 중인 초대가 없습니다.',
                  style: TextStyle(color: Colors.white54),
                );
              }
              return Column(
                children: [
                  for (final inv in items) _InviteTile(invite: inv),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DoorCard extends StatelessWidget {
  const _DoorCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: DuelTheme.arenaBox(),
          child: Row(
            children: [
              Icon(icon, color: DuelTheme.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: DuelTheme.gold,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: DuelTheme.ink, height: 1.35),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: DuelTheme.gold),
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendDoor extends StatelessWidget {
  const _FriendDoor({required this.repo});

  final DuelRepository repo;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DuelInvite>>(
      stream: repo.watchMyInvites(),
      builder: (context, snap) {
        final waiting = (snap.data ?? const <DuelInvite>[])
            .where(
              (e) =>
                  e.status == DuelInviteStatus.pending ||
                  e.status == DuelInviteStatus.hostConsent ||
                  e.status == DuelInviteStatus.roomFull,
            )
            .length;
        final subtitle = waiting > 0
            ? '과목과 단원을 정하고 친구를 초대합니다. 받은 초대 $waiting개'
            : '과목과 단원을 정하고 친구를 초대합니다.';
        return _DoorCard(
          title: '친구 매칭',
          subtitle: subtitle,
          icon: Icons.group_rounded,
          onPressed: () => context.go(AppRoutes.duelFriends),
        );
      },
    );
  }
}

Future<void> _confirmDuelExit(BuildContext context) async {
  final shouldExit = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: DuelTheme.panel,
      title: const Text('앱을 종료할까요?', style: TextStyle(color: DuelTheme.gold)),
      content: const Text(
        '학습대결실을 나가고 앱을 종료합니다.',
        style: TextStyle(color: DuelTheme.ink),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('취소'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: DuelTheme.crimson),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('종료'),
        ),
      ],
    ),
  );
  if (shouldExit == true) await SystemNavigator.pop();
}

class _InviteTile extends ConsumerWidget {
  const _InviteTile({required this.invite});

  final DuelInvite invite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(duelRepositoryProvider);
    final isConsent = invite.status == DuelInviteStatus.hostConsent;
    final isFull = invite.status == DuelInviteStatus.roomFull;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: DuelTheme.arenaBox(
        border: isFull ? Colors.orangeAccent : DuelTheme.gold,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isFull
                ? '방이 가득 채워졌습니다.'
                : isConsent
                ? '${invite.fromName}이(가) ${invite.targetName ?? "친구"}를 초대하려 합니다. 동의할까요?'
                : '${invite.fromName}의 대전 초대',
            style: const TextStyle(
              color: DuelTheme.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (!isFull)
            Row(
              children: [
                TextButton(
                  onPressed: () async {
                    if (isConsent) {
                      final msg = await repo.consentGuestInvite(
                        invite: invite,
                        approve: false,
                      );
                      if (context.mounted && msg != null) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(msg)));
                      }
                    } else {
                      await repo.declineInvite(invite);
                    }
                  },
                  child: Text(isConsent ? '거절' : '거절하기'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: DuelTheme.crimson,
                  ),
                  onPressed: () async {
                    if (isConsent) {
                      final msg = await repo.consentGuestInvite(
                        invite: invite,
                        approve: true,
                      );
                      if (context.mounted && msg != null) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(msg)));
                      }
                    } else {
                      final profile = ref.read(profileRepositoryProvider);
                      final err = await repo.acceptInvite(
                        invite,
                        characterId: profile.effectiveCharacterId,
                        backgroundId: profile.effectiveBackgroundId,
                        frameId: profile.effectiveFrameId,
                      );
                      if (!context.mounted) return;
                      if (err != null) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(err)));
                        return;
                      }
                      context.go(AppRoutes.duelLobbyOf(invite.roomId));
                    }
                  },
                  child: Text(isConsent ? '동의' : '참가'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
