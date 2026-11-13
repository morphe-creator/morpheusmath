import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

/// 새 초대를 받으면 방에 바로 넣지 않고 승낙/거절 팝업을 연다.
class DuelInvitePromptListener extends ConsumerStatefulWidget {
  const DuelInvitePromptListener({super.key});

  @override
  ConsumerState<DuelInvitePromptListener> createState() =>
      _DuelInvitePromptListenerState();
}

class _DuelInvitePromptListenerState
    extends ConsumerState<DuelInvitePromptListener> {
  StreamSubscription<List<DuelInvite>>? _subscription;
  final _shown = <String>{};
  final _queue = <DuelInvite>[];
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    _subscription = ref
        .read(duelRepositoryProvider)
        .watchMyInvites()
        .listen(_onInvites);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _onInvites(List<DuelInvite> invites) {
    for (final invite in invites) {
      final actionable =
          invite.status == DuelInviteStatus.pending ||
          invite.status == DuelInviteStatus.hostConsent;
      if (actionable && _shown.add(invite.id)) {
        _queue.add(invite);
      }
    }
    _drainQueue();
  }

  Future<void> _drainQueue() async {
    if (_dialogOpen || _queue.isEmpty || !mounted) return;
    _dialogOpen = true;
    final invite = _queue.removeAt(0);
    final decision = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final isConsent = invite.status == DuelInviteStatus.hostConsent;
        return AlertDialog(
          backgroundColor: DuelTheme.panel,
          title: Text(
            isConsent ? '친구 초대 동의 요청' : '대결 요청',
            style: const TextStyle(color: DuelTheme.gold),
          ),
          content: Text(
            isConsent
                ? '${invite.fromName}님이 친구를 대결에 초대하려 합니다. 동의하시겠습니까?'
                : '${invite.fromName}님이 학습 대결을 요청했습니다. 대결에 참가하시겠습니까?',
            style: const TextStyle(color: DuelTheme.ink, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('거절'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: DuelTheme.crimson,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(isConsent ? '동의' : '승낙'),
            ),
          ],
        );
      },
    );
    if (mounted && decision != null) {
      await _respond(invite, approve: decision);
    }
    _dialogOpen = false;
    if (mounted) _drainQueue();
  }

  Future<void> _respond(DuelInvite invite, {required bool approve}) async {
    final repo = ref.read(duelRepositoryProvider);
    try {
      if (invite.status == DuelInviteStatus.hostConsent) {
        final message = await repo.consentGuestInvite(
          invite: invite,
          approve: approve,
        );
        if (mounted && message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
        return;
      }
      if (!approve) {
        await repo.declineInvite(invite);
        return;
      }
      final profile = ref.read(profileRepositoryProvider);
      final error = await repo.acceptInvite(
        invite,
        characterId: profile.effectiveCharacterId,
        backgroundId: profile.effectiveBackgroundId,
        frameId: profile.effectiveFrameId,
      );
      if (!mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
        return;
      }
      context.go(AppRoutes.duelLobbyOf(invite.roomId));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('대결 요청 처리에 실패했습니다: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
